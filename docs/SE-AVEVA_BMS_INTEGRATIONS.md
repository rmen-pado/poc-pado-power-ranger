# Integrating Power Monitoring Stacks with Aveva System Platform / EcoStruxure BMS

A comprehensive guide to connecting open-source power monitoring solutions (Prometheus + Kepler/Scaphandre + Grafana) with Schneider Electric's Aveva System Platform and EcoStruxure Building Management System.

---

## Executive Overview

**Integration Challenge:**
Your power monitoring stack (Prometheus, Grafana, Kepler/Scaphandre) runs independently. Aveva needs to access this data for:
- Unified dashboards (power + HVAC + lighting in one UI)
- Coordinated control (adjust cooling based on power hotspots)
- Historical analysis (correlate power with thermal events)
- Alerting (notify when power + thermal both spike)

**Aveva's Integration Approach:**
Aveva provides multiple integration pathways:

| Layer | Mechanism | Best For | Complexity |
|-------|-----------|----------|-----------|
| **Device Level** | OPC UA / OPC DA | Native connectivity | Low |
| **Gateway Level** | Middleware (TOP Server, DataHub, OPC Router) | Protocol translation | Medium |
| **API Level** | REST/SOAP web services | Custom integrations | Medium |
| **Message Level** | MQTT / Message brokers | Event-driven architecture | Low |
| **Database Level** | Direct SQL/ODBC | Historical data access | High |

---

## Integration Architecture

### Option 1: OPC UA Gateway (Recommended for Most Cases)

**Architecture:**
```
Power Monitoring Stack          Aveva System Platform
─────────────────────────────  ──────────────────────

Prometheus                      Aveva OI Gateway
  ↓ (Prometheus exporter)       (OPC UA Client)
  │                             ↓
  └──→ Prometheus endpoint      Configuration
      :9090/metrics            ├─ Add OPC UA connection
                               ├─ Point to gateway server
      ↑ (scrapes)              └─ Browse/select items
  │
Kepler/Scaphandre (on K8s)     System Platform
  └──→ Pod/process power       (ingests via OI Gateway)
      metrics into Prometheus   ├─ Device Integration (DI)
                               ├─ Tag mapping
                               └─ Histor storage
   
  ↓
Grafana (optional visualization)
└─ Renders Prometheus metrics
```

**Key Insight:** Aveva's **OI Gateway** acts as an OPC UA client, reading from external OPC UA servers. Your Prometheus metrics need to be exposed via an OPC UA server.

**Recommended Solution: Prometheus → OPC UA Bridge**

Two approaches:

#### A. Direct OPC UA Exporter (Simplest)
**Tool:** `prometheus-opc-ua-bridge` (or similar OSS tool)

```yaml
# Setup
1. Install OPC UA to Prometheus bridge
   - Converts Prometheus metrics to OPC UA namespace
   - Runs as standalone service
   - Exposes metrics at opc.tcp://localhost:4840

2. Configure Aveva OI Gateway to connect
   - Point to localhost:4840
   - Browse Prometheus metrics namespace
   - Map metrics to Aveva tags
   - Set update frequency (1-30s)

3. Aveva System Platform receives:
   - /Prometheus/host_power_watts
   - /Prometheus/cpu_power_watts
   - /Prometheus/gpu_power_watts
   - /Prometheus/thermal_temp_celsius
   - etc.

Timeline: 1-2 weeks
Complexity: Low
Cost: $0 (OSS)
Overhead: <1%
```

#### B. Middleware Gateway (More Flexible)
**Tools:** OPC Router, TOP Server, Cogent DataHub

These act as OPC UA servers that can bridge Prometheus to Aveva:

