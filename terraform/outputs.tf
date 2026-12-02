output "namespace" {
  description = "Namespace the app runs in."
  value       = kubernetes_namespace_v1.app.metadata[0].name
}

output "service_name" {
  description = "Name of the Kubernetes Service in front of the app."
  value       = kubernetes_service_v1.app.metadata[0].name
}

output "port_forward_command" {
  description = "Command to reach the app from your machine."
  value       = "kubectl -n ${kubernetes_namespace_v1.app.metadata[0].name} port-forward svc/${kubernetes_service_v1.app.metadata[0].name} 8080:80"
}
