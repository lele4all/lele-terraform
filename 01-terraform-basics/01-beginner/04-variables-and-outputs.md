# Input variables and outputs

Turn a fixed configuration into a reusable one: let users choose names and ports through typed, validated variables,
and report useful values through outputs.

## Learning objectives

- Declare input variables with a type, a description, a default, and a validation rule.
- Set variables in four ways, and know which one wins.
- Declare outputs, and read them with `terraform output`.
- Keep secrets out of variable files in Git.

## Explanation

### Input variables

```hcl
variable "external_port" {
  type        = number
  description = "Port on your computer that forwards to the web server."
  default     = 8080

  validation {
    condition     = var.external_port >= 1024 && var.external_port <= 65535
    error_message = "external_port must be between 1024 and 65535, so no root privileges are needed."
  }
}
```

- `type` makes Terraform reject wrong values early: `string`, `number`, `bool`, and collections such as `list(string)`
  and `map(number)`.
- `description` documents the variable for whoever uses the configuration. Always write one.
- `default` makes the variable optional. Without it, Terraform asks for a value, or fails in automation.
- `validation` checks the value **before** anything is planned. Here it rejects ports below 1024.

You read a variable with `var.<name>`, for example `"http://localhost:${var.external_port}"`.

### Setting values, and which one wins

From lowest to highest priority:

| Source | Example |
| --- | --- |
| `default` in the declaration | `default = 8080` |
| Environment variable `TF_VAR_<name>` | `export TF_VAR_external_port=9090` |
| `terraform.tfvars` or `*.auto.tfvars` file, loaded automatically | `external_port = 8081` |
| `-var` or `-var-file` on the command line | `-var external_port=8082` |

The table surprises many people: a `terraform.tfvars` file **beats** an environment variable.

### Variable files and secrets

`terraform.tfvars` often holds environment-specific values, and sometimes passwords. This repository's `.gitignore`
ignores every `*.tfvars` file. Examples commit a `terraform.tfvars.example` with harmless values instead; you copy it to
`terraform.tfvars` and edit the copy.

A variable can be marked `sensitive = true`. Terraform then hides its value in plans and output, but it is **still
stored in plain text** in the state file. Hiding is not encrypting. You will see this again in level 02 and in
[`02-state`](../../02-state/README.md).

### Outputs

```hcl
output "url" {
  description = "Address of the web server."
  value       = "http://localhost:${var.external_port}"
}
```

Outputs print after every `apply`, and `terraform output` prints them again later. Other tools and scripts read them
with `terraform output -raw <name>` (one value, no quotes) or `terraform output -json`. In
[`03-modules`](../../03-modules/README.md), outputs are how one module passes values to another.

## Example

The configuration in [`examples/variables-and-outputs/`](examples/variables-and-outputs/) is the web server from the
previous lesson, split into the usual files:

| File | Contents |
| --- | --- |
| `versions.tf` | `terraform` block and `provider` block |
| `variables.tf` | `container_name`, `external_port`, `image_tag` |
| `main.tf` | The image and the container, using `var.` everywhere a value could change |
| `outputs.tf` | `url` and `container_id` |
| `terraform.tfvars.example` | Example values to copy |

Apply with the defaults (type `yes`):

```bash
cd 01-terraform-basics/01-beginner/examples/variables-and-outputs
terraform init
terraform apply
```

```text
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:

container_id = "b88d3ee78f96bc21d913060c0ec8ef7c11c0da4e6941e6d3eadddc4fa166a269"
url = "http://localhost:8080"
```

Use an output in a script:

```bash
curl -s -o /dev/null -w '%{http_code}\n' "$(terraform output -raw url)"
```

```text
200
```

### Change a value on the command line

```bash
terraform plan -var external_port=8081
```

```text
  # docker_container.web must be replaced
...
          ~ external = 8080 -> 8081 # forces replacement
...
Plan: 1 to add, 0 to change, 1 to destroy.

Changes to Outputs:
  ~ url          = "http://localhost:8080" -> "http://localhost:8081"
```

Docker cannot change a running container's ports, so the container must be replaced. The plan also shows how the
outputs would change.

### Use a variable file, and see which value wins

```bash
cp terraform.tfvars.example terraform.tfvars
TF_VAR_external_port=9090 terraform plan
```

```text
      ~ name                                        = "lele-web" -> "lele-web-dev" # forces replacement
...
          ~ external = 8080 -> 8081 # forces replacement
...
Plan: 1 to add, 0 to change, 1 to destroy.
```

The port is 8081 from `terraform.tfvars`, not 9090 from the environment variable.

### Validation

```bash
terraform plan -var external_port=80
```

```text
Planning failed. Terraform encountered an error while generating this plan.

Error: Invalid value for variable

  on variables.tf line 10:
  10: variable "external_port" {
    ├────────────────
    │ var.external_port is 80

external_port must be between 1024 and 65535, so no root privileges are
needed.

This was checked by the validation rule at variables.tf:15,3-13.
```

Clean up:

```bash
rm terraform.tfvars
terraform destroy
```

## Exercise

Do [exercise 4](exercises/README.md#exercise-4--input-variables-and-outputs).

## Further reading

- [Input variables](https://developer.hashicorp.com/terraform/language/values/variables), including the precedence rules.
- [Output values](https://developer.hashicorp.com/terraform/language/values/outputs).
