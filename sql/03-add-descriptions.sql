----------------------------------------------------------------------
-- 03-add-descriptions.sql
-- Adds table and column descriptions for AI agent context
-- Run AFTER 01-create-schema.sql and 02-populate-data.sql
----------------------------------------------------------------------

-- TABLE COMMENTS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_DATE SET COMMENT = 'Date dimension spanning 2023-2025 for time-series analysis of manufacturing operations';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_PLANTS SET COMMENT = 'Manufacturing plant dimension with 8 global facilities including location, capacity, certification, and operational attributes';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_MACHINES SET COMMENT = 'Machine asset dimension with 80 machines across 8 types including specifications, criticality scores, and maintenance schedules';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_SENSORS SET COMMENT = 'IoT sensor dimension with 400 sensors (5 types per machine) including calibration data and alert thresholds';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_SHIFTS SET COMMENT = 'Work shift dimension defining 4 shift patterns with supervisor assignments and crew sizes';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_ERROR_CODES SET COMMENT = 'Error code reference table with severity classification, root cause categories, and prescribed corrective actions';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.FACT_SENSOR_READINGS SET COMMENT = 'High-frequency IoT sensor telemetry readings with ML-based anomaly detection scores and quality flags';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.FACT_MACHINE_DOWNTIME SET COMMENT = 'Machine downtime events capturing duration, root cause, production loss, and financial impact';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.FACT_PRODUCTION_OUTPUT SET COMMENT = 'Daily production output metrics per machine and shift including yield, defects, energy consumption, and material usage';
ALTER TABLE ONETEAM.IOT_MANUFACTURING.FACT_MAINTENANCE_ORDERS SET COMMENT = 'Maintenance work orders tracking cost, resolution time, and predictive vs reactive maintenance classification';

-- DIM_DATE COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_DATE ALTER
  COLUMN DATE_KEY COMMENT 'Surrogate key for the date dimension',
  COLUMN FULL_DATE COMMENT 'Calendar date in DATE format',
  COLUMN YEAR COMMENT 'Four-digit calendar year',
  COLUMN QUARTER COMMENT 'Calendar quarter (1-4)',
  COLUMN MONTH COMMENT 'Calendar month number (1-12)',
  COLUMN MONTH_NAME COMMENT 'Abbreviated month name (Jan, Feb, etc.)',
  COLUMN WEEK_OF_YEAR COMMENT 'ISO week number within the year (1-53)',
  COLUMN DAY_OF_WEEK COMMENT 'Day of week number (0=Sunday, 6=Saturday)',
  COLUMN DAY_NAME COMMENT 'Abbreviated day name (Mon, Tue, etc.)',
  COLUMN IS_WEEKDAY COMMENT 'TRUE if Monday-Friday, FALSE for weekends',
  COLUMN SEASON COMMENT 'Meteorological season (Winter, Spring, Summer, Fall)';

-- DIM_PLANTS COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_PLANTS ALTER
  COLUMN PLANT_ID COMMENT 'Unique plant identifier (e.g. PLT-CHI, PLT-DET)',
  COLUMN PLANT_NAME COMMENT 'Full descriptive name of the manufacturing facility',
  COLUMN CITY COMMENT 'City where the plant is physically located',
  COLUMN STATE_PROVINCE COMMENT 'State or province of the plant location',
  COLUMN COUNTRY COMMENT 'Country where the plant operates',
  COLUMN REGION COMMENT 'Geographic business region (North America, EMEA, APAC, Latin America)',
  COLUMN PLANT_TYPE COMMENT 'Primary manufacturing operation type (e.g. Precision CNC, Automotive Assembly)',
  COLUMN SQUARE_FOOTAGE COMMENT 'Total facility floor area in square feet',
  COLUMN NUM_PRODUCTION_LINES COMMENT 'Number of active production lines in the facility',
  COLUMN ISO_CERTIFIED COMMENT 'Whether the plant holds ISO 9001 certification',
  COLUMN ENERGY_SOURCE COMMENT 'Primary energy source (Grid, Solar, Wind, Natural Gas, Diesel)',
  COLUMN AVG_AMBIENT_TEMP_C COMMENT 'Average ambient temperature at the facility in degrees Celsius',
  COLUMN AVG_HUMIDITY_PCT COMMENT 'Average relative humidity percentage at the facility',
  COLUMN ENERGY_COST_PER_KWH COMMENT 'Local energy cost per kilowatt-hour in USD',
  COLUMN FACILITY_MANAGER COMMENT 'Name of the plant facility manager',
  COLUMN COMMISSIONING_DATE COMMENT 'Date the plant was officially commissioned and began operations',
  COLUMN TIER COMMENT 'Plant strategic tier classification (Tier 1 = flagship, Tier 2 = regional)';

