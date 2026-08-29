
/*
-----------------------------------------------------------------------------------------------------------------------
        2.1 IDENTIFY FRAME ORDERS
            
       Group the invoice items that represent individual frame orders. Then identify the inventory item that 
        corresponds to each order.
-----------------------------------------------------------------------------------------------------------------------
*/

/*

-- --------------------------------------------------------------------------------------------------------------------
--    Create a save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save20_contacts_inventory;
DROP TABLE IF EXISTS save20_frame_inventory;
DROP TABLE IF EXISTS save20_frame_sales;
DROP TABLE IF EXISTS save20_weekly_inventory;

DROP TABLE IF EXISTS save20_framebrandcategory;
DROP TABLE IF EXISTS save20_framebrandcategory_key;

DROP TABLE IF EXISTS save20_employees;
DROP TABLE IF EXISTS save20_patients;
DROP TABLE IF EXISTS save20_providers;

DROP TABLE IF EXISTS save20_ii_adhoc;
DROP TABLE IF EXISTS save20_ii_contacts;
DROP TABLE IF EXISTS save20_ii_frames;
DROP TABLE IF EXISTS save20_ii_lenses;
DROP TABLE IF EXISTS save20_ii_other;
DROP TABLE IF EXISTS save20_ii_otherproducts;
DROP TABLE IF EXISTS save20_ii_services;
DROP TABLE IF EXISTS save20_invoices;


CREATE TABLE save20_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save20_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save20_frame_sales AS TABLE frame_sales;
CREATE TABLE save20_weekly_inventory AS TABLE weekly_inventory;

CREATE TABLE save20_framebrandcategory AS TABLE framebrandcategory;
CREATE TABLE save20_framebrandcategory_key AS TABLE framebrandcategory_key;

CREATE TABLE save20_employees AS TABLE employees;
CREATE TABLE save20_patients AS TABLE patients;
CREATE TABLE save20_providers AS TABLE providers;

CREATE TABLE save20_ii_adhoc AS TABLE ii_adhoc;
CREATE TABLE save20_ii_contacts AS TABLE ii_contacts;
CREATE TABLE save20_ii_frames AS TABLE ii_frames;
CREATE TABLE save20_ii_lenses AS TABLE ii_lenses;
CREATE TABLE save20_ii_other AS TABLE ii_other;
CREATE TABLE save20_ii_otherproducts AS TABLE ii_otherproducts;
CREATE TABLE save20_ii_services AS TABLE ii_services;
CREATE TABLE save20_invoices AS TABLE invoices;

*/

-- --------------------------------------------------------------------------------------------------------------------
--  LOAD from save point.
-- --------------------------------------------------------------------------------------------------------------------


DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS frame_inventory;
DROP TABLE IF EXISTS frame_sales;
DROP TABLE IF EXISTS weekly_inventory;

DROP TABLE IF EXISTS framebrandcategory;
DROP TABLE IF EXISTS framebrandcategory_key;

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS providers;

DROP TABLE IF EXISTS ii_adhoc;
DROP TABLE IF EXISTS ii_contacts;
DROP TABLE IF EXISTS ii_frames;
DROP TABLE IF EXISTS ii_lenses;
DROP TABLE IF EXISTS ii_other;
DROP TABLE IF EXISTS ii_otherproducts;
DROP TABLE IF EXISTS ii_services;
DROP TABLE IF EXISTS invoices;


CREATE TABLE contacts_inventory AS TABLE save20_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save20_frame_inventory;
CREATE TABLE frame_sales AS TABLE save20_frame_sales;
CREATE TABLE weekly_inventory AS TABLE save20_weekly_inventory;

CREATE TABLE framebrandcategory AS TABLE save20_framebrandcategory;
CREATE TABLE framebrandcategory_key AS TABLE save20_framebrandcategory_key;

CREATE TABLE employees AS TABLE save20_employees;
CREATE TABLE patients AS TABLE save20_patients;
CREATE TABLE providers AS TABLE save20_providers;

CREATE TABLE ii_adhoc AS TABLE save20_ii_adhoc;
CREATE TABLE ii_contacts AS TABLE save20_ii_contacts;
CREATE TABLE ii_frames AS TABLE save20_ii_frames;
CREATE TABLE ii_lenses AS TABLE save20_ii_lenses;
CREATE TABLE ii_other AS TABLE save20_ii_other;
CREATE TABLE ii_otherproducts AS TABLE save20_ii_otherproducts;
CREATE TABLE ii_services AS TABLE save20_ii_services;
CREATE TABLE invoices AS TABLE save20_invoices;


