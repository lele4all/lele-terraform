variable "name" {
  type        = string
  description = "Name of the container."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,40}$", var.name))
    error_message = "name must be 2 to 41 lowercase letters, digits, or hyphens, and start with a letter."
  }
}

variable "external_port" {
  type        = number
  description = "Port on your computer that forwards to the web server."

  validation {
    condition     = var.external_port >= 1024 && var.external_port <= 65535
    error_message = "external_port must be between 1024 and 65535."
  }
}

variable "environment" {
  type        = string
  description = "dev or prod. Production gets twice the memory."
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be \"dev\" or \"prod\"."
  }
}
