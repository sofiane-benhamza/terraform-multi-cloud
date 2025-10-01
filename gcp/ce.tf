variable "compute_engine" {
  description = "Describe your custom compute engine configuration"
  type = object({
    name               = string
    size               = string
    zone               = string
    network            = string
    subnet             = string
    startup_script     = string
    auto_assign_public = bool
    disk_size_gb       = number # New variable for disk size in GB
  })
}


resource "random_string" "example" {
  length  = 3  # Adjust the length as needed
  special = false
  upper   = false
  override_special = "abcdefghijklmnop"
}


resource "google_compute_address" "static" {
  count = var.compute_engine.auto_assign_public ? 1 : 0
  name = "matiousipv4${random_string.example.result}"
}



resource "google_compute_instance" "custom_subnet" {
  project      = var.google.project  # Specify the project here
  name         = var.compute_engine.name
  machine_type = var.compute_engine.size
  zone         = var.compute_engine.zone


  boot_disk {
    initialize_params {
      image = "ubuntu-minimal-2210-kinetic-amd64-v20230126" # Default image
      size  = var.compute_engine.disk_size_gb               # Use specified disk size in GB
    }
  }

  network_interface {
    network    = var.compute_engine.network
    subnetwork = var.compute_engine.subnet
    access_config {
      // Auto-assign a public IP if specified
      nat_ip = var.compute_engine.auto_assign_public ? google_compute_address.static[0].address : null
    }
  }

  // Include the startup script if provided
  metadata_startup_script = var.compute_engine.startup_script != "" ? var.compute_engine.startup_script : null
}
