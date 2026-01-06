
/*
-----------------------------------------------------------------------------------------------------------------------
        1. LOAD
            
        Load the data from CSV files and convert the columns into more usable data types.
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--   Import CSV data
-- --------------------------------------------------------------------------------------------------------------------
	
-- Uset these commands via psql in gitbash or similar terminal to load the data from csv files to the database.

/*

\COPY frame_sales FROM 'F:/OpticalSales/Import-2025-12-25/FrameSales-22-24.csv' DELIMITER ',' CSV HEADER;
\COPY invoice_exams FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceExams-22-24.csv' DELIMITER ',' CSV HEADER;
\COPY invoice_frames FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceFrames-22-24.csv' DELIMITER ',' CSV HEADER;
\COPY inventory FROM 'F:/OpticalSales/Import-2025-12-25/Inventory.csv' DELIMITER ',' CSV HEADER;
\COPY invoiceitems_other FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceItems-Other.csv' DELIMITER ',' CSV HEADER;
\COPY invoiceitems_products FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceItems-Products.csv' DELIMITER ',' CSV HEADER;
\COPY invoiceitems_services FROM 'F:/OpticalSales/Import-2025-12-25/InvoiceItems-Services.csv' DELIMITER ',' CSV HEADER;
\COPY invoices FROM 'F:/OpticalSales/Import-2025-12-25/Invoices-22-24.csv' DELIMITER ',' CSV HEADER;

*/

-- --------------------------------------------------------------------------------------------------------------------
--   Configure columns & data types
-- --------------------------------------------------------------------------------------------------------------------

--  Frame Sales

ALTER TABLE frame_sales DROP COLUMN wholesale2;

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

ALTER TABLE frame_sales RENAME COLUMN retail TO retail_var;
ALTER TABLE frame_sales ADD COLUMN retail NUMERIC(6, 2);
UPDATE frame_sales SET retail_var = REPLACE(retail_var, '$', '');
UPDATE frame_sales SET retail_var = REPLACE(retail_var, ',', '');
UPDATE frame_sales SET retail = CAST(retail_var AS numeric);
ALTER TABLE frame_sales DROP COLUMN retail_var;

ALTER TABLE frame_sales RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE frame_sales ADD COLUMN wholesale NUMERIC(6, 2);
UPDATE frame_sales SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE frame_sales SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE frame_sales SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE frame_sales DROP COLUMN wholesale_var;

ALTER TABLE frame_sales RENAME COLUMN avg_age TO avg_age_var;
ALTER TABLE frame_sales ADD COLUMN avg_age REAL;
UPDATE frame_sales SET avg_age_var = REPLACE(avg_age_var, ',', '');
UPDATE frame_sales SET avg_age_var = REPLACE(avg_age_var, '.00', '');
UPDATE frame_sales SET avg_age = CAST(avg_age_var AS real);
ALTER TABLE frame_sales DROP COLUMN avg_age_var;


--  Invoice Exams

ALTER TABLE invoice_exams RENAME COLUMN unit_price TO unit_price_var;
ALTER TABLE invoice_exams ADD COLUMN unit_price NUMERIC(6, 2);
UPDATE invoice_exams SET unit_price_var = REPLACE(unit_price_var, '$', '');
UPDATE invoice_exams SET unit_price_var = REPLACE(unit_price_var, ',', '');
UPDATE invoice_exams SET unit_price = CAST(unit_price_var AS numeric);
ALTER TABLE invoice_exams DROP COLUMN unit_price_var;


--  Invoice Frames

ALTER TABLE invoice_frames RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoice_frames ADD COLUMN item_unit_price NUMERIC(6, 2);
UPDATE invoice_frames SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoice_frames SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoice_frames SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_unit_price_var;

ALTER TABLE invoice_frames RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoice_frames ADD COLUMN item_extended_price NUMERIC(6, 2);
UPDATE invoice_frames SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoice_frames SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoice_frames SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_extended_price_var;

ALTER TABLE invoice_frames RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoice_frames ADD COLUMN item_discounts NUMERIC(6, 2);
UPDATE invoice_frames SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoice_frames SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoice_frames SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_discounts_var;

ALTER TABLE invoice_frames RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoice_frames ADD COLUMN item_adjustments NUMERIC(6, 2);
UPDATE invoice_frames SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoice_frames SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoice_frames SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_adjustments_var;

ALTER TABLE invoice_frames RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoice_frames ADD COLUMN item_balance NUMERIC(6, 2);
UPDATE invoice_frames SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoice_frames SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoice_frames SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN item_balance_var;

