output "guest_object_id" {
  description = "Directory object ID of the lab guest."
  value       = azuread_invitation.lab_guest.user_id
  sensitive   = true
}

output "guest_redeem_url" {
  description = "Private invitation redemption URL for the lab guest."
  value       = azuread_invitation.lab_guest.redeem_url
  sensitive   = true
}
