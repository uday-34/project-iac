data "aws_partition" "current" {}

resource "aws_iam_role" "eks_node_group" {
  count = var.enabled ? 1 : 0

  name = "${module.eks.eks_cluster_name}-nodegroup"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "eks_node_group_worker_node" {
  count      = var.enabled ? 1 : 0
  role       = aws_iam_role.eks_node_group[0].name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_node_group_cni" {
  count      = var.enabled ? 1 : 0
  role       = aws_iam_role.eks_node_group[0].name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_node_group_ecr_readonly" {
  count      = var.enabled ? 1 : 0
  role       = aws_iam_role.eks_node_group[0].name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_eks_node_group" "default" {
  count = var.enabled ? 1 : 0

  cluster_name    = module.eks.eks_cluster_name
  node_group_name = "${module.eks.eks_cluster_name}-default"
  node_role_arn   = aws_iam_role.eks_node_group[0].arn

  subnet_ids = local.eks_subnet_ids

  version = var.kubernetes_version

  instance_types = [var.worker_instance_type]

  scaling_config {
    min_size     = var.worker_min_size
    desired_size = var.worker_min_size
    max_size     = var.worker_max_size
  }

  tags = merge(
    local.tags,
    {
      "k8s.io/cluster-autoscaler/enabled"                        = "1"
      "k8s.io/cluster-autoscaler/${module.eks.eks_cluster_name}" = "1"
      "kubernetes.io/cluster/${module.eks.eks_cluster_name}"     = "owned"
    }
  )

  depends_on = [
    module.eks,
    aws_iam_role_policy_attachment.eks_node_group_worker_node,
    aws_iam_role_policy_attachment.eks_node_group_cni,
    aws_iam_role_policy_attachment.eks_node_group_ecr_readonly,
    kubernetes_config_map.aws_auth,
  ]
}
