# Scanning for misconfigurations with Trivy

Trivy compares your code with a list of known security mistakes. You will use it, and find the edge of what it can see.

## Learning objectives

- Scan a configuration, and fix or accept each finding.
- Document an exception next to the code.
- Explain why "0 findings" does not mean "secure".

## Explanation

In `lele-docker`, you scanned images for vulnerable packages. `trivy config` does something else: it reads code, such as Terraform,
Dockerfiles, and Kubernetes manifests, and looks for dangerous settings. It does not run anything, and needs no credentials.

| Tool | Finds |
| --- | --- |
| TFLint | Code that is untidy or probably a mistake |
| Trivy | Settings that are known to be insecure |
| Your own tests | The rules of **your** project |

## Example

Trivy knows the big clouds best, so scan a storage bucket for AWS. You need no account, because nothing is created. **Do not apply this.**

```bash
mkdir -p ~/tf-exercises/scan
cd ~/tf-exercises/scan
```

`main.tf`:

```hcl
resource "aws_s3_bucket" "invoices" {
  bucket = "lele-shop-invoices"
}
```

```bash
trivy config --severity CRITICAL,HIGH --exit-code 1 .
```

Three lines of code, and five findings with severity HIGH:

| ID | Finding |
| --- | --- |
| `AWS-0086`, `AWS-0087`, `AWS-0091`, `AWS-0093` | Four settings that block public access are missing |
| `AWS-0132` | The bucket is not encrypted with a customer-managed key |

Each finding has a link that explains the risk and the fix.

### Fix

Add the missing resource, and scan again:

```hcl
resource "aws_s3_bucket_public_access_block" "invoices" {
  bucket = aws_s3_bucket.invoices.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

Only `AWS-0132` is left.

### Accept, with a reason

AWS encrypts every new bucket with its own keys. A customer-managed key gives you more control, and also a monthly cost and more work.
Not every bucket needs one. If you decide against it, write it down where the next reader looks:

```hcl
# The default encryption (SSE-S3) is enough here: no rule requires our own key.
#trivy:ignore:AWS-0132
resource "aws_s3_bucket" "invoices" {
  bucket = "lele-shop-invoices"
}
```

The exit code is now `0`. Scanners produce findings that do not fit your case. What matters is that a person decided, and that the
reason is in the review.

### What Trivy cannot see

Go back to the module from lesson 1. In your copy of `tested-module`, make the container as dangerous as possible: add
`privileged = true` to `docker_container.this` in `main.tf`. A privileged container can take over the host.

```bash
cd ~/tf-exercises/testing-lab/tested-module
trivy config --severity CRITICAL,HIGH --exit-code 1 .
```

```text
│ .              │ terraform │         0         │
```

Zero findings. Trivy has no rules for the community Docker provider, so it has nothing to say about these resources. It does not warn you
about that either.

So know what your scanner covers. For everything else, write the rule as a test:

```hcl
run "the_container_is_not_privileged" {
  command = plan

  assert {
    condition     = docker_container.this.privileged != true
    error_message = "The container must not be privileged."
  }
}
```

You will do that in the exercise. Remove `privileged` afterwards.

### In this repository

The `Scan` job runs Trivy on every pull request. An example that is insecure on purpose must be listed in
a `.trivyignore` file, with its reason.

## Exercise

Do [exercise 4](exercises/README.md#exercise-4--what-a-scan-does-not-say).

## Further reading

- [Trivy: Terraform coverage](https://trivy.dev/latest/docs/coverage/iac/terraform/).
