# 8-4-sensitive: sensitive vs ephemeral vs write-only

Terraform Associate 004, objective 4h. The same kind of secret goes through four routes, then the state and the plan file are searched for each one.

| Route | File | In plan file | In state |
| --- | --- | --- | --- |
| `sensitive = true` variable → normal `value` | `02-sensitive.tf` | Yes | Yes |
| `random_password` resource → normal `value` | `02-sensitive.tf` | Yes | Yes (`"result"` in plain text) |
| `ephemeral "random_password"` → write-only `value_wo` | `03-ephemeral.tf` | No | No |
| `ephemeral = true` variable → write-only `value_wo` | `03-ephemeral.tf` | No | No |

Four free SecureString parameters in SSM Parameter Store (standard tier, `aws/ssm` key), us-east-1. Terraform 1.17.1, AWS provider 6.75.0, random 3.9.1. Applied and destroyed Dec 18, 2026.

## Run it

```bash
read -rs TF_VAR_db_password; export TF_VAR_db_password   # 12+ characters
read -rs TF_VAR_api_token; export TF_VAR_api_token
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

Secrets come from `TF_VAR_` environment variables, never from a committed `.tfvars` file.

## What I saw

**sensitive only hides values from the screen.** The plan shows `(sensitive value)` for every secret and `(write-only attribute)` for `value_wo`. `terraform output` prints `db_password = <sensitive>`, but `terraform output db_password`, `-raw` and `-json` all print the real value.

**The generated password is in state in plain text:**

```text
terraform state pull | grep '"result"'
            "result": "<20-character password>",
```

**The write-only password is in AWS but not in state.** I read it back with `aws ssm get-parameter --with-decryption` and searched state for it: 0 matches. `terraform state show` lists:

```text
has_value_wo     = true
value            = (sensitive value)
value_wo         = (write-only attribute)
value_wo_version = 1
```

**An ephemeral variable set at plan has to be set again at apply.** Applying the saved plan without `TF_VAR_api_token`:

```text
Error: No value for required variable

The ephemeral input variable "api_token" was set during the plan phase, and
so must also be set during the apply phase.
```

**Rotating a write-only value needs the version bump.** A plain `terraform plan` gives "No changes", even though the ephemeral resource made a new password. `terraform apply -var='db_password_version=2'` plans one update in place:

```text
~ has_value_wo     = true -> (known after apply)
~ value_wo_version = 1 -> 2
```

The `db_password_wo_version` output still read 1 straight after that apply. The SSM version showed 2 on the next refresh, in the destroy plan.

## Errors Terraform refuses

| Change | Error |
| --- | --- |
| Remove `sensitive = true` from `output "db_password"` | Output refers to sensitive values |
| `value = var.api_token` instead of `value_wo` | Invalid use of ephemeral value: "value" is not a write-only attribute and must be persisted to state |
| Normal output with `value = var.api_token` | Ephemeral value not allowed |
| Same output with `ephemeral = true` | Ephemeral outputs are not allowed in context of a root module |

## Gotcha: grep can miss a secret that is there

My first `terraform state pull | grep -c "$TF_VAR_db_password"` returned 0, even though the classic parameter stores that password in state. Terraform writes JSON with Go's encoder, which escapes `&`, `<` and `>` as `\u0026`, `\u003c` and `\u003e`. My password had a `&` in it, so the raw text never matched. Decode the JSON before searching:

```bash
terraform state pull | jq -r '.resources[] | select(.name=="db_password_classic") | .instances[0].attributes.value'
```

That prints the password. A grep with 0 matches only proves something when the secret has no `&`, `<` or `>` in it.

## Cleanup

```bash
terraform destroy -var='db_password_version=2'   # 5 destroyed
rm tfplan
unset TF_VAR_db_password TF_VAR_api_token WO
```

A saved plan holds the sensitive password in plain text, so `tfplan` is in `.gitignore` along with state.
