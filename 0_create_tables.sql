
/*
-----------------------------------------------------------------------------------------------------------------------
        0. CREATE TABLES

        Initialize the tables so the data can be loaded into them.
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--   Create tables
-- --------------------------------------------------------------------------------------------------------------------
	

DROP TABLE IF EXISTS contacts_inventory;
CREATE TABLE contacts_inventory (

    model VARCHAR,
    modality VARCHAR,
    category VARCHAR,
    qty SMALLINT
);

DROP TABLE IF EXISTS frame_sales;
CREATE TABLE frame_sales (

    post_date VARCHAR,
    location VARCHAR,	
    manufacturer VARCHAR,	
    collection VARCHAR,	
    model VARCHAR,	
    color VARCHAR,	
    color_code VARCHAR,	
    eye REAL,	
    bridge REAL,	
    temple REAL,	
    inventory_id INTEGER,	
    upc VARCHAR,
    sku VARCHAR,
    qty_sold SMALLINT,	
    gross VARCHAR,
    discount VARCHAR,
    tax VARCHAR,
    adjustments VARCHAR,
    net_sales VARCHAR,
    actual_cost VARCHAR,
    wholesale VARCHAR,	
    avg_age VARCHAR
);
	
DROP TABLE IF EXISTS frame_inventory;
CREATE TABLE frame_inventory (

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
    sku VARCHAR,
    retail VARCHAR,
    wholesale VARCHAR
);

DROP TABLE IF EXISTS invoiceitems_other;
CREATE TABLE invoiceitems_other (

    payor_type VARCHAR,
    insurance_name VARCHAR,
    service_date DATE,
    location VARCHAR,
    invoice_id BIGINT,
    service_code VARCHAR,
    post_date DATE,
    item_desc VARCHAR,
    unit_price VARCHAR,
    qty SMALLINT,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id BIGINT
);

DROP TABLE IF EXISTS invoiceitems_products;
CREATE TABLE invoiceitems_products (

    service_date DATE,
    location VARCHAR,
    payor_type VARCHAR,
    insurance_name VARCHAR,     -- "Insurance Payor Insurance Type" incorrectly exported. Should have been insurance name.
    invoice_id BIGINT,
    post_date DATE,
    item_code VARCHAR,
    unit_price VARCHAR,
    qty SMALLINT,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    product_location VARCHAR,
    type VARCHAR,       -- "product category name" in import csv
    manufacturer VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    retail VARCHAR,
    wholesale VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id BIGINT
);
	
DROP TABLE IF EXISTS invoiceitems_services;
CREATE TABLE invoiceitems_services (

    service_date DATE,
    location VARCHAR,
    payor_type VARCHAR,
    insurance_name VARCHAR,
    invoice_id BIGINT,
    code VARCHAR,
    description VARCHAR,
    retail VARCHAR,
    post_date DATE,
    unit_price VARCHAR,
    qty SMALLINT,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    patient_id BIGINT,
    employee_id INTEGER,
    provider_id BIGINT
);

DROP TABLE IF EXISTS invoices;
CREATE TABLE invoices (

    service_date DATE,
    invoice_date DATE,
    location VARCHAR,
    payor_type VARCHAR,
    insurance_name VARCHAR,
    invoice_id BIGINT,
    subtotal VARCHAR,
    discounts VARCHAR,
    tax VARCHAR,
    total VARCHAR,
    adjustments VARCHAR,
    paid_amount VARCHAR,
    patient_id BIGINT,
    pt_dob VARCHAR,
    pt_gender VARCHAR,
    provider_id BIGINT
);

DROP TABLE IF EXISTS weekly_inventory;
CREATE TABLE weekly_inventory (

    post_date VARCHAR,
    location VARCHAR,	
    manufacturer VARCHAR,	
    brand VARCHAR,	
    collection VARCHAR,	
    model VARCHAR,	
    color VARCHAR,	
    color_code VARCHAR,	
    eye REAL,	
    bridge REAL,	
    temple REAL,	
    inventory_id INTEGER,	
    description VARCHAR,
    upc VARCHAR,
    sku VARCHAR,
    retail VARCHAR,
    wholesale VARCHAR,
    stock SMALLINT,
    blank_col BOOLEAN
);
	