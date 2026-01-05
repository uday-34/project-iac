output "keycloak_namespace" {
  value       = var.keycloak_namespace
  description = "Kubernetes namespace where Keycloak is installed"
}

output "keycloak_db_password" {
  value       = local.keycloak_db_password
  sensitive   = true
  description = "Generated or provided Keycloak DB password"
}

output "keycloak_admin_password" {
  value       = local.keycloak_admin_password
  sensitive   = true
  description = "Generated or provided Keycloak admin password"
}

output "keycloak_loadbalancer_hostname" {
  description = "Keycloak Service LoadBalancer hostname (if assigned)"
  value = try(
    data.kubernetes_service_v1.keycloak[0].status[0].load_balancer[0].ingress[0].hostname,
    null
  )
}

output "keycloak_loadbalancer_ip" {
  description = "Keycloak Service LoadBalancer IP (if assigned)"
  value = try(
    data.kubernetes_service_v1.keycloak[0].status[0].load_balancer[0].ingress[0].ip,
    null
  )
}

output "keycloak_alb_hostname" {
  description = "ALB hostname for Keycloak Ingress (if enable_alb_ingress=true)"
  value = try(
    data.kubernetes_ingress_v1.keycloak[0].status[0].load_balancer[0].ingress[0].hostname,
    null
  )
}
