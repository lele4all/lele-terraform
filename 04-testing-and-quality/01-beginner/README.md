# 01 — Beginner

Catch mistakes in seconds, before any plan: consistent formatting, valid code, linting, and provider versions that nobody can
change behind your back.

## Learning objectives

By the end of this level you will be able to:

- Format and validate a configuration, and say what each command does not catch.
- Find problems that `validate` accepts, with TFLint.
- Explain what `.terraform.lock.hcl` protects you from, and upgrade a provider on purpose.

## Expected outcome

You can take an untidy configuration to zero findings, and explain each line of the pull request that upgrades a provider.

## Prerequisites

[00 — Prerequisites](../00-prerequisites/README.md).

## Estimated time

2–3 hours.

## Lessons

| # | Lesson | Time |
| --- | --- | --- |
| 1 | [Format and validate](01-format-and-validate.md) | 30 min |
| 2 | [Linting with TFLint](02-linting-with-tflint.md) | 45 min |
| 3 | [Lock files](03-lock-files.md) | 45 min |

Exercises for every lesson, with solutions, are in [exercises/](exercises/README.md).

Commands were run with Terraform 1.17.3 and TFLint 0.66.0 on Linux. Nothing in this level creates a container.

## Next

[02 — Intermediate](../02-intermediate/README.md)
