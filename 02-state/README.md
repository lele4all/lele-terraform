# 02 — State

Understand the file that lets Terraform know what it created, keep it safe, share it with a team, and change
resources without destroying them.

## Levels

| Level | You will be able to | Estimated time |
| --- | --- | --- |
| [00 — Prerequisites](00-prerequisites/README.md) | Check that you have what this topic needs | 15 min |
| [01 — Beginner](01-beginner/README.md) | Explain what state is, inspect it, and protect it | 2–3 h |
| [02 — Intermediate](02-intermediate/README.md) | Store state remotely with locking, import existing resources, and refactor safely | 5–6 h |
| [Interview preparation](interview/README.md) | Answer common interview questions about state, locking, and refactoring | 1–2 h |

Levels `03-advanced` (the S3 backend with native locking on a local AWS emulator, state encryption, splitting large
states) and `04-expert` (state boundaries and ownership at scale) are planned after the first milestone.

## How to work through this topic

1. Read each lesson with a terminal open. Seeing a plan that wants to destroy something is the point of many of them.
2. Do the exercises in a folder **outside** the repository, so you never commit state files.
3. Run `terraform destroy` before you move on. Examples share container names and ports.
4. End level `02` with the [challenge](02-intermediate/challenges/README.md), then practice the
   [interview questions](interview/README.md) out loud.
