
/*
-----------------------------------------------------------------------------------------------------------------------
    1.0  STANDARDIZE BATCH
            
        Adjust naming and categories to standardize the varied spelling, etc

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


CREATE TABLE contacts_inventory AS TABLE save0_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save0_frame_inventory;
CREATE TABLE framebrandcategory AS TABLE save0_framebrandcategory;
CREATE TABLE framebrandcategory_key AS TABLE save0_framebrandcategory_key;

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

--      These tables have been manually generated via spreadsheets.
--      The origin data consists of every unique value for these field in thesource data.
--      The standardized data was manually inputted.


DROP TABLE IF EXISTS standardization_contactsmanufacturers;
CREATE TABLE standardization_contactsmanufacturers (

    manufacturer_og VARCHAR,
    manufacturer_new VARCHAR
);

DROP TABLE IF EXISTS standardization_contactsmodels;
CREATE TABLE standardization_contactsmodels (

    model_og VARCHAR,
    model_new VARCHAR,
    pack_size SMALLINT
);
		
DROP TABLE IF EXISTS standardization_framebrands;
CREATE TABLE standardization_framebrands (

    brandname_og VARCHAR,
    brandname_new VARCHAR
);

DROP TABLE IF EXISTS standardization_framemanufacturers;
CREATE TABLE standardization_framemanufacturers (

    manufacturer_og VARCHAR,
    manufacturer_new VARCHAR,
    brand VARCHAR
);

DROP TABLE IF EXISTS standardization_insuranceproviders;
CREATE TABLE standardization_insuranceproviders (

    insuranceprovider_og VARCHAR,
    insuranceprovider_new VARCHAR
);

DROP TABLE IF EXISTS standardization_otherproductsmodels;
CREATE TABLE standardization_otherproductsmodels (

    model_og VARCHAR,
    model_new VARCHAR
);
			
        
-- --------------------------------------------------------------------------------------------------------------------
--   Load the standardization data
-- --------------------------------------------------------------------------------------------------------------------


CREATE OR REPLACE FUNCTION load_standardization_file (file_name VARCHAR, table_name VARCHAR)
    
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

        s :=  format('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\standardization\' || file_name || '.csv'' DELIMITER '','' CSV HEADER', 
                    table_name);

        RAISE INFO '%', s;
        EXECUTE s;

        s := 'load_standardization_file( ' || table_name || ', ' || file_name || ' )';

        RAISE INFO '%', s;

        RETURN s;

    END;

$$;


SELECT * FROM load_standardization_file (file_name => 'standardization - Contacts-Manufacturers', 
                                        table_name => 'standardization_contactsmanufacturers');
                                        
SELECT * FROM load_standardization_file (file_name => 'standardization - Contacts-Models', 
                                        table_name => 'standardization_contactsmodels');
                                        
SELECT * FROM load_standardization_file (file_name => 'standardization - Frame-Brands', 
                                        table_name => 'standardization_framebrands');
                                        
SELECT * FROM load_standardization_file (file_name => 'standardization - Frame-Manufacturers', 
                                        table_name => 'standardization_framemanufacturers');
                                        
SELECT * FROM load_standardization_file (file_name => 'standardization - Insurance-Providers', 
                                        table_name => 'standardization_insuranceproviders');
                                        
SELECT * FROM load_standardization_file (file_name => 'standardization - OtherProducts-Models', 
                                        table_name => 'standardization_otherproductsmodels');


-- --------------------------------------------------------------------------------------------------------------------
--   Format manufacturer, brand, model, and service names, and descriptions
-- --------------------------------------------------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION format_string (table_name VARCHAR, column_name VARCHAR)
    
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

            -- remove all doubled spaces

        EXECUTE format('UPDATE %1$I SET %2$I = REGEXP_REPLACE(%2$I, ''  '', '' '', ''g'');', 
                    table_name,
                    column_name);


        s := 'format_string( ' || table_name || ', ' || column_name ||  ' )';

        RETURN s;

    END;

$$;

SELECT * FROM format_string (table_name => 'batch_frame_sales', column_name => 'color');
SELECT * FROM format_string (table_name => 'batch_frame_sales', column_name => 'color_code');
SELECT * FROM format_string (table_name => 'batch_frame_sales', column_name => 'location');
SELECT * FROM format_string (table_name => 'batch_frame_sales', column_name => 'manufacturer');
SELECT * FROM format_string (table_name => 'batch_frame_sales', column_name => 'model');

SELECT * FROM format_string (table_name => 'batch_ii_adhoc', column_name => 'description');

SELECT * FROM format_string (table_name => 'batch_ii_contacts', column_name => 'brand');
SELECT * FROM format_string (table_name => 'batch_ii_contacts', column_name => 'manufacturer');
SELECT * FROM format_string (table_name => 'batch_ii_contacts', column_name => 'model');
SELECT * FROM format_string (table_name => 'batch_ii_contacts', column_name => 'product_category');
SELECT * FROM format_string (table_name => 'batch_ii_contacts', column_name => 'product_location');

SELECT * FROM format_string (table_name => 'batch_ii_glasses', column_name => 'brand');
SELECT * FROM format_string (table_name => 'batch_ii_glasses', column_name => 'manufacturer');
SELECT * FROM format_string (table_name => 'batch_ii_glasses', column_name => 'model');
SELECT * FROM format_string (table_name => 'batch_ii_glasses', column_name => 'product_category');
SELECT * FROM format_string (table_name => 'batch_ii_glasses', column_name => 'product_location');

SELECT * FROM format_string (table_name => 'batch_ii_other', column_name => 'description');

SELECT * FROM format_string (table_name => 'batch_ii_otherproducts', column_name => 'brand');
SELECT * FROM format_string (table_name => 'batch_ii_otherproducts', column_name => 'manufacturer');
SELECT * FROM format_string (table_name => 'batch_ii_otherproducts', column_name => 'model');
SELECT * FROM format_string (table_name => 'batch_ii_otherproducts', column_name => 'product_category');
SELECT * FROM format_string (table_name => 'batch_ii_otherproducts', column_name => 'product_location');

SELECT * FROM format_string (table_name => 'batch_ii_services', column_name => 'description');

SELECT * FROM format_string (table_name => 'batch_invoices', column_name => 'insurance_name');
SELECT * FROM format_string (table_name => 'batch_invoices', column_name => 'insurance_type');
SELECT * FROM format_string (table_name => 'batch_invoices', column_name => 'location');
SELECT * FROM format_string (table_name => 'batch_invoices', column_name => 'payor_type');

SELECT * FROM format_string (table_name => 'contacts_inventory', column_name => 'category');
SELECT * FROM format_string (table_name => 'contacts_inventory', column_name => 'modality');
SELECT * FROM format_string (table_name => 'contacts_inventory', column_name => 'model');

SELECT * FROM format_string (table_name => 'frame_inventory', column_name => 'brand');
SELECT * FROM format_string (table_name => 'frame_inventory', column_name => 'color');
SELECT * FROM format_string (table_name => 'frame_inventory', column_name => 'color_code');
SELECT * FROM format_string (table_name => 'frame_inventory', column_name => 'location');
SELECT * FROM format_string (table_name => 'frame_inventory', column_name => 'manufacturer');
SELECT * FROM format_string (table_name => 'frame_inventory', column_name => 'model');

SELECT * FROM format_string (table_name => 'framebrandcategory', column_name => 'brandname');
SELECT * FROM format_string (table_name => 'framebrandcategory', column_name => 'category_code');

SELECT * FROM format_string (table_name => 'framebrandcategory_key', column_name => 'category_code');

 
SELECT * FROM format_string (table_name => 'standardization_contactsmanufacturers', column_name => 'manufacturer_og');
SELECT * FROM format_string (table_name => 'standardization_contactsmanufacturers', column_name => 'manufacturer_new');

SELECT * FROM format_string (table_name => 'standardization_contactsmodels', column_name => 'model_og');
SELECT * FROM format_string (table_name => 'standardization_contactsmodels', column_name => 'model_new');

SELECT * FROM format_string (table_name => 'standardization_framebrands', column_name => 'brandname_og');
SELECT * FROM format_string (table_name => 'standardization_framebrands', column_name => 'brandname_new');

SELECT * FROM format_string (table_name => 'standardization_framemanufacturers', column_name => 'manufacturer_og');
SELECT * FROM format_string (table_name => 'standardization_framemanufacturers', column_name => 'manufacturer_new');

SELECT * FROM format_string (table_name => 'standardization_insuranceproviders', column_name => 'insuranceprovider_og');
SELECT * FROM format_string (table_name => 'standardization_insuranceproviders', column_name => 'insuranceprovider_new');

SELECT * FROM format_string (table_name => 'standardization_otherproductsmodels', column_name => 'model_og');
SELECT * FROM format_string (table_name => 'standardization_otherproductsmodels', column_name => 'model_new');


-- --------------------------------------------------------------------------------------------------------------------
--   Show, Then Rename Non-Matching Values
-- --------------------------------------------------------------------------------------------------------------------
	
    -- Contacts Manufacturers

SELECT manufacturer AS "Contacts Manufacturer Standardization Mismatch", COUNT(manufacturer) AS count 
FROM batch_ii_contacts
WHERE manufacturer NOT IN (SELECT manufacturer_og FROM standardization_contactsmanufacturers)
GROUP BY manufacturer
ORDER BY count DESC;

UPDATE batch_ii_contacts 
SET manufacturer = 'other'
WHERE manufacturer NOT IN (SELECT manufacturer_og FROM standardization_contactsmanufacturers);

    -- Contacts Models

SELECT model AS "Contacts Model Standardization Mismatch", COUNT(model) AS count 
FROM batch_ii_contacts
WHERE model NOT IN (SELECT model_og FROM standardization_contactsmodels)
GROUP BY model
ORDER BY count DESC;

UPDATE batch_ii_contacts 
SET model = 'other'
WHERE model NOT IN (SELECT model_og FROM standardization_contactsmodels);

    -- Frame Brands

SELECT brand AS "Frame Brand Standardization Mismatch", COUNT(brand) AS count 
FROM batch_ii_glasses
WHERE product_category = 'Eyeglass Frames'
    AND brand NOT IN (SELECT brandname_og FROM standardization_framebrands)
GROUP BY brand
ORDER BY count DESC;

UPDATE batch_ii_glasses 
SET brand = 'other'
WHERE product_category = 'Eyeglass Frames'
    AND brand NOT IN (SELECT brandname_og FROM standardization_framebrands);

    -- Frame Manufacturers

SELECT manufacturer AS "Frame Manufacturer Standardization Mismatch", COUNT(manufacturer) AS count 
FROM batch_ii_glasses
WHERE product_category = 'Eyeglass Frames'
    AND manufacturer NOT IN (SELECT manufacturer_og FROM standardization_framemanufacturers)
GROUP BY manufacturer
ORDER BY count DESC;

UPDATE batch_ii_glasses 
SET manufacturer = 'other'
WHERE product_category = 'Eyeglass Frames'
    AND manufacturer NOT IN (SELECT manufacturer_og FROM standardization_framemanufacturers);

    -- Insurance Providers

SELECT insurance_name AS "Insurance Provider Standardization Mismatch", COUNT(insurance_name) AS count 
FROM batch_invoices
WHERE insurance_name NOT IN (SELECT insuranceprovider_og FROM standardization_insuranceproviders)
GROUP BY insurance_name
ORDER BY count DESC;

UPDATE batch_invoices 
SET insurance_name = 'other'
WHERE insurance_name NOT IN (SELECT insuranceprovider_og FROM standardization_insuranceproviders);

    -- Other Products Models

SELECT model AS "Other Products Models Standardization Mismatch", COUNT(model) AS count 
FROM batch_ii_otherproducts
WHERE model NOT IN (SELECT model_og FROM standardization_otherproductsmodels)
GROUP BY model
ORDER BY count DESC;

UPDATE batch_ii_otherproducts 
SET model = 'other'
WHERE model NOT IN (SELECT model_og FROM standardization_otherproductsmodels);


-- --------------------------------------------------------------------------------------------------------------------
--   Standardize Source Data
-- --------------------------------------------------------------------------------------------------------------------
	
--   Frame Inventory
-- ---------------------------
	
    -- Standardize Frame Brand

ALTER TABLE frame_inventory RENAME COLUMN brand TO brand_old;
ALTER TABLE frame_inventory ADD COLUMN brand VARCHAR;

UPDATE frame_inventory
SET brand = c.brandname_new
FROM standardization_framebrands c
WHERE brand_old = c.brandname_og;

ALTER TABLE frame_inventory DROP COLUMN brand_old;

    -- Standardize Frame Manufacturer

ALTER TABLE frame_inventory RENAME COLUMN manufacturer TO manufacturer_old;
ALTER TABLE frame_inventory ADD COLUMN manufacturer VARCHAR;

UPDATE frame_inventory
SET manufacturer = c.manufacturer_new
FROM standardization_framemanufacturers c
WHERE manufacturer_old = c.manufacturer_og;

ALTER TABLE frame_inventory DROP COLUMN manufacturer_old;


--   Frame Sales
-- ---------------------------

--      Drop all unnecessary columns already contained in frame_inventory

ALTER TABLE batch_frame_sales DROP COLUMN manufacturer;
ALTER TABLE batch_frame_sales DROP COLUMN retail;
ALTER TABLE batch_frame_sales DROP COLUMN wholesale;
ALTER TABLE batch_frame_sales DROP COLUMN model;
ALTER TABLE batch_frame_sales DROP COLUMN color;
ALTER TABLE batch_frame_sales DROP COLUMN color_code;
ALTER TABLE batch_frame_sales DROP COLUMN eye;
ALTER TABLE batch_frame_sales DROP COLUMN bridge;
ALTER TABLE batch_frame_sales DROP COLUMN temple;

--      Diferentiate between start & end date for each segment.

ALTER TABLE batch_frame_sales RENAME COLUMN post_date TO start_date;
ALTER TABLE batch_frame_sales ADD COLUMN end_date DATE;

UPDATE batch_frame_sales
SET end_date = start_date + 6;


--   Invoices
-- ---------------------------
	
    -- Standardize Insurance provider name

ALTER TABLE batch_invoices RENAME COLUMN insurance_name TO insurance_name_old;
ALTER TABLE batch_invoices ADD COLUMN insurance_name VARCHAR;

UPDATE batch_invoices
SET insurance_name = c.insuranceprovider_new
FROM standardization_insuranceproviders c
WHERE insurance_name_old = c.insuranceprovider_og;

ALTER TABLE batch_invoices DROP COLUMN insurance_name_old;


--   Invoice Items - Contacts
-- ---------------------------
	
    -- Standardize Manufacturer name

ALTER TABLE batch_ii_contacts RENAME COLUMN manufacturer TO manufacturer_old;
ALTER TABLE batch_ii_contacts ADD COLUMN manufacturer VARCHAR;

UPDATE batch_ii_contacts
SET manufacturer = manufacturer_old;

UPDATE batch_ii_contacts
SET manufacturer = c.manufacturer_new
FROM standardization_contactsmanufacturers c
WHERE manufacturer_old = c.manufacturer_og;

ALTER TABLE batch_ii_contacts DROP COLUMN manufacturer_old;

    -- Standardize Model

        -- split model into name & pack size separately

ALTER TABLE batch_ii_contacts RENAME COLUMN model TO model_old;
ALTER TABLE batch_ii_contacts ADD COLUMN model VARCHAR;
ALTER TABLE batch_ii_contacts ADD COLUMN pack_size SMALLINT;

UPDATE batch_ii_contacts
SET model = c.model_new,
    pack_size = c.pack_size
FROM standardization_contactsmodels c
WHERE model_old = c.model_og;

ALTER TABLE batch_ii_contacts DROP COLUMN model_old;

-- Drop unused columns

ALTER TABLE batch_ii_contacts DROP COLUMN brand;


--   Invoice Items - Glasses
-- ---------------------------

    -- Standardize Manufacturer name

ALTER TABLE batch_ii_glasses RENAME COLUMN manufacturer TO manufacturer_old;
ALTER TABLE batch_ii_glasses ADD COLUMN manufacturer VARCHAR;

UPDATE batch_ii_glasses
SET manufacturer = manufacturer_old;

UPDATE batch_ii_glasses
SET manufacturer = c.manufacturer_new
FROM standardization_framemanufacturers c
WHERE manufacturer_old = c.manufacturer_og;

ALTER TABLE batch_ii_glasses DROP COLUMN manufacturer_old;

    -- Standardize Brand name

ALTER TABLE batch_ii_glasses RENAME COLUMN brand TO brand_old;
ALTER TABLE batch_ii_glasses ADD COLUMN brand VARCHAR;

UPDATE batch_ii_glasses
SET brand = c.brandname_new
FROM standardization_framebrands c
WHERE brand_old = c.brandname_og;

ALTER TABLE batch_ii_glasses DROP COLUMN brand_old;


--   Invoice Items - Other Products
-- ---------------------------

    -- Standardize Manufacturer name

            -- All manufacturer names for these will be "other"

UPDATE batch_ii_otherproducts
SET Manufacturer = 'other';

    -- Standardize Model

ALTER TABLE batch_ii_otherproducts RENAME COLUMN model TO model_old;
ALTER TABLE batch_ii_otherproducts ADD COLUMN model VARCHAR;

UPDATE batch_ii_otherproducts
SET model = c.model_new
FROM standardization_otherproductsmodels c
WHERE model_old = c.model_og;

ALTER TABLE batch_ii_otherproducts DROP COLUMN model_old;


--   Weekly Inventory
-- ---------------------------
	
-- Drop all unnecessary columns already contained in frame_inventory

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
--    Clean Adhoc descriptions
-- --------------------------------------------------------------------------------------------------------------------

UPDATE batch_ii_adhoc
SET description = LOWER(description);

UPDATE batch_ii_adhoc
SET description = 'tax'
WHERE description LIKE '%tax%';

UPDATE batch_ii_adhoc
SET description = 'special order frame'
WHERE description LIKE '%special order%';

UPDATE batch_ii_adhoc
SET description = 'ship to pt'
WHERE description LIKE '%shipping%'
    OR description LIKE '%ship to patient%';

UPDATE batch_ii_adhoc
SET description = 'optical repair'
WHERE description LIKE '%repair%';

-- show the remaining adhoc item descriptions

SELECT description AS "Adhoc Item Descriptions to be overwritten", COUNT(description) AS count 
FROM batch_ii_adhoc
WHERE description NOT LIKE '%tax%'
    AND description NOT LIKE '%optical repair%'
    AND description NOT LIKE '%special order frame%'
    AND description NOT LIKE '%ship to pt%'
GROUP BY description
ORDER BY count DESC;

-- overwrite the remaining adhoc item descriptions

UPDATE batch_ii_adhoc
SET description = 'other'
WHERE description NOT LIKE '%tax%'
    AND description NOT LIKE '%optical repair%'
    AND description NOT LIKE '%special order frame%'
    AND description NOT LIKE '%ship to pt%';
    

-- --------------------------------------------------------------------------------------------------------------------
--   Remove codes that are not medical related
-- --------------------------------------------------------------------------------------------------------------------
	
CREATE OR REPLACE FUNCTION standardize_codes (table_name VARCHAR, column_name VARCHAR)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        s TEXT;

    BEGIN

        EXECUTE format('UPDATE %1$I SET %2$I = UPPER(%2$I);', table_name, column_name);

        -- Every valid CPT code for products or services (within this scope) must have a 0-9 digit 
        --      for the second character. All other codes are invalid.

        EXECUTE format('UPDATE %1$I SET %2$I = NULL WHERE SUBSTRING(%2$I, 2, 1) !~ ''^[0-9\.]+$'';', 
                    table_name, column_name);

        s := 'format_string( ' || table_name || ', ' || column_name ||  ' )';

        RETURN s;

    END;

$$;

SELECT * FROM standardize_codes (table_name => 'batch_ii_adhoc', column_name => 'code');
SELECT * FROM standardize_codes (table_name => 'batch_ii_contacts', column_name => 'code');
SELECT * FROM standardize_codes (table_name => 'batch_ii_glasses', column_name => 'code');
SELECT * FROM standardize_codes (table_name => 'batch_ii_other', column_name => 'code');
SELECT * FROM standardize_codes (table_name => 'batch_ii_otherproducts', column_name => 'code');
SELECT * FROM standardize_codes (table_name => 'batch_ii_services', column_name => 'code');



-- --------------------------------------------------------------------------------------------------------------------
--    Create save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save10_contacts_inventory;
DROP TABLE IF EXISTS save10_frame_inventory;
DROP TABLE IF EXISTS save10_framebrandcategory;
DROP TABLE IF EXISTS save10_framebrandcategory_key;

DROP TABLE IF EXISTS save10_batch_frame_sales;
DROP TABLE IF EXISTS save10_batch_ii_adhoc;
DROP TABLE IF EXISTS save10_batch_ii_contacts;
DROP TABLE IF EXISTS save10_batch_ii_glasses;
DROP TABLE IF EXISTS save10_batch_ii_other;
DROP TABLE IF EXISTS save10_batch_ii_otherproducts;
DROP TABLE IF EXISTS save10_batch_ii_services;
DROP TABLE IF EXISTS save10_batch_invoices;
DROP TABLE IF EXISTS save10_batch_weekly_inventory;


CREATE TABLE save10_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save10_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save10_framebrandcategory AS TABLE framebrandcategory;
CREATE TABLE save10_framebrandcategory_key AS TABLE framebrandcategory_key;

CREATE TABLE save10_batch_frame_sales AS TABLE batch_frame_sales;
CREATE TABLE save10_batch_ii_adhoc AS TABLE batch_ii_adhoc;
CREATE TABLE save10_batch_ii_contacts AS TABLE batch_ii_contacts;
CREATE TABLE save10_batch_ii_glasses AS TABLE batch_ii_glasses;
CREATE TABLE save10_batch_ii_other AS TABLE batch_ii_other;
CREATE TABLE save10_batch_ii_otherproducts AS TABLE batch_ii_otherproducts;
CREATE TABLE save10_batch_ii_services AS TABLE batch_ii_services;
CREATE TABLE save10_batch_invoices AS TABLE batch_invoices;
CREATE TABLE save10_batch_weekly_inventory AS TABLE batch_weekly_inventory;