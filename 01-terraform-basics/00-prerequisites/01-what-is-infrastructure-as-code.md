# What Infrastructure as Code is

Before you install anything, understand the problem Terraform solves and the words you will meet in every lesson
and interview.

## Learning objectives

- Explain what Infrastructure as Code (IaC) is and the problems it solves.
- Tell declarative from imperative tools, with an example of each.
- Place Terraform next to tools you may already know: Docker Compose, Kubernetes manifests, and Ansible.

## Explanation

### The problem

Imagine the LeLe Shop runs on a few servers, a database, and a network. Someone created them by hand, clicking through
a web console a year ago. Now you need a second, identical copy for testing. Questions appear at once:

- **What exactly exists?** Nobody wrote it all down, and the person who clicked has left.
- **Can you repeat it?** Every manual step is a chance to forget a setting or make a typo.
- **Who changed what, and when?** A firewall rule changed last week and nobody knows why.
- **Can someone review a change before it happens?** Not if the change is a click.

### The idea

**Infrastructure as Code** means you describe infrastructure in text files and let a tool create and change it for you.
The files live in Git, so you get what you already have for application code:

| Practice | What it gives you |
| --- | --- |
| Version control | History of every change, and the reason in the commit message |
| Code review | A teammate reads the change in a pull request before it reaches real systems |
| Repeatability | The same files create the same infrastructure, today or in a year, once or ten times |
| Automation | A pipeline can check and apply changes, instead of a person following a checklist |

### Declarative and imperative

An **imperative** tool runs the steps you list: *create a network, then create a container on it*. If you run the
same script twice, you may get two networks, or an error.

A **declarative** tool takes the **end state** you want: *there is one network and one container on it*. The tool
compares that with what exists and does only what is missing. Running it twice changes nothing the second time.
This property is called **idempotency**.

Terraform is declarative. You write the desired state in files; Terraform works out the steps.

### Where Terraform fits

| Tool | Describes | Typical use |
| --- | --- | --- |
| Docker Compose | Containers on one Docker host | Local development stacks, as in `lele-docker` |
| Kubernetes manifests | Workloads inside one cluster | Applications on Kubernetes, as in `lele-kubernetes` |
| Ansible | Steps to configure existing machines | Installing packages and files on servers |
| **Terraform** | **Any API that has a provider**: clouds, DNS, Docker, Kubernetes, GitHub, and more | Creating and changing infrastructure across many systems |

Terraform talks to each system through a **provider**, a plugin that knows that system's API. That is why one tool can
manage a cloud network, a DNS record, and a Docker container in the same configuration. In this repository you start with
providers that need only your computer: your file system and your Docker Engine.

### The words you will use

| Term | Meaning |
| --- | --- |
| Configuration | The `.tf` files in one folder, describing the desired state |
| Provider | Plugin that talks to one system's API |
| Resource | One thing Terraform creates and manages, such as a container |
| Plan | The list of changes Terraform would make to reach the desired state |
| Apply | Making those changes |
| State | Terraform's record of what it created, so it can change or delete it later |

### Terraform and OpenTofu

Terraform is made by HashiCorp, now part of IBM. In 2023 its license changed to the Business Source License, and the
community created **OpenTofu**, an open-source fork. The lessons use the `terraform` command, and every example is also
tested with `tofu` ([ADR-0002](../../docs/adr/0002-terraform-cli-with-opentofu-compatibility.md)). You learn the details in
[level 01](../01-beginner/05-terraform-and-opentofu.md).

## Example

The same goal, written both ways. Do not run these yet: they only show the difference.

Imperative, with the Docker CLI:

```bash
docker network create lele-shop
docker run -d --name lele-web --network lele-shop nginxinc/nginx-unprivileged:1.30-alpine
```

Run it twice and the second `docker network create` fails, because the network already exists.

Declarative, with Terraform:

```hcl
resource "docker_network" "shop" {
  name = "lele-shop"
}

resource "docker_container" "web" {
  name  = "lele-web"
  image = "nginxinc/nginx-unprivileged:1.30-alpine"

  networks_advanced {
    name = docker_network.shop.name
  }
}
```

Run `terraform apply` twice and the second run reports `No changes`. Delete the container by hand and the next run
creates it again, and only it.

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--what-infrastructure-as-code-is).

## Further reading

- [What is Infrastructure as Code with Terraform?](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/infrastructure-as-code), from HashiCorp.
- [OpenTofu documentation](https://opentofu.org/docs/), introduction.
