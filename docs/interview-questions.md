# Technical Interview Preparation: Observability & Disaster Recovery

Deep-dive architectural interview questions and responses focused on enterprise monitoring, KQL, and business continuity.

---

## 1. 2-Minute Architecture Pitch

> "In this project, I engineered an enterprise observability and business continuity framework for mission-critical Azure workloads.
>
> On the monitoring side, I established a centralized Log Analytics Workspace with custom KQL scheduled query rules, Application Insights, and multi-channel Action Groups for incident response. On the disaster recovery side, I architected a cross-region business continuity strategy using Azure Site Recovery (ASR) replicating from East US to West US, backed by Geo-Redundant (GRS) Recovery Services Vaults with Cross-Region Restore. This guarantees an RPO of under 15 minutes and an RTO of under 30 minutes, validated through automated non-disruptive DR drills."

---

## 2. Key Technical Questions & Answers

### Q1: What is the architectural difference between Azure Backup and Azure Site Recovery (ASR)?
**Answer:**
Azure Backup is designed for point-in-time snapshot retention and data protection against accidental deletion, ransomware, or corruption, with typical RPOs measured in hours (daily/weekly snapshots). In contrast, Azure Site Recovery (ASR) is a disaster recovery solution providing near-continuous block replication across regions, designed for rapid VM failover during full data center outages, achieving an RPO of under 15 minutes and RTO of under 30 minutes.

### Q2: How do you avoid unexpected costs and data ingestion spikes in Log Analytics?
**Answer:**
We implement three controls:
1. **Daily Cap**: Configured `daily_quota_gb` in Terraform to prevent runaway costs from chatty logs.
2. **Data Retention Policies**: Retain operational logs for 30 days in hot interactive storage, archiving historical logs to storage blobs for long-term audit.
3. **Log Filtering**: Using Azure Monitor Agent (AMA) Data Collection Rules (DCRs) to filter out verbose informational event streams at the source.

### Q3: How do you execute a Disaster Recovery drill without impacting live production traffic?
**Answer:**
We utilize ASR Test Failover. ASR creates isolated clones of the target VMs in a dedicated test VNet (`10.200.0.0/16`) in the secondary region using point-in-time recovery points. Replication continues uninterrupted between primary and secondary storage, and production traffic is untouched. Once verification is complete, the test failover environment is torn down cleanly.
