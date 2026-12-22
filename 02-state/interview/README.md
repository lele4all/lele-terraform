# Interview preparation — State

Eight questions interviewers ask about Terraform state, locking, and refactoring. State is where most production incidents
with Terraform happen, so senior interviews spend time here. For each question: the reasoning a good answer shows, a
common wrong answer, and the follow-up you are likely to get.

Try to answer out loud before you read. The basic question "what is the state file?" is in the
[Terraform basics interview](../../01-terraform-basics/interview/README.md#3-what-is-the-state-file-and-why-does-terraform-need-it).

| # | Question | Level |
| --- | --- | --- |
| 1 | [Lost state](#1-someone-deleted-the-state-file-what-now) | 01 |
| 2 | [Secrets in state](#2-how-do-you-handle-secrets-in-terraform-state) | 01 |
| 3 | [Remote state](#3-how-would-you-set-up-state-for-a-team) | 02 |
| 4 | [Locking](#4-what-is-state-locking-and-what-do-you-do-with-a-stuck-lock) | 02 |
| 5 | [Import](#5-how-do-you-bring-existing-infrastructure-under-terraform) | 02 |
| 6 | [Refactoring](#6-how-do-you-rename-a-resource-without-recreating-it) | 02 |
| 7 | [Drift](#7-someone-changed-production-by-hand-what-do-you-do) | 02 |
| 8 | [Splitting state](#8-one-state-for-everything-or-many-small-ones) | 02 |

## 1. Someone deleted the state file. What now?

**A good answer:** first, stop everyone from applying: with an empty state, Terraform would try to create everything again.
The real infrastructure is still running. Then **restore**: a previous version from the backend, a database backup, or
`terraform.tfstate.backup`. Check with a plan that should show no changes. Only if there is no copy, rebuild the state
with `import` blocks, starting with what holds data. Finally, fix the cause: versioning, backups, and access control.

**Common wrong answer:** "Run `terraform apply` and it will find the resources." Terraform does not search for existing
objects. You get name conflicts, or duplicates.

**Follow-ups:** What if the restored state is a few days old? (The plan shows the difference; import what was created since.)
Can you import everything? (No: some resource types do not support it, and some values, such as generated passwords, may
have to be replaced.)

## 2. How do you handle secrets in Terraform state?

**A good answer:** assume that anyone who can read the state can read every secret in it, because `sensitive` only hides values
on the screen. So: never commit state or saved plans, use a remote backend with encryption and strict access, separate
environments, and keep JSON output out of logs. Better still, keep the secret out of state: let a secret manager
create it and have the application read it at runtime, or use ephemeral values in recent versions.

**Common wrong answer:** "Mark the variable as `sensitive`, and it is encrypted."

**Follow-ups:** A state file was pushed to Git. What first? (Replace the secrets, then clean the history.) Does OpenTofu differ?
(It can encrypt state and plan files on the client.)

## 3. How would you set up state for a team?

**A good answer:** a remote backend with four properties: shared access, **locking**, history or backups, and access control
with encryption. On AWS, that is usually an S3 bucket with versioning; elsewhere, `pg` or a managed service. The backend is
created by a small separate configuration, because it cannot store its own state. Each environment and component has its own state,
and ideally only the pipeline can write to production.

**Common wrong answer:** "Commit the state file to a private repository." There is no locking, merge conflicts corrupt it,
and secrets stay in the history.

**Follow-ups:** How do you move from local to remote? (Add the backend block, `terraform init -migrate-state`, check for an
empty plan, delete the local copies.) How does the backend get its credentials? (Environment variables or the pipeline's
identity, never the code.)

## 4. What is state locking, and what do you do with a stuck lock?

**A good answer:** a lock lets only one operation at a time work on a state. Without it, two applies start from the same
state, and the last write erases what the other created, which leaves resources that nobody tracks. If a lock looks stuck, find
out **who** holds it and whether that run is still active, for example in the pipeline. Only when it is certainly dead, use
`terraform force-unlock`, then plan to see what the interrupted run left.

**Common wrong answer:** "Use `-lock=false`." That removes the protection exactly when two runs may be active.

**Follow-ups:** Do all backends need `force-unlock`? (No: the `pg` lock belongs to a database connection and ends with it.)
How do pipelines wait? (`-lock-timeout`, or one run at a time per environment.)

## 5. How do you bring existing infrastructure under Terraform?

**A good answer:** in small steps, starting with one low-risk component. Write `import` blocks, use `-generate-config-out` for
a draft, clean the code, and repeat the plan until it says `0 to add, 0 to change, 0 to destroy`. Review it like any other
change. Import what holds data or is hard to replace, and recreate what is disposable.

**Common wrong answer:** "`terraform import` writes the code and everything is done." The old command only changes state, and
without matching code, the next plan wants to change or destroy the object.

**Follow-ups:** The import plan says "must be replaced". Why? (The code differs from reality in an attribute that cannot change
in place, or the provider cannot read it back.) Why prefer blocks to the command? (They are planned and reviewed.)

## 6. How do you rename a resource without recreating it?

**A good answer:** add a `moved` block from the old address to the new one. Terraform updates the state and keeps the object. The
same works from `count` to `for_each`, and into a module. The plan for a pure refactoring must be all zeros, so do not mix it
with real changes. To stop managing something without deleting it, use a `removed` block with `destroy = false`.

**Common wrong answer:** "Rename it in the code; Terraform sees that it is the same." It sees one address gone and one new.

**Follow-ups:** Why not `terraform state mv`? (It is not reviewed, and has to be repeated for each state. It is still useful between
two states.) When can you delete a `moved` block? (When every state that uses the code has applied it.)

## 7. Someone changed production by hand. What do you do?

**A good answer:** do not apply by reflex. Look with `terraform plan -refresh-only`, and ask who changed it and why. If it was an
urgent fix, put it in the code, so the next apply does not undo it. If it was a mistake, apply to restore the code's version.
If another system owns that attribute, use `ignore_changes` and write it down. Then reduce the cause: read-only access by
default, an emergency procedure, and a scheduled plan that reports drift.

**Common wrong answer:** "Run `apply -refresh-only` to fix it." That records the change in state; the code still says something else,
so the next plan wants to undo it.

**Follow-ups:** Does an empty plan prove that nothing changed? (No: Terraform sees only objects in its state and attributes the provider
reads.) How do you detect drift automatically? (`plan -detailed-exitcode` on a schedule: exit code 2 means changes.)

## 8. One state for everything, or many small ones?

**A good answer:** it is a trade-off. One state is simple, and every reference works directly, but each plan is slow, one lock blocks
everyone, and one mistake can reach everything. Many states limit the damage and let teams work in parallel, but they need a
way to share values, and an order for changes. Split by **environment** first, always, then by how often things change and who owns
them: network, data, applications.

**Common wrong answer:** "One state per resource, to be safe." Now nothing can reference anything, and every change touches many states.

**Follow-ups:** How do states share values? (Provider data sources, a parameter store, or the `terraform_remote_state` data source,
which gives access to the **whole** state, secrets included.) How do you split an existing one? (`removed` blocks on one side and
`import` blocks on the other, one component at a time, with a backup first.)
