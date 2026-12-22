# Drift: when reality and state disagree

Find changes that were made outside Terraform, and decide which side should win.

## Learning objectives

- Explain what drift is, and what Terraform can and cannot see.
- Tell a normal plan, a refresh-only plan, and a plan without refresh apart.
- Use exit codes to detect drift in a script.

## Explanation

**Drift** is a difference between the real infrastructure and what Terraform last recorded, caused by a change outside Terraform:
an urgent fix in the console, a script, another tool.

At the start of every plan, Terraform **refreshes**: it asks the provider about each object in state. Then it plans to
make reality match the **code** again.

| Command | What it compares | Result |
| --- | --- | --- |
| `terraform plan` | Code with reality | How to bring reality back to the code |
| `terraform plan -refresh-only` | State with reality | What changed outside, with no plan to undo it |
| `terraform plan -refresh=false` | Code with state | Fast, but blind to drift |

When you find drift, there are three honest answers:

1. **The code is right.** Apply, and the manual change is undone.
2. **Reality is right.** Change the code to match, until the plan is empty.
3. **Terraform should not own this attribute.** Use `ignore_changes`
   ([lifecycle rules](../../01-terraform-basics/02-intermediate/05-lifecycle-and-terraform-data.md)), and write down who does.

Before you choose, find out **who** changed it and **why**. Undoing an urgent fix at 3 in the morning can bring the incident
back.

## Example

Use the stack from level `01`:

```bash
cd 02-state/01-beginner/examples/state-basics
terraform init
terraform apply
```

Now play the colleague who raises the memory limit by hand:

```bash
docker update --memory 256m --memory-swap 256m lele-shop-web
terraform plan
```

```text
  # docker_container.web will be updated in-place
  ~ resource "docker_container" "web" {
        id                                          = "12b4ac77ab1add4328661501f0ba99e22bcf83cd1c00142c12ed36bd7096b0ec"
      ~ memory                                      = 256 -> 128
      ~ memory_swap                                 = 256 -> 128
        name                                        = "lele-shop-web"
...
Plan: 0 to add, 1 to change, 0 to destroy.
```

Read the arrow carefully: `256 -> 128` is what Terraform **will do**. The direction tells you that 256 is reality.

### Only look

```bash
terraform plan -refresh-only
```

```text
Note: Objects have changed outside of Terraform
...
  # docker_container.web has changed
...
      ~ memory                                      = 128 -> 256
      ~ memory_swap                                 = 128 -> 256
...
This is a refresh-only plan, so Terraform will not take any actions to undo
these.
```

Now the arrow is the other way around: it shows what **happened**. You will also see some noise, such as empty lists
that the provider fills in on its first refresh.

Applying a refresh-only plan writes 256 to the state. It does **not** change your code, so the next normal plan still wants
to go back to 128. To accept the change, edit the code.

### Detect it in a script

With `-detailed-exitcode`, the exit code tells you the result: `0` means no changes, `1` an error, `2` changes.

```bash
terraform plan -detailed-exitcode > /dev/null; echo $?
terraform apply -auto-approve > /dev/null
terraform plan -detailed-exitcode > /dev/null; echo $?
```

```text
2
0
```

A scheduled pipeline that runs this every night is a simple drift detector. The `05-delivery-workflows` topic will build
one.

### What Terraform cannot see

```bash
docker exec lele-shop-web sh -c 'echo x > /tmp/x'
docker network create lele-by-hand
terraform plan
```

```text
No changes. Your infrastructure matches the configuration.
```

Two real changes, and an empty plan. Terraform only checks **objects in its state**, and only the **attributes the
provider reads**. A file inside a container and a network created by hand are both invisible. An empty plan does
not prove that nobody touched anything.

Clean up:

```bash
docker network rm lele-by-hand
terraform destroy
rm terraform.tfstate*
```

## Exercise

Do [exercise 4](exercises/README.md#exercise-4--drift).

## Further reading

- [Manage resource drift](https://developer.hashicorp.com/terraform/tutorials/state/resource-drift), a HashiCorp tutorial.
- [`terraform plan` options](https://developer.hashicorp.com/terraform/cli/commands/plan).
