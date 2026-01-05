resource "random_password" "keycloak_admin_password" {
  count   = var.enabled && var.keycloak_admin_password == "" ? 1 : 0
  length  = 16
  special = false
}

locals {
  keycloak_admin_password = var.keycloak_admin_password == "" ? random_password.keycloak_admin_password[0].result : var.keycloak_admin_password
}
