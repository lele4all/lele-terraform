terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.6"
    }
  }

  # The connection string has a password, so it comes from PG_CONN_STR.
  backend "pg" {
    schema_name = "catalog"
  }
}

provider "docker" {}
