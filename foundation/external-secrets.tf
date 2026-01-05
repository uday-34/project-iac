locals {
  external_secrets_oidc_hostpath = replace(module.eks.identity_oidc_issuer_url, "https://", "")
}

data "aws_caller_identity" "current" {}

module "external_secrets_namespace" {
  count  = var.enabled && var.enable_external_secrets ? 1 : 0
  source = "../Modules/k8s-namespace"
  name   = var.external_secrets_namespace
}

resource "aws_iam_policy" "external_secrets" {
  count = var.enabled && var.enable_external_secrets ? 1 : 0

  name        = "${var.stage}-${var.cluster_name}-external-secrets"
  description = "Allow External Secrets Operator to read selected Secrets Manager secrets"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = [
          for name in var.external_secrets_allowed_secret_names :
          "arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:${name}*"
        ]
      }
    ]
  })
}

data "aws_iam_policy_document" "external_secrets_assume_role" {
  count = var.enabled && var.enable_external_secrets ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.eks.identity_oidc_issuer_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.external_secrets_oidc_hostpath}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.external_secrets_oidc_hostpath}:sub"
      values   = ["system:serviceaccount:${var.external_secrets_namespace}:${var.external_secrets_service_account}"]
    }
  }
}

resource "aws_iam_role" "external_secrets" {
  count = var.enabled && var.enable_external_secrets ? 1 : 0

  name               = "${var.stage}-${var.cluster_name}-external-secrets"
  assume_role_policy = data.aws_iam_policy_document.external_secrets_assume_role[0].json
}

resource "aws_iam_role_policy_attachment" "external_secrets" {
  count = var.enabled && var.enable_external_secrets ? 1 : 0

  role       = aws_iam_role.external_secrets[0].name
  policy_arn = aws_iam_policy.external_secrets[0].arn
}

resource "helm_release" "external_secrets" {
  count = var.enabled && var.enable_external_secrets ? 1 : 0

  name      = "external-secrets"
  namespace = var.external_secrets_namespace

  repository = "https://charts.external-secrets.io"
  chart      = "external-secrets"
  version    = "0.10.5"

  timeout = 900

  values = [
    yamlencode({
      installCRDs = true
      serviceAccount = {
        create = true
        name   = var.external_secrets_service_account
        annotations = {
          "eks.amazonaws.com/role-arn" = aws_iam_role.external_secrets[0].arn
        }
      }
    })
  ]

  depends_on = [
    module.eks,
    module.external_secrets_namespace,
    aws_iam_role_policy_attachment.external_secrets
  ]
}
