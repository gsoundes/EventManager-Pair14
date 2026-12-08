variable "replicas" {
  description = "Number of frontend replicas"
  type        = number
  default     = 2
}

variable "frontend_image" {
  description = "Docker image used by the frontend"
  type        = string
  default     = "douaa3/eventmanager-frontend:latest"
}

variable "api_base_url" {
  description = "Backend API URL"
  type        = string
}
