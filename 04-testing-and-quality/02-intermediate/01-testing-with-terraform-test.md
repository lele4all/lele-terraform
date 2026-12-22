# Testing modules with `terraform test`

Terraform has a test runner built in. Tests are written in HCL, live next to the module, and clean up after themselves.

## Learning objectives

- Write a `run` block with assertions, and read a failure.
- Test that a bad input is rejected.
- Decide what to test with `command = plan` and what with `command = apply`.

## Explanation

Tests go in files that end in `.tftest.hcl`, in the module's folder or in `tests/`. `terraform test` finds and runs them.

| Part | Meaning |
| --- | --- |
| `variables` | Inputs for every `run` in the file. A `run` can override them |
| `run "name"` | One step: Terraform plans or applies the module, then checks the assertions |
| `command` | `apply` (the default) creates real resources. `plan` only calculates |
| `assert` | A condition, and the message to show if it is false |
| `expect_failures` | The objects that must fail, such as a variable with a validation |

`run` blocks go in order, and share state inside one file. At the end of the file, Terraform destroys everything the file created, also
after a failure. The state is only in memory, so your real state is never touched.

### What to test

Do not repeat the code in the test. `memory = 128` in the module and `memory == 128` in a test prove little. Test the things that can
break without anybody noticing:

- **Logic**: conditions, loops, and calculated names. Does `prod` really get more memory?
- **Rules**: hardening, no public port. A test makes sure that nobody removes them by accident.
- **Rejections**: bad inputs must fail, with a clear message.
- **Reality**: does the result work? One or two tests that create it and call it.

## Example

[`examples/tested-module`](examples/tested-module/) is a web server module. Production gets twice the memory of development.
Copy it, and run its tests:

```bash
mkdir -p ~/tf-exercises
cp -r 04-testing-and-quality/02-intermediate/examples ~/tf-exercises/testing-lab
cd ~/tf-exercises/testing-lab/tested-module
terraform init
terraform test
```

```text
tests/integration.tftest.hcl... in progress
  run "create"... pass
  run "the_server_answers"... pass
tests/integration.tftest.hcl... tearing down
tests/integration.tftest.hcl... pass
tests/unit.tftest.hcl... in progress
  run "dev_gets_the_small_size"... pass
  run "prod_gets_more_memory"... pass
  run "swap_is_always_off"... pass
  run "the_container_is_hardened"... pass
  run "a_privileged_port_is_rejected"... pass
  run "an_unknown_environment_is_rejected"... pass
tests/unit.tftest.hcl... tearing down
tests/unit.tftest.hcl... pass

Success! 8 passed, 0 failed.
```

### A test of logic

From [`tests/unit.tftest.hcl`](examples/tested-module/tests/unit.tftest.hcl):

```hcl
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
```

The condition can read everything inside the module, not only its outputs. Prefer outputs when you can: a test that knows every
internal name breaks on every refactoring.

Break the module. In `main.tf`, change `256` to `128`, and run only this file:

```bash
terraform test -filter=tests/unit.tftest.hcl
```

```text
  run "prod_gets_more_memory"... fail

Error: Test assertion failed

  on tests/unit.tftest.hcl line 27, in run "prod_gets_more_memory":
  27:     condition     = docker_container.this.memory == 256
    ├────────────────
    │ Diff:
    │ --- actual
    │ +++ expected
    │ - 128
    │ + 256

prod must get 256 MiB, got 128.
...
Failure! 5 passed, 1 failed.
```

The exit code is `1`, so CI fails too. Put `256` back.

### A test of a rejection

```hcl
run "a_privileged_port_is_rejected" {
  command = plan

  variables {
    external_port = 80
  }

  expect_failures = [var.external_port]
}
```

The test passes **because** the validation fails. If somebody deletes the validation, the test fails.

### A test against reality

[`tests/integration.tftest.hcl`](examples/tested-module/tests/integration.tftest.hcl) has two steps. `create` applies the module.
`the_server_answers` runs a different, small module instead, which makes an HTTP request:

```hcl
run "the_server_answers" {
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
  # ...
}
```

`run.create.url` is an output of the earlier step, and `output.status_code` one of the helper module. The helper retries, because a container that has started is not always ready.

The test uses its own name and port, `lele-integration-test` and `18080`, so it can run while your real container is up. In a cloud, use
a separate account and random names. If a test is killed in the middle, its resources stay: you must find and remove them by hand.

### How many of each?

| | `command = plan` | `command = apply` |
| --- | --- | --- |
| Speed | Under a second | As long as the infrastructure needs: seconds here, 15 minutes for a cloud database |
| Finds | Wrong logic, missing rules, bad inputs | Everything the real API rejects, and services that do not work |
| Cost | None | Real resources |
| How many | Many | One or two for each module |

> **OpenTofu:** `tofu test` runs the same files. The output looks a little different.

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--test-first).

## Further reading

- [Tests](https://developer.hashicorp.com/terraform/language/tests) and
  [`terraform test`](https://developer.hashicorp.com/terraform/cli/commands/test).
