# Data sources read things that already exist. Terraform never creates or deletes them.
# Lesson: 01-terraform-basics/02-intermediate/01-data-sources.md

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

# Ask the registry which image the tag points to right now.
data "docker_registry_image" "web" {
  name = "nginxinc/nginx-unprivileged:1.30-alpine"
}

# Read the default Docker network, which Docker creates, not Terraform.
data "docker_network" "bridge" {
  name = "bridge"
}

# Pull the image by digest: the tag can move later, the digest cannot.
resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged@${data.docker_registry_image.web.sha256_digest}"
  keep_locally = true
}

output "image_digest" {
  description = "Digest that the 1.30-alpine tag points to."
  value       = data.docker_registry_image.web.sha256_digest
}

output "bridge_subnets" {
  description = "Subnets of the default bridge network."
  value       = data.docker_network.bridge.ipam_config[*].subnet
}
