
resource "kubernetes_persistent_volume_claim" "backend_storage" {
  metadata {
    name = "sqlite-pvc"
  }

  spec {
    access_modes = ["ReadWriteOnce"]

    resources {
      requests = {
        storage = "1Gi"
      }
    }
  }
}

resource "kubernetes_deployment" "backend" {
  metadata {
    name = "backend-deployment"

    labels = {
      app = "backend"
    }
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "backend"
      }
    }

    template {
      metadata {
        labels = {
          app = "backend"
        }
      }

      spec {
        automount_service_account_token = false
        enable_service_links            = false

        security_context {
          run_as_non_root = true
          run_as_user     = 1000
          fs_group        = 1000
        }

        container {
          name              = "backend"
          image             = var.backend_image
          image_pull_policy = "Always"

          port {
            container_port = 8000
          }

          liveness_probe {
            http_get {
              path = "/events/"
              port = 8000
            }

            initial_delay_seconds = 5
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/events/"
              port = 8000
            }

            initial_delay_seconds = 3
            period_seconds        = 5
          }

          volume_mount {
            name       = "sqlite-storage"
            mount_path = "/app/data"
          }

          resources {
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
          }
        }

        volume {
          name = "sqlite-storage"

          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim.backend_storage.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "backend" {
  metadata {
    name = "backend-service"
  }

  spec {
    selector = {
      app = "backend"
    }

    port {
      port        = 8000
      target_port = 8000
    }

    type = "ClusterIP"
  }
}
