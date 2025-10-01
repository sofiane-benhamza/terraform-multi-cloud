variable "subnet" {
  description = "Creating a subnet in GCP"
  type = object({
    name       = string
    cidr_block = string
    network    = string
  })

  default = {
    name       = "frontend-subnet"
    cidr_block = "10.0.1.0/28"
    region     = "us-central1"
    network    = "dev-network"
  }
}

resource "google_compute_subnetwork" "matious" {
  name          = var.subnet.name
  ip_cidr_range = var.subnet.cidr_block
  region        = var.google.region
  network       = var.subnet.network
}
