# Power Monitoring Tool Landscape: Scenario-Based Recommendations

A comprehensive guide to available power monitoring tools across all scenarios, from simple budgeting to advanced ML-based load balancing, organized by use case rather than tool category.

---

## Executive Summary: Tool Categories

**By Technology Stack:**

| Category | Tools | Best For |
|----------|-------|----------|
| **Infrastructure Management (DCIM)** | Nlyte, Raritan, Eaton, Avocent, Schneider Electric | Enterprise datacenters, physical layer |
| **Open-Source Time-Series** | Prometheus, InfluxDB, Graphite | Cloud-native, self-hosted, cost-sensitive |
| **Commercial Observability** | Datadog, Dynatrace, New Relic | Enterprise, AI-driven, full-stack |
| **Specialized Energy** | Scaphandre, Kepler, PowerAPI | Container/pod-level, Kubernetes, process-level |
| **Cloud-Native Visualization** | Grafana, Kibana, OpenObserve | Dashboarding, log aggregation, visualization |
| **Kubernetes-Specific** | Kepler, kube-state-metrics, cAdvisor | K8s clusters, container monitoring |
| **PDU/Hardware** | Raritan Power IQ, Delta InfraSuite | Power distribution, hardware monitoring |
| **Specialized Analytics** | EkkoSense, Vertiv, RF Code | Thermal management, predictive analytics |

---

## Scenario 1: Simple Power Budgeting & Cost Tracking

**Goal:** Track total power consumption per server/datacenter, allocate costs to departments, budget for next quarter

**Requirements:**
- System-level power measurement
- Historical trending (monthly/yearly)
- Cost allocation by department/team
- ±5-10% accuracy acceptable
- Real-time or near-real-time data (5-10 minute intervals ok)

**Recommended Tooling:**

### Option A: Enterprise DCIM (Comprehensive)
**Tools:** Nlyte, Raritan Power IQ, Schneider Electric EcoStruxure, Sunbird DCIM
- **Pros:** Integrated physical + logical layers, vendor support, professional dashboards
- **Cons:** High cost ($50k-500k+), complex setup, requires custom integration
- **Best for:** Large enterprises with existing DCIM investments

**Implementation:**
```yaml
Hardware Layer:
  - PDU power sensors (Raritan, Eaton)
  - UPS monitoring
  - Environmental sensors

Software Layer:
  - Nlyte or Sunbird DCIM for inventory + cost tracking
  - Automated energy cost allocation to departments
  
Timeline: 8-12 weeks
Cost: $100k-500k (license + implementation)
Accuracy: ±3-5%
```

### Option B: Open-Source + Cloud (Cost-Effective)
**Tools:** Prometheus + Grafana + IPMI collectors, InfluxDB, Telegraf
- **Pros:** Free/open-source, flexible, lightweight
- **Cons:** Requires engineering effort, less polished UI, smaller ecosystem
- **Best for:** Cost-conscious organizations, technical teams

**Implementation:**
```yaml
Data Collection:
  - IPMI exporter (ipmitool) → Prometheus every 30s
  - Telegraf for additional system metrics
  - Optional: Grafana Mimir for long-term storage

Storage:
  - Prometheus (14 days retention)
  - InfluxDB or Graphite (1+ years for analytics)

Visualization:
  - Grafana dashboards (build custom or use community)
  - Cost calculation: (avg_watts × hours × $/kWh)

Timeline: 2-3 weeks
Cost: $0 (open-source)
Accuracy: ±5-10%
```

### Option C: Cloud-Native Minimal (Simplest)
**Tools:** CloudWatch (AWS) or Cloud Monitoring (GCP), Grafana Cloud, InfluxDB Cloud
- **Pros:** Managed service, minimal setup, auto-scaling
- **Cons:** Monthly recurring cost ($50-500/month), less control
- **Best for:** Teams without on-prem infrastructure or wanting managed services

**Implementation:**
```yaml
AWS:
  - CloudWatch CPU utilization metrics (free)
  - Estimate power: CPU% × instance_type_TDP
  - Billing API for actual cost
  - Export to Grafana Cloud for dashboards

Timeline: 1 week
Cost: $50-300/month (Grafana Cloud + data transfer)
Accuracy: ±15-20% (estimation-based)
```

