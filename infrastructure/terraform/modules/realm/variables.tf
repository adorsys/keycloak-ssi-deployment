variable "realm" {
  description = "Keycloak realm name"
  type        = string
}

variable "pre_authorized_code_lifespanS" {
  description = "Pre-authorized code lifespan in seconds"
  type        = string
}

variable "status_list_server_url" {
  description = "URL of the status list server"
  type        = string
}

variable "status_list_mandatory" {
  description = "Fail credential issuance when publishing its status to the Status List server fails"
  type        = bool
}

variable "status_list_token_issuer_prefix" {
  description = "Stable prefix for the Token Status List issuer identifier; empty lets the plugin generate and persist one"
  type        = string
}

variable "admin_password" {
  description = "Keycloak admin password"
  type        = string
  sensitive   = true
}

variable "keycloak_url" {
  description = "Keycloak URL"
  type        = string
}

variable "oid4vp_login_enabled" {
  description = "Configure OID4VP wallet login for this realm."
  type        = bool
}

variable "oid4vp_authentication_profiles" {
  description = "Optional JSON array of OID4VP authentication profiles. Empty uses the legacy single-credential configuration."
  type        = string
}

variable "oid4vci_presentation_during_issuance" {
  description = "Enable the OID4VCI presentation-during-issuance capability for this realm."
  type        = bool
  default     = false
}

variable "oid4vp_credential_types" {
  description = "Comma-separated list of credential types accepted by the OID4VP authenticator"
  type        = string
}

variable "oid4vp_require_nbf_claim" {
  description = "Require the nbf time claim in presented SD-JWT credentials"
  type        = string
}

variable "oid4vp_require_exp_claim" {
  description = "Require the exp time claim in presented SD-JWT credentials"
  type        = string
}

variable "oid4vp_holder_binding_proof_max_age" {
  description = "Maximum accepted age in seconds for holder-binding proofs"
  type        = string
}

variable "oid4vp_enforce_revocation_status" {
  description = "Reject credentials marked invalid by the Token Status List mechanism"
  type        = string
}

variable "oid4vp_allow_missing_status_claim" {
  description = "Allow credentials without a status claim when revocation enforcement is enabled"
  type        = string
}

variable "oid4vp_status_list_trust_material_idps" {
  description = "Optional comma-separated trust-material identity-provider aliases for Status List JWT x5c validation"
  type        = string
}

variable "oid4vp_response_mode" {
  description = "Response mode for the OID4VP authenticator"
  type        = string
}

variable "oid4vp_request_uri_method" {
  description = "HTTP method wallets use to dereference request_uri"
  type        = string
}

variable "oid4vp_custom_url_scheme" {
  description = "Custom wallet URL scheme for authorization request links"
  type        = string
}

variable "oid4vp_client_identifier_prefix" {
  description = "Client identifier prefix for the OID4VP authenticator"
  type        = string
}

variable "oid4vci_issuer_registration_certificate" {
  description = "Issuer registration certificate JWT published in issuer_info."
  type        = string
  sensitive   = true
}

variable "oid4vp_access_certificate" {
  description = "Base64 DER access certificate for the OID4VP authenticator"
  type        = string
  sensitive   = true
}

variable "oid4vp_registration_certificate" {
  description = "Registration certificate JWT for the OID4VP authenticator"
  type        = string
  sensitive   = true
}

variable "oid4vp_transaction_data" {
  description = "Optional comma-separated or newline-separated base64url-encoded transaction_data objects"
  type        = string
  sensitive   = true
}

variable "oid4vp_verifier_info" {
  description = "Optional JSON array of verifier_info objects"
  type        = string
  sensitive   = true
}

variable "oid4vp_require_cryptographic_holder_binding" {
  description = "Require cryptographic holder binding for presented credentials"
  type        = string
}

variable "oid4vp_verify_issuer_claim" {
  description = "Require the SD-JWT iss claim to match the realm issuer URL"
  type        = string
}

variable "oid4vp_fallback_to_iso_spec_session_transcript" {
  description = "Allow an ISO-spec session transcript fallback when OpenID4VP mDoc verification fails"
  type        = string
}

variable "oid4vp_login_theme" {
  description = "Login theme for the realm (set to keycloak.v2+oid4vp for OID4VP support)"
  type        = string
  default     = "keycloak.v2+oid4vp"
}

variable "status_list_enabled" {
  description = "Enable or disable the status list for the realm"
  type        = bool
}

variable "oid4vci_display" {
  description = "Issuer root display metadata as JSON array string for realm attribute oid4vci.display"
  type        = string
  default     = ""
}

variable "oid4vci_signed_metadata_alg" {
  description = "Signature algorithm used for Signed Credential Issuer Metadata (realm attribute oid4vci.signed_metadata.alg)"
  type        = string
  default     = ""
}

variable "oid4vci_allow_proof_iss_mismatch" {
  description = "Whether to enable the temporary German-wallet OID4VCI JWT proof issuer mismatch workaround"
  type        = bool
  default     = false
}

variable "oid4vci_omit_encryption_metadata" {
  description = "Whether to omit OID4VCI encryption metadata; keep false when wallets need encryption metadata"
  type        = bool
  default     = false
}

variable "oid4vci_patch_credential_requests" {
  description = "Enable the OID4VP plugin compatibility patch for German-wallet OID4VCI credential requests"
  type        = bool
  default     = false
}

variable "oid4vci_patch_metadata_x5c_to_leaf_cert_only" {
  description = "Enable the OID4VP plugin patch to include only the leaf certificate in signed issuer metadata x5c"
  type        = bool
  default     = false
}
