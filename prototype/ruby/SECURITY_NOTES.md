# Security Notes for UoP DOM 2026

## CSRF Protection in API Controllers

**Status:** Intentionally Disabled for API Endpoints  
**Risk Level:** Low (Acceptable)  
**Location:** 
- `app/controllers/api/decisions_controller.rb`
- `app/controllers/api/enquiries_controller.rb`

### Justification

Both API controllers have `skip_before_action :verify_authenticity_token` which disables CSRF protection. This is intentional and follows Rails best practices for API endpoints because:

1. **API Nature:** These are JSON API endpoints designed to be consumed by external clients (JavaScript applications, mobile apps, third-party integrations)
2. **Token-based Auth:** API clients cannot reasonably obtain and send CSRF tokens
3. **Standard Practice:** Disabling CSRF for API endpoints is a common and accepted pattern in Rails applications
4. **Alternative Protection:** API endpoints should use other authentication mechanisms (API keys, OAuth tokens, etc.) when needed

### Mitigation

If these endpoints require authentication in the future, implement:
- API key authentication
- OAuth 2.0 tokens
- JWT (JSON Web Tokens)
- Rate limiting to prevent abuse

### References
- [Rails Security Guide - CSRF Protection](https://guides.rubyonrails.org/security.html#cross-site-request-forgery-csrf)
- [Rails API-only Applications](https://guides.rubyonrails.org/api_app.html)
