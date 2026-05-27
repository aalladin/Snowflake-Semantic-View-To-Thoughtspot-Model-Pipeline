# Step 7: Testing & Validating the Pipeline

How to test the ThoughtSpot agent skills and validate that your Snowflake Semantic View produces identical results to the ThoughtSpot Model.

---

## Invoking CoCo Skills

There are two ways to trigger a skill in CoCo:

### Method 1: Slash Command (Direct)

Type the skill name with a `/` prefix to invoke it immediately:

```
/ts-convert-from-snowflake-sv
/ts-convert-to-snowflake-sv
/ts-profile-thoughtspot
/ts-setup-sv
```

This directly loads the skill by its exact name — no ambiguity.

### Method 2: Natural Language (Matched)

Type a natural language prompt and CoCo matches it to the best skill:

```
Convert the semantic view ONETEAM.IOT_MANUFACTURING.SV_IOT_MANUFACTURING to a ThoughtSpot model
```

CoCo scans `.snowflake/cortex/skills/*/SKILL.md` files, matches your prompt against each skill's `description:` field in the YAML frontmatter, and loads the best match.

### Comparison

| Method | Example | Best For |
|--------|---------|----------|
| **Slash command** | `/ts-convert-from-snowflake-sv` | You know exactly which skill to run |
| **Natural language** | "Convert my SV to ThoughtSpot" | Exploratory, conversational use |

Both methods load the same `SKILL.md` and follow its step-by-step instructions.

---

## Testing Each Skill

### `/ts-profile-thoughtspot` — Manage Connections

```
/ts-profile-thoughtspot
```

Then tell CoCo what you want:
- "Test my ThoughtSpot connection"
- "List my profiles"
- "Refresh my token"

### `/ts-setup-sv` — Install Procedures

```
/ts-setup-sv
```

CoCo will check for missing/outdated procedures and install them.

### `/ts-convert-from-snowflake-sv` — Snowflake → ThoughtSpot

```
/ts-convert-from-snowflake-sv
```

Then tell CoCo:
- "Convert ONETEAM.IOT_MANUFACTURING.SV_IOT_MANUFACTURING"

CoCo will:
1. Read the Semantic View's structure (dimensions, metrics, descriptions, synonyms)
2. Generate the equivalent ThoughtSpot Model via the ThoughtSpot APIs
3. Return the new Model's name and a link to it in ThoughtSpot

### `/ts-convert-to-snowflake-sv` — ThoughtSpot → Snowflake

```
/ts-convert-to-snowflake-sv
```

Then tell CoCo:
- "Convert the ThoughtSpot model 'IoT Manufacturing Analytics' to a Snowflake Semantic View"

---

## Testing via SQL (Without CoCo)

You can also call the stored procedures directly:

```sql
-- List ThoughtSpot connections
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_LIST_CONNECTIONS('snowflake');

-- Search for models
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_SEARCH_MODELS('snowflake', ARRAY_CONSTRUCT('IoT Manufacturing'), FALSE);

-- Export a model's TML
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_EXPORT_TML('snowflake', ARRAY_CONSTRUCT('{MODEL_GUID}'));

-- Import TML (validate only)
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_IMPORT_TML('snowflake', ARRAY_CONSTRUCT($${tml_content}$$), TRUE);

-- Import TML (for real)
CALL TS_AGENT_DEMO.AGENT_SKILLS.TS_IMPORT_TML('snowflake', ARRAY_CONSTRUCT($${tml_content}$$), FALSE);
```

---

## Validating SV ↔ Model Parity

After syncing, verify that the Snowflake Semantic View and ThoughtSpot Model return identical results.

### Step 1: Query the Semantic View via Cortex Analyst

Ask Cortex Analyst a question — it generates SQL grounded by the semantic view:

```sql
-- Example: Total downtime cost by region
-- Cortex Analyst generates:
SELECT p.region_dim, ROUND(SUM(d.cost_impact_raw), 2) AS total_downtime_cost
FROM ONETEAM.IOT_MANUFACTURING.FACT_MACHINE_DOWNTIME d
LEFT OUTER JOIN ONETEAM.IOT_MANUFACTURING.DIM_MACHINES m ON d.machine_id = m.machine_id
LEFT OUTER JOIN ONETEAM.IOT_MANUFACTURING.DIM_PLANTS p ON m.plant_id = p.plant_id
GROUP BY p.region_dim
ORDER BY total_downtime_cost DESC;
```

### Step 2: Run the Equivalent Model Query

The ThoughtSpot model uses `INNER JOIN` (matching its TML join type):

```sql
SELECT p.REGION, ROUND(SUM(d.COST_IMPACT_USD), 2) AS total_downtime_cost
FROM ONETEAM.IOT_MANUFACTURING.FACT_MACHINE_DOWNTIME d
INNER JOIN ONETEAM.IOT_MANUFACTURING.DIM_MACHINES m ON d.MACHINE_ID = m.MACHINE_ID
INNER JOIN ONETEAM.IOT_MANUFACTURING.DIM_PLANTS p ON m.PLANT_ID = p.PLANT_ID
GROUP BY p.REGION
ORDER BY total_downtime_cost DESC;
```

### Step 3: Compare

Both should return:

```
REGION              TOTAL_DOWNTIME_COST
APAC                2,211,082.00
North America       2,143,057.82
Latin America         748,768.68
EMEA                  748,470.33
```

### Key Difference to Watch

| Semantic View | ThoughtSpot Model |
|---------------|-------------------|
| `LEFT OUTER JOIN` | `INNER JOIN` |
| Includes orphan FK rows (NULLs) | Excludes orphan FK rows |

If your data has clean referential integrity (no orphan FKs), results will be identical. If not, the SV will show more rows with NULL dimension values.

---

## Validation Checklist

Run these comparisons to fully validate:

| Query | What It Tests |
|-------|--------------|
| Total downtime cost by region | Fact-to-dim join, SUM aggregation |
| Units produced by machine type | Different fact table, different dim |
| Average yield by plant name | AVG aggregation, string dimension |
| Maintenance cost by maintenance type | Third fact table joins |
| Anomaly count by sensor type | COUNT_IF, sensor dimension chain |

If all 5 match, your pipeline is validated end-to-end.
