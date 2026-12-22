# Unit tests: only plans, with a fake Docker provider. They need no Docker and take a second.

mock_provider "docker" {}

variables {
  name          = "lele-test"
  external_port = 18080
}

run "dev_gets_the_small_size" {
  command = plan

  assert {
    condition     = docker_container.this.memory == 128
    error_message = "dev must get 128 MiB, got ${docker_container.this.memory}."
  }
}

run "prod_gets_more_memory" {
  command = plan

  variables {
    environment = "prod"
  }

  assert {
    condition     = docker_container.this.memory == 256
    error_message = "prod must get 256 MiB, got ${docker_container.this.memory}."
  }
}

run "swap_is_always_off" {
  command = plan

  assert {
    condition     = docker_container.this.memory_swap == docker_container.this.memory
    error_message = "memory_swap must equal memory, or the container can swap."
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
}

run "a_privileged_port_is_rejected" {
  command = plan

  variables {
    external_port = 80
  }

  expect_failures = [var.external_port]
}

run "an_unknown_environment_is_rejected" {
  command = plan

  variables {
    environment = "test"
  }

  expect_failures = [var.environment]
}
