# Lifecycle rules and `terraform_data`

Change Terraform's default behavior for one resource: protect it from deletion, ignore changes made by others, replace
it when something else changes, or create the new copy before deleting the old one.

## Learning objectives

- Use the four `lifecycle` arguments and explain when each one helps.
- Use the built-in `terraform_data` resource to store a value and trigger replacements.
- Recognize when a lifecycle rule hides a real problem.

## Explanation

```hcl
lifecycle {
  prevent_destroy       = true
  ignore_changes        = [labels]
  replace_triggered_by  = [terraform_data.release]
  create_before_destroy = true
}
```

| Argument | What it does | Typical use |
| --- | --- | --- |
| `prevent_destroy` | Any plan that would destroy the resource fails | Databases, volumes with data, DNS zones |
| `ignore_changes` | Differences in the listed attributes are not planned | Values another tool or team changes, such as tags or an autoscaled size |
| `replace_triggered_by` | Replaces this resource when a referenced resource or attribute changes | Restart something when a configuration version changes |
| `create_before_destroy` | On replacement, creates the new object before destroying the old one | Avoid downtime, when the provider allows two copies at once |

Some warnings:

- `prevent_destroy` does not stop someone from **deleting the block** from the configuration: then the rule is gone too.
- `ignore_changes` hides drift. Use it for attributes you have decided not to manage, never to silence a plan you do
  not understand.
- `create_before_destroy` fails when two copies cannot exist at the same time, for example a container with a fixed
  `name` or a fixed host port, as in this example.

### `terraform_data`

`terraform_data` is a resource built into Terraform (and OpenTofu): it needs no provider. It stores the value of
`input` in state and exposes it as `output`. Use it as a "version number" that other resources can watch with
`replace_triggered_by`, or with `triggers_replace` to replace itself. It replaces the older `null_resource`, which
needed the `null` provider.

## Example

[`examples/lifecycle/`](examples/lifecycle/) runs nginx with a release label. Raising the release must restart the
container with a fresh file system, and labels added by another team must be left alone.

```bash
cd 01-terraform-basics/02-intermediate/examples/lifecycle
terraform init
terraform apply
terraform plan -var release=2
```

```text
  # docker_container.web will be replaced due to changes in replace_triggered_by
...
  # terraform_data.release will be updated in-place
  ~ resource "terraform_data" "release" {
      ~ input  = "1" -> "2"
      ~ output = "1" -> (known after apply)
...
Plan: 1 to add, 1 to change, 1 to destroy.
```

The reason for the replacement is in the plan. Apply it and check the label:

```bash
terraform apply -var release=2
docker inspect --format '{{index .Config.Labels "org.lele.release"}}' lele-web
```

```text
2
```

The label is `2`, even though `labels` are ignored: `ignore_changes` only stops **updates**. A new object is always
created with the values in the configuration.

### Without the lifecycle rules

Comment out both rules and see how Terraform behaves without them:

- Without `replace_triggered_by`, `-var release=2` plans only `terraform_data.release will be updated in-place`: the
  container keeps running, because its label change is ignored.
- Without `ignore_changes` either, the label change itself forces replacement: `- labels { # forces replacement`.
  Docker cannot change the labels of a container.

### `prevent_destroy`

Add `prevent_destroy = true` to the `lifecycle` block and run `terraform destroy`:

```text
Error: Instance cannot be destroyed

  on main.tf line 34:
  34: resource "docker_container" "web" {

Resource docker_container.web has lifecycle.prevent_destroy set, but the plan
calls for this resource to be destroyed. To avoid this error and continue
with the plan, either disable lifecycle.prevent_destroy or reduce the scope
of the plan using the -target option.
```

Nothing was destroyed. Remove the line, restore the other rules, and run `terraform destroy -var release=2`.

## Exercise

Do [exercise 5](exercises/README.md#exercise-5--lifecycle-rules-and-terraform_data).

## Further reading

- [The `lifecycle` meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle).
- [The `terraform_data` resource](https://developer.hashicorp.com/terraform/language/resources/terraform-data).
