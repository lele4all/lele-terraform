# Interview preparation — Testing and quality

Eight questions interviewers ask about the quality of Infrastructure as Code, from junior to senior roles. They want to hear how you
**reduce risk**, not a list of tools. For each one: the reasoning a good answer shows, a common wrong answer, and the follow-up you are
likely to get.

Try to answer out loud before you read.

| # | Question | Level |
| --- | --- | --- |
| 1 | [Validate and plan](#1-what-is-the-difference-between-validate-and-plan) | 01 |
| 2 | [Linters](#2-why-use-a-linter-if-validate-passes) | 01 |
| 3 | [Lock file](#3-should-you-commit-terraformlockhcl) | 01 |
| 4 | [Testing](#4-how-do-you-test-terraform-code) | 02 |
| 5 | [Mocks](#5-what-does-a-test-with-a-mock-provider-prove) | 02 |
| 6 | [Conditions](#6-validation-precondition-postcondition-or-check) | 02 |
| 7 | [Scanners](#7-the-security-scan-is-green-are-we-safe) | 02 |
| 8 | [Pipeline](#8-design-the-pipeline-for-a-terraform-repository) | 02 |

## 1. What is the difference between `validate` and `plan`?

**A good answer:** `validate` checks the code alone: syntax, types, names, and required arguments. It needs the providers for their
schemas, but no credentials and no state. `plan` compares the code with the state and the real infrastructure, so it needs access to both.
Even a good plan can fail in `apply`, because only the real API knows about quotas, permissions, or a name that is taken.

**Common wrong answer:** "`validate` checks that it will work." It checks that Terraform understands it.

**Follow-ups:** How do you run `validate` in CI without backend credentials? (`init -backend=false`.) What finds an invalid container name?
(`apply`, unless you write a variable validation.)

## 2. Why use a linter if `validate` passes?

**A good answer:** valid code can still be a problem for the team: a provider without a version, a variable that nobody uses, or an
instance type that does not exist. TFLint finds these in seconds. An unused variable is often a real bug, such as a setting that somebody
forgot to connect. I start with the recommended rules, and each exception has a reason next to the code.

**Common wrong answer:** "For code style." Formatting is the job of `terraform fmt`.

**Follow-ups:** What do the cloud rulesets add? (They know valid values, such as instance types.) What if a rule does not fit? (Ignore it on
that line, with a comment. Not for everybody.)

## 3. Should you commit `.terraform.lock.hcl`?

**A good answer:** yes, in root modules. It records the exact version and the checksums of each provider, so everybody and CI run the same
program, and a changed package is rejected. Versions change only with `init -upgrade`, and the diff is visible in review. Reusable modules
do not need one, because the caller decides.

**Common wrong answer:** "No, it is generated, like `.terraform/`." The folder is a cache. The lock file is a decision.

**Follow-ups:** Does it cover modules? (No, only providers.) `init` fails on a colleague's Mac: why? (Checksums for that platform may be
missing. `terraform providers lock -platform=...` adds them.)

## 4. How do you test Terraform code?

**A good answer:** in layers, cheap ones first. Formatting, validation, and linting on every commit. Unit tests with `command = plan` for
logic, security rules, and rejected inputs. Then a few integration tests that apply in a separate account, call the result, and destroy it.
I do not test that Terraform can create a container: I test my conditions, my rules, and that the parts work together.

**Common wrong answer:** "We review the plan." That is necessary, but a person gets tired, and a plan does not show whether the service
answers.

**Follow-ups:** What if a test is killed before the cleanup? (Resources stay and cost money. Tag them, and delete old ones with a scheduled
job.) `terraform test` or Terratest? (The first is built in and uses HCL. Terratest is Go, with more freedom for complex scenarios.)

## 5. What does a test with a mock provider prove?

**A good answer:** that my module asks for the right thing. The mock uses the real schema, but invents every calculated value and accepts
everything. So it is good for logic and rules, needs no credentials, and takes a second. It proves nothing about the real API: a wrong image
tag passes. I keep at least one integration test for each module.

**Common wrong answer:** "It simulates AWS." It simulates nothing. It fills in values.

**Follow-ups:** Why does a condition fail with "unknown condition value"? (The value exists only after apply. With a mock, use
`command = apply`, which creates nothing.) How do you control an invented value? (`mock_resource` defaults, or an `override_resource`.)

## 6. Validation, precondition, postcondition, or check?

**A good answer:** by what the rule is about, and by what must happen on failure. Inputs: a validation. An assumption before a change: a
precondition. A guarantee that others need, known only after the change: a postcondition. The health of the whole system: a `check`, which
only warns. As early as possible is best, because a postcondition stops an apply in the middle.

**Common wrong answer:** "A postcondition rolls the change back." Terraform has no rollback. The object stays.

**Follow-ups:** Can a `check` fail a pipeline? (Not by itself: the exit code is `0`. Read its status from the plan or state in JSON.) Does it
replace monitoring? (No, it runs only when Terraform runs.)

## 7. The security scan is green. Are we safe?

**A good answer:** green means "no known mistake, for the providers that the scanner covers". In one project, Trivy reported nothing for a
privileged container, because it has no rules for the Docker provider. So I ask what the scanner covers, write tests for our own rules, and
still review the design: a scanner does not know that this database should not be reachable from that network.

**Common wrong answer:** "Yes, we scan everything." Or the opposite: "Scanners only make noise."

**Follow-ups:** There are 300 findings in an old repository. What now? (Block new ones first, then fix the critical ones, and document what you
accept.) Who may add an exception? (Anyone, with a reason, in a reviewed pull request.)

## 8. Design the pipeline for a Terraform repository

**A good answer:** on a pull request: format, validate, lint, scan, and unit tests in parallel, then a plan that the reviewer can read.
Module changes also run an integration test that applies and destroys. After the merge: apply exactly the reviewed plan, with an approval for
production. Around it: remote state with locking, short-lived credentials, a read-only role for plans, and a scheduled plan that finds drift.

**Common wrong answer:** "`terraform apply -auto-approve` on every push." Nobody has seen what it will change.

**Follow-ups:** Why apply the saved plan? (Otherwise a second plan runs, and it can differ from the one you approved.) Is it safe to store
the plan as an artifact? (It can contain secrets in plain text, so limit who can read it, and delete it soon.) How do you keep the job
maintainable? (Put the logic in a script that also runs on a laptop.)
