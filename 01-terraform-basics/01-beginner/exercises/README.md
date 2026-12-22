# Exercises — 01 Beginner

One exercise per lesson. Work in a new folder outside the repository, for example `~/tf-exercises/1`, so you never
commit state files by accident. Try each exercise before you open the solution.

## Exercise 1 — Your first configuration

Lesson: [Your first configuration](../01-your-first-configuration.md)

1. In an empty folder, write a configuration with **two** `local_file` resources: `shop.txt` containing `LeLe Shop` and
   `products.txt` containing two product names, one per line.
2. Run `terraform plan` **before** `terraform init`. What happens, and why?
3. Run `terraform init` and `terraform apply`. Which resource addresses does `terraform state list` show?
4. Destroy everything. Which files are left in the folder?

<details>
<summary>Solution</summary>

1. Example:

   ```hcl
   terraform {
     required_version = ">= 1.10"

     required_providers {
       local = {
         source  = "hashicorp/local"
         version = "~> 2.9"
       }
     }
   }

   resource "local_file" "shop" {
     filename        = "${path.module}/shop.txt"
     content         = "LeLe Shop\n"
     file_permission = "0644"
   }

   resource "local_file" "products" {
     filename        = "${path.module}/products.txt"
     content         = "notebook\npencil\n"
     file_permission = "0644"
   }
   ```

2. Terraform stops before it plans anything:

   ```text
   Error: Inconsistent dependency lock file

   The following dependency selections recorded in the lock file are
   inconsistent with the current configuration:
     - provider registry.terraform.io/hashicorp/local: required by this configuration but no version is selected
   ```

   The provider has not been downloaded and no version is locked yet. `init` must always come first.

3. `local_file.products` and `local_file.shop`: the resource type, a dot, and the name you chose.
4. `main.tf`, `.terraform.lock.hcl`, the `.terraform/` folder, and the state files `terraform.tfstate` and
   `terraform.tfstate.backup`. The state still exists, now with no resources in it. The two text files are gone.

</details>

## Exercise 2 — The core workflow

Lesson: [The core workflow: init, plan, apply, destroy](../02-the-core-workflow.md)

Use the configuration from exercise 1.

1. Save a plan with `terraform plan -out=a.tfplan`. Without applying it, run `terraform apply -auto-approve`. Now
   apply the saved plan with `terraform apply a.tfplan`. What happens, and why is this a safety feature?
2. Change the content of `shop.txt` **in the configuration** and run `terraform plan`. Which symbol does the plan show,
   and why?
3. Write `main.tf` with bad indentation and a missing argument. Which command finds each problem?

<details>
<summary>Solution</summary>

1. Terraform refuses:

   ```text
   Error: Saved plan is stale

   The given plan file can no longer be applied because the state was changed by
   another operation after the plan was created.
   ```

   A saved plan describes changes from one exact state. If the state changed since, the plan could do something
   different from what you reviewed, so Terraform rejects it. In a pipeline, this stops an old, approved plan from
   overwriting newer changes.
2. `-/+`, replace. `content` of a `local_file` cannot be changed in place; the plan marks it `# forces replacement`.
3. `terraform fmt -check` finds the formatting (it prints the file name and exits with code 3; `terraform fmt` fixes
   it). `terraform validate` finds the missing argument (`Missing required argument`).

</details>

## Exercise 3 — Providers and resources

Lesson: [Providers and resources: a web server in Docker](../03-providers-and-resources.md)

Use a copy of [`examples/docker-web/`](../examples/docker-web/) and apply it.

1. Change the image tag from `1.30-alpine` to `1.29-alpine` and run `terraform plan`. What will happen to each
   resource, and why?
2. Undo that change. Now change `memory` and `memory_swap` from `128` to `256`. What does the plan show this time?
3. Why does the container set `memory_swap` at all?

<details>
<summary>Solution</summary>

