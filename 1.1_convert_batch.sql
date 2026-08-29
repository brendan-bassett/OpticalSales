
/*
-----------------------------------------------------------------------------------------------------------------------
    1.1  CONVERT BATCH
            
        Convert the data to remove all references to its source.

-----------------------------------------------------------------------------------------------------------------------
*/
	
    
-- --------------------------------------------------------------------------------------------------------------------
--  Load from previous save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS frame_inventory;
DROP TABLE IF EXISTS framebrandcategory;
DROP TABLE IF EXISTS framebrandcategory_key;

DROP TABLE IF EXISTS batch_frame_sales;
DROP TABLE IF EXISTS batch_ii_adhoc;
DROP TABLE IF EXISTS batch_ii_contacts;
DROP TABLE IF EXISTS batch_ii_glasses;
DROP TABLE IF EXISTS batch_ii_other;
DROP TABLE IF EXISTS batch_ii_otherproducts;
DROP TABLE IF EXISTS batch_ii_services;
DROP TABLE IF EXISTS batch_invoices;
DROP TABLE IF EXISTS batch_weekly_inventory;


CREATE TABLE contacts_inventory AS TABLE save10_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save10_frame_inventory;
CREATE TABLE framebrandcategory AS TABLE save10_framebrandcategory;
CREATE TABLE framebrandcategory_key AS TABLE save10_framebrandcategory_key;

CREATE TABLE batch_frame_sales AS TABLE save10_batch_frame_sales;
CREATE TABLE batch_ii_adhoc AS TABLE save10_batch_ii_adhoc;
CREATE TABLE batch_ii_contacts AS TABLE save10_batch_ii_contacts;
CREATE TABLE batch_ii_glasses AS TABLE save10_batch_ii_glasses;
CREATE TABLE batch_ii_other AS TABLE save10_batch_ii_other;
CREATE TABLE batch_ii_otherproducts AS TABLE save10_batch_ii_otherproducts;
CREATE TABLE batch_ii_services AS TABLE save10_batch_ii_services;
CREATE TABLE batch_invoices AS TABLE save10_batch_invoices;
CREATE TABLE batch_weekly_inventory AS TABLE save10_batch_weekly_inventory;

    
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
    code VARCHAR
);
			
DROP TABLE IF EXISTS conversion_employees;
CREATE TABLE conversion_employees (

    employee_name VARCHAR,
    alt_name VARCHAR,
    employee_id_og INTEGER,
    employee_id_new INTEGER,
    id_og INTEGER,
    provider_id_og INTEGER,
    provider_id_new INTEGER
);
		
DROP TABLE IF EXISTS conversion_framebrands;
CREATE TABLE conversion_framebrands (

    brandname_og VARCHAR,
    brandname_new VARCHAR
);

