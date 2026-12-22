# Unit tests with fake providers: no Docker needed.

mock_provider "docker" {}
mock_provider "random" {}

variables {
  name         = "test-db"
  network_name = "test-net"
  database     = "catalog"
}

run "the_database_is_not_published" {
  command = plan

  assert {
    condition     = length(docker_container.this.ports) == 0
    error_message = "The database must not publish a port."
  }
}

run "apply_waits_for_a_healthy_database" {
  command = plan

  assert {
    condition     = docker_container.this.wait && length(docker_container.this.healthcheck) == 1
    error_message = "The container needs a health check, and wait = true."
  }
}

run "data_lives_in_a_named_volume" {
  command = plan

  assert {
    condition     = docker_volume.data.name == "test-db-data"
    error_message = "Unexpected volume name: ${docker_volume.data.name}."
  }

  assert {
    condition     = one(docker_container.this.volumes).container_path == "/var/lib/postgresql"
    error_message = "PostgreSQL 18 keeps its data under /var/lib/postgresql."
  }
}

run "clients_get_everything_they_need" {
  # A fake apply: with a mock provider, nothing real is created.
  command = apply

  assert {
    condition     = toset(keys(output.client_env)) == toset(["DB_HOST", "POSTGRES_DB", "POSTGRES_PASSWORD", "POSTGRES_USER"])
    error_message = "client_env does not have the expected variables."
  }

  assert {
    condition     = output.client_env.DB_HOST == "test-db"
    error_message = "DB_HOST must be the name of the container."
  }
}

run "an_unsafe_database_name_is_rejected" {
  command = plan

  variables {
    database = "catalog; drop table products"
  }

  expect_failures = [var.database]
}
