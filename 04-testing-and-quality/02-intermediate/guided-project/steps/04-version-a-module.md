# Step 4 — Version a module

Another team wants to use the `service` module. Give it its own Git repository, release two versions, and upgrade the catalog.

## Publish v1.0.0

A local repository works the same way as one on GitHub:

```bash
mkdir -p ~/tf-exercises/git/terraform-docker-service
cp -r ~/tf-exercises/shop-catalog/modules/service/. ~/tf-exercises/git/terraform-docker-service/
cd ~/tf-exercises/git/terraform-docker-service
rm -rf .terraform .terraform.lock.hcl
git init -b main
git add .
git commit -m "feat: service module"
git tag v1.0.0
```

## Use it

In `stack/main.tf`, change the source of `module "catalog"`. Replace `/home/you` with your home folder:

```hcl
  source = "git::file:///home/you/tf-exercises/git/terraform-docker-service?ref=v1.0.0"
```

```bash
cd ~/tf-exercises/shop-catalog/stack
terraform init
terraform plan
```

`init` downloads the module, and the plan says `0 to add, 0 to change, 0 to destroy`. The source of the code changed, the
infrastructure did not.

## Release v1.1.0

The other team needs more memory than 256 MiB. In the module's repository, add an input **with a default**, so that nobody else has to
change anything:

```hcl
variable "memory_mib" {
  type        = number
  description = "Memory limit in MiB. Swap is turned off."
  default     = 256
}
```

In its `main.tf`, use `var.memory_mib` for `memory` and `memory_swap`. Then:

```bash
cd ~/tf-exercises/git/terraform-docker-service
git commit -am "feat: configurable memory limit"
git tag v1.1.0
git log --oneline --decorate
```

```text
d4c173f (HEAD -> main, tag: v1.1.0) feat: configurable memory limit
eb2178d (tag: v1.0.0) feat: service module
```

It is a minor version: something new, nothing broken.

## Upgrade in two steps

1. Change only the `ref` to `v1.1.0`, and run `terraform init` and `terraform plan`. Again zero changes: the upgrade is safe.
2. Now use the new input in `module "catalog"`: `memory_mib = 384`. Plan again:

   ```text
     # module.catalog.docker_container.this will be updated in-place
         ~ memory                                      = 256 -> 384
         ~ memory_swap                                 = 256 -> 384
   Plan: 0 to add, 1 to change, 0 to destroy.
   ```

In a team, these are two pull requests. If something goes wrong, you know which one it was.

## Go back

Set the source to `../modules/service` again, remove `memory_mib`, and run `terraform init` and `terraform plan`. In this repository, the
modules and the stack change together, so a local path is simpler (see [Engineering Decisions](../README.md#engineering-decisions)). Use
versions when a module has users in other repositories.

## Checkpoint

- You can say why `memory_mib` was a minor version, and which change to this module would be a major one.
- `terraform plan` shows no change with the local path.

Next: [tests, checks, and CI](05-tests-checks-and-ci.md).
