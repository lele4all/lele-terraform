# Exercises — 02 Intermediate

One exercise per lesson. Work in a new folder outside the repository, or in a copy of an example, so you never
commit state files by accident. Try each exercise before you open the solution.

## Exercise 1 — Data sources

Lesson: [Data sources: read what already exists](../01-data-sources.md)

1. Create a network by hand: `docker network create lele-ext`.
2. Write a configuration that **reads** that network with a data source and runs an `alpine:3.25` container
   (`sleep infinity`, user `10001`, read-only, all capabilities dropped, 32 MiB) attached to it. Output the subnet.
3. Run `terraform destroy`. Does the network still exist? Why?
4. Remove the network with `docker network rm lele-ext` and run `terraform plan`. What happens?

<details>
<summary>Solution</summary>

1. Nothing to check yet: Docker created the network, and Terraform does not know about it.
2. The important parts:

   ```hcl
   data "docker_network" "ext" {
     name = "lele-ext"
   }

   resource "docker_container" "job" {
     name    = "lele-job"
     image   = docker_image.alpine.image_id
     command = ["sleep", "infinity"]
     user    = "10001"

     networks_advanced {
       name = data.docker_network.ext.name
     }

     read_only = true
     capabilities {
       drop = ["ALL"]
     }
     memory      = 32
     memory_swap = 32
   }

   output "network_subnet" {
     value = data.docker_network.ext.ipam_config[*].subnet
   }
   ```

   The output is the subnet Docker chose, for example `tolist(["172.18.0.0/16"])`.
   `docker network inspect lele-ext` lists `lele-job` as a connected container.
3. Yes. Terraform destroys only resources it manages. The network was read, not created.
4. The plan fails with `Error: Could not find docker network: ... network lele-ext not found`. The configuration
   depends on something outside it, and that dependency is now broken.

</details>

## Exercise 2 — Expressions, functions, and templates

Lesson: [Expressions, functions, and templates](../02-expressions-and-functions.md)

Start from this variable:

```hcl
variable "prices" {
  type        = map(number)
  description = "Price of each product, in euros."
  default = {
    notebook = 4.5
    pencil   = 1.2
    backpack = 29.9
  }
}
```

Write locals for the following, and check each one in `terraform console`:

1. `total`: the sum of all prices. Then print it with two decimals.
2. `lines`: a list like `"Notebook: 4.50"`, one per product.
3. `cheap`: the names of products under 5 euros.
4. `tags`: a map that merges `{ project = "lele" }` with `{ environment = var.environment }`, and its JSON text.

<details>
<summary>Solution</summary>

```hcl
locals {
  total       = sum(values(var.prices))
  lines       = [for name, price in var.prices : format("%s: %.2f", title(name), price)]
  cheap       = [for name, price in var.prices : name if price < 5]
  tags        = merge({ project = "lele" }, { environment = var.environment })
  config_json = jsonencode(local.tags)
}
```

```text
> format("%.2f", local.total)
"35.60"
> local.lines
[
  "Backpack: 29.90",
  "Notebook: 4.50",
  "Pencil: 1.20",
]
> local.cheap
[
  "notebook",
  "pencil",
]
> local.config_json
"{\"environment\":\"dev\",\"project\":\"lele\"}"
```

`local.total` alone prints `35.600000000000000...0003`: decimal numbers are not exact in any language. Format a number
before you show it. The lines are sorted by product name, because a `for` over a map goes in key order.

</details>

## Exercise 3 — `count` and `for_each`

Lesson: [`count` and `for_each`](../03-count-and-for-each.md)

Use a copy of [`examples/count-and-for-each/`](../examples/count-and-for-each/).

1. Change the workers from `count` to `for_each`, keeping `var.workers` a list. Fix the `worker_names` output.
2. Apply, then plan with `-var 'workers=["invoices","reports"]'`. Compare with the lesson.
3. Add a variable `debug_enabled` (default `false`) and a `lele-debug` container that exists only when it is `true`.
   Add an output with its name, or `null` when it is off.

<details>
<summary>Solution</summary>

