
/*
-----------------------------------------------------------------------------------------------------------------------
    1.  CONVERT BATCH
            
        Convert the data to remove all references to its source.

    Create the tables
    Create function for loading data
    Load the data
    Create the new invoice, patient, and inventory IDs
    Convert Source Data
    Recreate employee, patient, & provider tables using converted data
    Save point for converted batch
-----------------------------------------------------------------------------------------------------------------------
*/
	
    
-- --------------------------------------------------------------------------------------------------------------------
--  Load from previous save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS frame_inventory;

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS providers;

DROP TABLE IF EXISTS batch_frame_sales;
DROP TABLE IF EXISTS batch_ii_adhoc;
DROP TABLE IF EXISTS batch_ii_contacts;
DROP TABLE IF EXISTS batch_ii_glasses;
DROP TABLE IF EXISTS batch_ii_other;
DROP TABLE IF EXISTS batch_ii_otherproducts;
DROP TABLE IF EXISTS batch_ii_services;
DROP TABLE IF EXISTS batch_invoices;
DROP TABLE IF EXISTS batch_weekly_inventory;


CREATE TABLE contacts_inventory AS TABLE save0_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save0_frame_inventory;

CREATE TABLE employees AS TABLE save0_employees;
CREATE TABLE patients AS TABLE save0_patients;
CREATE TABLE providers AS TABLE save0_providers;

CREATE TABLE batch_frame_sales AS TABLE save0_batch_frame_sales;
CREATE TABLE batch_ii_adhoc AS TABLE save0_batch_ii_adhoc;
CREATE TABLE batch_ii_contacts AS TABLE save0_batch_ii_contacts;
CREATE TABLE batch_ii_glasses AS TABLE save0_batch_ii_glasses;
CREATE TABLE batch_ii_other AS TABLE save0_batch_ii_other;
CREATE TABLE batch_ii_otherproducts AS TABLE save0_batch_ii_otherproducts;
CREATE TABLE batch_ii_services AS TABLE save0_batch_ii_services;
CREATE TABLE batch_invoices AS TABLE save0_batch_invoices;
CREATE TABLE batch_weekly_inventory AS TABLE save0_batch_weekly_inventory;

    
-- --------------------------------------------------------------------------------------------------------------------
--   Create the tables
-- --------------------------------------------------------------------------------------------------------------------

-- STATIC CONVERSION TABLES

--      These conversion tables have been manually created and are loaded from CSV data.
--      They will be entirely refreshed/replaced at every batch.

DROP TABLE IF EXISTS conversion_contactsmanufacturers;
CREATE TABLE conversion_contactsmanufacturers (

    manufacturer_og VARCHAR,
    manufacturer_new VARCHAR
);

DROP TABLE IF EXISTS conversion_contactsmodels;
CREATE TABLE conversion_contactsmodels (

    model_og VARCHAR,
    model_new VARCHAR,
    pack_size SMALLINT
);
		
DROP TABLE IF EXISTS conversion_framebrands;
CREATE TABLE conversion_framebrands (

    brandname_og VARCHAR,
    brandname_new VARCHAR,
    category CHAR(1)
);

DROP TABLE IF EXISTS conversion_framemanufacturers;
CREATE TABLE conversion_framemanufacturers (

    manufacturer_og VARCHAR,
    manufacturer_new VARCHAR,
    brand VARCHAR
);
		
DROP TABLE IF EXISTS conversion_employees;
CREATE TABLE conversion_employees (

    employee_name VARCHAR,
    alt_name VARCHAR,
    employee_id_og INTEGER,
    employee_id_new INTEGER,
    patient_id_og INTEGER,
    provider_id_og INTEGER,
    provider_id_new INTEGER
);
				
DROP TABLE IF EXISTS conversion_insuranceproviders;
CREATE TABLE conversion_insuranceproviders (

    insuranceprovider_og VARCHAR,
    insuranceprovider_new VARCHAR
);

DROP TABLE IF EXISTS conversion_locations;
CREATE TABLE conversion_locations (

    location_og VARCHAR,
    location_new VARCHAR
);
		
DROP TABLE IF EXISTS conversion_othermodels;
CREATE TABLE conversion_othermodels (

    model_og VARCHAR,
    model_new VARCHAR
);
		

--  DYNAMIC CONVERSION TABLES
--      These conversion tables are filled dynamically based on the information within each batch.
--      They are NOT refreshed or replaced for each batch.

CREATE TABLE IF NOT EXISTS conversion_inventory (

    inventory_id_og INTEGER PRIMARY KEY,
    inventory_id_new INTEGER UNIQUE
);
		
CREATE TABLE IF NOT EXISTS conversion_invoices (

    invoice_id_og INTEGER PRIMARY KEY,
    invoice_id_new INTEGER UNIQUE
);

