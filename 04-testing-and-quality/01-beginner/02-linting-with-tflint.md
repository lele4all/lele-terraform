# Linting with TFLint

A linter finds code that is valid, but that you will regret: a provider without a version, a variable nobody uses.

## Learning objectives

- Run TFLint, read a finding, and fix it.
- Share one configuration between many folders.
- Ignore a rule with a reason, and know when that is right.

## Explanation

`terraform validate` asks "can Terraform run this?". A linter asks "should you merge this?".

TFLint works with **rulesets**. The Terraform language ruleset is built in, and its `recommended` preset is a good start. There are
also plugins for AWS, Azure, and Google Cloud. They know, for example, which instance types exist, so they catch a typo that
`validate` accepts and `apply` would reject after ten minutes.

There is no ruleset for the Docker provider. For Docker, TFLint checks how you write Terraform, not what you run.

## Example

Use the untidy `main.tf` from [the last lesson](01-format-and-validate.md#example), before formatting:

```bash
cd ~/tf-exercises/lint
tflint --format compact
echo "exit code: $?"
```

```text
5 issue(s) found:

main.tf:23:12: Warning - Interpolation-only expressions are deprecated in Terraform v0.12.14 (terraform_deprecated_interpolation)
main.tf:3:18: Warning - Missing version constraint for provider "docker" in `required_providers` (terraform_required_providers)
main.tf:1:1: Warning - terraform "required_version" attribute is required (terraform_required_version)
main.tf:9:1: Warning - `container_name` variable has no type (terraform_typed_variables)
main.tf:13:1: Warning - variable "port" is declared but not used (terraform_unused_declarations)
exit code: 2
```

Remember that `terraform validate` said "Success!" about this file. In brackets is the name of the rule. Without
`--format compact`, TFLint also prints the code and a link to the rule's documentation.

| Finding | Why it matters |
| --- | --- |
| No provider version | A new major version can break you on any fresh `init` without a lock file |
| No `required_version` | A colleague with an old Terraform gets a strange error instead of a clear one |
| Variable without a type | `true`, `"true"`, and a list are all accepted, and fail later, far from the cause |
| Unused variable | Somebody sets it, nothing happens, and they lose an hour |

The unused `port` is the interesting one: it is a real bug. The author forgot the `ports` block.

Now run `terraform fmt`, then `tflint --format compact` again. Four findings are left: `fmt` fixed the interpolation.

### A shared configuration

TFLint reads `.tflint.hcl` in the current folder. This repository has one for all folders, [`.tflint.hcl`](../../.tflint.hcl):

```hcl
config {
  # Inspect local modules too, so mistakes in module calls are found.
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}
```

From the root of the repository:

```bash
tflint --recursive --config "$(pwd)/.tflint.hcl"
```

The full path matters: with `--recursive`, TFLint enters each folder, where a relative path would point nowhere.

### Ignoring a rule

Sometimes the rule is wrong for one line. Ignore it there, and say why:

```hcl
# Used by the platform team's wrapper script, which reads the variables of every module.
# tflint-ignore: terraform_unused_declarations
variable "cost_center" {
  type        = string
  description = "Cost center of the owning team."
}
```

Prefer this to switching the rule off for everybody in `.tflint.hcl`. An exception without a reason is a finding for your reviewer.

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--zero-findings).

## Further reading

- [TFLint documentation](https://github.com/terraform-linters/tflint/tree/master/docs/user-guide).
- [Rules of the Terraform ruleset](https://github.com/terraform-linters/tflint-ruleset-terraform/blob/main/docs/rules/README.md).
