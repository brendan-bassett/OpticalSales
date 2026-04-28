
/*
-----------------------------------------------------------------------------------------------------------------------
        0. CREATE TABLES

        Create static tables
        Load data from files
        Simple data type conversions
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--   Create static tables
-- --------------------------------------------------------------------------------------------------------------------
	
--  These tables may change with each batch. They need to be refreshed entirely, rather than added to.

DROP TABLE IF EXISTS source_contacts_inventory;
CREATE TABLE source_contacts_inventory (

    model VARCHAR,
    modality VARCHAR,
    category VARCHAR,
    qty SMALLINT
);
	
DROP TABLE IF EXISTS source_frame_inventory;
CREATE TABLE source_frame_inventory (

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


-- --------------------------------------------------------------------------------------------------------------------
--   Create source tables for batch data
-- --------------------------------------------------------------------------------------------------------------------
	
--  These tables are where we receive the next batch of data.

DROP TABLE IF EXISTS source_frame_sales;
CREATE TABLE source_frame_sales (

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

DROP TABLE IF EXISTS source_ii_adhoc;
CREATE TABLE source_ii_adhoc (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date DATE,
    code VARCHAR
    description	VARCHAR,
    unit_price VARCHAR,
    qty INTEGER,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    employee_id INTEGER
);

DROP TABLE IF EXISTS source_ii_contacts;
CREATE TABLE source_ii_contacts (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date DATE,
    code VARCHAR
    description	VARCHAR,
    unit_price VARCHAR,
    qty INTEGER,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    employee_id INTEGER,
    product_category VARCHAR,
    manufacturer VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    product_location VARCHAR
);

DROP TABLE IF EXISTS source_ii_glasses;
CREATE TABLE source_ii_glasses (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date DATE,
    code VARCHAR
    description	VARCHAR,
    unit_price VARCHAR,
    qty INTEGER,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    employee_id INTEGER,
    product_category VARCHAR,
    manufacturer VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    product_location VARCHAR
);

DROP TABLE IF EXISTS source_ii_other;
CREATE TABLE source_ii_other (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date DATE,
    code VARCHAR
    description	VARCHAR,
    unit_price VARCHAR,
    qty INTEGER,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    employee_id INTEGER
);

DROP TABLE IF EXISTS source_ii_otherproducts;
CREATE TABLE source_ii_otherproducts (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date DATE,
    code VARCHAR
    description	VARCHAR,
    unit_price VARCHAR,
    qty INTEGER,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    employee_id INTEGER,
    product_category VARCHAR,
    manufacturer VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    product_location VARCHAR
);

DROP TABLE IF EXISTS source_ii_services;
CREATE TABLE source_ii_services (

    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date DATE,
    code VARCHAR
    description	VARCHAR,
    unit_price VARCHAR,
    qty INTEGER,
    extended_price VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    balance VARCHAR,
    employee_id INTEGER,
    product_category VARCHAR,
    manufacturer VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    product_location VARCHAR
);

DROP TABLE IF EXISTS source_invoices;
CREATE TABLE source_invoices (

    service_date DATE,
    location VARCHAR,
    payor_type VARCHAR,
    insurance_type VARCHAR,
    insurance_name VARCHAR,	
    patient_id INTEGER,
    pt_dob DATE,
    pt_gender VARCHAR,
    sub-total VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    total VARCHAR,
    paid_amount VARCHAR,
    balance VARCHAR,
    invoice_id INTEGER,
    provider_id INTEGER
);

DROP TABLE IF EXISTS source_weekly_inventory;
CREATE TABLE source_weekly_inventory (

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
	