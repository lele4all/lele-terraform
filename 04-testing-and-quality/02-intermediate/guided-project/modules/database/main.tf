resource "docker_volume" "data" {
  name = "${var.name}-data"
}

resource "random_password" "this" {
  length  = 32
  special = false
}

resource "docker_image" "this" {
  name         = "postgres:18-alpine"
  keep_locally = true
}

resource "docker_container" "this" {
  name    = var.name
  image   = docker_image.this.image_id
  restart = "unless-stopped"
  env = [
    "POSTGRES_DB=${var.database}",
    "POSTGRES_PASSWORD=${random_password.this.result}",
    "POSTGRES_USER=${var.database}",
  ]

  networks_advanced {
    name = var.network_name
  }

  volumes {
    volume_name    = docker_volume.data.name
    container_path = "/var/lib/postgresql"
  }

  # Copied into the container before it starts. PostgreSQL runs it once, when the volume is empty.
  upload {
    file    = "/docker-entrypoint-initdb.d/init.sql"
    content = var.init_sql
  }

  healthcheck {
    test         = ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", var.database, "-d", var.database]
    interval     = "10s"
    timeout      = "3s"
    retries      = 5
    start_period = "30s"
  }
  wait = true

  memory      = 512
  memory_swap = 512
}
