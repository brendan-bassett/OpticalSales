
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

DROP TABLE IF EXISTS invoiceitems_adhoc;
CREATE TABLE invoiceitems_adhoc (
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

DROP TABLE IF EXISTS invoiceitems_contacts;
CREATE TABLE invoiceitems_contacts (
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

DROP TABLE IF EXISTS invoiceitems_glasses;
CREATE TABLE invoiceitems_glasses (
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

DROP TABLE IF EXISTS invoiceitems_other;
CREATE TABLE invoiceitems_other (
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

DROP TABLE IF EXISTS invoiceitems_otherproducts;
CREATE TABLE invoiceitems_contacts (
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

DROP TABLE IF EXISTS invoiceitems_services;
CREATE TABLE invoiceitems_services (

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

DROP TABLE IF EXISTS invoices;
CREATE TABLE invoices (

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
	