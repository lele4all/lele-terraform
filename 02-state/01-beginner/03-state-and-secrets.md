# State and secrets

Find the secrets that state exposes, and learn how teams protect them.

## Learning objectives

- Show that `sensitive` hides a value on the screen, not in the file.
- List every place a secret reaches: state, its backup, saved plans, and JSON output.
- Choose measures to protect state.

## Explanation

Terraform stores **every attribute** of every resource, because it needs them for the next plan. If an attribute is a
password, the password is in the state, in plain text. Marking a value `sensitive` only changes what Terraform
**prints**.

So the rule is simple: **anyone who can read the state can read its secrets.** Treat the file like a password.

| Measure | What it gives you |
| --- | --- |
| Do not commit state, backups, or saved plans | Secrets stay out of Git history, where they are hard to remove |
| Remote backend with access control | Only the people and pipelines that need it can read it |
| Encryption at rest and in transit | A stolen disk or a network capture is not enough |
| Separate state per environment | Access to `dev` does not give access to `prod` |
| Keep the secret out of state | Nothing to steal |

The last one is the strongest. Newer versions of Terraform and OpenTofu support **ephemeral** values, which are never
written to state, and OpenTofu can also encrypt the state itself. Both are planned for level `03`.

## Example

Use the stack from the previous lessons.

```bash
cd 02-state/01-beginner/examples/state-basics
terraform state show random_password.api_key
```

```text
# random_password.api_key:
resource "random_password" "api_key" {
    bcrypt_hash = (sensitive value)
...
    result      = (sensitive value)
...
}
```

Hidden on the screen. Now look in the file:

```bash
grep '"result":' terraform.tfstate
```

```text
            "result": "zUcslWnSqJyBUon6jbLnPy6b",
```

JSON output does not hide it either:

```bash
terraform output -json
```

```text
{
  "api_key": {
    "sensitive": true,
    "type": "string",
    "value": "zUcslWnSqJyBUon6jbLnPy6b"
  },
...
```

This matters in pipelines: `terraform show -json` or `terraform output -json` in a job log publishes your secrets to
everyone who can read the log.

### Saved plans and backups

A saved plan is a ZIP file with a copy of the state inside:

```bash
terraform plan -destroy -out=x.tfplan
unzip -p x.tfplan tfstate | grep -c '"result":'
rm x.tfplan
```

The count is `1`: the secret is in the plan file too. A pipeline that stores plans as artifacts must protect them.

Terraform also writes the previous state to `terraform.tfstate.backup`. If you delete a secret from your
configuration and apply, the new state no longer has it, but **the backup still does**.

### What this repository does

The `.gitignore` covers all of them. Ask Git which rule matches:

```bash
git check-ignore -v terraform.tfstate terraform.tfstate.backup x.tfplan
```

```text
.gitignore:3:*.tfstate    terraform.tfstate
.gitignore:4:*.tfstate.*    terraform.tfstate.backup
.gitignore:8:*.tfplan    x.tfplan
```

On your own computer, the state file is created readable by every local user (`-rw-r--r--`) with the usual settings.
On a shared machine, restrict it: `chmod 600 terraform.tfstate*`.

### If a secret leaks

Deleting the file, or the commit, is not enough: someone may already have a copy. **Replace the secret.** For a
generated one:

```bash
terraform apply -replace=random_password.api_key
```

Then update everything that uses it. Clean up:

```bash
terraform destroy
rm terraform.tfstate*
```

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--state-and-secrets).

## Further reading

- [Manage sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data), in the Terraform documentation.
- [OpenTofu state encryption](https://opentofu.org/docs/language/state/encryption/).
