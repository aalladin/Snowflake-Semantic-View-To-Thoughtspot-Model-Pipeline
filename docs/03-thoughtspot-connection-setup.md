# Step 3: ThoughtSpot API Connection Setup

This guide covers setting up the Snowflake-to-ThoughtSpot API bridge using External Access Integrations, Secrets, and stored procedures.

---

## Architecture

```
Snowflake Stored Procedure
    │
    ├── Reads credentials from: SKILLS.PUBLIC.THOUGHTSPOT_PROFILES
    ├── Gets token from: Snowflake Secret (GENERIC_STRING)
    ├── Calls ThoughtSpot via: External Access Integration
    │       └── Network Rule → allows {cluster}.thoughtspot.cloud
    └── Returns: JSON response from ThoughtSpot REST API v2
```

---

## Step 1: Create the SKILLS Database

```sql
CREATE DATABASE IF NOT EXISTS SKILLS;
CREATE SCHEMA IF NOT EXISTS SKILLS.PUBLIC;
```

---

## Step 2: Get a ThoughtSpot API Token

### Option A: Full Access Token (recommended for automation)

In ThoughtSpot, go to **Develop** → **REST API v2.0** → **Try it out**:

```
POST /api/rest/2.0/auth/token/full
{
  "username": "your_username",
  "password": "your_password",
  "token_expiry_duration": 2592000
}
```

This returns a token valid for 30 days.

### Option B: From ThoughtSpot Developer Portal

1. Go to **Develop** → **REST API v2.0 Playground**
2. Select **Auth** → **Get Full Access Token**
3. Set expiry to desired duration
4. Copy the `token` field from the response

---

## Step 3: Store the Token as a Snowflake Secret

```sql
CREATE OR REPLACE SECRET SKILLS.PUBLIC.THOUGHTSPOT_TOKEN_{PROFILE_NAME}
  TYPE = GENERIC_STRING
  SECRET_STRING = '{YOUR_TOKEN_HERE}';
```

**Example:**
```sql
CREATE OR REPLACE SECRET SKILLS.PUBLIC.THOUGHTSPOT_TOKEN_SNOWFLAKE
  TYPE = GENERIC_STRING
  SECRET_STRING = 'dHNhZG1pbjpOVGsw...your_token_here...';
```

---

## Step 4: Create the Network Rule

```sql
CREATE OR REPLACE NETWORK RULE SKILLS.PUBLIC.THOUGHTSPOT_API_RULE
  MODE = EGRESS
  TYPE = HOST_PORT
  VALUE_LIST = ('{your_cluster}.thoughtspot.cloud');
```

**Example:**
```sql
CREATE OR REPLACE NETWORK RULE SKILLS.PUBLIC.THOUGHTSPOT_API_RULE
  MODE = EGRESS
  TYPE = HOST_PORT
  VALUE_LIST = ('summit2026.thoughtspotstaging.cloud');
```

---

## Step 5: Create the External Access Integration

```sql
CREATE OR REPLACE EXTERNAL ACCESS INTEGRATION THOUGHTSPOT_API_ACCESS
  ALLOWED_NETWORK_RULES = (SKILLS.PUBLIC.THOUGHTSPOT_API_RULE)
  ALLOWED_AUTHENTICATION_SECRETS = (SKILLS.PUBLIC.THOUGHTSPOT_TOKEN_SNOWFLAKE)
  ENABLED = TRUE;
```

---

## Step 6: Create the Profile Table

