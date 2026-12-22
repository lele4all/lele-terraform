variable "catalog_image" {
  type        = string
  description = "Image of the catalog service, pinned by digest."
  default     = "ghcr.io/lele4all/lele-shop-catalog:1.0.0@sha256:2fed9224c195067c9057263052406f568bb0c44e702201d9d5b4722e93e0baa1"
}

variable "api_port" {
  type        = number
  description = "Port on your computer for the catalog API."
  default     = 8000

  validation {
    condition     = var.api_port >= 1024 && var.api_port <= 65535
    error_message = "api_port must be between 1024 and 65535."
  }
}
