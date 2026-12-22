# Guided project: the LeLe Shop catalog as code

Rebuild the LeLe Shop catalog, the API and PostgreSQL database that you ran with Docker Compose in
[`lele-docker`](https://github.com/lele4all/lele-docker/tree/main/04-docker-compose/02-intermediate/guided-project), as Terraform code.
You start with one file, move its state to PostgreSQL, extract two modules without recreating anything, version them with Git, and finish
with tests and a CI job that applies, checks, and destroys the real stack.

## Problem statement

The catalog runs from a Compose file on one machine. Soon there will be more environments and more services, and the LeLe Shop team
asks you to describe the infrastructure as code so that:

- one command creates the whole stack, and one command removes it;
- no password is written in a file or in Git;
- two engineers cannot change the stack at the same moment, and nobody depends on a file on your laptop;
- the next service can reuse the same building blocks, with the same security rules;
- every change is tested against a real stack before it is merged.

The application must not change: you use the image that `lele-docker` publishes, by version and digest.

## What you will build

| Folder | Contents |
| --- | --- |
| [`flat/`](flat/main.tf) | The starting point: the whole stack in one file |
| [`state-backend/`](state-backend/main.tf) | A PostgreSQL container that stores Terraform state |
| [`modules/database`](modules/database/README.md) | PostgreSQL with a generated password and a named volume |
| [`modules/service`](modules/service/README.md) | A hardened container for any HTTP service |
| [`stack/`](stack/main.tf) | The final root module: networks, two module calls, a health check |
| [`ci/end-to-end.sh`](ci/end-to-end.sh) | Applies, checks, and destroys the stack, in CI and on your computer |

## Steps

| # | Step | Time |
| --- | --- | --- |
| 1 | [The stack in one file](steps/01-the-stack-in-one-file.md) | 1 h 30 min |
| 2 | [Remote state](steps/02-remote-state.md) | 45 min |
| 3 | [Extract the modules](steps/03-extract-the-modules.md) | 1 h 30 min |
| 4 | [Version a module](steps/04-version-a-module.md) | 45 min |
| 5 | [Tests, checks, and CI](steps/05-tests-checks-and-ci.md) | 1 h |

Then try the challenge: [a second environment](../challenges/README.md) (about 2 hours).

## How to run

You need Terraform and Docker, `jq` and `curl`, and about 1 GB of free memory. Ports 8000 and 5433 must be free. Stop the Compose
version of the catalog first.

To learn, follow the steps. To see the finished result, run this in this folder:

```bash
cd 04-testing-and-quality/02-intermediate/guided-project
terraform -chdir=state-backend init
terraform -chdir=state-backend apply
export PG_CONN_STR="$(terraform -chdir=state-backend output -raw conn_str)"
terraform -chdir=stack init
terraform -chdir=stack apply
```

## Expected results

- The apply ends with `8 added` and `url = "http://localhost:8000"`, after both containers are healthy.
- `curl http://localhost:8000/health` returns `{"status":"ok","version":"1.0.0"}`.
- `curl http://localhost:8000/products` returns the LeLe mug, sticker pack, and hoodie.
- The next `terraform plan` ends with `Plan: 0 to add, 0 to change, 0 to destroy.`
- `terraform test` passes in both modules without Docker.
- `./ci/end-to-end.sh` ends with `Everything passed, and nothing is left.` Destroy your own stack first: it uses the same names.

## Cleanup

The order matters: the stack needs its state to be destroyed.

```bash
terraform -chdir=stack destroy
terraform -chdir=state-backend destroy
```

This deletes the volumes too, with all data.

## Architecture

### Context

```mermaid
flowchart LR
    client["Shopper or engineer<br/>[Person]"]
    engineer["Platform engineer<br/>[Person]"]
    catalog["LeLe Shop catalog<br/>[Software system]<br/>lists and adds products"]
    tf["Terraform<br/>[Tool]<br/>creates and checks the stack"]
    ghcr["GitHub Container Registry<br/>[External system]<br/>lele-docker publishes the image"]
    ci["GitHub Actions<br/>[External system]<br/>applies, checks, destroys"]

    client -- "HTTP" --> catalog
    engineer -- "plan and apply" --> tf
    ci -- "end-to-end.sh" --> tf
    tf -- "manages" --> catalog
    catalog -- "image pinned by digest" --> ghcr
```

### Containers

```mermaid
flowchart LR
    client["Client<br/>[curl or browser]"]
    subgraph stack["Root module: stack"]
        subgraph service["module.catalog (modules/service)"]
            api["lele-catalog-api<br/>[FastAPI, port 8000]"]
        end
        subgraph database["module.database (modules/database)"]
            db["lele-catalog-db<br/>[PostgreSQL 18]"]
            volume[("lele-catalog-db-data<br/>[Docker volume]")]
            password["random_password<br/>[in state only]"]
        end
        health["check: catalog_is_healthy<br/>[GET /health]"]
    end

    client -- "HTTP, 127.0.0.1:8000" --> api
    health -- "HTTP" --> api
    api -- "SQL" --> db
    db --> volume
    password -. "client_env" .-> api
    password -. "env" .-> db
```

### Deployment

```mermaid
flowchart TB
    subgraph computer["Your computer, or a GitHub Actions runner"]
        tf["Terraform CLI"]
        subgraph docker["Docker Engine"]
            state["lele-state-db<br/>PostgreSQL, 127.0.0.1:5433"]
            subgraph public["Network lele-catalog-public"]
                port["Published port<br/>127.0.0.1:8000"]
            end
            api["lele-catalog-api<br/>on both networks"]
            subgraph data["Network lele-catalog-data, internal"]
                db["lele-catalog-db<br/>no published port"]
            end
        end
    end

    tf -- "state and lock" --> state
    tf -- "Docker API" --> docker
    port --> api
    api --> db
```

## Engineering Decisions

| Decision | Why | Trade-off |
| --- | --- | --- |
| Reuse the `lele-docker` image, pinned by tag **and** digest ([ADR-0012](https://github.com/lele4all/lele-playground/blob/main/docs/adr/0012-sharing-application-images-between-repositories.md)) | Every apply runs the bytes that were tested. | A new version of the image needs a pull request here, which CI tests first. |
| Two modules, and networks in the root module | The modules know nothing about each other, so the next service reuses `service` without a database. The root module shows who can talk to whom. | The root module has to connect them with `network_names` and `env`. |
| The modules contain the security rules, not options for them | Nobody can forget `read_only` or publish the database. Tests protect the rules. | A service that must write to its disk needs a change in the module, and a discussion. That is intended. |
| A generated password in Terraform state | Nobody types it, and it is not in Git. | State contains it in plain text, and `docker inspect` shows it. State access must be limited. Production reads the password from a secret manager. |
| State in PostgreSQL, created by a small configuration with local state | It gives you locking on your own computer, with no cloud account. | `state-backend` has local state itself: something must come first. If you lose that file, you delete the container by hand. |
| `wait = true` with the containers' health checks | The API starts only after the database is ready, and `apply` fails if a service never gets healthy. | An apply takes a few seconds longer. |
| `init.sql` is uploaded into the container, not mounted | A bind mount needs an absolute path on the Docker host, and breaks when a colleague has another folder. | Changing the file replaces the database container, and PostgreSQL ignores the new script on a volume with data. Use a migration tool for schema changes. |
| The health check is a `check` block, so a warning | A slow API should not mark an infrastructure change as failed. | People ignore warnings. The CI script turns this one into an error. |
| Modules are called by local path | Modules and stack change together in this repository, in one pull request. | No independent versions. Step 4 shows the change to Git tags, for modules that are shared between repositories. |

The decision to build this project is [ADR-0004](../../../docs/adr/0004-guided-project-local-stack-as-code.md).

## Limitations and future improvements

- **One machine.** Docker on one host has no failover and no rolling update: replacing the API means a few seconds of downtime. The
  Kubernetes version of this project is in
  [`lele-kubernetes`](https://github.com/lele4all/lele-kubernetes/tree/main/05-packaging-and-delivery/02-intermediate/guided-project).
- **No backups.** `terraform destroy` deletes the data. In production, add `prevent_destroy` to the volume, and test a restore.
- **No TLS.** The API is reachable from your computer only. A public one needs a reverse proxy with a certificate.
- **CI tests, but does not deploy.** Plan on a pull request and apply after a merge are planned for topic `05-delivery-workflows`.
- **No policy checks.** Company rules for every configuration, with OPA and Conftest, are planned for level `03-advanced`.

## Interview Talking Points

- **"How do you refactor Terraform without downtime?"** I moved a running stack from one file to two modules. Without `moved` blocks, the
  plan wanted to destroy six resources, the database volume among them. With them: 0 to add, 0 to change, 0 to destroy.
- **"How do you test infrastructure code?"** In layers. Formatting, validation, and linting take seconds. Mocked unit tests protect the
  logic and the security rules. One end-to-end job creates the real stack, uses it like a customer, and destroys it.
- **"Your scanner is green. Are you secure?"** Trivy has no rules for the Docker provider, so I wrote mine as tests: no published database
  port, no privileged container, read-only file system.
- **"Where are your secrets?"** Terraform generates the password. It is marked as sensitive, but it is in the state, so I protect the state
  like a password. The next step is a secret manager.
- **"How do you detect drift?"** `plan -detailed-exitcode` is the usual answer. I learned that a data source inside a `check` block makes it
  report changes on every run, so I read the plan as JSON and count changed resources.
- **"How do you decide what becomes a module?"** I look for a purpose that fits in one sentence, and rules that must always hold. The
  networks stayed outside, because they describe how this application is connected.
