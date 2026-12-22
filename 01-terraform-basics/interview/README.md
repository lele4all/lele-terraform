# Interview preparation — Terraform basics

Ten questions interviewers ask about Terraform's language and workflow, from junior to senior roles. For each one: the
reasoning a good answer shows, a common wrong answer, and the follow-up you are likely to get.

Try to answer out loud before you read. Interviewers care more about **why** than about command flags.

| # | Question | Level |
| --- | --- | --- |
| 1 | [Why Infrastructure as Code](#1-why-use-infrastructure-as-code-instead-of-a-script-or-the-console) | 00 |
| 2 | [The core workflow](#2-walk-me-through-what-happens-when-you-run-terraform-apply) | 01 |
| 3 | [State](#3-what-is-the-state-file-and-why-does-terraform-need-it) | 01 |
| 4 | [Providers and the lock file](#4-what-is-a-provider-and-what-is-the-lock-file-for) | 01 |
| 5 | [Variables, locals, and outputs](#5-what-is-the-difference-between-variables-locals-and-outputs) | 01 |
| 6 | [Terraform and OpenTofu](#6-what-is-opentofu-and-would-you-choose-it-over-terraform) | 01 |
| 7 | [`count` versus `for_each`](#7-when-do-you-use-count-and-when-for_each) | 02 |
| 8 | [Dependencies](#8-how-does-terraform-decide-the-order-of-operations) | 02 |
| 9 | [Data sources](#9-what-is-a-data-source-and-when-do-you-use-one) | 02 |
| 10 | [Lifecycle rules](#10-a-plan-shows-a-change-you-did-not-expect-what-do-you-do) | 02 |

## 1. Why use Infrastructure as Code instead of a script or the console?

**A good answer:** the code is the single, reviewed description of the infrastructure. It is in Git, so every change
has an author, a reason, and a review; it can be applied again to build an identical environment; and a declarative
tool compares the code with reality, so running it twice does not create duplicates. Clicks in a console leave no
history, and a script describes **steps**, not the **result**, so it breaks when the starting point is different.

**Common wrong answer:** "It is faster." The first time it is usually slower. The value is in repeatability, review,
and recovery.

**Follow-ups:** What is drift? (Reality changed outside the code, for example by a manual fix; the next plan shows it.)
Declarative or imperative: which is Ansible? (Mostly imperative tasks with idempotent modules; Terraform is declarative.)

## 2. Walk me through what happens when you run `terraform apply`

**A good answer:** Terraform reads the configuration and the state, **refreshes** the state by asking each provider
about the real objects, compares the desired configuration with reality, builds a dependency graph, and shows a
**plan**: create `+`, update in place `~`, replace `-/+`, destroy `-`. After approval, it walks the graph, in parallel
where possible, calls the providers, and writes every result to the state. `init` must have run before, to download
providers and set up the backend.

**Common wrong answer:** "It runs the file from top to bottom." Order comes from the dependency graph, not the file.

**Follow-ups:** Why save a plan with `-out` in a pipeline? (What is applied is exactly what was reviewed; a stale plan is
rejected.) What happens if `apply` fails halfway? (What succeeded stays and is in state; there is no rollback. Fix and
apply again.)

## 3. What is the state file, and why does Terraform need it?

**A good answer:** state maps each resource in the code to a real object, by ID, and stores its last known attributes.
Without it, Terraform could not know that `docker_container.web` **is** container `b88d3ee7...`, could not detect what
to delete when a block is removed, and would have to search every API. State also holds values from data sources and
generated values, including secrets, **in plain text**, so it must be protected and never committed to Git.

**Common wrong answer:** "It is a cache; you can delete it." Deleting it makes Terraform forget everything it manages:
the next apply tries to create duplicates.

**Follow-ups:** How does a team share state? (A remote backend with locking, in [`02-state`](../../02-state/README.md).)
What does `sensitive = true` protect? (Plan and output display only, not the state file.)

## 4. What is a provider, and what is the lock file for?

**A good answer:** a provider is a plugin that translates resources into API calls for one system: Docker, AWS,
Kubernetes. The `required_providers` block names its source and a version **constraint** such as `~> 4.7`.
`.terraform.lock.hcl` records the **exact** version chosen and the checksums of its packages, so every teammate and
the CI use the same build, and a tampered download is rejected. Commit it.

**Common wrong answer:** "The version constraint is enough." `~> 4.7` allows 4.8 and 4.99; without the lock file, two
people can run different provider versions on the same day.

**Follow-ups:** How do you upgrade a provider? (`terraform init -upgrade`, review the lock file diff, plan, then commit.)
Why does the lock file have hashes for several platforms? (Teammates on macOS and Linux, and the CI, must all match.)

## 5. What is the difference between variables, locals, and outputs?

**A good answer:** **input variables** are the configuration's parameters, set from outside, with a type, a
description, and validation. **Locals** are named expressions computed inside the configuration; they cannot be set
from outside. **Outputs** are the configuration's return values, printed after apply and read by scripts or by a parent
module. Together, they are the configuration's interface.

**Common wrong answer:** "Locals are private variables you can override." They cannot be overridden; if a value should
change per environment, it is a variable.

**Follow-ups:** In which order are variable values applied? (Default, `TF_VAR_` environment variables,
`terraform.tfvars`, `*.auto.tfvars`, then `-var` and `-var-file`, the last one winning.) Where do secrets go? (Not in
a committed `.tfvars`: an environment variable or a secret manager, and mark them `sensitive`.)

## 6. What is OpenTofu, and would you choose it over Terraform?

**A good answer:** in August 2023 HashiCorp moved Terraform from the open-source MPL 2.0 to the Business Source License.
OpenTofu is the community fork of the last open-source version, under the Linux Foundation. The language and state are
still largely compatible, but the projects now add different features. The choice is about license policy, features
the team needs (for example state encryption in OpenTofu, or HCP Terraform integration), and support. For most users,
both are allowed.

**Common wrong answer:** "Terraform is no longer free to use." The BSL restricts building a competing product; using
Terraform for your own infrastructure is allowed.

**Follow-ups:** What breaks when you switch? (The lock file has different registry addresses; check features used only
by one tool, and back up the state first.) How do you keep code portable? (Use the shared language subset and test with
both in CI, as this repository does.)

## 7. When do you use `count`, and when `for_each`?

**A good answer:** `count` addresses copies by **position**, `for_each` by **key**. With `count`, removing an item from
the middle of a list shifts every later item to a new index, and Terraform replaces them. With `for_each`, other keys
are untouched. So use `for_each` for things with their own identity, and `count` for identical copies or for turning a
resource on and off: `count = var.enabled ? 1 : 0`.

**Common wrong answer:** "They are the same; `for_each` is just newer syntax." The difference in addresses decides
whether a small change destroys a database.

**Follow-ups:** Why must `for_each` keys be known at plan time? (Terraform must know the addresses before it can plan.)
How do you move a resource from `count` to `for_each` without recreating it? (A `moved` block from `[0]` to `["name"]`,
in [`02-state`](../../02-state/README.md).)

## 8. How does Terraform decide the order of operations?

**A good answer:** from the dependency graph. Every reference, such as `docker_network.shop.name`, is an implicit
dependency. Independent resources run in parallel, up to 10 by default, and destroy runs in reverse order. `depends_on`
adds an edge that no reference shows, for example when an application needs a database only at runtime. Prefer
references: they document why, and `depends_on` can make plans less precise.

**Common wrong answer:** "Put `depends_on` everywhere to be safe." It hides the real relationships and can force values
to "known after apply" that would otherwise be known.

**Follow-ups:** How do you see the graph? (`terraform graph`, drawn with Graphviz.) Does Terraform wait until a service
is **ready**? (Only if the provider supports it, such as `wait = true` with a health check in the Docker provider.)

## 9. What is a data source, and when do you use one?

**A good answer:** a data source **reads** an object that Terraform does not manage, on every plan: a network created by
another team, the current digest of an image, the account ID. It never creates, changes, or destroys anything. It is the
right tool to depend on infrastructure owned elsewhere without copying IDs into the code.

**Common wrong answer:** "It is a read-only resource that `destroy` will remove." Terraform never deletes what a data
source reads.

**Follow-ups:** What happens if the object is missing? (The plan fails, so nothing changes.) What is the risk of reading
"latest" values, such as a tag's digest? (The plan changes when someone else publishes, so pin, and update on purpose.)

## 10. A plan shows a change you did not expect. What do you do?

**A good answer:** stop and find the cause before applying. Read the attribute and the `# forces replacement` notes;
check whether someone changed the object by hand (drift), whether a provider upgrade changed a default, or whether a
data source returned a new value. Then fix the root cause: change the code to match reality, revert the manual change,
or pin the version. Use `ignore_changes` only for attributes the team **decided** another system owns, and
`prevent_destroy` for resources that must never be deleted.

**Common wrong answer:** "Add `ignore_changes` so the plan is clean." That hides drift you may need to know about.

**Follow-ups:** What does `replace_triggered_by` do? (Replaces a resource when another one changes, for example with a
`terraform_data` release number.) Why can `create_before_destroy` fail? (Both copies must exist at once; a fixed name or
port makes that impossible.)
