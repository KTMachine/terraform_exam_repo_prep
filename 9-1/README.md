# 9-1: Migrating State to a Remote S3 Backend with State Locking

In this lab, I am migrating Terraform state from the local backend to a remote S3 backend with native state locking enabled. I will inspect the local state file, provision a state bucket, migrate state with `terraform init -migrate-state`, strand and repair a state lock with `terraform force-unlock`, and migrate state back to local before cleaning up.

## What gets built

| Resource | Name | Why |
|---|---|---|
| `aws_s3_bucket.state` | `lab-tf-state-<ACCOUNT_ID>` | Holds the remote state (`force_destroy = true` for lab cleanup) |
| `aws_s3_bucket_versioning.state` | | Keeps old state versions for recovery |
| `aws_vpc.main` | `lab-vpc` (10.0.0.0/16) | Sample infrastructure to track in state |
| `aws_subnet.app` | `lab-subnet` (10.0.1.0/24) | Sample infrastructure |
| `aws_security_group.app` | `lab-app-sg` | Sample infrastructure, used for the change after unlocking |

Region: us-east-1. Provider: hashicorp/aws ~> 6.0 (6.75.0). Terraform 1.17.1.

## Steps

1. **Local state first.** `terraform init`, `plan`, `apply` (5 resources). Confirmed `terraform.tfstate` on disk and `terraform state list`.
2. **Add the backend.**
   ```hcl
   terraform {
     backend "s3" {
       bucket       = "lab-tf-state-<ACCOUNT_ID>"
       key          = "9-1/terraform.tfstate"
       region       = "us-east-1"
       use_lockfile = true   # native S3 locking, no DynamoDB
     }
   }
   ```
   `terraform plan` refused to run: *Backend initialization required*.
3. **Migrate.** `terraform init -migrate-state` and answered `yes` to copy local state into S3. Verified with `terraform state list`, `terraform state pull`, and a `plan` showing **No changes**. Removed the old local `terraform.tfstate`.
4. **Strand a lock.** Started a plan in the background and killed it mid-run:
   ```bash
   terraform plan > /dev/null 2>&1 &
   sleep 2 && kill -9 $!
   ```
   The next `plan` failed with `412 PreconditionFailed` while acquiring the lock. The lock is the `9-1/terraform.tfstate.tflock` object in the bucket, and the error prints its Lock ID.
5. **Repair it.** `terraform force-unlock <LOCK_ID>`, then `plan` worked again. Added a `Purpose` tag to the security group and applied it (1 changed) to prove writes go through the remote backend.
6. **Migrate back and clean up.** See the correct order below. I got this step wrong the first time.

## Errors I hit and how I fixed them

| Error | Cause | Fix |
|---|---|---|
| Duplicate required providers configuration / Duplicate provider configuration | `terraform {}` with `required_providers` and `provider "aws"` were in both `00-providers.tf` and `03-s3_backend.tf` | A module may have only one `required_providers` block and one default provider config. Kept them in `00-providers.tf` only. |
| Backend initialization required | Added a `backend` block after state already existed locally | Run `terraform init -migrate-state` (copy state) or `-reconfigure` (start fresh) |
| Variables not allowed (`region = var.aws_region` in the backend) | Backend blocks are read before variables exist | Use literal values, or partial config with `terraform init -backend-config=...` |
| Error acquiring the state lock (412 PreconditionFailed) | The killed plan left its `.tflock` file behind | `terraform force-unlock <LOCK_ID>`, only when sure nobody else is running |
| Second `init -migrate-state` asked nothing | The `backend "s3"` block was still in the config, so there was nothing to migrate | Remove or comment out the backend block first |
| Failed to save state: NoSuchBucket, state written to `errored.tfstate` | The state bucket was deleted while it still held this config's state | Retry the write with `terraform state push errored.tfstate`, or confirm in the console that everything is gone |
| Error releasing the state lock (404) | Same cause: the lock file lived in the deleted bucket | Nothing left to unlock once the bucket is gone |
| Stale backend after the bucket was gone | `.terraform/terraform.tfstate` still pointed at the S3 backend | `terraform init -reconfigure` |

## Correct teardown order

The bucket that stores the state is managed by the same config, so the state has to leave the bucket before the bucket is destroyed.

1. Delete or comment out the `backend "s3"` block.
2. `terraform init -migrate-state` and answer `yes` to copy state back to local.
3. Check that `terraform.tfstate` is back on disk and `terraform state list` shows everything.
4. `terraform destroy`.

## Key takeaways

- Backend blocks take literal values only. Anything dynamic goes through `-backend-config`.
- `-migrate-state` copies existing state to the new backend. `-reconfigure` ignores existing state and just sets up the backend.
- `use_lockfile = true` gives S3 native locking with a `.tflock` object. DynamoDB locking is deprecated.
- `force-unlock` needs the Lock ID and only removes the lock. It never touches the state itself.
- If Terraform can't save state, it writes `errored.tfstate`. Push that file back with `terraform state push` before you run anything else.
- Don't destroy a state bucket from the same config whose state lives in it, unless you migrate the state out first.
