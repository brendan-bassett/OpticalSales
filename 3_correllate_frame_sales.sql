

/*

SELECT (service_date - service_date) as dif, count(*) as count
FROM invoiceitems_products 
WHERE product_type = 'Eyeglass Frames'
    AND NOT service_date = service_date
GROUP BY dif
ORDER BY dif DESC;

*/

-- Indicate which groups of invoices refer to the same frame orders.

DROP TABLE IF EXISTS frame_orders;
CREATE TABLE frame_orders (

    count SMALLINT,
    service_date DATE,
    item_post_date DATE,
    product_model VARCHAR,
    patient_id BIGINT
);

INSERT INTO frame_orders
SELECT count(*), service_date, item_post_date, product_model, patient_id
FROM invoiceitems_products
WHERE product_type = 'Eyeglass Frames'
GROUP BY service_date, item_post_date, product_model, patient_id;

ALTER TABLE frame_orders ADD COLUMN frameorder_id SERIAL;

ALTER TABLE invoiceitems_products DROP COLUMN IF EXISTS frameorder_id;
ALTER TABLE invoiceitems_products ADD COLUMN frameorder_id INTEGER;

UPDATE invoiceitems_products iip
SET frameorder_id = fo.frameorder_id
FROM frame_orders fo
WHERE iip.service_date = fo.service_date
    AND iip.item_post_date = fo.item_post_date
    AND iip.product_model = fo.product_model
    AND iip.patient_id = fo.patient_id;

ALTER TABLE frame_orders ADD COLUMN invoiceitem_id_1 INTEGER;
ALTER TABLE frame_orders ADD COLUMN invoiceitem_id_2 INTEGER;
ALTER TABLE frame_orders ADD COLUMN invoiceitem_id_3 INTEGER;
ALTER TABLE frame_orders ADD COLUMN invoiceitem_id_4 INTEGER;
ALTER TABLE frame_orders ADD COLUMN invoiceitem_id_5 INTEGER;
ALTER TABLE frame_orders ADD COLUMN invoiceitem_id_6 INTEGER;

ALTER TABLE frame_orders ADD COLUMN item_paid_1 NUMERIC(6, 2);
ALTER TABLE frame_orders ADD COLUMN item_paid_2 NUMERIC(6, 2);
ALTER TABLE frame_orders ADD COLUMN item_paid_3 NUMERIC(6, 2);
ALTER TABLE frame_orders ADD COLUMN item_paid_4 NUMERIC(6, 2);
ALTER TABLE frame_orders ADD COLUMN item_paid_5 NUMERIC(6, 2);
ALTER TABLE frame_orders ADD COLUMN item_paid_6 NUMERIC(6, 2);

UPDATE frame_orders
SET invoiceitem_id_1 = 0,
    invoiceitem_id_2 = 0,
    invoiceitem_id_3 = 0,
    invoiceitem_id_4 = 0,
    invoiceitem_id_5 = 0,
    invoiceitem_id_6 = 0;

UPDATE frame_orders fo
SET invoiceitem_id_1 = iip.invoiceitem_id,
    item_paid_1 = iip.item_paid
FROM invoiceitems_products iip
WHERE fo.service_date = iip.service_date
    AND iip.item_post_date = fo.item_post_date
    AND fo.product_model= iip.product_model
    AND fo.patient_id = iip.patient_id
    AND invoiceitem_id_1 != iip.invoiceitem_id;
    
UPDATE frame_orders fo
SET invoiceitem_id_2 = iip.invoiceitem_id,
    item_paid_2 = iip.item_paid
FROM invoiceitems_products iip
WHERE fo.service_date = iip.service_date
    AND iip.item_post_date = fo.item_post_date
    AND fo.product_model= iip.product_model
    AND fo.patient_id = iip.patient_id
    AND invoiceitem_id_1 != iip.invoiceitem_id
    AND invoiceitem_id_2 != iip.invoiceitem_id;
    
UPDATE frame_orders fo
SET invoiceitem_id_3 = iip.invoiceitem_id,
    item_paid_3 = iip.item_paid
FROM invoiceitems_products iip
WHERE fo.service_date = iip.service_date
    AND iip.item_post_date = fo.item_post_date
    AND fo.product_model= iip.product_model
    AND fo.patient_id = iip.patient_id
    AND invoiceitem_id_1 != iip.invoiceitem_id
    AND invoiceitem_id_2 != iip.invoiceitem_id
    AND invoiceitem_id_3 != iip.invoiceitem_id;
    
