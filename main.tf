
module "networks" {
  source = "./modules/networks"

  project         = var.project
  frontend_subnet = var.frontend_subnet
  backend_subnet  = var.backend_subnet
}

resource "random_password" "db" {
  length  = 20
  special = false
}

resource "docker_volume" "pgdata" {
  name = "${var.project}-pgdata"

  labels {
    label = "project"
    value = var.project
  }
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name = "${var.project}-app:local"

  build {
    context = "${path.module}/app"
  }

  keep_locally = true
}

resource "docker_container" "db" {
  name    = "${var.project}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=notes",
    "POSTGRES_USER=notes",
    "POSTGRES_PASSWORD=${random_password.db.result}"
  ]

  networks_advanced {
    name    = module.networks.backend_name
    aliases = ["db"]
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  labels {
    label = "project"
    value = var.project
  }
}

resource "docker_container" "app" {
  name    = "${var.project}-app"
  image   = docker_image.app.image_id
  restart = "unless-stopped"

  env = [
    "DB_HOST=db",
    "DB_NAME=notes",
    "DB_USER=notes",
    "DB_PASSWORD=${random_password.db.result}"
  ]

  networks_advanced {
    name    = module.networks.frontend_name
    aliases = ["app"]
  }

  networks_advanced {
    name    = module.networks.backend_name
    aliases = ["app"]
  }

  labels {
    label = "project"
    value = var.project
  }

  depends_on = [docker_container.db]
}

resource "docker_container" "proxy" {
  name    = "${var.project}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name    = module.networks.frontend_name
    aliases = ["proxy"]
  }

  ports {
    internal = 80
    external = var.proxy_port
    ip       = var.host_ip
  }

  upload {
    content = templatefile("${path.module}/proxy/default.conf.tftpl", {
      app_host = "${var.project}-app"
      app_port = 5000
    })
    file       = "/etc/nginx/conf.d/default.conf"
    executable = false
  }

  labels {
    label = "project"
    value = var.project
  }

  depends_on = [docker_container.app]
}


