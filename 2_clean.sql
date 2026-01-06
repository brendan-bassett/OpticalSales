
/*
-----------------------------------------------------------------------------------------------------------------------
        2. CLEAN
            
        Clean up the data in ways other than simple column conversion.
-----------------------------------------------------------------------------------------------------------------------
*/

-- --------------------------------------------------------------------------------------------------------------------
--   Clean up null values
-- --------------------------------------------------------------------------------------------------------------------

UPDATE invoiceitems_other
SET patient_id = 999999999999
WHERE patient_id IS NULL;

UPDATE invoiceitems_products
SET patient_id = 999999999999
WHERE patient_id IS NULL;

UPDATE invoiceitems_services 
SET patient_id = 999999999999
WHERE patient_id IS NULL;

UPDATE invoices 
SET patient_id = 999999999999
WHERE patient_id IS NULL;

UPDATE invoice_exams
SET patient_id = 999999999999
WHERE patient_id IS NULL;

UPDATE invoice_frames
SET patient_id = 999999999999
WHERE patient_id IS NULL;


UPDATE invoiceitems_products iip 
SET product_brand = cb.brandname_new
FROM conversion_brands cb 
WHERE product_brand IS NULL
    AND cb.brandname_og = iip.product_manufacturer;
    
UPDATE invoiceitems_products iip 
SET product_brand = 'Readers'
FROM conversion_brands cb 
WHERE product_brand IS NULL
    AND iip.product_model = 'Clic Reader';


-- --------------------------------------------------------------------------------------------------------------------
--   Create primary keys for every table
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE invoiceitems_products ADD COLUMN invoiceitem_id INTEGER;
ALTER TABLE invoiceitems_other ADD COLUMN invoiceitem_id INTEGER;
ALTER TABLE invoiceitems_services ADD COLUMN invoiceitem_id INTEGER;

DROP SEQUENCE IF EXISTS invoiceitem_id_sequence;

CREATE SEQUENCE invoiceitem_id_sequence
START 1;

UPDATE invoiceitems_other
SET invoiceitem_id = nextval('invoiceitem_id_sequence');

UPDATE invoiceitems_products
SET invoiceitem_id = nextval('invoiceitem_id_sequence');

UPDATE invoiceitems_services
SET invoiceitem_id = nextval('invoiceitem_id_sequence');

ALTER TABLE invoiceitems_products ADD PRIMARY KEY (invoiceitem_id);
ALTER TABLE invoiceitems_other ADD PRIMARY KEY (invoiceitem_id);
ALTER TABLE invoiceitems_services ADD PRIMARY KEY (invoiceitem_id);

DROP SEQUENCE invoiceitem_id_sequence;


ALTER TABLE inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE frame_sales ADD COLUMN framesale_id SERIAL PRIMARY KEY;
ALTER TABLE invoice_exams ADD COLUMN invoiceexam_id SERIAL PRIMARY KEY;
ALTER TABLE invoice_frames ADD COLUMN invoiceframe_id SERIAL PRIMARY KEY;


-- --------------------------------------------------------------------------------------------------------------------
--   Identify which items & invoices are related to employee accounts
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE invoiceitems_products ADD COLUMN is_employee BOOLEAN;
ALTER TABLE invoiceitems_other ADD COLUMN is_employee BOOLEAN;
ALTER TABLE invoiceitems_services ADD COLUMN is_employee BOOLEAN;
ALTER TABLE invoices ADD COLUMN is_employee BOOLEAN;
ALTER TABLE invoice_exams ADD COLUMN is_employee BOOLEAN;
ALTER TABLE invoice_frames ADD COLUMN is_employee BOOLEAN;

UPDATE invoiceitems_products SET is_employee = FALSE;
UPDATE invoiceitems_other SET is_employee = FALSE;
UPDATE invoiceitems_services SET is_employee = FALSE;
UPDATE invoices SET is_employee = FALSE;
UPDATE invoice_exams SET is_employee = FALSE;
UPDATE invoice_frames SET is_employee = FALSE;

UPDATE invoiceitems_products iip
SET is_employee = TRUE
FROM employees emp
WHERE iip.patient_id = emp.patient_id;

UPDATE invoiceitems_other iio
SET is_employee = TRUE
FROM employees emp
WHERE iio.patient_id = emp.patient_id;

UPDATE invoiceitems_services iis
SET is_employee = TRUE
FROM employees emp
WHERE iis.patient_id = emp.patient_id;

UPDATE invoices i
SET is_employee = TRUE
FROM employees emp
WHERE i.patient_id = emp.patient_id;

UPDATE invoice_frames if
SET is_employee = TRUE
FROM employees emp
WHERE if.patient_id = emp.patient_id;

UPDATE invoice_frames ie
SET is_employee = TRUE
FROM employees emp
WHERE ie.patient_id = emp.patient_id;


-- --------------------------------------------------------------------------------------------------------------------
--  Add a subtotal "paid" column for each invoice item.
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE invoiceitems_products ADD COLUMN item_paid NUMERIC(6, 2);
ALTER TABLE invoiceitems_other ADD COLUMN item_paid NUMERIC(6, 2);
ALTER TABLE invoiceitems_services ADD COLUMN item_paid NUMERIC(6, 2);

UPDATE invoiceitems_products
SET item_paid = item_unit_price + item_discounts + item_adjustments;

UPDATE invoiceitems_other
SET item_paid = item_unit_price + item_discounts + item_adjustments;

UPDATE invoiceitems_services
SET item_paid = item_unit_price + item_discounts + item_adjustments;


-- --------------------------------------------------------------------------------------------------------------------
--   Change column name for greater clarity
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE frame_sales RENAME COLUMN service_date TO post_date;

-- --------------------------------------------------------------------------------------------------------------------
--   Fix insurance_name from invoiceitems_products that was incorrectly imported as "Insurance Payor Type"
-- --------------------------------------------------------------------------------------------------------------------

UPDATE invoiceitems_products iip
SET insurance_name = invoices.insurance_name
FROM invoices
WHERE iip.invoice_id = invoices.invoice_id;


-- --------------------------------------------------------------------------------------------------------------------
--   Split duplicates within frame_sales.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS frame_sales_dup;
CREATE TABLE frame_sales_dup AS TABLE frame_sales;

DELETE FROM frame_sales_dup
WHERE qty_sold = 1;

INSERT INTO frame_sales (post_date,
                            location,
                            manufacturer,
                            brand,
                            model,
                            color,
                            color_code,
                            inventory_id,
                            qty_sold,
                            eye,
                            bridge,
                            temple,
                            retail,
                            wholesale,
                            avg_age)
SELECT post_date,
    location,
    manufacturer,
    brand,
    model,
    color,
    color_code,
    inventory_id,
    qty_sold,
    eye,
    bridge,
    temple,
    retail,
    wholesale,
    avg_age
FROM frame_sales_dup;

ALTER TABLE frame_sales DROP COLUMN qty_sold;

DROP TABLE IF EXISTS frame_sales_dup;
