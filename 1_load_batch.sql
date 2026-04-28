
/*
-----------------------------------------------------------------------------------------------------------------------
        1. LOAD BATCH
            
        Create tables for source batch data
        Load data from files
        Simple data type conversions
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--   Load Static Data
-- --------------------------------------------------------------------------------------------------------------------

-- Make a custom function for loading static table data

CREATE OR REPLACE FUNCTION load_static(file_name VARCHAR, table_name VARCHAR)
RETURNS VARCHAR
LANGUAGE plpgsql
AS

$$

DECLARE
    s TEXT;

BEGIN

    s :=  format('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\' + file_name%2$I + ''' DELIMITER '','' CSV HEADER', 
                table_name, 
                file_name);

        RAISE INFO '%', s;
        EXECUTE s;

END;

$$;

SELECT * FROM load_static (file_name => 'FrameInventory.csv', table_name => 'frame_inventory');
SELECT * FROM load_static (file_name => 'ContactsInventory.csv', table_name => 'contacts_inventory');



COPY frame_sales FROM 'C:\Users\Public\Documents\Optical-Data\FrameSales-FullCombined.csv' delimiter ',' csv header;
COPY invoiceitems_adhoc FROM 'C:\Users\Public\Documents\Optical-Data\InvoiceItems-Adhoc.csv' delimiter ',' csv header;

/*
        \COPY invoiceitems_other FROM 'F:/OpticalSales/Import-CSV/InvoiceItems-Other.csv' DELIMITER ',' CSV HEADER;
        \COPY invoiceitems_products FROM 'F:/OpticalSales/Import-CSV/InvoiceItems-Products.csv' DELIMITER ',' CSV HEADER;
        \COPY invoiceitems_services FROM 'F:/OpticalSales/Import-CSV/InvoiceItems-Services.csv' DELIMITER ',' CSV HEADER;
        \COPY invoices FROM 'F:/OpticalSales/Import-CSV/Invoices.csv' DELIMITER ',' CSV HEADER;
        \COPY weekly_inventory FROM 'F:/OpticalSales/Import-CSV/WeeklyInventory-FullCombined.csv' DELIMITER ',' CSV HEADER;
*/


-- --------------------------------------------------------------------------------------------------------------------
--   Configure columns & data types
-- --------------------------------------------------------------------------------------------------------------------

--  Frame Sales

ALTER TABLE frame_sales RENAME COLUMN post_date TO post_date_source;
ALTER TABLE frame_sales ADD COLUMN post_date DATE;
UPDATE frame_sales SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE frame_sales DROP COLUMN post_date_source;

ALTER TABLE frame_sales DROP COLUMN collection;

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

ALTER TABLE frame_sales DROP COLUMN upc;
ALTER TABLE frame_sales DROP COLUMN sku;

ALTER TABLE frame_sales RENAME COLUMN gross TO retail_var;
ALTER TABLE frame_sales ADD COLUMN retail NUMERIC(7, 2);
UPDATE frame_sales SET retail_var = REPLACE(retail_var, '$', '');
UPDATE frame_sales SET retail_var = REPLACE(retail_var, ',', '');
UPDATE frame_sales SET retail = CAST(retail_var AS numeric);
ALTER TABLE frame_sales DROP COLUMN retail_var;

UPDATE frame_sales
SET retail = retail / qty_sold
WHERE qty_sold > 1;

ALTER TABLE frame_sales DROP COLUMN discount;
ALTER TABLE frame_sales DROP COLUMN tax;
ALTER TABLE frame_sales DROP COLUMN adjustments;
ALTER TABLE frame_sales DROP COLUMN net_sales;
ALTER TABLE frame_sales DROP COLUMN actual_cost;

ALTER TABLE frame_sales RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE frame_sales ADD COLUMN wholesale NUMERIC(7, 2);
UPDATE frame_sales SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE frame_sales SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE frame_sales SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE frame_sales DROP COLUMN wholesale_var;

