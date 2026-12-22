# The PostgreSQL server that stores state for other configurations.
# Its own state stays in a local file: a backend cannot store the state that creates it.
# Guided project: 04-testing-and-quality/02-intermediate/guided-project/steps/02-remote-state.md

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

resource "random_password" "db" {
  length  = 32
  special = false # the password becomes part of a URL
}

resource "docker_volume" "state" {
  name = "lele-state-db-data"
}

resource "docker_image" "postgres" {
  name         = "postgres:18-alpine"
  keep_locally = true
}

resource "docker_container" "state" {
  name  = "lele-state-db"
  image = docker_image.postgres.image_id
  env = [
    "POSTGRES_USER=terraform",
    "POSTGRES_DB=terraform_state",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  # Reachable from your computer only, never from the network.
  ports {
    internal = 5432
    external = 5433
    ip       = "127.0.0.1"
  }

  volumes {
    volume_name    = docker_volume.state.name
    container_path = "/var/lib/postgresql"
  }

  healthcheck {
    test     = ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", "terraform", "-d", "terraform_state"]
    interval = "2s"
    retries  = 15
  }
  wait = true

  memory      = 256
  memory_swap = 256
}

output "conn_str" {
  description = "Connection string for the pg backend. Pass it in the PG_CONN_STR environment variable."
  value       = "postgres://terraform:${random_password.db.result}@localhost:5433/terraform_state?sslmode=disable"
  sensitive   = true
}
