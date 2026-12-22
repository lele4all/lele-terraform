output "client_env" {
  description = "Environment variables a client needs to connect. Sensitive: it contains the password."
  value = {
    DB_HOST           = docker_container.this.name
    POSTGRES_DB       = var.database
    POSTGRES_PASSWORD = random_password.this.result
    POSTGRES_USER     = var.database
  }
  sensitive = true
}
