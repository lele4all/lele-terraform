# 01 — Terraform basics

Describe infrastructure in code and let Terraform create it: from your first `terraform apply` to data sources,
loops, and dependencies. Everything runs on your own computer with Docker; no cloud account is needed.

## Levels

Lessons are being written. This outline lists what each level will contain
([ADR-0011](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0011-repository-creation-and-work-in-progress-limit.md)).

| Level | You will be able to | Estimated time |
| --- | --- | --- |
| 00 — Prerequisites | Explain what Infrastructure as Code is, and install Terraform and an editor | 1–2 h |
| 01 — Beginner | Write providers, resources, variables, and outputs, and run `init`, `plan`, `apply`, and `destroy` | 4–5 h |
| 02 — Intermediate | Use data sources, expressions, `count` and `for_each`, dependencies, and lifecycle rules | 5–6 h |
| Interview preparation | Answer common interview questions about Terraform's language and workflow | 1–2 h |

Levels `03-advanced` (provider configuration patterns, ephemeral values, the Kubernetes and Helm providers on Kind)
and `04-expert` (the dependency graph and the provider plugin protocol) are planned after the first milestone.

## Planned lessons

### 00 — Prerequisites

1. What Infrastructure as Code is, and the problems it solves.
2. What you need from [`lele-docker`](https://github.com/lele4all/lele-docker): Docker, the command line, and Git.
3. Install Terraform (and, optionally, OpenTofu) and set up your editor.

### 01 — Beginner

1. Your first configuration: a file with the `local` provider.
2. The core workflow: `init`, `plan`, `apply`, `destroy`.
3. Providers and resources: containers with the Docker provider.
4. Input variables and outputs.
5. Terraform and OpenTofu: the fork, the licenses, and running the same code with `tofu`.

### 02 — Intermediate

1. Data sources: read what already exists.
2. Expressions, functions, and `templatefile`.
3. `count` and `for_each`, and why the choice matters.
4. Dependencies: implicit references and `depends_on`.
5. Lifecycle rules and `terraform_data`.

Challenge: run three web containers from one map variable, each on its own port, with zero hard-coded values.
