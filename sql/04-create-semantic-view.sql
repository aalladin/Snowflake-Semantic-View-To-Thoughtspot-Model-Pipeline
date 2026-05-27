----------------------------------------------------------------------
-- 04-create-semantic-view.sql
-- Creates the Semantic View over the IOT_MANUFACTURING star schema
-- Includes OEE, MTTR, and defect rate metrics (synced from ThoughtSpot)
-- Run AFTER 01, 02, and 03 scripts
----------------------------------------------------------------------

CREATE OR REPLACE SEMANTIC VIEW ONETEAM.IOT_MANUFACTURING.SV_IOT_MANUFACTURING

  TABLES (
    plants AS ONETEAM.IOT_MANUFACTURING.DIM_PLANTS
      PRIMARY KEY (PLANT_ID)
      COMMENT = 'Manufacturing plant facilities with location and operational metadata',
    machines AS ONETEAM.IOT_MANUFACTURING.DIM_MACHINES
      PRIMARY KEY (MACHINE_ID)
      COMMENT = 'Machine assets with specifications, maintenance schedules, and criticality ratings',
    sensors AS ONETEAM.IOT_MANUFACTURING.DIM_SENSORS
      PRIMARY KEY (SENSOR_ID)
      COMMENT = 'IoT sensors deployed on machines with calibration and threshold data',
    shifts AS ONETEAM.IOT_MANUFACTURING.DIM_SHIFTS
      PRIMARY KEY (SHIFT_ID)
      COMMENT = 'Work shift definitions with crew and schedule information',
    error_codes AS ONETEAM.IOT_MANUFACTURING.DIM_ERROR_CODES
      PRIMARY KEY (ERROR_CODE)
      COMMENT = 'Error code classification with severity and resolution details',
    sensor_readings AS ONETEAM.IOT_MANUFACTURING.FACT_SENSOR_READINGS
      PRIMARY KEY (READING_ID)
      COMMENT = 'High-frequency IoT sensor telemetry readings with anomaly detection',
    downtime AS ONETEAM.IOT_MANUFACTURING.FACT_MACHINE_DOWNTIME
      PRIMARY KEY (DOWNTIME_ID)
      COMMENT = 'Machine downtime events with root cause and cost impact',
    production AS ONETEAM.IOT_MANUFACTURING.FACT_PRODUCTION_OUTPUT
      PRIMARY KEY (PRODUCTION_ID)
      COMMENT = 'Daily production output metrics per machine and shift',
    maintenance AS ONETEAM.IOT_MANUFACTURING.FACT_MAINTENANCE_ORDERS
      PRIMARY KEY (ORDER_ID)
      COMMENT = 'Maintenance work orders with cost tracking and predictive maintenance flags'
  )

  RELATIONSHIPS (
    machines_to_plants AS machines (PLANT_ID) REFERENCES plants,
    sensors_to_machines AS sensors (MACHINE_ID) REFERENCES machines,
    readings_to_sensors AS sensor_readings (SENSOR_ID) REFERENCES sensors,
    readings_to_machines AS sensor_readings (MACHINE_ID) REFERENCES machines,
    readings_to_shifts AS sensor_readings (SHIFT_ID) REFERENCES shifts,
    downtime_to_machines AS downtime (MACHINE_ID) REFERENCES machines,
    downtime_to_errors AS downtime (ERROR_CODE) REFERENCES error_codes,
    downtime_to_shifts AS downtime (SHIFT_ID) REFERENCES shifts,
    production_to_machines AS production (MACHINE_ID) REFERENCES machines,
    production_to_shifts AS production (SHIFT_ID) REFERENCES shifts,
    maintenance_to_machines AS maintenance (MACHINE_ID) REFERENCES machines
  )

  FACTS (
    sensor_readings.sensor_value_raw AS SENSOR_VALUE
      COMMENT = 'Raw sensor reading value in units specific to sensor type',
    sensor_readings.anomaly_score_raw AS ANOMALY_SCORE
      COMMENT = 'ML-derived anomaly confidence score (0-1)',
    production.units_produced_raw AS UNITS_PRODUCED
      COMMENT = 'Number of units produced in the shift',
    production.units_defective_raw AS UNITS_DEFECTIVE
      COMMENT = 'Number of defective units produced',
    production.scrap_units_raw AS SCRAP_UNITS
      COMMENT = 'Number of units scrapped as unrecoverable waste',
    production.target_units_raw AS TARGET_UNITS
      COMMENT = 'Planned production target for the shift',
    production.energy_consumed_raw AS ENERGY_CONSUMED_KWH
      COMMENT = 'Energy consumed in kilowatt-hours',
    downtime.duration_raw AS DURATION_MINUTES
      COMMENT = 'Duration of downtime event in minutes',
    downtime.cost_impact_raw AS COST_IMPACT_USD
      COMMENT = 'Financial impact of downtime event in USD',
    maintenance.total_cost_raw AS TOTAL_COST_USD
      COMMENT = 'Total maintenance cost including parts and labor'
  )

  DIMENSIONS (
    plants.plant_name_dim AS plants.PLANT_NAME
      WITH SYNONYMS = ('facility', 'factory')
      COMMENT = 'Name of the manufacturing plant',
    plants.city_dim AS plants.CITY
      COMMENT = 'City where plant is located',
    plants.country_dim AS plants.COUNTRY
      COMMENT = 'Country where plant is located',
    plants.region_dim AS plants.REGION
      WITH SYNONYMS = ('geography', 'area')
      COMMENT = 'Geographic region (North America, EMEA, APAC, Latin America)',
    plants.plant_type_dim AS plants.PLANT_TYPE
      COMMENT = 'Type of manufacturing operation',
    plants.tier_dim AS plants.TIER
      COMMENT = 'Plant tier classification (Tier 1 or Tier 2)',
    machines.machine_name_dim AS machines.MACHINE_NAME
      COMMENT = 'Descriptive name of the machine',
    machines.machine_type_dim AS machines.MACHINE_TYPE
      WITH SYNONYMS = ('equipment type', 'asset type')
      COMMENT = 'Machine category (CNC, ROB, PMP, WLD, ASM, INJ, CNV, PKG)',
    machines.manufacturer_dim AS machines.MANUFACTURER
      COMMENT = 'Machine manufacturer/OEM',
    machines.production_line_dim AS machines.PRODUCTION_LINE
      COMMENT = 'Production line assignment',
    machines.machine_status_dim AS machines.STATUS
      COMMENT = 'Current machine status (Active, Maintenance)',
    sensors.sensor_type_dim AS sensors.SENSOR_TYPE
      WITH SYNONYMS = ('measurement type')
      COMMENT = 'Type of sensor (Temperature, Vibration, Pressure, Current, Speed)',
    shifts.shift_name_dim AS shifts.SHIFT_NAME
      COMMENT = 'Name of the work shift',
    error_codes.error_category_dim AS error_codes.ERROR_CATEGORY
      COMMENT = 'Category of error (Thermal, Mechanical, Electrical, etc.)',
    error_codes.severity_dim AS error_codes.SEVERITY_LEVEL
      COMMENT = 'Severity classification of the error',
    sensor_readings.reading_timestamp_dim AS sensor_readings.READING_TIMESTAMP
      COMMENT = 'Timestamp when the sensor reading was captured',
    sensor_readings.is_anomaly_dim AS sensor_readings.IS_ANOMALY
      COMMENT = 'Whether this reading was flagged as anomalous',
    sensor_readings.quality_flag_dim AS sensor_readings.QUALITY_FLAG
      COMMENT = 'Quality classification of reading (GOOD, WARN, ALERT)',
    downtime.downtime_type_dim AS downtime.DOWNTIME_TYPE
      WITH SYNONYMS = ('outage type')
      COMMENT = 'Classification of downtime (Unplanned, Planned Maintenance, Emergency)',
    downtime.root_cause_dim AS downtime.ROOT_CAUSE
      COMMENT = 'Root cause description of the downtime event',
    production.production_date_dim AS production.PRODUCTION_DATE
      COMMENT = 'Date of production output record',
    maintenance.maintenance_type_dim AS maintenance.MAINTENANCE_TYPE
      COMMENT = 'Type of maintenance (Preventive, Corrective, Predictive, Emergency)',
    maintenance.priority_dim AS maintenance.PRIORITY
      COMMENT = 'Priority level of maintenance order',
    maintenance.maint_status_dim AS maintenance.STATUS
      COMMENT = 'Status of maintenance order (Completed, In Progress, Scheduled)',
    maintenance.was_predicted_dim AS maintenance.WAS_PREDICTED
      COMMENT = 'Whether this maintenance was triggered by predictive analytics'
  )

  METRICS (
    -- Sensor metrics
    sensor_readings.avg_sensor_value AS AVG(sensor_readings.SENSOR_VALUE)
      COMMENT = 'Average sensor reading value',
    sensor_readings.max_sensor_value AS MAX(sensor_readings.SENSOR_VALUE)
      COMMENT = 'Maximum sensor reading value',
    sensor_readings.reading_count AS COUNT(sensor_readings.READING_ID)
      COMMENT = 'Total number of sensor readings',
    sensor_readings.anomaly_count AS COUNT_IF(sensor_readings.IS_ANOMALY = TRUE)
      COMMENT = 'Count of anomalous sensor readings',

    -- Production metrics
    production.total_units_produced AS SUM(production.UNITS_PRODUCED)
      COMMENT = 'Total units produced',
    production.total_defects AS SUM(production.UNITS_DEFECTIVE)
      COMMENT = 'Total defective units',
    production.avg_yield AS AVG(production.YIELD_PCT)
      COMMENT = 'Average production yield percentage',
    production.total_energy_consumed AS SUM(production.ENERGY_CONSUMED_KWH)
      COMMENT = 'Total energy consumed in kWh',
    production.defect_rate AS SUM(production.UNITS_DEFECTIVE) / NULLIF(SUM(production.UNITS_PRODUCED), 0) * 100
      COMMENT = 'Defect rate as percentage of total production',
    production.oee_pct AS (SUM(production.UNITS_PRODUCED) / NULLIF(SUM(production.TARGET_UNITS), 0)) * ((SUM(production.UNITS_PRODUCED) - SUM(production.UNITS_DEFECTIVE) - SUM(production.SCRAP_UNITS)) / NULLIF(SUM(production.UNITS_PRODUCED), 0)) * 100
      COMMENT = 'Overall Equipment Effectiveness percentage (performance x quality)',

    -- Downtime metrics
    downtime.total_downtime_minutes AS SUM(downtime.DURATION_MINUTES)
      COMMENT = 'Total downtime duration in minutes',
    downtime.total_downtime_cost AS SUM(downtime.COST_IMPACT_USD)
      COMMENT = 'Total financial impact of downtime in USD',
    downtime.avg_downtime_duration AS AVG(downtime.DURATION_MINUTES)
      COMMENT = 'Average duration of downtime events in minutes',
    downtime.downtime_event_count AS COUNT(downtime.DOWNTIME_ID)
      COMMENT = 'Number of downtime events',
    downtime.mttr_minutes AS SUM(downtime.DURATION_MINUTES) / NULLIF(COUNT(downtime.DOWNTIME_ID), 0)
      COMMENT = 'Mean Time To Repair in minutes',

    -- Maintenance metrics
    maintenance.total_maintenance_cost AS SUM(maintenance.TOTAL_COST_USD)
      COMMENT = 'Total maintenance expenditure in USD',
    maintenance.avg_resolution_days AS AVG(maintenance.DAYS_TO_COMPLETE)
      COMMENT = 'Average days to complete maintenance orders',
    maintenance.maintenance_order_count AS COUNT(maintenance.ORDER_ID)
      COMMENT = 'Total number of maintenance orders',
    maintenance.predictive_maintenance_pct AS COUNT_IF(maintenance.WAS_PREDICTED = TRUE) / NULLIF(COUNT(maintenance.ORDER_ID), 0) * 100
      COMMENT = 'Percentage of maintenance orders triggered by predictive analytics'
  )

  COMMENT = 'IoT Manufacturing Analytics - Plant operations, machine health, production output, and maintenance intelligence. Synced with ThoughtSpot model including OEE, MTTR, and defect rate formulas.'

  AI_SQL_GENERATION 'This semantic view covers IoT manufacturing operations across 8 global plants. When analyzing trends use PRODUCTION_DATE or READING_TIMESTAMP for time series. Machine types are abbreviated: CNC=Computer Numerical Control, ROB=Robotics, PMP=Hydraulic Press, WLD=Welder, ASM=Assembly, INJ=Injection Molding, CNV=Conveyor, PKG=Packaging. OEE = Overall Equipment Effectiveness (performance x quality). MTTR = Mean Time To Repair. Always round percentages to 2 decimal places and monetary values to 2 decimal places.';
