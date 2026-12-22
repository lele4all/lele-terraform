# The same infrastructure, with the web server moved into a module.
# Lesson: 03-modules/02-intermediate/01-writing-your-first-module.md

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

resource "docker_network" "shop" {
  name = "lele-shop"
}

module "web" {
  source = "../../modules/web"

  name          = "lele-shop-web"
  external_port = 8080
  network_name  = docker_network.shop.name
}

moved {
  from = docker_image.web
  to   = module.web.docker_image.this
}

moved {
  from = docker_container.web
  to   = module.web.docker_container.this
}

output "url" {
  description = "Address of the web server."
  value       = module.web.url
}