**Recommended for Simple Budgeting:** Option B (Open-Source)
- **Why:** Great accuracy-to-cost ratio, full control, minimal complexity for budgeting
- **Setup Time:** 2-3 weeks
- **ROI:** Breaks even in months vs. DCIM licensing

---

## Scenario 2: Thermal Management & Hotspot Detection

**Goal:** Identify thermal hotspots, prevent thermal throttling, optimize cooling costs

**Requirements:**
- System power + component-level power (CPU, GPU, fans)
- Temperature monitoring across datacenter
- Thermal trending and prediction
- Alert when approaching thermal limits
- ±3-5% accuracy needed

**Recommended Tooling:**

### Option A: Enterprise Thermal DCIM
**Tools:** EkkoSense, Vertiv Environet, Raritan Power IQ + environmental module
- **Pros:** AI-powered anomaly detection, predictive thermal analysis, enterprise grade
- **Cons:** Very expensive ($200k+), requires hardware installation, complex
- **Best for:** Hyperscale datacenters, critical infrastructure

**Implementation:**
```yaml
Hardware:
  - Wireless thermal sensors throughout datacenter (EkkoSense)
  - Power sensors at PDU level
  - Integration with CRAC/CRAH cooling units

Software:
  - AI model learns normal thermal patterns
  - Predicts hotspots before they occur
  - Recommends cooling adjustments
  - ESG reporting integration

Timeline: 12-16 weeks
Cost: $200k-1M+
Accuracy: ±2-3°C
Thermal ROI: 0.5-3% cooling cost reduction
```

### Option B: Open-Source + Monitoring Stack
**Tools:** Prometheus + hwmon sensors + Grafana + RAPL + DCGM
- **Pros:** Full visibility, component breakdown, integration with workload data
- **Cons:** Manual correlation of metrics, requires domain expertise
- **Best for:** Technical teams wanting deep insights

**Implementation:**
```yaml
Metrics Collection:
  - IPMI: System power + temperatures (30s interval)
  - hwmon: Per-sensor temperature, fan speed (60s interval)
  - RAPL: CPU power trends (5s interval)
  - DCGM: GPU power + temp (10s interval)

Analysis:
  - Correlation: temperature = f(power sources, airflow, ambient)
  - Trend analysis: Is thermal trend increasing?
  - Prediction: Time to thermal limit?

Alerting:
  - If (power > threshold OR temp_trend > +1°C/min):
    - Alert to ops team
    - Trigger workload migration if needed
    - Log thermal events for analysis

Timeline: 4-6 weeks
Cost: $0
Accuracy: ±2-3°C
Thermal ROI: 0.5-2% cooling cost reduction
```

### Option C: Specialized Cloud Tools
**Tools:** Datadog + thermal monitoring, Dynatrace with infrastructure analytics
- **Pros:** Integrated with workload data, ML anomaly detection
- **Cons:** Expensive ($500-5k/month), overkill for pure thermal management
- **Best for:** Teams already using these platforms

**Recommended for Thermal Management:** Option B (Open-Source)
- **Why:** Best accuracy-to-cost ratio, integrates with workload data, enables automation
- **Combined with:** Scenario 3 tools for full hotspot detection

---

## Scenario 3: Power-Aware Hotspot Detection & Load Balancing

**Goal:** Detect hotspots (servers/clusters at peak capacity), predict 30+ minutes ahead, automatically migrate workloads to balance load and reduce costs

**Requirements:**
- System power baseline (IPMI)
- CPU power trends (RAPL) for prediction
- GPU power (DCGM) for AI workloads
- Component-level attribution (CPU vs GPU vs fans)
- 1ms-1s temporal resolution for trending
- 30+ minute prediction horizon
- Multi-objective optimization (power + cost + thermal)
- Safe automated workload migration

**Recommended Tooling:**

This scenario is the **most complex** and requires a **layered approach**:

### Core Metrics Collection Layer

**Time-Series DB:** Prometheus (primary) + ClickHouse (analytics)
```yaml
Prometheus (metrics storage):
  - IPMI: 10-30s interval, 14 days retention
  - RAPL: 5s interval, 14 days retention
  - DCGM: 5-10s interval, 14 days retention
  - hwmon: 60s interval, 7 days retention
  
ClickHouse (long-term analytics):
  - Aggregated metrics: 1m, 5m, 1h, 1d buckets
  - Retention: 1+ years
  - Used for: Trend analysis, ML model training
```

