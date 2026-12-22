# Expressions, functions, and templates

Compute values instead of repeating them: name things consistently, choose sizes by environment, transform lists,
and render a file from a template.

## Learning objectives

- Use `locals` to name a value once and use it in many places.
- Write conditional expressions and `for` expressions, with filters.
- Use built-in functions, and test any expression in `terraform console`.
- Render a file with `templatefile`, including a loop.

## Explanation

### Locals

```hcl
locals {
  name   = "lele-shop-${var.environment}"
  is_dev = var.environment == "dev"
}
```

A local is a named expression inside the configuration. Unlike a variable, it cannot be set from outside. Use locals
to avoid repeating the same expression, and to give a complicated expression a clear name.

### Conditional expressions

`condition ? value_if_true : value_if_false`

```hcl
memory_mib = local.is_dev ? 128 : 256
```

Both values must have the same type.

### `for` expressions

A `for` expression builds a new list or map from another collection:

| Expression | Result |
| --- | --- |
| `[for p in var.products : title(p)]` | A list with every name capitalized |
| `[for p in var.products : p if length(p) > 6]` | A list with only the long names |
| `{ for p in var.products : p => length(p) }` | A map from each name to its length |

Square brackets produce a list; curly braces produce a map, with `=>` between key and value.

### Functions

Terraform has about 100 built-in functions: strings (`upper`, `format`, `join`), collections (`length`, `contains`,
`merge`), files (`file`, `templatefile`, `abspath`), encoding (`jsonencode`, `yamlencode`), and more. You cannot write
your own functions in plain Terraform; some providers offer extra ones.

### `templatefile`

`templatefile(path, variables)` reads a file and fills it in. Inside the template, `${...}` inserts a value and
`%{ for ... }` / `%{ endfor }` repeats a block. The `~` strips the newline next to the directive.

```text
%{ for product in products ~}
    <li>${product}</li>
%{ endfor ~}
```

Name template files with `.tftpl` so editors and reviewers know they are templates.

## Example

[`examples/expressions/`](examples/expressions/) builds a shop page from two variables, writes it with `local_file`,
and serves it from nginx with a read-only bind mount.

### Try expressions in the console

`terraform console` evaluates any expression against the configuration, without changing anything:

```bash
cd 01-terraform-basics/02-intermediate/examples/expressions
terraform init
terraform console
```

```text
> local.name
"lele-shop-dev"
> local.memory_mib
128
> local.product_titles
[
  "Notebook",
  "Pencil",
  "Backpack",
]
> [for p in var.products : p if length(p) > 6]
[
  "notebook",
  "backpack",
]
> { for p in var.products : p => length(p) }
{
  "backpack" = 8
  "notebook" = 8
  "pencil" = 6
}
> format("%s-%03d", "order", 7)
"order-007"
```

Type `exit` to leave. Notice that the map comes back sorted by key: maps have no order of their own.

Variables work in the console too: `echo 'local.memory_mib' | terraform console -var environment=prod` prints `256`.

### Apply

```bash
terraform apply
cat site/index.html
```

```html
<!DOCTYPE html>
<html lang="en">
<head><title>LELE-SHOP-DEV</title></head>
<body>
  <h1>LELE-SHOP-DEV</h1>
  <ul>
    <li>Notebook</li>
    <li>Pencil</li>
    <li>Backpack</li>
  </ul>
  <p>3 products</p>
</body>
</html>
```

Open `http://localhost:8080` to see the page.

### Change the environment

```bash
terraform plan -var environment=prod
```

```text
  # docker_container.web must be replaced
...
      ~ memory                                      = 128 -> 256
      ~ memory_swap                                 = 128 -> 256
      ~ name                                        = "lele-shop-dev" -> "lele-shop-prod" # forces replacement
...
  # local_file.page must be replaced
...
Plan: 2 to add, 0 to change, 2 to destroy.
```

One variable changed the name, the memory, and the page title. The validation rule uses a function too:

```bash
terraform plan -var environment=test
```

```text
Error: Invalid value for variable

  on main.tf line 21:
  21: variable "environment" {
    ├────────────────
    │ var.environment is "test"

environment must be "dev" or "prod".

This was checked by the validation rule at main.tf:26,3-13.
```

Run `terraform destroy` when you are done. The generated `site/` folder is ignored by Git.

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--expressions-functions-and-templates).

## Further reading

- [Expressions](https://developer.hashicorp.com/terraform/language/expressions), in the Terraform documentation.
- [Built-in functions](https://developer.hashicorp.com/terraform/language/functions), with one page per function.
