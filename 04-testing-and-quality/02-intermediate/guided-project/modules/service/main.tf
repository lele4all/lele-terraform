resource "docker_image" "this" {
  name         = var.image
  keep_locally = true
}

resource "docker_container" "this" {
  name    = var.name
  image   = docker_image.this.image_id
  restart = "unless-stopped"
  env     = [for name, value in var.env : "${name}=${value}"]

  dynamic "networks_advanced" {
    for_each = var.network_names
    content {
      name = networks_advanced.value
    }
  }

  # Reachable from your computer only, never from the network.
  ports {
    internal = var.container_port
    external = var.external_port
    ip       = "127.0.0.1"
  }

  # The image has its own health check: apply waits for it.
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
