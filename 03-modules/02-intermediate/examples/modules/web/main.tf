resource "docker_image" "this" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "this" {
  name  = var.name
  image = docker_image.this.image_id

  networks_advanced {
    name = var.network_name
  }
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
  memory      = var.memory_mib
  memory_swap = var.memory_mib
}
