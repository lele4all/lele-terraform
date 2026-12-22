variable "name" {
  type        = string
  description = "Name of the container."
}

variable "external_port" {
  type        = number
  description = "Port on your computer that forwards to the web server."

  validation {
    condition     = var.external_port >= 1024 && var.external_port <= 65535
    error_message = "external_port must be between 1024 and 65535."
  }
}

variable "network_name" {
  type        = string
  description = "Docker network to join. The caller creates it."
}

variable "memory_mib" {
  type        = number
  description = "Memory limit in MiB. Swap is turned off."
  default     = 128
}
