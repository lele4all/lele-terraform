# Step 3 — Extract the modules

Split the file into two modules while the catalog keeps running. No container may be recreated, and no data may be lost.

## Design first

Write down the answers before you write code:

1. What is the purpose of each module, in one sentence?
2. Which inputs does each one need?
3. Where do the networks go?
4. How does the API get the password?

The design in this project:

| | `database` | `service` |
| --- | --- | --- |
| Purpose | PostgreSQL with a generated password | Any HTTP service, hardened |
| Inputs | `name`, `network_name`, `database`, `init_sql` | `name`, `image`, `external_port`, `network_names`, `env` |
| Outputs | `client_env` | `url`, `container_id` |

- **The networks stay in the root module.** They describe how this application is connected. A module that creates its own network cannot
  share it.
- **`client_env` is a map with everything a client needs.** The root module passes it on without looking inside:
  `env = module.database.client_env`.
- **Hardening is not an input.** Every service gets it.

Write both modules yourself, with the resources from `flat/main.tf`. Then compare with [`modules/database`](../modules/database/README.md)
and [`modules/service`](../modules/service/README.md).

## The new root module

[`stack/`](../stack/main.tf) calls the modules, and uses the **same backend and schema** as `flat/`. So it continues with the state of the
running catalog, from another folder.

```bash
cd ~/tf-exercises/shop-catalog/stack
mv moved.tf moved.tf.off
terraform init
terraform plan
```

Do not apply this plan:

```text
  # docker_volume.database will be destroyed
...
  # module.database.docker_volume.data will be created
...
Plan: 6 to add, 0 to change, 6 to destroy.
```

For Terraform, a new address is a new resource. The destroyed volume is the shop's data.

## Tell Terraform what moved

```bash
mv moved.tf.off moved.tf
terraform plan
```

[`moved.tf`](../stack/moved.tf) has one block for each resource, for example:

```hcl
moved {
  from = docker_volume.database
  to   = module.database.docker_volume.data
}
```

```text
  # docker_container.catalog has moved to module.catalog.docker_container.this
  # docker_image.catalog has moved to module.catalog.docker_image.this
  # docker_container.database has moved to module.database.docker_container.this
  # docker_image.postgres has moved to module.database.docker_image.this
  # docker_volume.database has moved to module.database.docker_volume.data
  # random_password.database has moved to module.database.random_password.this
...
Plan: 0 to add, 0 to change, 0 to destroy.
```

**Zero, zero, zero** is the only acceptable result of a refactoring. If your own modules show a change, compare the arguments with
`flat/main.tf`.

The plan also reads `data.http.health`, and prints `Check block assertion known after apply`. That is the health check, for step 5.

```bash
docker ps --format '{{.ID}} {{.Names}}'
terraform apply
docker ps --format '{{.ID}} {{.Names}}'
```

The container IDs are the same before and after.

From now on, `flat/` is history. Never apply it again: its code does not match the state anymore, and it would undo the move.

## Checkpoint

- `terraform state list` shows addresses that start with `module.database` and `module.catalog`.
- `curl http://localhost:8000/products` still works, and `docker ps` shows that no container was restarted.

Next: [version a module](04-version-a-module.md).
