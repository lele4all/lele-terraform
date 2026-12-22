# Composition: modules that work together

Connect small modules into a system, and decide who creates what they share.

## Learning objectives

- Pass a dependency into a module instead of creating it inside.
- Compare flat composition with nested modules.
- Use `for_each` on a module.

## Explanation

### Pass dependencies in

The `web` and `database` modules both need a network. Which one should create it? **Neither.** If `web` created it, you could not
run a database without a web server, or put two web servers on one network.

So both take a `network_name` input, and the caller decides. This idea is called **dependency inversion**, the same principle
as the D in SOLID: a module asks for what it needs, and does not go and get it.

### Flat or nested

| | Flat composition | Nested modules |
| --- | --- | --- |
| Who connects the modules | The root module | A module that calls other modules |
| Example | [`examples/composition/`](examples/composition/) | [`examples/modules/shop/`](examples/modules/shop/) |
| Good for | Seeing everything in one place, changing one part | Creating the whole group many times, always the same way |
| Cost | Every root repeats the connections | Every value passes through one more layer |

```mermaid
flowchart TB
    subgraph flat [Flat]
        r1[root] --> n1[network]
        r1 --> d1[module.database]
        r1 --> w1[module.web]
    end
    subgraph nested [Nested]
        r2[root] --> s2[module.shop]
        s2 --> n2[network]
        s2 --> d2[module.database]
        s2 --> w2[module.web]
    end
```

Start flat. Add a wrapping module when you really create the same group more than once, as the environments in
[lesson 4](04-environments.md) do. Avoid going deeper than two levels: a value that travels through four modules is hard to follow.

## Example

[`examples/composition/`](examples/composition/) creates one network, one database, and two web servers:

```hcl
resource "docker_network" "shop" {
  name = "lele-shop"
}

module "database" {
  source = "../modules/database"

  name         = "lele-shop-db"
  network_name = docker_network.shop.name
}

module "web" {
  source   = "../modules/web"
  for_each = { shop = 8080, admin = 8081 }

  name          = "lele-${each.key}-web"
  external_port = each.value
  network_name  = docker_network.shop.name
}
```

```bash
cd 03-modules/02-intermediate/examples/composition
terraform init
terraform apply
terraform state list
```

```text
Apply complete! Resources: 9 added, 0 changed, 0 destroyed.

Outputs:

urls = {
  "admin" = "http://localhost:8081"
  "shop" = "http://localhost:8080"
}
docker_network.shop
module.database.docker_container.this
module.database.docker_image.this
module.database.docker_volume.data
module.database.random_password.this
module.web["admin"].docker_container.this
module.web["admin"].docker_image.this
module.web["shop"].docker_container.this
module.web["shop"].docker_image.this
```

Check that the containers can talk to each other on the shared network:

```bash
docker run --rm --network lele-shop alpine:3.25 nc -zv lele-shop-db 5432
```

```text
lele-shop-db (172.18.0.4:5432) open
```

### Dependencies cross module borders

```bash
terraform graph | grep -- '-> "docker_network.shop"'
```

```text
  "module.database.docker_container.this" -> "docker_network.shop";
  "module.web.docker_container.this" -> "docker_network.shop";
```

Terraform does not wait for "the network, then a module". It orders single resources, through the references you pass in. This is
also why `depends_on` on a whole module is a last resort: it makes **everything** inside wait.

Run `terraform destroy` when you are done.

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--composition).

## Further reading

- [Module composition](https://developer.hashicorp.com/terraform/language/modules/develop/composition).