1. Both resources are replaced:

   ```text
     # docker_container.web must be replaced
         ~ image = "sha256:f5116ed4606f..." -> (known after apply) # forces replacement
     # docker_image.web must be replaced
         ~ name  = "nginxinc/nginx-unprivileged:1.30-alpine" -> "nginxinc/nginx-unprivileged:1.29-alpine" # forces replacement
   Plan: 2 to add, 0 to change, 2 to destroy.
   ```

   The image name changes, so the image is replaced. The container references the image ID, which is only known
   after the new image is pulled, and a container cannot switch images, so the container is replaced too.
2. An update in place:

   ```text
     # docker_container.web will be updated in-place
         ~ memory      = 128 -> 256
         ~ memory_swap = 128 -> 256
   Plan: 0 to add, 1 to change, 0 to destroy.
   ```

   Docker can change memory limits of a running container (`docker update`), so the provider does not recreate it.
   Whether an argument forces replacement depends on what the underlying API can change.
3. With `memory` only, Docker sets swap to twice the memory, and the provider then sees a value different from the
   configuration on every plan. Setting `memory_swap` equal to `memory` turns swap off and keeps the plan clean.

Destroy everything when you are done.

</details>

## Exercise 4 — Input variables and outputs

Lesson: [Input variables and outputs](../04-variables-and-outputs.md)

Use a copy of [`examples/variables-and-outputs/`](../examples/variables-and-outputs/).

1. Add a variable `memory_mib` of type `number`, default `128`, that only accepts values from 64 to 512. Use it for both
   `memory` and `memory_swap`.
2. Add an output `container_name`.
3. Apply with `-var memory_mib=256` and check the limit with `docker inspect --format '{{.HostConfig.Memory}}' lele-web`.
4. Try `-var memory_mib=32`. What happens?
5. Print all outputs as JSON.

<details>
<summary>Solution</summary>

1. In `variables.tf`:

   ```hcl
   variable "memory_mib" {
     type        = number
     description = "Memory limit of the container, in MiB. Swap is turned off."
     default     = 128

     validation {
       condition     = var.memory_mib >= 64 && var.memory_mib <= 512
       error_message = "memory_mib must be between 64 and 512."
     }
   }
   ```

   In `main.tf`: `memory = var.memory_mib` and `memory_swap = var.memory_mib`.
2. In `outputs.tf`:

   ```hcl
   output "container_name" {
     description = "Name of the Docker container."
     value       = docker_container.web.name
   }
   ```

3. `268435456`, which is 256 × 1024 × 1024 bytes.
4. The plan fails before anything changes, with your message: `memory_mib must be between 64 and 512.`
5. `terraform output -json` prints each output with its `sensitive` flag, `type`, and `value`:

   ```json
   {
       "container_name": {
           "sensitive": false,
           "type": "string",
           "value": "lele-web"
       },
       ...
   }
   ```

Destroy everything when you are done.

</details>

## Exercise 5 — Terraform and OpenTofu

Lesson: [Terraform and OpenTofu](../05-terraform-and-opentofu.md)

Use a copy of [`examples/first-configuration/`](../examples/first-configuration/) and delete its `.terraform/` folder.

1. Run `tofu init` and `tofu apply`. Then run `terraform plan` in the same folder. What happens?
2. Run `terraform init`, then `terraform plan`. Does Terraform want to change the file that OpenTofu created? What
   does the lock file contain now?
3. A team wants to move from Terraform to OpenTofu. Name two things to check first.

<details>
<summary>Solution</summary>

1. Terraform stops with `Error: Inconsistent dependency lock file ... provider registry.terraform.io/hashicorp/local:
   required by this configuration but no version is selected`. OpenTofu locked `registry.opentofu.org/hashicorp/local`,
   which for Terraform is a different provider.
2. No: `No changes. Your infrastructure matches the configuration.` Both tools read the same state format at this
   level. The lock file now has two entries, `registry.opentofu.org/hashicorp/local` and
   `registry.terraform.io/hashicorp/local`. Pick one tool per project and commit only its lock file.
   Run `terraform destroy` to clean up.
3. Any two of: the Terraform version in use (OpenTofu's migration guide lists the supported starting versions); whether
   the code uses features that exist only in Terraform; that every provider is available in the OpenTofu registry;
   that the CI pipeline and other tools (TFLint, Trivy, editors) work with `tofu`; a backup of the state before the
   first `tofu apply`.

</details>
