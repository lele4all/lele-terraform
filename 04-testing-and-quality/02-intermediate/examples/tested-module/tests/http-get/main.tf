# Helper for the integration test: one HTTP GET, retried while the server starts.

terraform {
  required_version = ">= 1.10"

  required_providers {
    http = {
      source  = "hashicorp/http"
      version = ">= 3.6"
    }
  }
}

variable "url" {
  type        = string
  description = "Address to call."
}

data "http" "this" {
  url = var.url

  retry {
    attempts     = 5
    min_delay_ms = 500
  }
}

output "status_code" {
  description = "HTTP status of the response."
  value       = data.http.this.status_code
}

output "body" {
  description = "Body of the response."
  value       = data.http.this.response_body
}
