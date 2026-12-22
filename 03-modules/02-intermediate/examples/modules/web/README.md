# Module: web

Runs one hardened nginx container on a Docker network that the caller provides.

```hcl
module "web" {
  source = "../modules/web"

  name          = "lele-shop-web"
  external_port = 8080
  network_name  = docker_network.shop.name
}
```

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | required | Name of the container |
| `external_port` | `number` | required | Port on your computer, 1024 to 65535 |
| `network_name` | `string` | required | Docker network to join |
| `memory_mib` | `number` | `128` | Memory limit in MiB, without swap |

| Output | Description |
| --- | --- |
| `url` | Address of the web server |
