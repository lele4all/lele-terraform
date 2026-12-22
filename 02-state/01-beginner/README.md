# 01 — Beginner

Learn what the state file is, how to read it safely, and why it must be protected like a password.

## Learning objectives

By the end of this level you will be able to:

- Explain what state maps, and what happens when it is lost.
- Inspect state with `state list`, `state show`, `output`, and `show -json`, without opening the file.
- Find a secret in a state file and in a saved plan, and list the measures that protect them.

## Expected outcome

Given a folder with a state file, you can say what Terraform manages there, which real object each resource is, and
which secrets the file exposes.

## Prerequisites

[00 — Prerequisites](../00-prerequisites/README.md).

## Estimated time

2–3 hours.

## Lessons

| # | Lesson | Time |
| --- | --- | --- |
| 1 | [What state is, and why Terraform needs it](01-what-is-state.md) | 45 min |
| 2 | [Inspecting state](02-inspecting-state.md) | 30 min |
| 3 | [State and secrets](03-state-and-secrets.md) | 45 min |

Exercises for every lesson, with solutions, are in [exercises/](exercises/README.md).
All lessons use one configuration: [examples/state-basics/](examples/state-basics/).

Commands were run with Terraform 1.17.3 and Docker Engine 29 on Linux. Your IDs and generated values will differ.
