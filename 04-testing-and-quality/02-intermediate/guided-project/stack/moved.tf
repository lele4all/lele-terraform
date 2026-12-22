# Step 3 moved these resources from the flat configuration into modules.
# They have no effect on a new stack. Remove them when no state uses the old addresses.

moved {
  from = docker_volume.database
  to   = module.database.docker_volume.data
}

moved {
  from = random_password.database
  to   = module.database.random_password.this
}

moved {
  from = docker_image.postgres
  to   = module.database.docker_image.this
}

moved {
  from = docker_container.database
  to   = module.database.docker_container.this
}

moved {
  from = docker_image.catalog
  to   = module.catalog.docker_image.this
}

moved {
  from = docker_container.catalog
  to   = module.catalog.docker_container.this
}
