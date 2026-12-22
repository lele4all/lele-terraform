# Lock files

`.terraform.lock.hcl` makes sure that everybody runs the same provider, bit for bit, until somebody changes it on purpose.

## Learning objectives

- Explain the difference between a version constraint and a locked version.
- Recognize what Terraform does when a provider does not match its checksum.
- Upgrade a provider in a change that a colleague can review.

## Explanation

A provider is a program that runs on your computer with your credentials. Two questions follow: *which version?* and *is it really the
file its author published?*

| | `required_providers` | `.terraform.lock.hcl` |
| --- | --- | --- |
| Says | Which versions are acceptable: `~> 2.9` | Which version was chosen: `2.9.1`, and its checksums |
| Written by | You | `terraform init` |
| Changes | Rarely | On every upgrade |
| Commit it? | Yes | Yes, in root modules |

Without a lock file, the same commit can install different providers on Monday and on Tuesday. With it, `init` picks the locked
version and compares checksums on every install.

Three limits to know:

- It covers **providers only**. Modules from Git or a registry are not in it: pin them with an exact version, a tag, or a SHA.
- Child modules have none. The root module that calls them decides.
- It trusts the first download. If the file was already bad when somebody ran the first `init`, its checksum is what gets locked.
  Terraform also checks the provider's signature when it installs from a registry, which covers most of this gap.

## Example

```bash
mkdir -p ~/tf-exercises/lock
cd ~/tf-exercises/lock
```

`main.tf`:

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9.0"
    }
  }
}
```

```bash
terraform init
cat .terraform.lock.hcl
```

```text
# This file is maintained automatically by "terraform init".
# Manual edits may be lost in future updates.

provider "registry.terraform.io/hashicorp/local" {
  version     = "2.9.1"
  constraints = "~> 2.9.0"
  hashes = [
    "h1:...",
    "zh:...",
```

`zh:` lines are checksums of the zip files for all platforms, from the registry. The `h1:` line is a checksum of the unpacked provider
for **your** platform.

### A provider that does not match

Simulate a provider that was changed after you locked it. Replace the checksums with wrong ones, and install again:

```bash
cp .terraform.lock.hcl good.lock
sed -i -E 's/"(h1|zh):.{6}/"\1:000000/' .terraform.lock.hcl
rm -r .terraform
terraform init
```

```text
Error: Failed to install provider

Error while installing hashicorp/local v2.9.1: the current package for
registry.terraform.io/hashicorp/local 2.9.1 doesn't match any of the
checksums previously recorded in the dependency lock file
```

Terraform refuses to run it. If you see this in real life, do not delete the lock file to make it go away. Find out why first.
Restore the good file: `mv good.lock .terraform.lock.hcl`.

### A different version

Change the constraint to `~> 2.8.0`, and run `terraform init`:

```text
Error: Failed to query available provider packages

Could not retrieve the list of available versions for provider
hashicorp/local: locked provider registry.terraform.io/hashicorp/local 2.9.1
does not match configured version constraint ~> 2.8.0; must use terraform init
-upgrade to allow selection of new versions
```

The code and the lock file disagree, so Terraform asks you to decide. `terraform init -upgrade` installs 2.8.0 and updates the file.

Now widen the constraint to `~> 2.8`, which also allows 2.9.1:

| Command | Installs | Why |
| --- | --- | --- |
| `terraform init` | 2.8.0 | It is locked, and still acceptable |
| `terraform init -upgrade` | 2.9.1 | The newest acceptable version |

So a version changes only when somebody runs `-upgrade`, and the lock file's diff shows it in the pull request.

### In CI

```bash
terraform init -lockfile=readonly
```

If the lock file is missing or incomplete, this fails instead of writing one that is thrown away with the CI machine:

```text
Error: Provider dependency changes detected
```

### Several platforms

When Terraform installs from the registry, it records the `zh:` checksums of every platform, so a team with Linux and macOS is usually
fine. With a provider mirror or a shared plugin cache, it may know only your own platform, and a colleague's `init` fails. Record the
others yourself:

```bash
terraform providers lock -platform=linux_amd64 -platform=darwin_arm64
```

> **OpenTofu:** it uses the same file name, but its providers come from `registry.opentofu.org`, so it adds its own entries. This
> repository commits only Terraform's.

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--an-upgrade-on-purpose).

## Further reading

- [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock).
- [`terraform providers lock`](https://developer.hashicorp.com/terraform/cli/commands/providers/lock).
