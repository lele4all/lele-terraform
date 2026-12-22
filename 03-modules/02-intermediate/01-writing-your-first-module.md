# Writing your first module

Turn part of a running configuration into a module, without recreating anything.

## Learning objectives

- Decide what belongs in a module.
- Lay out a module in the standard files, with a README.
- Avoid the two most common provider mistakes.
- Move existing resources into a module with `moved` blocks.

## Explanation

### When to write one

A good module has a **purpose** you can say in one sentence, such as "a hardened web server". Write one when:

- the same group of resources appears two or three times, or
- there are rules that everyone must follow, such as security settings.

Do not write one that only wraps a single resource and passes every argument through. It adds a layer and decides nothing.

### The standard layout

| File | Contents |
| --- | --- |
| `versions.tf` | `required_version` and `required_providers` |
| `variables.tf` | Inputs, with type, description, and validation |
| `main.tf` | Resources |
| `outputs.tf` | Outputs, with descriptions |
| `README.md` | What it does, an example call, inputs, and outputs |

### Design the inputs

Every input is a promise that you must keep. Start with few:

- **Required** when only the caller can know it: a name, a port.
- **Optional with a default** when most callers want the same: memory.
- **Not an input** when it is a decision the module makes for everyone: the read-only file system, the dropped capabilities.
  If callers could turn it off, the module would not guarantee anything.

### Two provider mistakes

**1. Forgetting `required_providers` in the child.** Provider sources are not inherited. Without them, Terraform guesses
`hashicorp/docker`, which does not exist:

```text
Error: Failed to query available provider packages

Could not retrieve the list of available versions for provider
hashicorp/docker: provider registry registry.terraform.io does not have a
provider named registry.terraform.io/hashicorp/docker

Did you intend to use kreuzwerker/docker? If so, you must specify that source
address in each module which requires that provider.
```

**2. Putting a `provider` block in the child.** Provider **configuration** belongs to the root module, and children inherit it.
With a configured provider inside, the module cannot be used with `count`, `for_each`, or `depends_on`:

```text
Error: Module is incompatible with count, for_each, and depends_on
...
The module at module.web is a legacy module which contains its own local
provider configurations, and so calls to it may not use the count, for_each,
or depends_on arguments.
```

So: `required_providers` in **every** module, `provider` blocks only in the **root**.

## Example

[`before/`](examples/writing-a-module/before/main.tf) has a network and a web server in one file.
[`after/`](examples/writing-a-module/after/main.tf) calls the [`web`](examples/modules/web/README.md) module instead.

Work in a copy that keeps the folder structure, and apply the first version:

```bash
mkdir -p ~/tf-exercises
cp -r 03-modules/02-intermediate/examples ~/tf-exercises/modules-lab
cd ~/tf-exercises/modules-lab/writing-a-module/before
terraform init
terraform apply
docker ps --format '{{.ID}} {{.Names}}'
```

```text
59c3b4e25a95 lele-shop-web
```

Now replace the code with the second version, and plan:

```bash
cp ../after/main.tf main.tf
terraform plan
```

```text
Error: Module not installed
...
This module is not yet installed. Run "terraform init" to install all modules
```

```bash
terraform init
terraform plan
```

```text
  # docker_container.web has moved to module.web.docker_container.this
  # docker_image.web has moved to module.web.docker_image.this
Plan: 0 to add, 0 to change, 0 to destroy.
```

All zeros, because `after/main.tf` has these blocks:

```hcl
moved {
  from = docker_container.web
  to   = module.web.docker_container.this
}
```

Without them, Terraform would destroy the container and create an identical one. Apply, and check that it is the same:

```bash
terraform apply
docker ps --format '{{.ID}} {{.Names}}'
```

```text
Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
59c3b4e25a95 lele-shop-web
```

Notice what stayed in the root module: the **network**. The web server uses a network, but does not own it. The next lesson
explains why.

Clean up with `terraform destroy`. Keep `~/tf-exercises/modules-lab` for the exercises.

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--writing-a-module).

## Further reading

- [Standard module structure](https://developer.hashicorp.com/terraform/language/modules/develop/structure).
- [Providers within modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers).
