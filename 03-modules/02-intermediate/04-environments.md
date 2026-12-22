# Environments: folders or workspaces

Run the same modules as `dev` and `prod`, and choose how to keep the two apart.

## Learning objectives

- Create two environments from one module, each with its own state.
- Do the same with workspaces, and list the risks.
- Explain how a module change should travel from `dev` to `prod`.

## Explanation

Environments should be **the same where it matters and different where it must be**: the same modules, with other sizes, names,
and ports. And a mistake in `dev` must not be able to touch `prod`. There are two common ways.

| | One folder per environment | Workspaces |
| --- | --- | --- |
| Code | A small root module for each environment | One root module for all |
| State | One per folder, can use different backends and credentials | One per workspace, in the **same** backend |
| Which environment am I in? | The folder you are in | Hidden: `terraform workspace show` |
| Different module versions | Yes: `dev` can test v2 while `prod` stays on v1 | No: all use the same code |
| Cost | A little repeated code | Values looked up by workspace name |
| Good for | `dev`, `staging`, `prod` | Short-lived copies, such as one per pull request |

**Recommendation:** folders for environments that last. The repeated code is a few lines, and in return you can always see where you
are, and give `prod` its own access rights. HashiCorp's documentation also advises against workspaces when environments need separate
credentials or access control.

## Example: folders

```text
examples/
├── modules/shop/            the whole shop, written once
└── environments/
    ├── dev/main.tf          port 8080
    └── prod/main.tf         port 8090, more memory
```

Each environment only says what is different. This is all of `prod` besides the usual `terraform` and `provider` blocks:

```hcl
module "shop" {
  source = "../../modules/shop"

  environment    = "prod"
  web_port       = 8090
  web_memory_mib = 256
}
```

`-chdir` runs Terraform in another folder:

```bash
cd 03-modules/02-intermediate/examples/environments
terraform -chdir=dev init
terraform -chdir=dev apply
terraform -chdir=prod init
terraform -chdir=prod apply
docker ps --format '{{.Names}} {{.Ports}}' | sort
```

```text
lele-shop-dev-db 5432/tcp
lele-shop-dev-web 0.0.0.0:8080->8080/tcp
lele-shop-prod-db 5432/tcp
lele-shop-prod-web 0.0.0.0:8090->8080/tcp
```

Two complete shops, side by side. Each folder has its own `terraform.tfstate`, so `terraform -chdir=dev destroy` cannot reach
`prod`.

### A change in the module reaches both

Change `size=16m` to `size=32m` in `examples/modules/web/main.tf`, and plan both:

```bash
terraform -chdir=dev plan
terraform -chdir=prod plan
```

```text
  # module.shop.module.web.docker_container.this will be updated in-place
Plan: 0 to add, 1 to change, 0 to destroy.
```

You get the same result twice. With a local path, the change waits in **every** environment, and the next person who applies `prod` for some
other reason will roll it out too. With a versioned source, as in [lesson 3](03-module-sources-and-git-versions.md), `dev` moves
to the new version first, and `prod` follows in its own pull request.

Undo the change, and destroy both environments:

```bash
git checkout ../modules/web/main.tf
terraform -chdir=dev destroy
terraform -chdir=prod destroy
```

## Example: workspaces

[`examples/workspaces/`](examples/workspaces/) is one root module that looks its values up by workspace name:

```hcl
module "shop" {
  source = "../modules/shop"

  environment    = terraform.workspace
  web_port       = local.settings[terraform.workspace].port
  web_memory_mib = local.settings[terraform.workspace].memory_mib
}
```

```bash
cd ../workspaces
terraform init
terraform workspace new dev
terraform apply
```

```text
Created and switched to workspace "dev"!

You're now on a new, empty workspace. Workspaces isolate their state,
so if you run "terraform plan" Terraform will not see any existing state
for this configuration.
...
url = "http://localhost:8080"
```

```bash
terraform workspace new prod
terraform plan
```

```text
Created and switched to workspace "prod"!
...
Plan: 7 to add, 0 to change, 0 to destroy.
```

The `prod` workspace is empty, although `dev` is running. With local state, each workspace has a file in `terraform.tfstate.d/`.

Now imagine that you come back after lunch and type `terraform destroy`. In which workspace are you? Nothing on the screen told
you before you typed it. This is the main risk.

Terraform does protect you from deleting a workspace that still manages something:

```bash
terraform workspace delete dev
```

```text
Error: Workspace is not empty

Workspace "dev" is currently tracking the following resource instances:
...
```

Clean up:

```bash
terraform workspace select dev
terraform destroy
terraform workspace select default
terraform workspace delete dev
terraform workspace delete prod
```

## Exercise

Do [exercise 4](exercises/README.md#exercise-4--environments).

## Further reading

- [Workspaces](https://developer.hashicorp.com/terraform/language/state/workspaces), in the Terraform documentation.
