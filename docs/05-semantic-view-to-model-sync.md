# Step 5: Semantic View → ThoughtSpot Model Sync

The core pipeline: converting a Snowflake Semantic View into a fully functional ThoughtSpot Model.

---

## Process Overview

```
1. Get Semantic View DDL
2. Parse tables, relationships, dimensions, metrics
3. Check if tables exist in ThoughtSpot
4. Create Table TMLs (if needed)
5. Sync tables with connection
6. Build Model TML with joins, columns, formulas
7. Import Model into ThoughtSpot
```

---

## Step 1: Extract Semantic View Metadata

```sql
-- Get the full DDL
SELECT GET_DDL('SEMANTIC VIEW', '{DB}.{SCHEMA}.{SV_NAME}');

-- Or query metadata individually:
SHOW SEMANTIC DIMENSIONS IN {DB}.{SCHEMA}.{SV_NAME};
SHOW SEMANTIC FACTS IN {DB}.{SCHEMA}.{SV_NAME};
SHOW SEMANTIC METRICS IN {DB}.{SCHEMA}.{SV_NAME};
```

---

## Step 2: Create ThoughtSpot Table Objects

For each physical table referenced by the semantic view, create a Table TML in ThoughtSpot.

### Table TML Format

```yaml
guid: null
table:
  name: {TABLE_NAME}
  db: {SNOWFLAKE_DATABASE}
  schema: {SNOWFLAKE_SCHEMA}
  db_table: {PHYSICAL_TABLE_NAME}
  connection:
    name: {THOUGHTSPOT_CONNECTION_NAME}
  columns:
  - name: {COLUMN_NAME}
    db_column_name: {PHYSICAL_COLUMN_NAME}
    properties:
      column_type: ATTRIBUTE | MEASURE
      aggregation: SUM | AVERAGE | COUNT | MIN | MAX  # Only for MEASURE
    db_column_properties:
      data_type: VARCHAR | INT64 | DOUBLE | BOOL | DATE | DATE_TIME
```

### Data Type Mapping

| Snowflake Type | ThoughtSpot Type |
|----------------|-----------------|
| VARCHAR, TEXT | VARCHAR |
| NUMBER, INTEGER | INT64 |
| FLOAT, DOUBLE | DOUBLE |
| BOOLEAN | BOOL |
| DATE | DATE |
| TIMESTAMP_NTZ | DATE_TIME |

### Aggregation Mapping

| Semantic View | ThoughtSpot |
|---------------|-------------|
| SUM | SUM |
| AVG | AVERAGE |
| COUNT | COUNT |
| MIN | MIN |
| MAX | MAX |
| COUNT_DISTINCT | UNIQUE_COUNT |

**CRITICAL:** ThoughtSpot uses `AVERAGE` not `AVG` and `DATE_TIME` not `DATETIME`.

### Import Tables

```sql
CALL {DB}.{SCHEMA}.TS_IMPORT_TML('{profile}', ARRAY_CONSTRUCT(
$${table_tml_1}$$,
$${table_tml_2}$$
), FALSE);
```

---

## Step 3: Sync Tables with Connection

After importing Table TMLs, you **must** sync them in ThoughtSpot:

1. Go to **Data** → **Connections** → your connection
2. **Edit** → navigate to the schema
3. Select the tables → **Update**

This forces ThoughtSpot to validate columns against the physical database.

> **Without this step, Model import will fail with "invalid table columns" errors.**

---

## Step 4: Build the Model TML

### Model TML Structure

```yaml
guid: null
model:
  name: {MODEL_NAME}
  description: {DESCRIPTION}
  model_tables:
  - name: {DIM_TABLE_1}
    fqn: {GUID_FROM_STEP_2}
  - name: {FACT_TABLE_1}
    fqn: {GUID_FROM_STEP_2}
    joins:
    - with: {DIM_TABLE_1}
      on: "[{FACT_TABLE}::{FK_COL}] = [{DIM_TABLE}::{PK_COL}]"
      type: INNER
      cardinality: MANY_TO_ONE
  columns:
  - column_id: {TABLE_NAME}::{COLUMN_NAME}
    name: {DISPLAY_NAME}
    properties:
      column_type: ATTRIBUTE | MEASURE
  formulas:
  - id: {formula_id}
    name: {Display Name}
    expr: "{ThoughtSpot formula expression}"
    properties:
      column_type: MEASURE
```

### Join Mapping

Semantic view relationships map to model joins:

```
RELATIONSHIP: fact_to_dim AS fact (FK_COL) REFERENCES dim

MODEL JOIN:
  - with: DIM_TABLE
    on: "[FACT_TABLE::FK_COL] = [DIM_TABLE::PK_COL]"
    type: INNER
    cardinality: MANY_TO_ONE
```

### Column Naming (Duplicate Resolution)

When multiple tables have columns with the same name (common with FKs), you **must** give them unique `name:` values:

```yaml
# This will fail (duplicate "STATUS"):
- column_id: DIM_MACHINES::STATUS
- column_id: FACT_MAINTENANCE::STATUS

# This works:
- column_id: DIM_MACHINES::STATUS
  name: Machine Status
- column_id: FACT_MAINTENANCE::STATUS
  name: Maintenance Status
```

### Formula Translation

| Semantic View Metric | ThoughtSpot Formula |
|---------------------|---------------------|
| `SUM(table.COL)` | Built-in MEASURE aggregation (no formula needed) |
| `COUNT(table.COL)` | Built-in MEASURE aggregation |
| `AVG(table.COL)` | Built-in MEASURE aggregation |
| `SUM(a) / SUM(b) * 100` | `( sum ( [TABLE::A] ) / sum ( [TABLE::B] ) ) * 100` |
| `COUNT_IF(condition)` | `sum ( if ( [TABLE::COL] = true ) then 1 else 0 )` |

---

## Step 5: Import the Model

```sql
-- Validate first (dry-run)
CALL {DB}.{SCHEMA}.TS_IMPORT_TML('{profile}', ARRAY_CONSTRUCT($$
{model_tml_yaml}
$$), TRUE);

-- If validation passes, import for real
CALL {DB}.{SCHEMA}.TS_IMPORT_TML('{profile}', ARRAY_CONSTRUCT($$
{model_tml_yaml}
$$), FALSE);
```

---

## Common Errors and Fixes

| Error | Cause | Fix |
|-------|-------|-----|
| `Multiple columns with the same name` | FK columns duplicated across tables | Add unique `name:` to all duplicate column names |
| `invalid table columns` | Tables not synced with connection | Sync tables in ThoughtSpot Data → Connections → Edit |
| `Schema validation failed (13122)` | Wrong TML structure | Use `model_tables` with nested `joins` (not top-level `joins`) |
| `Data type X not valid` | Wrong type name | Use `DATE_TIME` not `DATETIME`, `AVERAGE` not `AVG` |
| `Model doesnt use any columns` | No `columns:` block in model | Add explicit column references |

---

## Automation with CoCo

Instead of building TML manually, use the `ts-convert-from-snowflake-sv` CoCo skill:

> "Convert the semantic view ONETEAM.IOT_MANUFACTURING.SV_IOT_MANUFACTURING to a ThoughtSpot model"

The skill automates all steps above, handling column naming, formula translation, and import.
