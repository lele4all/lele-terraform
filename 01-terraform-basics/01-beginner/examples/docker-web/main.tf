# A web server in a Docker container, managed by Terraform.
# Lesson: 01-terraform-basics/01-beginner/03-providers-and-resources.md

terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
  }
}

# The provider talks to the Docker Engine on your computer through its default socket.
provider "docker" {}

# Pull the image. keep_locally = true leaves it in your image cache after "terraform destroy".
resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "lele-web"
  image = docker_image.web.image_id # a reference: Terraform creates the image first

  ports {
    internal = 8080 # nginx-unprivileged listens on 8080, as a non-root user
    external = 8080
  }

  # The same hardening as in lele-docker: read-only root file system, no Linux capabilities,
  # and a memory limit. nginx needs a writable /tmp, so it gets a small in-memory one.
  read_only = true
  tmpfs = {
    "/tmp" = "rw,noexec,nosuid,size=16m"
  }
  capabilities {
    drop = ["ALL"]
  }
  memory      = 128 # MiB
  memory_swap = 128 # equal to memory: no swap
}
