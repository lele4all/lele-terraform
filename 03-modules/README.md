# 03 — Modules

Stop copying code between configurations: use modules from the registry, write your own, version them, and compose
them into environments.

## Levels

| Level | You will be able to | Estimated time |
| --- | --- | --- |
| [00 — Prerequisites](00-prerequisites/README.md) | Check that you have what this topic needs | 15 min |
| [01 — Beginner](01-beginner/README.md) | Use registry modules, pass inputs, read outputs, and constrain versions | 2–3 h |
| [02 — Intermediate](02-intermediate/README.md) | Write, version, and compose your own modules, and choose how to separate environments | 5–6 h |
| [Interview preparation](interview/README.md) | Answer common interview questions about module design | 1–2 h |

Levels `03-advanced` (module design rules, publishing, breaking changes) and `04-expert` (platform modules for
many teams) are planned after the first milestone.

## How to work through this topic

1. Read each lesson with a terminal open, and run `terraform init` whenever a module is added or its source changes.
2. Do the exercises in a folder **outside** the repository. Copy the whole `examples/` folder, because the examples
   call modules through relative paths.
3. Run `terraform destroy` before you move on. Examples share container names and ports.
4. End level `02` with the [challenge](02-intermediate/challenges/README.md), then practice the
   [interview questions](interview/README.md) out loud.
