# Module: shop

One complete LeLe Shop environment: a network, a database, and a web server. It calls the [`web`](../web/README.md) and
[`database`](../database/README.md) modules.

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `environment` | `string` | required | Name of the environment, used in every resource name |
| `web_port` | `number` | required | Port on your computer, 1024 to 65535 |
| `web_memory_mib` | `number` | `128` | Memory limit of the web server in MiB |

| Output | Description |
| --- | --- |
| `url` | Address of the shop |
| `database_host` | Host name of the database on the shop's network |
