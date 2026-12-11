resource "docker_network" "frontend" {
  name   = "${var.project}-frontend"
  driver = "bridge"

  ipam_config {
    subnet  = var.frontend_subnet
    gateway = "172.30.1.1"
  }

  labels {
    label = "project"
    value = var.project
  }
}

resource "docker_network" "backend" {
  name     = "${var.project}-backend"
  driver   = "bridge"
  internal = true

  ipam_config {
    subnet  = var.backend_subnet
    gateway = "172.30.2.1"
  }

  labels {
    label = "project"
    value = var.project
  }
}
