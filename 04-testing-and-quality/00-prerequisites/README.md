# 00 — Prerequisites

Check that you have what this topic needs, and install two tools: TFLint and Trivy.

## Learning objectives

- Confirm that you can write, refactor, and modularize a configuration.
- Install TFLint and Trivy at pinned versions, with verified checksums.

## Expected outcome

You can answer "yes" to every row of the self-check, and `tflint --version` and `trivy --version` print the versions below.

## Estimated time

15 minutes.

## Self-check

| Can you... | If not, study |
| --- | --- |
| Write a variable with a type and a validation? | [Input variables and outputs](../../01-terraform-basics/01-beginner/04-variables-and-outputs.md) |
| Explain when a value is "known after apply"? | [Dependencies](../../01-terraform-basics/02-intermediate/04-dependencies.md) |
| Keep state in PostgreSQL, and move resources with `moved`? | [02 — State, intermediate](../../02-state/02-intermediate/README.md) |
| Write a module, and call it from a root module? | [Writing your first module](../../03-modules/02-intermediate/01-writing-your-first-module.md) |
| Pin a module to a Git tag? | [Module sources and versions](../../03-modules/02-intermediate/03-module-sources-and-git-versions.md) |

The guided project at the end uses all of them.

## Install the tools

On an ARM computer, replace `amd64` with `arm64` for TFLint, and `Linux-64bit` with `Linux-ARM64` for Trivy. On macOS,
`brew install tflint trivy` works too (best effort: not tested by the author).

### TFLint

```bash
TFLINT_VERSION=0.66.0
cd /tmp
curl -sSfLO "https://github.com/terraform-linters/tflint/releases/download/v${TFLINT_VERSION}/tflint_linux_amd64.zip"
curl -sSfL -o tflint_checksums.txt "https://github.com/terraform-linters/tflint/releases/download/v${TFLINT_VERSION}/checksums.txt"
sha256sum --check --ignore-missing tflint_checksums.txt
```

```text
tflint_linux_amd64.zip: OK
```

```bash
unzip -o tflint_linux_amd64.zip tflint
sudo mv tflint /usr/local/bin/
tflint --version
```

```text
TFLint version 0.66.0
+ ruleset.terraform (0.17.0-bundled)
```

### Trivy

```bash
TRIVY_VERSION=0.77.0
cd /tmp
curl -sSfLO "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_Linux-64bit.tar.gz"
curl -sSfLO "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_checksums.txt"
sha256sum --check --ignore-missing "trivy_${TRIVY_VERSION}_checksums.txt"
```

```text
trivy_0.77.0_Linux-64bit.tar.gz: OK
```

```bash
tar -xzf "trivy_${TRIVY_VERSION}_Linux-64bit.tar.gz" trivy
sudo mv trivy /usr/local/bin/
trivy --version
```

```text
Version: 0.77.0
```

If a check does not say `OK`, delete the files and download them again.

## Next

[01 — Beginner](../01-beginner/README.md)
