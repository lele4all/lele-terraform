# Data sources: read what already exists

Read information from outside your configuration, such as the digest of an image in a registry or a network that Docker
created, and use it in your resources.

## Learning objectives

- Explain the difference between a `resource` and a `data` block.
- Read a value from a data source with `data.<type>.<name>.<attribute>`.
- Pin an image by digest instead of by tag.
- Recognize the error when the object a data source reads does not exist.

## Explanation

A **resource** is something Terraform creates, changes, and destroys. A **data source** only **reads**: Terraform asks the
provider for the current value on every plan, and never changes or deletes the object.

```hcl
data "docker_network" "bridge" {
  name = "bridge"
}
```

You use it like a resource, with the `data.` prefix: `data.docker_network.bridge.ipam_config`.

Typical uses:

| Use | Example |
| --- | --- |
| Something another team or tool manages | A network, a DNS zone, a VPC created by a platform team |
| Something that changes outside your control | The image a tag points to now, the latest machine image in the cloud |
| Something only the provider knows | The ID of the current account, the list of availability zones |

Data sources are read during `plan`, before anything is created. If a value depends on a resource that does not exist
yet, Terraform reads the data source during `apply` instead.

### Tags and digests

A tag such as `1.30-alpine` is a **pointer** that the image publisher can move to a new build at any time. A **digest**
(`sha256:...`) names exactly one build and never changes. Pulling by digest makes every `apply` use the same bytes,
which matters for security and for reproducing a bug.

## Example

[`examples/data-sources/`](examples/data-sources/) reads the digest that the tag points to today, reads the default
Docker network, and pulls the image by digest:

```hcl
data "docker_registry_image" "web" {
  name = "nginxinc/nginx-unprivileged:1.30-alpine"
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged@${data.docker_registry_image.web.sha256_digest}"
  keep_locally = true
}
```

```bash
cd 01-terraform-basics/02-intermediate/examples/data-sources
terraform init
terraform plan
```

```text
data.docker_registry_image.web: Reading...
data.docker_network.bridge: Reading...
data.docker_network.bridge: Read complete after 0s [id=9de82070b2d35bde13d16f42472eeb81b0cf6ba37a10e333faa282c49628980e]
data.docker_registry_image.web: Read complete after 0s [id=sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03]
...
  # docker_image.web will be created
  + resource "docker_image" "web" {
...
      + name         = "nginxinc/nginx-unprivileged@sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03"
...
Plan: 1 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + bridge_subnets = [
      + "172.17.0.0/16",
    ]
  + image_digest   = "sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03"
```

Your digest and network ID will be different: the digest changes when the publisher rebuilds the image.

Apply, then list what Terraform tracks:

```bash
terraform apply
terraform state list
```

```text
data.docker_network.bridge
data.docker_registry_image.web
docker_image.web
```

Data sources are recorded in state too, but `terraform destroy` never deletes the `bridge` network: Terraform does not
own it.

### When the object does not exist

Change the network name to `lele-missing` and run `terraform plan`:

```text
Planning failed. Terraform encountered an error while generating this plan.

Error: Could not find docker network: Error response from daemon: network lele-missing not found

  with data.docker_network.bridge,
  on main.tf line 23, in data "docker_network" "bridge":
  23: data "docker_network" "bridge" {
```

A data source is a hard dependency: if what it reads is missing, nothing is planned. Change the name back and run
`terraform destroy`.

### A trade-off

Reading the digest from the registry on every plan means the plan **changes** when the publisher pushes a new build:
Terraform would then replace the image and every container that uses it. That is useful to pick up security fixes, but
surprising if you expected nothing to change. Many teams instead write the digest into the configuration and let a
tool such as Dependabot propose updates in pull requests.

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--data-sources).

## Further reading

- [Data sources](https://developer.hashicorp.com/terraform/language/data-sources), in the Terraform documentation.
- [`docker_registry_image` data source](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs/data-sources/registry_image).
