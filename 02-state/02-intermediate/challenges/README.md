# Challenges — 02 Intermediate

## Challenge: reorganize a running stack

You inherit the LeLe Shop storefronts. The stack works and has customers, but it grew without a plan: resources are called
`c`, `c2`, and `img2`, the storefronts are tracked by position, and the state is a file on the computer of a colleague who
leaves on Friday.

Clean it up **without stopping a single container**.

## Setup

```bash
mkdir -p ~/tf-exercises/running-stack
cp 02-state/02-intermediate/challenges/running-stack/{main.tf,.terraform.lock.hcl} ~/tf-exercises/running-stack/
cd ~/tf-exercises/running-stack
terraform init
terraform apply
docker ps --no-trunc --format '{{.ID}} {{.Names}}' | sort > before.txt
```

The starting configuration is in [`running-stack/main.tf`](running-stack/main.tf).

## Requirements

1. Every resource has a name that says what it is for. No `c`, `p`, `net1`, or `img2`.
2. The storefronts use `for_each` over a map from name to port, instead of `count` over a list.
3. The state moves to the `pg` backend from [lesson 1](../01-remote-state-and-locking.md), in its own schema. No password
   appears in any `.tf` file.
4. The volume `lele-storefronts-exports` now belongs to the data team. Terraform stops managing it, and it stays in Docker.
5. All state changes are made with blocks in the code (`moved`, `removed`), not with `terraform state` commands.
6. Work in at least **two** steps, each with its own plan, as if each were a pull request. Write one sentence for each
   step that tells a reviewer what to check.

## Acceptance criteria

- The plan of every step ends with `0 to add, 0 to change, 0 to destroy`.
- `docker ps --no-trunc --format '{{.ID}} {{.Names}}' | sort | diff before.txt -` prints nothing: the same containers are
  still running.
- `docker volume ls` still lists `lele-storefronts-exports`, and `terraform state list` does not.
- A final `terraform plan` says `No changes`.
- Removing `games` from the map plans the destruction of exactly one container.
- No `terraform.tfstate` or backup with secrets is left on your disk.
- `terraform fmt -check` and `terraform validate` pass.

## Clean up

Run `terraform destroy`, then `docker volume rm lele-storefronts-exports`, and destroy the backend last.

No solution is provided. Share your steps in
[Discussions](https://github.com/lele4all/lele-playground/discussions) if you want feedback.
