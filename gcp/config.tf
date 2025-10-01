variable "google" {
  type = object({
    project = string
    region = string
    cred_file_path = string
  })
 }

provider "google" {
  credentials = file(var.google.cred_file_path)
  project     = var.google.project
  region      = var.google.region  # Adjust as needed
}
