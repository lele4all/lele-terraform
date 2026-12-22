# Exercises — 02 Intermediate

One exercise per lesson. Work in a copy of the examples that keeps the folder structure:

```bash
mkdir -p ~/tf-exercises
cp -r 03-modules/02-intermediate/examples ~/tf-exercises/modules-lab
```

Try each exercise before you open the solution.

## Exercise 1 — Writing a module

Lesson: [Writing your first module](../01-writing-your-first-module.md)

1. Write a module `modules/worker` that runs a background container from `alpine:3.25`. The caller gives a name and a command. The
   container runs as user `10001`, read-only, without capabilities, with 32 MiB of memory by default.
2. Call it from a new root module, with a command that prints the date every 10 seconds.
3. A user of your module asks for an input `read_only`, so that they can turn it off. What do you answer?

<details>
<summary>Solution</summary>

1. `versions.tf` is the same as in the `web` module. The rest:

   ```hcl
   # variables.tf
   variable "name" {
     type        = string
     description = "Name of the container."
   }

   variable "command" {
     type        = list(string)
     description = "Command to run, as a list of arguments."
   }

   variable "memory_mib" {
     type        = number
     description = "Memory limit in MiB. Swap is turned off."
     default     = 32
   }
   ```

   ```hcl
   # main.tf
   resource "docker_image" "this" {
     name         = "alpine:3.25"
     keep_locally = true
   }

   resource "docker_container" "this" {
     name    = var.name
     image   = docker_image.this.image_id
     command = var.command
     user    = "10001"

     read_only = true
     capabilities {
       drop = ["ALL"]
     }
     memory      = var.memory_mib
     memory_swap = var.memory_mib
   }
   ```

   ```hcl
   # outputs.tf
   output "container_name" {
     description = "Name of the container."
     value       = docker_container.this.name
   }
   ```

2. The call:

   ```hcl
   module "clock" {
     source = "../modules/worker"

     name    = "lele-clock"
     command = ["sh", "-c", "while true; do date; sleep 10; done"]
   }
   ```

   Check it with `docker logs lele-clock`.
3. Ask **why** they need it. Usually the application writes to one folder, and the better input is a list of writable `tmpfs` paths.
   An input that turns the protection off removes the reason why the module exists.

</details>

## Exercise 2 — Composition

Lesson: [Composition](../02-composition.md)

Use `composition/`.

1. Add a second database for analytics, on the same network. How many new resources does the plan show?
2. Add a root output with the password of the shop database. What does Terraform ask for?
3. A colleague moves `docker_network` into the `database` module, "because the database needs it". What breaks?

<details>
<summary>Solution</summary>

1. Four: a password, a volume, an image, and a container.

   ```hcl
   module "analytics_database" {
     source = "../modules/database"

     name         = "lele-analytics-db"
     network_name = docker_network.shop.name
     database     = "analytics"
   }
   ```

2. The value is sensitive in the module, so the root output must say so too:

   ```text
   Error: Output refers to sensitive values
   ```

   Add `sensitive = true`. Sensitivity travels through modules.
3. The two databases would each try to create a network. The web servers would need an output of the database module to find theirs, so
   they could not exist without a database. What several modules share belongs to their caller.

</details>

## Exercise 3 — Module versions

Lesson: [Module sources and versions with Git](../03-module-sources-and-git-versions.md)

The current version is `v1.4.2`. Which version comes next for each change?

1. A new input `labels`, with the default `{}`.
2. A new **required** input `team`.
3. The description of an input is corrected.
4. `docker_container.this` becomes `docker_container.web` inside the module, without a `moved` block.
5. The output `url` is renamed to `address`.
6. The default of `memory_mib` changes from 128 to 64.

<details>
<summary>Solution</summary>

1. `v1.5.0`: new, and optional.
2. `v2.0.0`: every existing call fails without it.
3. `v1.4.3`.
4. `v2.0.0`: the call still works, but every caller's container is destroyed and created again. With a `moved` block, it is
   `v1.4.3`.
5. `v2.0.0`: callers that read `url` fail. A softer way: add `address` in `v1.5.0`, keep `url` with "deprecated" in its description,
   and remove it in `v2.0.0`.
6. Open to discussion. Nothing breaks in the code, but running containers change, and one could run out of memory. If you
   are not sure, treat it as breaking, and always write it in the release notes.

</details>

## Exercise 4 — Environments

Lesson: [Environments: folders or workspaces](../04-environments.md)

1. Add a `staging` environment in `environments/`, on port 8085. Which files do you create or change?
2. Do the same in `workspaces/`. Compare what a reviewer sees in each pull request.
3. Your team wants a temporary copy of the shop for each open pull request, destroyed on merge. Folders or workspaces?

<details>
<summary>Solution</summary>

1. One new file, `environments/staging/main.tf`: a copy of `dev/main.tf` with `environment = "staging"` and `web_port = 8085`.
   `terraform init` creates its lock file, which you also commit. No existing file changes, so `dev` and `prod` cannot be affected.
2. One new line in the `settings` map:

   ```hcl
   staging = { port = 8085, memory_mib = 128 }
   ```

   It is shorter, but the change is in the file that `prod` uses too, and the reviewer has to check that nothing else moved.
3. Workspaces fit well: the copies are identical, short-lived, and need no separate access. The port has to be computed
   for each one, instead of looked up. A pipeline creates the workspace, applies, and destroys it on merge.

Destroy everything when you are done.

</details>
