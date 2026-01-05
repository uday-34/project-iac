variable "name" {
  type        = string
  description = "Project name"
}

variable "stage" {
  type        = string
  description = "Environment/stage"
}

variable "namespace" {
  type        = string
  default     = ""
  description = "Namespace/prefix"
}

variable "region" {
  type        = string
  description = "AWS region"
}

variable "profile_name" {
  type        = string
  description = "AWS profile"
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Enable/disable creation"
}

variable "enable_alb_ingress" {
  type        = bool
  default     = true
  description = "Expose Keycloak via ALB Ingress instead of Service LoadBalancer"
}

variable "delimiter" {
  type        = string
  default     = "-"
  description = "Delimiter"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Additional tags"
}

# Remote state: foundation
variable "foundation_state_bucket" {
  type        = string
  description = "S3 bucket where foundation tfstate is stored"
}

variable "foundation_state_key" {
  type        = string
  description = "S3 key for foundation tfstate"
}

variable "foundation_state_region" {
  type        = string
  default     = null
  description = "S3 region for foundation tfstate (defaults to region)"
}

variable "foundation_state_profile" {
  type        = string
  default     = null
  description = "AWS profile to read foundation tfstate (defaults to profile_name)"
}

variable "clusterbaseURL" {
  type        = string
  default     = ""
  description = "Optional base URL for Keycloak. Leave empty when exposing via LoadBalancer endpoint without DNS."
}

# Keycloak
variable "keycloak_namespace" {
  type        = string
  default     = "keycloak"
  description = "Kubernetes namespace for Keycloak"
}

variable "keycloak_admin_password" {
  type        = string
  default     = ""
  sensitive   = true
  description = "Keycloak admin password. If empty, a random password is generated (stored in Terraform state)."
}

variable "storage_class_name" {
  type        = string
  default     = "gp2"
  description = "Storage class name passed into Keycloak chart"
}

variable "keycloak_relative_path" {
  type        = string
  default     = "/auth"
  description = "Keycloak HTTP relative path (must match chart http.relativePath and ALB ingress path when enabled)"
}

variable "alb_ingress_group_name" {
  type        = string
  default     = ""
  description = "Optional ALB Ingress group name (set same value in foundation to share one ALB for path-based routing)"
}

# RDS (Keycloak DB)
variable "postgres_storage_encrypted" {
  type    = bool
  default = true
}

variable "kms_key_id" {
  type    = string
  default = ""
}

variable "keyclock_postgres_multi_az" {
  type    = bool
  default = false
}

variable "postgressPort" {
  type    = number
  default = 5432
}

variable "keycloakpostgresPassword" {
  type        = string
  default     = ""
  sensitive   = true
  description = "If empty, a random password is generated"
}

variable "keycloak_db_password_secret_name" {
  type        = string
  description = "AWS Secrets Manager secret name where the Keycloak RDS master password is stored (created/managed by this stack). Example: db-password"
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.medium"
}

variable "db_allocated_storage" {
  type    = number
  default = 30
}

variable "db_max_allocated_storage" {
  type    = number
  default = 80
}

variable "db_engine_version" {
  type    = string
  default = "14.17"
}

variable "db_skip_final_snapshot" {
  type        = bool
  default     = false
  description = "If true, deletes the RDS instance without taking a final snapshot (NOT recommended for prod)"
}

variable "db_deletion_protection" {
  type        = bool
  default     = true
  description = "Enable RDS deletion protection (recommended for prod)"
}
