

/*
-----------------------------------------------------------------------------------------------------------------------
        3. CORRELLATE FRAME SALES
            
       Group the invoice items that represent individual frame sales. Then identify the inventory item that corresponds
        to each sale.
-----------------------------------------------------------------------------------------------------------------------
*/

-- Indicate which groups of invoices refer to the same frame orders.

DROP TABLE IF EXISTS frame_orders;
CREATE TABLE frame_orders (

    count SMALLINT,
    service_date DATE,
    item_post_date DATE,
    product_brand VARCHAR,
    product_model VARCHAR,
    product_location VARCHAR,
    patient_id BIGINT
);

INSERT INTO frame_orders
SELECT count(*), service_date, item_post_date, product_brand, product_model, product_location, patient_id
FROM invoiceitems_products
WHERE product_type = 'Eyeglass Frames'
GROUP BY service_date, item_post_date, product_brand, product_model, product_location, patient_id;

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

INSERT INTO frame_orders (count, service_date, item_post_date, product_brand, product_model, product_location, patient_id, invoiceitem_id_1, item_paid_1)
SELECT count, service_date, item_post_date, product_brand, product_model, product_location, patient_id, invoiceitem_id, item_paid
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

INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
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
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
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
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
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
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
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

 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_2 = fod.invoiceitem_id
WHERE fod_3.payor_type_1 = 'Insurance'
    AND fod_3.item_paid_2 > fod_3.item_paid_3;
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_3 = fod.invoiceitem_id
WHERE fod_3.payor_type_1 = 'Insurance'
    AND fod_3.item_paid_2 < fod_3.item_paid_3;
    
--      invoiceitem_id_2
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_1 = fod.invoiceitem_id
WHERE fod_3.payor_type_2 = 'Insurance'
    AND fod_3.item_paid_1 > fod_3.item_paid_3;
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_3 = fod.invoiceitem_id
WHERE fod_3.payor_type_2 = 'Insurance'
    AND fod_3.item_paid_1 < fod_3.item_paid_3;
    
--      invoiceitem_id_2
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
FROM fod_3
INNER JOIN frame_orders_duplicates fod
    ON fod.count = 3
        AND fod_3.invoiceitem_id_1 = fod.invoiceitem_id
WHERE fod_3.payor_type_3 = 'Insurance'
    AND fod_3.item_paid_1 > fod_3.item_paid_2;
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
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
    

 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
FROM fod_4
INNER JOIN frame_orders_duplicates fod
    ON fod_4.invoiceitem_id_insurance_1 = fod.invoiceitem_id;
    
 INSERT INTO frame_orders (count, 
                            service_date, 
                            item_post_date, 
                            product_brand, 
                            product_model, 
                            product_location, 
                            patient_id, 
                            invoiceitem_id_1, 
                            item_paid_1)
SELECT fod.count, 
        fod.service_date, 
        fod.item_post_date, 
        fod.product_brand, 
        fod.product_model, 
        fod.product_location, 
        fod.patient_id, 
        fod.invoiceitem_id, 
        fod.item_paid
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


-- Assess how many frames are removed from inventory (frame_sales) vs how may are on invoices (frame_orders).

SELECT COUNT(*) FROM frame_orders;  --  RESULT:  10430
SELECT COUNT(*) FROM frame_sales;   --  RESULT:  10336


-- --------------------------------------------------------------------------------------------------------------------
-- Assess the frame invoiceitems that do not have an associated order.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS iip_dropped;
CREATE TABLE iip_dropped AS TABLE invoiceitems_products;
TRUNCATE TABLE iip_dropped;

INSERT INTO iip_dropped
SELECT iip.* FROM invoiceitems_products iip
LEFT JOIN frame_orders fo
    ON fo.frameorder_id = iip.frameorder_id
WHERE iip.product_type = 'Eyeglass Frames'
    AND fo.frameorder_id IS NULL;

SELECT * FROM iip_dropped;

--  RESULT:  only three inventory items have been dropped, and they are zero or less.


--  Identify the invoice items from the corresponding frame_orders.

DROP TABLE IF EXISTS dropped_invoiceitems;
CREATE TABLE dropped_invoiceitems (
    invoiceitem_id INTEGER
);


INSERT INTO dropped_invoiceitems
SELECT invoiceitem_id FROM iip_dropped;

INSERT INTO dropped_invoiceitems
SELECT frame_orders.invoiceitem_id_1 FROM frame_orders
INNER JOIN iip_dropped
    ON frame_orders.item_post_date = iip_dropped.item_post_date
        AND frame_orders.patient_id = iip_dropped.patient_id
        AND frame_orders.product_model = iip_dropped.product_model
        AND frame_orders.service_date = iip_dropped.service_date
