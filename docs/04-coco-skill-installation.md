# Step 4: CoCo Skill Installation

Install the ThoughtSpot agent skills into your Snowsight Workspace for Cortex Code (CoCo) to use.

---

## Source Repository

Skills are sourced from: [github.com/thoughtspot/thoughtspot-agent-skills](https://github.com/thoughtspot/thoughtspot-agent-skills)

---

## Skills Overview

| Skill | Purpose |
|-------|---------|
| `ts-profile-thoughtspot` | Manage ThoughtSpot connection profiles (add, test, refresh tokens) |
| `ts-setup-sv` | Install/upgrade stored procedures used by other skills |
| `ts-convert-from-snowflake-sv` | **Snowflake Semantic View → ThoughtSpot Model** |
| `ts-convert-to-snowflake-sv` | ThoughtSpot Model → Snowflake Semantic View (reverse direction) |

---

## Installation Method 1: Stage-Based (Recommended)

### Step 1: Push skill files to a Snowflake stage

```bash
# From the thoughtspot-agent-skills repo root:
snow stage copy agents/coco/ts-profile-thoughtspot/SKILL.md \
  @SKILLS.PUBLIC.SHARED/skills/.snowflake/cortex/skills/ts-profile-thoughtspot/

snow stage copy agents/coco/ts-setup-sv/SKILL.md \
  @SKILLS.PUBLIC.SHARED/skills/.snowflake/cortex/skills/ts-setup-sv/

snow stage copy agents/coco/ts-convert-from-snowflake-sv/SKILL.md \
  @SKILLS.PUBLIC.SHARED/skills/.snowflake/cortex/skills/ts-convert-from-snowflake-sv/

snow stage copy agents/coco/ts-convert-to-snowflake-sv/SKILL.md \
  @SKILLS.PUBLIC.SHARED/skills/.snowflake/cortex/skills/ts-convert-to-snowflake-sv/

# Also copy shared mapping files
snow stage copy agents/coco/shared/ \
  @SKILLS.PUBLIC.SHARED/skills/.snowflake/cortex/skills/shared/ --recursive
```

### Step 2: Deploy to your Workspace

In CoCo, ask:
> "Deploy skills from stage @SKILLS.PUBLIC.SHARED to my workspace"

Or manually copy files to your workspace under:
```
.snowflake/cortex/skills/
├── ts-profile-thoughtspot/
│   └── SKILL.md
├── ts-setup-sv/
│   └── SKILL.md
├── ts-convert-from-snowflake-sv/
│   └── SKILL.md
└── ts-convert-to-snowflake-sv/
    └── SKILL.md
```

---

## Installation Method 2: Direct Workspace Copy

1. Clone the repo locally:
   ```bash
   git clone https://github.com/thoughtspot/thoughtspot-agent-skills.git
   ```

2. In Snowsight Workspaces, create the directory structure under `.snowflake/cortex/skills/`

3. Copy each `SKILL.md` file into the corresponding directory

---

## Post-Installation Setup

### 1. Run ts-profile-thoughtspot

In CoCo, say:
> "Set up a ThoughtSpot profile"

This will:
- Create the SKILLS database/schema if needed
- Create the THOUGHTSPOT_PROFILES table
- Set up the External Access Integration
- Store your credentials securely

### 2. Run ts-setup-sv

In CoCo, say:
> "Install ThoughtSpot stored procedures"

This creates:
- `TS_SEARCH_MODELS`
- `TS_EXPORT_TML`
- `TS_IMPORT_TML`
- `TS_LIST_CONNECTIONS`

### 3. Verify

```sql
-- Check procedures exist
SHOW PROCEDURES LIKE 'TS_%' IN SCHEMA {YOUR_DB}.{YOUR_SCHEMA};

-- Check profile
SELECT * FROM SKILLS.PUBLIC.THOUGHTSPOT_PROFILES;

-- Test connection
CALL {YOUR_DB}.{YOUR_SCHEMA}.TS_LIST_CONNECTIONS('snowflake');
```

---

## Stored Procedure Location

The skills install stored procedures in a configurable database/schema. The default from the quickstart is `TS_AGENT_DEMO.AGENT_SKILLS`, but you can choose any location.

Key objects created:

```
{DB}.{SCHEMA}/
├── TS_SEARCH_MODELS (procedure)
├── TS_EXPORT_TML (procedure)
├── TS_IMPORT_TML (procedure)
├── TS_LIST_CONNECTIONS (procedure)
├── SP_VERSIONS (table - tracks installed versions)
└── SKILLS_STAGE (stage - holds skill packages)
```

---

## Updating Skills

When a new version is released:

```bash
# Pull latest from git
git pull

# Re-push to stage
./scripts/stage-sync.sh

# In CoCo:
# "Update skills from stage"
```

Or re-run `ts-setup-sv` which will detect and upgrade outdated procedures.
