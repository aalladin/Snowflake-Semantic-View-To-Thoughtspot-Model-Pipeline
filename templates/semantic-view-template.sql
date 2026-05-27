----------------------------------------------------------------------
-- semantic-view-template.sql
-- Generic template for creating a Semantic View
-- Replace {placeholders} with your values
----------------------------------------------------------------------

CREATE OR REPLACE SEMANTIC VIEW {DATABASE}.{SCHEMA}.SV_{MODEL_NAME}

  TABLES (
    -- Register each physical table with alias and primary key
    {fact_alias} AS {DATABASE}.{SCHEMA}.{FACT_TABLE}
      PRIMARY KEY ({FACT_PK})
      COMMENT = '{Description of what each row represents}',

    {dim_alias_1} AS {DATABASE}.{SCHEMA}.{DIM_TABLE_1}
      PRIMARY KEY ({DIM_PK_1})
      COMMENT = '{Description}',

    {dim_alias_2} AS {DATABASE}.{SCHEMA}.{DIM_TABLE_2}
      PRIMARY KEY ({DIM_PK_2})
      COMMENT = '{Description}'
  )

  RELATIONSHIPS (
    -- Define how tables join (FROM table has the FK)
    {fact_alias}_to_{dim_alias_1} AS {fact_alias} ({FK_COL_1}) REFERENCES {dim_alias_1},
    {fact_alias}_to_{dim_alias_2} AS {fact_alias} ({FK_COL_2}) REFERENCES {dim_alias_2}
  )

  FACTS (
    -- Numeric columns meant for aggregation
    {fact_alias}.{semantic_name}_raw AS {PHYSICAL_COLUMN}
      COMMENT = '{What this measure represents, include units}'
  )

  DIMENSIONS (
    -- Categorical/temporal columns for filtering and grouping
    {dim_alias_1}.{semantic_name}_dim AS {dim_alias_1}.{PHYSICAL_COLUMN}
      WITH SYNONYMS = ('{alt_name_1}', '{alt_name_2}')
      COMMENT = '{What this dimension represents, include valid values}',

    {fact_alias}.{date_col}_dim AS {fact_alias}.{DATE_COLUMN}
      COMMENT = '{Description of the date/timestamp}'
  )

  METRICS (
    -- Pre-defined aggregation formulas
    {fact_alias}.total_{measure} AS SUM({fact_alias}.{MEASURE_COL})
      COMMENT = 'Total {measure description}',

    {fact_alias}.avg_{measure} AS AVG({fact_alias}.{MEASURE_COL})
      COMMENT = 'Average {measure description}',

    {fact_alias}.{measure}_count AS COUNT({fact_alias}.{PK_COL})
      COMMENT = 'Number of {entity} records',

    -- Derived metric (ratio)
    {fact_alias}.{ratio_name} AS SUM({fact_alias}.{NUMERATOR}) / NULLIF(SUM({fact_alias}.{DENOMINATOR}), 0) * 100
      COMMENT = '{Ratio description} as percentage'
  )

  COMMENT = '{Overall description of this semantic view}'

  AI_SQL_GENERATION '{Natural language hints: abbreviations, date columns, rounding rules, domain context}';
