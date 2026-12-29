# 9-2: Refactoring the EC2 + ALB + ASG app into modules (5c)

Same infrastructure as the flat version, split into four local child modules. The root module has no resources: it passes values into each module and reads values back out through module outputs.

```
9-2/
├── 00-providers.tf      # unchanged (backend key 9-2/terraform.tfstate)
├── 01-variables.tf      # same inputs as before
├── 02-main.tf           # four module blocks wired together
├── moved.tf             # flat address -> module address (only matters if the flat version was applied)
├── outputs.tf           # re-exports child outputs
└── modules/
    ├── network/         # VPC, subnets, IGW, route tables, S3 endpoint, optional NAT
    ├── security/        # ALB, app and EICE security groups + rules, Instance Connect Endpoint
    ├── alb/             # ALB, target group, listeners, optional ACM + Route 53
    └── app/             # launch template, user data, ASG, CPU scaling policy
```

## How values flow

| From | Output | To | Input |
|---|---|---|---|
| network | `vpc_id` | security, alb | `vpc_id` |
| network | `public_subnet_ids` | alb | `public_subnet_ids` |
| network | `private_subnet_ids` | app | `private_subnet_ids` (via `values()`) |
| network | `first_private_subnet_id` | security | `eice_subnet_id` |
| security | `alb_sg_id` | alb | `alb_sg_id` |
| security | `app_sg_id` | app | `app_sg_id` |
| alb | `target_group_arn` | app | `target_group_arn` |

`module "app"` also has `depends_on = [module.network]`, because user data needs the S3 endpoint and nothing in the app module references it.

## What I practiced (5c)

- `source = "./modules/..."` local paths, and `terraform init` after adding module blocks
- Passing inputs as module arguments; child variables without defaults are required
- Reading `module.NAME.OUTPUT`; a child value must be an output to be used
- Only root outputs appear in `terraform output`
- Resource addresses like `module.network.aws_vpc.this` in plan and `terraform state list`
- `moved` blocks to refactor without destroy/create
- `depends_on` on a module block

## Run log (Dec 29, 2026)

The flat version was never applied, so this was a fresh build and `moved.tf` had nothing to move (a `moved` block whose `from` isn't in state is skipped).

1. **`terraform init`** installed the four local modules before the provider:
   ```
   Initializing modules...
   - alb in modules/alb
   - network in modules/network
   - app in modules/app
   - security in modules/security
   ```
2. **`terraform validate`**: Success! The configuration is valid.
3. **`terraform plan`**: `Plan: 30 to add, 0 to change, 0 to destroy.` Every address carries its module prefix, e.g. `module.network.aws_vpc.this`, `module.network.aws_subnet.private["us-east-1a"]`, `module.security.aws_security_group.eice[0]`.
   - `module.app.data.aws_ssm_parameter.al2023` showed *will be read during apply (depends on a resource or a module with changes pending)*. That is the `depends_on = [module.network]` on the app module: a module-level depends_on delays the module's data sources until the dependency is applied.
   - HTTPS/DNS resources (count = 0 with no `domain_name`) and the NAT gateway (`enable_nat_gateway = false`) were not planned.
4. **`terraform apply`**: `Apply complete! Resources: 30 added, 0 changed, 0 destroyed.`
   ```
   app_url             = "http://modules-955092449.us-east-1.elb.amazonaws.com"
   asg_name            = "modules-334037edd0733e3d4ab8653f40"
   nat_gateway_enabled = false
   private_subnet_ids  = { "us-east-1a" = "subnet-0c5d...", "us-east-1b" = "subnet-059a..." }
   ```
5. **`terraform state list`**: 32 entries (30 resources + 2 data sources), all under `module.alb`, `module.app`, `module.network` or `module.security`. The root module holds no resources.
6. **`terraform output`**: shows only the six root outputs. Child outputs such as `module.network.vpc_id` and `module.security.alb_sg_id` are used for wiring but never printed, because they aren't re-exported in the root `outputs.tf`.
7. **`terraform destroy`** when done (about $0.06/hour while up).

## Takeaways

- Adding module blocks requires `terraform init`, even for local `./modules/...` paths.
- Resources inside modules are addressed `module.NAME.TYPE.NAME[key]`.
- Inside a child, values come from `var.*` (its own inputs), never from the root's variables. The root reads child values only through `module.NAME.OUTPUT`.
- `terraform output` lists root outputs only.
- `depends_on` on a module block makes the whole module wait, including its data sources.
