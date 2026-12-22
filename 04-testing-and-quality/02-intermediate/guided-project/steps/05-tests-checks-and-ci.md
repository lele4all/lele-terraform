# Step 5 — Tests, checks, and CI

Protect what you built: unit tests for the rules, a health check for the running stack, and a CI job that proves the whole thing works.

## Test the modules

```bash
cd ~/tf-exercises/shop-catalog/modules/service
terraform init
terraform test
```

```text
  run "the_port_is_local_only"... pass
  run "the_container_is_hardened"... pass
  run "every_network_is_joined"... pass
  run "a_privileged_port_is_rejected"... pass
  run "a_service_without_a_network_is_rejected"... pass
...
Success! 5 passed, 0 failed.
```

They use a mock provider, so they do not touch the running catalog. Read
[the service tests](../modules/service/tests/unit.tftest.hcl) and [the database tests](../modules/database/tests/unit.tftest.hcl), then make
each one fail: add a `ports` block to the database, or remove `read_only` from the service. This is what happens to a colleague who does it
by accident. Undo your changes.

Trivy finds none of this, because it has no rules for the Docker provider ([lesson 4](../../04-scanning-with-trivy.md)).

## Check the running stack

[`stack/main.tf`](../stack/main.tf) ends with a `check` block that calls `/health`. Simulate an incident:

```bash
cd ~/tf-exercises/shop-catalog/stack
docker stop lele-catalog-db
curl http://localhost:8000/health
terraform plan
```

```text
{"status":"unavailable","version":"1.0.0"}
```

```text
  # module.database.docker_container.this will be updated in-place
      ~ must_run                                    = false -> true
...
Plan: 0 to add, 1 to change, 0 to destroy.
```

The API says what is wrong, and Terraform sees that the database should be running. `terraform apply` starts it again.

## The end-to-end script

[`ci/end-to-end.sh`](../ci/end-to-end.sh) does what a careful colleague would do by hand:

1. Create the state backend, and apply the stack.
2. Call `/health` and `/products`.
3. Try to reach the database from the public network. This must fail.
4. Plan again. No resource may change, and the check must pass.
5. Add a product, replace the API container, and look for the product.
6. Destroy everything, also after a failure, and verify that nothing is left.

Point 4 needs care. The usual way is `terraform plan -detailed-exitcode`, where exit code `0` means no changes. With a data source in a
`check` block, it is always `2`. So the script reads the plan as JSON:

```bash
terraform show -json e2e.tfplan | jq '[.resource_changes[]? | select(.mode == "managed" and .change.actions != ["no-op"])] | length'
```

Destroy your own stack, then run it:

```bash
terraform destroy
cd ../state-backend
terraform destroy
cd ..
./ci/end-to-end.sh
```

```text
== The API answers ==
healthy, with 3 products

== The database is private ==
not reachable from the public network

== A second plan changes nothing, and the check passes ==
no changes, check passed

== Data survives a new API container ==
4 products after the replacement

== Destroy ==
Everything passed, and nothing is left.
```

It takes less than a minute once the images are on your computer.

## The CI job

The workflow [`terraform.yml`](../../../../.github/workflows/terraform.yml) has two jobs for this project:

| Job | Runs | Finds |
| --- | --- | --- |
| `Test` | `terraform test` in every folder with tests | Broken logic and missing rules |
| `Guided project end to end` | `ci/end-to-end.sh` on the runner's Docker | Everything else: a bad image, a wrong port, a stack that does not start |

Both run once with Terraform and once with OpenTofu. The job has no logic of its own. It only calls the script, so when it fails, you can
repeat the same steps on your computer.

Two things to notice:

- **There are no secrets.** The password is generated for each run and disappears with it.
- **It runs every week too**, not only for pull requests. A new provider version or a registry change can break code that nobody touched.

## Checkpoint

- `./ci/end-to-end.sh` passes on your computer.
- You can explain what each job finds that the other one cannot.

You are done. Read the [Interview Talking Points](../README.md#interview-talking-points), and explain the project out loud in three minutes.
Then try the [challenge](../../challenges/README.md).

Clean up: `rm -r ~/tf-exercises/shop-catalog ~/tf-exercises/git`.
