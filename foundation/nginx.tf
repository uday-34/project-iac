module "nginx_namespace" {
  count  = var.enabled && var.enable_nginx ? 1 : 0
  source = "../Modules/k8s-namespace"
  name   = var.nginx_namespace
}

resource "helm_release" "nginx" {
  count = var.enabled && var.enable_nginx ? 1 : 0

  name      = "nginx"
  namespace = var.nginx_namespace

  create_namespace = false

  repository = "https://charts.bitnami.com/bitnami"
  chart      = "nginx"
  version    = "22.4.2"

  timeout = 900
  wait    = false

  values = [
    yamlencode({
      service = {
        type = "ClusterIP"
      }
    })
  ]

  depends_on = [module.nginx_namespace]
}

resource "kubernetes_ingress_v1" "nginx" {
  count = var.enabled && var.enable_nginx ? 1 : 0

  metadata {
    name      = "nginx"
    namespace = var.nginx_namespace

    annotations = merge(
      {
        "kubernetes.io/ingress.class"            = "alb"
        "alb.ingress.kubernetes.io/scheme"       = "internet-facing"
        "alb.ingress.kubernetes.io/target-type"  = "ip"
        "alb.ingress.kubernetes.io/listen-ports" = "[{\"HTTP\":80}]"
        # Pin the ALB to known public subnets (avoids relying on subnet tags).
        "alb.ingress.kubernetes.io/subnets" = join(",", local.public_subnet_ids)
      },
      var.alb_ingress_group_name != "" ? {
        "alb.ingress.kubernetes.io/group.name"  = var.alb_ingress_group_name
        "alb.ingress.kubernetes.io/group.order" = "100"
      } : {}
    )
  }

  spec {
    rule {
      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = "nginx"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.nginx]
}

data "kubernetes_ingress_v1" "nginx" {
  count = var.enabled && var.enable_nginx ? 1 : 0

  metadata {
    name      = kubernetes_ingress_v1.nginx[0].metadata[0].name
    namespace = kubernetes_ingress_v1.nginx[0].metadata[0].namespace
  }

  depends_on = [kubernetes_ingress_v1.nginx]
}
