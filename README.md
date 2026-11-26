# Enterprise Azure Monitoring & Disaster Recovery Solution

[![Terraform](https://img.shields.io/badge/IaC-Terraform_v1.5+-623CE4?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure Monitor](https://img.shields.io/badge/Observability-Azure_Monitor-0078D4?logo=microsoftazure&logoColor=white)](https://learn.microsoft.com/en-us/azure/azure-monitor/)
[![Disaster Recovery](https://img.shields.io/badge/BCDR-Azure_Site_Recovery-success?logo=azure&logoColor=white)](https://learn.microsoft.com/en-us/azure/site-recovery/)
[![SLA](https://img.shields.io/badge/Target-RPO_%3C_15m_%7C_RTO_%3C_30m-red?logo=clock&logoColor=white)](https://azure.microsoft.com/en-us/support/legal/sla/)

An enterprise-grade **Observability and Disaster Recovery Architecture** on Microsoft Azure, featuring centralized Log Analytics, KQL diagnostic query libraries, metric alert automation, Geo-Redundant Recovery Services Vaults, and cross-region Azure Site Recovery (ASR) failover architecture.

---

## 1. Unified Observability Pipeline

```mermaid
flowchart TD
    subgraph Sources["Enterprise Telemetry Sources"]
        VMs["Virtual Machine Workloads<br/>(Metrics & Syslog)"]
        Apps["Application Services<br/>(Requests & Exceptions)"]
        Net["Network Security Groups<br/>(Flow Logs & Traffic)"]
        Audit["Azure Resource Manager<br/>(Activity Logs & RBAC Events)"]
    end

    subgraph Collection["Azure Monitor Ingestion Pipeline"]
        AMA["Azure Monitor Agent (AMA)"]
        AppIns["Application Insights Telemetry SDK"]
        Diag["Azure Diagnostic Settings"]
    end

    subgraph Storage["Central Log Analytics Workspace (LAW)"]
        LAW["Log Analytics Workspace (PerGB2018)<br/>30-Day Retention<br/>Daily Cap Protection"]
    end

    subgraph Analytics["Analytics & Alerting Engine"]
        KQL["KQL Query Engine<br/>(Scheduled Query Rules)"]
        MetricAlerts["Metric Alert Rules<br/>(CPU > 80%, Mem < 10%, Heartbeat)"]
        KQL --> Alerts["Active Alert Conditions"]
        MetricAlerts --> Alerts
    end

    subgraph Actions["Action Groups & Incident Response"]
        AG["Azure Monitor Action Group"]
        Alerts --> AG
        AG --> Email["Email Alert (DevOps Team)"]
        AG --> Webhook["ITSM / PagerDuty Webhook"]
        AG --> SMS["SMS Notification (Emergency)"]
    end

    VMs --> AMA
    Apps --> AppIns
    Net --> Diag
    Audit --> Diag

    AMA --> LAW
    AppIns --> LAW
    Diag --> LAW
    LAW --> KQL

    classDef srcStyle fill:#0f172a,stroke:#38bdf8,stroke-width:1.5px,color:#ffffff;
    classDef lawStyle fill:#1e1b4b,stroke:#818cf8,stroke-width:2px,color:#ffffff;
    classDef alertStyle fill:#701a75,stroke:#f472b6,stroke-width:1.5px,color:#ffffff;
    classDef actStyle fill:#450a0a,stroke:#f87171,stroke-width:1.5px,color:#ffffff;

    class VMs,Apps,Net,Audit,AMA,AppIns,Diag srcStyle;
    class LAW lawStyle;
    class KQL,MetricAlerts,Alerts alertStyle;
    class AG,Email,Webhook,SMS actStyle;
```

---

## 2. Cross-Region Disaster Recovery Topology

```mermaid
flowchart LR
    subgraph Primary["Primary Region: East US (Active)"]
        subgraph Prim_Net["VNet: 10.100.0.0/16"]
            Prim_VM["Production Virtual Machines<br/>(vm-prod-01, vm-prod-02)"]
            Prim_Data["Attached Managed Disks"]
            Prim_VM --- Prim_Data
        end
        Prim_RSV["Recovery Services Vault (RSV)<br/>Storage: Geo-Redundant (GRS)<br/>Daily Backup Schedule"]
        Prim_VM -.->|"Daily Snapshots"| Prim_RSV
    end

    subgraph Replication["Azure Backbone Network (Encrypted WAN)"]
        ASR_Engine["Azure Site Recovery (ASR)<br/>Continuous Block-Level Replication<br/>RPO < 15 Minutes"]
        GRS_Sync["Azure Storage Geo-Replication<br/>Async Cross-Region Vault Sync"]
    end

    subgraph Secondary["Disaster Recovery Region: West US (Standby)"]
        subgraph DR_Net["VNet: 10.200.0.0/16 (DR Network)"]
            DR_Subnet["snet-workload-dr"]
            DR_Target["Target Recovery VM Instances<br/>(Hydrated on Failover)"]
            DR_Subnet --- DR_Target
        end
        DR_Storage["Cache & Replica Disks (Standard_LRS)"]
        DR_Vault["Secondary Vault Replicas (Read-Access Geo)"]
    end

    Prim_Data ==>|"Async Replication"| ASR_Engine
    ASR_Engine ==>|"Replicated Blocks"| DR_Storage
    Prim_RSV ==>|"Geo-Sync"| GRS_Sync
    GRS_Sync ==>|"Restore Points"| DR_Vault

    classDef primStyle fill:#064e3b,stroke:#34d399,stroke-width:2px,color:#ffffff;
    classDef replStyle fill:#1e1b4b,stroke:#818cf8,stroke-width:1.5px,color:#ffffff;
    classDef drStyle fill:#4c0519,stroke:#f43f5e,stroke-width:2px,color:#ffffff;

    class Prim_VM,Prim_Data,Prim_RSV,Prim_Net primStyle;
    class ASR_Engine,GRS_Sync replStyle;
    class DR_Subnet,DR_Target,DR_Storage,DR_Vault,DR_Net drStyle;
```

---

## 3. SLA Targets & Business Continuity Matrix

| Objective | SLA Target | Technical Implementation |
| :--- | :--- | :--- |
| **Recovery Point Objective (RPO)** | **< 15 Minutes** | Continuous asynchronous block replication via Azure Site Recovery |
| **Recovery Time Objective (RTO)** | **< 30 Minutes** | Pre-provisioned secondary DR network & automated VM hydration |
| **Backup Redundancy** | **Geo-Redundant (GRS)** | Cross-Region Restore enabled Recovery Services Vault |
| **Telemetry Ingestion Lag** | **< 3 Minutes** | Azure Monitor Agent streaming into Log Analytics |

---

## 4. Repository Structure

```
azure-monitoring-disaster-recovery/
├── architecture/
│   └── architecture.md            # Observability & cross-region DR blueprints
├── docs/
│   ├── deployment-guide.md        # Step-by-step provisioning guide
│   ├── troubleshooting.md         # Diagnostics for alerts and ASR latency
│   └── interview-questions.md     # Architectural walkthroughs & Q&A
├── pipelines/
│   └── azure-pipelines.yml        # CI/CD multi-stage deployment pipeline
├── scripts/
│   ├── dr-failover-drill.sh       # Automated test failover simulation
│   ├── queries.kql                # Enterprise KQL diagnostic query library
│   └── validate.sh                # Validation and syntax verification
└── terraform/
    ├── main.tf                    # Root composition
    ├── variables.tf               # Input variable declarations
    ├── outputs.tf                 # Output values
    ├── providers.tf               # Provider definitions & backend config
    ├── terraform.tfvars.example   # Sample parameters
    └── modules/
        ├── disaster_recovery/     # Recovery Services Vault, Backup & DR VNet
        └── monitoring/            # Log Analytics, App Insights, Alerts & Action Groups
```

---

## 5. Quickstart

### Deploy Monitoring & DR Baseline:
```bash
cd terraform
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

### Run Disaster Recovery Drill:
```bash
./scripts/dr-failover-drill.sh
```

---

## 6. Author

**Firdous Warsi** — *Azure DevOps Engineer*  
- GitHub: [@firdouswarsi](https://github.com/firdouswarsi)
- Specialized in Azure Cloud Architecture, Observability, and Disaster Recovery.
