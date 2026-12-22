# The same infrastructure after the refactoring: only the code and the addresses in state changed.
# Lesson: 02-state/02-intermediate/03-refactoring-with-moved-and-removed.md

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

locals {
  sites = {
    shop  = 8080
    admin = 8081
  }
}

resource "docker_network" "sites" {
  name = "lele-sites"
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "site" {
  for_each = local.sites

  name  = "lele-site-${each.key}"
  image = docker_image.web.image_id

  networks_advanced {
    name = docker_network.sites.name
  }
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

# A new name for the same object.
moved {
  from = docker_network.this
  to   = docker_network.sites
}

# From positions (count) to keys (for_each).
moved {
  from = docker_container.site[0]
  to   = docker_container.site["shop"]
}

moved {
  from = docker_container.site[1]
  to   = docker_container.site["admin"]
}

# Stop managing the volume, but leave it, and its data, in Docker.
removed {
  from = docker_volume.reports

  lifecycle {
    destroy = false
  }
}