1. `for_each` needs a map or a set, so convert the list:

   ```hcl
   resource "docker_container" "worker" {
     for_each = toset(var.workers)

     name = "lele-worker-${each.key}"
     ...
   }

   output "worker_names" {
     description = "Names of the worker containers."
     value       = [for w in docker_container.worker : w.name]
   }
   ```

   The splat `[*]` does not work on a `for_each` resource, which is a map; use a `for` expression.
2. Only one container goes:

   ```text
     # docker_container.worker["emails"] will be destroyed
     # (because key ["emails"] is not in for_each map)
   Plan: 0 to add, 0 to change, 1 to destroy.
   ```

3. A resource that is on or off is the classic use of `count`:

   ```hcl
   resource "docker_container" "debug" {
     count = var.debug_enabled ? 1 : 0
     ...
   }

   output "debug_container" {
     description = "Name of the debug container, or null when it is off."
     value       = one(docker_container.debug[*].name)
   }
   ```

   `one()` returns the only element of a list, or `null` for an empty list. With `-var debug_enabled=true`, the plan
   shows `docker_container.debug[0] will be created`.

Destroy everything when you are done.

</details>

## Exercise 4 — Dependencies

Lesson: [Dependencies: implicit references and `depends_on`](../04-dependencies.md)

Use a copy of [`examples/dependencies/`](../examples/dependencies/).

1. Delete the `depends_on` line and apply. In which order are the two containers created now?
2. Run `terraform graph` again. Which edge disappeared?
3. Change the password `length` from 24 to 32 and plan. What will be replaced? There is a trap here: what will the
   new password do to the existing database?

<details>
<summary>Solution</summary>

1. In parallel. The web container is often ready before the database:

   ```text
   docker_container.web: Creating...
   docker_container.db: Creating...
   docker_container.web: Creation complete after 0s [id=1a7ec29f2741...]
   docker_container.db: Creation complete after 3s [id=2d1e703dca7b...]
   ```

2. `"docker_container.web" -> "docker_container.db"`. The web container still depends on its image and the network.
3. Two resources:

   ```text
     # docker_container.db must be replaced
         ~ env      = (sensitive value) # forces replacement
     # random_password.db must be replaced
         ~ length   = 24 -> 32 # forces replacement
   Plan: 2 to add, 0 to change, 2 to destroy.
   ```

   The trap: the PostgreSQL image reads `POSTGRES_PASSWORD` **only when the data folder is empty**. The volume keeps the
   old data, so the database keeps the **old** password, and every client configured with the new one fails to connect.
   Terraform's plan is correct about the containers, but it cannot know how the application uses the value. Changing a
   database password needs a real step, such as `ALTER USER`, not only a new variable.

Destroy everything when you are done.

</details>

## Exercise 5 — Lifecycle rules and `terraform_data`

Lesson: [Lifecycle rules and `terraform_data`](../05-lifecycle-and-terraform-data.md)

Use a copy of [`examples/lifecycle/`](../examples/lifecycle/).

1. Add `create_before_destroy = true` to the `lifecycle` block. Apply, then apply with `-var release=2`. What happens?
2. Look at `terraform state list` and the value of `terraform_data.release`. Did the failed apply change anything?
3. What would the configuration need for `create_before_destroy` to work?
4. For each case, which lifecycle argument fits, if any? (a) A volume with customer data. (b) A container whose
   memory an autoscaling script changes during the day. (c) A plan that shows a change you do not understand.

<details>
<summary>Solution</summary>

1. The second apply fails:

   ```text
   Error: Unable to create container: Error response from daemon: Conflict. The container name "/lele-web" is already in use by container "ce1811137d10...". You have to remove (or rename) that container to be able to reuse that name.
   ```

   Terraform tried to create the new container **before** deleting the old one, and Docker does not allow two
   containers with the same name.
2. `terraform_data.release` already has `"2"`: Terraform applies in steps and does not roll back what succeeded.
   The old container is still running. Fix the problem and apply again.
3. The two copies must be able to exist at the same time: a unique name (for example `"lele-web-${var.release}"`)
   **and** no fixed host port, because port 8080 can only be bound once. In real systems, something in front, such as
   a load balancer, sends traffic to whichever copy exists.
4. (a) `prevent_destroy`. (b) `ignore_changes = [memory, memory_swap]`, if you decide the script owns that value.
   (c) None. Find out why the plan shows it; a lifecycle rule would only hide the problem.

Destroy everything when you are done.

</details>
