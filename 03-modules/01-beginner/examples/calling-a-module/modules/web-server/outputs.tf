output "url" {
  description = "Address of the web server."
  value       = "http://localhost:${var.external_port}"
}

output "container_id" {
  description = "ID of the container."
  value       = docker_container.this.id
}
