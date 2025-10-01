variable "db" {
  type = object({
    name                        = string
    version                     = string
    tier                        = string
    pricing_plan                = string
    deletion_protection_enabled = bool
    size                        = number
    autoresize                  = bool
    autoresize_limit            = number
    username                    = string
    password                    = string
  })
}


resource "google_sql_database_instance" "matious" {
  name             = var.db.name
  database_version = var.db.version
  region           = var.google.region
  project          = var.google.project
  root_password    = var.db.password 

  settings {
    # Second-generation instance tiers are based on the machine type.
    tier                        = var.db.tier
    pricing_plan                = var.db.pricing_plan
    deletion_protection_enabled = var.db.deletion_protection_enabled
    disk_size                   = var.db.size
    disk_autoresize             = var.db.autoresize
    disk_autoresize_limit       = var.db.autoresize ? var.db.autoresize_limit : null
  }
}

resource "google_sql_user" "users" {
  name     = var.db.username
  instance = google_sql_database_instance.matious.name
  password = var.db.password
}
