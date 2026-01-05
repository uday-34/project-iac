# State refactors to keep existing infrastructure intact.
# These ensure Terraform does NOT recreate Helm releases when we change structure.

moved {
  from = module.keycloak_release.helm_release.this[0]
  to   = helm_release.keycloak[0]
}

moved {
  from = module.postgresql_db_create_release.helm_release.this[0]
  to   = helm_release.postgresql_db_create[0]
}

moved {
  from = helm_release.keycloak_admin_password_external_secret[0]
  to   = helm_release.keycloak_db_external_secret[0]
}
