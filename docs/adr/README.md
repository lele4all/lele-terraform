# Architecture Decision Records

Decisions specific to `lele-terraform`, in [MADR](https://adr.github.io/madr/) format.
Ecosystem-wide decisions live in [lele-playground](https://github.com/lele4all/lele-playground/tree/main/docs/adr).

| ADR | Decision | Status |
| --- | --- | --- |
| [0001](0001-topics-levels-and-shared-lint-configuration.md) | Topics, levels per topic, and the shared `.tflint.hcl` | Accepted |
| [0002](0002-terraform-cli-with-opentofu-compatibility.md) | Terraform CLI in lessons, OpenTofu compatibility checked in CI | Accepted |
| [0003](0003-local-first-targets-and-cloud-costs.md) | Local-first targets, learner environments, and cloud cost rules | Accepted |
| [0004](0004-guided-project-local-stack-as-code.md) | Guided project: the LeLe Shop local stack as code | Accepted |
| [0005](0005-terraform-ci-checks-and-version-policy.md) | Terraform CI checks and version policy | Accepted |

To propose a new decision, copy the
[ADR template](https://github.com/lele4all/lele-playground/blob/main/docs/adr/adr-template.md),
use the next number, and open a pull request.
