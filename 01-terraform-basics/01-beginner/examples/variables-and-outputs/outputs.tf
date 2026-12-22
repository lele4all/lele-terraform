# Outputs: the values this configuration reports after "terraform apply".

output "url" {
  description = "Address of the web server."
  value       = "http://localhost:${var.external_port}"
}

output "container_id" {
  description = "ID of the Docker container."
  value       = docker_container.web.id
}
