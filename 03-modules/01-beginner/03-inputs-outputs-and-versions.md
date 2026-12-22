# Inputs, outputs, and versions

Pass values into a module, use what it returns, and choose the right version constraint for modules and for providers.

## Learning objectives

- Tell required inputs from optional ones, and read the errors for a wrong input.
- Use one module's output in another resource or module.
- Choose between an exact version, `~>`, and `>=`.

## Explanation

### Inputs

A module's inputs are its `variable` blocks. One without a `default` is **required**. The caller sets them as arguments in the
`module` block:

```hcl
module "admin" {
  source = "./modules/web-server"

  name          = "lele-admin" # required
  external_port = 8081         # required
  memory_mib    = 64           # optional: the default is 128
}
```

A child module does **not** see the caller's variables, and `TF_VAR_` and `-var` only set variables of the **root** module.
Everything a child needs must be passed to it.

### Outputs

The caller reads an output as `module.<name>.<output>`. It works like any reference, so it also creates a dependency:

```hcl
output "urls" {
  description = "Address of each web server."
  value = {
    shop  = module.shop.url
    admin = module.admin.url
  }
}
```

Outputs of a child are **not** printed after `apply`. Only root outputs are, so the root module passes on what people need.

### Versions

| Constraint | Accepts | Use it for |
| --- | --- | --- |
| `"0.25.0"` | Only that version | Modules, in a root module |
| `"~> 4.7"` | 4.7 and later, below 5.0 | Providers, in a root module. The lock file fixes the exact version |
| `">= 4.7"` | 4.7 and anything later | Providers, in a child module that others reuse |

Why is the last one different? All modules in a configuration share **one** version of each provider. If a child says
`~> 4.7` and another says `~> 5.0`, no version fits both. A reusable module states the **minimum** it needs, and the root
module decides the rest.

Local modules (`./modules/...`) have no version: they change together with the code that calls them.

## Example

Use the configuration from lesson 1:

```bash
cd 03-modules/01-beginner/examples/calling-a-module
terraform init
```

Delete the line `name = "lele-admin"`, and validate:

```text
Error: Missing required argument

  on main.tf line 24, in module "admin":
  24: module "admin" {

The argument "name" is required, but no definition was found.
```

Put it back, set `external_port = 80`, and plan:

```text
Error: Invalid value for variable

  on main.tf line 28, in module "admin":
  28:   external_port = 80
    ├────────────────
    │ var.external_port is 80

external_port must be between 1024 and 65535.

This was checked by the validation rule at
modules/web-server/variables.tf:10,3-13.
```

The error shows both sides: the line in **your** code to fix, and the rule in the module that rejected it. This is why
validation matters more in a module than anywhere else: the person who sees the message did not write the module.

Undo your changes with `git checkout main.tf`.

### Which providers does each module need?

```bash
cd ../registry-module
terraform init
terraform providers
```

```text
Providers required by configuration:
.
├── provider[registry.terraform.io/kreuzwerker/docker] ~> 4.7
└── module.label
```

`module.label` needs no provider at all. In a real project, this tree tells you which module holds back a provider
upgrade.

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--inputs-outputs-and-versions).

## Further reading

- [Version constraints](https://developer.hashicorp.com/terraform/language/expressions/version-constraints).
- [Providers within modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers).
