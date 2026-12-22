# Bring a network and a volume that were created by hand under Terraform's control.
# Create them first with the commands in the lesson, or the import fails.
# Lesson: 02-state/02-intermediate/02-importing-existing-resources.md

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

import {
  to = docker_network.legacy
  id = "lele-legacy"
}

import {
  to = docker_volume.legacy
  id = "lele-legacy-data"
}

resource "docker_network" "legacy" {
  name = "lele-legacy"

  ipam_config {
    subnet  = "172.30.0.0/24"
    gateway = "172.30.0.1"
  }

  labels {
    label = "owner"
    value = "ops"
  }
}

resource "docker_volume" "legacy" {
  name = "lele-legacy-data"
}
