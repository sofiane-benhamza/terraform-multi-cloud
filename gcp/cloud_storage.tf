variable "bucket" {
  type = object({
    name                     = string
    location                 = string
    public_access_prevention = string
    cors                     = list(string)
    methods                  = list(string)
  })
}


resource "google_storage_bucket" "static-site" {
  project                  = var.google.project
  name                     = var.bucket.name
  location                 = var.bucket.location
  force_destroy            = true
  public_access_prevention = var.bucket.public_access_prevention

  uniform_bucket_level_access = true


  cors {
    origin          = var.bucket.cors
    method          = var.bucket.methods
    response_header = ["*"]
    max_age_seconds = 3600
  }
}