**Specialized Energy Tools:**

#### Option 1: Kepler (Kubernetes-Native, Recommended)
**Best if:** Running Kubernetes clusters (on-prem or cloud)

```yaml
What It Does:
  - Measures CPU/GPU/DRAM power at pod/node/container level
  - Uses RAPL + DCGM + Linux eBPF
  - Exports to Prometheus automatically
  - Understands Kubernetes resource limits

Architecture:
  - DaemonSet on each K8s node
  - Prometheus exporter on :8888
  - Metrics include: pod_energy_joules, node_energy_watts, etc.

Deployment:
  kubectl apply -f kepler-daemonset.yaml
  # Metrics automatically available in Prometheus

Advantages:
  - Cloud-native, K8s-aware
  - Pod-level precision (not just system-level)
  - Works with cloud instances (estimates)
  - Active CNCF project
  
Limitations:
  - Kubernetes-only
  - Process-level attribution harder than Scaphandre
  
Timeline: 1-2 weeks setup + integration
Cost: $0 (open-source)
Accuracy: ±5-8% for pods, ±10-15% for idle power
```

#### Option 2: Scaphandre (General-Purpose, Most Accurate)
**Best if:** Not exclusively Kubernetes, need fine-grained process-level data

```yaml
What It Does:
  - Metrology agent for power/energy consumption
  - Measures CPU/GPU power + process/VM attribution
  - Exports to Prometheus, CSV, Warp10, file systems
  - ~0% overhead at default settings, <6% at 1Hz

Architecture:
  - Standalone daemon on each server
  - Multiple exporters: prometheus, csv, file, etc.
  - Measurements per: process, VM, container

Key Metrics:
  - scaph_process_power_microwatts
  - scaph_vm_power_microwatts
  - scaph_host_power_microwatts
  
Deployment:
  docker run -d --privileged --name scaphandre \
    -v /sys:/sys -v /proc:/proc \
    -p 8080:8080 \
    hubblo/scaphandre prometheus

Advantages:
  - Lowest overhead (<1-6% depending on frequency)
  - Process-level power attribution
  - Best accuracy against reference meters (0.947 correlation)
  - Works with VMs, containers, bare metal
  
Limitations:
  - Requires privileged access (MSR driver)
  - Less Kubernetes-aware than Kepler
  - Smaller community than Prometheus ecosystem

Timeline: 1-2 weeks setup + integration
Cost: $0 (open-source)
Accuracy: ±3-5% (best in class)
```

#### Option 3: PowerAPI (Regression-Based, Most Flexible)
**Best if:** Need custom power models, complex hardware configurations

```yaml
What It Does:
  - Python framework for building custom power meters
  - Uses performance counter-based regression models
  - Can handle complex scenarios (different CPU types, GPUs, etc.)
  - Process-level power attribution
  
Architecture:
  - Python library + CLI tools
  - Pluggable sensors (RAPL, DCGM, BMC)
  - Export to Prometheus, files, databases

Example Usage:
  from powerapi.cli import PowerAPICli
  
  cli = PowerAPICli()
  cli.configure(sensor='rapl', frequency=1)  # 1 Hz
  cli.start()
  # ... run workload ...
  cli.stop()

Advantages:
  - Most flexible/customizable
  - Best for heterogeneous environments
  - Performance counter-based (more accurate than rules)
  - Low overhead (<1%)
  
Limitations:
  - Requires Python expertise to customize
  - Less community support than Scaphandre/Kepler
  - More complex setup for production

Timeline: 2-3 weeks setup + customization
Cost: $0 (open-source)
Accuracy: ±3-5%
```

### Recommended Combination for Load-Balancing:

