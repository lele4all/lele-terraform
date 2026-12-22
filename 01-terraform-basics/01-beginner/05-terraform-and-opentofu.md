# Terraform and OpenTofu

Understand why two nearly identical tools exist, what that means for your work and your career, and run the same
configuration with both.

## Learning objectives

- Explain the 2023 license change and the OpenTofu fork.
- Run a configuration with `tofu` and compare the result with `terraform`.
- Explain why the two tools write different lock file entries.

## Explanation

| | Terraform | OpenTofu |
| --- | --- | --- |
| Made by | HashiCorp, part of IBM since 2025 | Community, under the Linux Foundation |
| License | Business Source License 1.1 since August 2023 (version 1.6 and later) | Mozilla Public License 2.0, open source |
| Command | `terraform` | `tofu` |
| Provider registry | `registry.terraform.io` | `registry.opentofu.org`, which serves the same providers |
| Version used here | 1.17 | 1.13 |

Until version 1.5, Terraform was open source under the Mozilla Public License. In August 2023 HashiCorp moved it to
the **Business Source License**, which forbids using it to build a product that competes with HashiCorp. Several companies
forked the last open-source version, and the fork became **OpenTofu**.

What this means in practice:

- **For learning and for most jobs, both are fine.** The BSL does not stop you from using Terraform at work or in
  this course; it targets companies that sell Terraform-like services.
- **The language is almost the same.** Everything in levels `00` to `02` of this repository works on both, and CI checks
  it on every change ([ADR-0002](../../docs/adr/0002-terraform-cli-with-opentofu-compatibility.md)).
- **New features differ.** Since the fork, each project has added features the other lacks, for example state
  encryption in OpenTofu. This repository compares them in level `03`.
- **Job descriptions still say "Terraform"** in most cases. Knowing that OpenTofu exists, and why, is a good sign of
  awareness in an interview.

## Example

You need OpenTofu installed ([level 00, optional step](../00-prerequisites/03-install-terraform.md#optional-opentofu)).
Copy the first configuration to a scratch folder, so the repository's lock file stays untouched:

```bash
cp -r 01-terraform-basics/01-beginner/examples/first-configuration /tmp/tofu-demo
cd /tmp/tofu-demo
rm -rf .terraform terraform.tfstate*
tofu version
tofu init
```

```text
OpenTofu v1.13.12
on linux_amd64

Initializing the backend...

Initializing provider plugins...
- Reusing previous version of hashicorp/local from the dependency lock file
- Installing hashicorp/local v2.9.1...
- Installed hashicorp/local v2.9.1 (signed, key ID 0C0AF313E5FD9F80)
...
OpenTofu has been successfully initialized!
```

The same provider version, downloaded from the OpenTofu registry. Every other command is the same, with `tofu` instead
of `terraform`:

```bash
tofu apply -auto-approve
cat hello.txt
tofu destroy -auto-approve
```

```text
...
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
Hello from Terraform. Let's Learn!
...
Destroy complete! Resources: 1 destroyed.
```

`-auto-approve` is fine here: it is a scratch folder and you already know the plan.

### The lock file

Compare the lock file that `tofu` wrote with the repository's:

```bash
diff ~/lele-terraform/01-terraform-basics/01-beginner/examples/first-configuration/.terraform.lock.hcl .terraform.lock.hcl | head -8
```

Adjust the path to where you cloned the repository.

```text
1c1
< # This file is maintained automatically by "terraform init".
---
> # This file is maintained automatically by "tofu init".
4c4
< provider "registry.terraform.io/hashicorp/local" {
---
> provider "registry.opentofu.org/hashicorp/local" {
```

The provider's full address includes its registry, so for OpenTofu `hashicorp/local` is a different address with
different checksums. This is why lock files in this repository are written with Terraform, and why you should not
commit a lock file changed by `tofu` here. If a team chooses OpenTofu, it commits OpenTofu's lock file instead.

Remove the scratch folder: `rm -rf /tmp/tofu-demo`.

## Exercise

Do [exercise 5](exercises/README.md#exercise-5--terraform-and-opentofu).

## Further reading

- [OpenTofu: migrating from Terraform](https://opentofu.org/docs/intro/migration/).
- [HashiCorp license FAQ](https://www.hashicorp.com/en/license-faq), on the Business Source License.
