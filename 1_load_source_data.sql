
/*
-----------------------------------------------------------------------------------------------------------------------
        1. LOAD SOURCE DATA
            
        Load the data from CSV files and convert the columns into more usable data types.
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--   Import CSV data
-- --------------------------------------------------------------------------------------------------------------------
	
-- Uset these commands via psql in gitbash or similar terminal to load the data from csv files to the database.

/*

\COPY frame_sales FROM 'F:/OpticalSales/Import-CSV/FrameSales-FullCombined.csv' DELIMITER ',' CSV HEADER;
\COPY inventory FROM 'F:/OpticalSales/Import-CSV/Inventory.csv' DELIMITER ',' CSV HEADER;
\COPY invoiceitems_other FROM 'F:/OpticalSales/Import-CSV/InvoiceItems-Other.csv' DELIMITER ',' CSV HEADER;
\COPY invoiceitems_products FROM 'F:/OpticalSales/Import-CSV/InvoiceItems-Products.csv' DELIMITER ',' CSV HEADER;
\COPY invoiceitems_services FROM 'F:/OpticalSales/Import-CSV/InvoiceItems-Services.csv' DELIMITER ',' CSV HEADER;
\COPY invoices FROM 'F:/OpticalSales/Import-CSV/Invoices-22-24.csv' DELIMITER ',' CSV HEADER;

*/

-- --------------------------------------------------------------------------------------------------------------------
--   Configure columns & data types
-- --------------------------------------------------------------------------------------------------------------------

/*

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

ALTER TABLE frame_sales DROP COLUMN blank_col;

*/

-- Invoice Items - Products

ALTER TABLE invoiceitems_products RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_unit_price NUMERIC(7, 2);
UPDATE invoiceitems_products SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoiceitems_products SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoiceitems_products SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_unit_price_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_extended_price NUMERIC(7, 2);
UPDATE invoiceitems_products SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoiceitems_products SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoiceitems_products SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_extended_price_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_discounts NUMERIC(7, 2);
UPDATE invoiceitems_products SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoiceitems_products SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoiceitems_products SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_discounts_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_adjustments NUMERIC(7, 2);
UPDATE invoiceitems_products SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoiceitems_products SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoiceitems_products SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_adjustments_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_balance NUMERIC(7, 2);
UPDATE invoiceitems_products SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoiceitems_products SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoiceitems_products SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_balance_var;

ALTER TABLE invoiceitems_products RENAME COLUMN product_retail TO retail_var;
ALTER TABLE invoiceitems_products ADD COLUMN product_retail NUMERIC(7, 2);
UPDATE invoiceitems_products SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoiceitems_products SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoiceitems_products SET product_retail = CAST(retail_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN retail_var;

ALTER TABLE invoiceitems_products RENAME COLUMN product_wholesale TO wholesale_var;
ALTER TABLE invoiceitems_products ADD COLUMN product_wholesale NUMERIC(7, 2);
UPDATE invoiceitems_products SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE invoiceitems_products SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE invoiceitems_products SET product_wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN wholesale_var;


--  Invoice Items - Services

ALTER TABLE invoiceitems_services RENAME COLUMN service_retail TO retail_var;
ALTER TABLE invoiceitems_services ADD COLUMN service_retail NUMERIC(7, 2);
UPDATE invoiceitems_services SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoiceitems_services SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoiceitems_services SET service_retail = CAST(retail_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN retail_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_unit_price NUMERIC(7, 2);
UPDATE invoiceitems_services SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoiceitems_services SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoiceitems_services SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_unit_price_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_extended_price NUMERIC(7, 2);
UPDATE invoiceitems_services SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoiceitems_services SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoiceitems_services SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_extended_price_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_discounts NUMERIC(7, 2);
UPDATE invoiceitems_services SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoiceitems_services SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoiceitems_services SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_discounts_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_adjustments NUMERIC(7, 2);
UPDATE invoiceitems_services SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoiceitems_services SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoiceitems_services SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_adjustments_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_balance NUMERIC(7, 2);
UPDATE invoiceitems_services SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoiceitems_services SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoiceitems_services SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_balance_var;


--  Invoices

ALTER TABLE invoices RENAME COLUMN invoice_subtotal TO invoice_subtotal_var;
ALTER TABLE invoices ADD COLUMN invoice_subtotal NUMERIC(7, 2);
UPDATE invoices SET invoice_subtotal_var = REPLACE(invoice_subtotal_var, '$', '');
UPDATE invoices SET invoice_subtotal_var = REPLACE(invoice_subtotal_var, ',', '');
UPDATE invoices SET invoice_subtotal = CAST(invoice_subtotal_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_subtotal_var;

ALTER TABLE invoices RENAME COLUMN invoice_discounts TO invoice_discounts_var;
ALTER TABLE invoices ADD COLUMN invoice_discounts NUMERIC(7, 2);
UPDATE invoices SET invoice_discounts_var = REPLACE(invoice_discounts_var, '$', '');
UPDATE invoices SET invoice_discounts_var = REPLACE(invoice_discounts_var, ',', '');
UPDATE invoices SET invoice_discounts = CAST(invoice_discounts_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_discounts_var;

ALTER TABLE invoices RENAME COLUMN invoice_total TO invoice_total_var;
ALTER TABLE invoices ADD COLUMN invoice_total NUMERIC(7, 2);
UPDATE invoices SET invoice_total_var = REPLACE(invoice_total_var, '$', '');
UPDATE invoices SET invoice_total_var = REPLACE(invoice_total_var, ',', '');
UPDATE invoices SET invoice_total = CAST(invoice_total_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_total_var;

ALTER TABLE invoices RENAME COLUMN invoice_adjustments TO invoice_adjustments_var;
ALTER TABLE invoices ADD COLUMN invoice_adjustments NUMERIC(7, 2);
UPDATE invoices SET invoice_adjustments_var = REPLACE(invoice_adjustments_var, '$', '');
UPDATE invoices SET invoice_adjustments_var = REPLACE(invoice_adjustments_var, ',', '');
UPDATE invoices SET invoice_adjustments = CAST(invoice_adjustments_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_adjustments_var;

ALTER TABLE invoices RENAME COLUMN invoice_paidamount TO invoice_paidamount_var;
ALTER TABLE invoices ADD COLUMN invoice_paidamount NUMERIC(7, 2);
UPDATE invoices SET invoice_paidamount_var = REPLACE(invoice_paidamount_var, '$', '');
UPDATE invoices SET invoice_paidamount_var = REPLACE(invoice_paidamount_var, ',', '');
UPDATE invoices SET invoice_paidamount = CAST(invoice_paidamount_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_paidamount_var;