-- DIM_MACHINES COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_MACHINES ALTER
  COLUMN MACHINE_ID COMMENT 'Unique machine identifier (e.g. MCH-0001)',
  COLUMN PLANT_ID COMMENT 'Foreign key to DIM_PLANTS identifying the facility where machine is installed',
  COLUMN MACHINE_NAME COMMENT 'Human-readable machine name combining type and sequence number',
  COLUMN MACHINE_TYPE COMMENT 'Machine category code (CNC, ROB, PMP, WLD, ASM, INJ, CNV, PKG)',
  COLUMN MANUFACTURER COMMENT 'Original equipment manufacturer (e.g. Fanuc, KUKA, Bosch Rexroth)',
  COLUMN MODEL_NUMBER COMMENT 'Manufacturer model designation',
  COLUMN SERIAL_NUMBER COMMENT 'Unique manufacturer serial number',
  COLUMN INSTALL_DATE COMMENT 'Date the machine was installed at the plant',
  COLUMN WARRANTY_EXPIRY_DATE COMMENT 'Date when manufacturer warranty expires',
  COLUMN EXPECTED_LIFESPAN_YEARS COMMENT 'Expected operational lifespan in years',
  COLUMN CRITICALITY_SCORE COMMENT 'Production criticality rating 1-10 (10=most critical to operations)',
  COLUMN PRODUCTION_LINE COMMENT 'Production line assignment (e.g. LINE-1 through LINE-6)',
  COLUMN OPERATING_VOLTAGE COMMENT 'Required operating voltage in volts',
  COLUMN MAX_OPERATING_TEMP_C COMMENT 'Maximum safe operating temperature in degrees Celsius',
  COLUMN MAINTENANCE_INTERVAL_DAYS COMMENT 'Scheduled preventive maintenance interval in days',
  COLUMN STATUS COMMENT 'Current operational status (Active, Maintenance)';

-- DIM_SENSORS COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_SENSORS ALTER
  COLUMN SENSOR_ID COMMENT 'Unique sensor identifier (e.g. SNS-00001)',
  COLUMN MACHINE_ID COMMENT 'Foreign key to DIM_MACHINES identifying which machine the sensor monitors',
  COLUMN SENSOR_TYPE COMMENT 'Type of measurement (Temperature, Vibration, Pressure, Current, Speed)',
  COLUMN SENSOR_NAME COMMENT 'Descriptive sensor name combining type and machine name',
  COLUMN MANUFACTURER COMMENT 'Sensor hardware manufacturer (e.g. Honeywell, Fluke, Omron)',
  COLUMN UNIT_OF_MEASURE COMMENT 'Engineering unit for readings (C, mm/s RMS, bar, Amps, RPM)',
  COLUMN MIN_THRESHOLD COMMENT 'Minimum acceptable reading value before triggering an alert',
  COLUMN MAX_THRESHOLD COMMENT 'Maximum acceptable reading value before triggering an alert',
  COLUMN CALIBRATION_DATE COMMENT 'Date of most recent sensor calibration',
  COLUMN FIRMWARE_VERSION COMMENT 'Current firmware version installed on the sensor',
  COLUMN IS_ACTIVE COMMENT 'Whether the sensor is currently active and transmitting data';

