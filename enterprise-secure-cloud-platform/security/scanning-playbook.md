# DevSecOps scanning playbook

**Recommended sequence**
1. Pre-commit: `terraform fmt`, `terraform validate`, Gitleaks and TruffleHog.
2. Pull request: Checkov and KICS for IaC misconfiguration; SonarQube for code quality/SAST.
3. Test environment: dependency scanning, container image scanning (Trivy), OWASP ZAP DAST against an explicitly authorized staging URL.
4. Release: review findings, exceptions and saved Terraform plan; approval before apply.

## Example commands (install each tool separately)
```bash
terraform -chdir=terraform/foundation fmt -check -recursive
terraform -chdir=terraform/foundation init -backend=false
terraform -chdir=terraform/foundation validate
gitleaks git --redact .
trufflehog filesystem . --results=verified,unknown
checkov -d terraform/foundation --framework terraform
kics scan -p terraform/foundation -o ./kics-results
trivy config terraform/foundation
```

**SonarQube:** configure `sonar-project.properties`, a running SonarQube server, project key and securely stored token; enable quality gate enforcement.

**OWASP ZAP:** run baseline scanning only against your own approved staging endpoint, e.g. `zap-baseline.py -t https://staging.example.com -r zap-report.html`. Never scan arbitrary third-party targets.

**Important:** Tool checks can produce false positives; triage and track findings. Do not place tokens or passwords in command arguments when they may be logged. Do not suppress findings globally to make CI green.
