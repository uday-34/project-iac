data "terraform_remote_state" "vpc" {
  count   = var.use_vpc_remote_state ? 1 : 0
  backend = "s3"

  config = {
    bucket  = var.vpc_state_bucket
    key     = var.vpc_state_key
    region  = coalesce(var.vpc_state_region, var.region)
    profile = coalesce(var.vpc_state_profile, var.profile_name)
  }
}
