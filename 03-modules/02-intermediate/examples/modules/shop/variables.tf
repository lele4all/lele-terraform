variable "environment" {
  type        = string
  description = "Name of the environment. It becomes part of every resource name."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,15}$", var.environment))
    error_message = "environment must be 2 to 16 lowercase letters, digits, or hyphens, and start with a letter."
  }
}

variable "web_port" {
  type        = number
  description = "Port on your computer for the web server."
}

variable "web_memory_mib" {
  type        = number
  description = "Memory limit of the web server in MiB."
  default     = 128
}