```
┌─────────────────────────────────────────────────────────┐
│ Prometheus (metrics collection & short-term storage)   │
└────────┬────────────────────────────────────────────────┘
         │
         ├─→ ┌──────────────────────┐
         │   │ IPMI Exporter        │ (system power baseline)
         │   └──────────────────────┘
         │
         ├─→ ┌──────────────────────┐
         │   │ Kepler OR Scaphandre │ (component-level power)
         │   │ (pod/process level)  │
         │   └──────────────────────┘
         │
         └─→ ┌──────────────────────┐
             │ hwmon Exporter       │ (thermal data)
             └──────────────────────┘

        ↓ (aggregates metrics)

┌─────────────────────────────────────────────────────────┐
│ Grafana (dashboards, alerting)                         │
├─────────────────────────────────────────────────────────┤
│ - Hotspot detection dashboards                         │
│ - Real-time power, thermal, efficiency metrics         │
│ - Alert on threshold crossing                          │
└──────────────┬──────────────────────────────────────────┘
               │ (feeds alerts to)

        ↓

┌─────────────────────────────────────────────────────────┐
│ Hotspot Detection Engine (Your Custom Code)            │
├─────────────────────────────────────────────────────────┤
│ - Query Prometheus for metrics                         │
│ - Detect current hotspots (rule-based)                 │
│ - Forecast future hotspots (ARIMA/Prophet on RAPL)     │
│ - Score workload migration targets                     │
└──────────────┬──────────────────────────────────────────┘
               │

        ↓

┌─────────────────────────────────────────────────────────┐
│ Optimization Engine (Multi-Objective)                  │
├─────────────────────────────────────────────────────────┤
│ - Multi-objective solver (or heuristic)                │
│ - Validates migration won't violate constraints        │
│ - Calculates confidence scores                         │
│ - Recommends best placement + migration plan           │
└──────────────┬──────────────────────────────────────────┘
               │

        ↓

┌─────────────────────────────────────────────────────────┐
│ Workload Migration Orchestrator (Safe Execution)       │
├─────────────────────────────────────────────────────────┤
│ - For Kubernetes: kube-scheduler integration           │
│ - For OpenStack: Nova migration API                    │
│ - For Bare Metal: Custom scripts or Terraform          │
│ - Approval workflow (or fully automated if confident)  │
│ - Monitor migration success + rollback if needed       │
└──────────────┬──────────────────────────────────────────┘
               │

        ↓

┌─────────────────────────────────────────────────────────┐
│ ClickHouse (Long-term analytics)                       │
├─────────────────────────────────────────────────────────┤
│ - Archive metrics for trend analysis                   │
│ - ML model training data (cost/power correlation)      │
│ - ROI calculation (power saved vs. migration cost)     │
└─────────────────────────────────────────────────────────┘
```

### Tool Comparison for Load-Balancing:

| Aspect | Kepler | Scaphandre | PowerAPI |
|--------|--------|-----------|----------|
| **K8s-Native** | ✓ Excellent | ~ Limited | ✗ No |
| **Process-Level** | ~ Pod-level | ✓ Excellent | ✓ Excellent |
| **Accuracy** | ±5-8% | ±3-5% | ±3-5% |
| **Overhead** | ~0.5% | ~1% | <1% |
| **Community** | Growing | Small | Very small |
| **Setup Complexity** | Low | Low | Medium |
| **Customization** | Limited | Good | Excellent |
| **Multi-Cloud** | ~ Possible | ✓ Yes | ✓ Yes |

**Recommendation:** Start with **Kepler** if on Kubernetes, **Scaphandre** if bare metal/VMs

---

## Scenario 4: Workload Efficiency Tuning

**Goal:** Understand per-application power consumption, find inefficient workloads, optimize for energy efficiency

**Requirements:**
- Per-workload/pod/container power breakdown
- Correlation with application metrics (throughput, latency)
- Historical trending
- Comparison to benchmarks or peer applications
- Integration with workload management platform

**Recommended Tooling:**

### Option A: Kubernetes-Based (Complete Solution)
**Tools:** Kepler + Prometheus + Grafana + custom correlation logic

