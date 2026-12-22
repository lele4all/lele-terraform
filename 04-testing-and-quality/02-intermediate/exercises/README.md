# Exercises — 02 Intermediate

One exercise per lesson, in the copy of the examples from lesson 1:

```bash
cd ~/tf-exercises/testing-lab/tested-module
```

Try each exercise before you open the solution.

## Exercise 1 — Test first

Lesson: [Testing modules with `terraform test`](../01-testing-with-terraform-test.md)

A new requirement: in `prod`, the container must start again after a crash. In `dev`, it must stay down, so that developers notice.

1. Write two tests in `tests/restart.tftest.hcl`, before you change the module. Run them. They must fail.
2. Change the module until they pass.
3. Why run a test that you know will fail?

<details>
<summary>Solution</summary>

1. The tests:

   ```hcl
   mock_provider "docker" {}

   variables {
     name          = "lele-test"
     external_port = 18080
   }

   run "prod_restarts_after_a_crash" {
     command = plan

     variables {
       environment = "prod"
     }

     assert {
       condition     = docker_container.this.restart == "unless-stopped"
       error_message = "prod must restart after a crash."
     }
   }

   run "dev_stays_down" {
     command = plan

     assert {
       condition     = docker_container.this.restart == "no"
       error_message = "dev must not restart."
     }
   }
   ```

   `terraform test -filter=tests/restart.tftest.hcl` ends with `Failure! 0 passed, 2 failed.`

   If you put `${docker_container.this.restart}` in a message, you get `Invalid template interpolation value` instead: the
   argument is not set yet, so it is `null`, and a string cannot contain `null`.

2. In `docker_container.this`:

   ```hcl
   restart = var.environment == "prod" ? "unless-stopped" : "no"
   ```

   `Success! 2 passed, 0 failed.`

3. To see that it **can** fail. A test with a mistake, for example one that checks the wrong resource, may pass forever and
   protect nothing.

</details>

## Exercise 2 — Guard a security rule

Lesson: [Mock providers](../02-mock-providers.md)

1. Write a test that fails if somebody makes the container privileged. It must not need Docker.
2. Prove that it works: add `privileged = true` to the module, and run it. Then remove the line.
3. Your colleague wants to replace the integration test with mocked tests, "because CI is faster". What would you no longer notice?

<details>
<summary>Solution</summary>

1. In `tests/privileged.tftest.hcl`:

   ```hcl
   mock_provider "docker" {}

   variables {
     name          = "lele-test"
     external_port = 18080
   }

   run "the_container_is_not_privileged" {
     command = plan

     assert {
       condition     = docker_container.this.privileged != true
       error_message = "The container must not be privileged."
     }
   }
   ```

   `!= true` also accepts `null`, which is the value when nobody sets the argument. `== false` would not.

2. With the line, the output contains `The container must not be privileged.`, and ends with `Failure! 0 passed, 1 failed.`

3. An image tag that does not exist, a server that cannot write to its read-only file system and stops, a wrong internal port, or a new
   provider version that behaves differently. A mock accepts all of them.

</details>

## Exercise 3 — Where does the rule belong?

Lesson: [Conditions and checks](../03-conditions-and-checks.md)

Choose `validation`, `precondition`, `postcondition`, `check`, or a test in `tests/`:

1. The environment is `dev` or `prod`.
2. The network that a data source found must be internal, or the database must not start.
3. The TLS certificate of the shop is valid for at least 14 more days.
4. The module always drops all capabilities, whatever the inputs are.
5. The new virtual machine got a public IP address, and the DNS record needs it.

<details>
<summary>Solution</summary>

| Rule | Use | Why |
| --- | --- | --- |
| 1 | `validation` | One input |
| 2 | `precondition` on the database | An assumption about another object, before the change |
| 3 | `check` | About the running system, and it changes with time. It should warn, not block an unrelated change |
| 4 | A test | A property of the code. No user can influence it, so there is nothing to check while applying |
| 5 | `postcondition` on the machine | Known only after the change, and something else depends on it |

For 3, a check warns you only when Terraform runs. If the certificate matters, monitor it too.

</details>

## Exercise 4 — What a scan does not say

Lesson: [Scanning for misconfigurations with Trivy](../04-scanning-with-trivy.md)

1. In `~/tf-exercises/scan`, delete one line from the public access block. Predict the finding, then scan.
2. A manager says: "The Trivy job is green, so our Terraform code is secure". Give a correct and polite answer, with an example
   from this lesson.

<details>
<summary>Solution</summary>

1. Without `block_public_acls`, for example, `AWS-0086` comes back. A missing argument counts as `false`.
2. "Green means that we make none of the mistakes that Trivy knows, for the providers that it knows. That is worth a lot for AWS. But
   it said nothing about a privileged Docker container, because it has no rules for that provider. We cover those rules with our own
   tests, and a person still reviews the design."

</details>

Clean up: `rm -r ~/tf-exercises/scan ~/tf-exercises/testing-lab`.
