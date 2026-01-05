resource "aws_security_group" "keycloakpostgres" {
  count                  = var.enabled ? 1 : 0
  name                   = "${var.name}-${var.stage}-keycloak-postgres"
  vpc_id                 = data.terraform_remote_state.foundation.outputs.vpc_id
  revoke_rules_on_delete = true

  ingress {
    from_port   = var.postgressPort
    to_port     = var.postgressPort
    protocol    = "tcp"
    cidr_blocks = [data.terraform_remote_state.foundation.outputs.vpc_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.tags
}

resource "aws_db_subnet_group" "keycloakpostgres" {
  count      = var.enabled ? 1 : 0
  name       = "${var.name}-${var.stage}-keycloak-postgres"
  subnet_ids = data.terraform_remote_state.foundation.outputs.subnet_ids

  tags = local.tags
}

resource "aws_db_parameter_group" "keycloakpostgres" {
  count  = var.enabled ? 1 : 0
  name   = "${var.name}-${var.stage}-keycloak-postgres"
  family = "postgres14"

  parameter {
    name  = "log_connections"
    value = "1"
  }
}

resource "random_password" "keycloakpostgresPassword" {
  count   = var.enabled && var.keycloakpostgresPassword == "" ? 1 : 0
  length  = 16
  special = false
}

locals {
  keycloak_db_password = var.keycloakpostgresPassword == "" ? random_password.keycloakpostgresPassword[0].result : var.keycloakpostgresPassword
}

resource "aws_secretsmanager_secret" "keycloak_db_password" {
  count = var.enabled ? 1 : 0

  name                    = var.keycloak_db_password_secret_name
  recovery_window_in_days  = 7
  description             = "Keycloak RDS master password (managed by Terraform)"
  tags                    = local.tags
}

resource "aws_secretsmanager_secret_version" "keycloak_db_password" {
  count = var.enabled ? 1 : 0

  secret_id     = aws_secretsmanager_secret.keycloak_db_password[0].id
  secret_string = local.keycloak_db_password
}

resource "aws_db_instance" "keycloakpostgres" {
  count                     = var.enabled ? 1 : 0
  identifier                = "${var.name}-${var.stage}-keycloak-postgres"
  instance_class            = var.db_instance_class
  allocated_storage         = var.db_allocated_storage
  max_allocated_storage     = var.db_max_allocated_storage
  engine                    = "postgres"
  engine_version            = var.db_engine_version
  username                  = "postgres"
  password                  = local.keycloak_db_password
  db_subnet_group_name      = aws_db_subnet_group.keycloakpostgres[0].name
  vpc_security_group_ids    = [aws_security_group.keycloakpostgres[0].id]
  parameter_group_name      = aws_db_parameter_group.keycloakpostgres[0].name
  port                      = var.postgressPort
  publicly_accessible       = false
  skip_final_snapshot       = var.db_skip_final_snapshot
  final_snapshot_identifier = "${var.name}-${var.stage}-keycloak-postgres-final"
  deletion_protection       = var.db_deletion_protection
  storage_encrypted         = var.postgres_storage_encrypted
  kms_key_id                = var.kms_key_id != "" ? var.kms_key_id : null
  backup_retention_period   = 7
  multi_az                  = var.keyclock_postgres_multi_az
  apply_immediately         = false

  tags = local.tags

  depends_on = [aws_secretsmanager_secret_version.keycloak_db_password]
}

output "rds_keycloak_hostname" {
  value       = try(aws_db_instance.keycloakpostgres[0].address, "")
  sensitive   = true
  description = "RDS hostname"
}
