locals {
  tags = merge({ name = "${var.name}-${var.stage}-keycloak" }, var.tags)

  foundation_region  = var.foundation_state_region != null ? var.foundation_state_region : var.region
  foundation_profile = var.foundation_state_profile != null ? var.foundation_state_profile : var.profile_name
}
