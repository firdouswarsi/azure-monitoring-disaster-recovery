# Enterprise Deployment Guide: Monitoring & Disaster Recovery

This deployment guide covers the provisioning, configuration, and verification of the **Azure Monitoring and Disaster Recovery** infrastructure.

---

## 1. Prerequisites

- **Azure Subscription** with Owner permissions across both Primary and Secondary regions.
- **Azure CLI (`az`)** and **Terraform CLI (>= 1.5.0)** installed.
- Pre-existing or dedicated Remote State storage account (`sttfstateenterprise01`).

---

## 2. Infrastructure Provisioning

1. Navigate to the terraform directory:
   ```bash
   cd terraform
   ```

2. Initialize remote backend:
   ```bash
   terraform init \
     -backend-config="resource_group_name=rg-terraform-state" \
     -backend-config="storage_account_name=sttfstateenterprise01" \
     -backend-config="container_name=tfstate" \
     -backend-config="key=monitoring-dr.terraform.tfstate"
   ```

3. Review the execution plan:
   ```bash
   terraform plan -out=tfplan
   ```

4. Apply the infrastructure:
   ```bash
   terraform apply tfplan
   ```

---

## 3. Post-Deployment Verification

### A. Verify Log Analytics Ingestion
Query the Log Analytics Workspace via Azure CLI:
```bash
WORKSPACE_ID=$(terraform output -raw log_analytics_workspace_workspace_id)
az monitor log-analytics query \
  --workspace $WORKSPACE_ID \
  --analytics-query "Heartbeat | take 5"
```

### B. Verify Recovery Services Vault Geo-Redundancy
```bash
VAULT_NAME=$(terraform output -raw recovery_vault_name)
RG_NAME=$(terraform output -raw primary_resource_group_name)

az backup vault show \
  --name $VAULT_NAME \
  --resource-group $RG_NAME \
  --query "properties.redundancySettings"
```
*Verify that `storageModelType` is `GeoRedundant` and `crossRegionRestoreFlag` is `true`.*

---

## 4. Running the Disaster Recovery Drill

Execute the automated failover drill script to simulate a failover to the secondary region without impacting production:
```bash
chmod +x scripts/dr-failover-drill.sh
./scripts/dr-failover-drill.sh
```
