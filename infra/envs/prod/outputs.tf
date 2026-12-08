output "site_url" {
  value = "https://${azurerm_static_web_app.cv.default_host_name}"
}

output "deployment_token" {
  value     = azurerm_static_web_app.cv.api_key
  sensitive = true
}