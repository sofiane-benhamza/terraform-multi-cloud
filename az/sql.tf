variable "location" {
  type        = string
  description = "Location for all resources."
  default     = "westus"
}


variable "sql_db_name" {
  type        = string
  description = "The name of the SQL Database."
  default     = "SampleDB"
}

variable "admin_username" {
  type        = string
  description = "The administrator username of the SQL logical server."
  default     = "azureadmin"
}

variable "admin_password" {
  type        = string
  description = "The administrator password of the SQL logical server."
  sensitive   = true
  default     = "holala_zalala_1234#"
}

variable "resource_group" {
  default = "cloud-storage-shell-westeurope"
}

resource "random_pet" "azurerm_mssql_server_name" {
  prefix = "matious-core-sql"
}

variable "sql_version" {
    default = "12.0"
  
}


resource "azurerm_mssql_server" "server" {
  name                         = random_pet.azurerm_mssql_server_name.id
  resource_group_name          = var.resource_group
  location                     = var.location
  administrator_login          = var.admin_username
  administrator_login_password = var.admin_password
  version                      = var.sql_version
}

resource "azurerm_mssql_database" "db" {
  name      = var.sql_db_name
  server_id = azurerm_mssql_server.server.id
}