variable "project" {
  type        = string
  default     = "notes"
  description = "Project label"
}

variable "proxy_port" {
  type        = number
  default     = 8080
  description = "Host port for the proxy"

  validation {
    condition     = var.proxy_port >= 1024 && var.proxy_port <= 65535
    error_message = "proxy_port must be between 1024 and 65535."
  }
}

variable "frontend_subnet" {
  type    = string
  default = "172.30.1.0/24"
}

variable "backend_subnet" {
  type    = string
  default = "172.30.2.0/24"
}

variable "docker_host" {
  type        = string
  default     = "unix:///var/run/docker.sock"
  description = "Docker daemon connection"
}

variable "host_ip" {
  type    = string
  default = "192.168.56.20"
}


