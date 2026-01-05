# VPC stack variables
name         = "mindbowser"
stage        = "prod"
region       = "ap-south-1"
profile_name = "demo"

cidr_block = "10.0.0.0/16"

# Cost-saving default: one NAT gateway (less HA).
# To switch to production HA, set:
# single_nat_gateway     = false
# one_nat_gateway_per_az = true