DROP TABLE IF EXISTS conversion_framemanufacturers;
CREATE TABLE conversion_framemanufacturers (

    manufacturer_og VARCHAR,
    manufacturer_new VARCHAR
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
		
DROP TABLE IF EXISTS conversion_otherproductsmodels;
CREATE TABLE conversion_otherproductsmodels (

    model_og VARCHAR,
    model_new VARCHAR
);
			
DROP TABLE IF EXISTS conversion_otherreferences;
CREATE TABLE conversion_otherreferences (

    other_og VARCHAR,
    other_new VARCHAR
);
	

--  DYNAMIC CONVERSION TABLES
--      These conversion tables are filled dynamically based on the information within each batch.
--      They are NOT refreshed or replaced for each batch.

CREATE TABLE IF NOT EXISTS conversion_inventoryid (

    id_og INTEGER PRIMARY KEY,
    id_new INTEGER UNIQUE
);
		
CREATE TABLE IF NOT EXISTS conversion_invoiceid (

    id_og INTEGER PRIMARY KEY,
    id_new INTEGER UNIQUE
);

CREATE TABLE IF NOT EXISTS conversion_invoiceitemid (

    id_og INTEGER PRIMARY KEY,
    id_new INTEGER UNIQUE
);
		
CREATE TABLE IF NOT EXISTS conversion_patientid (

    id_og INTEGER PRIMARY KEY,
    id_new INTEGER UNIQUE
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

        s :=  format('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\Conversion\' || file_name || '.csv'' DELIMITER '','' CSV HEADER', 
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

SELECT * FROM load_conversion_file (file_name => 'Conversion - OtherProducts-Models', 
                                        table_name => 'conversion_otherproductsmodels');


-- --------------------------------------------------------------------------------------------------------------------
--  Create the new frame_sales, invoice, patient, and inventory IDs
-- --------------------------------------------------------------------------------------------------------------------

/*
-- Fully reset the dynamic conversion tables

DROP SEQUENCE IF EXISTS inventory_id_seq;
DROP SEQUENCE IF EXISTS invoice_id_seq;
DROP SEQUENCE IF EXISTS invoiceitem_id_seq;
DROP SEQUENCE IF EXISTS patient_id_seq;

DROP TABLE IF EXISTS conversion_inventoryid;
DROP TABLE IF EXISTS conversion_invoiceid;
DROP TABLE IF EXISTS conversion_invoiceitemid;
DROP TABLE IF EXISTS conversion_patientid;
*/


CREATE SEQUENCE IF NOT EXISTS framesale_id_seq
START 82723
INCREMENT BY 3;

ALTER TABLE batch_frame_sales ADD COLUMN framesale_id INTEGER;

UPDATE batch_frame_sales
SET framesale_id = nextval('framesale_id_seq')
WHERE framesale_id IS NULL;


CREATE SEQUENCE IF NOT EXISTS inventory_id_seq
START 13741
INCREMENT BY 5;

INSERT INTO conversion_inventoryid (id_og)
SELECT DISTINCT inventory_id FROM frame_inventory
WHERE inventory_id NOT IN (SELECT id_og FROM conversion_inventoryid);

UPDATE conversion_inventoryid
SET id_new = nextval('inventory_id_seq')
WHERE id_new IS NULL;


CREATE SEQUENCE IF NOT EXISTS invoice_id_seq
START 2937147
INCREMENT BY 7;

INSERT INTO conversion_invoiceid (id_og)
SELECT DISTINCT invoice_id FROM batch_invoices
WHERE invoice_id NOT IN (SELECT id_og FROM conversion_invoiceid);

UPDATE conversion_invoiceid
SET id_new = nextval('invoice_id_seq')
WHERE id_new IS NULL;


CREATE SEQUENCE IF NOT EXISTS invoiceitem_id_seq
START 1028393
INCREMENT BY 11;

INSERT INTO conversion_invoiceitemid (id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_adhoc
WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

INSERT INTO conversion_invoiceitemid (id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_contacts
WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

INSERT INTO conversion_invoiceitemid (id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_glasses
WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

INSERT INTO conversion_invoiceitemid (id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_other
WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

INSERT INTO conversion_invoiceitemid (id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_otherproducts
WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

INSERT INTO conversion_invoiceitemid (id_og)
SELECT DISTINCT invoiceitem_id FROM batch_ii_services
WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

UPDATE conversion_invoiceitemid
SET id_new = nextval('invoiceitem_id_seq')
WHERE id_new IS NULL;

		
CREATE SEQUENCE IF NOT EXISTS patient_id_seq
START 293624
INCREMENT BY 13;

INSERT INTO conversion_patientid (id_og)
SELECT DISTINCT patient_id FROM batch_invoices
WHERE patient_id IS NOT NULL
    AND patient_id NOT IN (SELECT id_og FROM conversion_patientid);

UPDATE conversion_patientid
SET id_new = nextval('patient_id_seq')
WHERE id_new IS NULL;


CREATE SEQUENCE IF NOT EXISTS weeklyinventory_id_seq
START 1
INCREMENT BY 1;

ALTER TABLE batch_weekly_inventory ADD COLUMN weeklyinventory_id INTEGER;

UPDATE batch_weekly_inventory
SET weeklyinventory_id = nextval('framesale_id_seq')
WHERE weeklyinventory_id IS NULL;



--      Update the Employees & Providers tables with the new patient conversions

ALTER TABLE conversion_employees ADD COLUMN IF NOT EXISTS id_new INTEGER;

INSERT INTO conversion_patientid (id_og)
SELECT DISTINCT conversion_employees.id_og FROM conversion_employees
WHERE conversion_employees.id_og NOT IN (SELECT id_og FROM conversion_patientid);

UPDATE conversion_patientid
SET id_new = nextval('patient_id_seq')
WHERE id_new IS NULL;

UPDATE conversion_employees
SET id_new = conversion_patientid.id_new
FROM conversion_patientid
WHERE conversion_employees.id_og = conversion_patientid.id_og;


-- Leave the senquences in case we need to add more rows to the source data.


-- --------------------------------------------------------------------------------------------------------------------
--   Format manufacturer, brand, model, and service names, and descriptions
-- --------------------------------------------------------------------------------------------------------------------

SELECT * FROM format_string (table_name => 'frame_inventory', column_name => 'location');
SELECT * FROM format_string (table_name => 'batch_invoices', column_name => 'location');
SELECT * FROM format_string (table_name => 'batch_frame_sales', column_name => 'location');
SELECT * FROM format_string (table_name => 'batch_ii_contacts', column_name => 'product_location');
SELECT * FROM format_string (table_name => 'batch_ii_glasses', column_name => 'product_location');
SELECT * FROM format_string (table_name => 'batch_ii_otherproducts', column_name => 'product_location');
SELECT * FROM format_string (table_name => 'batch_weekly_inventory', column_name => 'location');


SELECT * FROM format_string (table_name => 'conversion_contactsmanufacturers', column_name => 'manufacturer_og');
SELECT * FROM format_string (table_name => 'conversion_contactsmanufacturers', column_name => 'manufacturer_new');

SELECT * FROM format_string (table_name => 'conversion_contactsmodels', column_name => 'model_og');
SELECT * FROM format_string (table_name => 'conversion_contactsmodels', column_name => 'model_new');

SELECT * FROM format_string (table_name => 'conversion_framebrands', column_name => 'brandname_og');
SELECT * FROM format_string (table_name => 'conversion_framebrands', column_name => 'brandname_new');

SELECT * FROM format_string (table_name => 'conversion_framemanufacturers', column_name => 'manufacturer_og');
SELECT * FROM format_string (table_name => 'conversion_framemanufacturers', column_name => 'manufacturer_new');

SELECT * FROM format_string (table_name => 'conversion_insuranceproviders', column_name => 'insuranceprovider_og');
SELECT * FROM format_string (table_name => 'conversion_insuranceproviders', column_name => 'insuranceprovider_new');

SELECT * FROM format_string (table_name => 'conversion_locations', column_name => 'location_og');
SELECT * FROM format_string (table_name => 'conversion_locations', column_name => 'location_new');

SELECT * FROM format_string (table_name => 'conversion_otherproductsmodels', column_name => 'model_og');
SELECT * FROM format_string (table_name => 'conversion_otherproductsmodels', column_name => 'model_new');


-- --------------------------------------------------------------------------------------------------------------------
--   Convert Source Data
-- --------------------------------------------------------------------------------------------------------------------
	
    
--   Contacts Inventory
-- ---------------------------

    -- Convert Inventory ID

    ALTER TABLE contacts_inventory ADD COLUMN inventory_id INTEGER;

    UPDATE contacts_inventory
    SET inventory_id = nextval('inventory_id_seq');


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
SET inventory_id = c.id_new
FROM conversion_inventoryid c
WHERE id_old = c.id_og;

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
SET invoice_id = c.id_new
FROM conversion_invoiceid c
WHERE invoice_id_old = c.id_og;

ALTER TABLE batch_invoices DROP COLUMN invoice_id_old;

    -- Convert Patient ID

ALTER TABLE batch_invoices RENAME COLUMN patient_id TO patient_id_old;
ALTER TABLE batch_invoices ADD COLUMN patient_id BIGINT;

UPDATE batch_invoices
SET patient_id = c.id_new
FROM conversion_patientid c
WHERE patient_id_old = c.id_og;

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
SET ii_id = c.id_new
FROM conversion_invoiceitemid c
WHERE ii_id_old = c.id_og;

ALTER TABLE batch_ii_adhoc DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_adhoc RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_adhoc ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_adhoc
SET invoice_id = c.id_new
FROM conversion_invoiceid c
WHERE invoice_id_old = c.id_og;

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
SET ii_id = c.id_new
FROM conversion_invoiceitemid c
WHERE ii_id_old = c.id_og;

ALTER TABLE batch_ii_contacts DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_contacts RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_contacts ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_contacts
SET invoice_id = c.id_new
FROM conversion_invoiceid c
WHERE invoice_id_old = c.id_og;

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

ALTER TABLE batch_ii_contacts RENAME COLUMN model TO model_old;
ALTER TABLE batch_ii_contacts ADD COLUMN model VARCHAR;

UPDATE batch_ii_contacts
SET model = c.model_new
FROM conversion_contactsmodels c
WHERE model_old = c.model_og;

ALTER TABLE batch_ii_contacts DROP COLUMN model_old;


--   Invoice Items - Glasses
-- ---------------------------
	
    -- Convert Invoice Item ID

ALTER TABLE batch_ii_glasses RENAME COLUMN invoiceitem_id TO ii_id_old;
ALTER TABLE batch_ii_glasses ADD COLUMN ii_id BIGINT;

UPDATE batch_ii_glasses
SET ii_id = c.id_new
FROM conversion_invoiceitemid c
WHERE ii_id_old = c.id_og;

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
SET invoice_id = c.id_new
FROM conversion_invoiceid c
WHERE invoice_id_old = c.id_og;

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
SET ii_id = c.id_new
FROM conversion_invoiceitemid c
WHERE ii_id_old = c.id_og;

ALTER TABLE batch_ii_other DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_other RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_other ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_other
SET invoice_id = c.id_new
FROM conversion_invoiceid c
WHERE invoice_id_old = c.id_og;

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
SET ii_id = c.id_new
FROM conversion_invoiceitemid c
WHERE ii_id_old = c.id_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_otherproducts RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_otherproducts ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_otherproducts
SET invoice_id = c.id_new
FROM conversion_invoiceid c
WHERE invoice_id_old = c.id_og;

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
FROM conversion_otherproductsmodels c
WHERE model_old = c.model_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN model_old;


--   Invoice Items - Services
-- ---------------------------
	
    -- Convert Invoice Item ID

ALTER TABLE batch_ii_services RENAME COLUMN invoiceitem_id TO ii_id_old;
ALTER TABLE batch_ii_services ADD COLUMN ii_id BIGINT;

UPDATE batch_ii_services
SET ii_id = c.id_new
FROM conversion_invoiceitemid c
WHERE ii_id_old = c.id_og;

ALTER TABLE batch_ii_services DROP COLUMN ii_id_old;

    -- Convert Invoice ID

ALTER TABLE batch_ii_services RENAME COLUMN invoice_id TO invoice_id_old;
ALTER TABLE batch_ii_services ADD COLUMN invoice_id BIGINT;

UPDATE batch_ii_services
SET invoice_id = c.id_new
FROM conversion_invoiceid c
WHERE invoice_id_old = c.id_og;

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
SET inventory_id = c.id_new
FROM conversion_inventoryid c
WHERE id_old = c.id_og;

ALTER TABLE batch_weekly_inventory DROP COLUMN id_old;

    -- Convert Location

ALTER TABLE batch_weekly_inventory RENAME COLUMN location TO location_old;
ALTER TABLE batch_weekly_inventory ADD COLUMN location VARCHAR;

UPDATE batch_weekly_inventory
SET location = c.location_new
FROM conversion_locations c
WHERE location_old = c.location_og;

ALTER TABLE batch_weekly_inventory DROP COLUMN location_old;


-- --------------------------------------------------------------------------------------------------------------------
--   Set all dates back by 12 years
-- --------------------------------------------------------------------------------------------------------------------

UPDATE batch_frame_sales
SET start_date = start_date - INTERVAL '12 years',
    end_date = end_date - INTERVAL '12 years';

UPDATE batch_ii_adhoc SET post_date = post_date - INTERVAL '12 years';
UPDATE batch_ii_contacts SET post_date = post_date - INTERVAL '12 years';
UPDATE batch_ii_glasses SET post_date = post_date - INTERVAL '12 years';
UPDATE batch_ii_other SET post_date = post_date - INTERVAL '12 years';
UPDATE batch_ii_otherproducts SET post_date = post_date - INTERVAL '12 years';
UPDATE batch_ii_services SET post_date = post_date - INTERVAL '12 years';

UPDATE batch_invoices 
SET service_date = service_date - INTERVAL '12 years',
    pt_dob = pt_dob - INTERVAL '12 years';

UPDATE batch_weekly_inventory SET status_date = status_date - INTERVAL '12 years';


-- --------------------------------------------------------------------------------------------------------------------
--   Recreate employee, patient, & provider tables using converted data
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS employees;
CREATE TABLE employees AS TABLE conversion_employees;

ALTER TABLE employees DROP COLUMN employee_name;
ALTER TABLE employees RENAME COLUMN alt_name TO employee_name;

ALTER TABLE employees DROP COLUMN employee_id_og;
ALTER TABLE employees RENAME COLUMN employee_id_new TO employee_id;

ALTER TABLE employees DROP COLUMN id_og;
ALTER TABLE employees RENAME COLUMN id_new TO patient_id;

ALTER TABLE employees DROP COLUMN provider_id_og;
ALTER TABLE employees RENAME COLUMN provider_id_new TO provider_id;


DROP TABLE IF EXISTS patients;
CREATE TABLE patients AS TABLE conversion_patientid;

ALTER TABLE patients DROP COLUMN id_og;
ALTER TABLE patients RENAME COLUMN id_new TO patient_id;


DROP TABLE IF EXISTS providers;
CREATE TABLE providers AS TABLE employees;

DELETE FROM providers
WHERE provider_id IS NULL;


-- --------------------------------------------------------------------------------------------------------------------
--    Revise CPT codes based on product type
-- --------------------------------------------------------------------------------------------------------------------

UPDATE batch_ii_contacts
SET code = ccm.code 
FROM conversion_contactsmodels ccm
WHERE batch_ii_contacts.model = ccm.model_new;

UPDATE batch_ii_glasses
SET code = 'V2020'
WHERE product_category = 'eyeglass frames';

UPDATE batch_ii_otherproducts
SET code = 'V2799'
WHERE code IS NULL;


-- --------------------------------------------------------------------------------------------------------------------
--    Remove any remaining proprietary references
-- --------------------------------------------------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION remove_proprietary (table_name VARCHAR, col_name VARCHAR)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        s TEXT;

    BEGIN

        EXECUTE  format('UPDATE %1$I SET %2$I = REPLACE(%2$I, ''optique of denver'', ''house brand'');', table_name, col_name);
        EXECUTE  format('UPDATE %1$I SET %2$I = REPLACE(%2$I, ''optique'', ''house brand'');', table_name, col_name);
        EXECUTE  format('UPDATE %1$I SET %2$I = REPLACE(%2$I, ''parker optical'', ''house brand'');', table_name, col_name);
        EXECUTE  format('UPDATE %1$I SET %2$I = REPLACE(%2$I, ''parker'', ''house brand'');', table_name, col_name);

        EXECUTE  format('UPDATE %1$I SET %2$I = REPLACE(%2$I, ''denver'', ''local'');', table_name, col_name);
        EXECUTE  format('UPDATE %1$I SET %2$I = REPLACE(%2$I, ''colorado'', ''regional'');', table_name, col_name);

        s := 'remove_proprietary( ' || table_name || ', ' || col_name || ' )';

        RAISE INFO '%', s;

        RETURN s;

    END;

$$;


SELECT * FROM remove_proprietary (table_name => 'batch_ii_adhoc', col_name => 'description');

SELECT * FROM remove_proprietary (table_name => 'batch_ii_contacts', col_name => 'manufacturer');
SELECT * FROM remove_proprietary (table_name => 'batch_ii_contacts', col_name => 'model');

SELECT * FROM remove_proprietary (table_name => 'batch_ii_glasses', col_name => 'brand');
SELECT * FROM remove_proprietary (table_name => 'batch_ii_glasses', col_name => 'manufacturer');
SELECT * FROM remove_proprietary (table_name => 'batch_ii_glasses', col_name => 'model');

SELECT * FROM remove_proprietary (table_name => 'batch_ii_other', col_name => 'description');
                                        
SELECT * FROM remove_proprietary (table_name => 'batch_ii_otherproducts', col_name => 'brand');
SELECT * FROM remove_proprietary (table_name => 'batch_ii_otherproducts', col_name => 'manufacturer');
SELECT * FROM remove_proprietary (table_name => 'batch_ii_otherproducts', col_name => 'model');

SELECT * FROM remove_proprietary (table_name => 'batch_ii_services', col_name => 'description');


SELECT * FROM remove_proprietary (table_name => 'frame_inventory', col_name => 'brand');
SELECT * FROM remove_proprietary (table_name => 'frame_inventory', col_name => 'color');
SELECT * FROM remove_proprietary (table_name => 'frame_inventory', col_name => 'color_code');
SELECT * FROM remove_proprietary (table_name => 'frame_inventory', col_name => 'manufacturer');
SELECT * FROM remove_proprietary (table_name => 'frame_inventory', col_name => 'model');



-- --------------------------------------------------------------------------------------------------------------------
--    Create save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save11_contacts_inventory;
DROP TABLE IF EXISTS save11_frame_inventory;
DROP TABLE IF EXISTS save11_framebrandcategory;
DROP TABLE IF EXISTS save11_framebrandcategory_key;

DROP TABLE IF EXISTS save11_employees;
DROP TABLE IF EXISTS save11_patients;
DROP TABLE IF EXISTS save11_providers;

DROP TABLE IF EXISTS save11_batch_frame_sales;
DROP TABLE IF EXISTS save11_batch_ii_adhoc;
DROP TABLE IF EXISTS save11_batch_ii_contacts;
DROP TABLE IF EXISTS save11_batch_ii_glasses;
DROP TABLE IF EXISTS save11_batch_ii_other;
DROP TABLE IF EXISTS save11_batch_ii_otherproducts;
DROP TABLE IF EXISTS save11_batch_ii_services;
DROP TABLE IF EXISTS save11_batch_invoices;
DROP TABLE IF EXISTS save11_batch_weekly_inventory;


CREATE TABLE save11_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save11_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save11_framebrandcategory AS TABLE framebrandcategory;
CREATE TABLE save11_framebrandcategory_key AS TABLE framebrandcategory_key;

CREATE TABLE save11_employees AS TABLE employees;
CREATE TABLE save11_patients AS TABLE patients;
CREATE TABLE save11_providers AS TABLE providers;

CREATE TABLE save11_batch_frame_sales AS TABLE batch_frame_sales;
CREATE TABLE save11_batch_ii_adhoc AS TABLE batch_ii_adhoc;
CREATE TABLE save11_batch_ii_contacts AS TABLE batch_ii_contacts;
CREATE TABLE save11_batch_ii_glasses AS TABLE batch_ii_glasses;
CREATE TABLE save11_batch_ii_other AS TABLE batch_ii_other;
CREATE TABLE save11_batch_ii_otherproducts AS TABLE batch_ii_otherproducts;
CREATE TABLE save11_batch_ii_services AS TABLE batch_ii_services;
CREATE TABLE save11_batch_invoices AS TABLE batch_invoices;
CREATE TABLE save11_batch_weekly_inventory AS TABLE batch_weekly_inventory;