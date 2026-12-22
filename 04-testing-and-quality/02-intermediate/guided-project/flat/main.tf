# Step 1: the whole stack in one file, a direct translation of the Compose file from lele-docker.
# Guided project: 04-testing-and-quality/02-intermediate/guided-project/steps/01-the-stack-in-one-file.md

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

variable "catalog_image" {
  type        = string
  description = "Image of the catalog service, pinned by digest."
  default     = "ghcr.io/lele4all/lele-shop-catalog:1.0.0@sha256:2fed9224c195067c9057263052406f568bb0c44e702201d9d5b4722e93e0baa1"
}

variable "api_port" {
  type        = number
  description = "Port on your computer for the catalog API."
  default     = 8000

  validation {
    condition     = var.api_port >= 1024 && var.api_port <= 65535
    error_message = "api_port must be between 1024 and 65535."
  }
}

# The API's published port lives here.
resource "docker_network" "public" {
  name = "lele-catalog-public"
}

# internal: no route to or from outside Docker. Only the API can reach the database.
resource "docker_network" "data" {
  name     = "lele-catalog-data"
  internal = true
}

resource "docker_volume" "database" {
  name = "lele-catalog-db-data"
}

resource "random_password" "database" {
  length  = 32
  special = false
}

resource "docker_image" "postgres" {
  name         = "postgres:18-alpine"
  keep_locally = true
}

resource "docker_container" "database" {
  name    = "lele-catalog-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"
  env = [
    "POSTGRES_DB=catalog",
    "POSTGRES_PASSWORD=${random_password.database.result}",
    "POSTGRES_USER=catalog",
  ]

  networks_advanced {
    name = docker_network.data.name
  }

  volumes {
    volume_name    = docker_volume.database.name
    container_path = "/var/lib/postgresql"
  }

  # Copied into the container before it starts. PostgreSQL runs it once, when the volume is empty.
  upload {
    file    = "/docker-entrypoint-initdb.d/init.sql"
    content = file("${path.module}/../db/init.sql")
  }

  healthcheck {
    test         = ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", "catalog", "-d", "catalog"]
    interval     = "10s"
    timeout      = "3s"
    retries      = 5
    start_period = "30s"
  }
  wait = true

  memory      = 512
  memory_swap = 512
}

resource "docker_image" "catalog" {
  name         = var.catalog_image
  keep_locally = true
}

resource "docker_container" "catalog" {
  name    = "lele-catalog-api"
  image   = docker_image.catalog.image_id
  restart = "unless-stopped"
  env = [
    "DB_HOST=${docker_container.database.name}",
    "POSTGRES_DB=catalog",
    "POSTGRES_PASSWORD=${random_password.database.result}",
    "POSTGRES_USER=catalog",
  ]

  networks_advanced {
    name = docker_network.public.name
  }
  networks_advanced {
    name = docker_network.data.name
  }

  # Reachable from your computer only, never from the network.
  ports {
    internal = 8000
    external = var.api_port
    ip       = "127.0.0.1"
  }

  # The image runs as user 10001 and has its own health check: apply waits for it.
  wait = true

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

output "url" {
  description = "Address of the catalog API."
  value       = "http://localhost:${var.api_port}"
}
