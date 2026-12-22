# Input variables: the values a user of this configuration can change without editing the code.
# Lesson: 01-terraform-basics/01-beginner/04-variables-and-outputs.md

variable "container_name" {
  type        = string
  description = "Name of the web container."
  default     = "lele-web"
}

variable "external_port" {
  type        = number
  description = "Port on your computer that forwards to the web server."
  default     = 8080

  validation {
    condition     = var.external_port >= 1024 && var.external_port <= 65535
    error_message = "external_port must be between 1024 and 65535, so no root privileges are needed."
  }
}

variable "image_tag" {
  type        = string
  description = "Tag of the nginxinc/nginx-unprivileged image."
  default     = "1.30-alpine"
}
