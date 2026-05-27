# Snowflake Semantic View → ThoughtSpot Model Pipeline

A reusable pipeline for converting Snowflake Semantic Views into ThoughtSpot Models using Cortex Code (CoCo) agent skills and stored procedures.

> **Included Example:** IoT Manufacturing dataset with 500K+ sensor readings, production metrics, downtime events, and maintenance orders across 8 global plants. You can follow along with this dataset or adapt the pipeline for your own domain (retail, supply chain, banking, insurance, etc.).

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        SNOWFLAKE                                     │
│                                                                      │
│  ┌──────────────┐     ┌──────────────────┐     ┌────────────────┐  │
│  │ Star Schema  │────▶│  Semantic View    │────▶│ Cortex Analyst │  │
│  │ (Fact + Dim) │     │  (SV_*)          │     │ (NL Queries)   │  │
│  └──────────────┘     └────────┬─────────┘     └────────────────┘  │
│                                │                                     │
│                    ┌───────────▼───────────┐                        │
│                    │  CoCo Agent Skills    │                        │
│                    │  (ts-convert-from-sv) │                        │
│                    └───────────┬───────────┘                        │
│                                │                                     │
│                    ┌───────────▼───────────┐                        │
│                    │  Stored Procedures    │                        │
│                    │  TS_IMPORT_TML        │                        │
│                    │  TS_SEARCH_MODELS     │                        │
│                    │  TS_LIST_CONNECTIONS  │                        │
│                    │  TS_EXPORT_TML        │                        │
│                    └───────────┬───────────┘                        │
└────────────────────────────────┼────────────────────────────────────┘
                                 │ REST API
                    ┌────────────▼────────────┐
                    │      THOUGHTSPOT         │
                    │                          │
                    │  ┌────────────────────┐  │
                    │  │  Table Objects     │  │
                    │  │  (per Snowflake    │  │
                    │  │   physical table)  │  │
                    │  └────────┬───────────┘  │
                    │           │              │
                    │  ┌────────▼───────────┐  │
                    │  │  Model / Worksheet │  │
                    │  │  (joins, columns,  │  │
                    │  │   formulas)        │  │
                    │  └────────┬───────────┘  │
                    │           │              │
                    │  ┌────────▼───────────┐  │
                    │  │  Liveboards &      │  │
                    │  │  AI-Powered Search │  │
                    │  └────────────────────┘  │
                    └──────────────────────────┘
```

---

## Prerequisites

| Component | Requirement |
|-----------|-------------|
| **Snowflake** | Account with Snowsight Workspaces and Cortex Agents enabled |
| **Role** | `SNOWFLAKE.CORTEX_USER` or `SNOWFLAKE.CORTEX_AGENT_USER` (PUBLIC has this by default) |
| **Privileges** | CREATE DATABASE, CREATE SEMANTIC VIEW, CREATE SCHEMA |
| **ThoughtSpot** | Cloud tenant with DATAMANAGEMENT or DEVELOPER privilege |
| **CoCo Skills** | 4 skills from [thoughtspot/thoughtspot-agent-skills](https://github.com/thoughtspot/thoughtspot-agent-skills) |

---

## Quick Start

```bash
# 1. Create the schema and load data
#    Run: sql/01-create-schema.sql
#    Run: sql/02-populate-data.sql

# 2. Add column/table descriptions
#    Run: sql/03-add-descriptions.sql

# 3. Create the Semantic View
#    Run: sql/04-create-semantic-view.sql

# 4. Set up ThoughtSpot API connection
#    Follow: docs/03-thoughtspot-connection-setup.md

# 5. Install CoCo Skills
#    Follow: docs/04-coco-skill-installation.md

# 6. Sync to ThoughtSpot
#    Follow: docs/05-semantic-view-to-model-sync.md
```

---

## Repository Structure

```
Snowflake-Semantic-View-To-Thoughtspot-Model-Pipeline/
├── README.md                           # This file
├── docs/
│   ├── 01-snowflake-schema-setup.md    # Star schema design guide
│   ├── 02-semantic-view-creation.md    # Building semantic views
│   ├── 03-thoughtspot-connection-setup.md  # API token & profiles
│   ├── 04-coco-skill-installation.md   # Installing agent skills
│   ├── 05-semantic-view-to-model-sync.md   # The sync pipeline
│   ├── 06-quickstart-walkthrough.md    # End-to-end walkthrough
│   └── 07-testing-and-validation.md    # Skill invocation & result validation
├── sql/
│   ├── 01-create-schema.sql            # DDL for star schema
│   ├── 02-populate-data.sql            # Sample data generation
│   ├── 03-add-descriptions.sql         # Column/table comments
│   └── 04-create-semantic-view.sql     # Semantic view DDL
├── tml/
│   ├── tables/                         # ThoughtSpot Table TMLs
│   └── model/                          # ThoughtSpot Model TML
└── templates/
    ├── semantic-view-template.sql      # Generic SV template
    └── model-tml-template.yaml         # Generic Model TML template
```

---

## Adapting for Other Domains

This pipeline is **domain-agnostic**. The IOT manufacturing example demonstrates the pattern, but you can substitute any star schema:

| Domain | Fact Tables | Dimension Tables |
|--------|------------|-----------------|
| **Retail** | FACT_SALES, FACT_RETURNS, FACT_INVENTORY | DIM_PRODUCTS, DIM_STORES, DIM_CUSTOMERS, DIM_DATE |
| **Supply Chain** | FACT_SHIPMENTS, FACT_ORDERS, FACT_WAREHOUSE_OPS | DIM_SUPPLIERS, DIM_WAREHOUSES, DIM_ROUTES, DIM_PRODUCTS |
| **Banking** | FACT_TRANSACTIONS, FACT_LOANS, FACT_RISK_EVENTS | DIM_ACCOUNTS, DIM_CUSTOMERS, DIM_BRANCHES, DIM_PRODUCTS |
| **Insurance** | FACT_CLAIMS, FACT_POLICIES, FACT_PREMIUMS | DIM_POLICYHOLDERS, DIM_AGENTS, DIM_COVERAGE_TYPES |

The key steps remain identical:
1. Build a star schema with clear fact/dimension separation
2. Add rich descriptions to all columns and tables
3. Create a Semantic View with relationships, dimensions, metrics
4. Sync to ThoughtSpot via the stored procedures

---

## Key Concepts

### Snowflake Semantic Views
Semantic views are metadata layers over physical tables that define business-level relationships, dimensions, facts, and metrics. They power Cortex Analyst for natural language queries and serve as the bridge to ThoughtSpot.

### ThoughtSpot Models
ThoughtSpot Models (formerly Worksheets) define how tables join together, which columns are searchable, and how metrics are calculated. They're the foundation for Liveboards and AI-powered search.

### The Bridge
This pipeline automates the translation from Snowflake's semantic model to ThoughtSpot's TML (ThoughtSpot Modeling Language), preserving joins, column types, aggregations, and calculated formulas.

---

## License

MIT
