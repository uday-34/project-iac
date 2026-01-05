locals {
  aws_auth_worker_role = {
    rolearn  = aws_iam_role.eks_node_group[0].arn
    username = "system:node:{{EC2PrivateDNSName}}"
    groups   = ["system:bootstrappers", "system:nodes"]
  }
}

resource "kubernetes_config_map" "aws_auth" {
  count = var.enabled ? 1 : 0

  metadata {
    name      = "aws-auth"
    namespace = "kube-system"
  }

  data = {
    mapRoles    = yamlencode(distinct(concat([local.aws_auth_worker_role], var.aws_auth_additional_iam_roles)))
    mapUsers    = yamlencode(var.aws_auth_additional_iam_users)
    mapAccounts = yamlencode(var.aws_auth_additional_aws_accounts)
  }

  depends_on = [module.eks, aws_iam_role.eks_node_group]
}
