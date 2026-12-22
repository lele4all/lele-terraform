# Flat composition: the root module creates the network and connects two independent modules.
# Lesson: 03-modules/02-intermediate/02-composition.md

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

module "database" {
  source = "../modules/database"

  name         = "lele-shop-db"
  network_name = docker_network.shop.name
}

module "web" {
  source   = "../modules/web"
  for_each = { shop = 8080, admin = 8081 }

  name          = "lele-${each.key}-web"
  external_port = each.value
  network_name  = docker_network.shop.name
}

output "urls" {
  description = "Address of each web server."
  value       = { for name, web in module.web : name => web.url }
}
