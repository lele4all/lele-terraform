# 02 — Intermediate

Design your own modules: extract one from a running configuration, combine modules, version them with Git, and run the same
code in several environments.

## Learning objectives

By the end of this level you will be able to:

- Extract a module from existing code without recreating its resources.
- Compose modules, and pass dependencies in instead of creating them inside.
- Version a module with Git tags, and handle a breaking change.
- Separate environments with folders or workspaces, and defend the choice.

## Expected outcome

You can replace copy-pasted configurations with one module and several small callers, with a plan that recreates nothing,
and explain how a change to the module reaches each environment.

## Prerequisites

[01 — Beginner](../01-beginner/README.md).

## Estimated time

5–6 hours, plus 1–2 hours for the challenge.

## Lessons

| # | Lesson | Time |
| --- | --- | --- |
| 1 | [Writing your first module](01-writing-your-first-module.md) | 1 h 15 min |
| 2 | [Composition: modules that work together](02-composition.md) | 1 h |
| 3 | [Module sources and versions with Git](03-module-sources-and-git-versions.md) | 1 h |
| 4 | [Environments: folders or workspaces](04-environments.md) | 1 h |

Exercises for every lesson, with solutions, are in [exercises/](exercises/README.md).
The level ends with a [challenge](challenges/README.md), without a solution.

The configurations are in [examples/](examples/). They share three modules in [examples/modules/](examples/modules/):
[`web`](examples/modules/web/README.md), [`database`](examples/modules/database/README.md), and
[`shop`](examples/modules/shop/README.md).

Commands were run with Terraform 1.17.3 and Docker Engine 29 on Linux. Your IDs will differ.