-- DIM_SHIFTS COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_SHIFTS ALTER
  COLUMN SHIFT_ID COMMENT 'Unique shift identifier (SHIFT-A, SHIFT-B, SHIFT-C, SHIFT-W)',
  COLUMN SHIFT_NAME COMMENT 'Descriptive shift name (Morning, Afternoon, Night, Weekend)',
  COLUMN START_HOUR COMMENT 'Shift start time as hour of day (0-23)',
  COLUMN END_HOUR COMMENT 'Shift end time as hour of day (0-23)',
  COLUMN SHIFT_SUPERVISOR COMMENT 'Name of the shift supervisor',
  COLUMN CREW_SIZE COMMENT 'Standard number of workers assigned to this shift',
  COLUMN IS_OVERNIGHT COMMENT 'TRUE if the shift spans midnight';

-- DIM_ERROR_CODES COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.DIM_ERROR_CODES ALTER
  COLUMN ERROR_CODE COMMENT 'Unique error code identifier (e.g. ERR-OVT, ERR-VIB)',
  COLUMN ERROR_CATEGORY COMMENT 'Error classification category (Thermal, Mechanical, Hydraulic, Electrical, Calibration, Network, Sensor, Process, Wear)',
  COLUMN ERROR_DESCRIPTION COMMENT 'Human-readable description of the error condition',
  COLUMN SEVERITY_LEVEL COMMENT 'Error severity (Critical, High, Medium, Low)',
  COLUMN RECOMMENDED_ACTION COMMENT 'Prescribed corrective action for this error type',
  COLUMN ESTIMATED_RESOLUTION_HOURS COMMENT 'Expected time to resolve this error in hours',
  COLUMN REQUIRES_SHUTDOWN COMMENT 'Whether this error requires an immediate machine shutdown';

-- FACT_SENSOR_READINGS COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.FACT_SENSOR_READINGS ALTER
  COLUMN READING_ID COMMENT 'Auto-incrementing surrogate key for each sensor reading',
  COLUMN READING_TIMESTAMP COMMENT 'Exact timestamp when the sensor reading was captured',
  COLUMN DATE_KEY COMMENT 'Foreign key to DIM_DATE for date-based aggregations',
  COLUMN SHIFT_ID COMMENT 'Foreign key to DIM_SHIFTS identifying the active shift during reading',
  COLUMN SENSOR_ID COMMENT 'Foreign key to DIM_SENSORS identifying which sensor produced the reading',
  COLUMN MACHINE_ID COMMENT 'Foreign key to DIM_MACHINES identifying the monitored machine',
  COLUMN PLANT_ID COMMENT 'Foreign key to DIM_PLANTS identifying the facility',
  COLUMN SENSOR_VALUE COMMENT 'Measured sensor value in the units defined by the sensor type',
  COLUMN IS_ANOMALY COMMENT 'TRUE if ML anomaly detection flagged this reading as abnormal',
  COLUMN ANOMALY_SCORE COMMENT 'Anomaly confidence score from 0.0 (normal) to 1.0 (definite anomaly)',
  COLUMN QUALITY_FLAG COMMENT 'Reading quality classification (GOOD=normal, WARN=approaching threshold, ALERT=anomalous)';

-- FACT_MACHINE_DOWNTIME COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.FACT_MACHINE_DOWNTIME ALTER
  COLUMN DOWNTIME_ID COMMENT 'Auto-incrementing surrogate key for each downtime event',
  COLUMN MACHINE_ID COMMENT 'Foreign key to DIM_MACHINES identifying the affected machine',
  COLUMN PLANT_ID COMMENT 'Foreign key to DIM_PLANTS identifying the facility',
  COLUMN ERROR_CODE COMMENT 'Foreign key to DIM_ERROR_CODES identifying the triggering error',
  COLUMN SHIFT_ID COMMENT 'Foreign key to DIM_SHIFTS identifying when downtime occurred',
  COLUMN START_TIMESTAMP COMMENT 'Timestamp when the machine went offline',
  COLUMN END_TIMESTAMP COMMENT 'Timestamp when the machine returned to operation',
  COLUMN DURATION_MINUTES COMMENT 'Total downtime duration in minutes',
  COLUMN DOWNTIME_TYPE COMMENT 'Classification of downtime event (Unplanned, Planned Maintenance, Emergency)',
  COLUMN ROOT_CAUSE COMMENT 'Description of the root cause that triggered the downtime',
  COLUMN PRODUCTION_IMPACT_UNITS COMMENT 'Estimated number of production units lost during downtime',
  COLUMN COST_IMPACT_USD COMMENT 'Estimated financial impact of the downtime event in USD';

