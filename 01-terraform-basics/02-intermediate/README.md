# 02 — Intermediate

Write configurations that adapt: read what already exists, compute values with expressions and templates, create many
resources from one block, control the order of work, and change how Terraform replaces and protects resources.

## Learning objectives

By the end of this level you will be able to:

- Read existing objects with data sources, and pin an image by digest.
- Use locals, conditional and `for` expressions, built-in functions, and `templatefile`, and test them in `terraform console`.
- Choose between `count` and `for_each`, and predict what each does when an item is removed.
- Explain implicit dependencies, use `depends_on` only when needed, and read the dependency graph.
- Use `lifecycle` rules (`prevent_destroy`, `ignore_changes`, `replace_triggered_by`, `create_before_destroy`) and the
  built-in `terraform_data` resource.

## Expected outcome

You can run a small shop stack, a PostgreSQL database with a generated password and a web server on a private network,
and a set of web sites from one map variable, with no hard-coded values, and explain the plan before you apply it.

## Prerequisites

[01 — Beginner](../01-beginner/README.md).

## Estimated time

5–6 hours, plus 1–2 hours for the challenge.

## Lessons

| # | Lesson | Time |
| --- | --- | --- |
| 1 | [Data sources: read what already exists](01-data-sources.md) | 45 min |
| 2 | [Expressions, functions, and templates](02-expressions-and-functions.md) | 1 h 15 min |
| 3 | [`count` and `for_each`](03-count-and-for-each.md) | 1 h 15 min |
| 4 | [Dependencies: implicit references and `depends_on`](04-dependencies.md) | 1 h |
| 5 | [Lifecycle rules and `terraform_data`](05-lifecycle-and-terraform-data.md) | 1 h |

Exercises for every lesson, with solutions, are in [exercises/](exercises/README.md).
The level ends with a [challenge](challenges/README.md#challenge-three-shops-from-one-map), without a solution.
The configurations used in the lessons are in [examples/](examples/).

Providers used in this level: `kreuzwerker/docker` 4.7, `hashicorp/local` 2.9, and `hashicorp/random` 3.9. Images:
`nginxinc/nginx-unprivileged:1.30-alpine`, `alpine:3.25`, and `postgres:18-alpine`.
Commands were run with Terraform 1.17.3, OpenTofu 1.13.12, and Docker Engine 29 on Linux.
