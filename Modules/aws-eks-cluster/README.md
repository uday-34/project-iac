# terraform-aws-eks-cluster 

Terraform module to provision an [EKS](https://aws.amazon.com/eks/) cluster on AWS.


---


## Introduction

The module provisions the following resources:

- EKS cluster of master nodes that can be used together with the [aws-eks-workers](https://www.inadev.net/scm/projects/DT/repos/aws-eks-workers/browse) module to create a full-blown cluster
- IAM Role to allow the cluster to access other AWS services
- Security Group which is used by EKS workers to connect to the cluster and kubelets and pods to receive communication from the cluster control plane (see [aws-eks-workers](https://www.inadev.net/scm/projects/DT/repos/aws-eks-workers/browse))
- The module generates `kubeconfig` configuration to connect to the cluster using `kubectl`

**IMPORTANT Note:** 
A directory called `ignore` required into roo module path. Auth config file will be save under this directory
## Usage


**IMPORTANT:** The `master` branch is used in `source` just as an example. In your code, do not pin to `master` because there may be breaking changes between releases.
Instead pin to the release tag (e.g. `?ref=tags/x.y.z`) of one of our [latest releases](https://www.inadev.net/wiki/display/ESF/AWS-EKS-Cluster).



Module usage examples:

```hcl
module "vpc" {
  source     = "git::ssh://git@www.inadev.net:7999/dt/aws-vpc.git?ref=master"
  namespace  = var.namespace
  name       = "vpc"
  stage      = var.stage
  cidr_block = var.cidr_block
}

locals {
  public_cidr_block  = cidrsubnet(module.vpc.vpc_cidr_block, 1, 0)
  private_cidr_block = cidrsubnet(module.vpc.vpc_cidr_block, 1, 1)
}

module "public_subnets" {
  source              = "git::ssh://git@www.inadev.net:7999/dt/aws-multi-az-vpc-subnets.git?ref=master"
  namespace           = var.namespace
  stage               = var.stage
  name                = "public"
  availability_zones  = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d", "us-east-1f"]
  vpc_id              = module.vpc.vpc_id
  cidr_block          = local.public_cidr_block
  type                = "public"
  igw_id              = module.vpc.igw_id
  nat_gateway_enabled = "true"
  tags                = {"kubernetes.io/role/elb" = "1", "kubernetes.io/cluster/${module.eks_cluster.eks_cluster_name}" = "shared"}
}

 module "private_subnets" {
  source = "git::ssh://git@www.inadev.net:7999/dt/aws-multi-az-vpc-subnets.git?ref=master"
  namespace           = var.namespace
  stage               = var.stage
  name                = "private"
  availability_zones  = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d", "us-east-1f"]
  vpc_id              = module.vpc.vpc_id
  cidr_block          = local.private_cidr_block
  type                = "private"
  az_ngw_ids          = module.public_subnets.az_ngw_ids
  tags                = {"kubernetes.io/role/internal-elb" = "1", "kubernetes.io/cluster/${module.eks_cluster.eks_cluster_name}" = "shared"}
}

module "eks_workers" {
  source                             = "git::ssh://git@www.inadev.net:7999/dt/aws-eks-workers.git?ref=master"
  namespace                          = var.namespace
  stage                              = var.stage
  name                               = var.name
  tags                               = var.tags
  instance_type                      = var.instance_type
  vpc_id                             = module.vpc.vpc_id
  subnet_ids                         = module.private_subnets.az_subnet_ids
  health_check_type                  = var.health_check_type
  key_name                           = var.ec2_keypair
  min_size                           = 1
  max_size                           = 2
  wait_for_capacity_timeout          = 0
  cluster_name                       = module.eks_cluster.eks_cluster_name
  cluster_endpoint                   = module.eks_cluster.eks_cluster_endpoint
  cluster_certificate_authority_data = module.eks_cluster.eks_cluster_certificate_authority_data
  cluster_security_group_id          = module.eks_cluster.security_group_id
  # Auto-scaling policies and CloudWatch metric alarms
  autoscaling_policies_enabled           = true
  cpu_utilization_high_threshold_percent = 70
  cpu_utilization_low_threshold_percent  = 69
}

module "eks_cluster" {
  source                       = "git::ssh://git@www.inadev.net:7999/dt/aws-eks-cluster.git?ref=master"
  namespace                    = var.namespace
  region                       = var.region
  aws_profile                  = var.aws_profile
  stage                        = var.stage
  name                         = var.name
  tags                         = var.tags
  vpc_id                       = module.vpc.vpc_id
  subnet_ids                   = module.public_subnets.az_subnet_ids
  workers_security_group_ids   = [module.eks_workers.security_group_id]
  workers_role_arns            = [module.eks_workers.workers_role_arn]
  }

output "config_map_aws_auth" {
  value = "${module.eks_cluster.config_map_aws_auth}"
}

output "kubeconfig" {
  value = "${module.eks_cluster.kubeconfig}"
}
```

## Makefile Targets
```
Available targets:

  help                                Help screen
  help/all                            Display help for all targets
  help/short                          This help short screen
  lint                                Lint terraform code

```
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|:----:|:-----:|:-----:|
| allowed_cidr_blocks | List of CIDR blocks to be allowed to connect to the EKS cluster | list(string) | `<list>` | no |
| allowed_security_groups | List of Security Group IDs to be allowed to connect to the EKS cluster | list(string) | `<list>` | no |
| apply_config_map_aws_auth | Whether to generate local files from `kubeconfig` and `config-map-aws-auth` templates and perform `kubectl apply` to apply the ConfigMap to allow worker nodes to join the EKS cluster | bool | `true` | no |
| associate_public_ip_address | Associate a public IP address with an instance in a VPC | bool | `true` | no |
| attributes | Additional attributes (e.g. `1`) | list(string) | `<list>` | no |
| delimiter | Delimiter to be used between `name`, `namespace`, `stage`, etc. | string | `-` | no |
| enabled | Whether to create the resources. Set to `false` to prevent the module from creating any resources | bool | `true` | no |
| enabled_cluster_log_types | A list of the desired control plane logging to enable. For more information, see https://docs.aws.amazon.com/en_us/eks/latest/userguide/control-plane-logs.html. Possible values [`api`, `audit`, `authenticator`, `controllerManager`, `scheduler`] | list(string) | `<list>` | no |
| endpoint_private_access | Indicates whether or not the Amazon EKS private API server endpoint is enabled. Default to AWS EKS resource and it is false | bool | `false` | no |
| endpoint_public_access | Indicates whether or not the Amazon EKS public API server endpoint is enabled. Default to AWS EKS resource and it is true | bool | `true` | no |
| kubeconfig_path | The path to `kubeconfig` file | string | `~/.kube/config` | no |
| kubernetes_version | Desired Kubernetes master version. If you do not specify a value, the latest available version is used | string | `1.14` | no |
| map_additional_aws_accounts | Additional AWS account numbers to add to `config-map-aws-auth` ConfigMap | list(string) | `<list>` | no |
| map_additional_iam_roles | Additional IAM roles to add to `config-map-aws-auth` ConfigMap | object | `<list>` | no |
| map_additional_iam_users | Additional IAM users to add to `config-map-aws-auth` ConfigMap | object | `<list>` | no |
| name | Solution name, e.g. 'app' or 'cluster' | string | - | yes |
| namespace | Namespace, which could be your organization name, e.g. 'eg' or 'cp' | string | `` | no |
| region | AWS Region | string | - | yes |
| aws_profile | AWS Profile which has AWS resource access permission | string | - | yes |
| stage | Stage, e.g. 'prod', 'staging', 'dev', or 'test' | string | `` | no |
| subnet_ids | A list of subnet IDs to launch the cluster in | list(string) | - | yes |
| tags | Additional tags (e.g. `map('BusinessUnit`,`XYZ`) | map(string) | `<map>` | no |
| vpc_id | VPC ID for the EKS cluster | string | - | yes |
| workers_role_arns | List of Role ARNs of the worker nodes | list(string) | - | yes |
| workers_security_group_ids | Security Group IDs of the worker nodes | list(string) | - | yes |
| additional_iam_master_user | list of addition user who needs to have kubctl admin access. IAM user must be existed. (e.g- ["cghosh"] ) | list(string) | [] | no |

## Outputs

| Name | Description |
|------|-------------|
| eks_cluster_arn | The Amazon Resource Name (ARN) of the cluster |
| eks_cluster_certificate_authority_data | The Kubernetes cluster certificate authority data |
| eks_cluster_endpoint | The endpoint for the Kubernetes API server |
| eks_cluster_id | The name of the cluster |
| eks_cluster_version | The Kubernetes server version of the cluster |
| security_group_arn | ARN of the EKS cluster Security Group |
| security_group_id | ID of the EKS cluster Security Group |
| security_group_name | Name of the EKS cluster Security Group |
| config_map_aws_auth | Content of AWS Auth |
| kubeconfig | Content of kube config |