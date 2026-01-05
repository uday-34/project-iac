locals {
  default_tags = {
    name = "${var.name}-${var.stage}-vpc"
  }

  tags = merge(local.default_tags, var.tags)

  azs = length(var.availability_zones) > 0 ? var.availability_zones : slice(data.aws_availability_zones.available.names, 0, var.az_count)

  # Derive one public + one private subnet per AZ.
  # Example: /16 with subnet_newbits=8 => /24s.
  public_subnets  = [for idx in range(length(local.azs)) : cidrsubnet(var.cidr_block, var.subnet_newbits, idx)]
  private_subnets = [for idx in range(length(local.azs)) : cidrsubnet(var.cidr_block, var.subnet_newbits, idx + length(local.azs))]
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "${var.name}-${var.stage}"
  cidr = var.cidr_block

  azs             = local.azs
  public_subnets  = local.public_subnets
  private_subnets = local.private_subnets

  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support

  enable_nat_gateway     = var.nat_gateway_enabled
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = var.one_nat_gateway_per_az

  tags = local.tags
}
