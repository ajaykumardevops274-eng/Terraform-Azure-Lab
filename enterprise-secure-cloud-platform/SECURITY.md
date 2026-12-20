# Security policy

This is an educational portfolio project. **Do not deploy the examples unchanged to production.**

Report potential security issues privately through GitHub's private vulnerability reporting feature if enabled, rather than posting credentials or exploit details in public issues.

## Security baseline
- No passwords, tokens, service principal secrets, private keys or state files in Git.
- Use workload identity federation and managed identities.
- Restrict Azure RBAC scope and enforce approvals.
- Prefer private endpoints and validate private DNS.
- Review WAF, NSG, firewall and database access.
- Pin GitHub Actions to reviewed immutable commit SHAs before production use.
- Review Checkov, KICS, Gitleaks, TruffleHog, SonarQube and ZAP results; investigate exceptions.

## Known limitations
Foundation Terraform has not been integration-tested in an Azure subscription. Existing NSG examples are not a complete deny-by-default security posture; Azure default VNet rules and effective routes must be audited. Some services are architectural placeholders.
