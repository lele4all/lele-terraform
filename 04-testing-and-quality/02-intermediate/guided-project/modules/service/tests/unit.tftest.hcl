# Unit tests with a fake provider: no Docker needed.

mock_provider "docker" {}

variables {
  name          = "test-api"
  image         = "example/api:1.0.0"
  external_port = 18000
  network_names = ["test-net"]
}

run "the_port_is_local_only" {
  command = plan

  assert {
    condition     = docker_container.this.ports[0].ip == "127.0.0.1"
    error_message = "The port must be bound to 127.0.0.1, got ${docker_container.this.ports[0].ip}."
  }
}

run "the_container_is_hardened" {
  command = plan

  assert {
    condition     = docker_container.this.read_only
    error_message = "The root file system must be read-only."
  }

  assert {
    condition     = one(docker_container.this.capabilities).drop == toset(["ALL"])
    error_message = "All capabilities must be dropped."
  }

  assert {
    condition     = docker_container.this.privileged != true
    error_message = "The container must not be privileged."
  }

  assert {
    condition     = docker_container.this.memory_swap == docker_container.this.memory
    error_message = "memory_swap must equal memory, or the container can swap."
  }
}

run "every_network_is_joined" {
  command = plan

  variables {
    network_names = ["public", "data"]
  }

  assert {
    condition     = toset(docker_container.this.networks_advanced[*].name) == toset(["public", "data"])
    error_message = "The container must join every network in network_names."
  }
}

run "a_privileged_port_is_rejected" {
  command = plan

  variables {
    external_port = 80
  }

  expect_failures = [var.external_port]
}

run "a_service_without_a_network_is_rejected" {
  command = plan

  variables {
    network_names = []
  }

  expect_failures = [var.network_names]
}
