
terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.35"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

module "backend" {
  source = "./modules/backend"

  backend_image = "soundes123/eventmanager-backend:latest"
}

output "backend_service_name" {
  value = module.backend.backend_service_name
}

output "backend_service_port" {
  value = module.backend.backend_service_port
}
