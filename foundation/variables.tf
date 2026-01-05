variable "name" {
  description = "Project name (used in resource names)"
  type        = string
}

variable "stage" {
  description = "Environment/stage (e.g. dev, qa, prod)"
  type        = string
}

variable "namespace" {
  description = "Namespace/prefix for naming"
  type        = string
  default     = ""
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "profile_name" {
  description = "AWS CLI profile name"
  type        = string
}

variable "enabled" {
  description = "Enable/disable creation"
  type        = bool
  default     = true
}

variable "delimiter" {
  description = "Delimiter used in names"
  type        = string
  default     = "-"
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "Existing VPC ID (required unless use_vpc_remote_state=true)"
  type        = string
  default     = ""
}

variable "subnet_ids" {
  description = "Existing private subnet IDs for EKS (required unless use_vpc_remote_state=true)"
  type        = list(string)
  default     = []
}

variable "public_subnet_ids" {
  description = "Public subnet IDs (used by internet-facing ALBs). Read from VPC remote state when use_vpc_remote_state=true."
  type        = list(string)
  default     = []
}

variable "vpc_cidr_block" {
  description = "VPC CIDR block (required when passing VPC manually; otherwise read from remote state)"
  type        = string
  default     = "10.0.0.0/16"
}

# Optional: read VPC inputs from another Terraform state (recommended for production)
variable "use_vpc_remote_state" {
  description = "If true, read VPC + private subnet IDs from an S3 remote state instead of passing IDs manually."
  type        = bool
  default     = false
}

variable "vpc_state_bucket" {
  description = "S3 bucket where the VPC stack tfstate is stored (used when use_vpc_remote_state=true)"
  type        = string
  default     = ""
}

variable "vpc_state_key" {
  description = "S3 key for the VPC stack tfstate (used when use_vpc_remote_state=true)"
  type        = string
  default     = ""
}

variable "vpc_state_region" {
  description = "Region of the S3 bucket holding the VPC stack tfstate (defaults to region)"
  type        = string
  default     = null
}

variable "vpc_state_profile" {
  description = "AWS profile to read the VPC stack tfstate (defaults to profile_name)"
  type        = string
  default     = null
}

variable "enable_aws_load_balancer_controller" {
  description = "Install AWS Load Balancer Controller (ALB Ingress) into the cluster"
  type        = bool
  default     = true
}

# Nginx (optional, deployed separately from Keycloak)
variable "enable_nginx" {
  description = "Deploy nginx test service (exposed via ALB Ingress)"
  type        = bool
  default     = false
}

variable "nginx_namespace" {
  description = "Kubernetes namespace for nginx"
  type        = string
  default     = "prod"
}

variable "alb_ingress_group_name" {
  description = "Optional ALB Ingress group name (set same value in other stacks to share one ALB)"
  type        = string
  default     = ""
}

# External Secrets Operator (AWS Secrets Manager -> Kubernetes Secrets)
variable "enable_external_secrets" {
  description = "Install External Secrets Operator with IRSA to read from AWS Secrets Manager"
  type        = bool
  default     = false
}

variable "external_secrets_namespace" {
  description = "Namespace to install External Secrets Operator"
  type        = string
  default     = "external-secrets"
}

variable "external_secrets_service_account" {
  description = "ServiceAccount name used by External Secrets Operator (for IRSA)"
  type        = string
  default     = "external-secrets"
}

variable "external_secrets_allowed_secret_names" {
  description = "Secrets Manager secret names that External Secrets Operator is allowed to read (e.g. db-password)"
  type        = list(string)
  default     = []
}

# EKS
variable "cluster_name" {
  description = "Optional short name for the EKS cluster component. Final cluster name also includes namespace/stage per module labeling."
  type        = string
  default     = "eks"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.34"
}

variable "endpoint_private_access" {
  type    = bool
  default = false
}

variable "endpoint_public_access" {
  type    = bool
  default = true
}

variable "public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

# Workers
variable "worker_instance_type" {
  description = "EC2 instance type for worker nodes"
  type        = string
  default     = "t3.medium"
}

variable "worker_min_size" {
  type    = number
  default = 2
}

variable "worker_max_size" {
  type    = number
  default = 3
}

variable "worker_associate_public_ip_address" {
  type    = bool
  default = false
}

variable "worker_key_name" {
  description = "Optional SSH key name for worker instances"
  type        = string
  default     = ""
}

# aws-auth mappings
variable "aws_auth_additional_iam_roles" {
  description = "Additional IAM roles to add to aws-auth"
  type = list(object({
    rolearn  = string
    username = string
    groups   = list(string)
  }))
  default = []
}

variable "aws_auth_additional_iam_users" {
  description = "Additional IAM users to add to aws-auth"
  type = list(object({
    userarn  = string
    username = string
    groups   = list(string)
  }))
  default = []
}

variable "aws_auth_additional_aws_accounts" {
  description = "Additional AWS account IDs to add to aws-auth"
  type        = list(string)
  default     = []
}