```yaml
# Setup
Prometheus                TOP Server                   Aveva OI Gateway
  ↓                       ├─ Prometheus plugin         (OPC UA Client)
  │ (metrics)             ├─ OPC UA Server             ↓
  └──→ :9090/metrics      ├─ MQTT client             System Platform
  
    TOP Server:           OI Gateway:
    - Connects to         - Browse TOP Server
      Prometheus via        OPC UA namespace
      HTTP API            - Map to System Platform
    - Normalizes metrics  - Create device integrations
    - Exposes OPC UA      - Store in historian
      server
```

**Why Middleware is Better:**
- Protocol translation (not just OPC UA)
- Advanced filtering/aggregation
- MQTT support for event streaming
- Built-in security/authentication
- Historical storage options

---

## Integration Method 1: Native OPC UA (Recommended)

### Step-by-Step Implementation

#### Phase 1: Enable OPC UA on Prometheus (Week 1)

**Option 1A: Use Prometheus OPC UA Exporter**

```bash
# Install prometheus-opc-ua-bridge
git clone https://github.com/[author]/prometheus-opc-ua-bridge
cd prometheus-opc-ua-bridge

# Configure
cat > config.yaml <<EOF
prometheus_url: http://localhost:9090
opc_ua:
  endpoint: opc.tcp://0.0.0.0:4840
  namespace: Prometheus
  update_interval: 10s
  
metrics_whitelist:
  - node_power_*
  - kepler_container_*
  - scaphandre_*
  - system_power_*
EOF

# Run
python3 exporter.py --config config.yaml
```

**Result:** OPC UA server running at `opc.tcp://localhost:4840`

#### Phase 2: Configure Aveva OI Gateway (Week 2)

**In Aveva System Platform Management Console (SMC):**

```
1. Navigate to:
   Operations Integration Server Manager
   ↓ Node
   ↓ Operations Integration Supervisory Servers
   ↓ OI.GATEWAY.3 (OPC DA ProgID)
   ↓ Configuration

2. Right-click → "Add OPCUA Connection"

3. Configure connection:
   Connection Name: "PrometheusMetrics"
   OPCUA Server Details:
     Server Node: localhost  (or IP of Prometheus host)
     OPCUA Endpoint: opc.tcp://localhost:4840
     Port: 4840
     Update Interval: 10000 ms (10 seconds)
     
4. Click Test Connection
   → May show certificate warning (expected)
   → Accept certificate exchange

5. Certificate Trust (if needed):
   On Prometheus host:
   C:\ProgramData\AVEVA\PCS\OPC UA Rejected Client Certificates\certs
   ├─ Find OI Gateway certificate (.der file)
   ├─ Right-click → Install Certificate
   └─ Select "Local Machine" → "Trusted People"
```

**Result:** OI Gateway can now browse Prometheus OPC UA namespace

#### Phase 3: Create Device Integration in Aveva (Week 2-3)

**In Aveva ArchestrA IDE:**

```xml
<!-- Create Device Integration for Power Metrics -->

<ObjectTemplateDef Name="PrometheusMetrics">
  <ParentObjectTemplate Value="BasicDevice" />
  <Attribute Name="Description" Value="Power metrics from Prometheus" />
  
  <!-- System Power -->
  <Attribute Name="SystemPowerWatts">
    <Expression 
      Expression="'OI Gateway'.PrometheusMetrics.host_power_watts"
      DataType="Real"
      Update_Interval="10s"
      ReturnValue="Quality" />
  </Attribute>
  
  <!-- CPU Power -->
  <Attribute Name="CPUPowerWatts">
    <Expression 
      Expression="'OI Gateway'.PrometheusMetrics.rapl_power_watts"
      DataType="Real"
      Update_Interval="10s" />
  </Attribute>
  
  <!-- GPU Power -->
  <Attribute Name="GPUPowerWatts">
    <Expression 
      Expression="'OI Gateway'.PrometheusMetrics.dcgm_power_watts"
      DataType="Real"
      Update_Interval="10s" />
  </Attribute>
  
  <!-- Temperature -->
  <Attribute Name="PeakTemperature">
    <Expression 
      Expression="'OI Gateway'.PrometheusMetrics.max_temp_celsius"
      DataType="Real"
      Update_Interval="10s" />
  </Attribute>
  
  <!-- Hotspot Detection -->
  <Attribute Name="IsHotspot" DataType="Boolean">
    <Expression 
      Expression="GPUPowerWatts > 350"
      EvalOnChange="True" />
  </Attribute>
  
</ObjectTemplateDef>
```

