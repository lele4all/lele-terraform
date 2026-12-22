# The prod environment. It started as a copy of the other one, and was edited by hand since then.
# Challenge: 03-modules/02-intermediate/challenges/README.md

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

resource "docker_network" "shop" {
  name = "lele-prod"
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "storefront" {
  name    = "lele-prod-storefront"
  image   = docker_image.web.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.shop.name
  }
  ports {
    internal = 8080
    external = 8090
  }

  read_only = true
  tmpfs = {
    "/tmp" = "rw,noexec,nosuid,size=16m"
  }
  capabilities {
    drop = ["ALL"]
  }
  memory      = 256
  memory_swap = 256
}

resource "docker_container" "admin" {
  name    = "lele-prod-admin"
  image   = docker_image.web.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.shop.name
  }
  ports {
    internal = 8080
    external = 8091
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

output "storefront_url" {
  description = "Address of the storefront."
  value       = "http://localhost:8090"
}
