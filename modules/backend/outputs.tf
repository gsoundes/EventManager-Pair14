
output "backend_service_name" {
  description = "Name of the backend Kubernetes service"
  value       = kubernetes_service.backend.metadata[0].name
}

output "backend_service_port" {
  description = "Port exposed by the backend service"
  value       = kubernetes_service.backend.spec[0].port[0].port
}
