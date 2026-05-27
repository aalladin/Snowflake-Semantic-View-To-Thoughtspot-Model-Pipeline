# Step 6: End-to-End Quickstart Walkthrough

Follow this guide from zero to a working ThoughtSpot Liveboard powered by a Snowflake Semantic View.

> **Time:** ~30 minutes
> **Dataset:** IoT Manufacturing (included) or bring your own

---

## Phase 1: Snowflake Setup (10 minutes)

### 1.1 Create the Schema

```sql
CREATE SCHEMA IF NOT EXISTS ONETEAM.IOT_MANUFACTURING
  COMMENT = 'Star schema for IoT manufacturing analytics';
```

### 1.2 Run the DDL Scripts

Execute in Snowsight:
1. `sql/01-create-schema.sql` — Creates all 10 tables
2. `sql/02-populate-data.sql` — Generates 650K+ rows of sample data
3. `sql/03-add-descriptions.sql` — Adds AI-friendly column descriptions

### 1.3 Verify

```sql
SELECT 'DIM_PLANTS' AS TBL, COUNT(*) AS ROWS FROM ONETEAM.IOT_MANUFACTURING.DIM_PLANTS
UNION ALL SELECT 'DIM_MACHINES', COUNT(*) FROM ONETEAM.IOT_MANUFACTURING.DIM_MACHINES
UNION ALL SELECT 'DIM_SENSORS', COUNT(*) FROM ONETEAM.IOT_MANUFACTURING.DIM_SENSORS
UNION ALL SELECT 'FACT_SENSOR_READINGS', COUNT(*) FROM ONETEAM.IOT_MANUFACTURING.FACT_SENSOR_READINGS
UNION ALL SELECT 'FACT_PRODUCTION_OUTPUT', COUNT(*) FROM ONETEAM.IOT_MANUFACTURING.FACT_PRODUCTION_OUTPUT
UNION ALL SELECT 'FACT_MACHINE_DOWNTIME', COUNT(*) FROM ONETEAM.IOT_MANUFACTURING.FACT_MACHINE_DOWNTIME
UNION ALL SELECT 'FACT_MAINTENANCE_ORDERS', COUNT(*) FROM ONETEAM.IOT_MANUFACTURING.FACT_MAINTENANCE_ORDERS;
```

---

## Phase 2: Semantic View (5 minutes)

### 2.1 Create the Semantic View

Execute `sql/04-create-semantic-view.sql`

### 2.2 Test with Cortex Analyst

Ask in Snowsight's Cortex Analyst (or via API):
> "What is the total downtime cost by region?"

Cortex Analyst will generate SQL against the semantic view and return results.

---

## Phase 3: ThoughtSpot Connection (5 minutes)

### 3.1 Generate a Token

In ThoughtSpot: **Develop** → **REST API v2.0** → `POST /api/rest/2.0/auth/token/full`

Set `token_expiry_duration: 2592000` (30 days).

### 3.2 Store Credentials in Snowflake

```sql
-- Create/update the secret
ALTER SECRET SKILLS.PUBLIC.THOUGHTSPOT_TOKEN_SNOWFLAKE
  SET SECRET_STRING = '{your_new_token}';

-- Update profile expiry
UPDATE SKILLS.PUBLIC.THOUGHTSPOT_PROFILES
SET TOKEN_EXPIRES_AT = DATEADD(DAY, 30, CURRENT_TIMESTAMP()),
    BASE_URL = 'https://{your_cluster}.thoughtspot.cloud',
    USERNAME = '{your_ts_username}',
    UPDATED_AT = CURRENT_TIMESTAMP()
WHERE NAME = 'snowflake';
```

### 3.3 Verify

```sql
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_LIST_CONNECTIONS('snowflake');
-- Should return your connections list
```

---

## Phase 4: Sync to ThoughtSpot (10 minutes)

### 4.1 Create Table Objects

Import all table TMLs (see `tml/tables/` directory):

```sql
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_IMPORT_TML('snowflake', ARRAY_CONSTRUCT(
  $${dim_plants_tml}$$,
  $${dim_machines_tml}$$,
  $${dim_sensors_tml}$$
), FALSE);
```

### 4.2 Sync Tables in ThoughtSpot

In ThoughtSpot UI:
1. **Data** → **Connections** → your connection → **Edit**
2. Navigate to `ONETEAM` → `IOT_MANUFACTURING`
3. Select all tables → **Update**

### 4.3 Import the Model

```sql
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_IMPORT_TML('snowflake', ARRAY_CONSTRUCT($$
{model_tml}
$$), FALSE);
```

### 4.4 Verify in ThoughtSpot

1. Go to **Data** → search for "IoT Manufacturing Analytics"
2. Click on the model → verify columns and joins look correct
3. Try a search: "total downtime cost by region"

---

## Phase 5: Build a Liveboard (5 minutes)

### Suggested Visualizations

| Chart | Search Query |
|-------|-------------|
| KPI Card | `total units produced` |
| Bar Chart | `downtime cost usd by region` |
| Line Chart | `yield pct by production date monthly` |
| Pie Chart | `maintenance type count` |
| Table | `machine name downtime minutes top 10` |
| Scatter | `sensor value vs anomaly score` |

### Create the Liveboard

1. **Search** on the IoT Manufacturing Analytics model
2. Enter queries above one at a time
3. Pin each to a new Liveboard: "IoT Manufacturing Operations"
4. Arrange tiles in the Liveboard editor