**Deploy in System Platform:**

```
1. Create instance of PrometheusMetrics device
2. Configure OPC connection to OI Gateway
3. Map Prometheus tags to Aveva attributes
4. Test data flow:
   ├─ Watch System Platform tag values
   ├─ Verify they update from Prometheus
   └─ Check historian storage
```

#### Phase 4: Create Unified Dashboards (Week 3-4)

**Aveva Building Operation Dashboard:**

```
Layout:
┌─────────────────────────────────────────────────┐
│ Power Monitoring - HVAC Correlation             │
├─────────────────────────────────────────────────┤
│                                                 │
│ Power Metrics         HVAC Metrics              │
│ ┌──────────────────┐ ┌─────────────────┐       │
│ │ System: 1200W    │ │ Inlet: 22°C     │       │
│ │ CPU: 200W        │ │ Supply: 15°C    │       │
│ │ GPU: 850W        │ │ Return: 28°C    │       │
│ │ Cooling: 150W    │ │ Fan: 2000 RPM   │       │
│ └──────────────────┘ └─────────────────┘       │
│                                                 │
│ Trends (24 hours):                              │
│ Power: ↗ (trending up)     Alerts:             │
│ Temp:  ↗ (trending up)     ⚠ GPU hotspot      │
│ PUE:   → (stable)          ⚠ Cooling strain   │
│                                                 │
└─────────────────────────────────────────────────┘
```

**In Aveva SpaceLogic / InTouch:**

```python
# Trend analysis script
if SystemPowerWatts > 1000 AND PeakTemperature > 35:
    Alert("Power + Thermal hotspot detected")
    SendNotification("ops-team@company.com")
    LogToHistorian("hotspot_event", current_values)
    
# Recommend action
if IsHotspot == True:
    Recommendation = "Migrate high-power workloads"
    SendToOptimizer("trigger_migration_check")
```

---

## Integration Method 2: MQTT Event Stream (Alternative/Complementary)

**For real-time event-driven architecture:**

```yaml
# Setup
Prometheus                    MQTT Broker                 Aveva System Platform
  │                           (Mosquitto/HiveMQ)          (MQTT Client)
  └─→ Prometheus MQTT         ├─ Power metrics topic      └─ Subscribe to topics
      exporter                ├─ Hotspot alerts          
      ├─ /power/system        ├─ Thermal events          Received:
      ├─ /power/cpu           └─ Efficiency metrics      ├─ Real-time updates
      ├─ /power/gpu                                      ├─ No polling delay
      ├─ /hotspot/detected    Advantages:               ├─ Event-driven
      └─ /thermal/warning     - Millisecond latency      └─ Pub/Sub model
                              - Efficient bandwidth
                              - Stateless
```

**Prometheus MQTT Exporter Setup:**

```bash
# Install exporter
pip install prometheus-mqtt-exporter

# Configure
cat > mqtt_config.yaml <<EOF
mqtt:
  broker: mqtt.company.local
  port: 1883
  username: prometheus
  password: [password]
  topics:
    - /datacenter/power/#
    - /hotspot/alerts/#
    - /thermal/events/#

prometheus:
  url: http://localhost:9090
  scrape_interval: 10s
  
publish:
  interval: 5s
  qos: 1
  retain: false
EOF

# Run
python3 -m prometheus_mqtt_exporter --config mqtt_config.yaml
```

**Aveva MQTT Integration:**