UPDATE frame_orders fo
SET invoiceitem_id_4 = iip.invoiceitem_id,
    item_paid_4 = iip.item_paid
FROM invoiceitems_products iip
WHERE fo.service_date = iip.service_date
    AND iip.item_post_date = fo.item_post_date
    AND fo.product_model= iip.product_model
    AND fo.patient_id = iip.patient_id
    AND invoiceitem_id_1 != iip.invoiceitem_id
    AND invoiceitem_id_2 != iip.invoiceitem_id
    AND invoiceitem_id_3 != iip.invoiceitem_id
    AND invoiceitem_id_4 != iip.invoiceitem_id;
    
UPDATE frame_orders fo
SET invoiceitem_id_5 = iip.invoiceitem_id,
    item_paid_5 = iip.item_paid
FROM invoiceitems_products iip
WHERE fo.service_date = iip.service_date
    AND iip.item_post_date = fo.item_post_date
    AND fo.product_model= iip.product_model
    AND fo.patient_id = iip.patient_id
    AND invoiceitem_id_1 != iip.invoiceitem_id
    AND invoiceitem_id_2 != iip.invoiceitem_id
    AND invoiceitem_id_3 != iip.invoiceitem_id
    AND invoiceitem_id_4 != iip.invoiceitem_id
    AND invoiceitem_id_5 != iip.invoiceitem_id;
    
UPDATE frame_orders fo
SET invoiceitem_id_6 = iip.invoiceitem_id,
    item_paid_6 = iip.item_paid
FROM invoiceitems_products iip
WHERE fo.service_date = iip.service_date
    AND iip.item_post_date = fo.item_post_date
    AND fo.product_model= iip.product_model
    AND fo.patient_id = iip.patient_id
    AND invoiceitem_id_1 != iip.invoiceitem_id
    AND invoiceitem_id_2 != iip.invoiceitem_id
    AND invoiceitem_id_3 != iip.invoiceitem_id
    AND invoiceitem_id_4 != iip.invoiceitem_id
    AND invoiceitem_id_5 != iip.invoiceitem_id
    AND invoiceitem_id_6 != iip.invoiceitem_id;


-- Identify the frame orders that may contain multiple sales of similar frames.

ALTER TABLE frame_orders ADD COLUMN invoice_total NUMERIC(6, 2);

UPDATE frame_orders
SET invoice_total = item_paid_1;

UPDATE frame_orders
SET invoice_total = invoice_total + item_paid_2
WHERE item_paid_2 IS NOT NULL;

UPDATE frame_orders
SET invoice_total = invoice_total + item_paid_3
WHERE item_paid_3 IS NOT NULL;

UPDATE frame_orders
SET invoice_total = invoice_total + item_paid_4
WHERE item_paid_4 IS NOT NULL;

UPDATE frame_orders
SET invoice_total = invoice_total + item_paid_5
WHERE item_paid_5 IS NOT NULL;

UPDATE frame_orders
SET invoice_total = invoice_total + item_paid_6
WHERE item_paid_6 IS NOT NULL;


ALTER TABLE frame_orders ADD COLUMN item_unit_price NUMERIC(6, 2);

UPDATE frame_orders fo
SET item_unit_price = iip.item_unit_price
FROM invoiceitems_products iip
WHERE fo.frameorder_id = iip.frameorder_id;

DROP TABLE IF EXISTS frame_orders_duplicates;
CREATE TABLE frame_orders_duplicates AS TABLE invoiceitems_products;
TRUNCATE TABLE frame_orders_duplicates;

INSERT INTO frame_orders_duplicates
SELECT iip.* FROM frame_orders fo
INNER JOIN invoiceitems_products iip 
    ON fo.frameorder_id = iip.frameorder_id
WHERE fo.invoice_total > fo.item_unit_price
ORDER BY iip.frameorder_id;

DELETE FROM frame_orders_duplicates
WHERE item_paid <= 0;


DROP TABLE IF EXISTS fod_count;
CREATE TABLE fod_count (
    count SMALLINT,
    frameorder_id INTEGER
);

INSERT INTO fod_count
SELECT COUNT(*) as c, frameorder_id  FROM frame_orders_duplicates
GROUP BY frameorder_id
ORDER BY c DESC;

