# Exercises — 01 Beginner

One exercise per lesson. Work in a copy of an example outside the repository. Try each exercise before you open the
solution.

## Exercise 1 — What a module is

Lesson: [What a module is](../01-what-a-module-is.md)

Use a copy of [`calling-a-module/`](../examples/calling-a-module/).

1. Add a third web server, `blog`, on port 8082. Which command do you need before `plan`?
2. How many resources does the plan add, and what are their addresses?
3. Replace the three `module` blocks with one that uses `for_each`.

<details>
<summary>Solution</summary>

1. `terraform init`, because there is a new `module` block, even though its source is already in use.
2. Two: `module.blog.docker_container.this` and `module.blog.docker_image.this`.
3. A module accepts `for_each`, like a resource:

   ```hcl
   module "web" {
     source   = "./modules/web-server"
     for_each = { shop = 8080, admin = 8081, blog = 8082 }

     name          = "lele-${each.key}"
     external_port = each.value
   }

   output "urls" {
     description = "Address of each web server."
     value       = { for name, web in module.web : name => web.url }
   }
   ```

   The addresses become `module.web["shop"].docker_container.this`, and so on. If the old version was already applied, use
   `moved` blocks such as `from = module.shop` and `to = module.web["shop"]`, or the containers will be recreated.

Destroy everything when you are done.

</details>

## Exercise 2 — Using a registry module

Lesson: [Using a registry module](../02-using-a-registry-module.md)

1. Open the page of [`cloudposse/label/null`](https://registry.terraform.io/modules/cloudposse/label/null/latest) in the registry.
   Which input changes the character between the parts of the name?
2. Use it to get the name `lele_dev_shop`.
3. A teammate wants a public module that creates a single Docker network, with 40 inputs. What do you ask them?

<details>
<summary>Solution</summary>

1. `delimiter`. Its default is `-`.
2. Add `delimiter = "_"` to the `module` block. The output `name` becomes `lele_dev_shop`, and the network must be replaced,
   because its name changes.
3. What does it do that `resource "docker_network"` does not? One resource needs no module: the wrapper adds a dependency to
   review and upgrade, and 40 inputs to learn, and hides something simple.

</details>

## Exercise 3 — Inputs, outputs, and versions

Lesson: [Inputs, outputs, and versions](../03-inputs-outputs-and-versions.md)

Use a copy of [`calling-a-module/`](../examples/calling-a-module/).

1. Run `terraform plan -var memory_mib=256`. Why does it fail?
2. Make the memory of the `admin` server configurable from the command line.
3. One child module requires the Docker provider `~> 3.0`, and the root requires `~> 4.7`. What happens on `init`, and who should
   change?

<details>
<summary>Solution</summary>

1. `memory_mib` is a variable of the child module. `-var` sets variables of the root module, which has none with that name.
2. Declare a variable in the root module, and pass it on:

   ```hcl
   variable "admin_memory_mib" {
     type        = number
     description = "Memory limit of the admin server in MiB."
     default     = 64
   }

   module "admin" {
     source = "./modules/web-server"

     name          = "lele-admin"
     external_port = 8081
     memory_mib    = var.admin_memory_mib
   }
   ```

   Then `terraform plan -var admin_memory_mib=256` works.
3. `init` fails: no version satisfies both constraints, and a configuration uses only one version of each provider. The module
   should change. A reusable module states a minimum, `>= 3.0`, after its author has tested it with version 4.

</details>
