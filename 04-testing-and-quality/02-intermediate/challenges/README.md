# Challenge — a second environment

Use everything from the guided project. There is no solution here: the acceptance criteria tell you when you are done.

## Scenario

The LeLe Shop team likes the catalog stack, and asks for two environments on the same Docker Engine:

- **`dev`**: a developer uses it all day.
- **`ci`**: an automated job creates it, tests it, and destroys it, while `dev` keeps running.

## Requirements

1. Both environments use the same modules, `database` and `service`. No resource block is copied between environments.
2. Both can run at the same time: names, networks, volumes, and ports do not collide.
3. Each environment has its own state in the `pg` backend. A mistake in one cannot destroy the other.
4. The API of `ci` gets 128 MiB of memory, and the API of `dev` 256 MiB. `service` gets a new optional input for this, with a validation and
   tests. Existing callers do not change.
5. The end-to-end script tests `ci` only, and never touches `dev`.

Start from a copy of the guided project. You choose between folders and workspaces: write three sentences in a README that defend your
choice ([Environments](../../../03-modules/02-intermediate/04-environments.md) can help).

## Acceptance criteria

- [ ] `docker ps` shows four healthy catalog containers with both environments up, and both APIs answer `/health`.
- [ ] A product added in `dev` does not appear in `ci`.
- [ ] After `ci` is destroyed, `dev` still has its data, and a plan in `dev` shows no resource changes.
- [ ] The end-to-end script passes while `dev` is running, and its "nothing is left" test still finds a leftover of `ci`.
- [ ] `terraform test` passes in both modules, with a test for the memory input and one for a rejected value.
- [ ] `terraform fmt -check -recursive`, `terraform validate`, and `tflint` have no findings.

## Think about it

- You need to add a cache to both environments. How many files do you change?
- Two `ci` jobs start at the same time on one machine. What breaks first, and how would you fix it?

## Cleanup

Destroy both environments first, and the state backend last.
