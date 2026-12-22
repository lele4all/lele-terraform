# Exercises — 01 Beginner

One exercise per lesson. Use a copy of [`examples/state-basics/`](../examples/state-basics/) outside the repository, and
apply it first. Try each exercise before you open the solution.

## Exercise 1 — What state is

Lesson: [What state is, and why Terraform needs it](../01-what-is-state.md)

1. Remove the web container by hand: `docker rm -f lele-shop-web`. Before you plan: is it still in state? What will
   the plan show?
2. Create a network by hand: `docker network create lele-by-hand`. Does the plan mention it? Why?
3. A teammate has the same code on another computer, but not your state file. What happens when they run
   `terraform apply` against the same Docker Engine?

<details>
<summary>Solution</summary>

1. It is still in state: `terraform state list` shows `docker_container.web`. During the plan, Terraform asks Docker,
   finds that the container is gone, and plans to create it:

   ```text
     # docker_container.web will be created
   Plan: 1 to add, 0 to change, 0 to destroy.
   ```

2. No. The network is in neither the code nor the state, so Terraform does not know about it and does not look for it.
   Remove it with `docker network rm lele-by-hand`.
3. Their Terraform has an empty state, so it plans to create everything. Here it fails because the names are taken. The
   team needs **shared** state, which is level `02`.

</details>

## Exercise 2 — Inspecting state

Lesson: [Inspecting state](../02-inspecting-state.md)

1. Which user does the web container run as? Find it with a `terraform state` command.
2. Write one command that prints only the subnet of the network, for use in a script.
3. Why is `terraform output -raw url` better in a script than reading `terraform.tfstate` with `grep`?

<details>
<summary>Solution</summary>

1. `terraform state show docker_container.web | grep ' user '` shows `user = "101"`.
2. With `jq`:

   ```bash
   terraform show -json | jq -r '.values.root_module.resources[]
     | select(.address == "docker_network.shop") | .values.ipam_config[0].subnet'
   ```

   Cleaner: add an output for it, and read it with `terraform output -raw`.
3. The file layout is internal and can change; with a remote backend there is no local file; and an output is a
   deliberate, documented interface.

</details>

## Exercise 3 — State and secrets

Lesson: [State and secrets](../03-state-and-secrets.md)

1. Print the generated key in three different ways.
2. Remove the `random_password` resource and its output from the code, and apply. Is the key still on your disk?
3. A colleague committed `terraform.tfstate` to a public repository an hour ago and has just deleted it in a new commit. What
   do you tell them?

<details>
<summary>Solution</summary>

1. For example: `terraform output -raw api_key`, `terraform output -json`, and `grep '"result":' terraform.tfstate`.
   `terraform show -json` works too.
2. Yes, in the backup: `grep -c '"result":' terraform.tfstate terraform.tfstate.backup` prints `0` for the state and
   `1` for the backup.
3. The file is still in the Git history, and may already have been copied. First **replace every secret** in that
   state. Then remove the file from history, add it to `.gitignore`, and move the state to a remote backend.

Destroy everything when you are done.

</details>
