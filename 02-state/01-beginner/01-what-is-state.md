# What state is, and why Terraform needs it

See how Terraform remembers what it created, and what happens when that memory is lost.

## Learning objectives

- Explain what the state file maps, and the three things a plan compares.
- Recognize `serial` and `lineage`, and say what they are for.
- Predict what Terraform does when the state is missing.

## Explanation

Your configuration says `docker_network.shop`. Docker knows a network with the ID `581da9528932...`. Something has to
connect the two. That is **state**: a record that maps each resource **address** in your code to one **real object**,
with the attributes Terraform last saw.

```mermaid
flowchart LR
    code["Configuration<br/>docker_network.shop"]
    state["State<br/>docker_network.shop = 581da9528932"]
    real["Docker<br/>network 581da9528932"]
    code -- "what you want" --> plan((plan))
    state -- "what Terraform manages" --> plan
    real -- "what exists now" --> plan
```

A plan compares all three. State answers questions the other two cannot:

| Question | Why state is needed |
| --- | --- |
| Which real network is `docker_network.shop`? | Docker knows nothing about Terraform addresses |
| You deleted a block. What must be destroyed? | The code no longer mentions it; only state does |
| Does this container belong to Terraform, or did someone create it by hand? | If it is not in state, Terraform leaves it alone |

By default, state is a JSON file called `terraform.tfstate` in the folder where you run Terraform. This is the
**local backend**. Level `02` moves it to a shared place.

## Example

```bash
cd 02-state/01-beginner/examples/state-basics
terraform init
terraform apply
```

```text
Apply complete! Resources: 4 added, 0 changed, 0 destroyed.

Outputs:

api_key = <sensitive>
url = "http://localhost:8080"
```

The configuration creates a network, an image, a container, and a generated password. Look at the top of the state:

```bash
head -5 terraform.tfstate
```

```text
{
  "version": 4,
  "terraform_version": "1.17.3",
  "serial": 5,
  "lineage": "6830d35f-c271-748c-d4ef-15cf80658210",
```

| Field | Meaning |
| --- | --- |
| `version` | Version of the file **format** |
| `serial` | Counter that grows when the state is written. A higher number is a newer state |
| `lineage` | ID created with the first state. Two states with different lineages are not versions of the same one |

Terraform uses `serial` and `lineage` to refuse to overwrite a newer or an unrelated state by mistake.

Further down, each resource has its address, its provider, and its attributes. This is the network, shortened:

```json
{
  "mode": "managed",
  "type": "docker_network",
  "name": "shop",
  "instances": [
    {
      "attributes": {
        "driver": "bridge",
        "id": "581da9528932f6207d351c62a0492f8707bd7939802b1a29636bd274f1ef385f",
        "name": "lele-shop"
      }
    }
  ]
}
```

### Lose the state

Move the file away, as if someone had deleted it, and plan:

```bash
mv terraform.tfstate /tmp/saved.tfstate
terraform plan
```

```text
  # docker_container.web will be created
  # docker_image.web will be created
  # docker_network.shop will be created
  # random_password.api_key will be created
Plan: 4 to add, 0 to change, 0 to destroy.
```

The containers are still running, but Terraform has forgotten them. It wants to create everything again. If you
apply, Docker refuses:

```text
Error: Unable to create network: Error response from daemon: network with name lele-shop already exists
```

Here the name conflict stopped you. In a cloud, many resources have no unique name, and you would get a **second**
copy, and a second bill.

Put the state back:

```bash
rm -f terraform.tfstate
mv /tmp/saved.tfstate terraform.tfstate
terraform plan
```

```text
No changes. Your infrastructure matches the configuration.
```

### Remove a block

Delete the `random_password` resource and the `api_key` output from `main.tf`, and plan:

```text
  # random_password.api_key will be destroyed
  # (because random_password.api_key is not in configuration)
...
Plan: 0 to add, 0 to change, 1 to destroy.
```

Only state could tell Terraform that this resource ever existed. Undo the edit with `git checkout main.tf`, and leave
the stack running for the next lesson.

### Two rules

1. **Never edit the state file by hand.** Use Terraform's commands and the `import`, `moved`, and `removed` blocks
   from level `02`.
2. **Never commit it to Git.** Git does not lock it, so two people can apply from different versions, and it contains
   secrets, as [lesson 3](03-state-and-secrets.md) shows.

## Exercise

Do [exercise 1](exercises/README.md#exercise-1--what-state-is).

## Further reading

- [State](https://developer.hashicorp.com/terraform/language/state), in the Terraform documentation.
- [Purpose of Terraform state](https://developer.hashicorp.com/terraform/language/state/purpose).
