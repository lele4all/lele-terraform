---
status: accepted
date: 2026-12-21
decision-makers: LeLe maintainer
---

# 0004 — Guided project: the LeLe Shop local stack as code

## Context and Problem Statement

The first milestone needs one guided project that uses every topic and produces a portfolio result. LeLe uses one
e-commerce domain (decision 6), and `lele-docker` already runs the LeLe Shop catalog service with PostgreSQL in Docker Compose.

## Decision Drivers

- Teach Infrastructure as Code, not application code.
- Zero cost, and the same result locally and in CI.
- Show the senior signals: state handled safely, reusable modules, automated tests.

## Considered Options

1. Rebuild the Compose stack from `lele-docker` with Terraform and the Docker provider, as modules with tests.
2. Deploy the catalog to Kind with the Kubernetes and Helm providers.
3. Deploy to AWS Emulator.

## Decision Outcome

Chosen option: **1**, because it depends only on the catalog image and Docker. Option 2 needs `lele-kubernetes`
content, and option 3 depends on emulator coverage; both become level `03` exercises.

- **Location:** `04-testing-and-quality/02-intermediate/guided-project/`.
- **Input:** the catalog service image at a released version, pinned by digest, as shared under
  [ADR-0012](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0012-sharing-application-images-between-repositories.md).
  If that image is not published yet, the project builds it with the Docker provider from a pinned `lele-docker` Git tag.
- **Steps:** a network, a volume, and a PostgreSQL container; the catalog container wired through variables and outputs,
  with the password from `random_password`; state in the `pg` backend and a refactor with `moved` blocks; `service` and
  `database` modules versioned with Git tags; `terraform test` with a mock provider, a `check` block that calls
  `/health` through the `http` provider, TFLint, and Trivy; a CI job that applies, checks, and destroys.
- **Deliverables:** README with problem statement, how to run, and expected results; Engineering Decisions; C4 context
  and container diagrams and a deployment diagram in Mermaid; Interview Talking Points.
- A challenge follows: a second environment (`dev` and `ci`) from the same modules, with requirements and acceptance
  criteria only.

### Consequences

- Good, because learners compare Compose and Terraform on the same stack they already know.
- Good, because the CI job proves the project works from a clean clone.
- Bad, because the generated password lands in state, in plain text. The project uses this to teach why state is
  sensitive, and level `03` shows the alternatives.
