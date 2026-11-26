# Enterprise Observability & Disaster Recovery Architecture

This document details the architectural blueprint for the **Azure Monitoring & Disaster Recovery Solution (`azure-monitoring-disaster-recovery`)**, incorporating Azure Monitor, Log Analytics, KQL diagnostic queries, Azure Backup, and Azure Site Recovery (ASR) cross-region business continuity.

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
        LAW["Log Analytics Workspace (PerGB2018)<br/>30-Day Interactive Hot Retention<br/>Daily Ingestion Cap Protection"]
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
        AG --> SMS["SMS Notification (Emergency On-Call)"]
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

## 2. Cross-Region Disaster Recovery & Replication Topology

```mermaid
flowchart LR
    subgraph Primary["Primary Region: East US (Active)"]
        subgraph Prim_Net["VNet: 10.100.0.0/16"]
            Prim_VM["Production Virtual Machines<br/>(vm-prod-01, vm-prod-02)"]
            Prim_Data["Attached Managed OS & Data Disks"]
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

## 3. Disaster Recovery Failover & Failback Sequence

```mermaid
sequenceDiagram
    autonumber
    actor IncidentManager as Incident Commander
    participant Monitor as Azure Monitor / Health Alerts
    participant Primary as Primary Region (East US)
    participant ASR as Azure Site Recovery
    participant DR as Disaster Recovery Region (West US)
    participant DNS as Azure Traffic Manager / DNS

    Monitor->>IncidentManager: 1. Critical Regional Outage Alert (Heartbeat lost > 10m)
    IncidentManager->>IncidentManager: 2. Declare Disaster & Invoke DR Plan
    IncidentManager->>ASR: 3. Trigger Unplanned Failover to West US
    ASR->>DR: 4. Hydrate Target VMs from latest replica point (RPO < 15 mins)
    ASR->>DR: 5. Attach replicated disks & bind network interfaces
    DR-->>ASR: 6. DR VMs booted & healthy (RTO < 30 mins)
    IncidentManager->>DNS: 7. Shift Traffic Manager endpoint to West US DR IP
    DNS-->>IncidentManager: 8. Production traffic restored in Secondary Region
    Note over Primary,DR: Primary Region returns to operational health
    IncidentManager->>ASR: 9. Reprotect & Replicate changes back from West US to East US
    IncidentManager->>ASR: 10. Execute planned Failback during scheduled maintenance window
```

---

## 4. Business Continuity Objectives & SLAs

| Metric | Target Specification | Architectural Mechanism | Verification Frequency |
| :--- | :--- | :--- | :--- |
| **Recovery Point Objective (RPO)** | **< 15 Minutes** | ASR continuous differential block replication to secondary region cache | Continuously monitored via ASR Replication Health |
| **Recovery Time Objective (RTO)** | **< 30 Minutes** | Automated VM hydration and pre-provisioned target VNet and subnet topology | Validated via quarterly DR drills |
| **Backup Retention (Daily)** | **30 Days** | Azure Backup Policy with daily snapshot retention | Monitored daily |
| **Backup Retention (Weekly)** | **12 Weeks** | Long-Term Retention (LTR) policy inside Recovery Services Vault | Monitored weekly |
| **Telemetry Ingestion Latency**| **< 3 Minutes** | Azure Monitor Agent streaming to Log Analytics | Validated via Heartbeat KQL alerts |