ALTER TABLE frame_orders_duplicates DROP COLUMN IF EXISTS count;
ALTER TABLE frame_orders_duplicates ADD COLUMN count SMALLINT;

UPDATE frame_orders_duplicates fod
SET count = fodc.count
FROM fod_count fodc
WHERE fod.frameorder_id = fodc.frameorder_id;

ALTER TABLE fod_count ADD COLUMN invoice_total NUMERIC(6, 2);
ALTER TABLE fod_count ADD COLUMN item_unit_price NUMERIC(6, 2);

UPDATE fod_count fodc
SET invoice_total = fo.invoice_total,
    item_unit_price = fo.item_unit_price
FROM frame_orders fo 
WHERE fo.frameorder_id = fodc.frameorder_id;

DELETE FROM fod_count
WHERE count = 1;

DELETE FROM frame_orders_duplicates
WHERE count = 1;

-- "Patient/Insurance" pairs of invoices are likely to relate to the same order and not duplicates.
--   Remove them from the duplicate list

DELETE FROM frame_orders_duplicates fod1
USING frame_orders_duplicates fod2
WHERE fod1.count = 2
    AND fod1.frameorder_id = fod2.frameorder_id
    AND fod1.payor_type = 'Patient'
    AND fod2.payor_type = 'Insurance';

-- Only one invoice from the duplicate list has been removed.
-- Remake the count list and update count in frame_orders_duplicates

DROP TABLE IF EXISTS fod_count;
CREATE TABLE fod_count (
    count SMALLINT,
    frameorder_id INTEGER
);

INSERT INTO fod_count
SELECT COUNT(*) as c, frameorder_id  FROM frame_orders_duplicates
GROUP BY frameorder_id
ORDER BY c DESC;

ALTER TABLE frame_orders_duplicates DROP COLUMN IF EXISTS count;
ALTER TABLE frame_orders_duplicates ADD COLUMN count SMALLINT;

UPDATE frame_orders_duplicates fod
SET count = fodc.count
FROM fod_count fodc
WHERE fod.frameorder_id = fodc.frameorder_id;

ALTER TABLE fod_count ADD COLUMN invoice_total NUMERIC(6, 2);
ALTER TABLE fod_count ADD COLUMN item_unit_price NUMERIC(6, 2);

UPDATE fod_count fodc
SET invoice_total = fo.invoice_total,
    item_unit_price = fo.item_unit_price
FROM frame_orders fo 
WHERE fo.frameorder_id = fodc.frameorder_id;

-- Delete the individual invoices items that are remaining.

DELETE FROM fod_count
WHERE count = 1;

DELETE FROM frame_orders_duplicates
WHERE count = 1;


-- --------------------------------------------------------------------------------------------------------------------
--   Split 2-part duplicates
-- --------------------------------------------------------------------------------------------------------------------

DELETE FROM frame_orders fo
USING frame_orders_duplicates fod
WHERE fod.count = 2
    AND fo.frameorder_id = fod.frameorder_id;

INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT count, service_date, item_post_date, product_model, patient_id, invoiceitem_id, item_paid
FROM frame_orders_duplicates fod
WHERE fod.count = 2;

UPDATE invoiceitems_products iip
SET frameorder_id = fo.frameorder_id
FROM frame_orders_duplicates fod
    INNER JOIN frame_orders fo 
    ON fod.count = 2
        AND fo.invoiceitem_id_1 = fod.invoiceitem_id
WHERE iip.invoiceitem_id = fod.invoiceitem_id;

-- clean up

DELETE FROM frame_orders_duplicates
WHERE count = 2;

DROP TABLE IF EXISTS fod_count;


-- --------------------------------------------------------------------------------------------------------------------
--   Split 3-part duplicates
-- --------------------------------------------------------------------------------------------------------------------

-- Collect the 3-part duplicates in a separate table

DROP TABLE IF EXISTS fod_3;
CREATE TABLE fod_3 (
    frameorder_id INTEGER,
    invoiceitem_id_1 INTEGER,
    invoiceitem_id_2 INTEGER,
    invoiceitem_id_3 INTEGER,
    payor_type_1 VARCHAR,
    payor_type_2 VARCHAR,
    payor_type_3 VARCHAR,
    item_paid_1 NUMERIC(6, 2),
    item_paid_2 NUMERIC(6, 2),
    item_paid_3 NUMERIC(6, 2)
);

