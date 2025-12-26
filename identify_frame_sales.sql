

-- --------------------------------------------------------------------------------------------------------------------
--   Import Frame Sales Table
-- --------------------------------------------------------------------------------------------------------------------
	
DROP TABLE IF EXISTS frame_sales;
CREATE TABLE frame_sales (

    service_date DATE,
    location VARCHAR,	
    manufacturer VARCHAR,	
    brand VARCHAR,	
    model VARCHAR,	
    color VARCHAR,	
    color_code VARCHAR,	
    eye REAL,	
    bridge REAL,	
    temple REAL,	
    inventory_id INTEGER,	
    qty_sold SMALLINT,	
    retail VARCHAR,	
    wholesale VARCHAR,	
    wholesale2 VARCHAR,	
    avg_age VARCHAR
);

-- \COPY frame_sales FROM 'F:/OpticalSales/Import-2025-12-25/FrameSales-22-24.csv' DELIMITER ',' CSV HEADER;

-- Configure columns & data types.ACCESS

ALTER TABLE frame_sales DROP COLUMN wholesale2;

ALTER TABLE frame_sales RENAME COLUMN eye TO eye_var;
ALTER TABLE frame_sales ADD COLUMN eye SMALLINT;
UPDATE frame_sales SET eye = ROUND(eye_var);
ALTER TABLE frame_sales DROP COLUMN eye_var;

ALTER TABLE frame_sales RENAME COLUMN bridge TO bridge_var;
ALTER TABLE frame_sales ADD COLUMN bridge SMALLINT;
UPDATE frame_sales SET bridge = ROUND(bridge_var);
ALTER TABLE frame_sales DROP COLUMN bridge_var;

ALTER TABLE frame_sales RENAME COLUMN temple TO temple_var;
ALTER TABLE frame_sales ADD COLUMN temple SMALLINT;
UPDATE frame_sales SET temple = ROUND(temple_var);
ALTER TABLE frame_sales DROP COLUMN temple_var;

ALTER TABLE frame_sales RENAME COLUMN retail TO retail_var;
ALTER TABLE frame_sales ADD COLUMN retail NUMERIC(6, 2);
UPDATE frame_sales SET retail_var = REPLACE(retail_var, '$', '');
UPDATE frame_sales SET retail_var = REPLACE(retail_var, ',', '');
UPDATE frame_sales SET retail = CAST(retail_var AS numeric);
ALTER TABLE frame_sales DROP COLUMN retail_var;

ALTER TABLE frame_sales RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE frame_sales ADD COLUMN wholesale NUMERIC(6, 2);
UPDATE frame_sales SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE frame_sales SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE frame_sales SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE frame_sales DROP COLUMN wholesale_var;

ALTER TABLE frame_sales RENAME COLUMN avg_age TO avg_age_var;
ALTER TABLE frame_sales ADD COLUMN avg_age REAL;
UPDATE frame_sales SET avg_age_var = REPLACE(avg_age_var, ',', '');
UPDATE frame_sales SET avg_age_var = REPLACE(avg_age_var, '.00', '');
UPDATE frame_sales SET avg_age = CAST(avg_age_var AS real);
ALTER TABLE frame_sales DROP COLUMN avg_age_var;
