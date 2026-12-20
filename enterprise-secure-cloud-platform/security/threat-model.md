# Threat model

| Threat | Primary controls | Verification |
|---|---|---|
| Credential leakage | OIDC, managed identity, Key Vault, secret scans | Gitleaks/TruffleHog + RBAC audit |
| Internet exploit | Front Door WAF, App Gateway WAF, patching | OWASP ZAP in staging |
| Lateral movement | Hub-spoke segmentation, NSG, firewall | Network Watcher / route and flow tests |
| Data exposure | Private PostgreSQL networking, TLS, RBAC | DNS + connection checks |
| Insecure IaC | Checkov, KICS, Azure Policy | PR checks and policy compliance |
| Log tampering / gaps | Diagnostic settings, AMA+DCR, Sentinel | Ingestion queries and incident drills |
| Supply chain compromise | Pin actions/providers, review dependencies | Provenance and dependency scans |

**Do not** expose admin ports publicly. Use Bastion or P2S for authorized administration, least-privilege access, break-glass controls and regular recovery testing.