```yaml
Architecture:
  1. Kepler measures: pod_energy_joules, pod_cpu_watts, pod_gpu_watts
  2. Prometheus scrapes pod metrics every 15-30s
  3. Correlate with app metrics:
     - Pod throughput (requests/sec)
     - Pod latency (p50, p95, p99)
     - Pod memory usage
  4. Calculate efficiency: Energy_per_Request = pod_energy / pod_throughput
  5. Identify outliers:
     - App A: 0.5 J/request (inefficient)
     - App B: 0.1 J/request (efficient)

Dashboard in Grafana:
  - Energy vs. throughput scatter plot
  - Efficiency ranking table
  - Outlier alerts (>2σ from mean)
  - Historical trending

Timeline: 3-4 weeks
Cost: $0
Accuracy: ±10-15% (per-pod power attribution)
```

### Option B: Full Observability Platform
**Tools:** Datadog, New Relic, Dynatrace (with APM data)

```yaml
Features:
  - Automatic instrumentation (no code changes)
  - Correlate power with transaction traces
  - AI-powered anomaly detection
  - Historical baseline comparisons

Example Workflow:
  1. APM detects slow endpoint (200ms vs. 50ms baseline)
  2. Correlates with power metrics
  3. Shows: This slow endpoint burns 10x more power
  4. Recommends: Optimize database queries

Advantages:
  - Integrated with application data
  - Professional dashboards
  - Expert support

Disadvantages:
  - Expensive ($500-5k/month)
  - Overkill for pure efficiency tuning
  - Vendor lock-in

Timeline: 2-3 weeks (if already using)
Cost: $500-5k/month (if not already using)
Accuracy: ±8-12%
```

### Option C: Open-Source Application-Level Tools
**Tools:** CodeCarbon, CarbonTracker, Experiment Impact Tracker (for ML jobs)

```yaml
Use Case: Measure power of specific code/jobs

Example (ML Training):
  from carbontracker.tracker import CarbonTracker
  
  tracker = CarbonTracker(epochs=10, verbose=2)
  for epoch in range(10):
      train()
      tracker.epoch()
  tracker.stop()
  
  # Output: Total energy consumed, CO2 equivalent
```

**Recommended for Workload Tuning:** Option A (Kubernetes + Kepler)
- **Why:** Best balance of accuracy, cost, and integration with workload data
- **Next Step:** Build custom comparisons and efficiency metrics

---

## Scenario 5: Multi-Cloud Cost Optimization

**Goal:** Compare power costs across on-prem, AWS, GCP, Azure; route workloads to cheapest regions considering power + compute cost

**Requirements:**
- Real power measurement (on-prem): IPMI, RAPL, DCGM
- Power estimation (cloud): CloudWatch/Cloud Monitoring + TDP
- Cost tracking from cloud billing APIs
- Regional cost comparison ($/kWh varies by location)
- Dynamic cost-based routing

**Recommended Tooling:**

### Complete Multi-Cloud Stack:

```yaml
On-Premises Datacenters:
├─ IPMI: System power (actual measurement)
├─ RAPL: CPU breakdown (actual measurement)
├─ DCGM: GPU breakdown (actual measurement)
└─ hwmon: Thermal data (actual measurement)
   └─→ Prometheus (all sources)
       └─→ ClickHouse (long-term storage)

AWS Regions:
├─ CloudWatch metrics: CPU %, Memory %
├─ Instance type specs: Lookup TDP by instance_type
├─ Estimate power: CPU_TDP × (CPU% / 100)
├─ Billing API: Get actual cloud cost
└─→ Prometheus (via CloudWatch exporter)
    └─→ ClickHouse

GCP Zones:
├─ Cloud Monitoring: CPU %, Memory %
├─ Machine type specs: Lookup TDP
├─ Estimate power: Same calculation
├─ Billing API: Get actual GCP cost
└─→ Prometheus (via Cloud Monitoring exporter)
    └─→ ClickHouse

Azure Subscriptions:
├─ Azure Monitor: Performance metrics
├─ VM SKU specs: Lookup TDP
├─ Estimate power: Same calculation
├─ Azure Cost Management API
└─→ Prometheus (via Azure exporter)
    └─→ ClickHouse

Unified Analysis Layer:
├─ Cost per region ($/kWh + compute + cooling)
├─ Power efficiency by region (PUE, renewable %)
├─ Workload routing rules:
│  ├─ CPU-bound → cheapest CPU region
│  ├─ GPU-bound (ML) → GPU-optimized region
│  └─ Interactive → low-latency region (even if pricier)
└─ Dynamic cost alerts
   └─ "Electricity prices spiked in US-EAST, migrate to US-WEST"
```

