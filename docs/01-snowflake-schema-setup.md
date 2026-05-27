# Step 1: Snowflake Star Schema Setup

This guide covers designing and building a star schema optimized for analytics, ThoughtSpot modeling, and Cortex Analyst natural language queries.

---

## Design Principles

### 1. Clear Fact vs Dimension Separation
- **Fact tables** store measurable events (transactions, readings, orders)
- **Dimension tables** store descriptive context (who, what, where, when)
- Prefix with `FACT_` and `DIM_` for clarity

### 2. Rich Metadata
Every column and table needs a description. AI agents (Cortex Analyst, ThoughtSpot Spotter) use these descriptions to understand your data semantically.

### 3. Surrogate Keys
Use simple, consistent key naming (`PLANT_ID`, `MACHINE_ID`) that makes join relationships obvious.

### 4. Denormalized Dimensions
Keep dimensions relatively flat (avoid snowflake normalization) for better ThoughtSpot search performance.

---

## IoT Manufacturing Example

### Schema: `ONETEAM.IOT_MANUFACTURING`

**Dimension Tables:**

| Table | Rows | Purpose |
|-------|------|---------|
| DIM_DATE | 1,096 | Calendar dimension (2023-2025) |
| DIM_PLANTS | 8 | Global manufacturing facilities |
| DIM_MACHINES | 80 | Machine assets across 8 types |
| DIM_SENSORS | 400 | IoT sensors (5 per machine) |
| DIM_SHIFTS | 4 | Work shift definitions |
| DIM_ERROR_CODES | 12 | Error classification reference |

**Fact Tables:**

| Table | Rows | Purpose |
|-------|------|---------|
| FACT_SENSOR_READINGS | 500,000 | High-frequency telemetry |
| FACT_PRODUCTION_OUTPUT | 140,824 | Daily production metrics |
| FACT_MACHINE_DOWNTIME | 5,200 | Downtime events |
| FACT_MAINTENANCE_ORDERS | 3,200 | Work orders |

### Entity Relationship Diagram

```
                    ┌──────────────┐
                    │  DIM_PLANTS  │
                    │  (PLANT_ID)  │
                    └──────┬───────┘
                           │ 1:N
                    ┌──────┴───────┐
                    │ DIM_MACHINES │
                    │ (MACHINE_ID) │
                    └──┬───┬───┬───┘
                       │   │   │
          ┌────────────┘   │   └────────────────┐
          │                │                    │
   ┌──────┴──────┐  ┌─────┴──────┐    ┌───────┴────────┐
   │DIM_SENSORS  │  │FACT_SENSOR │    │FACT_PRODUCTION │
   │(SENSOR_ID)  │  │_READINGS   │    │_OUTPUT         │
   └─────────────┘  └────────────┘    └────────────────┘
                           │
                    ┌──────┴───────┐        ┌────────────────┐
                    │FACT_MACHINE  │        │FACT_MAINTENANCE│
                    │_DOWNTIME     │        │_ORDERS         │
                    └──────┬───────┘        └────────────────┘
                           │
                    ┌──────┴───────┐
                    │DIM_ERROR_    │
                    │CODES         │
                    └──────────────┘
```

---

## Building Your Own Schema

### Step 1: Identify Your Facts

Ask: "What events or transactions do I want to measure?"

```sql
-- Template
CREATE TABLE {DATABASE}.{SCHEMA}.FACT_{EVENT_NAME} (
    {EVENT}_ID NUMBER AUTOINCREMENT PRIMARY KEY,
    {EVENT}_TIMESTAMP TIMESTAMP_NTZ NOT NULL,     -- When did it happen?
    DATE_KEY NUMBER,                               -- FK to DIM_DATE
    {DIMENSION_1}_ID VARCHAR NOT NULL,            -- FK to dimension
    {DIMENSION_2}_ID VARCHAR NOT NULL,            -- FK to dimension
    {MEASURE_1} FLOAT,                            -- What to measure
    {MEASURE_2} FLOAT,                            -- What to measure
    {CATEGORICAL_ATTRIBUTE} VARCHAR               -- How to slice
);
```

### Step 2: Identify Your Dimensions

Ask: "How do I want to slice, filter, and group my facts?"

```sql
-- Template
CREATE TABLE {DATABASE}.{SCHEMA}.DIM_{ENTITY} (
    {ENTITY}_ID VARCHAR NOT NULL PRIMARY KEY,
    {ENTITY}_NAME VARCHAR,                        -- Human-readable name
    {ATTRIBUTE_1} VARCHAR,                        -- Categorical attribute
    {ATTRIBUTE_2} VARCHAR,                        -- Categorical attribute
    {NUMERIC_PROPERTY} FLOAT,                     -- Descriptive measure
    {DATE_PROPERTY} DATE                          -- Temporal attribute
);
```

### Step 3: Add Descriptions

```sql
-- Table comment
ALTER TABLE {TABLE} SET COMMENT = '{Clear description of what each row represents}';

-- Column comments
ALTER TABLE {TABLE} ALTER
  COLUMN {COL1} COMMENT '{What this column means, valid values, units}',
  COLUMN {COL2} COMMENT '{What this column means, valid values, units}';
```

---

## Running the IoT Example

```sql
-- Execute in order:
-- 1. sql/01-create-schema.sql    (creates schema + all tables)
-- 2. sql/02-populate-data.sql    (generates realistic sample data)
-- 3. sql/03-add-descriptions.sql (adds column/table descriptions)
```

---

## Best Practices for ThoughtSpot Compatibility

| Practice | Why |
|----------|-----|
| Use VARCHAR for dimension keys | ThoughtSpot handles string joins better |
| Include DATE columns (not just timestamps) | Enables natural date filtering |
| Keep column names SHORT but descriptive | Better search experience |
| Add BOOLEAN flags for common filters | Enables "show me anomalies" type queries |
| Include pre-calculated percentages | Avoids complex formula translation |
| Use consistent naming across tables | FK columns should match PK names exactly |
