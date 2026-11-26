# Troubleshooting Guide: Monitoring & Disaster Recovery

Operational diagnostics and resolutions for telemetry, alerting, and disaster recovery replication.

---

## 1. Alert Storming or High False-Positive Rate

### Symptoms:
DevOps on-call receives continuous email/SMS alerts for transient CPU spikes lasting under 1 minute.

### Resolution:
1. Increase the metric evaluation window in Terraform (`terraform/modules/monitoring/main.tf`):
   - Set `window_size = "PT15M"` (15 minutes aggregation).
   - Set `frequency = "PT5M"` (evaluate every 5 minutes).
2. Shift from static threshold to dynamic thresholds (`dynamic_criteria`) for workloads with natural cyclic traffic patterns.

---

## 2. ASR Replication Health Shows "Critical" or High RPO

### Symptoms:
Azure Site Recovery replication status reports `Critical` with RPO exceeding 15 minutes.

### Diagnostic Steps:
1. **Network Bandwidth**:
   Verify outbound connectivity from primary VMs to Azure Site Recovery endpoints (`*.hypervrecoverymanager.windowsazure.com`).
2. **Cache Storage Throttling**:
   Inspect the replication cache storage account IOPS. If disk churn rate exceeds 10 MB/s, upgrade cache storage to Premium LRS.
3. **VM Volume Snapshot Lock**:
   Check if third-party backup solutions are locking VSS writers on Linux/Windows VMs simultaneously.

---

## 3. Cross-Region Restore Fails during DR Drill

### Symptoms:
Attempting to restore a VM snapshot in the secondary region (West US) fails with `CrossRegionRestoreNotSupported`.

### Diagnostic Steps:
1. Confirm `cross_region_restore_enabled = true` on the Recovery Services Vault.
2. Confirm the vault's storage redundancy is set to `GeoRedundant`. Note: Storage redundancy cannot be changed once backups are enrolled.
