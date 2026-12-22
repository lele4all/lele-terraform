output "url" {
  description = "Address of the service on your computer."
  value       = "http://localhost:${var.external_port}"
}

output "container_id" {
  description = "ID of the container. It changes when the container is replaced."
  value       = docker_container.this.id
}
