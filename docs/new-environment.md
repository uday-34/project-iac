# Create a new environment (EKS + Keycloak)

This repo is now organized into two Terraform stacks:

- `foundation/`: creates VPC (optional) + EKS cluster + worker nodes, and writes the `aws-auth` ConfigMap.
- `keycloak/`: creates RDS Postgres for Keycloak and installs Keycloak (and prerequisites) via Helm into the EKS cluster created by `foundation/`.

## Critical security note
The current root `terraform.tfvars` contains sensitive values (AWS access keys, SMTP credentials, passwords). Treat them as compromised if this repo was ever shared or committed.

Recommended actions:
- Rotate the exposed AWS access keys and SMTP credentials.
- Move secrets out of `.tfvars` into a secrets manager (AWS Secrets Manager/SSM) or CI secret store.
- Do not commit `terraform.tfvars` files (root `.gitignore` added).

## What the stacks assume
- Each stack uses an S3 backend configured via `-backend-config` (`backend.tf` contains an empty `backend "s3" {}` block).
- Backend locking uses S3 lockfile mode (`use_lockfile = true`). Older DynamoDB locking (`dynamodb_table`) is deprecated by Terraform.
- Providers authenticate via AWS profile + region.
- Kubernetes/Helm access the cluster via `data.aws_eks_cluster` + `data.aws_eks_cluster_auth` (no kubeconfig context required).
- The `keycloak/` stack reads the cluster/VPC/OIDC outputs from `foundation/` using `terraform_remote_state`.

## Step-by-step (recommended)

### 1) Create `foundation` state + tfvars
Create:
- `foundation/envs/<env>/backend.hcl` (copy from `foundation/envs/_template/backend.hcl`)
- `foundation/envs/<env>/terraform.tfvars` (copy from `foundation/envs/_template/terraform.tfvars.example`)

Run:
- `cd foundation`
- `terraform init -reconfigure -backend-config=envs/<env>/backend.hcl`
- `terraform plan -var-file=envs/<env>/terraform.tfvars`
- `terraform apply -var-file=envs/<env>/terraform.tfvars`

### 2) Create `keycloak` state + tfvars
Create:
- `keycloak/envs/<env>/backend.hcl` (copy from `keycloak/envs/_template/backend.hcl`)
- `keycloak/envs/<env>/terraform.tfvars` (copy from `keycloak/envs/_template/terraform.tfvars.example`)

In `keycloak/envs/<env>/terraform.tfvars`, set:
- `foundation_state_bucket` and `foundation_state_key` to point at the **foundation** state you created.

Run:
- `cd keycloak`
- `terraform init -reconfigure -backend-config=envs/<env>/backend.hcl`
- `terraform plan -var-file=envs/<env>/terraform.tfvars`
- `terraform apply -var-file=envs/<env>/terraform.tfvars`

## Notes
- If `foundation/` is creating the VPC, set `create_vpc = true`.
- If you want to reuse an existing VPC/subnets, set `create_vpc = false` and provide `vpc_id` + `subnet_ids` in `foundation` tfvars.
