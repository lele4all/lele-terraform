# Expressions, functions, and templates: a web page built from variables.
# Lesson: 01-terraform-basics/02-intermediate/02-expressions-and-functions.md

terraform {
  required_version = ">= 1.10"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.7"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}

provider "docker" {}

variable "environment" {
  type        = string
  description = "dev or prod."
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be \"dev\" or \"prod\"."
  }
}

variable "products" {
  type        = list(string)
  description = "Products shown on the page."
  default     = ["notebook", "pencil", "backpack"]
}

# Locals are named expressions: compute a value once, use it in many places.
locals {
  name   = "lele-shop-${var.environment}"
  is_dev = var.environment == "dev"

  # A conditional expression: condition ? value_if_true : value_if_false
  memory_mib = local.is_dev ? 128 : 256

  # A for expression turns one collection into another.
  product_titles = [for p in var.products : title(p)]

  page = templatefile("${path.module}/index.html.tftpl", {
    shop_name = upper(local.name)
    products  = local.product_titles
  })
}

# Write the rendered page to a file next to this configuration.
resource "local_file" "page" {
  filename        = "${path.module}/site/index.html"
  content         = local.page
  file_permission = "0644"
}

resource "docker_image" "web" {
  name         = "nginxinc/nginx-unprivileged:1.30-alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = local.name
  image = docker_image.web.image_id

  ports {
    internal = 8080
    external = 8080
  }

  # Mount the folder with the page, read-only. Docker needs an absolute path on your computer.
  volumes {
    host_path      = abspath(dirname(local_file.page.filename))
    container_path = "/usr/share/nginx/html"
    read_only      = true
  }

  read_only = true
  tmpfs = {
    "/tmp" = "rw,noexec,nosuid,size=16m"
  }
  capabilities {
    drop = ["ALL"]
  }
  memory      = local.memory_mib
  memory_swap = local.memory_mib
}

output "url" {
  description = "Address of the shop page."
  value       = "http://localhost:8080"
}
