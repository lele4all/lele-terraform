# A small stack to look at state with: a network, a web server, and a generated password.
# Lessons: 02-state/01-beginner/01-what-is-state.md to 03-state-and-secrets.md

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

resource "docker_network" "shop" {
  name = "lele-shop"
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "lele-shop-web"
  image = docker_image.web.image_id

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

# Nothing uses this password. It is here to show what state does with a secret.
resource "random_password" "api_key" {
  length  = 24
  special = false
}

output "url" {
  description = "Address of the web server."
  value       = "http://localhost:8080"
}

output "api_key" {
  description = "Generated key. Hidden in plans and output, but not in the state file."
  value       = random_password.api_key.result
  sensitive   = true
}
