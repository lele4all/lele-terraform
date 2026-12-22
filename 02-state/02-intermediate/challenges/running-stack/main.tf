# The running stack of the challenge. It works, but it grew without a plan.
# Challenge: 02-state/02-intermediate/challenges/README.md

terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}

provider "docker" {}

variable "names" {
  type        = list(string)
  description = "Storefronts to run."
  default     = ["books", "games", "music"]
}

resource "docker_network" "net1" {
  name = "lele-storefronts"
}

resource "docker_volume" "data" {
  name = "lele-storefronts-db-data"
}

resource "docker_volume" "exports" {
  name = "lele-storefronts-exports"
}

resource "random_password" "p" {
  length  = 24
  special = false
}

resource "docker_image" "img" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_image" "img2" {
  name         = "postgres:18-alpine"
  keep_locally = true
}

resource "docker_container" "c" {
  count = length(var.names)

  name  = "lele-storefront-${var.names[count.index]}"
  image = docker_image.img.image_id

  networks_advanced {
    name = docker_network.net1.name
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

resource "docker_container" "c2" {
  name  = "lele-storefronts-db"
  image = docker_image.img2.image_id
  env = [
    "POSTGRES_USER=shop",
    "POSTGRES_DB=shop",
    "POSTGRES_PASSWORD=${random_password.p.result}",
  ]

  networks_advanced {
    name = docker_network.net1.name
  }

  volumes {
    volume_name    = docker_volume.data.name
    container_path = "/var/lib/postgresql"
  }

  healthcheck {
    test     = ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", "shop", "-d", "shop"]
    interval = "2s"
    retries  = 15
  }
  wait = true

  memory      = 256
  memory_swap = 256
}
