
/*
-----------------------------------------------------------------------------------------------------------------------
        2.1 IDENTIFY FRAME ORDERS
            
       Group the invoice items that represent individual frame orders. Then identify the inventory item that 
        corresponds to each order.
-----------------------------------------------------------------------------------------------------------------------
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


CREATE TABLE contacts_inventory AS TABLE save1_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save1_frame_inventory;
CREATE TABLE frame_sales AS TABLE save1_frame_sales;
CREATE TABLE weekly_inventory AS TABLE save1_weekly_inventory;

CREATE TABLE framebrandcategory AS TABLE save1_framebrandcategory;
CREATE TABLE framebrandcategory_key AS TABLE save1_framebrandcategory_key;


CREATE TABLE employees AS TABLE save1_employees;
CREATE TABLE patients AS TABLE save1_patients;
CREATE TABLE providers AS TABLE save1_providers;

CREATE TABLE ii_adhoc AS TABLE save1_ii_adhoc;
CREATE TABLE ii_contacts AS TABLE save1_ii_contacts;
CREATE TABLE ii_frames AS TABLE save1_ii_frames;
CREATE TABLE ii_lenses AS TABLE save1_ii_lenses;
CREATE TABLE ii_other AS TABLE save1_ii_other;
CREATE TABLE ii_otherproducts AS TABLE save1_ii_otherproducts;
CREATE TABLE ii_services AS TABLE save1_ii_services;
CREATE TABLE invoices AS TABLE save1_invoices;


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
ALTER TABLE ii_frames ADD COLUMN payor_type VARCHAR;

UPDATE ii_frames
SET service_date = invoices.service_date,
    patient_id = invoices.patient_id,
    payor_type = invoices.payor_type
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


-- OUTPUT RESULTS based on this simple grouping.

-- Verify that all invoice items have been assigned frame order numbers.

SELECT * FROM ii_frames WHERE frameorder_id IS NULL;

SELECT COUNT(*) as frame_orders_count FROM frame_orders;
SELECT COUNT(*) as frame_sales_count FROM frame_sales;

SELECT COUNT(*) as extra_paid_single_items_count FROM frame_orders WHERE total_paid > unit_price AND ii_count = 1;
SELECT COUNT(*) as extra_paid_multiple_items_count FROM frame_orders WHERE total_paid > unit_price AND ii_count > 1;
SELECT COUNT(*) as zero_paid_single_items_count FROM frame_orders WHERE total_paid = 0 AND ii_count = 1;
SELECT COUNT(*) as zero_paid_multiple_items_count FROM frame_orders WHERE total_paid = 0 AND ii_count > 1;


-- --------------------------------------------------------------------------------------------------------------------
-- Identify the frame orders that may contain sales of multiple similar frames.
-- --------------------------------------------------------------------------------------------------------------------

-- Create a temporary table for invoice items that might be duplicates

DROP TABLE IF EXISTS ii_duplicates;
CREATE TABLE ii_duplicates AS TABLE ii_frames WITH NO DATA;

INSERT INTO ii_duplicates
SELECT ii.* FROM ii_frames ii
INNER JOIN frame_orders fo
    ON fo.frameorder_id = ii.frameorder_id
WHERE fo.total_paid > fo.unit_price
ORDER BY ii.frameorder_id;

DELETE FROM ii_duplicates
WHERE paid = 0;


DROP TABLE IF EXISTS dup_count;
CREATE TABLE dup_count (
    item_count SMALLINT,
    frameorder_id INTEGER
);


INSERT INTO dup_count
SELECT COUNT(*) as c, frameorder_id  FROM ii_duplicates
GROUP BY frameorder_id;


ALTER TABLE dup_count ADD COLUMN total_paid NUMERIC(8, 2);
ALTER TABLE dup_count ADD COLUMN unit_price NUMERIC(6, 2);

UPDATE dup_count
SET total_paid = frame_orders.total_paid,
    unit_price = frame_orders.unit_price
FROM frame_orders
WHERE dup_count.frameorder_id = frame_orders.frameorder_id;

    -- The remaining orders where paid > price are mostly non-rx with tax. Remove them from the duplicate list.

DELETE FROM ii_duplicates
USING dup_count
WHERE ii_duplicates.frameorder_id = dup_count.frameorder_id
    AND item_count = 1;

DELETE FROM dup_count
WHERE item_count = 1;


    -- "Patient/Insurance" pairs of invoices are likely to relate to the same order and not representative of 
    --      two separate orders. The difference in cost vs payment is likely due to a clerical error in 
    --      insurance processing.

DELETE FROM dup_count
USING ii_duplicates iid1
JOIN ii_duplicates iid2
ON iid1.frameorder_id = iid2.frameorder_id
    AND iid1.ii_id != iid2.ii_id
WHERE dup_count.item_count = 2
    AND dup_count.frameorder_id = iid1.frameorder_id
    AND iid1.payor_type = 'patient'
    AND iid2.payor_type = 'insurance';

DELETE FROM ii_duplicates
WHERE frameorder_id NOT IN (SELECT frameorder_id FROM dup_count);


-- --------------------------------------------------------------------------------------------------------------------
--   Split 2-part duplicates
-- --------------------------------------------------------------------------------------------------------------------

DELETE FROM frame_orders fo
USING frame_orders_duplicates fod
WHERE fod.count = 2
    AND fo.frameorder_id = fod.frameorder_id;

INSERT INTO frame_orders (count, service_date, post_date, brand, model, product_location, patient_id, invoiceitem_id_1, paid_1)
SELECT count, service_date, post_date, brand, model, product_location, patient_id, invoiceitem_id, paid
FROM frame_orders_duplicates fod
WHERE fod.count = 2;

UPDATE invoiceitems_frames ii
SET frameorder_id = fo.frameorder_id
FROM frame_orders_duplicates fod
    INNER JOIN frame_orders fo 
    ON fod.count = 2
        AND fo.invoiceitem_id_1 = fod.invoiceitem_id
WHERE ii.invoiceitem_id = fod.invoiceitem_id;

-- clean up

DELETE FROM frame_orders_duplicates
WHERE count = 2;

DROP TABLE IF EXISTS fod_count;
