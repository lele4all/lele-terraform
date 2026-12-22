# Challenges — 02 Intermediate

## Challenge: three shops from one map

The LeLe Shop team wants a local preview of three storefronts, `books`, `games`, and `music`, each with its own page
and its own port. Today a teammate copies the same container block three times and edits names and ports by hand.
Every new storefront means another copy, and last week two of them ended up on the same port.

Write a configuration, from an empty folder, that replaces the copies.

## Requirements

1. **One variable** describes every storefront: a map from the storefront name to an object with at least its host
   `port` and its list of `products`. Its default holds the three storefronts.
2. **Zero hard-coded values** in resources: names, ports, and page content all come from the variable, locals, or
   other resources. Only the image name, the internal port `8080`, and security settings may be literals.
3. One `docker_container` block and one `local_file` block create **all** storefronts, using `for_each`.
4. Each storefront serves its own page, rendered with `templatefile`, listing its products and their count.
5. Every container is hardened like the examples in this level: read-only root file system, `/tmp` as `tmpfs`, all
   capabilities dropped, and a memory limit with swap turned off.
6. Validation rules reject a port outside 1024–65535 and two storefronts with the **same** port, with clear error
   messages.
7. An output `urls` maps each storefront name to its address.
8. All containers share a Docker network created by the configuration, so a future reverse proxy can reach them.

## Acceptance criteria

- `terraform fmt -check`, `terraform validate`, and `tflint` pass with this repository's [`.tflint.hcl`](../../../.tflint.hcl).
- `terraform apply` creates the three storefronts, and `curl` on each address in `terraform output urls` returns its
  own page.
- Adding a fourth storefront to the variable plans **only** additions: one container and one file.
- Removing `games` plans **only** the destruction of the `games` container and its file.
- A duplicate port fails during `plan`, before anything changes, with your error message.
- `tofu init && tofu plan` also works, so the code runs on OpenTofu too.
- `terraform destroy` leaves no container, network, or page behind.

Hints, if you are stuck: `values()`, `distinct()`, and `length()` can detect duplicates; a `for` expression can build
the `urls` map; [lesson 2](../02-expressions-and-functions.md) shows how to mount a rendered page.

No solution is provided. Share your configuration in
[Discussions](https://github.com/lele4all/lele-playground/discussions) if you want feedback.
