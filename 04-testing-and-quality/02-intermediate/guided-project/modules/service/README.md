# Module: service

Runs one HTTP service as a hardened container: read-only root file system, no capabilities, a memory limit without swap, and
a port that is reachable from your computer only.

```hcl
module "catalog" {
  source = "../modules/service"

  name          = "lele-catalog-api"
  image         = var.catalog_image
  external_port = 8000
  network_names = [docker_network.public.name, docker_network.data.name]
  env           = module.database.client_env
}
```

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | required | Name of the container |
| `image` | `string` | required | Image to run, with a `HEALTHCHECK` and a non-root user |
| `external_port` | `number` | required | Port on your computer, 1024 to 65535 |
| `network_names` | `set(string)` | required | Docker networks to join |
| `container_port` | `number` | `8000` | Port inside the container |
| `env` | `map(string)` | `{}` | Environment variables. Sensitive |

| Output | Description |
| --- | --- |
| `url` | Address of the service on your computer |
| `container_id` | ID of the container |

`apply` waits until the image's health check passes.
