# The starting point: a vague name, sites tracked by position, and a volume another team will take over.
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
  sites = ["shop", "admin"]
}

resource "docker_network" "this" {
  name = "lele-sites"
}

resource "docker_volume" "reports" {
  name = "lele-reports"
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "site" {
  count = length(local.sites)

  name  = "lele-site-${local.sites[count.index]}"
  image = docker_image.web.image_id

  networks_advanced {
    name = docker_network.this.name
  }
  ports {
    internal = 8080
    external = 8080 + count.index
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
