# 00 — Prerequisites

Check that you have what this topic needs. There are no new lessons here.

## Learning objectives

- Confirm that you can write, plan, and apply a configuration without help.
- Know which lesson to go back to for any gap.

## Expected outcome

You can answer "yes" to every row of the self-check, and `terraform version` and `docker ps` both work.

## Estimated time

15 minutes.

## Self-check

| Can you... | If not, study |
| --- | --- |
| Explain what a plan compares, and read `+`, `~`, `-/+`, and `-`? | [The core workflow](../../01-terraform-basics/01-beginner/02-the-core-workflow.md) |
| Run a container with the Docker provider? | [Providers and resources](../../01-terraform-basics/01-beginner/03-providers-and-resources.md) |
| Read an output with `terraform output -raw`? | [Input variables and outputs](../../01-terraform-basics/01-beginner/04-variables-and-outputs.md) |
| Say which address `count` and `for_each` give to each copy? | [`count` and `for_each`](../../01-terraform-basics/02-intermediate/03-count-and-for-each.md) |
| Explain why `sensitive` does not protect the state file? | [Dependencies](../../01-terraform-basics/02-intermediate/04-dependencies.md) |

Level `02` also stores state in PostgreSQL. You only need to know that it is a database server with tables; the lesson
gives you every command.

## Next

[01 — Beginner](../01-beginner/README.md)
