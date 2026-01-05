resource "kubernetes_namespace" "default" {
  metadata {
    annotations = {
      namespace = var.name
    }

    labels = {
      namespace = var.name
    }

    name = var.name
  }
}
