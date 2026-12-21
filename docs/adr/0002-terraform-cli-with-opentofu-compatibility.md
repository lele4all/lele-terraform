---
status: accepted
date: 2026-12-21
decision-makers: LeLe maintainer
---

# 0002 — Terraform CLI in lessons, OpenTofu compatibility checked in CI

## Context and Problem Statement

In August 2023 HashiCorp moved Terraform from the Mozilla Public License 2.0 to the Business Source License 1.1, and
HashiCorp is now part of IBM. OpenTofu is the MPL 2.0 fork under the Linux Foundation. Both read the same language
for everything taught up to level `02`, but they have different registries and some features of their own.
LeLe content is MIT and CC BY 4.0, and learners must be free to use either tool.

## Decision Drivers

- Job descriptions and the certification name Terraform.
- LeLe's open-source mission and licenses.
- One maintainer: one set of examples, not two.
- Licensing risk: a future change to Terraform's terms or distribution.

## Considered Options

1. Terraform CLI in lessons; every example also validated with OpenTofu in CI.
2. OpenTofu CLI in lessons; Terraform as the alternative.
3. Terraform only.

## Decision Outcome

Chosen option: **1**. The BSL restricts only products that compete with HashiCorp, so learning and teaching with the
Terraform CLI is allowed.

- Lessons show `terraform` commands. `01-terraform-basics/01-beginner` has one lesson on the fork, the two licenses,
  and how to run the same examples with `tofu`.
- Examples use only the language that both tools support. Features unique to one tool (for example OpenTofu state
  encryption or Terraform-only blocks) appear only in one level `03` lesson that compares them.
- CI validates every configuration with both CLIs ([ADR-0005](0005-terraform-ci-checks-and-version-policy.md)).
- Lock files (`.terraform.lock.hcl`) are written with Terraform and record `registry.terraform.io` providers.
  OpenTofu resolves the same providers from `registry.opentofu.org` and adds its own entries in CI; those changes are
  never committed. The level `01` lesson on OpenTofu explains this difference.
- HCP Terraform and Terraform Enterprise are mentioned, never required.

### Consequences

- Good, because the portfolio matches the job market and learners can switch tools with one command.
- Good, because if Terraform's terms change again, OpenTofu is already tested and the switch is a find-and-replace.
- Bad, because CI runs validation twice. The cost is a few minutes on free runners.
- Bad, because some new Terraform features cannot be taught until level `03`.
- Revisit if the two languages diverge in a feature that levels `00`–`02` need.
