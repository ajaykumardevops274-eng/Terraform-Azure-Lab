# Contributing

1. Open an issue describing the problem, design change or feature.
2. Create a feature branch; do not commit credentials, state files or plan artifacts.
3. Run `terraform fmt -recursive`, `terraform init -backend=false`, `terraform validate`, and available security scans.
4. Include architecture impact, costs, rollback plan and screenshots or test evidence where appropriate.
5. Open a pull request and request review. Changes to network routes, identities or data services need explicit security review.

## Pull request checklist
- [ ] No secrets or state committed
- [ ] Terraform format and validation passed
- [ ] Security findings reviewed
- [ ] Cost and routing impact assessed
- [ ] Documentation updated
- [ ] Deployment/rollback plan included
