resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:${var.image_tag}"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = var.container_name
  image = docker_image.web.image_id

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
  memory      = 128 # MiB
  memory_swap = 128 # equal to memory: no swap
}
