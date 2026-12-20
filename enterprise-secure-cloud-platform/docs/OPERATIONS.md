# Operations, SRE and disaster recovery

## Suggested service objectives (targets, not achieved results)
- Availability target: 99.9% for a selected application, subject to SKU/region design.
- Recovery point objective: 1 hour; recovery time objective: 4 hours (illustrative, requires DR testing).
- Alerts: HTTP 5xx, backend health, PostgreSQL CPU/storage, firewall denies, Key Vault failures, VPN health, ingestion failures.

## Example KQL (after corresponding telemetry is enabled)
```kusto
AzureActivity
| where TimeGenerated > ago(24h)
| summarize Events=count() by OperationNameValue, ActivityStatusValue
| order by Events desc
```

```kusto
Heartbeat
| where TimeGenerated > ago(30m)
| summarize LastSeen=max(TimeGenerated) by Computer
```

`Heartbeat` needs a supported agent and configured collection path; an empty result does not prove a healthy VM.

## Incident flow
Alert or Sentinel incident -> triage -> verify impact -> isolate or mitigate -> document root cause -> restore -> post-incident review.

## DR plan
Define regional deployment topology, backup retention, PostgreSQL restore method, DNS/Front Door failover, Terraform state recovery and runbooks. Test restoration in an isolated environment. Do not claim multi-region DR without recovery evidence.

## FinOps
Tag all resources, enable budget alerts, inspect daily spend, size gateways and security ingestion, and destroy unused lab resources. Premium gateways can incur material hourly costs even with no traffic.
