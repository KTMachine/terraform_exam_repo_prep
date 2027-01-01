# 10-1: Refactoring Terraform Configurations: Making Code Dynamic and Reusable

In this lab I removed hardcoded values from a VPC configuration. Names, CIDRs and tags come from input variables, and region, account and Availability Zone come from data sources, so the same code can run in any account, region or environment without edits.

## What gets built

| Resource | Name tag | Dynamic parts |
|---|---|---|
| `aws_vpc.production` | `<environment>-vpc` | `var.vpc_cidr`, region + account ID tags from data sources |
| `aws_subnet.private` | `<environment>-private-subnet` | `var.subnet_cidr`, first available AZ |
| `aws_route_table.private` | `<environment>-route-table` | region tag |

Plus three data sources, all read-only:

| Data source | Used for |
|---|---|
| `aws_availability_zones.available` | `names[0]` picks the first AZ instead of hardcoding `us-east-1a` |
| `aws_region.current` | Region tag and the `account_info` output |
| `aws_caller_identity.current` | `account_id` for the AccountID tag and output |

## Inputs

| Variable | Default | Used for |
|---|---|---|
| `region` | `us-east-1` | Provider region |
| `lab` | `New Years` | `Project` tag (also in the provider's `default_tags`) |
| `environment` | `testing` | Name prefix + `Environment` tag (I ran it as `development`) |
| `vpc_cidr` | `172.16.0.0/16` | VPC CIDR |
| `subnet_cidr` | `172.16.1.0/24` | Subnet CIDR |

## Run log (Jan 1, 2027)

1. **`terraform init`** failed on a bad type constraint:
   ```
   Error: Invalid type specification
     on 01-variables.tf line 11, in variable "lab":
     11:   type = name
   The keyword "name" is not a valid type specification.
   ```
   Fix: `type = string`. Valid types are `string`, `number`, `bool`, `list()`, `set()`, `map()`, `object()`, `tuple()` and `any`. Terraform validates the config before it installs providers, so a typo like this stops init.
2. **`terraform init`** again: installed hashicorp/aws v6.75.0 and created `.terraform.lock.hcl`.
3. **`terraform fmt`** reformatted `01-variables.tf` and `02-main.tf`.
4. **`terraform plan`**: 3 to add. All three data sources were read at plan time, so the plan already showed real values (`us-east-1a`, the account ID, `us-east-1`).
5. **`terraform apply`**: 3 added. Outputs: `vpc_id`, `subnet_id`, `availability_zone = "us-east-1a"`, `account_info = "<ACCOUNT_ID> (us-east-1)"`.
6. **`terraform apply`** again: *No changes. Your infrastructure matches the configuration.* The code is idempotent.
7. **`terraform show`** listed the three data sources and three resources from state, including the computed AZ ID (`use1-az6`) and tags.
8. **`terraform destroy`**: 3 destroyed. (`terraform destory` first: Terraform suggests the closest command.)

## Warning: deprecated attribute

```
Warning: Deprecated value used
  on 02-main.tf line 24: Region = data.aws_region.current.name
name is deprecated. Use region instead.
```
AWS provider v6 renamed `data.aws_region.current.name` to `data.aws_region.current.region`. A warning doesn't stop plan or apply, but the attribute will go away in a future major version.

## Cleanup to do

- [x] **Backend key:** changed from `9-2/terraform.tfstate` (copied from 9-2) to `10-1/terraform.tfstate`, then `terraform init -reconfigure` ("Successfully configured the backend \"s3\""). Two configs sharing one key share one state: if 9-2 had still been deployed, this plan would have tried to destroy it. `-reconfigure` fit here because state was empty after destroy, so there was nothing to migrate.
- [ ] Replace `data.aws_region.current.name` with `.region` (4 places, including `outputs.tf`).
- [ ] Remove `Project` and `ManagedBy` from resource tags. The provider's `default_tags` already adds them.
- [ ] Remove the unused `project_name` variable.
- [ ] Rename `aws_vpc.production` (it runs as development), e.g. `aws_vpc.main`. Use a `moved` block if it's deployed at the time.
- [ ] The route table has no `aws_route_table_association`, so the subnet still uses the VPC's main route table.

## Takeaways

- Data sources replace hardcoded region, account and AZ values, and are read during plan.
- `type` takes a type keyword, never a name.
- Running apply twice with no changes proves the config is idempotent.
- Every configuration needs its own state key.
- Deprecation warnings don't block runs, but fix them before the next provider major version.
