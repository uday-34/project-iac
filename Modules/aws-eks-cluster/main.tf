module "label" {
  source     = "../terraform-null-label"
  namespace  = var.namespace
  stage      = var.stage
  name       = var.name
  delimiter  = var.delimiter
  attributes = compact(concat(var.attributes, ["cluster"]))
  tags       = var.tags
  enabled    = var.enabled
}

data "aws_caller_identity" "current" {}

data "aws_partition" "current" {
  count = var.enabled ? 1 : 0
}

data "aws_iam_policy_document" "assume_role" {
  count = var.enabled ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "default" {
  count              = var.enabled ? 1 : 0
  name               = module.label.id
  assume_role_policy = join("", data.aws_iam_policy_document.assume_role.*.json)
  tags               = module.label.tags
}

resource "aws_iam_role_policy_attachment" "amazon_eks_cluster_policy" {
  count      = var.enabled ? 1 : 0
  policy_arn = format("arn:%s:iam::aws:policy/AmazonEKSClusterPolicy", join("", data.aws_partition.current.*.partition))
  role       = join("", aws_iam_role.default.*.name)
}

resource "aws_iam_role_policy_attachment" "amazon_eks_service_policy" {
  count      = var.enabled ? 1 : 0
  policy_arn = format("arn:%s:iam::aws:policy/AmazonEKSServicePolicy", join("", data.aws_partition.current.*.partition))
  role       = join("", aws_iam_role.default.*.name)
}

resource "aws_iam_role_policy_attachment" "additional_policy_attachment" {
  count      = var.enabled && length(var.additional_policy_arns) > 0 ? length(var.additional_policy_arns) : 0
  policy_arn = var.additional_policy_arns[count.index]
  role       = join("", aws_iam_role.default.*.name)
}

resource "aws_security_group" "default" {
  count       = var.enabled ? 1 : 0
  name        = module.label.id
  description = "Security Group for EKS cluster"
  vpc_id      = var.vpc_id
  tags        = module.label.tags
  revoke_rules_on_delete = true
}

resource "aws_security_group_rule" "egress" {
  count             = var.enabled ? 1 : 0
  description       = "Allow all egress traffic"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = join("", aws_security_group.default.*.id)
  type              = "egress"
}

resource "aws_security_group_rule" "ingress_workers" {
  count                    = var.enabled ? length(var.workers_security_group_ids) : 0
  description              = "Allow the cluster to receive communication from the worker nodes"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  source_security_group_id = var.workers_security_group_ids[count.index]
  security_group_id        = join("", aws_security_group.default.*.id)
  type                     = "ingress"
}

resource "aws_security_group_rule" "ingress_security_groups" {
  count                    = var.enabled ? length(var.allowed_security_groups) : 0
  description              = "Allow inbound traffic from existing Security Groups"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  source_security_group_id = var.allowed_security_groups[count.index]
  security_group_id        = join("", aws_security_group.default.*.id)
  type                     = "ingress"
}

resource "aws_security_group_rule" "ingress_cidr_blocks" {
  count             = var.enabled && length(var.allowed_cidr_blocks) > 0 ? 1 : 0
  description       = "Allow inbound traffic from CIDR blocks"
  from_port         = 0
  to_port           = 65535
  protocol          = "-1"
  cidr_blocks       = var.allowed_cidr_blocks
  security_group_id = join("", aws_security_group.default.*.id)
  type              = "ingress"
}

resource "aws_security_group_rule" "node_ingress_cluster" {
  count             = var.enabled && length(var.allowed_cidr_blocks) > 0 ? 1 : 0
  description       = "Node to node all ports/protocols"
  from_port         = 9443
  to_port           = 9443
  protocol          = "tcp"
  cidr_blocks       = var.allowed_cidr_blocks
  security_group_id = join("", aws_security_group.default.*.id)
  type              = "ingress"
}

resource "aws_cloudwatch_log_group" "default" {
  count             = var.enabled && length(var.enabled_cluster_log_types) > 0 ? 1 : 0
  kms_key_id        = var.kms_key_id
  name              = "/aws/eks/${module.label.id}/cluster"
  retention_in_days = var.cluster_log_retention_period
  tags              = module.label.tags
}

resource "aws_eks_cluster" "default" {
  # checkov:skip=CKV_AWS_58: EKS secrets encryption enabled value comig from chlid module.
  # checkov:skip=CKV_AWS_37: We are taking the values of enabled_cluster_log_types from Child Module.
  count                     = var.enabled ? 1 : 0
  name                      = module.label.id
  tags                      = module.label.tags
  role_arn                  = join("", aws_iam_role.default.*.arn)
  version                   = var.kubernetes_version
  enabled_cluster_log_types = var.enabled_cluster_log_types

  vpc_config {
    security_group_ids      = [join("", aws_security_group.default.*.id)]
    subnet_ids              = var.subnet_ids
    endpoint_private_access = var.endpoint_private_access
    endpoint_public_access  = var.endpoint_public_access
    public_access_cidrs     = var.public_access_cidrs
  }

  dynamic encryption_config {
    for_each = toset(var.cluster_encryption_config)
    content {
      provider {
        key_arn = encryption_config.value["provider_key_arn"]
      }
      resources = encryption_config.value["resources"]
    }
  }  

  depends_on = [
    aws_iam_role_policy_attachment.amazon_eks_cluster_policy,
    aws_iam_role_policy_attachment.amazon_eks_service_policy,
    aws_cloudwatch_log_group.default
  ]
}

# Enabling IAM Roles for Service Accounts in Kubernetes cluster
#
# From official docs:
# The IAM roles for service accounts feature is available on new Amazon EKS Kubernetes version 1.14 clusters,
# and clusters that were updated to versions 1.14 or 1.13 on or after September 3rd, 2019.
#
# https://docs.aws.amazon.com/eks/latest/userguide/enable-iam-roles-for-service-accounts.html
# https://medium.com/@marcincuber/amazon-eks-with-oidc-provider-iam-roles-for-kubernetes-services-accounts-59015d15cb0c
#
resource "aws_iam_openid_connect_provider" "default" {
  count = (var.enabled && var.oidc_provider_enabled) ? 1 : 0
  url   = join("", aws_eks_cluster.default.*.identity.0.oidc.0.issuer)

  client_id_list = ["sts.amazonaws.com"]

  # it's thumbprint won't change for many years
  # https://github.com/terraform-providers/terraform-provider-aws/issues/10104
  thumbprint_list = ["9e99a48a9960b14926bb7f3b02e22da2b0ab7280"]
}

# locals {
#   #create                           = var.enabled ? 1 : 0
#   create_outposts_local_cluster    = length(var.outpost_config) > 0
# }
# data "aws_eks_addon_version" "this" {
#   for_each = { for k, v in var.cluster_addons : k => v if var.enabled && !local.create_outposts_local_cluster }

#   addon_name         = try(each.value.name, each.key)
#   kubernetes_version = coalesce(var.kubernetes_version, aws_eks_cluster.default[0].version)
#   most_recent        = try(each.value.most_recent, null)
# }

# resource "aws_eks_addon" "this" {
#   # Not supported on outposts
#   for_each = { for k, v in var.cluster_addons : k => v if !try(v.before_compute, false) && var.enabled && !local.create_outposts_local_cluster }

#   cluster_name = aws_eks_cluster.default[0].name
#   addon_name   = try(each.value.name, each.key)

#   addon_version               = coalesce(try(each.value.addon_version, null), data.aws_eks_addon_version.this[each.key].version)
#   configuration_values        = try(each.value.configuration_values, null)
#   preserve                    = try(each.value.preserve, true)
#   # resolve_conflicts_on_create = try(each.value.resolve_conflicts_on_create, "OVERWRITE")
#   # resolve_conflicts_on_update = try(each.value.resolve_conflicts_on_update, "PRESERVE")
#   service_account_role_arn    = try(each.value.service_account_role_arn, null)

#   timeouts {
#     create = try(each.value.timeouts.create, var.cluster_addons_timeouts.create, null)
#     update = try(each.value.timeouts.update, var.cluster_addons_timeouts.update, null)
#     delete = try(each.value.timeouts.delete, var.cluster_addons_timeouts.delete, null)
#   }

#   depends_on = [
#     aws_eks_cluster.default,
#   ]

#   tags = module.label.tags
# }

# resource "aws_eks_addon" "before_compute" {
#   # Not supported on outposts
#   for_each = { for k, v in var.cluster_addons : k => v if try(v.before_compute, false) && var.enabled && !local.create_outposts_local_cluster }

#   cluster_name = aws_eks_cluster.default[0].name
#   addon_name   = try(each.value.name, each.key)

#   addon_version               = coalesce(try(each.value.addon_version, null), data.aws_eks_addon_version.this[each.key].version)
#   configuration_values        = try(each.value.configuration_values, null)
#   preserve                    = try(each.value.preserve, true)
#   # resolve_conflicts_on_create = try(each.value.resolve_conflicts_on_create, "OVERWRITE")
#   # resolve_conflicts_on_update = try(each.value.resolve_conflicts_on_update, "PRESERVE")
#   service_account_role_arn    = try(each.value.service_account_role_arn, null)

#   timeouts {
#     create = try(each.value.timeouts.create, var.cluster_addons_timeouts.create, null)
#     update = try(each.value.timeouts.update, var.cluster_addons_timeouts.update, null)
#     delete = try(each.value.timeouts.delete, var.cluster_addons_timeouts.delete, null)
#   }

#   tags = merge(var.tags, try(each.value.tags, {}))
# }