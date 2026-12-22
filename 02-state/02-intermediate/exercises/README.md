# Exercises — 02 Intermediate

One exercise per lesson. Work in a folder outside the repository unless the exercise says otherwise. Try each exercise
before you open the solution.

## Exercise 1 — Remote state and locking

Lesson: [Remote state and locking](../01-remote-state-and-locking.md)

Start the backend, and apply [`remote-state/app/`](../examples/remote-state/app/).

1. Copy the `app` folder. In the copy, rename the resource to `docker_container.other`, the container to `lele-other`,
   and use host port 8090. Leave `schema_name` as it is, run `terraform init`, and **only plan**. What would happen?
2. Fix it, and plan again.
3. Set a wrong password in `PG_CONN_STR` and plan. Does Terraform fall back to a local state?
4. A teammate suggests `-lock=false` because "the lock is annoying". What do you answer?

<details>
<summary>Solution</summary>

1. Both folders use the same state, so Terraform thinks the first web server was removed from the code:

   ```text
     # docker_container.other will be created
     # docker_container.web will be destroyed
     # (because docker_container.web is not in configuration)
   Plan: 1 to add, 0 to change, 1 to destroy.
   ```

2. Give the copy its own schema, for example `schema_name = "shop_other"`, and run `terraform init -reconfigure`:
   use this **new, empty** state, and do not copy the old one. The plan is now `2 to add, 0 to change, 0 to destroy`.
3. No. It stops: `Error: pq: password authentication failed for user "terraform"`. Working with an empty state instead
   would be dangerous.
4. The lock is telling you that someone else is changing the same infrastructure now. Without it, both runs start from
   the same state, and the last one to write erases what the other recorded. Use `-lock-timeout` to wait.

Destroy the app first, then the backend.

</details>

## Exercise 2 — Importing existing resources

Lesson: [Importing existing resources](../02-importing-existing-resources.md)

1. Create a volume by hand: `docker volume create --label env=dev lele-ex-data`. Import it with an `import` block and code
   you write yourself. Your goal is a plan with nothing but the import.
2. What is the real risk if the plan says `1 to import, 1 to add, 0 to change, 1 to destroy`?
3. For each item, import or recreate? (a) A production database. (b) A web container without data. (c) A DNS zone.

<details>
<summary>Solution</summary>

1. The complete code:

   ```hcl
   import {
     to = docker_volume.data
     id = "lele-ex-data"
   }

   resource "docker_volume" "data" {
     name = "lele-ex-data"

     labels {
       label = "env"
       value = "dev"
     }
   }
   ```

   The plan ends with `Plan: 1 to import, 0 to add, 0 to change, 0 to destroy.` If you forget the label, the plan wants
   to replace the volume: labels cannot be changed on an existing one.
2. Terraform would import the volume and then immediately delete it, with its data, to create a new empty one.
3. (a) Import: it holds data. (b) Recreate: it is disposable. (c) Import: recreating it changes its name servers and
   breaks the domain.

Run `terraform destroy` when you are done.

</details>

## Exercise 3 — Refactoring

Lesson: [Refactoring with `moved` and `removed`](../03-refactoring-with-moved-and-removed.md)

Start from [`refactoring/before/`](../examples/refactoring/before/), applied in a copy.

1. Rename `docker_image.web` to `docker_image.nginx`, with no change to real objects.
2. Now also change the network's `name` from `lele-sites` to `lele-frontends`, and rename the resource to
   `docker_network.frontends` with a `moved` block. Plan, and explain the result.
3. How would you split this work into pull requests?

<details>
<summary>Solution</summary>

1. Change the resource name and the reference in `docker_container.site`, and add:

   ```hcl
   moved {
     from = docker_image.web
     to   = docker_image.nginx
   }
   ```

   The plan shows `has moved to` and `0 to add, 0 to change, 0 to destroy`.
2. The address moves, but the object is replaced anyway, and the containers with it:

   ```text
     # docker_container.site[0] must be replaced
     # docker_container.site[1] must be replaced
     # docker_network.frontends must be replaced
     # (moved from docker_network.this)
         ~ name = "lele-sites" -> "lele-frontends" # forces replacement
   Plan: 3 to add, 0 to change, 3 to destroy.
   ```

   `moved` changes an address in state. Docker cannot rename a network, so a new `name` needs a new network.
3. Two pull requests. The first has only the address changes, and its plan must be all zeros. The second has the real
   change, with its downtime planned.

Destroy everything when you are done.

</details>

## Exercise 4 — Drift

Lesson: [Drift: when reality and state disagree](../04-drift.md)

Apply a copy of [`state-basics/`](../../01-beginner/examples/state-basics/).

1. Rename the container by hand: `docker rename lele-shop-web lele-renamed`. What does Terraform plan, and why is it
   more than a rename?
2. Rename it back. Then raise the memory limit with `docker update --memory 256m --memory-swap 256m lele-shop-web`, and
   make **reality** win, so that the plan is empty and 256 stays.
3. Write a short script that prints `drift` or `no drift`, and fails on errors.

<details>
<summary>Solution</summary>

1. The container must be replaced:

   ```text
     # docker_container.web must be replaced
         ~ name = "lele-renamed" -> "lele-shop-web" # forces replacement
   ```

   Docker can rename a container, but this provider treats `name` as an attribute that needs a new object. What the
   provider supports decides, not only what the platform can do.
2. Change `memory` and `memory_swap` to `256` in `main.tf`. The next plan says `No changes`. `apply -refresh-only` alone
   is not enough: it updates the state, not the code.
3. One way to do it:

   ```bash
   #!/usr/bin/env bash
   terraform plan -detailed-exitcode -input=false > /dev/null
   case $? in
     0) echo "no drift" ;;
     2) echo "drift" ;;
     *) echo "error" >&2; exit 1 ;;
   esac
   ```

   This reports any difference, including code that was changed but not applied yet. Run it on the code that was last
   applied, usually the `main` branch.

Destroy everything when you are done.

</details>