WHERE invoiceitem_id_1 IS NOT NULL;
        
INSERT INTO dropped_invoiceitems
SELECT frame_orders.invoiceitem_id_2 FROM frame_orders
INNER JOIN iip_dropped
    ON frame_orders.item_post_date = iip_dropped.item_post_date
        AND frame_orders.patient_id = iip_dropped.patient_id
        AND frame_orders.product_model = iip_dropped.product_model
        AND frame_orders.service_date = iip_dropped.service_date
WHERE invoiceitem_id_1 IS NOT NULL;


-- Compare the invoice items that have valid frame order numbers with the ones that dont.

SELECT iip.invoiceitem_id, product_model, frameorder_id, item_paid, payor_type FROM invoiceitems_products iip
INNER JOIN dropped_invoiceitems dii
ON dii.invoiceitem_id = iip.invoiceitem_id
ORDER BY product_model, frameorder_id;


-- Manually correct the invoice items with invalid frame order numbers. 

UPDATE frame_orders
SET invoiceitem_id_2 = 125124
WHERE frameorder_id = 10463;

UPDATE invoiceitems_products
SET frameorder_id = 10463
WHERE invoiceitem_id = 125124;


UPDATE frame_orders
SET invoiceitem_id_2 = 138146
WHERE frameorder_id = 10429;

UPDATE invoiceitems_products
SET frameorder_id = 10429
WHERE invoiceitem_id = 138146;


UPDATE frame_orders
SET invoiceitem_id_2 = 131086
WHERE frameorder_id = 10434;

UPDATE invoiceitems_products
SET frameorder_id = 10434
WHERE invoiceitem_id = 131086;

DROP TABLE IF EXISTS iip_dropped;
DROP TABLE IF EXISTS dropped_invoiceitems;

ALTER TABLE frame_orders DROP COLUMN count;


-- --------------------------------------------------------------------------------------------------------------------
-- Itentify the frame inventory item for each invoice frame sale.
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE frame_orders DROP COLUMN IF EXISTS framesale_id;
ALTER TABLE frame_orders DROP COLUMN IF EXISTS inventory_id;
ALTER TABLE frame_sales DROP COLUMN IF EXISTS frameorder_id;

ALTER TABLE frame_orders ADD COLUMN framesale_id INTEGER;
ALTER TABLE frame_orders ADD COLUMN inventory_id INTEGER;
ALTER TABLE frame_sales ADD COLUMN frameorder_id INTEGER;

UPDATE frame_orders fo
SET framesale_id = frame_sales.framesale_id
FROM frame_sales
    WHERE fo.product_brand = frame_sales.brand
        AND fo.product_model = frame_sales.model
        AND fo.product_location = frame_sales.location
        AND (fo.item_post_date - frame_sales.post_date) <= 6
        AND (fo.item_post_date - frame_sales.post_date) >= 0;


SELECT COUNT(*) FROM frame_orders
WHERE frame_orders.framesale_id IS NOT NULL;

--      RESULT:  9427
        
SELECT COUNT(*) FROM frame_orders
WHERE frame_orders.framesale_id IS NULL;

--      RESULT:  1004

-- Handle all of the frame sales that have multiple frame orders assigned to them.

-- Load all of the currently identified frame sales into a table 

DROP TABLE IF EXISTS frame_sales_dup;
CREATE TABLE frame_sales_dup AS TABLE frame_sales;

TRUNCATE TABLE frame_sales_dup;

ALTER TABLE frame_sales_dup ADD COLUMN frameorder_count INTEGER;

INSERT INTO frame_sales_dup
SELECT frame_sales.*, COUNT(*) FROM frame_sales
INNER JOIN frame_orders
    ON frame_sales.framesale_id = frame_orders.framesale_id
WHERE frame_orders.framesale_id IS NOT NULL
GROUP BY frame_sales.framesale_id;

--  Show how many dupicates there could be of each frame sale

SELECT frameorder_count, COUNT(frameorder_count) FROM frame_sales_dup
GROUP BY frameorder_count
ORDER BY frame_sales_dup.frameorder_count;

--  RESULTS:    1	8274
--              2	504
--              3	38
--              4	5
--              5	1
--              6	1

-- This indicates that most frame sales have been propely identified.

-- Label the frame sales with their frame orders when there is only one associated frame order.

UPDATE frame_sales_dup fsd
SET frameorder_id = frame_orders.frameorder_id
FROM frame_orders
WHERE frame_orders.framesale_id IS NOT NULL
    AND fsd.framesale_id = frame_orders.framesale_id;

