---
status: accepted
date: 2026-12-21
decision-makers: LeLe maintainer
---

# 0003 — Local-first targets, learner environments, and cloud cost rules

## Context and Problem Statement

Terraform needs a provider to manage something real. Cloud providers need an account and can cost money, and the usual
local AWS emulator changed in 2026: on 23 March 2026 LocalStack ended its Community edition, so its image now needs an
account and an auth token, and its free Hobby plan is limited to non-commercial use. In November 2026 AWS released the
AWS Emulator, free and without an account, with gaps that vary by service. Learners need a free path that matches CI.

## Decision Drivers

- Free and local first (Master Prompt §11).
- Reuse the Docker setup from `lele-docker`
  ([its ADR-0003](https://github.com/lele4all/lele-docker/blob/main/docs/adr/0003-supported-learner-environments.md)).
- Keep the first milestone independent of `lele-aws` and `lele-kubernetes`.
- Stay compatible with the `lele-aws` choice of emulator.

## Considered Options

1. Docker provider through level `02`; Kind and an AWS emulator at level `03`; real AWS only at level `05`.
2. Kubernetes provider on Kind from level `01`.
3. LocalStack from level `01`.

## Decision Outcome

Chosen option: **1**.

| Levels | Targets | Account needed | Cost |
| --- | --- | --- | --- |
| `00`–`02` | `local`, `random`, `terraform_data`, `http`, and the `kreuzwerker/docker` provider; a PostgreSQL container for the `pg` backend | none | $0 |
| `03`–`04` | Kubernetes and Helm providers on Kind; AWS Emulator, with Moto server as the fallback and LocalStack Hobby as an optional path | none (LocalStack: its own account) | $0 |
| `05` | Real AWS, one region | AWS account | stated in each lesson |

- **Learner environment:** Docker as set up in `lele-docker`. Linux and Windows with WSL2 are tested; macOS is best effort.
  Levels `00`–`02` need no more than the 8 GB of RAM that `lele-docker` already asks for.
- **AWS emulation** follows the shared ecosystem decision on local AWS emulation, to be recorded in `lele-playground` by
  whichever of `lele-aws` and `lele-terraform` reaches AWS content first. Lessons configure the emulator endpoint
  in one place, so switching emulators is one variable. Telemetry is turned off in every example. Before level `03` is
  written, a spike applies every planned resource to the emulator and records what fails.
- **Real AWS rules:** every lesson that creates real resources starts with a cost estimate, sets up an AWS Budgets alert
  in its prerequisites, tags every resource with `project = lele-terraform`, ends with `terraform destroy` and a check
  that nothing is left, and offers an emulator-only alternative. Account and free-tier guidance is written once in
  `lele-aws` and linked here.

### Consequences

- Good, because the first milestone costs nothing and needs only Docker.
- Good, because a change in the emulator market, like LocalStack's in 2026, affects only levels `03` and later.
- Bad, because emulators do not enforce IAM policies. IAM is taught as design at level `03` and verified only on real AWS at level `05`.
- Bad, because Terraform-managed Docker containers are less common at work than cloud resources. They are a means to
  teach the workflow, and the lessons say so.
