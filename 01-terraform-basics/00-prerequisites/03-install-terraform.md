# Install Terraform and set up your editor

Install Terraform at the version the lessons use, verify that the download is genuine, and set up an editor that
understands Terraform files.

## Learning objectives

- Install Terraform 1.17.3 from the official release and verify its SHA-256 checksum.
- Optionally install OpenTofu 1.13.12 the same way.
- Set up an editor with syntax highlighting, formatting, and completion for `.tf` files.

**Self-check:** if `terraform version` already prints `Terraform v1.17.3`, skip to the editor section.

## Explanation

Terraform is a single program with no dependencies. You download a zip file, check it, and put the program on your
`PATH`. The lessons pin the version ([ADR-0005](../../docs/adr/0005-terraform-ci-checks-and-version-policy.md)) so
that your output matches the lessons. A newer 1.x version will usually work, but output may differ slightly.

Why verify the checksum? A program that manages infrastructure has a lot of power. HashiCorp publishes a SHA-256 checksum
for each release file; if the file you downloaded was changed on the way, the check fails.

| Platform | How to install |
| --- | --- |
| Linux, and Windows with WSL2 | The zip file below, inside your Linux terminal |
| macOS | Homebrew, below (best effort: not tested by the author) |

On Windows, install Terraform **inside WSL2**, not on Windows itself, so that it reaches the same Docker Engine as your
terminal and the paths in the lessons work.

## Example

### Linux and WSL2

On an Intel or AMD computer the architecture is `amd64`. On an ARM computer, replace `amd64` with `arm64` in the commands.

```bash
TERRAFORM_VERSION=1.17.3
cd /tmp
curl -sSfLO "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip"
curl -sSfLO "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_SHA256SUMS"
sha256sum --check --ignore-missing "terraform_${TERRAFORM_VERSION}_SHA256SUMS"
```

```text
terraform_1.17.3_linux_amd64.zip: OK
```

Anything other than `OK` means: stop, delete the files, and download them again. Then install the program:

```bash
unzip -o "terraform_${TERRAFORM_VERSION}_linux_amd64.zip" terraform
sudo mv terraform /usr/local/bin/
terraform version
```

```text
Terraform v1.17.3
on linux_amd64
```

If `unzip` is missing, install it first with `sudo apt-get install -y unzip`.

### macOS

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
terraform version
```

Homebrew installs the newest release, which may be newer than 1.17.3.

### Turn off the update check (optional)

Terraform contacts HashiCorp to check for new versions. To turn this off, add this line to your `~/.bashrc`:

```bash
export CHECKPOINT_DISABLE=1
```

### Optional: OpenTofu

You only need OpenTofu for the comparison lesson in [level 01](../01-beginner/05-terraform-and-opentofu.md).
The steps are the same, from OpenTofu's GitHub releases:

```bash
OPENTOFU_VERSION=1.13.12
cd /tmp
curl -sSfLO "https://github.com/opentofu/opentofu/releases/download/v${OPENTOFU_VERSION}/tofu_${OPENTOFU_VERSION}_linux_amd64.tar.gz"
curl -sSfLO "https://github.com/opentofu/opentofu/releases/download/v${OPENTOFU_VERSION}/tofu_${OPENTOFU_VERSION}_SHA256SUMS"
sha256sum --check --ignore-missing "tofu_${OPENTOFU_VERSION}_SHA256SUMS"
tar -xzf "tofu_${OPENTOFU_VERSION}_linux_amd64.tar.gz" tofu
sudo mv tofu /usr/local/bin/
tofu version
```

```text
tofu_1.13.12_linux_amd64.tar.gz: OK
OpenTofu v1.13.12
on linux_amd64
```

### Your editor

Any text editor works, but one that understands Terraform saves time:

- **Visual Studio Code** with the [HashiCorp Terraform](https://marketplace.visualstudio.com/items?itemName=HashiCorp.terraform)
  extension: highlighting, completion of resource arguments, and formatting on save. On Windows, open your WSL2 folder
  with the WSL extension so the editor uses the Terraform inside WSL2.
- If you prefer OpenTofu, the [OpenTofu extension](https://marketplace.visualstudio.com/items?itemName=OpenTofu.vscode-opentofu)
  does the same.

Turn on **format on save**: Terraform has one official style, and `terraform fmt` applies it. You will use it in every lesson.

## Exercise

Do [exercise 3](exercises/README.md#exercise-3--install-terraform).

## Further reading

- [Install Terraform](https://developer.hashicorp.com/terraform/install), official downloads.
- [Installing OpenTofu](https://opentofu.org/docs/intro/install/).
