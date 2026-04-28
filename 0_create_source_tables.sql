
/*
-----------------------------------------------------------------------------------------------------------------------
    0. CREATE SOURCE TABLES

    Declare Batch Variables
    Create static tables
    Create batch tables
    Create functions for loading data
    Load Static Tables
    Load batch tables
    Simple data type conversions
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--   Declare Batch Variables
-- --------------------------------------------------------------------------------------------------------------------
	
CREATE TEMPORARY TABLE batch_name (
    batch_name VARCHAR
);

INSERT INTO batch_name VALUES ('2020');     -- This must match the name of the folder the batch data is in.


-- --------------------------------------------------------------------------------------------------------------------
--   Create static tables
-- --------------------------------------------------------------------------------------------------------------------
	
--  These tables may change with each batch. They need to be refreshed entirely, rather than added to.

DROP TABLE IF EXISTS contacts_inventory;
CREATE TABLE contacts_inventory (

    model VARCHAR,
    modality VARCHAR,
    category VARCHAR,
    qty SMALLINT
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


-- --------------------------------------------------------------------------------------------------------------------
--   Create batch tables
-- --------------------------------------------------------------------------------------------------------------------
	
--  These tables are where we receive the next batch of data.

DROP TABLE IF EXISTS batch_frame_sales;
CREATE TABLE batch_frame_sales (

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
    avg_age VARCHAR         -- This cannot be imported directly as REAL because ages in the thousands have a ',' char
);

DROP TABLE IF EXISTS batch_ii_adhoc;
CREATE TABLE batch_ii_adhoc (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date VARCHAR,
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

DROP TABLE IF EXISTS batch_ii_contacts;
CREATE TABLE batch_ii_contacts (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date VARCHAR,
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

DROP TABLE IF EXISTS batch_ii_glasses;
CREATE TABLE batch_ii_glasses (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date VARCHAR,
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

DROP TABLE IF EXISTS batch_ii_other;
CREATE TABLE batch_ii_other (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date VARCHAR,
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

DROP TABLE IF EXISTS batch_ii_otherproducts;
CREATE TABLE batch_ii_otherproducts (
    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date VARCHAR,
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

DROP TABLE IF EXISTS batch_ii_services;
CREATE TABLE batch_ii_services (

    invoiceitem_id INTEGER,
    invoice_id INTEGER,
    post_date VARCHAR,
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

DROP TABLE IF EXISTS batch_source_invoices;
CREATE TABLE batch_source_invoices (

    service_date VARCHAR,
    location VARCHAR,
    payor_type VARCHAR,
    insurance_type VARCHAR,
    insurance_name VARCHAR,	
    patient_id INTEGER,
    pt_dob VARCHAR,
    pt_gender VARCHAR,
    subtotal VARCHAR,
    discounts VARCHAR,
    adjustments VARCHAR,
    total VARCHAR,
    paid_amount VARCHAR,
    balance VARCHAR,
    invoice_id INTEGER,
    provider_id INTEGER
);

DROP TABLE IF EXISTS batch_source_weekly_inventory;
CREATE TABLE batch_source_weekly_inventory (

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
	

-- --------------------------------------------------------------------------------------------------------------------
--   Create functions for loading data
-- --------------------------------------------------------------------------------------------------------------------
	

CREATE OR REPLACE FUNCTION load_static_file (file_name VARCHAR, table_name VARCHAR)
RETURNS VARCHAR
LANGUAGE plpgsql
AS

$$

    DECLARE
        s TEXT;

    BEGIN



        s :=  format('TRUNCATE %1$I', table_name);

        RAISE INFO '%', s;
        EXECUTE s;

        s :=  format('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\' + file_name + '.csv'' DELIMITER '','' CSV HEADER', 
                    table_name);

        RAISE INFO '%', s;
        EXECUTE s;

        RETURN '--------end load_static_file--------';

    END;

$$;


CREATE OR REPLACE FUNCTION load_batch_file (batch_name VARCHAR, file_name VARCHAR, table_name VARCHAR)
RETURNS VARCHAR
LANGUAGE plpgsql
AS

$$

    DECLARE
        s TEXT;

    BEGIN



        s :=  format('TRUNCATE %1$I', table_name);

        RAISE INFO '%', s;
        EXECUTE s;

        s :=  format('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\' 
                        + batch_name + '\' 
                        + file_name + '-' + batch_name + '.csv'
                        + ''' DELIMITER '','' CSV HEADER', 
                    table_name);

        RAISE INFO '%', s;
        EXECUTE s;

        s :=  format('ALTER TABLE %1$I ADD COLUMN %2$I VARCHAR'
                    table_name,
                    batch_name);

        RAISE INFO '%', s;
        EXECUTE s;

        s :=  format('UPDATE %1$I SET %2$I = ' + batch_name
                    table_name,
                    batch_name);

        RAISE INFO '%', s;
        EXECUTE s;

        RETURN '--------end load_batch_file--------';

    END;

$$;


-- --------------------------------------------------------------------------------------------------------------------
--   Load Static Data
-- --------------------------------------------------------------------------------------------------------------------

-- These files are OUTSIDE the batch folder and will be refreshed completely.

SELECT * FROM load_static_file (file_name => 'FrameInventory', table_name => 'frame_inventory');
SELECT * FROM load_static_file (file_name => 'ContactsInventory', table_name => 'contacts_inventory');


-- --------------------------------------------------------------------------------------------------------------------
--   Load Batch Data
-- --------------------------------------------------------------------------------------------------------------------

-- These files are INSIDE the batch folder and will be added to existing data.

SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'FrameSales', 
                                table_name => 'batch_frame_sales');

SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'InvoiceItems-Adhoc',
                                table_name => 'batch_ii_adhoc');
                                
SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'InvoiceItems-Contacts',
                                table_name => 'batch_ii_contacts');
                                
SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'InvoiceItems-Glasses',
                                table_name => 'batch_ii_glasses');
                                
SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'InvoiceItems-Other',
                                table_name => 'batch_ii_other');

SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'InvoiceItems-OtherProducts',
                                table_name => 'batch_ii_otherproducts');

SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'InvoiceItems-Services',
                                table_name => 'batch_ii_services');

SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'source_invoices',
                                table_name => 'batch_source_invoices');

SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'source_invoices',
                                table_name => 'batch_source_invoices');

SELECT * FROM load_batch_file (batch_name => (SELECT * FROM batch_name), 
                                file_name => 'WeeklyInventory',
                                table_name => 'batch_source_weekly_inventory');


-- --------------------------------------------------------------------------------------------------------------------
--   Configure columns & data types
-- --------------------------------------------------------------------------------------------------------------------


--  STATIC TABLES
------------------------

--  Contacts Inventory

ALTER TABLE frame_inventory RENAME COLUMN eye TO eye_var;
ALTER TABLE frame_inventory ADD COLUMN eye SMALLINT;
UPDATE frame_inventory SET eye = ROUND(eye_var);
ALTER TABLE frame_inventory DROP COLUMN eye_var;

ALTER TABLE frame_inventory RENAME COLUMN bridge TO bridge_var;
ALTER TABLE frame_inventory ADD COLUMN bridge SMALLINT;
UPDATE frame_inventory SET bridge = ROUND(bridge_var);
ALTER TABLE frame_inventory DROP COLUMN bridge_var;

ALTER TABLE frame_inventory RENAME COLUMN temple TO temple_var;
ALTER TABLE frame_inventory ADD COLUMN temple SMALLINT;
UPDATE frame_inventory SET temple = ROUND(temple_var);
ALTER TABLE frame_inventory DROP COLUMN temple_var;

ALTER TABLE frame_inventory RENAME COLUMN retail TO retail_var;
ALTER TABLE frame_inventory ADD COLUMN retail NUMERIC(7, 2);
UPDATE frame_inventory SET retail_var = REPLACE(retail_var, '$', '');
UPDATE frame_inventory SET retail_var = REPLACE(retail_var, ',', '');
UPDATE frame_inventory SET retail = CAST(retail_var AS numeric);
ALTER TABLE frame_inventory DROP COLUMN retail_var;

ALTER TABLE frame_inventory RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE frame_inventory ADD COLUMN wholesale NUMERIC(7, 2);
UPDATE frame_inventory SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE frame_inventory SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE frame_inventory SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE frame_inventory DROP COLUMN wholesale_var;

ALTER TABLE frame_inventory DROP COLUMN sku;

--  Frame Inventory

ALTER TABLE frame_inventory RENAME COLUMN eye TO eye_var;
ALTER TABLE frame_inventory ADD COLUMN eye SMALLINT;
UPDATE frame_inventory SET eye = ROUND(eye_var);
ALTER TABLE frame_inventory DROP COLUMN eye_var;

ALTER TABLE frame_inventory RENAME COLUMN bridge TO bridge_var;
ALTER TABLE frame_inventory ADD COLUMN bridge SMALLINT;
UPDATE frame_inventory SET bridge = ROUND(bridge_var);
ALTER TABLE frame_inventory DROP COLUMN bridge_var;

ALTER TABLE frame_inventory RENAME COLUMN temple TO temple_var;
ALTER TABLE frame_inventory ADD COLUMN temple SMALLINT;
UPDATE frame_inventory SET temple = ROUND(temple_var);
ALTER TABLE frame_inventory DROP COLUMN temple_var;

ALTER TABLE frame_inventory RENAME COLUMN retail TO retail_var;
ALTER TABLE frame_inventory ADD COLUMN retail NUMERIC(7, 2);
UPDATE frame_inventory SET retail_var = REPLACE(retail_var, '$', '');
UPDATE frame_inventory SET retail_var = REPLACE(retail_var, ',', '');
UPDATE frame_inventory SET retail = CAST(retail_var AS numeric);
ALTER TABLE frame_inventory DROP COLUMN retail_var;

ALTER TABLE frame_inventory RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE frame_inventory ADD COLUMN wholesale NUMERIC(7, 2);
UPDATE frame_inventory SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE frame_inventory SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE frame_inventory SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE frame_inventory DROP COLUMN wholesale_var;

ALTER TABLE frame_inventory DROP COLUMN sku;


--  BATCH TABLES
------------------------

--  Frame Sales

ALTER TABLE batch_frame_sales RENAME COLUMN post_date TO post_date_source;
ALTER TABLE batch_frame_sales ADD COLUMN post_date DATE;
UPDATE batch_frame_sales SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE batch_frame_sales DROP COLUMN post_date_source;

ALTER TABLE batch_frame_sales DROP COLUMN collection;

ALTER TABLE batch_frame_sales RENAME COLUMN eye TO eye_var;
ALTER TABLE batch_frame_sales ADD COLUMN eye SMALLINT;
UPDATE batch_frame_sales SET eye = ROUND(eye_var);
ALTER TABLE batch_frame_sales DROP COLUMN eye_var;


ALTER TABLE batch_frame_sales RENAME COLUMN bridge TO bridge_var;
ALTER TABLE batch_frame_sales ADD COLUMN bridge SMALLINT;
UPDATE batch_frame_sales SET bridge = ROUND(bridge_var);
ALTER TABLE batch_frame_sales DROP COLUMN bridge_var;

ALTER TABLE batch_frame_sales RENAME COLUMN temple TO temple_var;
ALTER TABLE batch_frame_sales ADD COLUMN temple SMALLINT;
UPDATE batch_frame_sales SET temple = ROUND(temple_var);
ALTER TABLE batch_frame_sales DROP COLUMN temple_var;

ALTER TABLE batch_frame_sales DROP COLUMN upc;
ALTER TABLE batch_frame_sales DROP COLUMN sku;

ALTER TABLE batch_frame_sales RENAME COLUMN gross TO retail_var;
ALTER TABLE batch_frame_sales ADD COLUMN retail NUMERIC(7, 2);
UPDATE batch_frame_sales SET retail_var = REPLACE(retail_var, '$', '');
UPDATE batch_frame_sales SET retail_var = REPLACE(retail_var, ',', '');
UPDATE batch_frame_sales SET retail = CAST(retail_var AS numeric);
ALTER TABLE batch_frame_sales DROP COLUMN retail_var;

UPDATE batch_frame_sales
SET retail = retail / qty_sold
WHERE qty_sold > 1;

ALTER TABLE batch_frame_sales DROP COLUMN discount;
ALTER TABLE batch_frame_sales DROP COLUMN tax;
ALTER TABLE batch_frame_sales DROP COLUMN adjustments;
ALTER TABLE batch_frame_sales DROP COLUMN net_sales;
ALTER TABLE batch_frame_sales DROP COLUMN actual_cost;

ALTER TABLE batch_frame_sales RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE batch_frame_sales ADD COLUMN wholesale NUMERIC(7, 2);
UPDATE batch_frame_sales SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE batch_frame_sales SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE batch_frame_sales SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE batch_frame_sales DROP COLUMN wholesale_var;

UPDATE batch_frame_sales
SET wholesale = wholesale / qty_sold
WHERE qty_sold > 1;

ALTER TABLE batch_frame_sales RENAME COLUMN avg_age TO avg_age_var;
ALTER TABLE batch_frame_sales ADD COLUMN avg_age REAL;
UPDATE batch_frame_sales SET avg_age_var = REPLACE(avg_age_var, ',', '');
UPDATE batch_frame_sales SET avg_age_var = REPLACE(avg_age_var, '.00', '');
UPDATE batch_frame_sales SET avg_age = CAST(avg_age_var AS real);
ALTER TABLE batch_frame_sales DROP COLUMN avg_age_var;


-- Invoice Items - Adhoc

ALTER TABLE source_ii_adhoc RENAME COLUMN post_date TO post_date_source;
ALTER TABLE source_ii_adhoc ADD COLUMN post_date DATE;
UPDATE source_ii_adhoc SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE source_ii_adhoc DROP COLUMN post_date_source;

ALTER TABLE source_ii_adhoc RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE source_ii_adhoc ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE source_ii_adhoc SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE source_ii_adhoc SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE source_ii_adhoc SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE source_ii_adhoc DROP COLUMN unit_price_var;

ALTER TABLE source_ii_adhoc RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE source_ii_adhoc ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE source_ii_adhoc SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE source_ii_adhoc SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE source_ii_adhoc SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE source_ii_adhoc DROP COLUMN extended_price_var;

ALTER TABLE source_ii_adhoc RENAME COLUMN discounts TO discounts_var;
ALTER TABLE source_ii_adhoc ADD COLUMN discounts NUMERIC(7, 2);
UPDATE source_ii_adhoc SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE source_ii_adhoc SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE source_ii_adhoc SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE source_ii_adhoc DROP COLUMN discounts_var;

ALTER TABLE source_ii_adhoc RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE source_ii_adhoc ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE source_ii_adhoc SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE source_ii_adhoc SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE source_ii_adhoc SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE source_ii_adhoc DROP COLUMN adjustments_var;

ALTER TABLE source_ii_adhoc RENAME COLUMN balance TO balance_var;
ALTER TABLE source_ii_adhoc ADD COLUMN balance NUMERIC(7, 2);
UPDATE source_ii_adhoc SET balance_var = REPLACE(balance_var, '$', '');
UPDATE source_ii_adhoc SET balance_var = REPLACE(balance_var, ',', '');
UPDATE source_ii_adhoc SET balance = CAST(balance_var AS numeric);
ALTER TABLE source_ii_adhoc DROP COLUMN balance_var;


-- Invoice Items - Contacts

ALTER TABLE source_ii_contacts RENAME COLUMN post_date TO post_date_source;
ALTER TABLE source_ii_contacts ADD COLUMN post_date DATE;
UPDATE source_ii_contacts SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE source_ii_contacts DROP COLUMN post_date_source;

ALTER TABLE source_ii_contacts RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE source_ii_contacts ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE source_ii_contacts SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE source_ii_contacts SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE source_ii_contacts SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE source_ii_contacts DROP COLUMN unit_price_var;

ALTER TABLE source_ii_contacts RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE source_ii_contacts ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE source_ii_contacts SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE source_ii_contacts SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE source_ii_contacts SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE source_ii_contacts DROP COLUMN extended_price_var;

ALTER TABLE source_ii_contacts RENAME COLUMN discounts TO discounts_var;
ALTER TABLE source_ii_contacts ADD COLUMN discounts NUMERIC(7, 2);
UPDATE source_ii_contacts SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE source_ii_contacts SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE source_ii_contacts SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE source_ii_contacts DROP COLUMN discounts_var;

ALTER TABLE source_ii_contacts RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE source_ii_contacts ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE source_ii_contacts SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE source_ii_contacts SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE source_ii_contacts SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE source_ii_contacts DROP COLUMN adjustments_var;

ALTER TABLE source_ii_contacts RENAME COLUMN balance TO balance_var;
ALTER TABLE source_ii_contacts ADD COLUMN balance NUMERIC(7, 2);
UPDATE source_ii_contacts SET balance_var = REPLACE(balance_var, '$', '');
UPDATE source_ii_contacts SET balance_var = REPLACE(balance_var, ',', '');
UPDATE source_ii_contacts SET balance = CAST(balance_var AS numeric);
ALTER TABLE source_ii_contacts DROP COLUMN balance_var;


-- Invoice Items - Glasses

ALTER TABLE source_ii_glasses RENAME COLUMN post_date TO post_date_source;
ALTER TABLE source_ii_glasses ADD COLUMN post_date DATE;
UPDATE source_ii_glasses SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE source_ii_glasses DROP COLUMN post_date_source;

ALTER TABLE source_ii_glasses RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE source_ii_glasses ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE source_ii_glasses SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE source_ii_glasses SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE source_ii_glasses SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE source_ii_glasses DROP COLUMN unit_price_var;

ALTER TABLE source_ii_glasses RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE source_ii_glasses ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE source_ii_glasses SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE source_ii_glasses SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE source_ii_glasses SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE source_ii_glasses DROP COLUMN extended_price_var;

ALTER TABLE source_ii_glasses RENAME COLUMN discounts TO discounts_var;
ALTER TABLE source_ii_glasses ADD COLUMN discounts NUMERIC(7, 2);
UPDATE source_ii_glasses SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE source_ii_glasses SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE source_ii_glasses SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE source_ii_glasses DROP COLUMN discounts_var;

ALTER TABLE source_ii_glasses RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE source_ii_glasses ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE source_ii_glasses SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE source_ii_glasses SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE source_ii_glasses SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE source_ii_glasses DROP COLUMN adjustments_var;

ALTER TABLE source_ii_glasses RENAME COLUMN balance TO balance_var;
ALTER TABLE source_ii_glasses ADD COLUMN balance NUMERIC(7, 2);
UPDATE source_ii_glasses SET balance_var = REPLACE(balance_var, '$', '');
UPDATE source_ii_glasses SET balance_var = REPLACE(balance_var, ',', '');
UPDATE source_ii_glasses SET balance = CAST(balance_var AS numeric);
ALTER TABLE source_ii_glasses DROP COLUMN balance_var;


-- Invoice Items - Other

ALTER TABLE source_ii_other RENAME COLUMN post_date TO post_date_source;
ALTER TABLE source_ii_other ADD COLUMN post_date DATE;
UPDATE source_ii_other SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE source_ii_other DROP COLUMN post_date_source;

ALTER TABLE source_ii_other RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE source_ii_other ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE source_ii_other SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE source_ii_other SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE source_ii_other SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE source_ii_other DROP COLUMN unit_price_var;

ALTER TABLE source_ii_other RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE source_ii_other ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE source_ii_other SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE source_ii_other SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE source_ii_other SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE source_ii_other DROP COLUMN extended_price_var;

ALTER TABLE source_ii_other RENAME COLUMN discounts TO discounts_var;
ALTER TABLE source_ii_other ADD COLUMN discounts NUMERIC(7, 2);
UPDATE source_ii_other SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE source_ii_other SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE source_ii_other SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE source_ii_other DROP COLUMN discounts_var;

ALTER TABLE source_ii_other RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE source_ii_other ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE source_ii_other SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE source_ii_other SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE source_ii_other SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE source_ii_other DROP COLUMN adjustments_var;

ALTER TABLE source_ii_other RENAME COLUMN balance TO balance_var;
ALTER TABLE source_ii_other ADD COLUMN balance NUMERIC(7, 2);
UPDATE source_ii_other SET balance_var = REPLACE(balance_var, '$', '');
UPDATE source_ii_other SET balance_var = REPLACE(balance_var, ',', '');
UPDATE source_ii_other SET balance = CAST(balance_var AS numeric);
ALTER TABLE source_ii_other DROP COLUMN balance_var;


-- Invoice Items - Other Products

ALTER TABLE source_ii_otherproducts RENAME COLUMN post_date TO post_date_source;
ALTER TABLE source_ii_otherproducts ADD COLUMN post_date DATE;
UPDATE source_ii_otherproducts SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE source_ii_otherproducts DROP COLUMN post_date_source;

ALTER TABLE source_ii_otherproducts RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE source_ii_otherproducts ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE source_ii_otherproducts SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE source_ii_otherproducts SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE source_ii_otherproducts SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE source_ii_otherproducts DROP COLUMN unit_price_var;

ALTER TABLE source_ii_otherproducts RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE source_ii_otherproducts ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE source_ii_otherproducts SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE source_ii_otherproducts SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE source_ii_otherproducts SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE source_ii_otherproducts DROP COLUMN extended_price_var;

ALTER TABLE source_ii_otherproducts RENAME COLUMN discounts TO discounts_var;
ALTER TABLE source_ii_otherproducts ADD COLUMN discounts NUMERIC(7, 2);
UPDATE source_ii_otherproducts SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE source_ii_otherproducts SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE source_ii_otherproducts SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE source_ii_otherproducts DROP COLUMN discounts_var;

ALTER TABLE source_ii_otherproducts RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE source_ii_otherproducts ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE source_ii_otherproducts SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE source_ii_otherproducts SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE source_ii_otherproducts SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE source_ii_otherproducts DROP COLUMN adjustments_var;

ALTER TABLE source_ii_otherproducts RENAME COLUMN balance TO balance_var;
ALTER TABLE source_ii_otherproducts ADD COLUMN balance NUMERIC(7, 2);
UPDATE source_ii_otherproducts SET balance_var = REPLACE(balance_var, '$', '');
UPDATE source_ii_otherproducts SET balance_var = REPLACE(balance_var, ',', '');
UPDATE source_ii_otherproducts SET balance = CAST(balance_var AS numeric);
ALTER TABLE source_ii_otherproducts DROP COLUMN balance_var;


-- Invoice Items - Services

ALTER TABLE source_ii_services RENAME COLUMN post_date TO post_date_source;
ALTER TABLE source_ii_services ADD COLUMN post_date DATE;
UPDATE source_ii_services SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE source_ii_services DROP COLUMN post_date_source;

ALTER TABLE source_ii_services RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE source_ii_services ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE source_ii_services SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE source_ii_services SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE source_ii_services SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE source_ii_services DROP COLUMN unit_price_var;

ALTER TABLE source_ii_services RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE source_ii_services ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE source_ii_services SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE source_ii_services SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE source_ii_services SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE source_ii_services DROP COLUMN extended_price_var;

ALTER TABLE source_ii_services RENAME COLUMN discounts TO discounts_var;
ALTER TABLE source_ii_services ADD COLUMN discounts NUMERIC(7, 2);
UPDATE source_ii_services SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE source_ii_services SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE source_ii_services SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE source_ii_services DROP COLUMN discounts_var;

ALTER TABLE source_ii_services RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE source_ii_services ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE source_ii_services SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE source_ii_services SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE source_ii_services SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE source_ii_services DROP COLUMN adjustments_var;

ALTER TABLE source_ii_services RENAME COLUMN balance TO balance_var;
ALTER TABLE source_ii_services ADD COLUMN balance NUMERIC(7, 2);
UPDATE source_ii_services SET balance_var = REPLACE(balance_var, '$', '');
UPDATE source_ii_services SET balance_var = REPLACE(balance_var, ',', '');
UPDATE source_ii_services SET balance = CAST(balance_var AS numeric);
ALTER TABLE source_ii_services DROP COLUMN balance_var;


--  source_invoices

DROP TABLE IF EXISTS batch_source_invoices;
CREATE TABLE batch_source_invoices (

    service_date VARCHAR,
    location VARCHAR,
    payor_type VARCHAR,
    insurance_type VARCHAR,
    insurance_name VARCHAR,	
    patient_id INTEGER,
    pt_dob VARCHAR,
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

ALTER TABLE source_invoices RENAME COLUMN service_date TO service_date_source;
ALTER TABLE source_invoices ADD COLUMN service_date DATE;
UPDATE source_invoices SET service_date = CAST(CONCAT(LEFT(service_date_source, 4), 
                                        SUBSTRING(service_date_source, 6, 2),
                                        RIGHT(service_date_source, 2))
                                                 AS DATE);
ALTER TABLE source_invoices DROP COLUMN service_date_source;

ALTER TABLE source_invoices RENAME COLUMN pt_dob TO pt_dob_source;
ALTER TABLE source_invoices ADD COLUMN pt_dob DATE;
UPDATE source_invoices SET pt_dob = CAST(CONCAT(LEFT(pt_dob_source, 4), 
                                        SUBSTRING(pt_dob_source, 6, 2),
                                        RIGHT(pt_dob_source, 2))
                                                 AS DATE);
ALTER TABLE source_invoices DROP COLUMN pt_dob_source;

ALTER TABLE source_invoices RENAME COLUMN subtotal TO subtotal_var;
ALTER TABLE source_invoices ADD COLUMN subtotal NUMERIC(7, 2);
UPDATE source_invoices SET subtotal_var = REPLACE(subtotal_var, '$', '');
UPDATE source_invoices SET subtotal_var = REPLACE(subtotal_var, ',', '');
UPDATE source_invoices SET subtotal = CAST(subtotal_var AS numeric);
ALTER TABLE source_invoices DROP COLUMN subtotal_var;

ALTER TABLE source_invoices RENAME COLUMN discounts TO discounts_var;
ALTER TABLE source_invoices ADD COLUMN discounts NUMERIC(7, 2);
UPDATE source_invoices SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE source_invoices SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE source_invoices SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE source_invoices DROP COLUMN discounts_var;

ALTER TABLE source_invoices RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE source_invoices ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE source_invoices SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE source_invoices SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE source_invoices SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE source_invoices DROP COLUMN adjustments_var;

ALTER TABLE source_invoices RENAME COLUMN total TO total_var;
ALTER TABLE source_invoices ADD COLUMN total NUMERIC(7, 2);
UPDATE source_invoices SET total_var = REPLACE(total_var, '$', '');
UPDATE source_invoices SET total_var = REPLACE(total_var, ',', '');
UPDATE source_invoices SET total = CAST(total_var AS numeric);
ALTER TABLE source_invoices DROP COLUMN total_var;

ALTER TABLE source_invoices RENAME COLUMN paid_amount TO paid_amount_var;
ALTER TABLE source_invoices ADD COLUMN paid_amount NUMERIC(7, 2);
UPDATE source_invoices SET paid_amount_var = REPLACE(paid_amount_var, '$', '');
UPDATE source_invoices SET paid_amount_var = REPLACE(paid_amount_var, ',', '');
UPDATE source_invoices SET paid_amount = CAST(paid_amount_var AS numeric);
ALTER TABLE source_invoices DROP COLUMN paid_amount_var;

ALTER TABLE source_invoices RENAME COLUMN balance TO balance_var;
ALTER TABLE source_invoices ADD COLUMN balance NUMERIC(7, 2);
UPDATE source_invoices SET balance_var = REPLACE(balance_var, '$', '');
UPDATE source_invoices SET balance_var = REPLACE(balance_var, ',', '');
UPDATE source_invoices SET balance = CAST(balance_var AS numeric);
ALTER TABLE source_invoices DROP COLUMN balance_var;



--  Weekly Inventory

ALTER TABLE source_weekly_inventory RENAME COLUMN eye TO eye_var;
ALTER TABLE source_source_weekly_inventory ADD COLUMN eye SMALLINT;
UPDATE source_weekly_inventory SET eye = ROUND(eye_var);
ALTER TABLE source_weekly_inventory DROP COLUMN eye_var;

ALTER TABLE source_weekly_inventory RENAME COLUMN bridge TO bridge_var;
ALTER TABLE source_weekly_inventory ADD COLUMN bridge SMALLINT;
UPDATE source_weekly_inventory SET bridge = ROUND(bridge_var);
ALTER TABLE source_weekly_inventory DROP COLUMN bridge_var;

ALTER TABLE source_weekly_inventory RENAME COLUMN temple TO temple_var;
ALTER TABLE source_weekly_inventory ADD COLUMN temple SMALLINT;
UPDATE source_weekly_inventory SET temple = ROUND(temple_var);
ALTER TABLE source_weekly_inventory DROP COLUMN temple_var;

ALTER TABLE source_weekly_inventory RENAME COLUMN post_date TO post_date_source;
ALTER TABLE source_weekly_inventory ADD COLUMN post_date DATE;
UPDATE source_weekly_inventory SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE source_weekly_inventory DROP COLUMN post_date_source;

ALTER TABLE source_weekly_inventory RENAME COLUMN retail TO retail_var;
ALTER TABLE source_weekly_inventory ADD COLUMN retail NUMERIC(7, 2);
UPDATE source_weekly_inventory SET retail_var = REPLACE(retail_var, '$', '');
UPDATE source_weekly_inventory SET retail_var = REPLACE(retail_var, ',', '');
UPDATE source_weekly_inventory SET retail = CAST(retail_var AS numeric);
ALTER TABLE source_weekly_inventory DROP COLUMN retail_var;

ALTER TABLE source_weekly_inventory RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE source_weekly_inventory ADD COLUMN wholesale NUMERIC(7, 2);
UPDATE source_weekly_inventory SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE source_weekly_inventory SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE source_weekly_inventory SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE source_weekly_inventory DROP COLUMN wholesale_var;

ALTER TABLE source_weekly_inventory DROP COLUMN collection;
ALTER TABLE source_weekly_inventory DROP COLUMN description;
ALTER TABLE source_weekly_inventory DROP COLUMN upc;
ALTER TABLE source_weekly_inventory DROP COLUMN sku;
ALTER TABLE source_weekly_inventory DROP COLUMN blank_col;
