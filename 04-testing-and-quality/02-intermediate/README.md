# 02 — Intermediate

Prove that your infrastructure code works, and keep proving it: automated tests, checks while Terraform runs, and security scanning.
The level ends with the guided project, where everything in this repository so far comes together.

## Learning objectives

By the end of this level you will be able to:

- Test a module with `terraform test`: plans, real infrastructure, and inputs that must be rejected.
- Run fast tests without Docker or credentials, with mock providers.
- Choose between a validation, a precondition, a postcondition, and a `check` block.
- Scan code with Trivy, handle an exception, and know what a scanner cannot see.

## Expected outcome

You can deliver a multi-container application as versioned Terraform modules, with a pipeline that applies, checks, and destroys it on
every change.

## Prerequisites

[01 — Beginner](../01-beginner/README.md).

## Estimated time

8–10 hours: 3 hours for the lessons, 5–6 hours for the guided project. The challenge takes 2 more hours.

## Lessons

| # | Lesson | Time |
| --- | --- | --- |
| 1 | [Testing modules with `terraform test`](01-testing-with-terraform-test.md) | 1 h |
| 2 | [Mock providers: tests without real infrastructure](02-mock-providers.md) | 45 min |
| 3 | [Conditions and checks](03-conditions-and-checks.md) | 45 min |
| 4 | [Scanning for misconfigurations with Trivy](04-scanning-with-trivy.md) | 30 min |

Exercises for every lesson, with solutions, are in [exercises/](exercises/README.md).
The configurations are in [examples/](examples/): [`tested-module`](examples/tested-module/) for lessons 1 and 2, and
[`conditions`](examples/conditions/) for lesson 3.

## Guided project

[**The LeLe Shop catalog as code**](guided-project/README.md): the API and the database from `lele-docker`, as Terraform modules with
remote state, tests, and end-to-end CI. Then try the [challenge](challenges/README.md), without a solution.

Commands were run with Terraform 1.17.3, Trivy 0.77.0, and Docker Engine 29 on Linux. Your IDs will differ.
