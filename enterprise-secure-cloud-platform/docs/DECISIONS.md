# Architecture decision records

## ADR-001: Hub-and-spoke network
**Decision:** Separate shared connectivity from app and data VNets. **Why:** security boundaries and reusable network policy. **Tradeoff:** peering, route tables and DNS complexity.

## ADR-002: Terraform foundation first
**Decision:** Build and validate network primitives before expensive gateways. **Why:** avoid costly untested infrastructure. **Tradeoff:** blueprint services are not immediately runnable.

## ADR-003: Azure Blob backend for team deployments
**Decision:** Use Azure Storage remote state with Entra identity and scoped RBAC. **Why:** collaboration and locking. **Tradeoff:** backend must be bootstrapped separately.

## ADR-004: OIDC instead of client secrets
**Decision:** Prefer federated credentials in CI. **Why:** avoid persistent service principal secrets. **Tradeoff:** requires trust configuration and RBAC.

## ADR-005: Security scans at pull request
**Decision:** Secret and IaC scanning before release. **Why:** earlier feedback. **Tradeoff:** findings need triage and approved exceptions.

## ADR-006: No universal Front Door → App Gateway → ILB chain
**Decision:** Select ingress by workload and supported origin connectivity. **Why:** avoids redundant proxies and incompatible Private Link assumptions. **Tradeoff:** multiple architecture variants must be documented.