UPDATE frame_sales
SET frameorder_id = frame_orders.frameorder_id
FROM frame_orders
    INNER JOIN frame_sales_dup
    ON frame_orders.frameorder_id = frame_sales_dup.frameorder_id
WHERE frame_sales_dup.frameorder_count = 1
    AND frame_sales.framesale_id = frame_orders.framesale_id;

--  Remove these from the duplicates table.

DELETE FROM frame_sales_dup 
WHERE frameorder_count = 1;


-- Now we will split up the duplicates ARBITRARILY. This mean that for about 549 of these orders, the frame size and color may be switched 
--  with another similar order. Frame sales with from the same week and location and model name may be mislabelled, but there is no way to
--  truly fix these without manually correcting order by order.

--  Collect the frame sales that have multiple associated orders.

ALTER TABLE frame_sales_dup RENAME COLUMN frameorder_id TO frameorder_id_1;
ALTER TABLE frame_sales_dup ADD COLUMN frameorder_id_2 INTEGER;
ALTER TABLE frame_sales_dup ADD COLUMN frameorder_id_3 INTEGER;
ALTER TABLE frame_sales_dup ADD COLUMN frameorder_id_4 INTEGER;
ALTER TABLE frame_sales_dup ADD COLUMN frameorder_id_5 INTEGER;
ALTER TABLE frame_sales_dup ADD COLUMN frameorder_id_6 INTEGER;

UPDATE frame_sales_dup fsd
SET frameorder_id_2 = frame_orders.frameorder_id
FROM frame_orders
WHERE frame_orders.framesale_id IS NOT NULL
    AND fsd.framesale_id = frame_orders.framesale_id
    AND fsd.frameorder_id_1 != frame_orders.frameorder_id;

UPDATE frame_sales_dup fsd
SET frameorder_id_3 = frame_orders.frameorder_id
FROM frame_orders
WHERE frame_orders.framesale_id IS NOT NULL
    AND fsd.framesale_id = frame_orders.framesale_id
    AND fsd.frameorder_id_1 != frame_orders.frameorder_id
    AND fsd.frameorder_id_2 != frame_orders.frameorder_id;

UPDATE frame_sales_dup fsd
SET frameorder_id_4 = frame_orders.frameorder_id
FROM frame_orders
WHERE frame_orders.framesale_id IS NOT NULL
    AND fsd.framesale_id = frame_orders.framesale_id
    AND fsd.frameorder_id_1 != frame_orders.frameorder_id
    AND fsd.frameorder_id_2 != frame_orders.frameorder_id
    AND fsd.frameorder_id_3 != frame_orders.frameorder_id;

UPDATE frame_sales_dup fsd
SET frameorder_id_5 = frame_orders.frameorder_id
FROM frame_orders
WHERE frame_orders.framesale_id IS NOT NULL
    AND fsd.framesale_id = frame_orders.framesale_id
    AND fsd.frameorder_id_1 != frame_orders.frameorder_id
    AND fsd.frameorder_id_2 != frame_orders.frameorder_id
    AND fsd.frameorder_id_3 != frame_orders.frameorder_id
    AND fsd.frameorder_id_4 != frame_orders.frameorder_id;

UPDATE frame_sales_dup fsd
SET frameorder_id_6 = frame_orders.frameorder_id
FROM frame_orders
WHERE frame_orders.framesale_id IS NOT NULL
    AND fsd.framesale_id = frame_orders.framesale_id
    AND fsd.frameorder_id_1 != frame_orders.frameorder_id
    AND fsd.frameorder_id_2 != frame_orders.frameorder_id
    AND fsd.frameorder_id_3 != frame_orders.frameorder_id
    AND fsd.frameorder_id_4 != frame_orders.frameorder_id
    AND fsd.frameorder_id_5 != frame_orders.frameorder_id;

--  Arbitrarily assign a smilar frame sale to each duplicate order.
    
ALTER TABLE frame_sales_dup RENAME COLUMN framesale_id TO framesale_id_1;
ALTER TABLE frame_sales_dup ADD COLUMN framesale_id_2 INTEGER;
ALTER TABLE frame_sales_dup ADD COLUMN framesale_id_3 INTEGER;
ALTER TABLE frame_sales_dup ADD COLUMN framesale_id_4 INTEGER;
ALTER TABLE frame_sales_dup ADD COLUMN framesale_id_5 INTEGER;
ALTER TABLE frame_sales_dup ADD COLUMN framesale_id_6 INTEGER;

