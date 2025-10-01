variable "network" {
  description = "Creating a network in GCP"
  type = object({
    name         = string
    cidr_block   = string
    auto_create_subnets = bool
  })


}

resource "google_compute_network" "matious" {
  project                 = var.google.project
  name                    = var.network.name
  auto_create_subnetworks = var.network.auto_create_subnets
}

resource "google_compute_subnetwork" "matious-main-subnet" {
  project       = var.google.project
  name          = var.network.name
  ip_cidr_range = var.network.cidr_block
  region        = var.google.region
  network       = google_compute_network.matious.name
}
