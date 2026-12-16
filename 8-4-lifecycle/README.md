# 8-4-lifecycle: lifecycle rules and custom conditions

Practice lab for Terraform Associate 004, objectives **4f** (lifecycle meta-argument) and **4g** (custom conditions).
It builds a small set of free AWS resources in `us-east-1`, then changes them on purpose to see how each rule changes the plan.

| File | What it holds |
|---|---|
| `00-providers.tf` | AWS provider `~> 6.0`, `default_tags` (Project, Managed_By, Lab) |
| `01-variables.tf` | `vpc_cidr`, `sg_description`, `config_version`, `subnet_az`, plus 2 `validation` blocks |
| `02-network.tf` | VPC (`prevent_destroy` + postcondition), subnet (`ignore_changes` + precondition) |
| `03-security.tf` | Security group (`name_prefix` + `create_before_destroy`) |
| `04-config.tf` | `terraform_data` trigger, SSM parameter with `replace_triggered_by`, SSM parameter with `ignore_changes = [value]` |
| `05-conditions.tf` | AZ data source with a postcondition, `check` block with a scoped data source |
| `outputs.tf` | `vpc_id`, `security_group_id` (with an output precondition), `app_config_version` |

Resources: VPC, subnet, security group, 2 SSM parameters (Standard tier), `terraform_data`. **Cost: $0.**

## Run

```bash
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan      # 6 added
```

## Results

### 1. create_before_destroy

I changed `sg_description` from "Web traffic v1" to "Web traffic v2". `description` forces a new security group.

| Lifecycle block | Plan symbol | Order |
|---|---|---|
| `create_before_destroy = true` | `+/- create replacement and then destroy` | New SG first, then old SG removed |
| Commented out | `-/+ destroy and then create replacement` | Default: old SG removed first |

On apply, the new group was created, then the old one was removed as a **deposed object**:

```
aws_security_group.web: Creation complete after 3s [id=sg-0c876b66680c2bc9a]
aws_security_group.web (deposed object 3c7ddd72): Destroying... [id=sg-0a68652abf450a5e2]
```

`name_prefix` is what makes this work. A fixed `name` would clash, because two groups with the same name can't exist at the same time.

### 2. prevent_destroy

- `terraform plan -destroy` listed all 6 resources, then failed with `Error: Instance cannot be destroyed` on `aws_vpc.lab`.
- I changed `vpc_cidr` to `172.21.0.0/16`. `cidr_block` forces replacement, and the plan failed with the same error. **prevent_destroy blocks replacements too, not just destroy.**
- I reverted the CIDR afterward.

### 3. ignore_changes

`ignore_changes = [tags["Owner"]]` on the subnet:

| Change | Plan |
|---|---|
| Owner tag changed in code | No changes |
| Owner tag changed to "console" in the AWS console | No changes (drift ignored) |
| Name tag changed to "Lab" in the console | `~ update in-place`: `"Name" = "Lab" -> "lifecycle-subnet"` |

Only the listed key is ignored. Every other tag is still managed. Ignored changes made in code also don't apply until the resource is recreated.

### 4. replace_triggered_by

`aws_ssm_parameter.app_config` has `replace_triggered_by = [terraform_data.config_version]`.

I changed `config_version` from `v1` to `v2`:

```
terraform_data.config_version will be updated in-place   input = "v1" -> "v2"
Plan: 1 to add, 2 to change, 1 to destroy.
```

`terraform_data` is updated in place, and that update triggers the replacement of the SSM parameter. (The second "change" was the subnet's Name tag being set back after the console edit in step 3.)

I compared it with a one-off manual replacement:

```bash
terraform apply -replace=aws_ssm_parameter.app_config   # "will be replaced, as requested"
```

| | replace_triggered_by | -replace |
|---|---|---|
| Lives in | Code (lifecycle block) | One CLI run |
| Fires | Every time the referenced object changes | Only when you run it |

`app_config_version` stayed `1` after both replacements. A new SSM parameter starts again at version 1, so the `Destroying...` / `Creating...` lines are the proof, not the version number.

### 5. Custom conditions (4g)

| Test | Result |
|---|---|
| `-var='vpc_cidr=172.20.0.0/24'` | `Invalid value for variable`: "vpc_cidr must be a valid /16 CIDR block" |
| `-var='config_version=version-3'` | `Invalid value for variable`: "config_version must look like v1, v2, v3." |
| `-var='subnet_az=us-east-1z'` | `Resource precondition failed`: names is a list of 6, us-east-1z isn't in it |
| AZ postcondition set to `>= 10` | `Resource postcondition failed`: `self.names` is a list of 6. It failed **during plan**, because data sources are read at plan time |
| Normal plan and apply | Passed. The output precondition (SG has ingress) and the check block passed |

Validation fails first, before any data is read. Preconditions and postconditions are errors that stop the run. A failed `check` assert is only a warning.

## Cleanup

1. `terraform plan -destroy` failed on `prevent_destroy`, as expected.
2. Commented out `prevent_destroy = true` and kept the postcondition.
3. `terraform destroy`: **6 destroyed.** The VPC went last because everything else depends on it.
4. `terraform state list` returned nothing.

## Exam points

| Rule | What it does | Plan shows | Watch out for |
|---|---|---|---|
| `create_before_destroy` | On a forced replacement, creates the new object before destroying the old one | `+/-` | Unique names clash, so use `name_prefix`. The default is `-/+` |
| `prevent_destroy` | Fails any plan that would destroy the resource, including replacements | An error, not a plan | Doesn't stop `terraform destroy` once removed, or console deletes |
| `ignore_changes` | After creation, stops planning updates for the listed attributes | No changes for those | Map keys need `tags["Owner"]`. `all` ignores everything |
| `replace_triggered_by` | Replaces this resource when a referenced resource or attribute changes | `replaced due to changes in replace_triggered_by` | Takes resource references, not variables. Use `terraform_data` to watch a variable |

All four go in a `lifecycle` block inside a resource. `depends_on` is a top-level meta-argument, not a lifecycle setting.

| Condition | Where it goes | When it's checked | If it fails |
|---|---|---|---|
| `validation` | Inside a `variable` block | First, before anything is read | Error. Can only refer to its own variable |
| `precondition` | `lifecycle` of a resource or data source, or inside an `output` | Before the resource is planned, or before the output is saved | Error |
| `postcondition` | `lifecycle` of a resource or data source. Can use `self` | Data source: during plan. Resource: after apply | Error |
| `check` with `assert` | Top level, with an optional scoped data source | End of every plan and apply | Warning only. The run continues |
