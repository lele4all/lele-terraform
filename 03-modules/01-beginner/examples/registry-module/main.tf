# A public module from the registry that builds consistent names and labels. It creates no resources.
# Lesson: 03-modules/01-beginner/02-using-a-registry-module.md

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

module "label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  namespace = "lele"
  stage     = "dev"
  name      = "shop"
  tags = {
    Owner = "web-team"
  }
}

resource "docker_network" "shop" {
  name = module.label.id

  dynamic "labels" {
    for_each = module.label.tags
    content {
      label = lower(labels.key)
      value = labels.value
    }
  }
}

output "name" {
  description = "Name built by the label module."
  value       = module.label.id
}
