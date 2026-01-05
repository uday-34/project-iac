provider "aws" {
  region  = var.region
  profile = var.profile_name
}

data "terraform_remote_state" "foundation" {
  backend = "s3"
  config = {
    bucket  = var.foundation_state_bucket
    key     = var.foundation_state_key
    region  = local.foundation_region
    profile = local.foundation_profile
  }
}

data "aws_eks_cluster" "this" {
  name = data.terraform_remote_state.foundation.outputs.eks_cluster_name
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.this.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      data.terraform_remote_state.foundation.outputs.eks_cluster_name,
      "--region",
      var.region,
      "--profile",
      var.profile_name,
    ]
  }
}

provider "helm" {
  kubernetes = {
    host                   = data.aws_eks_cluster.this.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args = [
        "eks",
        "get-token",
        "--cluster-name",
        data.terraform_remote_state.foundation.outputs.eks_cluster_name,
        "--region",
        var.region,
        "--profile",
        var.profile_name,
      ]
    }
  }
}
