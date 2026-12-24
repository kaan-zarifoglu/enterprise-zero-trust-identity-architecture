provider "msgraph" {
  tenant_id                   = var.tenant_id
  client_id                   = var.graph_client_id
  client_certificate          = var.graph_client_certificate
  client_certificate_password = var.graph_certificate_password
  use_cli                     = var.graph_client_id == null ? null : false
}
