# Remote state and locking

Move state from a file on your computer to a PostgreSQL database that a team can share, and see locking stop two
people from changing the same infrastructure at the same time.

## Learning objectives

- Explain the problems a remote backend solves, and the ones it does not.
- Configure the `pg` backend without writing a password in the code.
- See a lock in action, and use `-lock-timeout`.
- Migrate an existing local state to a remote backend.

## Explanation

A local state file works for one person on one computer. With a team, three problems appear:

| Problem | What a remote backend does |
| --- | --- |
| Everyone needs the same, latest state | One shared place, read at the start of every command |
| Two people apply at the same time and overwrite each other | **Locking**: the second one is refused, or waits |
| The state is lost with a laptop | It lives on a server that you can back up |

A **backend** is where Terraform keeps state. The common choice on AWS is an S3 bucket, which this repository covers in
level `03`. Here you use the `pg` backend, because PostgreSQL runs in a container and costs nothing. The ideas are the same.

### Where does the backend's own state go?

The database that stores state is infrastructure too, and Terraform can create it. But it cannot store its **own** state in
a database that does not exist yet. The usual answer is a small, separate configuration with local state that creates
only the backend, and changes rarely. That is why this example has two folders:

| Folder | Creates | State |
| --- | --- | --- |
| [`remote-state/backend/`](examples/remote-state/backend/) | The PostgreSQL server | Local file |
| [`remote-state/app/`](examples/remote-state/app/) | A web server | PostgreSQL |

### The backend block

```hcl
terraform {
  backend "pg" {
    schema_name = "shop_web"
  }
}
```

- `schema_name` separates configurations that share the database. **Each configuration needs its own**, or they would
  share one state and try to destroy each other's resources.
- The connection string is missing on purpose: it contains a password. Terraform reads it from the environment
  variable `PG_CONN_STR`.
- A backend block cannot use variables in Terraform. Environment variables and `terraform init -backend-config=...`
  are the ways to pass values from outside.

## Example

### Start the backend

```bash
cd 02-state/02-intermediate/examples/remote-state/backend
terraform init
terraform apply
export PG_CONN_STR="$(terraform output -raw conn_str)"
```

The server listens on `127.0.0.1:5433` only, so other computers cannot reach it. The connection uses `sslmode=disable`,
which is acceptable only because it never leaves your computer. A real server needs TLS.

### Use it

In the same terminal, so that `PG_CONN_STR` is set:

```bash
cd ../app
terraform init
```

```text
Initializing the backend...

Successfully configured the backend "pg"! Terraform will automatically
use this backend unless the backend configuration changes.
```

```bash
terraform apply
ls -A
```

```text
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
.terraform
.terraform.lock.hcl
main.tf
```

There is no `terraform.tfstate`. The state is a row in the database:

```bash
docker exec lele-state-db psql -U terraform -d terraform_state \
  -c "SELECT id, name, length(data) AS bytes, data::json->>'serial' AS serial FROM shop_web.states"
```

```text
 id |  name   | bytes | serial 
----+---------+-------+--------
  1 | default |  5550 | 1
(1 row)
```

Every command from level `01` works the same: `terraform state list`, `terraform show`, `terraform output`.

### See the lock

Run `terraform apply -destroy`, and **do not answer** the question. Terraform holds the lock while it waits.
Open a second terminal, set `PG_CONN_STR` there too, go to the same folder, and plan:

```bash
terraform plan
```

```text
Error: Error acquiring the state lock

Error message: Workspace is already locked: default
Lock Info:
  ID:        3b989c93-8fc8-426b-ca44-3f9792665caf
  Path:      
  Operation: OperationTypePlan
  Who:       root@vm
  Version:   1.17.3
  Created:   2026-12-22 17:35:05.800521543 +0000 UTC
```

With the `pg` backend, this block describes **your own** refused request, not the person holding the lock. Other backends,
such as S3, show the holder.

Instead of failing at once, a command can wait. This is useful in pipelines:

```bash
terraform plan -lock-timeout=60s
```

Go back to the first terminal and answer `no`. The second one gets the lock and finishes its plan.

If a run crashes, the `pg` lock disappears by itself, because it belongs to the database connection. Backends that write
the lock as a separate object can leave it behind; `terraform force-unlock <ID>` removes it. Use it only when you are
**sure** that nobody is still running. Never use `-lock=false` to get past the error.

### Migrate a local state

You will usually have a local state first. Destroy the web server, then recreate it with a local backend in a copy
of the folder:

```bash
terraform destroy
mkdir -p ~/tf-exercises
cp -r ../app ~/tf-exercises/migrate
cd ~/tf-exercises/migrate
rm -rf .terraform
```

Delete the `backend "pg" { ... }` block from `main.tf`, then run `terraform init` and `terraform apply`. Now there is a
`terraform.tfstate`. Put the `backend` block back and plan:

```text
Error: Backend initialization required, please run "terraform init"

Reason: Initial configuration of the requested backend "pg"
```

Terraform noticed the change and refuses to continue with the wrong state. Migrate it, and answer `yes`:

```bash
terraform init -migrate-state
```

```text
Initializing the backend...
Do you want to copy existing state to the new backend?
  Pre-existing state was found while migrating the previous "local" backend to the
  newly configured "pg" backend. No existing state was found in the newly
  configured "pg" backend. Do you want to copy this state to the new "pg"
  backend? Enter "yes" to copy and "no" to start with an empty state.

  Enter a value: yes

Successfully configured the backend "pg"! Terraform will automatically
use this backend unless the backend configuration changes.
```

`terraform plan` now says `No changes`: the state moved, the infrastructure did not. The old `terraform.tfstate` is empty,
but `terraform.tfstate.backup` still has everything, **secrets included**. Delete both once the plan is clean.

### Back up the state

A shared state is also a single point of failure, and the `pg` backend keeps only the **latest** version. Before a risky
change, save a copy:

```bash
terraform state pull > backup.tfstate
```

For the whole database, use PostgreSQL's own tool, `pg_dump`. With S3, bucket versioning keeps old versions for you.

### Clean up

Order matters: first what is stored in the backend, then the backend.

```bash
terraform destroy
cd -
cd ../backend
terraform destroy
rm -rf ~/tf-exercises/migrate
```

## Trade-offs

| Backend | Good | Bad |
| --- | --- | --- |
| Local file | No setup | One person, no sharing |
| `pg` | Free, locking built in, easy if you already run PostgreSQL | You operate, secure, and back up a database; no history |
| S3 | Managed, versioning, access control with IAM | Needs AWS |
| HCP Terraform and similar services | State, locking, runs, and access control together | An account, and a paid plan for larger use |

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--remote-state-and-locking).

## Further reading

- [The `pg` backend](https://developer.hashicorp.com/terraform/language/backend/pg).
- [State locking](https://developer.hashicorp.com/terraform/language/state/locking).
