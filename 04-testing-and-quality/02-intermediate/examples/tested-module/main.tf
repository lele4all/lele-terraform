# A web server module with tests in tests/.
# Lessons: 04-testing-and-quality/02-intermediate/01-testing-with-terraform-test.md and 02-mock-providers.md

locals {
  memory_mib = var.environment == "prod" ? 256 : 128
}

resource "docker_image" "this" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "this" {
  name  = var.name
  image = docker_image.this.image_id

  ports {
    internal = 8080
    external = var.external_port
  }

  read_only = true
  tmpfs = {
    "/tmp" = "rw,noexec,nosuid,size=16m"
  }
  capabilities {
    drop = ["ALL"]
  }
  memory      = local.memory_mib
  memory_swap = local.memory_mib
}
