# AGENTS.md

Instructions for AI coding agents (any provider) working in `lele-terraform`.
The ecosystem-wide rules in [lele-playground/AGENTS.md](https://github.com/lele4all/lele-playground/blob/main/AGENTS.md) also apply.

## Project context

- `lele-terraform` teaches Infrastructure as Code with Terraform. AWS service concepts belong to `lele-aws`, Kubernetes
  objects to `lele-kubernetes`, and application code to `lele-docker`: link to them, never copy them here.
- Topics are ordered folders (`01-terraform-basics` to `06-cloud-infrastructure`). Levels `00`–`05` live **inside each topic**
  ([ADR-0001](docs/adr/0001-topics-levels-and-shared-lint-configuration.md)).
- Levels `00`–`02` use only local providers and Docker. No lesson before level `03` needs a cloud account
  ([ADR-0003](docs/adr/0003-local-first-targets-and-cloud-costs.md)).
- Lessons use the Terraform CLI; every example must also work with OpenTofu
  ([ADR-0002](docs/adr/0002-terraform-cli-with-opentofu-compatibility.md)).

## Rules

1. Write all repository content in English.
2. Do not change accepted ADRs silently. If a task conflicts with one, stop and explain the conflict.
3. Do not create empty level folders or placeholder lesson files. Topic READMEs list the planned lessons instead.
4. Every example declares `required_version` and provider version constraints, and commits `.terraform.lock.hcl`.
   Child modules live in a `modules/` folder, state only a minimum provider version (`>=`), and have no lock file.
   The same applies to test helpers in a `tests/` folder.
   Pin images by version tag (never `latest`) and GitHub Actions by commit SHA.
5. Use only language features that both Terraform and OpenTofu support, except in the one level `03` lesson that compares them.
6. Every command in a lesson must have been executed with the pinned Terraform version. Never claim a command ran if it did not.
7. Never commit state files, real secrets, or real `*.tfvars` files. Commit `*.tfvars.example` with obviously fake values.
8. Real cloud resources appear only in `05-real-world-projects`, with a cost estimate, tags, a destroy step, and an
   emulator-only alternative. CI never uses cloud credentials.
9. Deliberately insecure examples are listed in `.trivyignore` with the reason and the lesson that uses them.
10. Do not add maturity labels (Planning, Beta, Stable, Deprecated).

## Content conventions

- [Repository layout](https://github.com/lele4all/lele-playground/blob/main/docs/conventions/repository-layout.md)
- [Content style guide](https://github.com/lele4all/lele-playground/blob/main/docs/conventions/content-style-guide.md)
- [Naming conventions](https://github.com/lele4all/lele-playground/blob/main/docs/conventions/naming.md)
- When a level is completed, update the progress table in [README.md](README.md) and ask the maintainer to update the playground catalog.

## Checks in this repository

```bash
npx markdownlint-cli2 "**/*.md"
lychee --config lychee.toml --offline .
terraform fmt -check -recursive
tflint --recursive --config "$(pwd)/.tflint.hcl"
trivy config --skip-dirs .github --severity CRITICAL,HIGH --exit-code 1 .
# For each example folder:
terraform -chdir=<folder> init -backend=false && terraform -chdir=<folder> validate
tofu -chdir=<folder> init -backend=false && tofu -chdir=<folder> validate
# For each folder with tests/*.tftest.hcl:
terraform -chdir=<folder> init && terraform -chdir=<folder> test
tofu -chdir=<folder> init && tofu -chdir=<folder> test
# The guided project, on the local Docker Engine (also with CLI=tofu):
CLI=terraform ./04-testing-and-quality/02-intermediate/guided-project/ci/end-to-end.sh
```

`tofu init` adds its own entries to `.terraform.lock.hcl`. Do not commit them.

The `docs-quality` and `terraform` GitHub Actions workflows run the same checks.

## Workflow

- Trunk-based development: short-lived branches from `main`, one pull request per lesson group.
- Commit messages follow Conventional Commits (`docs:`, `feat:`, `fix:`, `ci:`, `chore:`).
- Report what changed, why, the files touched, the checks run with their results, known limitations, and next steps.