CREATE TABLE IF NOT EXISTS conversion_invoiceitems (

    invoiceitem_id_og INTEGER PRIMARY KEY,
    invoiceitem_id_new INTEGER UNIQUE
);
		
CREATE TABLE IF NOT EXISTS conversion_patients (

    patient_id_og INTEGER PRIMARY KEY,
    patient_id_new INTEGER UNIQUE
);
		
        
-- --------------------------------------------------------------------------------------------------------------------
--   Load the conversion data
-- --------------------------------------------------------------------------------------------------------------------


CREATE OR REPLACE FUNCTION load_conversion_file (file_name VARCHAR, table_name VARCHAR)
    
    RETURNS TABLE ( 
	    row_count BIGINT
    )
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        s TEXT;

    BEGIN



        s :=  format('TRUNCATE %1$I', table_name);

        RAISE INFO '%', s;
        EXECUTE s;

        s :=  format('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\Conversions\' || file_name || '.csv'' DELIMITER '','' CSV HEADER', 
                    table_name);

        RAISE INFO '%', s;
        EXECUTE s;

        RETURN QUERY EXECUTE format('SELECT COUNT(*) FROM %1$I;', table_name);

    END;

$$;


SELECT * FROM load_conversion_file (file_name => 'Conversion - Contacts-Manufacturers', 
                                        table_name => 'conversion_contactsmanufacturers');
                                        
SELECT * FROM load_conversion_file (file_name => 'Conversion - Contacts-Models', 
                                        table_name => 'conversion_contactsmodels');
                                        
SELECT * FROM load_conversion_file (file_name => 'Conversion - Frame-Brands', 
                                        table_name => 'conversion_framebrands');
                                        
SELECT * FROM load_conversion_file (file_name => 'Conversion - Frame-Manufacturers', 
                                        table_name => 'conversion_framemanufacturers');
                                        
SELECT * FROM load_conversion_file (file_name => 'Conversion - Employees', 
                                        table_name => 'conversion_employees');
                                        
SELECT * FROM load_conversion_file (file_name => 'Conversion - Insurance-Providers', 
                                        table_name => 'conversion_insuranceproviders');
                                        
SELECT * FROM load_conversion_file (file_name => 'Conversion - Locations', 
                                        table_name => 'conversion_locations');

SELECT * FROM load_conversion_file (file_name => 'Conversion - Other-Models', 
                                        table_name => 'conversion_othermodels');


-- --------------------------------------------------------------------------------------------------------------------
--  Create the new invoice, patient, and inventory IDs
-- --------------------------------------------------------------------------------------------------------------------

/*
-- Fully reset the dynamic conversion tables

DROP SEQUENCE IF EXISTS inventory_id_seq;
DROP SEQUENCE IF EXISTS invoice_id_seq;
DROP SEQUENCE IF EXISTS invoiceitem_id_seq;
DROP SEQUENCE IF EXISTS patient_id_seq;

DROP TABLE IF EXISTS conversion_inventory;
DROP TABLE IF EXISTS conversion_invoices;
DROP TABLE IF EXISTS conversion_invoiceitems;
DROP TABLE IF EXISTS conversion_patients;
*/

CREATE SEQUENCE IF NOT EXISTS invoice_id_seq
START 2937147
INCREMENT BY 11;

INSERT INTO conversion_invoices (invoice_id_og)
SELECT DISTINCT invoice_id FROM batch_invoices
WHERE invoice_id NOT IN (SELECT invoice_id_og FROM conversion_invoices);

UPDATE conversion_invoices
SET invoice_id_new = nextval('invoice_id_seq')
WHERE invoice_id_new IS NULL;

		
CREATE SEQUENCE IF NOT EXISTS patient_id_seq
START 293624
INCREMENT BY 7;

INSERT INTO conversion_patients (patient_id_og)
SELECT DISTINCT patient_id FROM batch_invoices
WHERE patient_id IS NOT NULL
    AND patient_id NOT IN (SELECT patient_id_og FROM conversion_patients);

UPDATE conversion_patients
SET patient_id_new = nextval('patient_id_seq')
WHERE patient_id_new IS NULL;


CREATE SEQUENCE IF NOT EXISTS inventory_id_seq
START 13741
INCREMENT BY 13;

INSERT INTO conversion_inventory (inventory_id_og)
SELECT DISTINCT inventory_id FROM contacts_inventory
WHERE inventory_id NOT IN (SELECT inventory_id_og FROM conversion_inventory);

INSERT INTO conversion_inventory (inventory_id_og)
SELECT DISTINCT inventory_id FROM frame_inventory
WHERE inventory_id NOT IN (SELECT inventory_id_og FROM conversion_inventory);

UPDATE conversion_inventory
SET inventory_id_new = nextval('inventory_id_seq')
WHERE inventory_id_new IS NULL;


