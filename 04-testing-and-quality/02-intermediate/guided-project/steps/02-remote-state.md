# Step 2 — Remote state

The state of the catalog is a file in your folder. Move it to PostgreSQL, so that a team can share it and only one person can change it
at a time.

## Create the backend

[`state-backend/main.tf`](../state-backend/main.tf) is the configuration from
[Remote state and locking](../../../../02-state/02-intermediate/01-remote-state-and-locking.md): a PostgreSQL container on port 5433. It is
a different database from the shop's: infrastructure state and product data have different owners, backups, and access.

```bash
cd ~/tf-exercises/shop-catalog/state-backend
terraform init
terraform apply
export PG_CONN_STR="$(terraform output -raw conn_str)"
```

The connection string contains a password, so it stays in an environment variable. You need it in **every new terminal**.

## Move the state

In `flat/main.tf`, add a backend inside the `terraform` block, after `required_providers`:

```hcl
  backend "pg" {
    schema_name = "catalog"
  }
```

```bash
cd ../flat
terraform plan
```

```text
Error: Backend initialization required, please run "terraform init"
```

```bash
terraform init -migrate-state
```

Answer `yes` to copy the state:

```text
Successfully configured the backend "pg"! Terraform will automatically
use this backend unless the backend configuration changes.
```

```bash
terraform plan
```

```text
No changes. Your infrastructure matches the configuration.
```

That line is the proof: Terraform found the same eight resources in the new place.

## Delete the old copies

The old state is still in your folder, with the password in it:

```bash
rm terraform.tfstate terraform.tfstate.backup
```

Do this only **after** the plan says `No changes`.

## Checkpoint

- `terraform state list` shows eight resources, and there is no `terraform.tfstate` in `flat/`.
- You can explain why `state-backend/` itself uses local state.

Next: [extract the modules](03-extract-the-modules.md).
