name         = "mindbowser"
stage        = "prod"
namespace    = ""
region       = "ap-south-1"
profile_name = "demo"


public_access_cidrs = [
  "203.212.221.84/32",
  "116.74.154.226/32",
]

# Required when worker nodes are in private subnets and public endpoint CIDRs are restricted.
endpoint_private_access = true
endpoint_public_access  = true

aws_auth_additional_iam_users = [
  {
    userarn  = "arn:aws:iam::Account-Number:user/User-name"
    username = "User-name"
    groups   = ["system:masters"]
  }
]

# Kubernetes version override (optional)
kubernetes_version = "1.34"

# Recommended: automatically read VPC/subnets from the VPC stack state
use_vpc_remote_state = true
vpc_state_bucket     = "demo-prod-eks-state-tf"
vpc_state_key        = "prod/vpc/terraform.tfstate" # update if your VPC state key differs
vpc_state_region     = "ap-south-1"
vpc_state_profile    = "demo"

# Optional: nginx test service (separate from Keycloak)
enable_nginx    = true
nginx_namespace = "prod"

# Use the same group name in keycloak stack to share one ALB
alb_ingress_group_name = "prod-shared"

# External Secrets Operator (Option 1: Secrets Manager -> K8s Secret -> Keycloak)
enable_external_secrets = true
external_secrets_allowed_secret_names = [
  "db-password",
]

