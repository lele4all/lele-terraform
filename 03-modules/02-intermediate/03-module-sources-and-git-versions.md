# Module sources and versions with Git

Give a module its own repository and version, so that a change reaches each user only when they choose it.

## Learning objectives

- Choose between a local path, a Git source, and a registry.
- Pin a Git module to a tag, and explain the risk of a branch.
- Release a breaking change with semantic versioning, and upgrade a caller.

## Explanation

| Source | Example | Version |
| --- | --- | --- |
| Local path | `../modules/web` | None: changes with the caller's code |
| Git over HTTPS | `git::https://github.com/acme/terraform-docker-web.git?ref=v1.0.0` | The `ref`: a tag, branch, or commit |
| Folder inside a Git repository | `git::https://github.com/acme/modules.git//web?ref=v1.0.0` | The same. Note the `//` |
| Registry | `cloudposse/label/null` | The `version` argument |

A local path is right while the module and its callers live in one repository. With several repositories, it no longer works, and a
change to a shared module would hit everyone at once. Versions solve this.

### Semantic versions

| You change | Version | Example |
| --- | --- | --- |
| A fix, with the same inputs and outputs | Patch: 1.0.**1** | Correct a description |
| Something new and optional | Minor: 1.**1**.0 | New input **with** a default |
| Something that breaks a caller | Major: **2**.0.0 | Rename or remove an input or output; a new required input |

There is one more kind of breaking change: one that makes Terraform **replace** the caller's resources, even if inputs are the same.
If you rename a resource inside a module, ship a `moved` block with it.

## Example

You will play both roles on your own computer: the module's author and its user. A Git repository in a local folder works the same
way as one on GitHub.

### The author publishes v1.0.0

Run this from the root of your clone of this repository:

```bash
mkdir -p ~/tf-exercises/git/terraform-docker-web
cp 03-modules/02-intermediate/examples/modules/web/* ~/tf-exercises/git/terraform-docker-web/
cd ~/tf-exercises/git/terraform-docker-web
git init -b main
git add .
git commit -m "feat: web module"
git tag v1.0.0
```

### The user calls it

```bash
mkdir ~/tf-exercises/git/app
cd ~/tf-exercises/git/app
```

Create `main.tf`. Replace `/home/you` with your home folder: a source cannot contain `~` or a variable.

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

provider "docker" {}

module "web" {
  source = "git::file:///home/you/tf-exercises/git/terraform-docker-web?ref=v1.0.0"

  name          = "lele-web"
  external_port = 8080
  network_name  = "bridge"
}
```

```bash
terraform init
terraform validate
```

```text
Initializing modules...
Downloading git::file:///home/you/tf-exercises/git/terraform-docker-web?ref=v1.0.0 for web...
- web in .terraform/modules/web
...
Success! The configuration is valid.
```

### The author releases a breaking change

The author decides that `host_port` is a clearer name than `external_port`. That breaks every caller, so it is a major version:

```bash
cd ../terraform-docker-web
sed -i 's/"external_port"/"host_port"/; s/external_port must/host_port must/; s/var\.external_port/var.host_port/g' *.tf
git commit -am "feat!: rename external_port to host_port"
git tag v2.0.0
git log --oneline --decorate
```

```text
70ea619 (HEAD -> main, tag: v2.0.0) feat!: rename external_port to host_port
7beb5e6 (tag: v1.0.0) feat: web module
```

A real release would also update the module's README and a changelog.

**Nothing changes for the user.** Their `ref` still says `v1.0.0`. That is the whole point.

### The user upgrades, when ready

Change the `ref` to `v2.0.0`, and plan:

```text
Error: Module source has changed
...
The source address was changed since this module was installed. Run
"terraform init" to install all modules required by this configuration.
```

After `terraform init`, the new version tells the user what to fix:

```text
Error: Unsupported argument

  on main.tf line 18, in module "web":
  18:   external_port = 8080

An argument named "external_port" is not expected here.
```

Rename the argument to `host_port`, and run `terraform init` and `terraform validate` again. In a team, this is one small pull
request per caller, each with its own plan to review.

### What should `ref` be?

| `ref` | Behavior |
| --- | --- |
| Missing, or a branch such as `main` | Different code on every fresh `init`. Never in production |
| A tag, `v1.0.0` | Clear, and stable as long as nobody moves the tag |
| A commit SHA | Cannot be moved. The strictest choice for code you do not control |

A tag is a label, and its owner can move it: the next fresh `init` would download other code under the same name. For your own
modules, protect the tags in the repository settings. For somebody else's, a SHA is safer.

Clean up: `rm -rf ~/tf-exercises/git`.

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--module-versions).

## Further reading

- [Module sources](https://developer.hashicorp.com/terraform/language/modules/configuration).
- [Semantic Versioning](https://semver.org/).
