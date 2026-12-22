# The dev environment. It started as a copy of the other one, and was edited by hand since then.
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
  name = "lele-dev"
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "storefront" {
  name    = "lele-dev-storefront"
  image   = docker_image.web.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.shop.name
  }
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

resource "docker_container" "admin" {
  name  = "lele-dev-admin"
  image = docker_image.web.image_id

  networks_advanced {
    name = docker_network.shop.name
  }
  ports {
    internal = 8080
    external = 8081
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