INSERT INTO fod_3
SELECT DISTINCT frameorder_id
FROM frame_orders_duplicates
WHERE count = 3;

UPDATE fod_3
SET invoiceitem_id_1 = fod.invoiceitem_id,
    payor_type_1 = fod.payor_type,
    item_paid_1 = fod.item_paid
FROM frame_orders_duplicates fod
WHERE fod.count = 3
    AND fod_3.frameorder_id = fod.frameorder_id;

UPDATE fod_3
SET invoiceitem_id_2 = fod.invoiceitem_id,
    payor_type_2 = fod.payor_type,
    item_paid_2 = fod.item_paid
FROM frame_orders_duplicates fod
WHERE fod.count = 3
    AND fod_3.frameorder_id = fod.frameorder_id
    AND fod_3.invoiceitem_id_1 != fod.invoiceitem_id;
    
UPDATE fod_3
SET invoiceitem_id_3 = fod.invoiceitem_id,
    payor_type_3 = fod.payor_type,
    item_paid_3 = fod.item_paid
FROM frame_orders_duplicates fod
WHERE fod.count = 3
    AND fod_3.frameorder_id = fod.frameorder_id
    AND fod_3.invoiceitem_id_1 != fod.invoiceitem_id
    AND fod_3.invoiceitem_id_2 != fod.invoiceitem_id;


-- There is one frame order with three identical frames, all on Patient invoices. This should be split 3 ways. 
    
DELETE FROM frame_orders fo
USING fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.frameorder_id = fod.frameorder_id
WHERE 
    fo.frameorder_id = fod_3.frameorder_id
    AND fod_3.payor_type_1 = 'Patient'
    AND fod_3.payor_type_2 = 'Patient'
    AND fod_3.payor_type_3 = 'Patient';

INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.frameorder_id = fod.frameorder_id
WHERE fod_3.payor_type_1 = 'Patient'
    AND fod_3.payor_type_2 = 'Patient'
    AND fod_3.payor_type_3 = 'Patient';
    
UPDATE invoiceitems_products iip
SET frameorder_id = fo.frameorder_id
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.frameorder_id = fod.frameorder_id
        AND fod_3.payor_type_1 = 'Patient'
        AND fod_3.payor_type_2 = 'Patient'
        AND fod_3.payor_type_3 = 'Patient'
INNER JOIN frame_orders fo 
    ON fo.invoiceitem_id_1 = fod.invoiceitem_id
WHERE 
    fod.invoiceitem_id = iip.invoiceitem_id;


-- The rest of the 3-part duplicates have a Patient/Insurance pair of invoice items and a separate Patient item.
-- Separate these.

--  Add the Patient/Insurance pairs to new frame_orders and delete the old frame orders.

--      invoiceitem_id_1

DELETE FROM frame_orders fo
USING fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_1 = fod.invoiceitem_id
        AND fod_3.payor_type_1 = 'Insurance'
WHERE fo.frameorder_id = fod.frameorder_id;
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_1 = fod.invoiceitem_id
WHERE fod_3.payor_type_1 = 'Insurance';

--      invoiceitem_id_2

DELETE FROM frame_orders fo
USING fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_2 = fod.invoiceitem_id
        AND fod_3.payor_type_2 = 'Insurance'
WHERE fo.frameorder_id = fod.frameorder_id;
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_2 = fod.invoiceitem_id
WHERE fod_3.payor_type_2 = 'Insurance';

--      invoiceitem_id_3

DELETE FROM frame_orders fo
USING fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_3 = fod.invoiceitem_id
        AND fod_3.payor_type_3 = 'Insurance'
WHERE fo.frameorder_id = fod.frameorder_id;
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_3 = fod.invoiceitem_id
WHERE fod_3.payor_type_3 = 'Insurance';


-- Set the invoiceitem_id_2 and item_paid_2 in frame_orders to match the smaller of 
--      the corresponding Patient invoices in fod_3.

--      invoiceitem_id_1

UPDATE frame_orders fo
SET invoiceitem_id_2 = fod_3.invoiceitem_id_2,
    item_paid_2 = fod_3.item_paid_2
