
output "app_url" {
  description = "TaskFlow frontend application URL"
  value       = "http://localhost:8088"
}

output "app_network" {
  description = "Docker network used by TaskFlow"
  value       = docker_network.app_network.name
}

output "frontend_container" {
  value = docker_container.frontend.name
}

output "backend_container" {
  value = docker_container.backend.name
}
