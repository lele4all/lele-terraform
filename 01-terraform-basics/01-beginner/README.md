# 01 — Beginner

Write your first Terraform configurations, run the core workflow, and manage a real web server in Docker with
variables and outputs, then run the same code with OpenTofu.

## Learning objectives

By the end of this level you will be able to:

- Read the parts of a configuration: the `terraform` block, providers, resources, variables, and outputs.
- Run `init`, `validate`, `fmt`, `plan`, `apply`, and `destroy`, and read the plan symbols `+`, `~`, `-/+`, and `-`.
- Manage Docker images and containers with the `kreuzwerker/docker` provider, and check the result with the Docker CLI.
- Make a configuration reusable with typed, validated variables, set them in four ways, and report values with outputs.
- Explain the difference between Terraform and OpenTofu, and run the same configuration with both.

## Expected outcome

From an empty folder, you can write a configuration that runs a hardened nginx container on a port you choose,
apply it, open it in your browser, change the port with a variable, explain every symbol in the plan, and destroy
everything, leaving nothing behind.

## Prerequisites

[00 — Prerequisites](../00-prerequisites/README.md): Terraform 1.17.3 installed and Docker running.

## Estimated time

4–5 hours.

## Lessons

| # | Lesson | Time |
| --- | --- | --- |
| 1 | [Your first configuration](01-your-first-configuration.md) | 45 min |
| 2 | [The core workflow: init, plan, apply, destroy](02-the-core-workflow.md) | 1 h |
| 3 | [Providers and resources: a web server in Docker](03-providers-and-resources.md) | 1 h |
| 4 | [Input variables and outputs](04-variables-and-outputs.md) | 1 h |
| 5 | [Terraform and OpenTofu](05-terraform-and-opentofu.md) | 30 min |

Exercises for every lesson, with solutions, are in [exercises/](exercises/README.md).
The configurations used in the lessons are in [examples/](examples/).

Providers used in this level: `hashicorp/local` 2.9 and `kreuzwerker/docker` 4.7. Image: `nginxinc/nginx-unprivileged:1.30-alpine`.
Commands were run with Terraform 1.17.3, OpenTofu 1.13.12, and Docker Engine 29 on Linux.