-- Restart primary keys on all tables. These dont automatically copy over from "AS TABLE"

ALTER TABLE frame_sales ADD PRIMARY KEY (framesale_id);
ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE ii_contacts ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_frames ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_lenses ADD PRIMARY KEY (ii_id);
-- ALTER TABLE ii_other ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_otherproducts ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_services ADD PRIMARY KEY (ii_id);
ALTER TABLE invoices ADD PRIMARY KEY (invoice_id);
ALTER TABLE weekly_inventory ADD PRIMARY KEY (weeklyinventory_id);


-- --------------------------------------------------------------------------------------------------------------------
-- Begin collecting related invoice items
-- --------------------------------------------------------------------------------------------------------------------


-- Add relevant columns to ii_frames from their corresponding invoices for the purposes of sorting.

ALTER TABLE ii_frames DROP COLUMN IF EXISTS frameorder_id;
ALTER TABLE ii_frames ADD COLUMN frameorder_id INTEGER;

ALTER TABLE ii_frames ADD COLUMN service_date DATE;
ALTER TABLE ii_frames ADD COLUMN patient_id INTEGER;

UPDATE ii_frames
SET service_date = invoices.service_date,
    patient_id = invoices.patient_id
FROM invoices
WHERE ii_frames.invoice_id = invoices.invoice_id;


--  Create new frame_orders table, which collects related invoice items. This is will act as a link between invoice items 
--      and frame sales (inventory).

--  This will be a one-to-many relationship to invoice items. We will track from invoice items to frame orders, 
--      but not the other way around since there's a variable amount of invoice items associated with each frame order.


DROP TABLE IF EXISTS frame_orders;
CREATE TABLE frame_orders (

    service_date DATE,
    post_date DATE,
    brand VARCHAR,
    model VARCHAR,
    total_paid NUMERIC(7, 2) DEFAULT 0.00,
    unit_price NUMERIC(7, 2),
    product_location VARCHAR,
    patient_id BIGINT,
    ii_count SMALLINT
);

INSERT INTO frame_orders
SELECT service_date, post_date, brand, model, SUM(ii_frames.paid), unit_price, product_location, patient_id, count(*)
FROM ii_frames
GROUP BY service_date, post_date, brand, model, unit_price, product_location, patient_id;

ALTER TABLE frame_orders ADD COLUMN frameorder_id SERIAL PRIMARY KEY;


UPDATE ii_frames ii
SET frameorder_id = fo.frameorder_id
FROM frame_orders fo
WHERE ii.service_date = fo.service_date
    AND ii.post_date = fo.post_date
    AND ii.brand = fo.brand
    AND ii.model = fo.model
    AND ii.unit_price = fo.unit_price
    AND ii.product_location = fo.product_location
    AND ii.patient_id = fo.patient_id;

-- Verify that all invoice items have been assigned frame order numbers.

SELECT * FROM ii_frames WHERE frameorder_id IS NULL;

-- Output some results based on this simple grouping.

SELECT COUNT(*) as frame_orders_count FROM frame_orders;
SELECT COUNT(*) as frame_sales_count FROM frame_sales;

SELECT COUNT(*) as extra_paid_single_items_count FROM frame_orders WHERE total_paid > unit_price AND ii_count = 1;
SELECT COUNT(*) as extra_paid_multiple_items_count FROM frame_orders WHERE total_paid > unit_price AND ii_count > 1;
SELECT COUNT(*) as zero_paid_single_items_count FROM frame_orders WHERE total_paid = 0 AND ii_count = 1;
SELECT COUNT(*) as zero_paid_multiple_items_count FROM frame_orders WHERE total_paid = 0 AND ii_count > 1;

-- --------------------------------------------------------------------------------------------------------------------
-- Identify the frame orders that may contain sales of multiple similar frames.
-- --------------------------------------------------------------------------------------------------------------------

-- Create a temporary table for duplicates

DROP TABLE IF EXISTS frame_orders_duplicates;
CREATE TABLE frame_orders_duplicates AS TABLE frame_orders;
TRUNCATE TABLE frame_orders_duplicates;