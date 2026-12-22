# What you need from lele-docker

Terraform in this repository manages Docker containers, networks, and volumes on your own computer. That keeps every
lesson free and local, but it means you need the container basics first.

## Learning objectives

- Check the Docker, Git, and terminal skills that the lessons assume.
- Find the `lele-docker` lesson that fills each gap.

## Explanation

You do not need to be a Docker expert. You need to recognize what Terraform creates for you, and to check it with the
Docker CLI. Use this table as a self-check: if you can do everything in the left column, continue to the next lesson.

| You should be able to | If not, study |
| --- | --- |
| Use a terminal: move between folders, create and remove files, read command output | [`01-containers/00-prerequisites`](https://github.com/lele4all/lele-docker/tree/main/01-containers/00-prerequisites), terminal basics |
| Clone a repository, commit, and push a branch | The Git lessons in the same folder |
| Run a container with `docker run`, publish a port, list and remove containers | [`01-containers/01-beginner`](https://github.com/lele4all/lele-docker/tree/main/01-containers/01-beginner) |
| Explain image tags and digests, and why `latest` is a bad idea | [`02-images`](https://github.com/lele4all/lele-docker/tree/main/02-images) |
| Create a user-defined network and a named volume | [`03-networking-and-storage`](https://github.com/lele4all/lele-docker/tree/main/03-networking-and-storage) |
| Read a Compose file with two services, a network, and a volume | [`04-docker-compose`](https://github.com/lele4all/lele-docker/tree/main/04-docker-compose) |
| Explain why a container should run as non-root, with a read-only file system | [`05-container-security`](https://github.com/lele4all/lele-docker/tree/main/05-container-security) |

Why these matter here:

- Every Terraform resource in levels `01` and `02` has a Docker equivalent you already know. When Terraform creates
  a `docker_container`, you check it with `docker ps`, just as before.
- The examples keep the security habits from `lele-docker`: non-root images, read-only root file systems, dropped Linux
  capabilities, and memory limits. Terraform does not make insecure settings safe; it only makes them repeatable.
- The guided project at the end of the first milestone rebuilds the LeLe Shop Compose stack from `lele-docker` with
  Terraform, so you will compare the two tools on a stack you know.

## Example

Three commands that should all work before you go on:

```bash
docker run --rm alpine:3.25 echo ok
```

```text
ok
```

```bash
docker network create lele-check && docker network rm lele-check
```

```text
490062ebcec94101a8e879b9b863339c8e61ee159b3c74a66b060a845b28a873
lele-check
```

The long ID will differ on your computer.

```bash
git --version
```

```text
git version 2.43.0
```

Any recent Git version works.

## Exercise

Do [exercise 2](exercises/README.md#exercise-2--what-you-need-from-lele-docker).

## Further reading

- [`lele-docker`](https://github.com/lele4all/lele-docker), the repository these lessons build on.
