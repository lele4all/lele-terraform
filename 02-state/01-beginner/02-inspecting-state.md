# Inspecting state

Read state with commands instead of opening the file, and pick the right command for people and for scripts.

## Learning objectives

- List the resources in state, and show one in detail.
- Read outputs for people and for scripts.
- Get the whole state as JSON for a tool.

## Explanation

The JSON layout of `terraform.tfstate` is internal and may change between versions. The commands are stable, work the
same with a remote backend, and hide sensitive values when they print for people.

| Command | Use it to |
| --- | --- |
| `terraform state list` | See every address Terraform manages here |
| `terraform state show <address>` | See the attributes of one resource |
| `terraform show` | See everything, in a readable form |
| `terraform output` | See the outputs |
| `terraform output -raw <name>` | Pass one value to a script |
| `terraform show -json` | Give the whole state to a tool, in a documented format |
| `terraform state pull` | Download the raw state, for example for a backup |

None of these change anything. They also do not ask Docker: they show what Terraform **last recorded**.

## Example

Use the stack from the previous lesson.

```bash
cd 02-state/01-beginner/examples/state-basics
terraform state list
```

```text
docker_container.web
docker_image.web
docker_network.shop
random_password.api_key
```

```bash
terraform state show docker_network.shop
```

```text
# docker_network.shop:
resource "docker_network" "shop" {
    attachable  = false
    driver      = "bridge"
    id          = "581da9528932f6207d351c62a0492f8707bd7939802b1a29636bd274f1ef385f"
    ingress     = false
    internal    = false
    ipam_driver = "default"
    ipv6        = false
    name        = "lele-shop"
    options     = {}
    scope       = "local"

    ipam_config {
        aux_address = {}
        gateway     = "172.18.0.1"
        ip_range    = null
        subnet      = "172.18.0.0/16"
    }
}
```

The configuration only sets `name`. The rest are defaults, and values Docker chose, such as the subnet. This is a quick way
to find an attribute you want to reference in your code.

Check that the ID is the real one:

```bash
docker network ls --filter name=lele-shop --format '{{.ID}} {{.Name}}'
```

```text
581da9528932 lele-shop
```

Outputs, for people and then for a script:

```bash
terraform output
curl -s "$(terraform output -raw url)" | grep '<title>'
```

```text
api_key = <sensitive>
url = "http://localhost:8080"
<title>Welcome to nginx!</title>
```

For anything more than one value, use JSON and a tool such as `jq`:

```bash
terraform show -json | jq -r '.values.root_module.resources[].address'
```

```text
docker_container.web
docker_image.web
docker_network.shop
random_password.api_key
```

Be careful with JSON: it does **not** hide sensitive values. The next lesson shows this.

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--inspecting-state).

## Further reading

- [`terraform state` commands](https://developer.hashicorp.com/terraform/cli/commands/state).
- [JSON output format](https://developer.hashicorp.com/terraform/internals/json-format).
