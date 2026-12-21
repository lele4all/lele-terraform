# 03 — Modules

Stop copying code between configurations: use modules from the registry, write your own, version them, and compose
them into environments.

## Levels

Lessons are being written. This outline lists what each level will contain
([ADR-0011](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0011-repository-creation-and-work-in-progress-limit.md)).

| Level | You will be able to | Estimated time |
| --- | --- | --- |
| 00 — Prerequisites | Check that you have what this topic needs | 15 min |
| 01 — Beginner | Use registry modules, pass inputs, read outputs, and constrain versions | 2–3 h |
| 02 — Intermediate | Write, version, and compose your own modules, and choose how to separate environments | 5–6 h |
| Interview preparation | Answer common interview questions about module design | 1–2 h |

Levels `03-advanced` (module design rules, publishing, breaking changes) and `04-expert` (platform modules for
many teams) are planned after the first milestone.

## Planned lessons

### 00 — Prerequisites

Links to [01 — Terraform basics](../01-terraform-basics/README.md) and [02 — State](../02-state/README.md),
levels `00` to `02`.

### 01 — Beginner

1. What a module is: every configuration is already one.
2. Using a module from the Terraform Registry.
3. Module inputs, outputs, and version constraints.

### 02 — Intermediate

1. Writing your first module.
2. Composition: modules that call modules.
3. Module sources and versioning with Git tags.
4. Environments: one directory per environment or workspaces.

Challenge: turn a copy-pasted configuration for two environments into one module with two callers.
