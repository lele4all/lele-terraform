variable "name" {
  type        = string
  description = "Name of the container."
}

variable "image" {
  type        = string
  description = "Image to run. It must define a HEALTHCHECK and a non-root user."
}

variable "container_port" {
  type        = number
  description = "Port the service listens on inside the container."
  default     = 8000
}

variable "external_port" {
  type        = number
  description = "Port on your computer, bound to 127.0.0.1."

  validation {
    condition     = var.external_port >= 1024 && var.external_port <= 65535
    error_message = "external_port must be between 1024 and 65535."
  }
}

variable "network_names" {
  type        = set(string)
  description = "Docker networks to join. At least one must not be internal, or the port is not reachable."

  validation {
    condition     = length(var.network_names) > 0
    error_message = "network_names needs at least one network."
  }
}

variable "env" {
  type        = map(string)
  description = "Environment variables of the service."
  default     = {}
  sensitive   = true
}
