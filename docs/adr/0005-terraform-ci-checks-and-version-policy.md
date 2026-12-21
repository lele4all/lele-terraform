---
status: accepted
date: 2026-12-21
decision-makers: LeLe maintainer
---

# 0005 — Terraform CI checks and version policy

## Context and Problem Statement

Every configuration must keep working as Terraform, OpenTofu, and providers change, on both CLIs
([ADR-0002](0002-terraform-cli-with-opentofu-compatibility.md)). CI must catch invalid and insecure code without trusting
third-party GitHub Actions more than necessary.

## Decision Drivers

- Free GitHub Actions minutes for public repositories.
- Supply-chain safety: the `trivy-action` compromise of March 2026 ([GHSA-69fq-xp46-6x23](https://github.com/aquasecurity/trivy/security/advisories/GHSA-69fq-xp46-6x23)).
- One maintainer: quarterly reviews, not constant updates.

## Decision Outcome

### Version policy

- Pinned today: **Terraform 1.17.3**, **OpenTofu 1.13.12**, **TFLint 0.66.0**, and Trivy as pinned in the shared workflow.
- Examples declare `required_version` and provider version constraints, and commit `.terraform.lock.hcl`.
- Tool versions are reviewed quarterly. Provider updates come through Dependabot once the first example exists.

### Workflows

| Workflow | Checks | Runs on |
| --- | --- | --- |
| `docs-quality` | Markdown lint and link check, shared from the organization `.github` repository | Every pull request, push, and weekly |
| `terraform` | `terraform fmt -check`; `init` and `validate` of every configuration with Terraform and OpenTofu; TFLint with `.tflint.hcl`; Trivy misconfiguration scan from the shared `.github` workflow | Changes to Terraform files, and weekly |

The `terraform` workflow grows with the content:

- With the first module tests: `terraform test` and `tofu test`.
- With the guided project: an end-to-end job that applies the stack on the runner's Docker, checks `/health`, and destroys it.

Rules for every workflow:

- Terraform, OpenTofu, and TFLint are downloaded at pinned versions and checked against a SHA-256 checksum.
  No third-party action installs them.
- Trivy runs through `reusable-trivy-config.yml` in `lele4all/.github`, called at `@main`
  ([ADR-0010](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0010-reusable-workflows-in-organization-repository.md)).
  It fails on CRITICAL or HIGH findings. A deliberately insecure lesson example is listed in `.trivyignore` with the
  reason and the lesson that uses it.
- Terraform runs `init` with `-lockfile=readonly`; OpenTofu may update the lock file inside the runner only.
- Third-party actions are pinned by commit SHA; `permissions` default to `contents: read`.
- CI never uses cloud credentials. Real-AWS lessons are run by the author, not by CI.

### Consequences

- Good, because a broken example fails in CI before a learner meets it, on both CLIs.
- Good, because Trivy is installed in one place for the whole ecosystem.
- Bad, because pinned tools need manual updates. Dependabot covers actions and, later, providers only.
