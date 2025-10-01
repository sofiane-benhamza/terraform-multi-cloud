variable "azure_web_app_api_key" {
  type = string

}
# GITHUB
variable "github" {
  type = object({
    username   = string
    repository = string
    branch     = string
    token      = string
    output_location = string
  })
}


locals {
  api_token_var = "AZURE_STATIC_WEB_APPS_API_TOKEN"
}

provider "github" {
  token = var.github.token
  owner = var.github.username
}

resource "github_actions_secret" "test" {
  repository      = var.github.repository
  secret_name     = local.api_token_var
  plaintext_value = var.azure_web_app_api_key
  #plaintext_value = azurerm_static_web_app.matious.api_key
}


resource "github_repository_file" "foo" {
  repository = var.github.repository
  branch     = var.github.branch
  file       = ".github/workflows/azure-static-web-app.yml"
  content = templatefile("./deploy-static-web-app.tpl",
    {
      app_location    = "/"
      api_location    = "api"
      output_location = var.github.output_location
      api_token_var   = local.api_token_var
    }
  )
  commit_message      = "Workflow (by matious)"
  commit_author       = "matious"
  commit_email        = "contact@matious.com"
  overwrite_on_create = true
}