UPDATE frame_sales_dup fsd
SET framesale_id_2 = frame_sales.framesale_id
FROM frame_sales
    INNER JOIN frame_orders
    ON frame_orders.product_model = frame_sales.model
        AND frame_orders.product_brand = frame_sales.brand
        AND frame_orders.product_location = frame_sales.location
        AND (frame_orders.item_post_date - frame_sales.post_date) <= 6
        AND (frame_orders.item_post_date - frame_sales.post_date) >= 0
WHERE 
    fsd.frameorder_id_2 = frame_orders.frameorder_id
    AND fsd.framesale_id_1 != frame_sales.framesale_id;
    
    
UPDATE frame_sales_dup fsd
SET framesale_id_3 = frame_sales.framesale_id
FROM frame_sales
    INNER JOIN frame_orders
    ON frame_orders.product_model = frame_sales.model
        AND frame_orders.product_brand = frame_sales.brand
        AND frame_orders.product_location = frame_sales.location
        AND (frame_orders.item_post_date - frame_sales.post_date) <= 6
        AND (frame_orders.item_post_date - frame_sales.post_date) >= 0
WHERE 
    fsd.frameorder_id_3 = frame_orders.frameorder_id
    AND fsd.framesale_id_1 != frame_sales.framesale_id
    AND fsd.framesale_id_2 != frame_sales.framesale_id;
    
UPDATE frame_sales_dup fsd
SET framesale_id_4 = frame_sales.framesale_id
FROM frame_sales
    INNER JOIN frame_orders
    ON frame_orders.product_model = frame_sales.model
        AND frame_orders.product_brand = frame_sales.brand
        AND frame_orders.product_location = frame_sales.location
        AND (frame_orders.item_post_date - frame_sales.post_date) <= 6
        AND (frame_orders.item_post_date - frame_sales.post_date) >= 0
WHERE 
    fsd.frameorder_id_4 = frame_orders.frameorder_id
    AND fsd.framesale_id_1 != frame_sales.framesale_id
    AND fsd.framesale_id_2 != frame_sales.framesale_id
    AND fsd.framesale_id_3 != frame_sales.framesale_id;
    
UPDATE frame_sales_dup fsd
SET framesale_id_5 = frame_sales.framesale_id
FROM frame_sales
    INNER JOIN frame_orders
    ON frame_orders.product_model = frame_sales.model
        AND frame_orders.product_brand = frame_sales.brand
        AND frame_orders.product_location = frame_sales.location
        AND (frame_orders.item_post_date - frame_sales.post_date) <= 6
        AND (frame_orders.item_post_date - frame_sales.post_date) >= 0
WHERE 
    fsd.frameorder_id_5 = frame_orders.frameorder_id
    AND fsd.framesale_id_1 != frame_sales.framesale_id
    AND fsd.framesale_id_2 != frame_sales.framesale_id
    AND fsd.framesale_id_3 != frame_sales.framesale_id
    AND fsd.framesale_id_4 != frame_sales.framesale_id;
    
UPDATE frame_sales_dup fsd
SET framesale_id_6 = frame_sales.framesale_id
FROM frame_sales
    INNER JOIN frame_orders
    ON frame_orders.product_model = frame_sales.model
        AND frame_orders.product_brand = frame_sales.brand
        AND frame_orders.product_location = frame_sales.location
        AND (frame_orders.item_post_date - frame_sales.post_date) <= 6
        AND (frame_orders.item_post_date - frame_sales.post_date) >= 0
WHERE 
    fsd.frameorder_id_6 = frame_orders.frameorder_id
    AND fsd.framesale_id_1 != frame_sales.framesale_id
    AND fsd.framesale_id_2 != frame_sales.framesale_id
    AND fsd.framesale_id_3 != frame_sales.framesale_id
    AND fsd.framesale_id_4 != frame_sales.framesale_id
    AND fsd.framesale_id_5 != frame_sales.framesale_id;
    


-- Label the new frame sales with their new corresponding frame orders.

UPDATE frame_orders
SET framesale_id = fsd.framesale_id_1
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_1 IS NOT NULL
    AND fsd.frameorder_id_1 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_1;

UPDATE frame_sales
SET frameorder_id = fsd.frameorder_id_1
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_1 IS NOT NULL
    AND fsd.frameorder_id_1 IS NOT NULL
    AND frame_sales.framesale_id = fsd.framesale_id_1;


UPDATE frame_orders
SET framesale_id = fsd.framesale_id_2
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_2 IS NOT NULL
    AND fsd.frameorder_id_2 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_2;

