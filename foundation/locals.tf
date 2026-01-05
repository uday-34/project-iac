locals {
  default_tags = {
    name = "${var.name}-${var.stage}-infra"
  }

  tags = merge(local.default_tags, var.tags)

  # Stable cluster name derived from inputs. This matches the naming convention
  # used by the EKS module's label (name/namespace/stage + "cluster").
  eks_cluster_name = lower(join(var.delimiter, compact([
    var.cluster_name,
    var.namespace,
    var.stage,
    "cluster",
  ])))

  vpc_id = var.use_vpc_remote_state ? data.terraform_remote_state.vpc[0].outputs.vpc_id : var.vpc_id

  eks_subnet_ids = var.use_vpc_remote_state ? data.terraform_remote_state.vpc[0].outputs.private_subnet_ids : var.subnet_ids

  public_subnet_ids = var.use_vpc_remote_state ? data.terraform_remote_state.vpc[0].outputs.public_subnet_ids : var.public_subnet_ids

  vpc_cidr_block = var.use_vpc_remote_state ? data.terraform_remote_state.vpc[0].outputs.vpc_cidr_block : var.vpc_cidr_block
}