---

## Using CoCo Instead (Automated)

If you have the CoCo skills installed, you can do all of Phase 4 in one command:

> "Convert the semantic view ONETEAM.IOT_MANUFACTURING.SV_IOT_MANUFACTURING to a ThoughtSpot model using the snowflake profile and Snowflake_I0T connection"

CoCo will:
1. Read the semantic view DDL
2. Parse all tables, relationships, dimensions, metrics
3. Check which tables exist in ThoughtSpot
4. Create missing Table objects
5. Build the Model TML with proper joins and formula translation
6. Import via the stored procedures

---

## What You've Built

```
┌─────────────────────────────────────────────────────────┐
│ Snowflake                                               │
│                                                         │
│  IOT_MANUFACTURING schema (10 tables, 650K+ rows)      │
│         ↓                                               │
│  SV_IOT_MANUFACTURING (semantic view)                   │
│         ↓                                               │
│  Cortex Analyst (natural language SQL)                   │
└────────────────────────┬────────────────────────────────┘
                         │
                    API Bridge
                         │
┌────────────────────────▼────────────────────────────────┐
│ ThoughtSpot                                             │
│                                                         │
│  9 Table Objects → IoT Manufacturing Analytics Model    │
│         ↓                                               │
│  Liveboard: IoT Manufacturing Operations                │
│  (KPIs, charts, tables - all AI-searchable)             │
└─────────────────────────────────────────────────────────┘
```

---

## Next Steps

### Add Manufacturing KPI Formulas to the Model

Export the model TML, add these formulas, and re-import:

**OEE (Overall Equipment Effectiveness)**
```yaml
- id: oee_pct
  name: OEE Pct
  expr: >-
    ( ( sum ( [FACT_PRODUCTION_OUTPUT_IOT_MFG::UNITS_PRODUCED] ) /
    sum ( [FACT_PRODUCTION_OUTPUT_IOT_MFG::TARGET_UNITS] ) ) *
    ( ( sum ( [FACT_PRODUCTION_OUTPUT_IOT_MFG::UNITS_PRODUCED] ) -
    sum ( [FACT_PRODUCTION_OUTPUT_IOT_MFG::UNITS_DEFECTIVE] ) -
    sum ( [FACT_PRODUCTION_OUTPUT_IOT_MFG::SCRAP_UNITS] ) ) /
    sum ( [FACT_PRODUCTION_OUTPUT_IOT_MFG::UNITS_PRODUCED] ) ) ) * 100
  properties:
    column_type: MEASURE
```

**MTBF (Mean Time Between Failures) — in hours**
```yaml
- id: mtbf_hours
  name: MTBF Hours
  expr: >-
    ( count ( [FACT_PRODUCTION_OUTPUT_IOT_MFG::PRODUCTION_ID] ) * 8 ) /
    count ( [FACT_MACHINE_DOWNTIME_IOT_MFG::DOWNTIME_ID] )
  properties:
    column_type: MEASURE
```

**MTTR (Mean Time To Repair) — in minutes**
```yaml
- id: mttr_minutes
  name: MTTR Minutes
  expr: >-
    sum ( [FACT_MACHINE_DOWNTIME_IOT_MFG::DURATION_MINUTES] ) /
    count ( [FACT_MACHINE_DOWNTIME_IOT_MFG::DOWNTIME_ID] )
  properties:
    column_type: MEASURE
```

To apply these:

```sql
-- 1. Export current model
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_EXPORT_TML('snowflake', ARRAY_CONSTRUCT('{MODEL_GUID}'));

-- 2. Add the formulas to the TML's formulas[] section

-- 3. Re-import with the model's GUID to update in place
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_IMPORT_TML('snowflake', ARRAY_CONSTRUCT($$
{updated_model_tml_with_guid}
$$), FALSE);
```

---

### Sync ThoughtSpot Changes Back to Snowflake

If you modify the model in ThoughtSpot (add columns, rename fields, create formulas), use the reverse skill to push those changes back into a Snowflake Semantic View:

```
/ts-convert-to-snowflake-sv
```

Then tell CoCo:
> "Convert the ThoughtSpot model 'IoT Manufacturing Analytics' to a Snowflake Semantic View"

CoCo will:
1. Search ThoughtSpot for the model
2. Export the model's TML definition
3. Map ThoughtSpot columns, joins, and formulas back to Snowflake Semantic View YAML
4. Translate ThoughtSpot formula syntax to SQL expressions
5. Create or replace the Semantic View via `SYSTEM$CREATE_SEMANTIC_VIEW_FROM_YAML`

This enables a **bidirectional sync** workflow:

```
Snowflake Semantic View
        ↕ (ts-convert-from/to-snowflake-sv)
ThoughtSpot Model
```

**Use cases:**
- A ThoughtSpot analyst adds a calculated field → sync it back so Cortex Analyst can use it too
- A data engineer adds new metrics in the Semantic View → push to ThoughtSpot so Spotter picks them up
- Keep both systems as the single source of truth for business logic

---

### Additional Next Steps

- Set up scheduled token refresh (create a Snowflake Task that calls the ThoughtSpot token API)
- Build additional Liveboards for different audiences (executives, plant managers, maintenance teams)
- Add data quality checks (compare row counts between Snowflake and ThoughtSpot periodically)
