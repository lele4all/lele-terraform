# Your first Terraform configuration: one file on your own disk.
# Lesson: 01-terraform-basics/01-beginner/01-your-first-configuration.md

terraform {
  required_version = ">= 1.10"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.9"
    }
  }
}

# A resource is something Terraform creates and then manages for you.
# "local_file" is the type, "greeting" is the name you use to refer to it.
resource "local_file" "greeting" {
  filename        = "${path.module}/hello.txt"
  content         = "Hello from Terraform. Let's Learn!\n"
  file_permission = "0644"
}
