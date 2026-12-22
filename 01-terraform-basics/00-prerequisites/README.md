# 00 — Prerequisites

Get ready for Terraform: understand the problem Infrastructure as Code solves, check the skills you bring from
`lele-docker`, and install Terraform on your own computer.

## Learning objectives

By the end of this level you will be able to:

- Explain what Infrastructure as Code is, the difference between declarative and imperative tools, and where
  Terraform fits next to Docker Compose, Kubernetes manifests, and Ansible.
- Check that you have the Docker, Git, and terminal skills this repository builds on, and know where to fill any gap.
- Install Terraform at a pinned version, verify its checksum, and set up your editor.

## Expected outcome

`terraform version` prints `Terraform v1.17.3`, `docker run --rm alpine:3.25 echo ok` prints `ok`, and you can say in
two sentences why a team would describe its infrastructure in code instead of clicking through a console.

## Prerequisites

None beyond a computer that can run Docker: Linux, Windows with WSL2, or macOS. You need about 8 GB of RAM and
5 GB of free disk space. No cloud account is needed in this repository until level `03`.

## Estimated time

1–2 hours.

## Lessons

| # | Lesson | Time |
| --- | --- | --- |
| 1 | [What Infrastructure as Code is](01-what-is-infrastructure-as-code.md) | 30 min |
| 2 | [What you need from lele-docker](02-what-you-need-from-lele-docker.md) | 15 min |
| 3 | [Install Terraform and set up your editor](03-install-terraform.md) | 30 min |

Exercises for every lesson, with solutions, are in [exercises/](exercises/README.md).

## Your environment

All commands use a Bash-compatible shell, as in `lele-docker`:

| Platform | Terminal to use |
| --- | --- |
| Linux | Your distribution's terminal |
| Windows | Ubuntu inside WSL2, with Docker Desktop's WSL integration turned on |
| macOS | Terminal (best effort: the author tests on Linux and WSL2) |

Run every command from the root of your clone of this repository unless a lesson says otherwise.
Commands were run with Terraform 1.17.3 and Docker Engine 29.
