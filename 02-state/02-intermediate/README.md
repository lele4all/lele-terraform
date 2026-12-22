# 02 — Intermediate

Work with state the way a team does: store it in a shared place with locking, bring existing resources under control,
reorganize code without recreating anything, and deal with changes made outside Terraform.

## Learning objectives

By the end of this level you will be able to:

- Store state in PostgreSQL with the `pg` backend, migrate a local state to it, and explain what locking prevents.
- Import resources that were created by hand, and judge when importing is a bad idea.
- Rename resources, move from `count` to `for_each`, and stop managing a resource, all without destroying anything.
- Detect drift, and decide whether the code or reality should win.

## Expected outcome

You can take a running stack with poor names and local state, move its state to a shared backend, and reorganize it
with a plan that says `0 to add, 0 to change, 0 to destroy`.

## Prerequisites

[01 — Beginner](../01-beginner/README.md).

## Estimated time

5–6 hours, plus 1–2 hours for the challenge.

## Lessons

| # | Lesson | Time |
| --- | --- | --- |
| 1 | [Remote state and locking](01-remote-state-and-locking.md) | 1 h 30 min |
| 2 | [Importing existing resources](02-importing-existing-resources.md) | 1 h |
| 3 | [Refactoring with `moved` and `removed`](03-refactoring-with-moved-and-removed.md) | 1 h |
| 4 | [Drift: when reality and state disagree](04-drift.md) | 45 min |

Exercises for every lesson, with solutions, are in [exercises/](exercises/README.md).
The level ends with a [challenge](challenges/README.md), without a solution.
The configurations used in the lessons are in [examples/](examples/).

Providers used in this level: `kreuzwerker/docker` 4.7 and `hashicorp/random` 3.9. Images:
`nginxinc/nginx-unprivileged:1.30-alpine` and `postgres:18-alpine`.
Commands were run with Terraform 1.17.3 and Docker Engine 29 on Linux. Your IDs will differ.
