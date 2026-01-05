variable "name" {
  description = "Project name (used in tags)"
  type        = string
}

variable "stage" {
  description = "Environment/stage (e.g. dev, prod)"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "profile_name" {
  description = "AWS CLI profile name"
  type        = string
}

variable "cidr_block" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Optional explicit AZ list. If empty, uses the first az_count AZs in the region."
  type        = list(string)
  default     = []
}

variable "az_count" {
  description = "How many AZs to use when availability_zones is empty"
  type        = number
  default     = 2
}

variable "subnet_newbits" {
  description = "Subnet size: newbits passed to cidrsubnet. With /16 and newbits=8 => /24 subnets."
  type        = number
  default     = 8
}

variable "nat_gateway_enabled" {
  description = "Create NAT gateway(s) for private subnets"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "If true, create a single NAT gateway (cheaper but less HA)."
  type        = bool
  default     = true
}

variable "one_nat_gateway_per_az" {
  description = "If true, create one NAT gateway per AZ (more HA). Ignored when single_nat_gateway=true."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS support in the VPC"
  type        = bool
  default     = true
}
