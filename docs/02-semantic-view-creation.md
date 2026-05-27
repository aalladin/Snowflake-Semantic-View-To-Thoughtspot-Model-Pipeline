# Step 2: Creating Snowflake Semantic Views

Semantic views define the business logic layer over your physical tables. They tell Cortex Analyst (and the ThoughtSpot bridge) how tables relate, what columns mean, and how to calculate metrics.

---

## Anatomy of a Semantic View

```sql
CREATE OR REPLACE SEMANTIC VIEW {DATABASE}.{SCHEMA}.SV_{NAME}

  -- 1. TABLES: Register physical tables with primary keys
  TABLES (...)

  -- 2. RELATIONSHIPS: Define how tables join
  RELATIONSHIPS (...)

  -- 3. FACTS: Numeric columns that get aggregated
  FACTS (...)

  -- 4. DIMENSIONS: Categorical/temporal columns for filtering & grouping
  DIMENSIONS (...)

  -- 5. METRICS: Pre-defined aggregation formulas
  METRICS (...)

  -- 6. AI_SQL_GENERATION: Natural language hints for Cortex Analyst
  AI_SQL_GENERATION '...'
```

---

## TABLES Block

Register each physical table with an alias and primary key:

```sql
TABLES (
  orders AS MY_DB.MY_SCHEMA.FACT_ORDERS
    PRIMARY KEY (ORDER_ID)
    COMMENT = 'Sales transactions with order amounts and quantities',

  customers AS MY_DB.MY_SCHEMA.DIM_CUSTOMERS
    PRIMARY KEY (CUSTOMER_ID)
    COMMENT = 'Customer master data with demographics and segments'
)
```

---

## RELATIONSHIPS Block

Define foreign key relationships between tables:

```sql
RELATIONSHIPS (
  orders_to_customers AS orders (CUSTOMER_ID) REFERENCES customers,
  orders_to_products AS orders (PRODUCT_ID) REFERENCES products
)
```

**Rules:**
- The FROM table contains the FK column
- The TO table is the one being referenced (contains the PK)
- Relationship names should be descriptive (`{from}_to_{to}`)

---

## FACTS Block

Declare numeric columns meant for aggregation:

```sql
FACTS (
  orders.order_amount_raw AS ORDER_AMOUNT
    COMMENT = 'Total order amount in USD',
  orders.quantity_raw AS QUANTITY
    COMMENT = 'Number of items ordered'
)
```

**Note:** Facts use the format `{alias}.{semantic_name} AS {physical_column_name}`

---

## DIMENSIONS Block

Declare categorical/temporal columns for slicing:

```sql
DIMENSIONS (
  customers.segment_dim AS customers.SEGMENT
    WITH SYNONYMS = ('tier', 'category')
    COMMENT = 'Customer segment (Enterprise, SMB, Consumer)',
  orders.order_date_dim AS orders.ORDER_DATE
    COMMENT = 'Date the order was placed'
)
```

**Synonyms** help Cortex Analyst understand alternative names users might use.

---

## METRICS Block

Define pre-built aggregation calculations:

```sql
METRICS (
  orders.total_revenue AS SUM(orders.ORDER_AMOUNT)
    COMMENT = 'Total revenue from all orders',
  orders.avg_order_value AS AVG(orders.ORDER_AMOUNT)
    COMMENT = 'Average order value',
  orders.order_count AS COUNT(orders.ORDER_ID)
    COMMENT = 'Number of orders',
  orders.large_order_count AS COUNT_IF(orders.ORDER_AMOUNT > 1000)
    COMMENT = 'Orders above $1000'
)
```

**Supported aggregations:** SUM, AVG, COUNT, MIN, MAX, COUNT_IF

**Derived metrics** (ratios, percentages):
```sql
  orders.conversion_rate AS orders.order_count / NULLIF(orders.visit_count, 0) * 100
    COMMENT = 'Percentage of visits that convert to orders'
```

---

## AI_SQL_GENERATION Hint

Provide natural language context for Cortex Analyst:

```sql
AI_SQL_GENERATION 'This semantic view covers e-commerce operations.
Machine types: ENT=Enterprise, SMB=Small Business.
Always round currency to 2 decimal places.
Use ORDER_DATE for time-series analysis.'
```

---

## IoT Manufacturing Example

See `sql/04-create-semantic-view.sql` for the complete implementation with:
- 9 tables (4 fact + 5 dimension)
- 11 relationships
- 8 facts
- 25 dimensions (with synonyms)
- 16 metrics (including derived ratios)

---

## Validation

After creating, verify with Cortex Analyst:

```sql
-- Test that Cortex Analyst can generate SQL from the semantic view
-- Use the snowflake_multi_cortex_analyst tool or:
SELECT total_revenue, segment_dim
FROM MY_DB.MY_SCHEMA.SV_MY_MODEL;
-- Note: Only dimensions and facts work in direct SELECT, not metrics
```

---

## Common Pitfalls

| Issue | Symptom | Fix |
|-------|---------|-----|
| Metric references wrong column name | "Requested expression in FACTS clause must be DIMENSION or FACT" | Metrics must reference the physical column name, not the semantic fact name |
| Missing relationship | Cortex Analyst can't join tables | Add the missing relationship to the RELATIONSHIPS block |
| Duplicate dimension names | Ambiguous column error | Use unique `{alias}.{name}_dim` naming pattern |
| No AI_SQL_GENERATION | Poor natural language understanding | Add context about abbreviations, date columns, and rounding rules |
