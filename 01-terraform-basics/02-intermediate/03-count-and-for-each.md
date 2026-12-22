# `count` and `for_each`

Create many similar resources from one block, and learn why the choice between `count` and `for_each` decides what
happens when the list changes.

## Learning objectives

- Create several resources with `count` and with `for_each`.
- Read resource addresses with an index (`[0]`) and with a key (`["shop"]`).
- Predict what each one does when an item is removed from the middle.
- Turn many resources into one output with a splat or a `for` expression.

## Explanation

### `count`

```hcl
resource "docker_container" "worker" {
  count = length(var.workers)
  name  = "lele-worker-${var.workers[count.index]}"
  ...
}
```

`count` creates that many copies. Inside the block, `count.index` is 0, 1, 2, and so on. The copies are addressed by
**position**: `docker_container.worker[0]`, `docker_container.worker[1]`.

### `for_each`

```hcl
resource "docker_container" "site" {
  for_each = var.sites # map: name => port
  name     = "lele-site-${each.key}"
  ...
  ports {
    internal = 8080
    external = each.value
  }
}
```

`for_each` takes a map or a set of strings, and creates one copy per element. Inside the block, `each.key` and
`each.value` are the current element. Copies are addressed by **key**: `docker_container.site["shop"]`.

### Which one to choose

| Situation | Use |
| --- | --- |
| Identical copies, where only the number matters | `count` |
| Turn a resource on or off: `count = var.enabled ? 1 : 0` | `count` |
| Each copy has its own identity or settings | `for_each` |

The reason is what happens when an item in the **middle** is removed. With `count`, every item after it moves to a new
index, so Terraform changes or replaces them all. With `for_each`, the other keys do not move. The example shows both.

Keys of `for_each` must be known during plan: you cannot use a value that only exists after apply, such as a
generated ID, as a key.

### Getting values out

- A **splat** collects one attribute from every `count` copy: `docker_container.worker[*].name`.
- A **`for` expression** works on `for_each` resources, which are a map:
  `{ for name, site in docker_container.site : name => site.ports[0].external }`.

## Example

[`examples/count-and-for-each/`](examples/count-and-for-each/) creates three workers with `count` and two web sites
with `for_each`.

```bash
cd 01-terraform-basics/02-intermediate/examples/count-and-for-each
terraform init
terraform apply
terraform state list
```

```text
Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

site_urls = {
  "admin" = "http://localhost:8081"
  "shop" = "http://localhost:8080"
}
worker_names = [
  "lele-worker-emails",
  "lele-worker-invoices",
  "lele-worker-reports",
]
docker_container.site["admin"]
docker_container.site["shop"]
docker_container.worker[0]
docker_container.worker[1]
docker_container.worker[2]
docker_image.alpine
docker_image.web
```

### Remove the first worker

```bash
terraform plan -var 'workers=["invoices","reports"]'
```

```text
  # docker_container.worker[0] must be replaced
      ~ name                                        = "lele-worker-emails" -> "lele-worker-invoices" # forces replacement
  # docker_container.worker[1] must be replaced
      ~ name                                        = "lele-worker-invoices" -> "lele-worker-reports" # forces replacement
  # docker_container.worker[2] will be destroyed
  # (because index [2] is out of range for count)
Plan: 2 to add, 0 to change, 3 to destroy.
```

You wanted to remove one container. Terraform will destroy three and create two, because `invoices` and `reports`
moved to new positions. With databases or servers instead of workers, this means downtime or data loss.

### Remove the first site

```bash
terraform plan -var 'sites={admin=8081}'
```

```text
  # docker_container.site["shop"] will be destroyed
  # (because key ["shop"] is not in for_each map)
Plan: 0 to add, 0 to change, 1 to destroy.
```

Exactly what you asked for. Adding a key is just as precise: `-var 'sites={shop=8080,admin=8081,blog=8082}'` plans
`docker_container.site["blog"] will be created` and nothing else.

Run `terraform destroy` when you are done.

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--count-and-for_each).

## Further reading

- [The `count` meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/count).
- [The `for_each` meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each).