ALTER TABLE invoice_frames RENAME COLUMN retail TO retail_var;
ALTER TABLE invoice_frames ADD COLUMN retail NUMERIC(6, 2);
UPDATE invoice_frames SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoice_frames SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoice_frames SET retail = CAST(retail_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN retail_var;

ALTER TABLE invoice_frames RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE invoice_frames ADD COLUMN wholesale NUMERIC(6, 2);
UPDATE invoice_frames SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE invoice_frames SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE invoice_frames SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE invoice_frames DROP COLUMN wholesale_var;


--  Inventory

ALTER TABLE inventory RENAME COLUMN retail TO retail_var;
ALTER TABLE inventory ADD COLUMN retail NUMERIC(6, 2);
UPDATE inventory SET retail_var = REPLACE(retail_var, '$', '');
UPDATE inventory SET retail_var = REPLACE(retail_var, ',', '');
UPDATE inventory SET retail = CAST(retail_var AS numeric);
ALTER TABLE inventory DROP COLUMN retail_var;

ALTER TABLE inventory RENAME COLUMN wholesale TO wholesale_var;
ALTER TABLE inventory ADD COLUMN wholesale NUMERIC(6, 2);
UPDATE inventory SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE inventory SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE inventory SET wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE inventory DROP COLUMN wholesale_var;


ALTER TABLE inventory RENAME COLUMN eye TO eye_var;
ALTER TABLE inventory ADD COLUMN eye SMALLINT;
UPDATE inventory SET eye = ROUND(CAST(eye_var AS REAL));
ALTER TABLE inventory DROP COLUMN eye_var;

ALTER TABLE inventory RENAME COLUMN bridge TO bridge_var;
ALTER TABLE inventory ADD COLUMN bridge SMALLINT;
UPDATE inventory SET bridge = ROUND(CAST(bridge_var AS REAL));
ALTER TABLE inventory DROP COLUMN bridge_var;

ALTER TABLE inventory RENAME COLUMN temple TO temple_var;
ALTER TABLE inventory ADD COLUMN temple SMALLINT;
UPDATE inventory SET temple = ROUND(CAST(temple_var AS REAL));
ALTER TABLE inventory DROP COLUMN temple_var;


--  Invoice Items - Other

ALTER TABLE invoiceitems_other RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_unit_price NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoiceitems_other SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoiceitems_other SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_unit_price_var;

ALTER TABLE invoiceitems_other RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_extended_price NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoiceitems_other SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoiceitems_other SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_extended_price_var;

ALTER TABLE invoiceitems_other RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_discounts NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoiceitems_other SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoiceitems_other SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_discounts_var;

ALTER TABLE invoiceitems_other RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_adjustments NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoiceitems_other SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoiceitems_other SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_adjustments_var;

ALTER TABLE invoiceitems_other RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoiceitems_other ADD COLUMN item_balance NUMERIC(6, 2);
UPDATE invoiceitems_other SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoiceitems_other SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoiceitems_other SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoiceitems_other DROP COLUMN item_balance_var;


-- Invoice Items - Products

ALTER TABLE invoiceitems_products RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_unit_price NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoiceitems_products SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoiceitems_products SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_unit_price_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_extended_price NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoiceitems_products SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoiceitems_products SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_extended_price_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_discounts NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoiceitems_products SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoiceitems_products SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_discounts_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_adjustments NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoiceitems_products SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoiceitems_products SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_adjustments_var;

ALTER TABLE invoiceitems_products RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoiceitems_products ADD COLUMN item_balance NUMERIC(6, 2);
UPDATE invoiceitems_products SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoiceitems_products SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoiceitems_products SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN item_balance_var;

ALTER TABLE invoiceitems_products RENAME COLUMN product_retail TO retail_var;
ALTER TABLE invoiceitems_products ADD COLUMN product_retail NUMERIC(6, 2);
UPDATE invoiceitems_products SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoiceitems_products SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoiceitems_products SET product_retail = CAST(retail_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN retail_var;

ALTER TABLE invoiceitems_products RENAME COLUMN product_wholesale TO wholesale_var;
ALTER TABLE invoiceitems_products ADD COLUMN product_wholesale NUMERIC(6, 2);
UPDATE invoiceitems_products SET wholesale_var = REPLACE(wholesale_var, '$', '');
UPDATE invoiceitems_products SET wholesale_var = REPLACE(wholesale_var, ',', '');
UPDATE invoiceitems_products SET product_wholesale = CAST(wholesale_var AS numeric);
ALTER TABLE invoiceitems_products DROP COLUMN wholesale_var;


--  Invoice Items - Services

ALTER TABLE invoiceitems_services RENAME COLUMN service_retail TO retail_var;
ALTER TABLE invoiceitems_services ADD COLUMN service_retail NUMERIC(6, 2);
UPDATE invoiceitems_services SET retail_var = REPLACE(retail_var, '$', '');
UPDATE invoiceitems_services SET retail_var = REPLACE(retail_var, ',', '');
UPDATE invoiceitems_services SET service_retail = CAST(retail_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN retail_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_unit_price TO item_unit_price_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_unit_price NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_unit_price_var = REPLACE(item_unit_price_var, '$', '');
UPDATE invoiceitems_services SET item_unit_price_var = REPLACE(item_unit_price_var, ',', '');
UPDATE invoiceitems_services SET item_unit_price = CAST(item_unit_price_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_unit_price_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_extended_price TO item_extended_price_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_extended_price NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_extended_price_var = REPLACE(item_extended_price_var, '$', '');
UPDATE invoiceitems_services SET item_extended_price_var = REPLACE(item_extended_price_var, ',', '');
UPDATE invoiceitems_services SET item_extended_price = CAST(item_extended_price_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_extended_price_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_discounts TO item_discounts_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_discounts NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_discounts_var = REPLACE(item_discounts_var, '$', '');
UPDATE invoiceitems_services SET item_discounts_var = REPLACE(item_discounts_var, ',', '');
UPDATE invoiceitems_services SET item_discounts = CAST(item_discounts_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_discounts_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_adjustments TO item_adjustments_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_adjustments NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_adjustments_var = REPLACE(item_adjustments_var, '$', '');
UPDATE invoiceitems_services SET item_adjustments_var = REPLACE(item_adjustments_var, ',', '');
UPDATE invoiceitems_services SET item_adjustments = CAST(item_adjustments_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_adjustments_var;

ALTER TABLE invoiceitems_services RENAME COLUMN item_balance TO item_balance_var;
ALTER TABLE invoiceitems_services ADD COLUMN item_balance NUMERIC(6, 2);
UPDATE invoiceitems_services SET item_balance_var = REPLACE(item_balance_var, '$', '');
UPDATE invoiceitems_services SET item_balance_var = REPLACE(item_balance_var, ',', '');
UPDATE invoiceitems_services SET item_balance = CAST(item_balance_var AS numeric);
ALTER TABLE invoiceitems_services DROP COLUMN item_balance_var;


--  Invoices

ALTER TABLE invoices RENAME COLUMN invoice_subtotal TO invoice_subtotal_var;
ALTER TABLE invoices ADD COLUMN invoice_subtotal NUMERIC(6, 2);
UPDATE invoices SET invoice_subtotal_var = REPLACE(invoice_subtotal_var, '$', '');
UPDATE invoices SET invoice_subtotal_var = REPLACE(invoice_subtotal_var, ',', '');
UPDATE invoices SET invoice_subtotal = CAST(invoice_subtotal_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_subtotal_var;

ALTER TABLE invoices RENAME COLUMN invoice_discounts TO invoice_discounts_var;
ALTER TABLE invoices ADD COLUMN invoice_discounts NUMERIC(6, 2);
UPDATE invoices SET invoice_discounts_var = REPLACE(invoice_discounts_var, '$', '');
UPDATE invoices SET invoice_discounts_var = REPLACE(invoice_discounts_var, ',', '');
UPDATE invoices SET invoice_discounts = CAST(invoice_discounts_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_discounts_var;

ALTER TABLE invoices RENAME COLUMN invoice_total TO invoice_total_var;
ALTER TABLE invoices ADD COLUMN invoice_total NUMERIC(6, 2);
UPDATE invoices SET invoice_total_var = REPLACE(invoice_total_var, '$', '');
UPDATE invoices SET invoice_total_var = REPLACE(invoice_total_var, ',', '');
UPDATE invoices SET invoice_total = CAST(invoice_total_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_total_var;

ALTER TABLE invoices RENAME COLUMN invoice_adjustments TO invoice_adjustments_var;
ALTER TABLE invoices ADD COLUMN invoice_adjustments NUMERIC(6, 2);
UPDATE invoices SET invoice_adjustments_var = REPLACE(invoice_adjustments_var, '$', '');
UPDATE invoices SET invoice_adjustments_var = REPLACE(invoice_adjustments_var, ',', '');
UPDATE invoices SET invoice_adjustments = CAST(invoice_adjustments_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_adjustments_var;

ALTER TABLE invoices RENAME COLUMN invoice_paidamount TO invoice_paidamount_var;
ALTER TABLE invoices ADD COLUMN invoice_paidamount NUMERIC(6, 2);
UPDATE invoices SET invoice_paidamount_var = REPLACE(invoice_paidamount_var, '$', '');
UPDATE invoices SET invoice_paidamount_var = REPLACE(invoice_paidamount_var, ',', '');
UPDATE invoices SET invoice_paidamount = CAST(invoice_paidamount_var AS numeric);
ALTER TABLE invoices DROP COLUMN invoice_paidamount_var;

