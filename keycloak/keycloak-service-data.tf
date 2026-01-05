data "kubernetes_service_v1" "keycloak" {
  count = var.enabled ? 1 : 0

  metadata {
    name      = "keycloak-http"
    namespace = var.keycloak_namespace
  }

  depends_on = [helm_release.keycloak]
}