UPDATE frame_sales
SET wholesale = wholesale / qty_sold
WHERE qty_sold > 1;

ALTER TABLE frame_sales RENAME COLUMN avg_age TO avg_age_var;
ALTER TABLE frame_sales ADD COLUMN avg_age REAL;
UPDATE frame_sales SET avg_age_var = REPLACE(avg_age_var, ',', '');
UPDATE frame_sales SET avg_age_var = REPLACE(avg_age_var, '.00', '');
UPDATE frame_sales SET avg_age = CAST(avg_age_var AS real);
ALTER TABLE frame_sales DROP COLUMN avg_age_var;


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


-- Invoice Items - Other

ALTER TABLE invoiceitems_other RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE invoiceitems_other ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE invoiceitems_other SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE invoiceitems_other SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE invoiceitems_other SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN unit_price_var;

ALTER TABLE invoiceitems_other RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE invoiceitems_other ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE invoiceitems_other SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE invoiceitems_other SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE invoiceitems_other SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN extended_price_var;

ALTER TABLE invoiceitems_other RENAME COLUMN discounts TO discounts_var;
ALTER TABLE invoiceitems_other ADD COLUMN discounts NUMERIC(7, 2);
UPDATE invoiceitems_other SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE invoiceitems_other SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE invoiceitems_other SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN discounts_var;

ALTER TABLE invoiceitems_other RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE invoiceitems_other ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE invoiceitems_other SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE invoiceitems_other SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE invoiceitems_other SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN adjustments_var;

