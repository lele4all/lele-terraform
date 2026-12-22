# The prod environment: its own folder, its own state, its own values.
# Lesson: 03-modules/02-intermediate/04-environments.md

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

module "shop" {
  source = "../../modules/shop"

  environment    = "prod"
  web_port       = 8090
  web_memory_mib = 256
}

output "url" {
  description = "Address of the shop."
  value       = module.shop.url
}
