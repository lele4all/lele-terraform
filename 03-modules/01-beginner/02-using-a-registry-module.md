# Using a registry module

Use a module that somebody else published, and learn what to check before you trust it.

## Learning objectives

- Read a registry source address, and pin its version.
- Find the code that `terraform init` downloaded.
- Evaluate a public module before using it.

## Explanation

The [Terraform Registry](https://registry.terraform.io/browse/modules) hosts thousands of public modules. The source address has
three parts:

```hcl
module "label" {
  source  = "cloudposse/label/null" # namespace/name/provider
  version = "0.25.0"
}
```

- `cloudposse` is who publishes it, `label` is its name, and `null` is the main provider it was written for.
- `version` works only with registry sources. Without it, Terraform installs the **newest** version, so always set it.

This module creates no resources. It builds consistent names and tags from a few inputs, which makes it a safe
first one to try.

### Before you use a public module

A module runs with **your** credentials, and can create anything your provider can. Treat it like any other dependency:

| Check | Why |
| --- | --- |
| Who publishes it, and is it maintained? | An abandoned module will block a provider upgrade one day |
| Read the code, above all the resources and any `provisioner` or `external` data source | These can run commands on your computer |
| How many inputs does it have? | A module with 150 inputs may be harder than the resources it hides |
| Do you need it? | For three resources, writing your own is often clearer |

## Example

```bash
cd 03-modules/01-beginner/examples/registry-module
terraform init
```

```text
Initializing modules...
Downloading registry.terraform.io/cloudposse/label/null 0.25.0 for label...
- label in .terraform/modules/label
```

The code is now on your disk. Look at it before you apply:

```bash
ls .terraform/modules/label
```

The example uses the module's `id` output as the name of a network, and turns its `tags` into Docker labels:

```bash
terraform apply
```

```text
  # docker_network.shop will be created
...
      + name        = "lele-dev-shop"
...
      + labels {
          + label = "owner"
          + value = "web-team"
        }
...
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:

name = "lele-dev-shop"
```

The name is `namespace-stage-name`. If every configuration in a company uses the same module, every name follows the same
rule.

### Change the version

Set `version = "0.24.1"` and plan without `init`:

```text
Error: Module version requirements have changed
...
The version requirements have changed since this module was installed and the
installed version (0.25.0) is no longer acceptable. Run "terraform init" to
install all modules required by this configuration.
```

After `terraform init`, Terraform downloads 0.24.1. Set it back to `0.25.0`, run `terraform init` again, and then
`terraform destroy`.

### Modules are not in the lock file

```bash
grep -c label .terraform.lock.hcl
```

```text
0
```

`.terraform.lock.hcl` records **providers** only. For a module, nothing records what you got last time, so a range such
as `~> 0.25` can give two people different code. That is why the example pins an **exact** version.

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--using-a-registry-module).

## Further reading

- [Finding and using modules](https://developer.hashicorp.com/terraform/registry/modules/use).
- [`cloudposse/label/null`](https://registry.terraform.io/modules/cloudposse/label/null/latest), in the Terraform Registry.
