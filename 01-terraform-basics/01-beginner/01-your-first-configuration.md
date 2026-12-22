# Your first configuration

Write a Terraform configuration that creates one file on your disk. A file is the simplest resource there is, so you
can focus on the language and the workflow instead of on infrastructure.

## Learning objectives

- Read the structure of a configuration: blocks, labels, and arguments.
- Declare the Terraform version and the providers a configuration needs.
- Create, inspect, and delete a resource with Terraform.

## Explanation

Terraform files end in `.tf` and are written in **HCL**, the HashiCorp Configuration Language. HCL is made of
**blocks**:

```hcl
resource "local_file" "greeting" {   # block type, then two labels
  filename = "hello.txt"             # an argument: name = value
}
```

- The **block type** says what the block is: `terraform`, `provider`, `resource`, `variable`, `output`, and a few more.
- **Labels** name the block. A resource has two: the **resource type** (`local_file`, defined by a provider) and a
  **local name** (`greeting`, chosen by you). Together they form the address `local_file.greeting`.
- **Arguments** set values. Each resource type documents which arguments it accepts.

Terraform reads **every `.tf` file in the folder** as one configuration. File names do not matter to Terraform; they
only help people. Small examples use one `main.tf`; larger ones split it into `versions.tf`, `variables.tf`,
`main.tf`, and `outputs.tf`.

Every configuration in this repository starts with a `terraform` block:

```hcl
terraform {
  required_version = ">= 1.10"          # which Terraform versions may run this code

  required_providers {
    local = {
      source  = "hashicorp/local"       # registry address: namespace/name
      version = "~> 2.9"                # 2.9 or newer, but below 3.0
    }
  }
}
```

The `~>` operator allows only the rightmost version number to grow. `~> 2.9` accepts 2.9.1 and 2.12, but not 3.0,
where breaking changes are allowed.

## Example

The configuration is in [`examples/first-configuration/main.tf`](examples/first-configuration/main.tf):

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}

resource "local_file" "greeting" {
  filename        = "${path.module}/hello.txt"
  content         = "Hello from Terraform. Let's Learn!\n"
  file_permission = "0644"
}
```

`path.module` is the folder of the configuration, so the file is created next to `main.tf`. The `"${...}"` syntax
inserts a value into a string; you will use it everywhere.

Go to the folder and run the commands. The next lesson explains each one in detail; for now, see the whole cycle once.

```bash
cd 01-terraform-basics/01-beginner/examples/first-configuration
terraform init
```

```text
Initializing the backend...

Initializing provider plugins...
- Finding hashicorp/local versions matching "~> 2.9"...
- Installing hashicorp/local v2.9.1...
- Installed hashicorp/local v2.9.1 (signed by HashiCorp)

Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!
```

The repository already contains `.terraform.lock.hcl`, so on your computer the third line says
`- Reusing version 2.9.1 of hashicorp/local from the dependency lock file` instead.

```bash
terraform apply
```

Terraform shows what it will do and asks for confirmation. Type `yes`:

```text
Terraform will perform the following actions:

  # local_file.greeting will be created
  + resource "local_file" "greeting" {
      + content              = <<-EOT
            Hello from Terraform. Let's Learn!
        EOT
      ...
      + file_permission      = "0644"
      + filename             = "./hello.txt"
      + id                   = (known after apply)
    }

Plan: 1 to add, 0 to change, 0 to destroy.

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

local_file.greeting: Creating...
local_file.greeting: Creation complete after 0s [id=234f6d074a527a7a930cb9af3a41f348bd157a22]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

`...` marks lines removed from the output to keep the lesson short. Check the result, then look at what Terraform
remembers about it:

```bash
cat hello.txt
terraform state list
```

```text
Hello from Terraform. Let's Learn!
local_file.greeting
```

Now delete everything Terraform created. Type `yes` when asked:

```bash
terraform destroy
```

```text
Plan: 0 to add, 0 to change, 1 to destroy.
...
local_file.greeting: Destroying... [id=234f6d074a527a7a930cb9af3a41f348bd157a22]
local_file.greeting: Destruction complete after 0s

Destroy complete! Resources: 1 destroyed.
```

`hello.txt` is gone. Two new files stay in the folder: `terraform.tfstate` and `terraform.tfstate.backup`.
They are Terraform's **state**, its memory of what it manages. The repository's `.gitignore` keeps them out of Git;
you learn why in [`02-state`](../../02-state/README.md).

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--your-first-configuration).

## Further reading

- [Terraform language overview](https://developer.hashicorp.com/terraform/language), the official documentation.
- [`local_file` resource](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file), in the Terraform Registry.
