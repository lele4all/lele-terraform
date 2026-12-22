# Importing existing resources

Bring infrastructure that someone created by hand under Terraform's control, without recreating it.

## Learning objectives

- Write an `import` block, and read an import plan.
- Let Terraform generate a first draft of the configuration, and clean it up.
- Recognize when an import would destroy the very thing you want to keep.

## Explanation

Few teams start from zero. There is usually a network from two years ago that nobody dares to touch. To manage it with
Terraform, you need two things: **code** that describes it, and an entry in **state** that maps the code to the real
object. An `import` block creates the second:

```hcl
import {
  to = docker_network.legacy
  id = "lele-legacy"
}
```

`to` is the address in your code. `id` is how the provider finds the object; the format is different for every resource
type, and each resource's documentation has an "Import" section.

The import is part of the normal workflow: it appears in the plan, someone reviews it, and `apply` does it. The
older command `terraform import` changes state immediately, with no plan to review.

The goal is a plan with **only** imports: `0 to add, 0 to change, 0 to destroy`. Any other number means your code does
not describe reality yet.

## Example

Create the "old" infrastructure by hand:

```bash
docker network create --label owner=ops --subnet 172.30.0.0/24 --gateway 172.30.0.1 lele-legacy
docker volume create lele-legacy-data
```

### Let Terraform write a draft

In an empty folder, write a `main.tf` with the `terraform` and `provider` blocks and the two `import` blocks from
[`examples/import/main.tf`](examples/import/main.tf), but **without** the `resource` blocks. Then:

```bash
terraform init
terraform plan -generate-config-out=generated.tf
```

```text
  # docker_network.legacy will be imported
  # (config will be generated)
...
  # docker_volume.legacy will be imported
  # (config will be generated)
...
Plan: 2 to import, 0 to add, 0 to change, 0 to destroy.

Warning: Config generation is experimental
```

The generated network contains every attribute, including defaults:

```hcl
resource "docker_network" "legacy" {
  attachable   = false
  driver       = "bridge"
  ingress      = false
  internal     = false
  ipam_driver  = "default"
  ipam_options = {}
  ipv6         = false
  name         = "lele-legacy"
  options      = {}
  ipam_config {
    aux_address = {}
    gateway     = "172.30.0.1"
    ip_range    = null
    subnet      = "172.30.0.0/24"
  }
  labels {
    label = "owner"
    value = "ops"
  }
}
```

Treat it as a draft. Delete what is only a default, keep what someone **chose**, and plan again after each edit to
check that nothing changed.

### The finished version

[`examples/import/`](examples/import/) has the cleaned-up result:

```bash
cd 02-state/02-intermediate/examples/import
terraform init
terraform apply
```

```text
Plan: 2 to import, 0 to add, 0 to change, 0 to destroy.
...
docker_volume.legacy: Importing... [id=lele-legacy-data]
docker_volume.legacy: Import complete [id=lele-legacy-data]
docker_network.legacy: Importing... [id=lele-legacy]
docker_network.legacy: Import complete [id=lele-legacy]

Apply complete! Resources: 2 imported, 0 added, 0 changed, 0 destroyed.
```

After the apply, the `import` blocks have done their job. You can delete them, or keep them as a record.

### When the code is wrong

Change the subnet in the code to `172.31.0.0/24` and plan:

```text
  # docker_network.legacy must be replaced
...
      - ipam_config { # forces replacement
...
      + ipam_config { # forces replacement
...
Plan: 1 to add, 0 to change, 1 to destroy.
```

If you applied this, Terraform would delete the network you wanted to protect. The number to look for in every import
plan is `0 to destroy`. Undo the change.

### When importing is the wrong tool

Try to import a running container, and even careful code gives a plan like this:

```text
  # docker_container.web must be replaced
  # (imported from "df0c6aafc9f17f63c4a4b6fa27c2b451d701e6ca24e9ab99f947df443238e7bd")
  # Warning: this will destroy the imported resource
...
Plan: 1 to import, 1 to add, 0 to change, 1 to destroy.
```

The Docker provider cannot read some settings back from an existing container, so it wants to replace it.

That is not a problem to fight. A container holds no data that matters: write it in code, and let Terraform create a new
one in a short maintenance window. **Import what holds data or is hard to replace**, such as volumes, networks,
databases, and DNS zones. **Recreate what is disposable.**

### Clean up

These are Terraform's resources now, so it can destroy them:

```bash
terraform destroy
```

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--importing-existing-resources).

## Further reading

- [Import](https://developer.hashicorp.com/terraform/language/import), in the Terraform documentation.
- [Generating configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration).
