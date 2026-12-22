# Dependencies: implicit references and `depends_on`

Understand how Terraform decides the order of its work, and when you need to tell it explicitly.

## Learning objectives

- Explain how references create implicit dependencies.
- Use `depends_on` for a dependency that no reference shows, and explain why it should be rare.
- Read the dependency graph with `terraform graph`.
- Explain why a value marked `sensitive` is still a secret in the state file.

## Explanation

Terraform builds a **dependency graph** before it does anything. Each resource is a node; each reference such as
`docker_network.shop.name` is an edge that says "create the network first". Resources with no path between them are
created **in parallel**, up to 10 at a time by default. On destroy, Terraform walks the graph in reverse.

```mermaid
flowchart LR
    net[docker_network.shop]
    vol[docker_volume.db_data]
    pwd[random_password.db]
    pgimg[docker_image.postgres]
    webimg[docker_image.web]
    db[docker_container.db]
    web[docker_container.web]
    net --> db
    vol --> db
    pwd --> db
    pgimg --> db
    net --> web
    webimg --> web
    db -. depends_on .-> web
```

Arrows point from what is created first to what needs it. The dotted arrow is the one explicit dependency.

### `depends_on`

Sometimes a resource needs another one, but nothing in its arguments refers to it. For example, a web server that reads
from the database at runtime, through configuration Terraform does not see. Then you say it explicitly:

```hcl
depends_on = [docker_container.db]
```

Use `depends_on` only when no reference exists. A reference is better: it documents **why** the order matters, and
Terraform knows exactly which attribute is needed. `depends_on` on a module or a data source can also make plans show
more "known after apply" values than necessary.

### Generated secrets

The `random` provider generates values such as passwords, and keeps them stable until you replace the resource. Its
`result` is marked **sensitive**: plans and outputs show `(sensitive value)`. The value is still written to the state
file in plain text, because Terraform needs it to compare on the next plan. Protecting state is the subject of
[`02-state`](../../02-state/README.md).

## Example

[`examples/dependencies/`](examples/dependencies/) runs a small shop: a PostgreSQL database with a generated password,
a named volume for its data, and nginx, both on a private network. The database has a health check, and `wait = true`
makes Terraform wait until it is healthy.

```bash
cd 01-terraform-basics/02-intermediate/examples/dependencies
terraform init
terraform apply
```

```text
docker_image.postgres: Creating...
docker_volume.db_data: Creating...
docker_network.shop: Creating...
docker_image.web: Creating...
random_password.db: Creating...
docker_volume.db_data: Creation complete after 0s [id=lele-shop-db-data]
random_password.db: Creation complete after 0s [id=none]
...
docker_network.shop: Creation complete after 2s [id=765a2b6dd1a5...]
docker_container.db: Creating...
docker_container.db: Creation complete after 3s [id=4696641230ce...]
docker_container.web: Creating...
docker_container.web: Creation complete after 0s [id=57125d113807...]

Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

db_password = <sensitive>
```

The five independent resources start together. The database waits for all four of its references, and the web container
waits for the healthy database.

```bash
docker ps --format '{{.Names}}\t{{.Status}}'
```

```text
lele-shop-web Up Less than a second
lele-shop-db Up 3 seconds (healthy)
```

### Read the graph

`terraform graph` prints the graph in the DOT language. Filter the edges of the two containers:

```bash
terraform graph | grep -E '"docker_container.(web|db)" -> '
```

```text
  "docker_container.db" -> "docker_image.postgres";
  "docker_container.db" -> "docker_network.shop";
  "docker_container.db" -> "docker_volume.db_data";
  "docker_container.db" -> "random_password.db";
  "docker_container.web" -> "docker_container.db";
  "docker_container.web" -> "docker_image.web";
```

In DOT output, an arrow points from a resource to what it **depends on**. The tool Graphviz can draw the full graph
as an image: `terraform graph | dot -Tsvg > graph.svg`.

### The secret in state

```bash
terraform output -raw db_password; echo
grep -c '"result": "' terraform.tfstate
```

The first command prints the password: `-raw` shows sensitive values on purpose. The second finds it in the state file
in plain text.

### Destroy

```bash
terraform destroy
```

```text
docker_container.web: Destroying...
docker_container.web: Destruction complete after 0s
docker_image.web: Destroying...
...
docker_container.db: Destroying...
docker_container.db: Destruction complete after 1s
docker_network.shop: Destroying...
docker_volume.db_data: Destroying...
...
Destroy complete! Resources: 7 destroyed.
```

The reverse order: the web container goes first, the network and volume last. Destroying the volume **deletes the
database data**. [Lesson 5](05-lifecycle-and-terraform-data.md) shows how to protect it.

## Exercise

Do [exercise 4](exercises/README.md#exercise-4--dependencies).

## Further reading

- [The `depends_on` meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on).
- [`terraform graph`](https://developer.hashicorp.com/terraform/cli/commands/graph).
