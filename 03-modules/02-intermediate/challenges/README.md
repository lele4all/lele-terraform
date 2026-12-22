# Challenges — 02 Intermediate

## Challenge: two copies, one module

A year ago, someone created the `prod` environment of the LeLe storefronts by copying the `dev` folder. Since then, both have
been edited by hand. Nobody can say which differences are on purpose, and the last fix reached only one of them.

Replace the copies with one module and two small callers, **without recreating a single container**.

## Setup

The two configurations are in [`two-environments/`](two-environments/).

```bash
mkdir -p ~/tf-exercises
cp -r 03-modules/02-intermediate/challenges/two-environments ~/tf-exercises/
cd ~/tf-exercises/two-environments
for env in dev prod; do terraform -chdir=$env init && terraform -chdir=$env apply -auto-approve; done
docker ps --no-trunc --format '{{.ID}} {{.Names}}' | sort > before.txt
```

## Requirements

1. Compare the two files, and write a short table with **every** difference: is it intended, or an accident? Give a reason.
2. Write one module that both environments call. It has the standard files, descriptions, at least one useful validation, and a
   README with its inputs and outputs.
3. Inputs exist only for intended differences.
4. The work has two steps, each with its own plan, as if each were a pull request:
   - **Step 1, refactoring:** the code moves into the module, and nothing real changes. If you need a temporary input to keep an
     accidental difference, add it here.
   - **Step 2, alignment:** remove the accidental differences, and any temporary input.
5. After step 2, both environments have the same outputs.

## Acceptance criteria

- The plans of step 1 say `0 to add, 0 to change, 0 to destroy` in both environments.
- The plans of step 2 destroy nothing.
- `docker ps --no-trunc --format '{{.ID}} {{.Names}}' | sort | diff before.txt -` prints nothing.
- Each `main.tf` contains no `resource` blocks.
- Creating a third environment, `staging`, takes one new file and no change to the module.
- `terraform fmt -check -recursive` passes, and `terraform validate` passes in both environments.

Hint: `diff dev/main.tf prod/main.tf` is a good start.

## Clean up

Run `terraform destroy` in every environment.

No solution is provided. Share your module in
[Discussions](https://github.com/lele4all/lele-playground/discussions) if you want feedback.
