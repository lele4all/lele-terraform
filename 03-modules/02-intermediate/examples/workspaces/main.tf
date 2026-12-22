# The alternative: one folder, one state per workspace. Compare it with ../environments/.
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

locals {
  # Every folder starts in the workspace "default", so it needs values too.
  settings = {
    default = { port = 8070, memory_mib = 128 }
    dev     = { port = 8080, memory_mib = 128 }
    prod    = { port = 8090, memory_mib = 256 }
  }
}

module "shop" {
  source = "../modules/shop"

  environment    = terraform.workspace
  web_port       = local.settings[terraform.workspace].port
  web_memory_mib = local.settings[terraform.workspace].memory_mib
}

output "url" {
  description = "Address of the shop."
  value       = module.shop.url
}
