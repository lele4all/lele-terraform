# A configuration whose state lives in PostgreSQL instead of a local file.
# Lesson: 02-state/02-intermediate/01-remote-state-and-locking.md

terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }

  # No connection string here: it contains a password. Terraform reads it from PG_CONN_STR.
  backend "pg" {
    schema_name = "shop_web"
  }
}

provider "docker" {}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "lele-shop-web"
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
