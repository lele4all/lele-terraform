# lele-terraform

<p align="center">
  <img src="docs/assets/lele-terraform-logo.png" alt="LeLe logo: an open book drawn as a network of nodes above three infrastructure blocks between curly braces, with the text lele, Let's Learn!" width="280">
</p>

**lele-terraform = Let's Learn Terraform.**

lele-terraform helps students and technology professionals learn Infrastructure as Code with Terraform through practice
and walk into technical interviews with confidence. You will describe infrastructure in code, manage its state safely,
build reusable modules, and test them, step by step, until you rebuild a real service from the LeLe Shop as tested
Terraform modules. Every topic includes hands-on exercises, challenges, and interview questions that focus on
understanding *why*, not memorizing commands.

*Learn by doing. Build by practicing. Grow by sharing.*

Part of [LeLe (Let's Learn)](https://github.com/lele4all/lele-playground). Start at the playground if you are new to LeLe.

## Who is it for

- **Developers** who deploy applications and want to manage the infrastructure around them as code.
- **Students and career changers** who finished [`lele-docker`](https://github.com/lele4all/lele-docker) and want the next step.
- **Professionals preparing for interviews** who need to explain state, modules, and testing with confidence.

You need the basics of containers and the command line. If you do not have them yet, start with
[`lele-docker`](https://github.com/lele4all/lele-docker): everything there is free and local too.

## Topics

Work through the topics in order. Each topic has its own levels, from `00-prerequisites` to `05-real-world-projects`,
and skips the levels that do not apply ([ADR-0001](docs/adr/0001-topics-levels-and-shared-lint-configuration.md)).

| Topic | What you will learn |
| --- | --- |
| [`01-terraform-basics`](01-terraform-basics/README.md) | HCL, providers, resources, variables, the core workflow, loops, and dependencies |
| [`02-state`](02-state/README.md) | State, remote backends and locking, import, and safe refactoring |
| [`03-modules`](03-modules/README.md) | Using, writing, versioning, and composing modules; environments |
| [`04-testing-and-quality`](04-testing-and-quality/README.md) | Formatting, linting, `terraform test`, checks, scanning, and the guided project |
| `05-delivery-workflows` | Plan and apply in CI, drift detection (advanced and expert levels) |
| `06-cloud-infrastructure` | The AWS provider on a local emulator, then a real-world project on AWS (advanced levels and later) |

Levels `00` to `02` of the first four topics are complete, including the
[guided project](04-testing-and-quality/02-intermediate/guided-project/README.md). The advanced levels come next.
Progress is shown by level, not by maturity labels:

| Topic | 00 | 01 | 02 | 03 | 04 | 05 |
| --- | :-: | :-: | :-: | :-: | :-: | :-: |
| `01-terraform-basics` | ✅ | ✅ | ✅ | | | |
| `02-state` | ✅ | ✅ | ✅ | | | |
| `03-modules` | ✅ | ✅ | ✅ | | | |
| `04-testing-and-quality` | ✅ | ✅ | ✅ | | | |
| `05-delivery-workflows` | | | | | | |
| `06-cloud-infrastructure` | | | | | | |

Levels: `00` prerequisites · `01` beginner · `02` intermediate · `03` advanced · `04` expert · `05` real-world projects.
See [what you achieve at each level](https://github.com/lele4all/lele-playground/blob/main/docs/conventions/repository-layout.md#levels-are-applied-per-topic).

Status: ✅ available · 🚧 in progress · blank: not started.

## Learning environment

Levels `00` to `02` run locally and for free. No cloud account is needed: Terraform manages Docker containers,
networks, and volumes on your own computer.

| What | Supported setup |
| --- | --- |
| CLI | Terraform 1.17 in the lessons. Every example is also validated with OpenTofu 1.13 ([ADR-0002](docs/adr/0002-terraform-cli-with-opentofu-compatibility.md)) |
| Container runtime | Docker, set up as in [`lele-docker`](https://github.com/lele4all/lele-docker#learning-environment) |
| Platform | Linux and Windows with WSL2 (tested), macOS (best effort) |
| Cloud | None until level `03`. AWS lessons use a local emulator first; real AWS appears only in `05-real-world-projects`, with cost estimates and cleanup steps |

Details are in [ADR-0003](docs/adr/0003-local-first-targets-and-cloud-costs.md) and
[ADR-0005](docs/adr/0005-terraform-ci-checks-and-version-policy.md).

## Interview preparation

Each topic has an `interview/` folder with questions, the reasoning behind good answers, and likely follow-up questions.

## Decisions

Decisions specific to this repository are recorded in [docs/adr/](docs/adr/README.md).
Ecosystem-wide decisions live in [lele-playground](https://github.com/lele4all/lele-playground/tree/main/docs/adr).

## Contributing

Questions and ideas are welcome in [Discussions](https://github.com/lele4all/lele-playground/discussions), and problems in issues.
Pull requests are welcome too: fix a typo or a broken command directly, and open an issue first for a new lesson or exercise.
See the [contribution guide](https://github.com/lele4all/.github/blob/main/CONTRIBUTING.md).
AI coding agents should read [AGENTS.md](AGENTS.md).

## License

- Code: [MIT License](LICENSE)
- Educational content and documentation: [Creative Commons Attribution 4.0 International](LICENSE-DOCS)

## Trademarks

lele-terraform is an independent, open-source learning project. It is not affiliated with, sponsored by, or endorsed by HashiCorp
or IBM.
Terraform and HashiCorp are trademarks of HashiCorp. The names are used here only to describe the technology the lessons
teach.
