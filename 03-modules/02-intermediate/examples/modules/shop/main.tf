# One complete shop: a network, a database, and a web server.
locals {
  prefix = "lele-shop-${var.environment}"
}

resource "docker_network" "this" {
  name = local.prefix
}

module "database" {
  source = "../database"

  name         = "${local.prefix}-db"
  network_name = docker_network.this.name
}

module "web" {
  source = "../web"

  name          = "${local.prefix}-web"
  external_port = var.web_port
  memory_mib    = var.web_memory_mib
  network_name  = docker_network.this.name
}
