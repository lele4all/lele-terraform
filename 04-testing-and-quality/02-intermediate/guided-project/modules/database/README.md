# Module: database

PostgreSQL 18 with a generated password, a named volume, and an optional script for an empty database. It publishes no
port: only containers on the same Docker network can reach it.

```hcl
module "database" {
  source = "../modules/database"

  name         = "lele-catalog-db"
  network_name = docker_network.data.name
  database     = "catalog"
  init_sql     = file("${path.module}/../db/init.sql")
}
```

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | required | Name of the container. The volume is called `<name>-data` |
| `network_name` | `string` | required | Docker network to join |
| `database` | `string` | required | Name of the database, and of its user |
| `init_sql` | `string` | `""` | SQL that runs once, when the volume is empty |

| Output | Description |
| --- | --- |
| `client_env` | Environment variables a client needs to connect. Sensitive |

- Destroying the module deletes the volume and its data.
- Changing `init_sql` replaces the container, but does not run the new script on a volume that already has data.