```sql
CREATE OR REPLACE TABLE SKILLS.PUBLIC.THOUGHTSPOT_PROFILES (
  NAME VARCHAR NOT NULL,
  BASE_URL VARCHAR NOT NULL,
  USERNAME VARCHAR NOT NULL,
  AUTH_TYPE VARCHAR DEFAULT 'token',  -- 'token' or 'password'
  SECRET_NAME VARCHAR NOT NULL,
  TOKEN_EXPIRES_AT TIMESTAMP_NTZ,
  CREATED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
  UPDATED_AT TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

INSERT INTO SKILLS.PUBLIC.THOUGHTSPOT_PROFILES
VALUES (
  'snowflake',                              -- profile name
  'https://{cluster}.thoughtspot.cloud',    -- base URL
  '{your_ts_username}',                     -- username
  'token',                                  -- auth type
  'THOUGHTSPOT_TOKEN_SNOWFLAKE',            -- secret name
  DATEADD(DAY, 30, CURRENT_TIMESTAMP()),    -- token expiry
  CURRENT_TIMESTAMP(),
  CURRENT_TIMESTAMP()
);
```

---

## Step 7: Install the Stored Procedures

The stored procedures are provided by the [thoughtspot-agent-skills](https://github.com/thoughtspot/thoughtspot-agent-skills) repo. Install them per the `agents/coco/SETUP.md` instructions.

After installation, you should have:

| Procedure | Purpose |
|-----------|---------|
| `TS_SEARCH_MODELS(profile, terms, include_worksheets)` | Search ThoughtSpot for tables/models |
| `TS_EXPORT_TML(profile, guids)` | Export TML definitions |
| `TS_IMPORT_TML(profile, tmls, validate_only)` | Import TML into ThoughtSpot |
| `TS_LIST_CONNECTIONS(profile)` | List Snowflake connections |

---

## Step 8: Verify the Connection

```sql
-- Test the connection
CALL {PROCEDURE_DB}.{SCHEMA}.TS_LIST_CONNECTIONS('snowflake');
```

**Expected output:**
```json
{
  "count": 5,
  "results": [
    {"id": "abc-123", "name": "My_Connection", "type": ""},
    ...
  ]
}
```

---

## Refreshing an Expired Token

```sql
-- 1. Get a new token from ThoughtSpot (see Step 2)

-- 2. Update the secret
ALTER SECRET SKILLS.PUBLIC.THOUGHTSPOT_TOKEN_SNOWFLAKE
  SET SECRET_STRING = '{NEW_TOKEN}';

-- 3. Update the profile expiry
UPDATE SKILLS.PUBLIC.THOUGHTSPOT_PROFILES
SET TOKEN_EXPIRES_AT = DATEADD(DAY, 30, CURRENT_TIMESTAMP()),
    UPDATED_AT = CURRENT_TIMESTAMP()
WHERE NAME = 'snowflake';

-- 4. Verify
CALL {PROCEDURE_DB}.{SCHEMA}.TS_LIST_CONNECTIONS('snowflake');
```

---

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `Profile 'X' not found` | Profile name doesn't match THOUGHTSPOT_PROFILES table | Check `SELECT * FROM SKILLS.PUBLIC.THOUGHTSPOT_PROFILES` |
| `Unauthorized` | Token expired or wrong cluster URL | Refresh token and verify BASE_URL matches your cluster |
| `Secret not mapped` | Procedure can't read the secret | Ensure secret is in ALLOWED_AUTHENTICATION_SECRETS on the integration |
| `Network unreachable` | Domain not in network rule | Add your cluster domain to the network rule VALUE_LIST |

---

## Changing ThoughtSpot Clusters

If you switch clusters (e.g., from staging to production):

```sql
-- 1. Update network rule
ALTER NETWORK RULE SKILLS.PUBLIC.THOUGHTSPOT_API_RULE
  SET VALUE_LIST = ('newcluster.thoughtspot.cloud');

-- 2. Update profile
UPDATE SKILLS.PUBLIC.THOUGHTSPOT_PROFILES
SET BASE_URL = 'https://newcluster.thoughtspot.cloud',
    UPDATED_AT = CURRENT_TIMESTAMP()
WHERE NAME = 'snowflake';

-- 3. Get new token for the new cluster and update secret
ALTER SECRET SKILLS.PUBLIC.THOUGHTSPOT_TOKEN_SNOWFLAKE
  SET SECRET_STRING = '{TOKEN_FROM_NEW_CLUSTER}';
```