-- FACT_PRODUCTION_OUTPUT COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.FACT_PRODUCTION_OUTPUT ALTER
  COLUMN PRODUCTION_ID COMMENT 'Auto-incrementing surrogate key for each production record',
  COLUMN PRODUCTION_DATE COMMENT 'Calendar date of the production shift',
  COLUMN DATE_KEY COMMENT 'Foreign key to DIM_DATE for date-based aggregations',
  COLUMN SHIFT_ID COMMENT 'Foreign key to DIM_SHIFTS identifying the production shift',
  COLUMN MACHINE_ID COMMENT 'Foreign key to DIM_MACHINES identifying the producing machine',
  COLUMN PLANT_ID COMMENT 'Foreign key to DIM_PLANTS identifying the facility',
  COLUMN UNITS_PRODUCED COMMENT 'Total number of units manufactured during the shift',
  COLUMN UNITS_DEFECTIVE COMMENT 'Number of units that failed quality inspection',
  COLUMN SCRAP_UNITS COMMENT 'Number of units scrapped as unrecoverable waste',
  COLUMN CYCLE_TIME_SECONDS COMMENT 'Average cycle time per unit in seconds',
  COLUMN TARGET_UNITS COMMENT 'Planned production target for the shift',
  COLUMN YIELD_PCT COMMENT 'Production yield percentage: (produced - defective - scrap) / produced * 100',
  COLUMN ENERGY_CONSUMED_KWH COMMENT 'Total energy consumed during the shift in kilowatt-hours',
  COLUMN RAW_MATERIAL_KG COMMENT 'Total raw material consumed during the shift in kilograms';

-- FACT_MAINTENANCE_ORDERS COLUMNS
ALTER TABLE ONETEAM.IOT_MANUFACTURING.FACT_MAINTENANCE_ORDERS ALTER
  COLUMN ORDER_ID COMMENT 'Auto-incrementing surrogate key for each maintenance work order',
  COLUMN ORDER_DATE COMMENT 'Date the maintenance order was created',
  COLUMN DATE_KEY COMMENT 'Foreign key to DIM_DATE for date-based aggregations',
  COLUMN MACHINE_ID COMMENT 'Foreign key to DIM_MACHINES identifying the machine requiring maintenance',
  COLUMN PLANT_ID COMMENT 'Foreign key to DIM_PLANTS identifying the facility',
  COLUMN MAINTENANCE_TYPE COMMENT 'Type of maintenance work (Preventive, Corrective, Predictive, Emergency)',
  COLUMN PRIORITY COMMENT 'Work order priority level (Critical, High, Medium, Low)',
  COLUMN TECHNICIAN_NAME COMMENT 'Name of the assigned maintenance technician',
  COLUMN PARTS_COST_USD COMMENT 'Cost of replacement parts in USD',
  COLUMN LABOR_HOURS COMMENT 'Total labor hours spent on the maintenance order',
  COLUMN TOTAL_COST_USD COMMENT 'Total maintenance cost (parts + labor) in USD',
  COLUMN STATUS COMMENT 'Current work order status (Completed, In Progress, Scheduled)',
  COLUMN COMPLETION_DATE COMMENT 'Date the maintenance work was completed (NULL if not yet done)',
  COLUMN DAYS_TO_COMPLETE COMMENT 'Number of days from order creation to completion',
  COLUMN WAS_PREDICTED COMMENT 'TRUE if this order was triggered by predictive analytics rather than reactive failure';
