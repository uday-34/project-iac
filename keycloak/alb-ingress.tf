resource "kubernetes_ingress_v1" "keycloak" {
  count = var.enabled && var.enable_alb_ingress ? 1 : 0

  metadata {
    name      = "keycloak"
    namespace = var.keycloak_namespace

    annotations = merge(
      {
        "kubernetes.io/ingress.class"            = "alb"
        "alb.ingress.kubernetes.io/scheme"       = "internet-facing"
        "alb.ingress.kubernetes.io/target-type"  = "ip"
        "alb.ingress.kubernetes.io/listen-ports" = "[{\"HTTP\":80}]"
        # Pin the ALB to known public subnets (avoids relying on subnet tags).
        "alb.ingress.kubernetes.io/subnets" = join(",", data.terraform_remote_state.foundation.outputs.public_subnet_ids)
      },
      var.alb_ingress_group_name != "" ? {
        "alb.ingress.kubernetes.io/group.name"  = var.alb_ingress_group_name
        "alb.ingress.kubernetes.io/group.order" = "10"
      } : {}
    )
  }

  spec {
    rule {
      http {
        path {
          path      = var.keycloak_relative_path
          path_type = "Prefix"

          backend {
            service {
              name = "keycloak-http"
              port {
                name = "http"
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.keycloak]
}

data "kubernetes_ingress_v1" "keycloak" {
  count = var.enabled && var.enable_alb_ingress ? 1 : 0

  metadata {
    name      = kubernetes_ingress_v1.keycloak[0].metadata[0].name
    namespace = kubernetes_ingress_v1.keycloak[0].metadata[0].namespace
  }

  depends_on = [kubernetes_ingress_v1.keycloak]
}
