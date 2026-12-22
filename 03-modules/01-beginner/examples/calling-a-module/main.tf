# A root module that calls the same child module twice.
# Lessons: 03-modules/01-beginner/01-what-a-module-is.md and 03-inputs-outputs-and-versions.md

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
  source = "./modules/web-server"

  name          = "lele-shop"
  external_port = 8080
}

module "admin" {
  source = "./modules/web-server"

  name          = "lele-admin"
  external_port = 8081
  memory_mib    = 64
}

output "urls" {
  description = "Address of each web server."
  value = {
    shop  = module.shop.url
    admin = module.admin.url
  }
}
