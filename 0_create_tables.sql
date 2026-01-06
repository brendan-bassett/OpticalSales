
/*
-----------------------------------------------------------------------------------------------------------------------
        0. CREATE TABLES

        Initialize the tables so the data can be loaded into them.
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--   Create tables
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

DROP TABLE IF EXISTS invoiceitems_other;
CREATE TABLE invoiceitems_other (

    payor_type VARCHAR,
    insurance_name VARCHAR,
    service_date DATE,
    location_name VARCHAR,
    invoice_id BIGINT,
    service_code VARCHAR,
    item_post_date DATE,
    item_desc VARCHAR,
    item_unit_price VARCHAR,
    item_qty SMALLINT,
    item_extended_price VARCHAR,
    item_discounts VARCHAR,
    item_adjustments VARCHAR,
    item_balance VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id BIGINT
);

DROP TABLE IF EXISTS invoiceitems_products;
CREATE TABLE invoiceitems_products (

    service_date DATE,
    location_name VARCHAR,
    payor_type VARCHAR,
    insurance_name VARCHAR,     -- "Insurance Payor Insurance Type" incorrectly exported. Should have been insurance name.
    invoice_id BIGINT,
    item_post_date DATE,
    item_code VARCHAR,
    item_unit_price VARCHAR,
    item_qty SMALLINT,
    item_extended_price VARCHAR,
    item_discounts VARCHAR,
    item_adjustments VARCHAR,
    item_balance VARCHAR,
    product_location VARCHAR,
    product_type VARCHAR,       -- "product category name" in import csv
    product_manufacturer VARCHAR,
    product_brand VARCHAR,
    product_model VARCHAR,
    product_retail VARCHAR,
    product_wholesale VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id BIGINT
);
	
DROP TABLE IF EXISTS invoiceitems_services;
CREATE TABLE invoiceitems_services (

    service_date DATE,
    location_name VARCHAR,
    payor_type VARCHAR,
    insurance_name VARCHAR,
    invoice_id BIGINT,
    service_code VARCHAR,
    service_desc VARCHAR,
    service_retail VARCHAR,
    item_post_date DATE,
    item_unit_price VARCHAR,
    item_qty SMALLINT,
    item_extended_price VARCHAR,
    item_discounts VARCHAR,
    item_adjustments VARCHAR,
    item_balance VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id BIGINT
);

DROP TABLE IF EXISTS invoices;
CREATE TABLE invoices (

    service_date DATE,
    invoice_id BIGINT,
    invoice_location VARCHAR,
    patient_id BIGINT,
    pt_gender VARCHAR,
    pt_age INT,
    payor_type VARCHAR,
    insurance_name VARCHAR,
    provider_id BIGINT,
    invoice_subtotal VARCHAR,
    invoice_discounts VARCHAR,
    invoice_total VARCHAR,
    invoice_adjustments VARCHAR,
    invoice_paidamount VARCHAR
);
