# 04 — Testing and quality

Catch mistakes before `apply`: formatting, validation, linting, automated tests, and security scanning. This topic
ends with the guided project, which rebuilds the LeLe Shop stack from `lele-docker` as tested Terraform modules.

## Levels

Lessons are being written. This outline lists what each level will contain
([ADR-0011](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0011-repository-creation-and-work-in-progress-limit.md)).

| Level | You will be able to | Estimated time |
| --- | --- | --- |
| 00 — Prerequisites | Check that you have what this topic needs | 15 min |
| 01 — Beginner | Format, validate, and lint code, and use lock files | 2–3 h |
| 02 — Intermediate | Test modules with `terraform test`, add conditions and checks, scan for misconfigurations, and complete the guided project | 8–10 h |
| Interview preparation | Answer common interview questions about testing Infrastructure as Code | 1–2 h |

Levels `03-advanced` (policy as code with OPA and Conftest) and `04-expert` (testing strategy for large estates)
are planned after the first milestone.

## Planned lessons

### 00 — Prerequisites

Links to topics [01](../01-terraform-basics/README.md) to [03](../03-modules/README.md), levels `00` to `02`,
and installing TFLint.

### 01 — Beginner

1. `terraform fmt` and `terraform validate`.
2. Linting with TFLint.
3. Lock files: what `.terraform.lock.hcl` protects you from.

### 02 — Intermediate

1. Testing modules with `terraform test`.
2. Mock providers: tests without real infrastructure.
3. Preconditions, postconditions, and `check` blocks.
4. Scanning for misconfigurations with Trivy.

**Guided project: the LeLe Shop local stack as code**
([ADR-0004](../docs/adr/0004-guided-project-local-stack-as-code.md)).
Step by step, the catalog service and PostgreSQL from `lele-docker` become Terraform modules with remote state,
tests, and a CI job that applies, checks, and destroys the stack.

Challenge: create a second environment from the same modules.
