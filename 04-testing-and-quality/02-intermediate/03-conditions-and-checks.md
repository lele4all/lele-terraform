# Conditions and checks

Tests run before you deploy. Conditions and checks run **while** you deploy, with the real values.

## Learning objectives

- Use a `precondition`, a `postcondition`, and a `check` block.
- Choose the right one, and say what happens when each fails.

## Explanation

| | Where | Runs | A failure |
| --- | --- | --- | --- |
| `validation` | In a variable | First | Stops the plan |
| `precondition` | In `lifecycle` of a resource, data source, or in an output | Before the change to that object | Stops, and the object is not changed |
| `postcondition` | In `lifecycle` of a resource or data source | After the change to that object | Stops, and everything that depends on it is not changed. **The object itself stays** |
| `check` | On its own | At the end of every plan and apply | A **warning**. The exit code is still `0` |

How to choose:

- About one or more **inputs**? `validation`.
- About something this resource **assumes**, such as a data source, a local value, or a combination? `precondition`.
- About something others **rely on** in this resource, known only afterwards? `postcondition`.
- About whether the **whole thing works**, now and later? `check`.

If Terraform can evaluate a condition during the plan, it fails there. If it needs a value that is known after apply, it waits.

## Example

[`examples/conditions`](examples/conditions/main.tf) has one of each. Work in your copy:

```bash
cd ~/tf-exercises/testing-lab/conditions
terraform init
```

### Precondition

```hcl
precondition {
  condition     = var.environment != "prod" || var.memory_mib >= 256
  error_message = "prod needs at least 256 MiB, got ${var.memory_mib}."
}
```

Read `A || B` as "not prod, or enough memory": the rule only applies to prod.

```bash
terraform plan -var environment=prod
```

```text
Error: Resource precondition failed

  on main.tf line 80, in resource "docker_container" "web":
  80:       condition     = var.environment != "prod" || var.memory_mib >= 256
    ├────────────────
    │ var.environment is "prod"
    │ var.memory_mib is 128

prod needs at least 256 MiB, got 128.
```

It failed in the plan, so nothing was changed.

### Postcondition

The digest of an image is known only after Docker has pulled it, so this rule cannot run earlier:

```hcl
postcondition {
  condition     = strcontains(self.repo_digest, "nginxinc/nginx-unprivileged@sha256:")
  error_message = "Only the unprivileged nginx image from Docker Hub is allowed, got \"${self.repo_digest}\"."
}
```

`self` is the resource that the condition belongs to.

```bash
terraform apply -var image=alpine:3.25
```

```text
Error: Resource postcondition failed
...
Only the unprivileged nginx image from Docker Hub is allowed, got "alpine@sha256:deacde40...".
```

The container was not created. But `terraform state list` shows `docker_image.web`: the image was pulled, and it stays.

> **Careful:** a postcondition stops an apply in the middle. On a running stack, a change of the image first destroys the old container,
> then fails here, and the service is down. Put a rule in a `validation` or a `precondition` whenever the value is known early enough.

### Check

```hcl
check "web_is_healthy" {
  data "http" "health" {
    url = "http://localhost:8080${var.health_path}"

    retry {
      attempts     = 3
      min_delay_ms = 500
    }

    depends_on = [docker_container.web]
  }

  assert {
    condition     = data.http.health.status_code == 200
    error_message = "${data.http.health.url} returned ${data.http.health.status_code}."
  }
}
```

The data source belongs to the check. If the request itself fails, that is a warning too, not an error.

```bash
terraform apply
terraform apply -var health_path=/missing
echo "exit code: $?"
```

```text
Warning: Check block assertion failed

  on main.tf line 100, in check "web_is_healthy":
 100:     condition     = data.http.health.status_code == 200
    ├────────────────
    │ data.http.health.status_code is 404

http://localhost:8080/missing returned 404.

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
...
exit code: 0
```

The infrastructure is as you described it, so the apply is a success. The check adds that the result does not look right.

### Three surprises

- **In the first plan**, you see `Warning: Check block assertion known after apply`. That is normal: there is nothing to call yet.
- **The data source shows up in every plan** as `data.http.health will be read during apply`, with
  `Plan: 0 to add, 0 to change, 0 to destroy`. So `terraform plan -detailed-exitcode` returns `2`, "there are changes", even if no
  resource changes. A script that uses this exit code to detect drift must look at the resources instead. The
  [guided project](guided-project/steps/05-tests-checks-and-ci.md) does that.
- **A check is not monitoring.** It runs only when somebody runs Terraform.

Clean up: `terraform destroy`.

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--where-does-the-rule-belong).

## Further reading

- [Validate your configuration](https://developer.hashicorp.com/terraform/language/validate).
