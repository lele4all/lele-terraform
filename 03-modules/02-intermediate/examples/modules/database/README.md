# Module: database

Runs PostgreSQL with a generated password and a named volume, on a Docker network that the caller provides. The
database is not reachable from your computer, only from containers on the same network.

```hcl
module "database" {
  source = "../modules/database"

  name         = "lele-shop-db"
  network_name = docker_network.shop.name
}
```

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | required | Name of the container. The volume is called `<name>-data` |
| `network_name` | `string` | required | Docker network to join |
| `database` | `string` | `"shop"` | Name of the database, and of its user |

| Output | Description |
| --- | --- |
| `host` | Host name of the database on the Docker network |
| `password` | Generated password, sensitive. It is stored in the caller's state |

Destroying this module deletes the volume and its data.
