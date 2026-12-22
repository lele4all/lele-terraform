output "host" {
  description = "Host name of the database on the Docker network."
  value       = docker_container.this.name
}

output "password" {
  description = "Generated password of the database user."
  value       = random_password.this.result
  sensitive   = true
}
