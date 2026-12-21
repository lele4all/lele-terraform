---
status: accepted
date: 2026-12-21
decision-makers: LeLe maintainer
---

# 0001 — Topics, levels per topic, and the shared `.tflint.hcl`

## Context and Problem Statement

`lele-terraform` is the fourth technology repository and the Infrastructure as Code step of the Containers to Cloud path.
Levels `00`–`05` are applied per topic
([ADR-0005](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0005-learning-content-structure.md)), and the
scaffold must list the planned lessons of levels `00`–`02`
([ADR-0011](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0011-repository-creation-and-work-in-progress-limit.md)).
The topic list must teach Terraform the way engineers use it at work, without turning into AWS or Kubernetes lessons.

## Decision Drivers

- Engineers meet Terraform in a predictable order: the language and workflow, state, modules, testing, delivery, then cloud.
- Levels `00`–`02` must run without a cloud account ([ADR-0003](0003-local-first-targets-and-cloud-costs.md)).
- The layout convention must stay the same across repositories.

## Considered Options

1. Six topics in the order engineers meet them, four of them in the first milestone.
2. Topics that follow the Terraform Associate certification objectives.
3. One topic per provider (Docker, Kubernetes, AWS).

## Decision Outcome

Chosen option: **1**, because it teaches Infrastructure as Code skills that transfer across providers. Option 3 would
repeat the same concepts per provider. Certification objectives are covered by the interview folders instead.

| Topic | Levels planned | In the first milestone |
| --- | --- | --- |
| `01-terraform-basics` | 00–04 | 00–02 |
| `02-state` | 00–04 | 00–02 |
| `03-modules` | 00–04 | 00–02 |
| `04-testing-and-quality` | 00–04 | 00–02 and the guided project |
| `05-delivery-workflows` | 03–04 | – |
| `06-cloud-infrastructure` | 03–05 | – |

- `01-terraform-basics/00-prerequisites/` explains Infrastructure as Code and installs Terraform (and, optionally, OpenTofu).
  It links to `lele-docker` for Docker and Git instead of repeating them.
- Later topics' `00-prerequisites` only link back to the topics they need.
- Security basics (no secrets in code or variable files, state treated as sensitive, pinned providers, least privilege)
  are taught from level `01` in every topic.
- The guided project lives in `04-testing-and-quality/02-intermediate/guided-project/`
  ([ADR-0004](0004-guided-project-local-stack-as-code.md)).
- A root `.tflint.hcl` holds the one TFLint configuration that every example uses. It is the only addition to the
  [repository layout convention](https://github.com/lele4all/lele-playground/blob/main/docs/conventions/repository-layout.md).
- Each topic README lists the planned lessons of levels `00`–`02`. Level folders appear with their first lesson;
  empty lesson files are never committed. Folders for `05-delivery-workflows` and `06-cloud-infrastructure` are
  created with their first lesson.

### Definition of "levels 00–02 complete"

The repository frees its content slot under ADR-0011 when:

- Topics `01` to `04` have levels `00`–`02` published, each level with a `README.md` that states learning
  objectives, expected outcomes, and estimated time.
- Each lesson has an explanation, a runnable example, and an exercise with a solution.
- Each of those topics has an `interview/` folder.
- The guided project applies from a clean clone with one documented command, passes `terraform test`, and destroys cleanly.
- The `docs-quality` and `terraform` workflows are green on `main`.
- The playground catalog lists `lele-terraform` with levels `00`–`02`.

### Consequences

- Good, because every topic works with providers that need only a laptop.
- Good, because one lint configuration keeps every example consistent.
- Bad, because AWS appears only after the first milestone. Mitigation: `lele-aws` teaches AWS concepts in parallel,
  and `06-cloud-infrastructure` links to it.
