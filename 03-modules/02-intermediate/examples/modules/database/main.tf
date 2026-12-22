resource "random_password" "this" {
  length  = 24
  special = false
}

resource "docker_volume" "data" {
  name = "${var.name}-data"
}

resource "docker_image" "this" {
  name         = "postgres:18-alpine"
  keep_locally = true
}

resource "docker_container" "this" {
  name  = var.name
  image = docker_image.this.image_id
  env = [
    "POSTGRES_USER=${var.database}",
    "POSTGRES_DB=${var.database}",
    "POSTGRES_PASSWORD=${random_password.this.result}",
  ]

  networks_advanced {
    name = var.network_name
  }

  volumes {
    volume_name    = docker_volume.data.name
    container_path = "/var/lib/postgresql"
  }

  healthcheck {
    test     = ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", var.database, "-d", var.database]
    interval = "2s"
    retries  = 15
  }
  wait = true

  memory      = 256
  memory_swap = 256
}
