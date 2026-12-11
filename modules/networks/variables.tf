variable "project" {
  type        = string
  description = "Project name used for Docker resources"
}

variable "frontend_subnet" {
  type        = string
  description = "Frontend network subnet"
}

variable "backend_subnet" {
  type        = string
  description = "Backend network subnet"
}
