output "proxy_url" {
  value = "http://${var.host_ip}:${var.proxy_port}"
}

output "container_names" {
  value = [
    docker_container.proxy.name,
    docker_container.app.name,
    docker_container.db.name
  ]
}
