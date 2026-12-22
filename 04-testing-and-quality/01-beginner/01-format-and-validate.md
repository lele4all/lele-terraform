# Format and validate

The two checks that come with Terraform. They take a second, need no credentials, and belong in every pull request.

## Learning objectives

- Use `terraform fmt` on your computer, and `terraform fmt -check` in CI.
- Explain what `terraform validate` proves, and what it does not.

## Explanation

| Command | Question it answers | Needs `init` | Contacts Docker or a cloud |
| --- | --- | --- | --- |
| `terraform fmt` | Does the code follow the standard layout? | No | No |
| `terraform validate` | Is the code consistent: syntax, names, types, required arguments? | Yes, for the provider schemas | No |
| `terraform plan` | What would change? | Yes | Yes |

**Formatting** is not about beauty. With one layout, a diff shows only real changes, and nobody discusses spaces in a review.
There is nothing to configure, on purpose.

**Validation** reads the code and the provider's schema. It does not know the values of your variables, what exists already, or
whether a port is free. *Valid* means "Terraform understands it", not "it works".

## Example

Create an untidy configuration outside the repository:

```bash
mkdir -p ~/tf-exercises/lint
cd ~/tf-exercises/lint
```

`main.tf`:

```hcl
terraform {
    required_providers {
        docker = {
            source = "kreuzwerker/docker"
        }
    }
}

variable "container_name" {
    default = "lele-web"
}

variable "port" {
    type = number
    default = 8080
}

resource "docker_image" "web" {
    name = "nginxinc/nginx-unprivileged:1.30-alpine"
}

resource "docker_container" "web" {
    name = "${var.container_name}"
    image = docker_image.web.image_id
}
```

### Format

`-check` changes nothing, and `-diff` shows what would change:

```bash
terraform fmt -check -diff
echo "exit code: $?"
```

```text
main.tf
--- old/main.tf
+++ new/main.tf
...
 resource "docker_container" "web" {
-    name = "${var.container_name}"
-    image = docker_image.web.image_id
+  name  = var.container_name
+  image = docker_image.web.image_id
 }
exit code: 3
```

Any exit code other than `0` fails a CI job. That is how this repository's `Check formatting` job works, with `-recursive` for all
folders.

`fmt` fixes the indentation, aligns the `=` signs, and here also removes a `"${...}"` that was not needed. Do **not** run it without
`-check` yet: the next lesson uses the untidy file.

### Validate

```bash
terraform init
terraform validate
```

```text
Success! The configuration is valid.
```

Now make two mistakes, one at a time. First, write `docker_image.web.imageid` in the last resource:

```text
Error: Unsupported attribute

  on main.tf line 24, in resource "docker_container" "web":
  24:     image = docker_image.web.imageid

This object has no argument, nested block, or exported attribute named
"imageid". Did you mean "image_id"?
```

Undo it, and set the default of `port` to `"abc"`:

```text
Error: Invalid default value for variable

  on main.tf line 15, in variable "port":
  15:     default = "abc"

This default value is not compatible with the variable's type constraint: a
number is required.
```

Undo this too. Both were found without Docker, and before anybody waited for a plan.

### In CI

A CI job has no access to your state, and does not need it. `-backend=false` skips the backend:

```bash
terraform init -backend=false
terraform validate
```

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--what-does-validate-catch).

## Further reading

- [`terraform fmt`](https://developer.hashicorp.com/terraform/cli/commands/fmt) and
  [`terraform validate`](https://developer.hashicorp.com/terraform/cli/commands/validate).
- [Style guide](https://developer.hashicorp.com/terraform/language/style).
