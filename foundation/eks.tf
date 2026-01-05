module "eks" {
  source = "../Modules/aws-eks-cluster"

  enabled = var.enabled

  region    = var.region
  namespace = var.namespace
  stage     = var.stage
  name      = var.cluster_name
  delimiter = var.delimiter
  tags      = local.tags

  vpc_id     = local.vpc_id
  subnet_ids = local.eks_subnet_ids

  kubernetes_version      = var.kubernetes_version
  endpoint_private_access = var.endpoint_private_access
  endpoint_public_access  = var.endpoint_public_access
  public_access_cidrs     = var.public_access_cidrs

  oidc_provider_enabled = true

  # We manage aws-auth in this stack (see aws-auth.tf) to avoid dependency cycles.
  apply_config_map_aws_auth = false
}
