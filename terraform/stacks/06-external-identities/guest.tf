resource "azuread_invitation" "lab_guest" {
  user_display_name  = "ZT Lab B2B Guest 01"
  user_email_address = trimspace(var.guest_email_address)
  user_type          = "Guest"
  redirect_url       = "https://myapps.microsoft.com/"
}
