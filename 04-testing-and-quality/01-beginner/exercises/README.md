# Exercises — 01 Beginner

One exercise per lesson. Try each one before you open the solution. They continue in the folders from the lessons, in
`~/tf-exercises`.

## Exercise 1 — What does `validate` catch?

Lesson: [Format and validate](../01-format-and-validate.md)

For each mistake in `~/tf-exercises/lint/main.tf`, predict which command finds it first: `fmt`, `validate`, `plan`, or `apply`. Then
try the first four, and end with `terraform destroy`.

1. A closing `}` is missing.
2. The container has no `image` argument.
3. `name = var.contianer_name`
4. The container name is `lele web`, with a space.
5. Port 8080 is already used by another program.

<details>
<summary>Solution</summary>

| Mistake | Found by | Why |
| --- | --- | --- |
| 1. Missing `}` | `fmt` | It must parse the file, so it finds syntax errors |
| 2. No `image` | `validate` | The provider's schema says that it is required |
| 3. Typo in a variable | `validate` | `An input variable with the name "contianer_name" has not been declared`, with a suggestion |
| 4. A space in the name | `apply` | For Terraform, it is a valid string. Docker rejects it |
| 5. A used port | `apply` | Only Docker knows, and only when the container starts |

The last two are the reason for the rest of this topic: a validation in a variable catches 4 earlier, and tests against real
infrastructure catch 5.

</details>

## Exercise 2 — Zero findings

Lesson: [Linting with TFLint](../02-linting-with-tflint.md)

Fix `~/tf-exercises/lint/main.tf` until `terraform fmt -check`, `terraform validate`, and `tflint` are all happy. Do not delete the
variable `port`: find out what the author wanted.

<details>
<summary>Solution</summary>

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

variable "container_name" {
  type        = string
  description = "Name of the container."
  default     = "lele-web"
}

variable "port" {
  type        = number
  description = "Port on your computer that forwards to the web server."
  default     = 8080
}

resource "docker_image" "web" {
  name = "nginxinc/nginx-unprivileged:1.30-alpine"
}

resource "docker_container" "web" {
  name  = var.container_name
  image = docker_image.web.image_id

  ports {
    internal = 8080
    external = var.port
  }
}
```

The linter said "unused variable". The bug was "nobody can reach the web server". A finding is a hint, so ask what it means before you
delete the line.

</details>

## Exercise 3 — An upgrade on purpose

Lesson: [Lock files](../03-lock-files.md)

In `~/tf-exercises/lock`:

1. Set the constraint to `~> 2.8.0`, run `terraform init -upgrade`, and save a copy of the lock file.
2. Upgrade to 2.9.1 as you would in a pull request. Which files change?
3. A colleague suggests adding `.terraform.lock.hcl` to `.gitignore`, "because it causes merge conflicts". What do you answer?

<details>
<summary>Solution</summary>

1. The lock file says `version = "2.8.0"`.
2. Change the constraint to `~> 2.9.0`, and run `terraform init -upgrade`. Two files change: `main.tf`, with the constraint, and
   `.terraform.lock.hcl`, with the version, the constraint, and all checksums. In a real pull request, you also read the provider's
   changelog, and attach a plan that shows no unexpected change.
3. Without it, two people on the same commit can run different providers, nobody notices an upgrade in review, and a changed package
   is not detected. For a conflict, take either side and run `terraform init` again: Terraform repairs the file.

</details>

Clean up: `rm -r ~/tf-exercises/lint ~/tf-exercises/lock`.