UPDATE frame_sales
SET frameorder_id = fsd.frameorder_id_2
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_2 IS NOT NULL
    AND fsd.frameorder_id_2 IS NOT NULL
    AND frame_sales.framesale_id = fsd.framesale_id_2;


UPDATE frame_orders
SET framesale_id = fsd.framesale_id_3
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_3 IS NOT NULL
    AND fsd.frameorder_id_3 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_3;

UPDATE frame_sales
SET frameorder_id = fsd.frameorder_id_3
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_3 IS NOT NULL
    AND fsd.frameorder_id_3 IS NOT NULL
    AND frame_sales.framesale_id = fsd.framesale_id_3;
    

UPDATE frame_orders
SET framesale_id = fsd.framesale_id_4
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_4 IS NOT NULL
    AND fsd.frameorder_id_4 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_4;

UPDATE frame_sales
SET frameorder_id = fsd.frameorder_id_4
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_4 IS NOT NULL
    AND fsd.frameorder_id_4 IS NOT NULL
    AND frame_sales.framesale_id = fsd.framesale_id_4;


UPDATE frame_orders
SET framesale_id = fsd.framesale_id_5
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_5 IS NOT NULL
    AND fsd.frameorder_id_5 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_5;

UPDATE frame_sales
SET frameorder_id = fsd.frameorder_id_5
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_5 IS NOT NULL
    AND fsd.frameorder_id_5 IS NOT NULL
    AND frame_sales.framesale_id = fsd.framesale_id_5;


UPDATE frame_orders
SET framesale_id = fsd.framesale_id_6
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_6 IS NOT NULL
    AND fsd.frameorder_id_6 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_6;

UPDATE frame_sales
SET frameorder_id = fsd.frameorder_id_6
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_6 IS NOT NULL
    AND fsd.frameorder_id_6 IS NOT NULL
    AND frame_sales.framesale_id = fsd.framesale_id_6;


--  Delete the duplicates where all duplicates had corresponding additional frame sales.

DELETE FROM frame_sales_dup
WHERE frame_sales_dup.framesale_id_2 IS NOT NULL
    AND frame_sales_dup.frameorder_count = 2;

DELETE FROM frame_sales_dup
WHERE frame_sales_dup.framesale_id_3 IS NOT NULL
    AND frame_sales_dup.frameorder_count = 3;

DELETE FROM frame_sales_dup
WHERE frame_sales_dup.framesale_id_4 IS NOT NULL
    AND frame_sales_dup.frameorder_count = 4;

DELETE FROM frame_sales_dup
WHERE frame_sales_dup.framesale_id_5 IS NOT NULL
    AND frame_sales_dup.frameorder_count = 5;

DELETE FROM frame_sales_dup
WHERE frame_sales_dup.framesale_id_6 IS NOT NULL
    AND frame_sales_dup.frameorder_count = 6;


--  Remove the frame sale from each frame order (invoice item) that was a duplicate but where an additional frame sale could not be identified.

UPDATE frame_orders
SET framesale_id = NULL
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_2 IS NULL
    AND fsd.frameorder_id_2 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_2
    AND fsd.frameorder_count = 2;

UPDATE frame_orders
SET framesale_id = NULL
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_3 IS NULL
    AND fsd.frameorder_id_3 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_3
    AND fsd.frameorder_count = 3;

UPDATE frame_orders
SET framesale_id = NULL
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_4 IS NULL
    AND fsd.frameorder_id_4 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_4
    AND fsd.frameorder_count = 4;

UPDATE frame_orders
SET framesale_id = NULL
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_5 IS NULL
    AND fsd.frameorder_id_5 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_5
    AND fsd.frameorder_count = 5;

UPDATE frame_orders
SET framesale_id = NULL
FROM frame_sales_dup fsd 
WHERE fsd.framesale_id_6 IS NULL
    AND fsd.frameorder_id_6 IS NOT NULL
    AND frame_orders.frameorder_id = fsd.frameorder_id_6
    AND fsd.frameorder_count = 6;


-- Assess the success of the matching/sorting process

SELECT COUNT(framesale_id) as c, framesale_id FROM frame_orders
GROUP BY framesale_id
ORDER BY c DESC
LIMIT 10;

SELECT COUNT(*) FROM frame_sales;   --  RESULT:     10417

SELECT COUNT(*) FROM frame_sales
WHERE frameorder_id IS NOT NULL;   --  RESULT:     9206

SELECT COUNT(*) FROM frame_orders;   --  RESULT:     10431

SELECT COUNT(*) FROM frame_orders
WHERE framesale_id IS NOT NULL;   --  RESULT:     9213

SELECT * FROM frame_sales_dup
ORDER BY frameorder_count;
