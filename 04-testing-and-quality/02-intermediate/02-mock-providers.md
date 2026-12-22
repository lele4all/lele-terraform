# Mock providers: tests without real infrastructure

A mock provider pretends to be Docker or AWS. Tests need no engine, no credentials, and no cleanup.

## Learning objectives

- Replace a provider with a mock in a test file.
- Explain what a mock invents, and control it.
- Say what a mocked test cannot prove.

## Explanation

Even `command = plan` needs a provider that works: the Docker provider connects to the engine, and the AWS provider needs credentials.
One line removes that:

```hcl
mock_provider "docker" {}
```

In this file, Terraform still uses the real provider's **schema**, so wrong argument names and types are errors. But it never calls the
provider's API. Values that you set stay as you set them. Values that the provider would calculate are invented: a random string, `0`, or
`false`.

## Example

The unit tests from the last lesson already use a mock. Prove it: point Docker at an address where nothing listens.

```bash
cd ~/tf-exercises/testing-lab/tested-module
DOCKER_HOST=tcp://127.0.0.1:1 terraform test
```

The integration test cannot run without Docker, and the unit tests do not care:

```text
  run "create"... fail
...
  run "the_server_answers"... skip
...
  run "an_unknown_environment_is_rejected"... pass
tests/unit.tftest.hcl... tearing down
tests/unit.tftest.hcl... pass
```

### A value that is not known in a plan

Does the container use the image that this module declares? Create `tests/image.tftest.hcl`:

```hcl
mock_provider "docker" {}

variables {
  name          = "lele-test"
  external_port = 18080
}

run "the_container_uses_the_image" {
  command = plan

  assert {
    condition     = docker_container.this.image == docker_image.this.image_id
    error_message = "The container must use the image of this module."
  }
}
```

```bash
terraform test -filter=tests/image.tftest.hcl
```

```text
Error: Unknown condition value
...
Condition expression could not be evaluated at this time. This means you have
executed a `run` block with `command = plan` and one of the values your
condition depended on is not known until after the plan has been applied.
```

`image_id` is "known after apply". Change `command` to `apply`, and the test passes. With a mock, this is a *fake* apply: Terraform goes
through all the steps, and nothing is created.

### Choosing the invented values

A random string is not always good enough, for example when your code takes an ARN apart. Give the mock better values:

```hcl
mock_provider "docker" {
  mock_resource "docker_image" {
    defaults = {
      image_id = "sha256:1234"
    }
  }
}
```

Now the condition can be `docker_container.this.image == "sha256:1234"`. There are also `mock_data` for data sources, and
`override_resource`, `override_data`, and `override_module` for one single object.

### What a mock cannot tell you

A mock says yes to everything. In [exercise 1 of level 01](../01-beginner/exercises/README.md#exercise-1--what-does-validate-catch),
Docker rejected a container name with a space. A mock accepts it, unless your module validates it. It also does not know that a port is in
use, that an image does not exist, or that the server does not start.

| | Mocked unit test | Integration test |
| --- | --- | --- |
| Question | Is **my logic** right? | Does it **work**? |
| Runs | On every save, on every commit | In CI, with Docker or a test account |
| When it passes | The module asks for what you intended | The provider gave it, and it answers |

You need both. If you have no time for both, one real integration test is worth more than twenty mocked tests that repeat the code.

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--guard-a-security-rule).

## Further reading

- [Mocks](https://developer.hashicorp.com/terraform/language/tests/mocking).
