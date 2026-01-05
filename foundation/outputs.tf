output "vpc_id" {
  value       = local.vpc_id
  description = "VPC ID used by EKS"
}

output "vpc_cidr_block" {
  value       = local.vpc_cidr_block
  description = "VPC CIDR block"
}

output "subnet_ids" {
  value       = local.eks_subnet_ids
  description = "Subnet IDs used by EKS"
}

output "public_subnet_ids" {
  value       = local.public_subnet_ids
  description = "Public subnet IDs (used for internet-facing ALBs)"
}

output "eks_cluster_name" {
  value       = module.eks.eks_cluster_name
  description = "EKS cluster name"
}

output "eks_cluster_endpoint" {
  value       = module.eks.eks_cluster_endpoint
  description = "EKS API endpoint"
}

output "eks_cluster_ca" {
  value       = module.eks.eks_cluster_certificate_authority_data
  description = "Base64-encoded cluster CA data"
  sensitive   = true
}

output "eks_oidc_provider_arn" {
  value       = module.eks.identity_oidc_issuer_arn
  description = "OIDC provider ARN for IRSA"
}

output "eks_oidc_provider_url" {
  value       = module.eks.identity_oidc_issuer_url
  description = "OIDC provider URL for IRSA"
}

output "workers_role_arn" {
  value       = aws_iam_role.eks_node_group[0].arn
  description = "Worker nodes IAM role ARN"
}

output "nginx_alb_hostname" {
  description = "ALB hostname for nginx Ingress (if enable_nginx=true)"
  value = try(
    data.kubernetes_ingress_v1.nginx[0].status[0].load_balancer[0].ingress[0].hostname,
    null
  )
}
