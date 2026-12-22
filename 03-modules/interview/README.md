# Interview preparation — Modules

Eight questions interviewers ask about Terraform modules, from junior to senior roles. Module questions are really about **software
design**: interfaces, coupling, and change. For each one: the reasoning a good answer shows, a common wrong answer, and the
follow-up you are likely to get.

Try to answer out loud before you read.

| # | Question | Level |
| --- | --- | --- |
| 1 | [What a module is](#1-what-is-a-terraform-module) | 01 |
| 2 | [Public modules](#2-would-you-use-a-public-registry-module-in-production) | 01 |
| 3 | [Version constraints](#3-how-do-you-pin-versions-of-modules-and-providers) | 01 |
| 4 | [When to write one](#4-when-do-you-create-a-module-and-when-not) | 02 |
| 5 | [Interface design](#5-what-makes-a-good-module-interface) | 02 |
| 6 | [Composition](#6-how-do-modules-share-something-such-as-a-network) | 02 |
| 7 | [Breaking changes](#7-how-do-you-change-a-module-that-20-teams-use) | 02 |
| 8 | [Environments](#8-how-do-you-manage-dev-staging-and-production) | 02 |

## 1. What is a Terraform module?

**A good answer:** a folder with `.tf` files, called with inputs and returning outputs, like a function. The folder where you run
Terraform is the root module; the ones it calls are child modules. Resources inside are hidden from the caller, and their addresses
start with `module.<name>`. The purpose is reuse and one place for shared rules.

**Common wrong answer:** "A package from the registry." The registry is one place to publish modules. Every configuration already
is one.

**Follow-ups:** Does a child module see the caller's variables? (No, everything is passed.) Does a module have its own state? (No:
all modules called from a root share its state.)

## 2. Would you use a public registry module in production?

**A good answer:** yes, after a review, as with any dependency. It runs with my credentials, so I check who maintains it, read what
it creates, look for provisioners and `external` data sources, pin an exact version, and read the plan on every upgrade. For a large,
well-known problem, a good public module saves weeks. For three resources, I would write my own.

**Common wrong answer:** "Yes, the registry checks them." Publishing is open to anyone. A partner badge says who the publisher is, not
that the module is right for you.

**Follow-ups:** What does the lock file do for modules? (Nothing: it covers providers only.) How do you reduce the dependency? (Keep a
fork or a private registry copy, pinned.)

## 3. How do you pin versions of modules and providers?

**A good answer:** it depends on who calls whom. In a root module: exact versions for modules, `~>` for providers, and the lock file
committed. In a reusable child module: only a minimum for providers, `>=`, because all modules share one version of each provider and
a strict child blocks everyone. Git modules use `?ref=` with a tag or a commit SHA, never a branch.

**Common wrong answer:** "Pin everything exactly, everywhere." In reusable modules, this creates conflicts that nobody can solve from
outside.

**Follow-ups:** Can a Git tag change? (Yes, its owner can move it; a SHA cannot.) How do you keep up to date? (A tool such as
Dependabot opens the pull requests, and a person reads the plan.)

## 4. When do you create a module, and when not?

**A good answer:** when a group of resources repeats, or when a rule must hold everywhere, such as security settings, and I can say its
purpose in one sentence. Not for a single resource with every argument passed through, and not at the first use: a wrong abstraction is
harder to remove than a little duplication.

**Common wrong answer:** "Everything should be a module." Each layer adds inputs to pass, versions to upgrade, and places to look.

**Follow-ups:** How do you extract one from running infrastructure? (`moved` blocks, and a plan with all zeros.) How big should it be?
(Things that change together and have the same owner.)

## 5. What makes a good module interface?

**A good answer:** few inputs, each with a type, a description, and validation; safe defaults; and no switch that turns off what the
module is there to guarantee. Outputs give what callers need to connect other things, and not whole resources. Everything public is a promise, so I
start small: adding an input later is easy, removing one is a breaking change.

**Common wrong answer:** "Make everything configurable, to be flexible." Then the module decides nothing, and callers must know every
detail of the resource anyway.

**Follow-ups:** Where does the `provider` block go? (Only in the root module; a configured one in a child prevents `for_each` and
`depends_on`.) How do you document it? (A README with an example; tools can generate the tables.)

## 6. How do modules share something, such as a network?

**A good answer:** neither creates it. The caller does, and passes its name to both: dependency inversion. Modules stay independent,
and the references give Terraform the order. If the same combination is needed many times, I wrap it in a module of its own, but keep the
nesting shallow.

**Common wrong answer:** "Each module looks it up with a data source." That hides the dependency: Terraform does not know the order, and
the first apply fails because the network does not exist yet.

**Follow-ups:** Is a data source ever right? (Yes, for something another state or team owns.) What does `depends_on` on a module do?
(Everything in it waits, so use it as a last resort.)

## 7. How do you change a module that 20 teams use?

**A good answer:** with semantic versions, so that nobody is surprised. I prefer changes that do not break: a new optional input, the
old output kept and marked as deprecated. If a break is needed, it is a major version with a migration guide, and `moved` blocks for any
address that changes. Teams upgrade on their own schedule. I test the upgrade from the old version, not only a new install, and I
watch who is still behind.

**Common wrong answer:** "Change it and tell everyone to run `init`." A plan that replaces resources in 20 teams is an incident.

**Follow-ups:** The inputs are the same, but a resource was renamed. Is it breaking? (Yes, without a `moved` block.) How long do you keep old
versions? (An agreed time, written down.)

## 8. How do you manage dev, staging, and production?

**A good answer:** one small root module per environment, calling the same versioned modules with different values. Each has its own state,
and production its own credentials. A change goes to `dev` first, by moving its version, and then up. Workspaces are fine for identical,
short-lived copies, but they share the backend and the code, and it is easy to be in the wrong one.

**Common wrong answer:** "A copy of the folder for each environment." Copies drift apart. Copy the **call**, not the resources.

**Follow-ups:** Is the repeated code in the environment folders a problem? (A few lines of values, no; if it grows, move it into the module.)
How do you prove that `staging` and `prod` match? (The same module version, and only a few different inputs, in one small diff.)
