# Step 1 — The stack in one file

Translate the Compose file into Terraform, resource by resource, and start the catalog.

## Before you start

Work in a copy, and stop the Compose version if it is running. From the root of your clone:

```bash
mkdir -p ~/tf-exercises
cp -r 04-testing-and-quality/02-intermediate/guided-project ~/tf-exercises/shop-catalog
cd ~/tf-exercises/shop-catalog
```

## From Compose to Terraform

| Compose | Terraform |
| --- | --- |
| `networks: public`, and `data` with `internal: true` | Two `docker_network` resources |
| `volumes: db-data` | `docker_volume.database` |
| `POSTGRES_PASSWORD` in `.env` | `random_password.database`: nobody writes it |
| `services: db`, `api` | A `docker_image` and a `docker_container` each |
| `depends_on: condition: service_healthy` | `wait = true` on the database, and a reference to it in the API |
| `ports: "127.0.0.1:8000:8000"` | A `ports` block with `ip = "127.0.0.1"` |

Try it yourself first: create a folder `mine/`, and write the networks, the volume, the password, and the database. Then compare with
[`flat/main.tf`](../flat/main.tf).

Three parts deserve a closer look.

**The API waits for the database.** `DB_HOST` uses `docker_container.database.name`. This reference creates the dependency, and
`wait = true` makes Terraform wait until the database's health check passes. Only then does it create the API.

```hcl
env = [
  "DB_HOST=${docker_container.database.name}",
  "POSTGRES_DB=catalog",
  "POSTGRES_PASSWORD=${random_password.database.result}",
  "POSTGRES_USER=catalog",
]
```

**The database is not reachable.** It has no `ports` block, and its only network is internal. The API is on both networks.

**The seed data is uploaded.** The `upload` block copies `init.sql` into the container before it starts. PostgreSQL runs it when the
volume is empty.

## Run it

```bash
cd flat
terraform init
terraform apply
```

```text
Apply complete! Resources: 8 added, 0 changed, 0 destroyed.

Outputs:

url = "http://localhost:8000"
```

```bash
curl http://localhost:8000/health
curl http://localhost:8000/products
```

```text
{"status":"ok","version":"1.0.0"}
[{"id":1,"name":"LeLe mug","price":"12.90"},{"id":2,"name":"LeLe sticker pack","price":"4.50"},{"id":3,"name":"LeLe hoodie","price":"49.00"}]
```

## Prove the isolation

From the public network, the database does not even have a name:

```bash
docker run --rm --network lele-catalog-public alpine:3.25 timeout 3 nc -zv lele-catalog-db 5432
```

```text
nc: bad address 'lele-catalog-db'
```

And the database cannot call out:

```bash
docker exec lele-catalog-db timeout 4 nc -zv 1.1.1.1 443
```

```text
nc: 1.1.1.1 (1.1.1.1:443): Network unreachable
```

## Where is the password?

Terraform shows `(sensitive value)`. Now look here:

```bash
docker inspect lele-catalog-api -f '{{json .Config.Env}}'
grep '"result"' terraform.tfstate
```

Both show it in plain text. "Sensitive" hides a value from the output, nothing more. Anybody who can use Docker on this machine, or read
the state, has the password. Step 2 takes the state out of your folder.

## Checkpoint

- Both containers are `healthy` in `docker ps`.
- `terraform plan` says `No changes.`
- You can explain why the API is created last.

Keep the stack running. Next: [remote state](02-remote-state.md).
