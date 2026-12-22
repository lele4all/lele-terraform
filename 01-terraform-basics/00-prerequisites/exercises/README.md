# Exercises — 00 Prerequisites

One exercise per lesson. Try each one before you open the solution.

## Exercise 1 — What Infrastructure as Code is

Lesson: [What Infrastructure as Code is](../01-what-is-infrastructure-as-code.md)

1. For each item, say whether it is **declarative** or **imperative**: a Bash script with `docker run` commands,
   a Compose file, a Kubernetes manifest applied with `kubectl apply`, a Terraform configuration, a list of steps in a wiki.
2. A teammate says: "We do not need Infrastructure as Code, we have a wiki page with every step." Give three problems
   the wiki does not solve.
3. Why can Terraform manage both a Docker container and, later, an AWS network, while Docker Compose cannot?

<details>
<summary>Solution</summary>

1. Bash script with `docker run`: imperative. Compose file: declarative (`docker compose up` reaches the state in the
   file). Kubernetes manifest with `kubectl apply`: declarative. Terraform configuration: declarative. Wiki steps: imperative,
   and executed by a person.
2. Any three of: nobody can prove the wiki matches what exists; repeating the steps by hand is slow and error-prone;
   changes are not reviewed before they happen; there is no history of who changed what and why; it cannot be run by a
   pipeline; running the steps twice may create duplicates.
3. Terraform talks to each system through a **provider**, a plugin for that system's API. There are providers for
   Docker, AWS, Kubernetes, and many more. Compose only knows the Docker Engine.

</details>

## Exercise 2 — What you need from lele-docker

Lesson: [What you need from lele-docker](../02-what-you-need-from-lele-docker.md)

1. Run the three check commands from the lesson. Do they all succeed?
2. Without looking anything up, write the `docker run` command that starts `nginxinc/nginx-unprivileged:1.30-alpine`
   in the background, named `check-web`, with port 8080 on your computer forwarded to port 8080 in the container.
   Open `http://localhost:8080`, then remove the container.
3. For each row of the self-check table that you could not do, write down the `lele-docker` lesson to study.

<details>
<summary>Solution</summary>

1. If `docker run` fails with `Cannot connect to the Docker daemon`, start Docker (Docker Desktop, or
   `sudo systemctl start docker` on Linux) and try again. If `git` is missing, install it as in `lele-docker`.
2. Start, check, and remove:

   ```bash
   docker run -d --name check-web -p 8080:8080 nginxinc/nginx-unprivileged:1.30-alpine
   curl -s localhost:8080 | grep title
   docker rm -f check-web
   ```

   ```text
   <title>Welcome to nginx!</title>
   check-web
   ```

   The first command prints the new container's ID.
3. There is no wrong answer; the goal is a short list. Filling the gaps first will make levels `01` and `02` much easier.

</details>

## Exercise 3 — Install Terraform

Lesson: [Install Terraform and set up your editor](../03-install-terraform.md)

1. Install Terraform 1.17.3 and check that `terraform version` prints it.
2. Simulate a tampered download: in the folder where you downloaded the zip, run `cp` to keep a copy of the zip, append
   one character to the zip with `printf 'x' >> terraform_1.17.3_linux_amd64.zip`, and run the checksum check again.
   What happens, and what would you do in real life? Restore the copy afterwards.
3. Run `terraform -help`. Which five commands does Terraform list as its main commands?

<details>
<summary>Solution</summary>

1. Follow the lesson. `terraform version` prints `Terraform v1.17.3` and your platform.
2. The check fails and returns a non-zero exit code:

   ```bash
   cp terraform_1.17.3_linux_amd64.zip terraform.zip.bak
   printf 'x' >> terraform_1.17.3_linux_amd64.zip
   sha256sum --check --ignore-missing terraform_1.17.3_SHA256SUMS
   ```

   ```text
   terraform_1.17.3_linux_amd64.zip: FAILED
   sha256sum: WARNING: 1 computed checksum did NOT match
   sha256sum: terraform_1.17.3_SHA256SUMS: no file was verified
   ```

   In real life: do not install the file. Delete it, download it again from the official site, and check again. If it
   still fails, report it. Restore the copy with `mv terraform.zip.bak terraform_1.17.3_linux_amd64.zip`.
3. `init`, `validate`, `plan`, `apply`, and `destroy`. You use all five in the next level.

</details>