```xml
<!-- Aveva can subscribe to MQTT topics directly -->
<Attribute Name="HotspotAlert">
  <MQTTSubscriber
    Topic="hotspot/detected"
    Parser="JSON"
    Mapping="payload.server_id" />
</Attribute>

<Attribute Name="PowerTrend">
  <MQTTSubscriber
    Topic="power/trend"
    Parser="JSON" 
    Mapping="payload.direction" />
</Attribute>
```

---

## Integration Method 3: REST API / Web Services (Maximum Flexibility)

**For custom integrations:**

```yaml
# Prometheus exposes REST API
GET /api/v1/query?query=system_power_watts

Aveva OI Gateway can:
├─ Poll Prometheus REST API (via custom device driver)
├─ Parse JSON responses
├─ Map to tags/attributes
└─ Store in historian

OR

Aveva System Platform can:
├─ Call REST API via script
├─ Trigger actions based on response
└─ Publish results to local tags
```

**Example Aveva Script (VBScript or Python):**

```vbscript
' Query Prometheus for current power
Set XMLhttp = CreateObject("MSXML2.XMLHTTP")
XMLhttp.Open "GET", "http://prometheus:9090/api/v1/query?query=system_power_watts", False
XMLhttp.Send

If XMLhttp.Status = 200 Then
    response = XMLhttp.ResponseText
    ' Parse JSON and extract value
    SystemPower = ExtractFromJSON(response, "value[1]")
    ' Store in tag
    Set root = GetObject("winmgmts:")
    Set tag = root.Get("AVEVA:SystemPower")
    tag.Value = SystemPower
End If
```

---

## Integration Method 4: Database Sync (for Historical Analysis)

**For post-event analysis and ML model training:**

```yaml
# Prometheus → ClickHouse (or any RDBMS)
Prometheus Exporter
  ↓ (exports metrics)
ClickHouse
  ├─ power_metrics table
  ├─ thermal_events table
  └─ hotspot_incidents table

Aveva can:
├─ Query ClickHouse via ODBC/JDBC
├─ Pull historical data
├─ Correlate power with HVAC events
└─ Generate reports

Architecture:
┌──────────────────────────────────┐
│ Remote Query Service (RQS)       │
├──────────────────────────────────┤
│ ODBC Connection to ClickHouse    │
│ ├─ SELECT power WHERE date > ... │
│ ├─ SELECT temp WHERE hotspot ... │
│ └─ JOIN on timestamp             │
└──────────────────────────────────┘
         ↓
    Aveva Historian
    (stores correlations)
```

**SQL Example:**

```sql
-- Query: When thermal throttling occurred,
-- what was the power consumption?

SELECT 
  p.timestamp,
  p.system_power_watts,
  p.cpu_power_watts,
  p.gpu_power_watts,
  t.cpu_temp_celsius,
  t.gpu_temp_celsius,
  t.throttle_event
FROM power_metrics p
JOIN thermal_events t ON p.timestamp = t.timestamp
WHERE t.throttle_event = 1
ORDER BY p.timestamp DESC
LIMIT 100
```

---

## Deployment Architecture Recommendation

**For Your Load-Balancing Scenario:**

