# Refactoring with `moved` and `removed`

Rename resources, switch from `count` to `for_each`, and hand a resource over to another team, without recreating
anything.

## Learning objectives

- Explain why renaming a resource in code destroys it, by default.
- Use `moved` blocks to change addresses in state.
- Use a `removed` block to stop managing an object without deleting it.
- Compare these blocks with the `terraform state mv` and `terraform state rm` commands.

## Explanation

State maps an **address** to a real object. If you rename `docker_network.this` to `docker_network.sites`, Terraform sees one
address that disappeared and one that is new: destroy, and create. It cannot guess that you meant the same thing.

A `moved` block tells it:

```hcl
moved {
  from = docker_network.this
  to   = docker_network.sites
}
```

A `removed` block says that the code no longer manages an object, and what to do with the real one:

```hcl
removed {
  from = docker_volume.reports

  lifecycle {
    destroy = false
  }
}
```

Without a `removed` block, deleting a resource from the code destroys the object.

## Example

The example has two versions of the same infrastructure:

| | [`before/`](examples/refactoring/before/main.tf) | [`after/`](examples/refactoring/after/main.tf) |
| --- | --- | --- |
| Network | `docker_network.this` | `docker_network.sites` |
| Sites | `count`, by position | `for_each`, by name |
| Reports volume | Managed here | Handed over to another team |

Work in a copy, and apply the first version:

```bash
mkdir -p ~/tf-exercises/refactoring
cp 02-state/02-intermediate/examples/refactoring/before/{main.tf,.terraform.lock.hcl} ~/tf-exercises/refactoring/
cp 02-state/02-intermediate/examples/refactoring/after/main.tf ~/tf-exercises/after.tf.txt
cd ~/tf-exercises/refactoring
terraform init
terraform apply
docker ps --format '{{.ID}} {{.Names}}'
```

```text
2a804c08983f lele-site-shop
209d02ac603f lele-site-admin
```

Keep these IDs: at the end they must be the same.

### Without the blocks

Copy the new version, but delete everything from the comment `# A new name for the same object.` to the end of the
file:

```bash
sed '/^# A new name/,$d' ~/tf-exercises/after.tf.txt > main.tf
terraform plan
```

```text
  # docker_container.site[0] will be destroyed
  # (because resource does not use count)
  # docker_container.site[1] will be destroyed
  # (because resource does not use count)
  # docker_container.site["admin"] will be created
  # docker_container.site["shop"] will be created
  # docker_network.sites will be created
  # docker_network.this will be destroyed
  # (because docker_network.this is not in configuration)
  # docker_volume.reports will be destroyed
  # (because docker_volume.reports is not in configuration)
Plan: 3 to add, 0 to change, 4 to destroy.
```

An outage and a deleted volume, for a change that was only about names.

### With the blocks

```bash
cp ~/tf-exercises/after.tf.txt main.tf
terraform plan
```

```text
  # docker_container.site[1] has moved to docker_container.site["admin"]
...
  # docker_container.site[0] has moved to docker_container.site["shop"]
...
  # docker_network.this has moved to docker_network.sites
...
 # docker_volume.reports will no longer be managed by Terraform, but will not be destroyed
 # (destroy = false is set in the configuration)
...
Plan: 0 to add, 0 to change, 0 to destroy.

Warning: Some objects will no longer be managed by Terraform
```

Zero, zero, zero. Apply it, and check:

```bash
terraform apply
terraform state list
docker ps --format '{{.ID}} {{.Names}}'
docker volume ls --filter name=lele-reports --format '{{.Name}}'
```

```text
docker_container.site["admin"]
docker_container.site["shop"]
docker_image.web
docker_network.sites
2a804c08983f lele-site-shop
209d02ac603f lele-site-admin
lele-reports
```

The addresses are new, the containers are the same, and the volume is still there.

### Blocks or commands?

`terraform state mv` and `terraform state rm` make the same changes to state, immediately:

```bash
terraform state mv docker_network.sites docker_network.main
```

```text
Move "docker_network.sites" to "docker_network.main"
Successfully moved 1 object(s).
```

| | `moved` and `removed` blocks | `state mv` and `state rm` |
| --- | --- | --- |
| Reviewed in a pull request | Yes | No |
| Shown in the plan | Yes | No, they change state at once |
| Works for every environment that uses the code | Yes, each one on its next apply | Repeat by hand for each state |
| Can move between two different states | No | Yes, with extra care |

Prefer the blocks. Move the address back before you continue:
`terraform state mv docker_network.main docker_network.sites`.

**How long to keep them?** Until every state that uses the code has applied them. In a module that other people use,
keep `moved` blocks for a long time: you do not know when each user upgrades.

### Two rules for safe refactoring

1. **Do not mix a refactoring with a real change.** If the pull request should change nothing, its plan must say
   `0 to add, 0 to change, 0 to destroy`. That is easy to review. A mix is not.
2. **`moved` changes the address, not the object.** If you also change an attribute that forces replacement, such as the
   Docker `name`, the object is still replaced.

### Clean up

Terraform no longer knows about the volume, so remove it by hand:

```bash
terraform destroy
docker volume rm lele-reports
cd - && rm -rf ~/tf-exercises/refactoring ~/tf-exercises/after.tf.txt
```

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--refactoring).

## Further reading

- [Refactoring and `moved` blocks](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring).
- [Remove a resource from state](https://developer.hashicorp.com/terraform/language/state/remove).