ALTER TABLE invoiceitems_other RENAME COLUMN balance TO balance_var;
ALTER TABLE invoiceitems_other ADD COLUMN balance NUMERIC(7, 2);
UPDATE invoiceitems_other SET balance_var = REPLACE(balance_var, '$', '');
UPDATE invoiceitems_other SET balance_var = REPLACE(balance_var, ',', '');
UPDATE invoiceitems_other SET balance = CAST(balance_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN balance_var;


-- Invoice Items - Products

ALTER TABLE invoiceitems_products RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE invoiceitems_products ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE invoiceitems_products SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE invoiceitems_products SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE invoiceitems_products SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN unit_price_var;

ALTER TABLE invoiceitems_products RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE invoiceitems_products ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE invoiceitems_products SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE invoiceitems_products SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE invoiceitems_products SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN extended_price_var;

ALTER TABLE invoiceitems_products RENAME COLUMN discounts TO discounts_var;
ALTER TABLE invoiceitems_products ADD COLUMN discounts NUMERIC(7, 2);
UPDATE invoiceitems_products SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE invoiceitems_products SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE invoiceitems_products SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN discounts_var;

ALTER TABLE invoiceitems_products RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE invoiceitems_products ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE invoiceitems_products SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE invoiceitems_products SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE invoiceitems_products SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN adjustments_var;

ALTER TABLE invoiceitems_products RENAME COLUMN balance TO balance_var;
ALTER TABLE invoiceitems_products ADD COLUMN balance NUMERIC(7, 2);
UPDATE invoiceitems_products SET balance_var = REPLACE(balance_var, '$', '');
UPDATE invoiceitems_products SET balance_var = REPLACE(balance_var, ',', '');
UPDATE invoiceitems_products SET balance = CAST(balance_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN balance_var;

ALTER TABLE invoiceitems_products RENAME COLUMN retail TO retail_var;
ALTER TABLE invoiceitems_products ADD COLUMN retail NUMERIC(7, 2);
UPDATE invoiceitems_products SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoiceitems_products SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoiceitems_products SET retail = CAST(retail_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN retail_var;

ALTER TABLE invoiceitems_products RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE invoiceitems_products ADD COLUMN wholesale NUMERIC(7, 2);
UPDATE invoiceitems_products SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE invoiceitems_products SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE invoiceitems_products SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN wholesale_var;


--  Invoice Items - Services

ALTER TABLE invoiceitems_services RENAME COLUMN retail TO retail_var;
ALTER TABLE invoiceitems_services ADD COLUMN retail NUMERIC(7, 2);
UPDATE invoiceitems_services SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoiceitems_services SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoiceitems_services SET retail = CAST(retail_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN retail_var;

ALTER TABLE invoiceitems_services RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE invoiceitems_services ADD COLUMN unit_price NUMERIC(7, 2);
UPDATE invoiceitems_services SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE invoiceitems_services SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE invoiceitems_services SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN unit_price_var;

ALTER TABLE invoiceitems_services RENAME COLUMN extended_price TO extended_price_var;
ALTER TABLE invoiceitems_services ADD COLUMN extended_price NUMERIC(7, 2);
UPDATE invoiceitems_services SET extended_price_var = REPLACE(extended_price_var, '$', '');
UPDATE invoiceitems_services SET extended_price_var = REPLACE(extended_price_var, ',', '');
UPDATE invoiceitems_services SET extended_price = CAST(extended_price_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN extended_price_var;

ALTER TABLE invoiceitems_services RENAME COLUMN discounts TO discounts_var;
ALTER TABLE invoiceitems_services ADD COLUMN discounts NUMERIC(7, 2);
UPDATE invoiceitems_services SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE invoiceitems_services SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE invoiceitems_services SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN discounts_var;

ALTER TABLE invoiceitems_services RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE invoiceitems_services ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE invoiceitems_services SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE invoiceitems_services SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE invoiceitems_services SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN adjustments_var;

ALTER TABLE invoiceitems_services RENAME COLUMN balance TO balance_var;
ALTER TABLE invoiceitems_services ADD COLUMN balance NUMERIC(7, 2);
UPDATE invoiceitems_services SET balance_var = REPLACE(balance_var, '$', '');
UPDATE invoiceitems_services SET balance_var = REPLACE(balance_var, ',', '');
UPDATE invoiceitems_services SET balance = CAST(balance_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN balance_var;


--  Invoices

ALTER TABLE invoices RENAME COLUMN subtotal TO subtotal_var;
ALTER TABLE invoices ADD COLUMN subtotal NUMERIC(7, 2);
UPDATE invoices SET subtotal_var = REPLACE(subtotal_var, '$', '');
UPDATE invoices SET subtotal_var = REPLACE(subtotal_var, ',', '');
UPDATE invoices SET subtotal = CAST(subtotal_var AS numeric);
ALTER TABLE invoices DROP COLUMN subtotal_var;

ALTER TABLE invoices RENAME COLUMN discounts TO discounts_var;
ALTER TABLE invoices ADD COLUMN discounts NUMERIC(7, 2);
UPDATE invoices SET discounts_var = REPLACE(discounts_var, '$', '');
UPDATE invoices SET discounts_var = REPLACE(discounts_var, ',', '');
UPDATE invoices SET discounts = CAST(discounts_var AS numeric);
ALTER TABLE invoices DROP COLUMN discounts_var;

ALTER TABLE invoices RENAME COLUMN total TO total_var;
ALTER TABLE invoices ADD COLUMN total NUMERIC(7, 2);
UPDATE invoices SET total_var = REPLACE(total_var, '$', '');
UPDATE invoices SET total_var = REPLACE(total_var, ',', '');
UPDATE invoices SET total = CAST(total_var AS numeric);
ALTER TABLE invoices DROP COLUMN total_var;

ALTER TABLE invoices RENAME COLUMN adjustments TO adjustments_var;
ALTER TABLE invoices ADD COLUMN adjustments NUMERIC(7, 2);
UPDATE invoices SET adjustments_var = REPLACE(adjustments_var, '$', '');
UPDATE invoices SET adjustments_var = REPLACE(adjustments_var, ',', '');
UPDATE invoices SET adjustments = CAST(adjustments_var AS numeric);
ALTER TABLE invoices DROP COLUMN adjustments_var;

ALTER TABLE invoices RENAME COLUMN paid_amount TO paid_amount_var;
ALTER TABLE invoices ADD COLUMN paid_amount NUMERIC(7, 2);
UPDATE invoices SET paid_amount_var = REPLACE(paid_amount_var, '$', '');
UPDATE invoices SET paid_amount_var = REPLACE(paid_amount_var, ',', '');
UPDATE invoices SET paid_amount = CAST(paid_amount_var AS numeric);
ALTER TABLE invoices DROP COLUMN paid_amount_var;

ALTER TABLE invoices DROP COLUMN tax;


--  Weekly Inventory

ALTER TABLE weekly_inventory RENAME COLUMN eye TO eye_var;
ALTER TABLE weekly_inventory ADD COLUMN eye SMALLINT;
UPDATE weekly_inventory SET eye = ROUND(eye_var);
ALTER TABLE weekly_inventory DROP COLUMN eye_var;

ALTER TABLE weekly_inventory RENAME COLUMN bridge TO bridge_var;
ALTER TABLE weekly_inventory ADD COLUMN bridge SMALLINT;
UPDATE weekly_inventory SET bridge = ROUND(bridge_var);
ALTER TABLE weekly_inventory DROP COLUMN bridge_var;

ALTER TABLE weekly_inventory RENAME COLUMN temple TO temple_var;
ALTER TABLE weekly_inventory ADD COLUMN temple SMALLINT;
UPDATE weekly_inventory SET temple = ROUND(temple_var);
ALTER TABLE weekly_inventory DROP COLUMN temple_var;

ALTER TABLE weekly_inventory RENAME COLUMN post_date TO post_date_source;
ALTER TABLE weekly_inventory ADD COLUMN post_date DATE;
UPDATE weekly_inventory SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                        SUBSTRING(post_date_source, 6, 2),
                                        RIGHT(post_date_source, 2))
                                                 AS DATE);
ALTER TABLE weekly_inventory DROP COLUMN post_date_source;

ALTER TABLE weekly_inventory RENAME COLUMN retail TO retail_var;
ALTER TABLE weekly_inventory ADD COLUMN retail NUMERIC(7, 2);
UPDATE weekly_inventory SET retail_var = REPLACE(retail_var, '$', '');
UPDATE weekly_inventory SET retail_var = REPLACE(retail_var, ',', '');
UPDATE weekly_inventory SET retail = CAST(retail_var AS numeric);
ALTER TABLE weekly_inventory DROP COLUMN retail_var;

ALTER TABLE weekly_inventory RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE weekly_inventory ADD COLUMN wholesale NUMERIC(7, 2);
UPDATE weekly_inventory SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE weekly_inventory SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE weekly_inventory SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE weekly_inventory DROP COLUMN wholesale_var;

ALTER TABLE weekly_inventory DROP COLUMN collection;
ALTER TABLE weekly_inventory DROP COLUMN description;
ALTER TABLE weekly_inventory DROP COLUMN upc;
ALTER TABLE weekly_inventory DROP COLUMN sku;
ALTER TABLE weekly_inventory DROP COLUMN blank_col;


-- --------------------------------------------------------------------------------------------------------------------
--  Create save point before moving on to the next step.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save1_contacts_inventory;
DROP TABLE IF EXISTS save1_frame_sales;
DROP TABLE IF EXISTS save1_frame_inventory;
DROP TABLE IF EXISTS save1_invoiceitems_other;
DROP TABLE IF EXISTS save1_invoiceitems_products;
DROP TABLE IF EXISTS save1_invoiceitems_services;
DROP TABLE IF EXISTS save1_invoices;
DROP TABLE IF EXISTS save1_weekly_inventory;

CREATE TABLE save1_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save1_frame_sales AS TABLE frame_sales;
CREATE TABLE save1_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save1_invoiceitems_other AS TABLE invoiceitems_other;
CREATE TABLE save1_invoiceitems_products AS TABLE invoiceitems_products;
CREATE TABLE save1_invoiceitems_services AS TABLE invoiceitems_services;
CREATE TABLE save1_invoices AS TABLE invoices;
CREATE TABLE save1_weekly_inventory AS TABLE weekly_inventory;