```
Layer 1: Data Collection (On-Prem)
┌──────────────────────────────────────────┐
│ Servers (IPMI, RAPL, DCGM)              │
│ ↓                                        │
│ Prometheus + Kepler/Scaphandre          │
│ ├─ Time-series metrics storage          │
│ ├─ 14-day retention                     │
│ └─ Prometheus UI at :9090               │
└──────────────────────────────────────────┘

Layer 2: Integration (Bridge to Aveva)
┌──────────────────────────────────────────┐
│ OPC UA Bridge (Primary)                  │
│ ├─ Converts Prometheus metrics to OPC UA │
│ ├─ Exposes at opc.tcp://localhost:4840  │
│ ├─ Real-time data push (10s intervals)  │
│ └─ Certificate-based security           │
│                                          │
│ MQTT Broker (Secondary - Events)        │
│ ├─ Hotspot alerts                       │
│ ├─ Thermal warnings                     │
│ └─ Low-latency event delivery           │
│                                          │
│ ClickHouse (Historical)                 │
│ ├─ Long-term storage (1+ years)         │
│ ├─ SQL queries for analysis             │
│ └─ ML training data                     │
└──────────────────────────────────────────┘

Layer 3: Aveva Integration
┌──────────────────────────────────────────┐
│ OI Gateway                               │
│ ├─ OPC UA Client → OPC UA Bridge        │
│ ├─ Browses/subscribes to metrics        │
│ └─ Updates Aveva tags in real-time      │
│                                          │
│ Device Integration Objects              │
│ ├─ PrometheusMetrics (type)             │
│ ├─ PowerMonitoring (instance)           │
│ └─ Thermal-Power Correlations           │
│                                          │
│ Aveva System Platform                   │
│ ├─ Historian (stores metrics)           │
│ ├─ Scripts (trigger actions)            │
│ └─ Dashboards (unified UI)              │
└──────────────────────────────────────────┘

Layer 4: Visualization & Control
┌──────────────────────────────────────────┐
│ Aveva Building Operation                │
│ ├─ Power + HVAC Dashboard               │
│ ├─ Real-time alerts                     │
│ └─ Corrective actions                   │
│                                          │
│ Grafana (Optional - Team Use)           │
│ ├─ Detailed power analysis              │
│ ├─ Trend forecasting                    │
│ └─ Engineering dashboards               │
└──────────────────────────────────────────┘

Data Flow Timeline:
t=0s:   Power spike on GPU (hotspot detected)
t=0.1s: Kepler/Scaphandre metric updated
t=5s:   Prometheus scrapes and stores
t=10s:  OPC UA bridge pushes to Aveva
t=15s:  Aveva tag updated + historian record
t=20s:  Dashboard updated, alert triggered
t=30s:  Action recommended (migration/cooling)
```

---

## Security Considerations

### OPC UA Security

**Certificate Management:**

```bash
# Generate self-signed certificates for OPC UA
openssl req -x509 -newkey rsa:2048 -keyout key.pem \
  -out cert.pem -days 365 -nodes \
  -subj "/CN=PrometheusOPCUA"

# Configure Aveva to trust certificate
# Path: C:\ProgramData\AVEVA\PCS\OPC UA Rejected Client Certificates\certs
# Action: Move to "Trusted" folder
```

**Authentication Options:**

| Level | Security | Effort | Recommendation |
|-------|----------|--------|---|
| **None** | Low | None | Dev only |
| **Signed certificates** | Medium | Medium | Test environments |
| **Username/password** | Medium | Low | Production |
| **Kerberos/AD** | High | High | Enterprise |

### Network Isolation

```
Production Network (Aveva)
├─ DMZ for OPC UA Gateway
├─ Firewall rules:
│  ├─ Inbound: OPC UA (4840) from Aveva only
│  ├─ Outbound: None (no data egress)
│  └─ Management: SSH key-based only
└─ No direct internet access
```

### Monitoring Access

```yaml
Audit Logging:
  - All OPC UA connections logged
  - Data modifications tracked
  - Failed authentications recorded
  - Anomalous access patterns flagged
  
Compliance:
  - SOC 2 compliance if regulated
  - GDPR data retention policies
  - API rate limiting (prevent DoS)
  - Encrypted data at rest (ClickHouse)
```

---

## Implementation Timeline

| Phase | Task | Duration | Dependencies |
|-------|------|----------|---|
| **1** | Design & planning | 1 week | Aveva expertise review |
| **2** | Setup Prometheus OPC UA bridge | 1-2 weeks | Network access |
| **3** | Configure Aveva OI Gateway | 1-2 weeks | Phase 2 complete |
| **4** | Create device integrations | 1-2 weeks | Phase 3 complete |
| **5** | Test data flow end-to-end | 1 week | Phase 4 complete |
| **6** | Build dashboards | 1-2 weeks | Phase 5 complete |
| **7** | Security hardening | 1 week | Ongoing |
| **8** | User training & deployment | 1 week | Phase 7 complete |

