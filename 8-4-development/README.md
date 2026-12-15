# 8-4-development: state, data sources and CLI

Practice lab for the Terraform Associate 004 exam, based on
[Bryan Krausen's Lab 05](https://github.com/btkrausen/terraform-associate-labs/blob/main/labs/lab_05_working_with_state_data_sources_and_cli/aws.md).

`8-4/` plays the main environment (VPC, public and private subnets, internet gateway, route tables, security group).
This folder is a separate development environment: a VPC and one subnet whose tags are built from data sources.
Each folder is its own root module, with its own state, lock file and provider version.

Tested with Terraform 1.17.1 and AWS provider 6.75.0 in `us-east-1`. Account IDs below are replaced with `123456789012`.

## Files

| File | What it does |
| --- | --- |
| `00-providers.tf` | AWS provider `~> 6.0`, `default_tags` for `Project` and `Managed_By` |
| `01-variables.tf` | `vpc_cidr` (172.16.0.0/16) and `subnet_cidr` (172.16.1.0/24) |
| `02-data.tf` | Data sources: `aws_availability_zones`, `aws_region`, `aws_caller_identity` |
| `03-main.tf` | `aws_vpc.development` and `aws_subnet.development`, tagged from the data sources |
| `outputs.tf` | Five outputs; `account_id` and `combined_info` are marked `sensitive` |

## Run it

```bash
terraform fmt
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

## What I saw

**Data sources are read at plan time.** They were read before the plan was built, so real values appeared in it:

```text
data.aws_region.current: Read complete after 0s [id=us-east-1]
data.aws_caller_identity.current: Read complete after 0s [id=123456789012]
data.aws_availability_zones.available: Read complete after 1s [id=us-east-1]
...
+ tags = {
    + "Account"   = "123456789012"
    + "CreatedBy" = "123456789012-us-east-1"
    + "Region"    = "us-east-1"
  }
+ id = (known after apply)
```

IDs that AWS assigns, such as `id` and `vpc_id`, stay `(known after apply)`.

**`default_tags` show up in `tags_all`, not `tags`.**

```text
tags_all = {
  "Environment" = "development"
  "Managed_By"  = "Terraform"           # from default_tags
  "Name"        = "development-vpc"
  "Project"     = "terraform-exam-prep" # from default_tags
}
```

**Data sources live in state too.**

```text
$ terraform state list
data.aws_availability_zones.available
data.aws_caller_identity.current
data.aws_region.current
aws_subnet.development
aws_vpc.development
```

`terraform state show` needs exactly one address. A for_each address needs single quotes so the shell keeps the inner double quotes:

```bash
terraform state show 'aws_subnet.this["public"]'
```

**Sensitive outputs are hidden, not secret.**

| Command | `account_id` shows |
| --- | --- |
| `terraform output` | `<sensitive>` |
| `terraform output account_id` | `"123456789012"` |
| `terraform output -raw combined_info` | `123456789012-us-east-1` (no quotes, no newline; zsh prints `%` after it) |
| `terraform output -json` | the value, plus `"sensitive": true` |

The value is still stored in plain text in `terraform.tfstate`, which is why state stays out of Git.

**Destroy runs in reverse dependency order.** In `8-4/`, Terraform removed the route table associations and security group first, then the subnets and route tables, then the internet gateway, and the VPC last. I destroyed development first, then 8-4, so nothing in one environment was left pointing at the other.

## Exam points this lab covers

| Topic | What to remember | Drill |
| --- | --- | --- |
| Data sources | Read-only lookups, referenced as `data.TYPE.NAME.ATTR`, read at plan time, stored in state | 4a |
| Sensitive outputs | Hidden in plain `terraform output` and plan output. Shown by `output NAME`, `-raw` and `-json`. Still plain text in state | 4c, 4h |
| `terraform state list` / `show` | Read-only ways to inspect state. Quote for_each addresses in the shell | Domain 7 |
| `default_tags` | Provider-level tags applied to every resource. `tags_all` shows the merged result | 2b |
| Separate root modules | Each working directory has its own state, lock file and provider versions | 2d, 6 |
| Destroy order | `plan -destroy` previews it. Destroy anything that depends on another environment first | Domain 3 |

## Cleanup

```bash
terraform plan -destroy
terraform destroy          # here first
cd ../8-4 && terraform destroy
terraform state list       # empty in both folders
```

Result: 2 resources destroyed here, 9 in `8-4/`.