FROM fod_3
WHERE fod_3.payor_type_1 = 'Insurance'
    AND fod_3.invoiceitem_id_1 = fo.invoiceitem_id_1;

UPDATE frame_orders fo
SET invoiceitem_id_2 = fod_3.invoiceitem_id_3,
    item_paid_2 = fod_3.item_paid_3
FROM fod_3
WHERE fod_3.payor_type_1 = 'Insurance'
    AND fod_3.invoiceitem_id_1 = fo.invoiceitem_id_1
    AND fo.item_paid_2 > fod_3.item_paid_3;

--      invoiceitem_id_2

UPDATE frame_orders fo
SET invoiceitem_id_2 = fod_3.invoiceitem_id_1,
    item_paid_2 = fod_3.item_paid_1
FROM fod_3
WHERE fod_3.payor_type_2 = 'Insurance'
    AND fod_3.invoiceitem_id_2 = fo.invoiceitem_id_1;

UPDATE frame_orders fo
SET invoiceitem_id_2 = fod_3.invoiceitem_id_3,
    item_paid_2 = fod_3.item_paid_3
FROM fod_3
WHERE fod_3.payor_type_2 = 'Insurance'
    AND fod_3.invoiceitem_id_2 = fo.invoiceitem_id_1
    AND fo.item_paid_2 > fod_3.item_paid_3;

--      invoiceitem_id_3

UPDATE frame_orders fo
SET invoiceitem_id_2 = fod_3.invoiceitem_id_1,
    item_paid_2 = fod_3.item_paid_1
FROM fod_3
WHERE fod_3.payor_type_3 = 'Insurance'
    AND fod_3.invoiceitem_id_3 = fo.invoiceitem_id_1;

UPDATE frame_orders fo
SET invoiceitem_id_2 = fod_3.invoiceitem_id_2,
    item_paid_2 = fod_3.item_paid_2
FROM fod_3
WHERE fod_3.payor_type_3 = 'Insurance'
    AND fod_3.invoiceitem_id_3 = fo.invoiceitem_id_1
    AND fo.item_paid_2 > fod_3.item_paid_2;


-- Insert the remaining patient invoice items into the frame_orders list.

--      invoiceitem_id_1

INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_2 = fod.invoiceitem_id
WHERE fod_3.payor_type_1 = 'Insurance'
    AND fod_3.item_paid_2 > fod_3.item_paid_3;
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_3 = fod.invoiceitem_id
WHERE fod_3.payor_type_1 = 'Insurance'
    AND fod_3.item_paid_2 < fod_3.item_paid_3;
    
--      invoiceitem_id_2
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_1 = fod.invoiceitem_id
WHERE fod_3.payor_type_2 = 'Insurance'
    AND fod_3.item_paid_1 > fod_3.item_paid_3;
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_3 = fod.invoiceitem_id
WHERE fod_3.payor_type_2 = 'Insurance'
    AND fod_3.item_paid_1 < fod_3.item_paid_3;
    
--      invoiceitem_id_2
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_1 = fod.invoiceitem_id
WHERE fod_3.payor_type_3 = 'Insurance'
    AND fod_3.item_paid_1 > fod_3.item_paid_2;
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_3 = fod.invoiceitem_id
WHERE fod_3.payor_type_3 = 'Insurance'
    AND fod_3.item_paid_1 < fod_3.item_paid_2;
    

-- Update the corresponding entries in invoiceitems_products to match the new order numbers.

UPDATE invoiceitems_products iip
SET frameorder_id = fo.frameorder_id
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.frameorder_id = fod.frameorder_id
INNER JOIN frame_orders fo 
    ON fo.invoiceitem_id_1 = fod.invoiceitem_id
WHERE 
    fod.invoiceitem_id = iip.invoiceitem_id;    

UPDATE invoiceitems_products iip
SET frameorder_id = fo.frameorder_id
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.frameorder_id = fod.frameorder_id
INNER JOIN frame_orders fo 
    ON fo.invoiceitem_id_2 = fod.invoiceitem_id
WHERE 
    fod.invoiceitem_id = iip.invoiceitem_id;    

-- Clean Up

DROP TABLE IF EXISTS fod_3;

DELETE FROM frame_orders_duplicates
WHERE count = 3;