### Tools to Support Multi-Cloud Optimization:

**Primary Layer:**
- **On-Prem:** Prometheus + IPMI + RAPL + DCGM (as above)
- **Cloud:** CloudWatch/Cloud Monitoring exporters for Prometheus
- **Aggregation:** ClickHouse for cost/power correlation

**Secondary Tools:**
- **Cost Allocation:** Kubecost (if using Kubernetes)
- **FinOps:** CloudFit, CloudZero, Vantage for cost management
- **Carbon:** Green Software Foundation SCI calculator

**Recommended:** Prometheus + Grafana + custom cost routing logic
- **Why:** Complete control, integrates on-prem actual data with cloud estimates
- **Cost:** ~$0-500/month (Grafana Cloud optional)

---

## Scenario 6: Carbon-Aware Scheduling

**Goal:** Route workloads to regions with lowest carbon intensity (highest renewable %), minimize carbon footprint

**Requirements:**
- Real-time grid carbon intensity data (varies by region/hour)
- Workload flexibility (delay non-urgent jobs)
- Cost-vs-carbon tradeoff decisions

**Recommended Tooling:**

### Complete Carbon Stack:

```yaml
Carbon Data Sources:
├─ Electricity Maps API (global real-time carbon intensity)
├─ WattTime API (US-specific, high resolution)
├─ Grid carbon intensity forecasts (next 24h)
└─ Regional renewable % data

Workload Classification:
├─ Batch jobs: Flexible timing (can delay for lower carbon)
├─ Interactive: Fixed timing (can't delay)
├─ ML training: Very flexible (can delay hours)
├─ Inference: Soft real-time (can delay seconds-minutes)

Scheduling Logic:
├─ For flexible workloads:
│  ├─ Query carbon intensity forecast
│  ├─ Find lowest-carbon time window
│  ├─ Schedule job for that time (if SLA allows)
│  └─ Reduce carbon by 30-70% (vs. immediate execution)
│
├─ For fixed-timing workloads:
│  ├─ Route to lowest-carbon region currently
│  └─ Accept whatever carbon intensity exists

Tools:
├─ Kepler (K8s): Pod-level carbon tracking
├─ Scaphandre: Process-level carbon tracking
├─ Custom scheduler: Carbon-aware job queuing
├─ Grafana: Carbon dashboards + alerts
└─ ISO 14064-2 / SCI standard: Calculate official carbon metrics
```

**Recommended:** Kepler + custom scheduler + Electricity Maps API
- **Why:** Kubernetes-native, real-time carbon data, flexible scheduling
- **Expected Impact:** 20-50% carbon reduction for flexible workloads

---

## Quick Reference: Tool Selection by Scenario

| Scenario | Primary Tools | Cost | Setup Time | Accuracy |
|----------|---|---|---|---|
| **Simple Budgeting** | Prometheus + IPMI | $0 | 2-3w | ±5-10% |
| **Thermal Management** | Prometheus + hwmon + RAPL | $0 | 4-6w | ±2-3°C |
| **Hotspot Detection** | Prometheus + Kepler/Scaphandre + Grafana | $0-500/mo | 6-12w | ±5-8% |
| **Workload Efficiency** | Kepler + Prometheus + Grafana | $0 | 3-4w | ±10-15% |
| **Multi-Cloud Cost** | Prometheus + Cloud APIs + ClickHouse | $0-1k/mo | 8-12w | ±10-20% |
| **Carbon-Aware** | Kepler + Electricity Maps + custom scheduler | $100-500/mo | 6-8w | ±15-25% |

---

## Implementation Flowchart

