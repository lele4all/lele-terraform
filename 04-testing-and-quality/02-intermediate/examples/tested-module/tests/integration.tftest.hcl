# Integration test: creates a real container, calls it, and destroys it. It needs Docker.

variables {
  name          = "lele-integration-test"
  external_port = 18080
}

run "create" {
  # command = apply is the default

  assert {
    condition     = output.url == "http://localhost:18080"
    error_message = "Unexpected url: ${output.url}"
  }
}

run "the_server_answers" {
  # Run a small helper module instead of the module under test.
  module {
    source = "./tests/http-get"
  }

  variables {
    url = run.create.url
  }

  assert {
    condition     = output.status_code == 200
    error_message = "Expected status 200, got ${output.status_code}."
  }

  assert {
    condition     = strcontains(output.body, "Welcome to nginx!")
    error_message = "The page is not the nginx welcome page."
  }
}