-- --------------------------------------------------------------------------------------------------------------------
--   Split 4-part duplicates
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS fod_4;
CREATE TABLE fod_4 (
    frameorder_id INTEGER,
    invoiceitem_id_insurance_1 INTEGER,
    invoiceitem_id_insurance_2 INTEGER,
    invoiceitem_id_patient_1 INTEGER,
    invoiceitem_id_patient_2 INTEGER
);

INSERT INTO fod_4
SELECT DISTINCT frameorder_id
FROM frame_orders_duplicates;

UPDATE fod_4 
SET invoiceitem_id_insurance_1 = fod.invoiceitem_id
FROM frame_orders_duplicates fod
WHERE fod.payor_type = 'Insurance'
    AND fod_4.frameorder_id = fod.frameorder_id
    AND invoiceitem_id_insurance_1 IS NULL;

UPDATE fod_4 
SET invoiceitem_id_insurance_2 = fod.invoiceitem_id
FROM frame_orders_duplicates fod
WHERE fod.payor_type = 'Insurance'
    AND fod_4.frameorder_id = fod.frameorder_id
    AND invoiceitem_id_insurance_1 != fod.invoiceitem_id
    AND invoiceitem_id_insurance_2 IS NULL;

UPDATE fod_4 
SET invoiceitem_id_patient_1 = fod.invoiceitem_id
FROM frame_orders_duplicates fod
WHERE fod.payor_type = 'Patient'
    AND fod_4.frameorder_id = fod.frameorder_id
    AND invoiceitem_id_patient_1 IS NULL;

UPDATE fod_4 
SET invoiceitem_id_patient_2 = fod.invoiceitem_id
FROM frame_orders_duplicates fod
WHERE fod.payor_type = 'Patient'
    AND fod_4.frameorder_id = fod.frameorder_id
    AND invoiceitem_id_patient_1 != fod.invoiceitem_id
    AND invoiceitem_id_patient_2 IS NULL;


DELETE FROM frame_orders fo
USING frame_orders_duplicates fod
WHERE fo.frameorder_id = fod.frameorder_id;
    

INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_4
INNER JOIN frame_orders_duplicates fod
    ON fod_4.invoiceitem_id_insurance_1 = fod.invoiceitem_id;
    
INSERT INTO frame_orders (count, service_date, item_post_date, product_model, patient_id, invoiceitem_id_1, item_paid_1)
SELECT fod.count, fod.service_date, fod.item_post_date, fod.product_model, fod.patient_id, fod.invoiceitem_id, fod.item_paid
FROM fod_4
INNER JOIN frame_orders_duplicates fod
    ON fod_4.invoiceitem_id_insurance_2 = fod.invoiceitem_id;
    
UPDATE frame_orders fo
SET invoiceitem_id_2 = fod.invoiceitem_id,
    item_paid_2 = fod.item_paid
FROM fod_4
INNER JOIN frame_orders_duplicates fod
    ON fod_4.invoiceitem_id_patient_1 = fod.invoiceitem_id
WHERE fo.invoiceitem_id_1 = fod_4.invoiceitem_id_insurance_1;
    
UPDATE frame_orders fo
SET invoiceitem_id_2 = fod.invoiceitem_id,
    item_paid_2 = fod.item_paid
FROM fod_4
INNER JOIN frame_orders_duplicates fod
    ON fod_4.invoiceitem_id_patient_2 = fod.invoiceitem_id
WHERE fo.invoiceitem_id_1 = fod_4.invoiceitem_id_insurance_2;
    

UPDATE invoiceitems_products iip
SET frameorder_id = fo.frameorder_id
FROM fod_4
INNER JOIN frame_orders_duplicates fod
    ON fod_4.frameorder_id = fod.frameorder_id
INNER JOIN frame_orders fo 
    ON fo.invoiceitem_id_1 = fod.invoiceitem_id
WHERE 
    fod.invoiceitem_id = iip.invoiceitem_id;    
    
UPDATE invoiceitems_products iip
SET frameorder_id = fo.frameorder_id
FROM fod_4
INNER JOIN frame_orders_duplicates fod
    ON fod_4.frameorder_id = fod.frameorder_id
INNER JOIN frame_orders fo 
    ON fo.invoiceitem_id_2 = fod.invoiceitem_id
WHERE 
    fod.invoiceitem_id = iip.invoiceitem_id;    

-- Clean up

DROP TABLE IF EXISTS fod_4;
DROP TABLE IF EXISTS frame_orders_duplicates;