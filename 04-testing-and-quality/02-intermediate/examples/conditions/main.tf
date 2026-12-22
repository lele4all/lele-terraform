# Three ways to check assumptions while Terraform runs: precondition, postcondition, and check.
# Lesson: 04-testing-and-quality/02-intermediate/03-conditions-and-checks.md

terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.6"
    }
  }
}

provider "docker" {}

variable "environment" {
  type        = string
  description = "dev or prod."
  default     = "dev"
}

variable "memory_mib" {
  type        = number
  description = "Memory limit in MiB."
  default     = 128
}

variable "image" {
  type        = string
  description = "Image to run."
  default     = "nginxinc/nginx-unprivileged:1.30-alpine"
}

variable "health_path" {
  type        = string
  description = "Path that the check calls."
  default     = "/"
}

resource "docker_image" "web" {
  name         = var.image
  keep_locally = true

  lifecycle {
    # After the change: did we get what we rely on?
    postcondition {
      condition     = strcontains(self.repo_digest, "nginxinc/nginx-unprivileged@sha256:")
      error_message = "Only the unprivileged nginx image from Docker Hub is allowed, got \"${self.repo_digest}\"."
    }
  }
}

resource "docker_container" "web" {
  name  = "lele-web"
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
  memory      = var.memory_mib
  memory_swap = var.memory_mib

  lifecycle {
    # Before the change: a rule that needs more than one value.
    precondition {
      condition     = var.environment != "prod" || var.memory_mib >= 256
      error_message = "prod needs at least 256 MiB, got ${var.memory_mib}."
    }
  }
}

# After everything, and on every plan: is the service working? A failure is a warning, not an error.
check "web_is_healthy" {
  data "http" "health" {
    url = "http://localhost:8080${var.health_path}"

    retry {
      attempts     = 3
      min_delay_ms = 500
    }

    depends_on = [docker_container.web]
  }

  assert {
    condition     = data.http.health.status_code == 200
    error_message = "${data.http.health.url} returned ${data.http.health.status_code}."
  }
}