```
Start: "What's my primary goal?"

├─ Simple cost tracking
│  └─ Prometheus + IPMI → Grafana dashboard
│     (2-3 weeks, $0)
│
├─ Hotspot detection + load balancing ← YOUR SCENARIO
│  ├─ Start: Prometheus + IPMI (Week 1-2)
│  ├─ Add: Kepler or Scaphandre (Week 3-4)
│  ├─ Add: Thermal monitoring (Week 5-6)
│  ├─ Add: Hotspot detection engine (Week 7-10)
│  ├─ Add: Migration orchestrator (Week 11-14)
│  └─ Final: ML optimization (Week 15+)
│     (14+ weeks total, $0-1k)
│
├─ Workload efficiency
│  ├─ Kepler for pod-level power
│  ├─ Correlate with app metrics
│  └─ Build efficiency benchmarks
│     (3-4 weeks, $0)
│
├─ Multi-cloud cost optimization
│  ├─ On-prem: Prometheus (full stack)
│  ├─ Cloud: CloudWatch/Cloud Monitoring
│  ├─ Aggregation: ClickHouse
│  ├─ Analysis: Custom cost routing
│  └─ Orchestration: Kubecost or custom
│     (8-12 weeks, $500-1k/mo)
│
└─ Carbon-aware scheduling
   ├─ Kepler for carbon tracking
   ├─ Electricity Maps for grid data
   ├─ Custom scheduler for carbon decisions
   └─ Monitor + measure carbon reduction
      (6-8 weeks, $100-500/mo)
```

---

## Decision Matrix by Deployment Type

### Small Team / Startup

| Scenario | Recommended Stack |
|----------|---|
| Power visibility | Prometheus + IPMI + Grafana |
| If on K8s | Add: Kepler |
| Cost | $0 |

### Mid-Size Enterprise

| Scenario | Recommended Stack |
|----------|---|
| Basic monitoring | Nlyte DCIM OR Prometheus (full) |
| Hotspot detection | Kepler/Scaphandre + custom engine |
| Cost optimization | CloudWatch + Kubecost (if K8s) |
| Cost | $50k-200k (DCIM) OR $0-1k/mo (open-source) |

### Hyperscale Operator

| Scenario | Recommended Stack |
|----------|---|
| Enterprise DCIM | Nlyte + custom integrations |
| Real-time hotspot | Kepler + custom ML model |
| Multi-cloud optimization | Custom platform + APIs |
| Carbon tracking | Kepler + Electricity Maps |
| Cost | $200k-1M+ |

---

## Open-Source Stack Recommendation for Your Load-Balancing Scenario

```
COMPLETE RECOMMENDED ARCHITECTURE:

Infrastructure:
├─ Kubernetes (if available) OR bare metal + systemd
├─ Linux kernel 5.x+ (for eBPF support)
└─ Network connectivity for metrics export

Metrics Collection ($ 0):
├─ Prometheus (core time-series DB)
│  ├─ ipmitool exporter (IPMI → Prometheus)
│  ├─ node_exporter (CPU/memory/thermal)
│  └─ [Kepler OR Scaphandre] (power breakdown)
│
├─ ClickHouse (long-term analytics storage)
├─ Telegraf (optional: system metrics aggregation)
└─ Elasticsearch (optional: log storage for auditing)

Analysis ($ 0):
├─ Grafana (dashboards + alerting)
├─ Prometheus Alertmanager (alert routing)
├─ Your custom hotspot detection engine (Python)
├─ Your custom optimizer (Python)
└─ Your custom migration orchestrator (Python/Go/Terraform)

Total Cost: $0 (completely open-source)
Effort: 12-16 weeks to full automation
Accuracy: ±5-8%
Expected ROI: 15-20% power cost savings
```

This stack is production-ready and used by companies ranging from startups to hyperscalers.

---

## References & Resources

**DCIM Tools:**
- Nlyte: nlyte.com
- Raritan Power IQ: raritan.com
- Schneider Electric EcoStruxure: se.com
- Sunbird: sunbirddcim.com

**Open-Source Energy Tools:**
- Kepler: github.com/sustainable-computing-io/kepler
- Scaphandre: github.com/hubblo-org/scaphandre
- PowerAPI: powerapi.org

**Observability Stacks:**
- Prometheus: prometheus.io
- Grafana: grafana.com
- ClickHouse: clickhouse.com
- Datadog: datadoghq.com
- Dynatrace: dynatrace.com

**Cloud APIs:**
- AWS CloudWatch: aws.amazon.com/cloudwatch
- GCP Cloud Monitoring: cloud.google.com/monitoring
- Azure Monitor: azure.microsoft.com/monitor

**Carbon Data:**
- Electricity Maps: electricitymaps.com
- WattTime: watttime.org
- Green Software Foundation: greensoftware.foundation
