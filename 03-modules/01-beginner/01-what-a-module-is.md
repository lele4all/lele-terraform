# What a module is

Discover that you have been writing modules all along, and call one configuration from another.

## Learning objectives

- Tell a root module from a child module.
- Call a local module twice with different inputs.
- Read the address of a resource inside a module.

## Explanation

A **module** is a folder with `.tf` files. That is all. Every configuration you have written so far is a module.

- The **root module** is the folder where you run `terraform`.
- A **child module** is a folder that another module calls with a `module` block.

```hcl
module "shop" {
  source = "./modules/web-server"

  name          = "lele-shop"
  external_port = 8080
}
```

A module is like a function in a programming language:

| Function | Module |
| --- | --- |
| Parameters | Input variables |
| Body | Resources |
| Return value | Outputs |
| Call | `module` block |
| Local variables, hidden from the caller | Resources and locals, hidden from the caller |

Modules let you write something once, such as a web server with all its security settings, and use it many times. If the
settings improve, every caller gets them.

## Example

[`examples/calling-a-module/`](examples/calling-a-module/) has a root module and one child module:

```text
calling-a-module/
├── main.tf                  root module: two module blocks
└── modules/web-server/      child module
    ├── versions.tf          providers it needs
    ├── variables.tf         inputs
    ├── main.tf              resources
    └── outputs.tf           outputs
```

The root module calls `web-server` twice, as `shop` and as `admin`:

```bash
cd 03-modules/01-beginner/examples/calling-a-module
terraform init
```

```text
Initializing modules...
- shop in modules/web-server
- admin in modules/web-server
```

`init` now does one more thing: it finds the modules. **Run `terraform init` again whenever you add a module or change its
source.** Then apply:

```bash
terraform apply
terraform state list
```

```text
Apply complete! Resources: 4 added, 0 changed, 0 destroyed.

Outputs:

urls = {
  "admin" = "http://localhost:8081"
  "shop" = "http://localhost:8080"
}
module.admin.docker_container.this
module.admin.docker_image.this
module.shop.docker_container.this
module.shop.docker_image.this
```

Two module blocks, four resources. The address starts with `module.<name>`, so the two containers never clash in
state. Inside the module, a single main resource is often called `this`, because the module's name already says what it is.

Commands accept these addresses too:

```bash
terraform state show module.shop.docker_container.this
```

### What the caller cannot see

The caller sees only the module's outputs. Try to read a resource inside it, by adding this to `main.tf`:

```hcl
output "x" {
  value = module.shop.docker_container.this.id
}
```

```text
Error: Unsupported attribute
...
    │ module.shop is object with 2 attributes

This object does not have an attribute named "docker_container".
```

The two attributes are the module's two outputs, `url` and `container_id`. This is a feature: the author can change
everything inside the module without breaking callers, as long as inputs and outputs stay the same.

Remove the output, and run `terraform destroy`.

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--what-a-module-is).

## Further reading

- [Modules overview](https://developer.hashicorp.com/terraform/language/modules).
