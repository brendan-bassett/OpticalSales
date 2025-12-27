

-- --------------------------------------------------------------------------------------------------------------------
--   Import Frame Sales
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

-- Configure columns & data types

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


-- --------------------------------------------------------------------------------------------------------------------
--   Import Invoice Exams
-- --------------------------------------------------------------------------------------------------------------------
	
DROP TABLE IF EXISTS invoice_exams;
CREATE TABLE invoice_exams (

    payor_type VARCHAR,
    exam_type VARCHAR,
    invoice_service_date DATE,
    location VARCHAR,
    invoice_id BIGINT,
    patient_id BIGINT,
    unit_price VARCHAR,
    provider_id INTEGER
);

-- \COPY invoice_exams FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceExams-22-24.csv' DELIMITER ',' CSV HEADER;

ALTER TABLE frame_sales RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE frame_sales ADD COLUMN unit_price NUMERIC(6, 2);
UPDATE frame_sales SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE frame_sales SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE frame_sales SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE frame_sales DROP COLUMN unit_price_var;


-- --------------------------------------------------------------------------------------------------------------------
--   Import Invoice Frames
-- --------------------------------------------------------------------------------------------------------------------
	
DROP TABLE IF EXISTS invoice_frames;
CREATE TABLE invoice_frames (

    service_date DATE,
    invoice_location VARCHAR,
    payor_type VARCHAR,
    invoice_id BIGINT,
    patient_id BIGINT,
    item_unit_price VARCHAR,
    item_extended_price VARCHAR,
    item_discounts VARCHAR,
    item_adjustments VARCHAR,
    item_balance VARCHAR,
    product_location VARCHAR,
    manufacturer VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    retail VARCHAR,
    wholesale VARCHAR,
    employee_id VARCHAR
);

-- \COPY invoice_frames FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceFrames-22-24.csv' DELIMITER ',' CSV HEADER;

ALTER TABLE invoice_frames RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoice_frames ADD COLUMN item_unit_price NUMERIC(6, 2);
UPDATE invoice_frames SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoice_frames SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoice_frames SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_unit_price_var;

ALTER TABLE invoice_frames RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoice_frames ADD COLUMN item_extended_price NUMERIC(6, 2);
UPDATE invoice_frames SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoice_frames SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoice_frames SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_extended_price_var;

ALTER TABLE invoice_frames RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoice_frames ADD COLUMN item_discounts NUMERIC(6, 2);
UPDATE invoice_frames SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoice_frames SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoice_frames SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_discounts_var;

ALTER TABLE invoice_frames RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoice_frames ADD COLUMN item_adjustments NUMERIC(6, 2);
UPDATE invoice_frames SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoice_frames SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoice_frames SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_adjustments_var;

ALTER TABLE invoice_frames RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoice_frames ADD COLUMN item_balance NUMERIC(6, 2);
UPDATE invoice_frames SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoice_frames SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoice_frames SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_balance_var;

