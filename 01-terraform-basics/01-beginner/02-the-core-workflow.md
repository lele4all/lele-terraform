# The core workflow: init, plan, apply, destroy

Every Terraform change, from a file on your laptop to a production network, follows the same cycle. Learn what each
command does, what it changes, and how to read a plan before you approve it.

## Learning objectives

- Explain what `init`, `validate`, `fmt`, `plan`, `apply`, and `destroy` do, and when to run each one.
- Read the plan symbols and recognize a replacement before you approve it.
- Save a plan and apply exactly that plan.
- See what happens when someone changes a managed resource by hand.

## Explanation

```mermaid
flowchart LR
    write["Write .tf files"] --> init["terraform init"]
    init --> check["terraform fmt<br/>terraform validate"]
    check --> plan["terraform plan"]
    plan --> apply["terraform apply"]
    apply --> write
    apply -. "when you no longer need it" .-> destroy["terraform destroy"]
```

| Command | What it does | Changes infrastructure? |
| --- | --- | --- |
| `terraform init` | Downloads providers into `.terraform/`, writes or checks `.terraform.lock.hcl`, prepares the state storage | No |
| `terraform fmt` | Rewrites `.tf` files in the official style | No (only your files) |
| `terraform validate` | Checks syntax, names, and types, without contacting any API | No |
| `terraform plan` | Reads the real infrastructure, compares it with your files, and prints the changes it would make | No |
| `terraform apply` | Makes a plan, asks for `yes`, then makes the changes and records them in state | **Yes** |
| `terraform destroy` | Plans the deletion of everything in state, asks for `yes`, then deletes it | **Yes** |

Run `init` again whenever you add a provider or change a version constraint.

### Reading a plan

Each resource in a plan starts with a symbol:

| Symbol | Meaning |
| --- | --- |
| `+` | create |
| `~` | update in place: the resource stays, some arguments change |
| `-/+` | **replace**: destroy, then create a new one. The arguments marked `# forces replacement` cause it |
| `-` | destroy |
| `<=` | read a data source (level 02) |

The last line sums it up: `Plan: 1 to add, 0 to change, 1 to destroy.` A replacement counts as one add and one destroy.
**Always read that line.** A small edit that replaces a database is the classic accident.

`(known after apply)` means the value does not exist yet: an ID, for example, is chosen by the system when the resource
is created.

### Saved plans

Between your `plan` and your `apply`, someone else may change the infrastructure. `terraform plan -out=FILE` saves the
plan, and `terraform apply FILE` applies **exactly** that plan without asking again. Pipelines use this: one step makes
the plan, a person reviews it, and a later step applies the same file.

### `-auto-approve`

`terraform apply -auto-approve` and `terraform destroy -auto-approve` skip the `yes` question. Use them only in
automation, after the plan was reviewed, never to save typing on your own work.

## Example

Use the configuration from the previous lesson:

```bash
cd 01-terraform-basics/01-beginner/examples/first-configuration
terraform init
```

`init` creates a `.terraform/` folder with the provider program inside. It is downloaded again on every computer, so
`.gitignore` keeps it out of Git. The lock file is committed.

### Format and validate

Break the formatting on purpose: open `main.tf` and remove the spaces before `=` on the `content` line. Then:

```bash
terraform fmt -check
echo $?
```

```text
main.tf
3
```

`-check` lists the files that need formatting and exits with a non-zero code, which is how CI catches them.
`-diff` shows the change while it fixes the file:

```bash
terraform fmt -diff
```

```text
main.tf
--- old/main.tf
+++ new/main.tf
@@ -16,6 +16,6 @@
 # "local_file" is the type, "greeting" is the name you use to refer to it.
 resource "local_file" "greeting" {
   filename        = "${path.module}/hello.txt"
-  content = "Hello from Terraform. Let's Learn!\n"
+  content         = "Hello from Terraform. Let's Learn!\n"
   file_permission = "0644"
 }
```

Now misspell `filename` as `filenme` and validate:

```bash
terraform validate
```

```text
Error: Missing required argument

  on main.tf line 17, in resource "local_file" "greeting":
  17: resource "local_file" "greeting" {

The argument "filename" is required, but no definition was found.

Error: Unsupported argument

  on main.tf line 18, in resource "local_file" "greeting":
  18:   filenme         = "${path.module}/hello.txt"

An argument named "filenme" is not expected here. Did you mean "filename"?
```

Fix the typo; `terraform validate` then prints `Success! The configuration is valid.`

### Plan, apply, and plan again

```bash
terraform apply
```

Type `yes`. Then run a plan with nothing changed:

```bash
terraform plan
```

```text
local_file.greeting: Refreshing state... [id=234f6d074a527a7a930cb9af3a41f348bd157a22]

No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.
```

This is **idempotency**: applying the same configuration again changes nothing.

### A replacement, from a saved plan

Change the `content` in `main.tf` to `"Hello again from Terraform!\n"` and save a plan:

```bash
terraform plan -out=change.tfplan
```

```text
Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
-/+ destroy and then create replacement

Terraform will perform the following actions:

  # local_file.greeting must be replaced
-/+ resource "local_file" "greeting" {
      ~ content              = <<-EOT # forces replacement
          - Hello from Terraform. Let's Learn!
          + Hello again from Terraform!
        EOT
      ...
      ~ id                   = "234f6d074a527a7a930cb9af3a41f348bd157a22" -> (known after apply)
        # (3 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

The `local` provider cannot edit a file in place, so a new content **forces replacement**. Apply the saved plan; it
does not ask for confirmation, because you already reviewed it:

```bash
terraform apply change.tfplan
```

```text
local_file.greeting: Destroying... [id=234f6d074a527a7a930cb9af3a41f348bd157a22]
local_file.greeting: Destruction complete after 0s
local_file.greeting: Creating...
local_file.greeting: Creation complete after 0s [id=da1ed5859f937ecd12be838ffa7f8959e2665a56]

Apply complete! Resources: 1 added, 0 changed, 1 destroyed.
```

A saved plan can contain secrets, so `.gitignore` keeps `*.tfplan` files out of Git. Delete it: `rm change.tfplan`.

### Changes made by hand

Edit the file outside Terraform, then plan:

```bash
echo "changed by hand" > hello.txt
terraform plan
```

```text
local_file.greeting: Refreshing state... [id=da1ed5859f937ecd12be838ffa7f8959e2665a56]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # local_file.greeting will be created
...
Plan: 1 to add, 0 to change, 0 to destroy.
```

During the **refresh**, the provider saw that the file no longer has the content it created, so it treats the
resource as gone and plans to create it again. The next `apply` would overwrite your manual change. This is how Terraform
undoes **drift**: when the real world and the configuration disagree, the configuration wins.

Clean up: run `terraform apply` to restore the file, put the original `content` back in `main.tf`, and run
`terraform apply` again, then `terraform destroy`.

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--the-core-workflow).

## Further reading

- [The core Terraform workflow](https://developer.hashicorp.com/terraform/intro/core-workflow).
- [`terraform plan` command](https://developer.hashicorp.com/terraform/cli/commands/plan).
