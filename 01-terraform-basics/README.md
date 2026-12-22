# 01 — Terraform basics

Describe infrastructure in code and let Terraform create it: from your first `terraform apply` to data sources,
loops, and dependencies. Everything runs on your own computer with Docker; no cloud account is needed.

## Levels

| Level | You will be able to | Estimated time |
| --- | --- | --- |
| [00 — Prerequisites](00-prerequisites/README.md) | Explain what Infrastructure as Code is, and install Terraform and an editor | 1–2 h |
| [01 — Beginner](01-beginner/README.md) | Write providers, resources, variables, and outputs, and run `init`, `plan`, `apply`, and `destroy` | 4–5 h |
| [02 — Intermediate](02-intermediate/README.md) | Use data sources, expressions, `count` and `for_each`, dependencies, and lifecycle rules | 5–6 h |
| [Interview preparation](interview/README.md) | Answer common interview questions about Terraform's language and workflow | 1–2 h |

Levels `03-advanced` (provider configuration patterns, ephemeral values, the Kubernetes and Helm providers on Kind)
and `04-expert` (the dependency graph and the provider plugin protocol) are planned after the first milestone.

## How to work through this topic

1. Read each lesson, then run its example from the repository root, in the order the lesson shows.
2. Do the lesson's exercise in a folder **outside** the repository, so you never commit state files.
3. Run `terraform destroy` before you move on. Every example uses the same container names and ports.
4. End level `02` with the [challenge](02-intermediate/challenges/README.md#challenge-three-shops-from-one-map), then
   practice the [interview questions](interview/README.md) out loud.

The examples need Docker running, and download providers from `registry.terraform.io` (or `registry.opentofu.org`
for OpenTofu) and images from Docker Hub.