**Total: 8-13 weeks**

---

## Troubleshooting

### OPC UA Connection Issues

**Problem:** "Cannot connect to OPC UA server"
```
Solution:
1. Check OPC UA bridge is running
   netstat -an | grep 4840

2. Test connection from Aveva machine
   telnet <prometheus_host> 4840

3. Verify firewall allows 4840
   ufw allow 4840/tcp

4. Check certificate trust
   C:\ProgramData\AVEVA\PCS\OPC UA Rejected Client Certificates\certs
```

**Problem:** "No metrics available to browse"
```
Solution:
1. Verify Prometheus has data
   curl http://localhost:9090/api/v1/targets

2. Check OPC UA bridge logs
   tail -f /var/log/opc_ua_bridge.log

3. Restart bridge
   systemctl restart prometheus-opc-ua-bridge
```

### Data Flow Issues

**Problem:** "Aveva tags not updating"
```
Solution:
1. Check OI Gateway connection status
   Aveva SMC → OI Gateway → Test

2. Verify update interval
   Should not exceed 30 seconds

3. Check data quality
   OPC UA may mark bad quality if stale

4. Restart OI Gateway service
```

**Problem:** "Historian not recording metrics"
```
Solution:
1. Enable archiving on attributes
   Aveva IDE → Properties → Storage

2. Verify historian service running
   Aveva Management Console

3. Check disk space on historian
   df -h /path/to/historian

4. Restart historian service
```

---

## Validation Checklist

- [ ] OPC UA bridge running and listening on 4840
- [ ] Aveva OI Gateway can connect to OPC UA bridge
- [ ] Prometheus metrics visible in OI Gateway namespace browser
- [ ] Aveva device integration created and configured
- [ ] Tags receiving updates (watch tag values in real-time)
- [ ] Historian recording metrics (check historical data)
- [ ] Dashboard displays power + thermal data correctly
- [ ] Alerts trigger when thresholds exceeded
- [ ] MQTT topic publishing (if using event stream)
- [ ] ClickHouse receiving data (if using historical DB)
- [ ] Security certificates trusted (no warnings)
- [ ] Network isolation verified
- [ ] User access tested from multiple machines

---

## References

**Aveva Documentation:**
- Aveva System Platform OPC UA: https://www.aveva.com/
- OI Gateway Configuration: Product documentation
- Building Operation Integration: Product help

**Third-Party Integration Tools:**
- OPC Router: softwaretoolbox.com/blog/opc-router-aveva
- TOP Server: softwaretoolbox.com/blog/topserver-aveva
- Cogent DataHub: softwaretoolbox.com/blog/cogent-datahub-aveva

**Our Power Monitoring Stack:**
- Prometheus: prometheus.io
- Kepler: github.com/sustainable-computing-io/kepler
- Scaphandre: github.com/hubblo-org/scaphandre
- Grafana: grafana.com

---

## Next Steps

1. **Assess Current Aveva Setup**
   - Version (System Platform 2020+ recommended for OPC UA)
   - OI Gateway availability
   - Network connectivity to monitoring servers

2. **Pilot Integration**
   - Start with non-critical metrics (temperature)
   - Test on development Aveva instance
   - Validate data flow end-to-end

3. **Gradual Rollout**
   - Add system power metrics
   - Add component-level power (CPU, GPU)
   - Integrate hotspot detection logic
   - Deploy control actions

4. **Optimize**
   - Tune update intervals
   - Add machine learning for predictions
   - Integrate with other BMS systems
   - Achieve full automation

This integration enables your power monitoring stack to become a first-class citizen in Aveva, enabling unified operational visibility and control.
