variable "name" {
  type        = string
  description = "Name of the container. The volume is called <name>-data."
}

variable "network_name" {
  type        = string
  description = "Docker network to join. Use an internal one: the database publishes no port."
}

variable "database" {
  type        = string
  description = "Name of the database, and of its user."

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{0,62}$", var.database))
    error_message = "database must be 1 to 63 lowercase letters, digits, or underscores, and start with a letter."
  }
}

variable "init_sql" {
  type        = string
  description = "SQL that runs once, when the data volume is empty."
  default     = ""
}
