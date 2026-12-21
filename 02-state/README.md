# 02 — State

Understand the file that lets Terraform know what it created, keep it safe, share it with a team, and change
resources without destroying them.

## Levels

Lessons are being written. This outline lists what each level will contain
([ADR-0011](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0011-repository-creation-and-work-in-progress-limit.md)).

| Level | You will be able to | Estimated time |
| --- | --- | --- |
| 00 — Prerequisites | Check that you have what this topic needs | 15 min |
| 01 — Beginner | Explain what state is, inspect it, and protect it | 2–3 h |
| 02 — Intermediate | Store state remotely with locking, import existing resources, and refactor safely | 5–6 h |
| Interview preparation | Answer common interview questions about state, locking, and refactoring | 1–2 h |

Levels `03-advanced` (the S3 backend with native locking on a local AWS emulator, state encryption, splitting large
states) and `04-expert` (state boundaries and ownership at scale) are planned after the first milestone.

## Planned lessons

### 00 — Prerequisites

Links to [01 — Terraform basics](../01-terraform-basics/README.md), levels `00` to `02`.

### 01 — Beginner

1. What state is, and why Terraform needs it.
2. Inspecting state: `state list`, `state show`, and `output`.
3. Why state holds secrets, and how to protect it.

### 02 — Intermediate

1. Remote state and locking with the `pg` backend and a PostgreSQL container.
2. Importing existing resources with `import` blocks.
3. Refactoring without destroying: `moved` and `removed` blocks.
4. Drift: when reality and state disagree.

Challenge: rename and reorganize a running stack without recreating any container.
