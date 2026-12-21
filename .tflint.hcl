# Shared TFLint configuration for every example in this repository (ADR-0001, ADR-0005).
# Run from the repository root: tflint --recursive --config "$(pwd)/.tflint.hcl"

config {
  # Inspect local modules too, so mistakes in module calls are found.
  call_module_type = "local"
}

# The Terraform language ruleset is bundled with TFLint, so no plugin is downloaded.
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}
