# Lifecycle rules and terraform_data: change how Terraform replaces and protects resources.
# Lesson: 01-terraform-basics/02-intermediate/05-lifecycle-and-terraform-data.md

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

variable "release" {
  type        = string
  description = "Release number. Changing it restarts the web container with a fresh file system."
  default     = "1"
}

# terraform_data is built into Terraform: no provider needed. It stores a value in state.
# When the value changes, other resources can react to it with replace_triggered_by.
resource "terraform_data" "release" {
  input = var.release
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "lele-web"
  image = docker_image.web.image_id

  ports {
    internal = 8080
    external = 8080
  }

  labels {
    label = "org.lele.release"
    value = var.release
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

  lifecycle {
    # Replace the container when the release changes, even though nothing else in it changed.
    replace_triggered_by = [terraform_data.release]

    # Another team adds labels with its own tooling. Do not undo their changes on every apply.
    ignore_changes = [labels]
  }
}
