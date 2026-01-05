provider "aws" {
  region  = var.region
  profile = var.profile_name
}

data "aws_availability_zones" "available" {
  state = "available"
}