ALTER TABLE invoice_frames RENAME COLUMN retail TO retail_var;
ALTER TABLE invoice_frames ADD COLUMN retail NUMERIC(6, 2);
UPDATE invoice_frames SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoice_frames SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoice_frames SET retail = CAST(retail_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN retail_var;

ALTER TABLE invoice_frames RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE invoice_frames ADD COLUMN wholesale NUMERIC(6, 2);
UPDATE invoice_frames SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE invoice_frames SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE invoice_frames SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN wholesale_var;


-- --------------------------------------------------------------------------------------------------------------------
--   Import Inventory
-- --------------------------------------------------------------------------------------------------------------------
	
DROP TABLE IF EXISTS inventory;
CREATE TABLE inventory (

    product_location VARCHAR,
    manufacturer VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    color VARCHAR,
    category VARCHAR,
    retail VARCHAR,
    wholesale VARCHAR,
    eye VARCHAR,
    bridge VARCHAR,
    temple VARCHAR,
    inventory_id INTEGER
);

-- \COPY inventory FROM 'F:/OpticalSales/Import-2025-12-25/Inventory.csv' DELIMITER ',' CSV HEADER;

ALTER TABLE inventory RENAME COLUMN retail TO retail_var;
ALTER TABLE inventory ADD COLUMN retail NUMERIC(6, 2);
UPDATE inventory SET retail_var = REPLACE(retail_var, '$', '');
UPDATE inventory SET retail_var = REPLACE(retail_var, ',', '');
UPDATE inventory SET retail = CAST(retail_var AS numeric);
ALTER TABLE inventory DROP COLUMN retail_var;

ALTER TABLE inventory RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE inventory ADD COLUMN wholesale NUMERIC(6, 2);
UPDATE inventory SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE inventory SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE inventory SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE inventory DROP COLUMN wholesale_var;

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


-- --------------------------------------------------------------------------------------------------------------------
--   Import InvoiceItems-Other
-- --------------------------------------------------------------------------------------------------------------------
	
DROP TABLE IF EXISTS invoiceitems_other;
CREATE TABLE invoiceitems_other (
    
    payor_type VARCHAR,
    insurance_name VARCHAR,
    service_date DATE,
    invoice_location VARCHAR,
    invoice_id BIGINT,
    item_desc VARCHAR,
    item_unit_price VARCHAR,
    item_qty VARCHAR,
    item_extended_price VARCHAR,
    item_discounts VARCHAR,
    item_adjustments VARCHAR,
    item_balance VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id INTEGER
);

-- \COPY invoiceitems_other FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceItems-Other.csv' DELIMITER ',' CSV HEADER;

ALTER TABLE invoiceitems_other RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_unit_price NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoiceitems_other SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoiceitems_other SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_unit_price_var;

ALTER TABLE invoiceitems_other RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_extended_price NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoiceitems_other SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoiceitems_other SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_extended_price_var;

ALTER TABLE invoiceitems_other RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_discounts NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoiceitems_other SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoiceitems_other SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_discounts_var;

ALTER TABLE invoiceitems_other RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_adjustments NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoiceitems_other SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoiceitems_other SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_adjustments_var;

ALTER TABLE invoiceitems_other RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_balance NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoiceitems_other SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoiceitems_other SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_balance_var;


-- --------------------------------------------------------------------------------------------------------------------
--   Import InvoiceItems-Products
-- --------------------------------------------------------------------------------------------------------------------
	
DROP TABLE IF EXISTS invoiceitems_products;
CREATE TABLE invoiceitems_products (

    service_date DATE,
    invoice_location VARCHAR,
    payor_type VARCHAR,
    insurance_name VARCHAR,
    invoice_id BIGINT,
    item_code VARCHAR,
    item_desc VARCHAR,
    item_unit_price VARCHAR,
    item_qty VARCHAR,
    item_extended_price VARCHAR,
    item_discounts VARCHAR,
    item_adjustments VARCHAR,
    item_balance VARCHAR,
    product_location VARCHAR,
    product_type VARCHAR,
    product_manufacturer VARCHAR,
    product_brand VARCHAR,
    product_model VARCHAR,
    product_retail VARCHAR,
    product_wholesale VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id INTEGER
);

-- \COPY invoiceitems_products FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceItems-Products.csv' DELIMITER ',' CSV HEADER;

ALTER TABLE invoiceitems_products RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_unit_price NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoiceitems_products SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoiceitems_products SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_unit_price_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_extended_price NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoiceitems_products SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoiceitems_products SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_extended_price_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_discounts NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoiceitems_products SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoiceitems_products SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_discounts_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_adjustments NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoiceitems_products SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoiceitems_products SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_adjustments_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_balance NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoiceitems_products SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoiceitems_products SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_balance_var;

ALTER TABLE invoiceitems_products RENAME COLUMN product_retail TO retail_var;
ALTER TABLE invoiceitems_products ADD COLUMN product_retail NUMERIC(6, 2);
UPDATE invoiceitems_products SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoiceitems_products SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoiceitems_products SET product_retail = CAST(retail_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN retail_var;

ALTER TABLE invoiceitems_products RENAME COLUMN product_wholesale TO wholesale_var;
ALTER TABLE invoiceitems_products ADD COLUMN product_wholesale NUMERIC(6, 2);
UPDATE invoiceitems_products SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE invoiceitems_products SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE invoiceitems_products SET product_wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN wholesale_var;


-- --------------------------------------------------------------------------------------------------------------------
--   Import InvoiceItems-Services
-- --------------------------------------------------------------------------------------------------------------------
	
DROP TABLE IF EXISTS invoiceitems_services;
CREATE TABLE invoiceitems_services (

    service_date DATE,
    invoice_location VARCHAR,
    payor_type VARCHAR,
    insurance_name VARCHAR,
    invoice_id BIGINT,
    service_code VARCHAR,
    service_desc VARCHAR,
    service_retail VARCHAR,
    item_unit_price VARCHAR,
    item_qty VARCHAR,
    item_extended_price VARCHAR,
    item_discounts VARCHAR,
    item_adjustments VARCHAR,
    item_balance VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id INTEGER
);

-- \COPY invoiceitems_services FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceItems-Services.csv' DELIMITER ',' CSV HEADER;

ALTER TABLE invoiceitems_services RENAME COLUMN service_retail TO retail_var;
ALTER TABLE invoiceitems_services ADD COLUMN service_retail NUMERIC(6, 2);
UPDATE invoiceitems_services SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoiceitems_services SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoiceitems_services SET service_retail = CAST(retail_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN retail_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_unit_price NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoiceitems_services SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoiceitems_services SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_unit_price_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_extended_price NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoiceitems_services SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoiceitems_services SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_extended_price_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_discounts NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoiceitems_services SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoiceitems_services SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_discounts_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_adjustments NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoiceitems_services SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoiceitems_services SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_adjustments_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_balance NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoiceitems_services SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoiceitems_services SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_balance_var;
