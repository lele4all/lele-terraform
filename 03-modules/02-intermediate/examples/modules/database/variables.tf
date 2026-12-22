variable "name" {
  type        = string
  description = "Name of the container. The volume is called <name>-data."
}

variable "network_name" {
  type        = string
  description = "Docker network to join. The caller creates it."
}

variable "database" {
  type        = string
  description = "Name of the database, and of its user."
  default     = "shop"
}
