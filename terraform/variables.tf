variable "kubeconfig_path" {
  description = "Path to the kubeconfig file used to reach the cluster."
  type        = string
  default     = "~/.kube/config"
}

variable "kube_context" {
  description = "Kubeconfig context to use. Null means the current context."
  type        = string
  default     = null
}

variable "namespace" {
  description = "Kubernetes namespace for the app."
  type        = string
  default     = "demo"
}

variable "app_name" {
  description = "Name used for the Deployment, Service and labels."
  type        = string
  default     = "k8s-demo"
}

variable "image" {
  description = "Container image to deploy, including tag."
  type        = string
  default     = "k8s-demo:dev"
}

variable "image_pull_policy" {
  description = "IfNotPresent works with images loaded straight into a local kind cluster."
  type        = string
  default     = "IfNotPresent"
}

variable "app_version" {
  description = "Version string passed to the app (the pipeline uses the Git commit SHA)."
  type        = string
  default     = "dev"
}

variable "replicas" {
  description = "Number of app pods to run."
  type        = number
  default     = 2

  validation {
    condition     = var.replicas >= 1 && var.replicas <= 5
    error_message = "replicas must be between 1 and 5."
  }
}