CREATE SEQUENCE IF NOT EXISTS invoiceitem_id_seq
START 1028393
INCREMENT BY 5;

INSERT INTO conversion_invoiceitems (invoiceitem_id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_adhoc
WHERE invoiceitem_id NOT IN (SELECT invoiceitem_id_og FROM conversion_invoiceitems);

INSERT INTO conversion_invoiceitems (invoiceitem_id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_contacts
WHERE invoiceitem_id NOT IN (SELECT invoiceitem_id_og FROM conversion_invoiceitems);

INSERT INTO conversion_invoiceitems (invoiceitem_id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_glasses
WHERE invoiceitem_id NOT IN (SELECT invoiceitem_id_og FROM conversion_invoiceitems);

INSERT INTO conversion_invoiceitems (invoiceitem_id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_other
WHERE invoiceitem_id NOT IN (SELECT invoiceitem_id_og FROM conversion_invoiceitems);

INSERT INTO conversion_invoiceitems (invoiceitem_id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_otherproducts
WHERE invoiceitem_id NOT IN (SELECT invoiceitem_id_og FROM conversion_invoiceitems);

INSERT INTO conversion_invoiceitems (invoiceitem_id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_services
WHERE invoiceitem_id NOT IN (SELECT invoiceitem_id_og FROM conversion_invoiceitems);

UPDATE conversion_invoiceitems
SET invoiceitem_id_new = nextval('invoiceitem_id_seq')
WHERE invoiceitem_id_new IS NULL;


--      Update the Employees & Providers tables with the new patient conversions

ALTER TABLE conversion_employees ADD COLUMN IF NOT EXISTS patient_id_new INTEGER;

INSERT INTO conversion_patients (patient_id_og)
SELECT DISTINCT conversion_employees.patient_id_og FROM conversion_employees
WHERE conversion_employees.patient_id_og NOT IN (SELECT patient_id_og FROM conversion_patients);

UPDATE conversion_patients
SET patient_id_new = nextval('patient_id_seq')
WHERE patient_id_new IS NULL;

UPDATE conversion_employees
SET patient_id_new = conversion_patients.patient_id_new
FROM conversion_patients
WHERE conversion_employees.patient_id_og = conversion_patients.patient_id_og;


-- Leave the senquences in case we need to add more rows to the source data.


-- --------------------------------------------------------------------------------------------------------------------
--   Standardize manufacturer, brand, model, and service names, and descriptions
-- --------------------------------------------------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION standardize_string (table_name VARCHAR, column_name VARCHAR)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        s TEXT;

    BEGIN

            -- remove all non-alphanumeric characters, but keep spaces

        EXECUTE format('UPDATE %1$I SET %2$I = REGEXP_REPLACE(%2$I, ''[^a-zA-Z0-9 ]+'', '''', ''g'');', 
                    table_name,
                    column_name);
                    
            -- convert to lower case

        EXECUTE format('UPDATE %1$I SET %2$I = LOWER(%2$I);', 
                    table_name,
                    column_name);

            -- trim extra spaces off front and end

        EXECUTE format('UPDATE %1$I SET %2$I = TRIM(%2$I);', 
                    table_name,
                    column_name);


        s := 'standardize_string() :: table_name: ' || table_name || '   column_name: ' || column_name;

        RAISE INFO '%', s;

        RETURN s;

    END;

$$;

SELECT * FROM standardize_string (table_name => 'contacts_inventory', column_name => 'model');
SELECT * FROM standardize_string (table_name => 'frame_inventory', column_name => 'model');
SELECT * FROM standardize_string (table_name => 'batch_frame_sales', column_name => 'model');
SELECT * FROM standardize_string (table_name => 'batch_ii_contacts', column_name => 'model');
SELECT * FROM standardize_string (table_name => 'batch_ii_glasses', column_name => 'model');
SELECT * FROM standardize_string (table_name => 'batch_ii_otherproducts', column_name => 'model');

SELECT * FROM standardize_string (table_name => 'frame_inventory', column_name => 'manufacturer');
SELECT * FROM standardize_string (table_name => 'batch_frame_sales', column_name => 'manufacturer');
SELECT * FROM standardize_string (table_name => 'batch_ii_contacts', column_name => 'manufacturer');
SELECT * FROM standardize_string (table_name => 'batch_ii_glasses', column_name => 'manufacturer');
SELECT * FROM standardize_string (table_name => 'batch_ii_otherproducts', column_name => 'manufacturer');

SELECT * FROM standardize_string (table_name => 'frame_inventory', column_name => 'brand');
SELECT * FROM standardize_string (table_name => 'batch_ii_contacts', column_name => 'brand');
SELECT * FROM standardize_string (table_name => 'batch_ii_glasses', column_name => 'brand');
SELECT * FROM standardize_string (table_name => 'batch_ii_otherproducts', column_name => 'brand');

SELECT * FROM standardize_string (table_name => 'batch_ii_adhoc', column_name => 'description');
SELECT * FROM standardize_string (table_name => 'batch_ii_other', column_name => 'description');
SELECT * FROM standardize_string (table_name => 'batch_ii_services', column_name => 'description');


SELECT * FROM standardize_string (table_name => 'conversion_contactsmanufacturers', column_name => 'manufacturer_og');
SELECT * FROM standardize_string (table_name => 'conversion_contactsmanufacturers', column_name => 'manufacturer_new');

SELECT * FROM standardize_string (table_name => 'conversion_contactsmodels', column_name => 'model_og');
SELECT * FROM standardize_string (table_name => 'conversion_contactsmodels', column_name => 'model_new');

SELECT * FROM standardize_string (table_name => 'conversion_framebrands', column_name => 'brandname_og');
SELECT * FROM standardize_string (table_name => 'conversion_framebrands', column_name => 'brandname_new');

SELECT * FROM standardize_string (table_name => 'conversion_framemanufacturers', column_name => 'manufacturer_og');
SELECT * FROM standardize_string (table_name => 'conversion_framemanufacturers', column_name => 'manufacturer_new');

SELECT * FROM standardize_string (table_name => 'conversion_insuranceproviders', column_name => 'insuranceprovider_og');
SELECT * FROM standardize_string (table_name => 'conversion_insuranceproviders', column_name => 'insuranceprovider_new');

SELECT * FROM standardize_string (table_name => 'conversion_othermodels', column_name => 'model_og');
SELECT * FROM standardize_string (table_name => 'conversion_othermodels', column_name => 'model_new');


-- --------------------------------------------------------------------------------------------------------------------
--   Convert Source Data
-- --------------------------------------------------------------------------------------------------------------------
	
    
--   Contacts Inventory
-- ---------------------------

    -- Convert Inventory ID

    -- This information was already filled in / converted in the previous step as there was 
    --      no original inventory ID to convert for contacts.


--   Frame Inventory
-- ---------------------------
	
    -- Convert Location

ALTER TABLE frame_inventory RENAME COLUMN location TO location_old;
ALTER TABLE frame_inventory ADD COLUMN location VARCHAR;

UPDATE frame_inventory
SET location = c.location_new
FROM conversion_locations c
WHERE location_old = c.location_og;

ALTER TABLE frame_inventory DROP COLUMN location_old;

    -- Convert Frame Brand

ALTER TABLE frame_inventory RENAME COLUMN brand TO brand_old;
ALTER TABLE frame_inventory ADD COLUMN brand VARCHAR;

UPDATE frame_inventory
SET brand = c.brandname_new
FROM conversion_framebrands c
WHERE brand_old = c.brandname_og;

ALTER TABLE frame_inventory DROP COLUMN brand_old;

    -- Convert Frame Manufacturer

ALTER TABLE frame_inventory RENAME COLUMN manufacturer TO manufacturer_old;
ALTER TABLE frame_inventory ADD COLUMN manufacturer VARCHAR;

UPDATE frame_inventory
SET manufacturer = c.manufacturer_new
FROM conversion_framemanufacturers c
WHERE manufacturer_old = c.manufacturer_og;

ALTER TABLE frame_inventory DROP COLUMN manufacturer_old;

    -- Convert Inventory ID

ALTER TABLE frame_inventory RENAME COLUMN inventory_id TO id_old;
ALTER TABLE frame_inventory ADD COLUMN inventory_id INTEGER;

UPDATE frame_inventory
SET inventory_id = c.inventory_id_new
FROM conversion_inventory c
WHERE id_old = c.inventory_id_og;

ALTER TABLE frame_inventory DROP COLUMN id_old;


--   Frame Sales
-- ---------------------------
	
    -- Convert Location

ALTER TABLE batch_frame_sales RENAME COLUMN location TO location_old;
ALTER TABLE batch_frame_sales ADD COLUMN location VARCHAR;

UPDATE batch_frame_sales
SET location = c.location_new
FROM conversion_locations c
WHERE location_old = c.location_og;

ALTER TABLE batch_frame_sales DROP COLUMN location_old;

--      Drop all data already contained in frame_inventory

ALTER TABLE batch_frame_sales DROP COLUMN manufacturer;
ALTER TABLE batch_frame_sales DROP COLUMN retail;
ALTER TABLE batch_frame_sales DROP COLUMN wholesale;
ALTER TABLE batch_frame_sales DROP COLUMN model;
ALTER TABLE batch_frame_sales DROP COLUMN color;
ALTER TABLE batch_frame_sales DROP COLUMN color_code;
ALTER TABLE batch_frame_sales DROP COLUMN eye;
ALTER TABLE batch_frame_sales DROP COLUMN bridge;
ALTER TABLE batch_frame_sales DROP COLUMN temple;

ALTER TABLE batch_frame_sales RENAME COLUMN post_date TO start_date;
ALTER TABLE batch_frame_sales ADD COLUMN end_date DATE;

UPDATE batch_frame_sales
SET end_date = start_date + 6;


--   Invoices
-- ---------------------------
	
    -- Convert Insurance provider name

ALTER TABLE batch_invoices RENAME COLUMN insurance_name TO insurance_name_old;
ALTER TABLE batch_invoices ADD COLUMN insurance_name VARCHAR;

UPDATE batch_invoices
SET insurance_name = c.insuranceprovider_new
FROM conversion_insuranceproviders c
WHERE insurance_name_old = c.insuranceprovider_og;

ALTER TABLE batch_invoices DROP COLUMN insurance_name_old;

    -- Convert Location name

ALTER TABLE batch_invoices RENAME COLUMN location TO location_old;
ALTER TABLE batch_invoices ADD COLUMN location VARCHAR;

UPDATE batch_invoices
SET location = c.location_new
FROM conversion_locations c
WHERE location_old = c.location_og;

ALTER TABLE batch_invoices DROP COLUMN location_old;

    -- Convert Invoice ID

ALTER TABLE batch_invoices RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_invoices ADD COLUMN invoice_id BIGINT;

UPDATE batch_invoices
SET invoice_id = c.invoice_id_new
FROM conversion_invoices c
WHERE invoice_id_old = c.invoice_id_og;

ALTER TABLE batch_invoices DROP COLUMN invoice_id_old;

    -- Convert Patient ID

ALTER TABLE batch_invoices RENAME COLUMN patient_id TO patient_id_old;
ALTER TABLE batch_invoices ADD COLUMN patient_id BIGINT;

UPDATE batch_invoices
SET patient_id = c.patient_id_new
FROM conversion_patients c
WHERE patient_id_old = c.patient_id_og;

ALTER TABLE batch_invoices DROP COLUMN patient_id_old;

    -- Convert Provider ID

ALTER TABLE batch_invoices RENAME COLUMN provider_id TO provider_id_old;
ALTER TABLE batch_invoices ADD COLUMN provider_id INTEGER;

UPDATE batch_invoices
SET provider_id = c.provider_id_new
FROM conversion_employees c
WHERE provider_id_old = c.provider_id_og;

ALTER TABLE batch_invoices DROP COLUMN provider_id_old;


--   Invoice Items - Adhoc
-- ---------------------------
	
    -- Convert Invoice Item ID

ALTER TABLE batch_ii_adhoc RENAME COLUMN invoiceitem_id TO ii_id_old;
ALTER TABLE batch_ii_adhoc ADD COLUMN ii_id BIGINT;

UPDATE batch_ii_adhoc
SET ii_id = c.invoiceitem_id_new
FROM conversion_invoiceitems c
WHERE ii_id_old = c.invoiceitem_id_og;

ALTER TABLE batch_ii_adhoc DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_adhoc RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_adhoc ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_adhoc
SET invoice_id = c.invoice_id_new
FROM conversion_invoices c
WHERE invoice_id_old = c.invoice_id_og;

ALTER TABLE batch_ii_adhoc DROP COLUMN invoice_id_old;

    -- Convert Employee ID

ALTER TABLE batch_ii_adhoc RENAME COLUMN employee_id TO employee_id_old;
ALTER TABLE batch_ii_adhoc ADD COLUMN employee_id INTEGER;

UPDATE batch_ii_adhoc
SET employee_id = c.employee_id_new
FROM conversion_employees c
WHERE employee_id_old = c.employee_id_og;

ALTER TABLE batch_ii_adhoc DROP COLUMN employee_id_old;


--   Invoice Items - Contacts
-- ---------------------------
	
    -- Convert Invoice Item ID

ALTER TABLE batch_ii_contacts RENAME COLUMN invoiceitem_id TO ii_id_old;
ALTER TABLE batch_ii_contacts ADD COLUMN ii_id BIGINT;

UPDATE batch_ii_contacts
SET ii_id = c.invoiceitem_id_new
FROM conversion_invoiceitems c
WHERE ii_id_old = c.invoiceitem_id_og;

ALTER TABLE batch_ii_contacts DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_contacts RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_contacts ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_contacts
SET invoice_id = c.invoice_id_new
FROM conversion_invoices c
WHERE invoice_id_old = c.invoice_id_og;

ALTER TABLE batch_ii_contacts DROP COLUMN invoice_id_old;

    -- Convert Employee ID

ALTER TABLE batch_ii_contacts RENAME COLUMN employee_id TO employee_id_old;
ALTER TABLE batch_ii_contacts ADD COLUMN employee_id INTEGER;

UPDATE batch_ii_contacts
SET employee_id = c.employee_id_new
FROM conversion_employees c
WHERE employee_id_old = c.employee_id_og;

ALTER TABLE batch_ii_contacts DROP COLUMN employee_id_old;

    -- Convert Product Location name

ALTER TABLE batch_ii_contacts RENAME COLUMN product_location TO product_location_old;
ALTER TABLE batch_ii_contacts ADD COLUMN product_location VARCHAR;

UPDATE batch_ii_contacts
SET product_location = c.location_new
FROM conversion_locations c
WHERE product_location_old = c.location_og;

ALTER TABLE batch_ii_contacts DROP COLUMN product_location_old;

    -- Convert Manufacturer name

ALTER TABLE batch_ii_contacts RENAME COLUMN manufacturer TO manufacturer_old;
ALTER TABLE batch_ii_contacts ADD COLUMN manufacturer VARCHAR;

UPDATE batch_ii_contacts
SET manufacturer = manufacturer_old;

UPDATE batch_ii_contacts
SET manufacturer = c.manufacturer_new
FROM conversion_contactsmanufacturers c
WHERE manufacturer_old = c.manufacturer_og;

ALTER TABLE batch_ii_contacts DROP COLUMN manufacturer_old;

    -- Convert Model

        -- split model into name & pack size separately

ALTER TABLE batch_ii_contacts RENAME COLUMN model TO model_old;
ALTER TABLE batch_ii_contacts ADD COLUMN model VARCHAR;
ALTER TABLE batch_ii_contacts ADD COLUMN pack_size VARCHAR;

UPDATE batch_ii_contacts
SET model = c.model_new,
    pack_size = c.pack_size
FROM conversion_contactsmodels c
WHERE model_old = c.model_og;

ALTER TABLE batch_ii_contacts DROP COLUMN model_old;


--   Invoice Items - Glasses
-- ---------------------------
	
    -- Convert Invoice Item ID

ALTER TABLE batch_ii_glasses RENAME COLUMN invoiceitem_id TO ii_id_old;
ALTER TABLE batch_ii_glasses ADD COLUMN ii_id BIGINT;

UPDATE batch_ii_glasses
SET ii_id = c.invoiceitem_id_new
FROM conversion_invoiceitems c
WHERE ii_id_old = c.invoiceitem_id_og;

ALTER TABLE batch_ii_glasses DROP COLUMN ii_id_old;

    -- Convert Product Location

ALTER TABLE batch_ii_glasses RENAME COLUMN product_location TO location_old;
ALTER TABLE batch_ii_glasses ADD COLUMN product_location VARCHAR;

UPDATE batch_ii_glasses
SET product_location = c.location_new
FROM conversion_locations c
WHERE location_old = c.location_og;

ALTER TABLE batch_ii_glasses DROP COLUMN location_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_glasses RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_glasses ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_glasses
SET invoice_id = c.invoice_id_new
FROM conversion_invoices c
WHERE invoice_id_old = c.invoice_id_og;

ALTER TABLE batch_ii_glasses DROP COLUMN invoice_id_old;

    -- Convert Employee ID

ALTER TABLE batch_ii_glasses RENAME COLUMN employee_id TO employee_id_old;
ALTER TABLE batch_ii_glasses ADD COLUMN employee_id INTEGER;

UPDATE batch_ii_glasses
SET employee_id = c.employee_id_new
FROM conversion_employees c
WHERE employee_id_old = c.employee_id_og;

ALTER TABLE batch_ii_glasses DROP COLUMN employee_id_old;

    -- Convert Manufacturer name

ALTER TABLE batch_ii_glasses RENAME COLUMN manufacturer TO manufacturer_old;
ALTER TABLE batch_ii_glasses ADD COLUMN manufacturer VARCHAR;

UPDATE batch_ii_glasses
SET manufacturer = manufacturer_old;

UPDATE batch_ii_glasses
SET manufacturer = c.manufacturer_new
FROM conversion_framemanufacturers c
WHERE manufacturer_old = c.manufacturer_og;

ALTER TABLE batch_ii_glasses DROP COLUMN manufacturer_old;

    -- Convert Brand name

ALTER TABLE batch_ii_glasses RENAME COLUMN brand TO brand_old;
ALTER TABLE batch_ii_glasses ADD COLUMN brand VARCHAR;

UPDATE batch_ii_glasses
SET brand = c.brandname_new
FROM conversion_framebrands c
WHERE brand_old = c.brandname_og;

ALTER TABLE batch_ii_glasses DROP COLUMN brand_old;


--   Invoice Items - Other
-- ---------------------------
	
    -- Convert Invoice Item ID

ALTER TABLE batch_ii_other RENAME COLUMN invoiceitem_id TO ii_id_old;
ALTER TABLE batch_ii_other ADD COLUMN ii_id BIGINT;

UPDATE batch_ii_other
SET ii_id = c.invoiceitem_id_new
FROM conversion_invoiceitems c
WHERE ii_id_old = c.invoiceitem_id_og;

ALTER TABLE batch_ii_other DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_other RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_other ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_other
SET invoice_id = c.invoice_id_new
FROM conversion_invoices c
WHERE invoice_id_old = c.invoice_id_og;

ALTER TABLE batch_ii_other DROP COLUMN invoice_id_old;

    -- Convert Employee ID

ALTER TABLE batch_ii_other RENAME COLUMN employee_id TO employee_id_old;
ALTER TABLE batch_ii_other ADD COLUMN employee_id INTEGER;

UPDATE batch_ii_other
SET employee_id = c.employee_id_new
FROM conversion_employees c
WHERE employee_id_old = c.employee_id_og;

ALTER TABLE batch_ii_other DROP COLUMN employee_id_old;


--   Invoice Items - Other Products
-- ---------------------------
	
    -- Convert Invoice Item ID

ALTER TABLE batch_ii_otherproducts RENAME COLUMN invoiceitem_id TO ii_id_old;
ALTER TABLE batch_ii_otherproducts ADD COLUMN ii_id BIGINT;

UPDATE batch_ii_otherproducts
SET ii_id = c.invoiceitem_id_new
FROM conversion_invoiceitems c
WHERE ii_id_old = c.invoiceitem_id_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_otherproducts RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_otherproducts ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_otherproducts
SET invoice_id = c.invoice_id_new
FROM conversion_invoices c
WHERE invoice_id_old = c.invoice_id_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN invoice_id_old;

    -- Convert Employee ID

ALTER TABLE batch_ii_otherproducts RENAME COLUMN employee_id TO employee_id_old;
ALTER TABLE batch_ii_otherproducts ADD COLUMN employee_id INTEGER;

UPDATE batch_ii_otherproducts
SET employee_id = c.employee_id_new
FROM conversion_employees c
WHERE employee_id_old = c.employee_id_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN employee_id_old;

    -- Convert Product Location name

ALTER TABLE batch_ii_otherproducts RENAME COLUMN product_location TO product_location_old;
ALTER TABLE batch_ii_otherproducts ADD COLUMN product_location VARCHAR;

UPDATE batch_ii_otherproducts
SET product_location = c.location_new
FROM conversion_locations c
WHERE product_location_old = c.location_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN product_location_old;


        -- even though these arent necessarily contacts or glasses, 
        --      we still want to convert if there's a name match.

    -- Convert Manufacturer name

ALTER TABLE batch_ii_otherproducts RENAME COLUMN manufacturer TO manufacturer_old;
ALTER TABLE batch_ii_otherproducts ADD COLUMN manufacturer VARCHAR;

UPDATE batch_ii_otherproducts
SET manufacturer = manufacturer_old;

UPDATE batch_ii_otherproducts
SET manufacturer = c.manufacturer_new
FROM conversion_contactsmanufacturers c
WHERE manufacturer_old = c.manufacturer_og;

UPDATE batch_ii_otherproducts
SET manufacturer = c.manufacturer_new
FROM conversion_framemanufacturers c
WHERE manufacturer_old = c.manufacturer_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN manufacturer_old;

    -- Convert Model

ALTER TABLE batch_ii_otherproducts RENAME COLUMN model TO model_old;
ALTER TABLE batch_ii_otherproducts ADD COLUMN model VARCHAR;

UPDATE batch_ii_otherproducts
SET model = c.model_new
FROM conversion_othermodels c
WHERE model_old = c.model_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN model_old;


--   Invoice Items - Services
-- ---------------------------
	
    -- Convert Invoice Item ID

ALTER TABLE batch_ii_services RENAME COLUMN invoiceitem_id TO ii_id_old;
ALTER TABLE batch_ii_services ADD COLUMN ii_id BIGINT;

UPDATE batch_ii_services
SET ii_id = c.invoiceitem_id_new
FROM conversion_invoiceitems c
WHERE ii_id_old = c.invoiceitem_id_og;

ALTER TABLE batch_ii_services DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_services RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_services ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_services
SET invoice_id = c.invoice_id_new
FROM conversion_invoices c
WHERE invoice_id_old = c.invoice_id_og;

ALTER TABLE batch_ii_services DROP COLUMN invoice_id_old;

    -- Convert Employee ID

ALTER TABLE batch_ii_services RENAME COLUMN employee_id TO employee_id_old;
ALTER TABLE batch_ii_services ADD COLUMN employee_id INTEGER;

UPDATE batch_ii_services
SET employee_id = c.employee_id_new
FROM conversion_employees c
WHERE employee_id_old = c.employee_id_og;

ALTER TABLE batch_ii_services DROP COLUMN employee_id_old;


--   Weekly Inventory
-- ---------------------------
	
    -- Convert Inventory ID

ALTER TABLE batch_weekly_inventory RENAME COLUMN inventory_id TO id_old;
ALTER TABLE batch_weekly_inventory ADD COLUMN inventory_id INTEGER;

UPDATE batch_weekly_inventory
SET inventory_id = c.inventory_id_new
FROM conversion_inventory c
WHERE id_old = c.inventory_id_og;

ALTER TABLE batch_weekly_inventory DROP COLUMN id_old;

    -- Convert Location

ALTER TABLE batch_weekly_inventory RENAME COLUMN location TO location_old;
ALTER TABLE batch_weekly_inventory ADD COLUMN location VARCHAR;

UPDATE batch_weekly_inventory
SET location = c.location_new
FROM conversion_locations c
WHERE location_old = c.location_og;

ALTER TABLE batch_weekly_inventory DROP COLUMN location_old;


-- Drop all data already contained in frame_inventory

ALTER TABLE batch_weekly_inventory DROP COLUMN brand;
ALTER TABLE batch_weekly_inventory DROP COLUMN manufacturer;
ALTER TABLE batch_weekly_inventory DROP COLUMN retail;
ALTER TABLE batch_weekly_inventory DROP COLUMN wholesale;
ALTER TABLE batch_weekly_inventory DROP COLUMN model;
ALTER TABLE batch_weekly_inventory DROP COLUMN color;
ALTER TABLE batch_weekly_inventory DROP COLUMN color_code;
ALTER TABLE batch_weekly_inventory DROP COLUMN eye;
ALTER TABLE batch_weekly_inventory DROP COLUMN bridge;
ALTER TABLE batch_weekly_inventory DROP COLUMN temple;

ALTER TABLE batch_weekly_inventory RENAME COLUMN post_date TO status_date;


-- --------------------------------------------------------------------------------------------------------------------
--   Recreate employee, patient, & provider tables using converted data
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS employees;
CREATE TABLE employees AS TABLE conversion_employees;

ALTER TABLE employees DROP COLUMN employee_name;
ALTER TABLE employees RENAME COLUMN alt_name TO employee_name;

ALTER TABLE employees DROP COLUMN employee_id_og;
ALTER TABLE employees RENAME COLUMN employee_id_new TO employee_id;

ALTER TABLE employees DROP COLUMN patient_id_og;
ALTER TABLE employees RENAME COLUMN patient_id_new TO patient_id;

ALTER TABLE employees DROP COLUMN provider_id_og;
ALTER TABLE employees RENAME COLUMN provider_id_new TO provider_id;


DROP TABLE IF EXISTS patients;
CREATE TABLE patients AS TABLE conversion_patients;

ALTER TABLE patients DROP COLUMN patient_id_og;
ALTER TABLE patients RENAME COLUMN patient_id_new TO patient_id;


DROP TABLE IF EXISTS providers;
CREATE TABLE providers AS TABLE employees;

DELETE FROM providers
WHERE provider_id IS NULL;


-- --------------------------------------------------------------------------------------------------------------------
--    Create save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save1_contacts_inventory;
DROP TABLE IF EXISTS save1_frame_inventory;

DROP TABLE IF EXISTS save1_employees;
DROP TABLE IF EXISTS save1_patients;
DROP TABLE IF EXISTS save1_providers;

DROP TABLE IF EXISTS save1_batch_frame_sales;
DROP TABLE IF EXISTS save1_batch_ii_adhoc;
DROP TABLE IF EXISTS save1_batch_ii_contacts;
DROP TABLE IF EXISTS save1_batch_ii_glasses;
DROP TABLE IF EXISTS save1_batch_ii_other;
DROP TABLE IF EXISTS save1_batch_ii_otherproducts;
DROP TABLE IF EXISTS save1_batch_ii_services;
DROP TABLE IF EXISTS save1_batch_invoices;
DROP TABLE IF EXISTS save1_batch_weekly_inventory;


CREATE TABLE save1_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save1_frame_inventory AS TABLE frame_inventory;

CREATE TABLE save1_employees AS TABLE employees;
CREATE TABLE save1_patients AS TABLE patients;
CREATE TABLE save1_providers AS TABLE providers;

CREATE TABLE save1_batch_frame_sales AS TABLE batch_frame_sales;
CREATE TABLE save1_batch_ii_adhoc AS TABLE batch_ii_adhoc;
CREATE TABLE save1_batch_ii_contacts AS TABLE batch_ii_contacts;
CREATE TABLE save1_batch_ii_glasses AS TABLE batch_ii_glasses;
CREATE TABLE save1_batch_ii_other AS TABLE batch_ii_other;
CREATE TABLE save1_batch_ii_otherproducts AS TABLE batch_ii_otherproducts;
CREATE TABLE save1_batch_ii_services AS TABLE batch_ii_services;
CREATE TABLE save1_batch_invoices AS TABLE batch_invoices;
CREATE TABLE save1_batch_weekly_inventory AS TABLE batch_weekly_inventory;