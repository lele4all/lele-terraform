# Many similar resources from one block: count and for_each.
# Lesson: 01-terraform-basics/02-intermediate/03-count-and-for-each.md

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

variable "workers" {
  type        = list(string)
  description = "Names of background workers, created with count."
  default     = ["emails", "invoices", "reports"]
}

variable "sites" {
  type        = map(number)
  description = "Web sites to run, created with for_each: name => port on your computer."
  default = {
    shop  = 8080
    admin = 8081
  }
}

resource "docker_image" "alpine" {
  name         = "alpine:3.25"
  keep_locally = true
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

# count: Terraform tracks these by position: worker[0], worker[1], worker[2].
resource "docker_container" "worker" {
  count = length(var.workers)

  name    = "lele-worker-${var.workers[count.index]}"
  image   = docker_image.alpine.image_id
  command = ["sleep", "infinity"]
  user    = "10001"

  read_only = true
  capabilities {
    drop = ["ALL"]
  }
  memory      = 32
  memory_swap = 32
}

# for_each: Terraform tracks these by key: site["admin"], site["shop"].
resource "docker_container" "site" {
  for_each = var.sites

  name  = "lele-site-${each.key}"
  image = docker_image.web.image_id

  ports {
    internal = 8080
    external = each.value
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

output "worker_names" {
  description = "Names of the worker containers, in order."
  value       = docker_container.worker[*].name
}

output "site_urls" {
  description = "Address of each site, by name."
  value       = { for name, site in docker_container.site : name => "http://localhost:${site.ports[0].external}" }
}
