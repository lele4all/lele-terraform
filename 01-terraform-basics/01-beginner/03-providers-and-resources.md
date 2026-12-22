# Providers and resources: a web server in Docker

Manage real infrastructure for the first time: an image and a running nginx container, created, checked, repaired,
and removed by Terraform through the Docker provider.

## Learning objectives

- Explain what a provider is, where it comes from, and how to configure it.
- Find a resource's arguments and attributes in the Terraform Registry documentation.
- Connect resources with references, and explain how references set the order of work.
- Check what Terraform created with both `terraform state show` and the Docker CLI.

## Explanation

### Providers

Terraform itself knows nothing about Docker, AWS, or files. A **provider** is a separate program that translates
Terraform resources into API calls for one system. `terraform init` downloads the providers listed in
`required_providers` from the [Terraform Registry](https://registry.terraform.io/).

| Provider | Publisher | What it manages |
| --- | --- | --- |
| `hashicorp/local` | HashiCorp | Files on your disk |
| `kreuzwerker/docker` | Community, maintained by kreuzwerker | Images, containers, networks, and volumes of a Docker Engine |

Registry pages show who publishes a provider. Official and partner providers are reviewed by HashiCorp; community
providers are not, so check that a community provider is actively maintained before you depend on it.

A `provider` block configures the provider. With no arguments, the Docker provider uses your local Docker Engine
through its default socket, exactly as the `docker` command does:

```hcl
provider "docker" {}
```

### Arguments and attributes

Each resource type has a documentation page in the registry. It lists:

- **Arguments:** what you set, such as `name` or `ports`. Some are required.
- **Attributes:** what the resource reports after it exists, such as `id`, or `image_id` for an image.

### References

`docker_image.web.image_id` is a **reference**: the `image_id` attribute of the resource `docker_image.web`.
References connect resources, and they tell Terraform the order of work: the image must exist before the container
that uses its ID. You learn more about this in [level 02](../02-intermediate/04-dependencies.md).

## Example

The configuration is in [`examples/docker-web/main.tf`](examples/docker-web/main.tf):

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

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "lele-web"
  image = docker_image.web.image_id

  ports {
    internal = 8080
    external = 8080
  }

  read_only = true
  tmpfs = {
    "/tmp" = "rw,noexec,nosuid,size=16m"
  }
  capabilities {
    drop = ["ALL"]
  }
  memory      = 128
  memory_swap = 128
}
```

- `ports` and `capabilities` are **nested blocks**: groups of arguments inside a resource.
- `tmpfs` is a **map**: keys and values in `{ }`.
- The container is hardened as in `lele-docker`: a non-root image, a read-only root file system with a small writable
  `/tmp`, no Linux capabilities, and a memory limit with no swap.
- `keep_locally = true` leaves the image in your local cache when Terraform destroys the resource, so the next
  lesson does not download it again.

Initialize and list the providers the configuration needs:

```bash
cd 01-terraform-basics/01-beginner/examples/docker-web
terraform init
terraform providers
```

```text
Providers required by configuration:
.
└── provider[registry.terraform.io/kreuzwerker/docker] ~> 4.7
```

Apply, and type `yes`:

```bash
terraform apply
```

```text
Plan: 2 to add, 0 to change, 0 to destroy.
...
docker_image.web: Creating...
docker_image.web: Creation complete after 0s [id=sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03nginxinc/nginx-unprivileged:1.30-alpine]
docker_container.web: Creating...
docker_container.web: Creation complete after 0s [id=a423de33286509e3eeef17123398149d13628ed768ec2937f1aa12c75c66edd4]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

The image was created first, because the container refers to it. Open `http://localhost:8080` in your browser, or:

```bash
curl -s localhost:8080 | grep title
docker ps --filter name=lele-web --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}\t{{.Status}}'
docker exec lele-web id
```

```text
<title>Welcome to nginx!</title>
NAMES      IMAGE          PORTS                    STATUS
lele-web   f5116ed4606f   0.0.0.0:8080->8080/tcp   Up 1 second
uid=101(nginx) gid=101(nginx) groups=101(nginx)
```

Docker sees an ordinary container. Terraform sees it too, with every attribute it recorded:

```bash
terraform state show docker_container.web
```

```text
# docker_container.web:
resource "docker_container" "web" {
    ...
    id                                          = "a423de33286509e3eeef17123398149d13628ed768ec2937f1aa12c75c66edd4"
    image                                       = "sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03"
    memory                                      = 128
    name                                        = "lele-web"
    read_only                                   = true
    user                                        = "101"
    ...
}
```

`user = "101"` came from the image, not from your configuration: attributes include values the system chose.

### Terraform repairs what you remove

Delete the container behind Terraform's back, then plan:

```bash
docker rm -f lele-web
terraform plan
```

```text
docker_image.web: Refreshing state... [id=sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03nginxinc/nginx-unprivileged:1.30-alpine]
docker_container.web: Refreshing state... [id=a423de33286509e3eeef17123398149d13628ed768ec2937f1aa12c75c66edd4]
...
  # docker_container.web will be created
...
Plan: 1 to add, 0 to change, 0 to destroy.
```

Only the missing container is planned; the image is untouched. Run `terraform apply` to bring it back, then clean up:

```bash
terraform destroy
```

```text
docker_container.web: Destroying... [id=f89fc40ea0a9e6d33de659ee6130fb4d1330cbe804b88dfc29f59d646b56261c]
docker_container.web: Destruction complete after 0s
docker_image.web: Destroying... [id=sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03nginxinc/nginx-unprivileged:1.30-alpine]
docker_image.web: Destruction complete after 0s

Destroy complete! Resources: 2 destroyed.
```

The container is destroyed **before** the image: Terraform deletes in the reverse order of creation. The image stays
in your local cache because of `keep_locally`.

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--providers-and-resources).

## Further reading

- [Docker provider documentation](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs), in the Terraform Registry.
- [Providers](https://developer.hashicorp.com/terraform/language/providers), in the Terraform language documentation.
