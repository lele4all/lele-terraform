# The LeLe Shop catalog and its database, built from two modules.
# Guided project: 04-testing-and-quality/02-intermediate/guided-project/README.md

# The API's published port lives here.
resource "docker_network" "public" {
  name = "lele-catalog-public"
}

# internal: no route to or from outside Docker. Only the API can reach the database.
resource "docker_network" "data" {
  name     = "lele-catalog-data"
  internal = true
}

module "database" {
  source = "../modules/database"

  name         = "lele-catalog-db"
  network_name = docker_network.data.name
  database     = "catalog"
  init_sql     = file("${path.module}/../db/init.sql")
}

module "catalog" {
  source = "../modules/service"

  name          = "lele-catalog-api"
  image         = var.catalog_image
  external_port = var.api_port
  network_names = [docker_network.public.name, docker_network.data.name]
  env           = module.database.client_env
}

# Runs on every plan and apply. A failure is a warning.
check "catalog_is_healthy" {
  data "http" "health" {
    url = "${module.catalog.url}/health"

    retry {
      attempts     = 3
      min_delay_ms = 1000
    }

    depends_on = [module.catalog]
  }

  assert {
    condition     = data.http.health.status_code == 200
    error_message = "${data.http.health.url} returned ${data.http.health.status_code}: ${data.http.health.response_body}"
  }
}
