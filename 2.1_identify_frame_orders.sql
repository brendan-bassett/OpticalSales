
/*
-----------------------------------------------------------------------------------------------------------------------
        2.1 IDENTIFY FRAME ORDERS
            
       Group the invoice items that represent individual frame orders. 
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
    item_count SMALLINT,
    frameorder_id INTEGER PRIMARY KEY
);

CREATE SEQUENCE IF NOT EXISTS frameorder_id_seq
START 283798
INCREMENT BY 11;

INSERT INTO frame_orders
SELECT service_date, post_date, brand, model, SUM(ii_frames.paid), unit_price, product_location, patient_id, 
            COUNT(*), nextval('frameorder_id_seq')
FROM ii_frames
GROUP BY service_date, post_date, brand, model, unit_price, product_location, patient_id;


--  This a one-to-many relationship to invoice items. We make an extra table connecting frame orders and invoice items, 
--      since there's a variable amount of invoice items associated with each frame order.


DROP TABLE IF EXISTS fo_ii_ids;
CREATE TABLE fo_ii_ids (

    frameorder_id INTEGER,
    ii_id INTEGER
);


INSERT INTO fo_ii_ids
SELECT fo.frameorder_id, ii.ii_id
FROM frame_orders fo
JOIN ii_frames ii
ON ii.service_date = fo.service_date
    AND ii.post_date = fo.post_date
    AND ii.brand = fo.brand
    AND ii.model = fo.model
    AND ii.unit_price = fo.unit_price
    AND ii.product_location = fo.product_location
    AND ii.patient_id = fo.patient_id;


-- Verify that all invoice items have been assigned frame order numbers.

SELECT * FROM ii_frames 
LEFT JOIN fo_ii_ids
ON ii_frames.ii_id = fo_ii_ids.ii_id
WHERE fo_ii_ids.frameorder_id IS NULL;


-- OUTPUT RESULTS based on this simple grouping.

SELECT COUNT(*) as frame_orders_count FROM frame_orders;
SELECT COUNT(*) as frame_sales_count FROM frame_sales;

SELECT COUNT(*) as extra_paid_single_items_count FROM frame_orders WHERE total_paid > unit_price AND item_count = 1;
SELECT COUNT(*) as extra_paid_multiple_items_count FROM frame_orders WHERE total_paid > unit_price AND item_count > 1;
SELECT COUNT(*) as zero_paid_single_items_count FROM frame_orders WHERE total_paid = 0 AND item_count = 1;
SELECT COUNT(*) as zero_paid_multiple_items_count FROM frame_orders WHERE total_paid = 0 AND item_count > 1;


-- --------------------------------------------------------------------------------------------------------------------
-- Identify the frame orders that may contain sales of multiple similar frames.
-- --------------------------------------------------------------------------------------------------------------------

-- Create a temporary table for invoice items that might be duplicates

DROP TABLE IF EXISTS ii_multiples;
CREATE TABLE ii_multiples AS TABLE ii_frames WITH NO DATA;

INSERT INTO ii_multiples
SELECT ii.* 
FROM ii_frames ii
JOIN fo_ii_ids
    ON fo_ii_ids.ii_id = ii.ii_id
JOIN frame_orders fo
    ON fo_ii_ids.frameorder_id = fo.frameorder_id
WHERE fo.total_paid > fo.unit_price
ORDER BY fo.frameorder_id;

DELETE FROM ii_multiples
WHERE paid = 0;


DROP TABLE IF EXISTS multi_count;
CREATE TABLE multi_count (
    item_count SMALLINT,
    frameorder_id INTEGER
);


INSERT INTO multi_count
SELECT COUNT(*) as c, frameorder_id 
FROM ii_multiples
JOIN fo_ii_ids
ON ii_multiples.ii_id = fo_ii_ids.ii_id
GROUP BY frameorder_id;


ALTER TABLE multi_count ADD COLUMN total_paid NUMERIC(8, 2);
ALTER TABLE multi_count ADD COLUMN unit_price NUMERIC(6, 2);

UPDATE multi_count
SET total_paid = frame_orders.total_paid,
    unit_price = frame_orders.unit_price
FROM frame_orders
WHERE multi_count.frameorder_id = frame_orders.frameorder_id;

    -- The remaining orders where paid > price are mostly non-rx with tax. Remove them from the multiples list.

DELETE FROM ii_multiples
USING fo_ii_ids
JOIN multi_count
    ON fo_ii_ids.frameorder_id = multi_count.frameorder_id
WHERE ii_multiples.ii_id = fo_ii_ids.ii_id
    AND item_count = 1;

DELETE FROM multi_count
WHERE item_count = 1;


    -- "Patient/Insurance" pairs of invoices are likely to relate to the same order and not representative of 
    --      two separate orders. The difference in cost vs payment is likely due to a clerical error in 
    --      insurance processing.

DELETE FROM multi_count
USING ii_multiples iim1
JOIN fo_ii_ids foi1
    ON iim1.ii_id = foi1.ii_id
JOIN ii_multiples iim2
    ON iim1.ii_id != iim2.ii_id
JOIN fo_ii_ids foi2
    ON iim2.ii_id = foi2.ii_id
        AND foi1.frameorder_id = foi2.frameorder_id
WHERE multi_count.item_count = 2
    AND multi_count.frameorder_id = foi1.frameorder_id
    AND iim1.payor_type = 'patient'
    AND iim2.payor_type = 'insurance';

DELETE FROM ii_multiples
USING fo_ii_ids
WHERE ii_multiples.ii_id = fo_ii_ids.ii_id
    AND fo_ii_ids.frameorder_id NOT IN (SELECT frameorder_id FROM multi_count);


-- --------------------------------------------------------------------------------------------------------------------
--   Split 2-part multiples
-- --------------------------------------------------------------------------------------------------------------------

Alter TABLE multi_count ADD COLUMN ii_id1 INTEGER;
Alter TABLE multi_count ADD COLUMN ii_id2 INTEGER;
Alter TABLE multi_count ADD COLUMN frameorder_id_new INTEGER;

UPDATE multi_count
SET ii_id1 = ii_multiples.ii_id
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 2
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id;

UPDATE multi_count
SET ii_id2 = ii_multiples.ii_id,
    frameorder_id_new = nextval('frameorder_id_seq')
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 2
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_id1 != ii_multiples.ii_id;


INSERT INTO frame_orders
SELECT service_date, post_date, brand, model, paid, iim.unit_price, product_location, patient_id, 1, frameorder_id_new
FROM ii_multiples iim
JOIN multi_count
ON iim.ii_id = multi_count.ii_id2;

UPDATE fo_ii_ids
SET frameorder_id = frameorder_id_new
FROM multi_count
WHERE fo_ii_ids.frameorder_id = multi_count.frameorder_id
    AND multi_count.item_count = 2
    AND fo_ii_ids.ii_id = multi_count.ii_id2;

-- We will refresh the frame_orders list at the end of sorting everything in multi_count. It's just easier.

DELETE FROM multi_count
WHERE item_count = 2;


-- --------------------------------------------------------------------------------------------------------------------
--   Split 3-item multiples
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE multi_count ADD COLUMN ii_id3 INTEGER;

--      Assume at least one is a patient invoice

UPDATE multi_count
SET ii_id1 = ii_multiples.ii_id
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 3
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_multiples.payor_type = 'patient';


-- 3-way even split - patient, patient, patient

Alter TABLE multi_count RENAME COLUMN frameorder_id_new TO frameorder_id_new1;
Alter TABLE multi_count ADD COLUMN frameorder_id_new2 INTEGER;

UPDATE multi_count
SET ii_id2 = ii_multiples.ii_id
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 3
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_id1 != ii_multiples.ii_id
    AND ii_multiples.payor_type = 'patient';
    
UPDATE multi_count
SET ii_id3 = ii_multiples.ii_id
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 3
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_id1 != ii_multiples.ii_id
    AND ii_id2 != ii_multiples.ii_id
    AND ii_multiples.payor_type = 'patient';

UPDATE multi_count
SET frameorder_id_new1 = nextval('frameorder_id_seq'),
    frameorder_id_new2 = nextval('frameorder_id_seq')
WHERE item_count = 3
    AND ii_id3 IS NOT NULL;

    
INSERT INTO frame_orders
SELECT service_date, post_date, brand, model, paid, iim.unit_price, product_location, patient_id, 1, frameorder_id_new1
FROM ii_multiples iim
JOIN fo_ii_ids
    ON iim.ii_id = fo_ii_ids.ii_id
JOIN multi_count
ON multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL;
    
INSERT INTO frame_orders
SELECT service_date, post_date, brand, model, paid, iim.unit_price, product_location, patient_id, 1, frameorder_id_new2
FROM ii_multiples iim
JOIN fo_ii_ids
    ON iim.ii_id = fo_ii_ids.ii_id
JOIN multi_count
ON multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL;


UPDATE fo_ii_ids
SET frameorder_id = frameorder_id_new1
FROM multi_count
WHERE fo_ii_ids.frameorder_id = multi_count.frameorder_id
    AND multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL
    AND fo_ii_ids.ii_id = multi_count.ii_id1;

UPDATE fo_ii_ids
SET frameorder_id = frameorder_id_new2
FROM multi_count
WHERE fo_ii_ids.frameorder_id = multi_count.frameorder_id
    AND multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL
    AND fo_ii_ids.ii_id = multi_count.ii_id2;

-- We will refresh the frame_orders list at the end of sorting everything in multi_count. It's just easier.

DELETE FROM multi_count
WHERE multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL;


-- 2-way split

Alter TABLE multi_count RENAME COLUMN frameorder_id_new1 TO frameorder_id_new;
Alter TABLE multi_count DROP COLUMN frameorder_id_new2;

UPDATE multi_count
SET ii_id1 = NULL,
    ii_id2 = NULL,
    ii_id3 = NULL;

--      separate out by paid amount

    -- assume there is only one insurance invoice

ALTER TABLE multi_count ADD COLUMN ii_paid1 NUMERIC(7, 2);
ALTER TABLE multi_count ADD COLUMN ii_paid2 NUMERIC(7, 2);
ALTER TABLE multi_count ADD COLUMN ii_paid3 NUMERIC(7, 2);


UPDATE multi_count
SET ii_id1 = ii_multiples.ii_id,
    ii_paid1 = ii_multiples.paid
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 3
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_multiples.payor_type = 'patient';

UPDATE multi_count
SET ii_id1 = CASE WHEN ii_multiples.paid > ii_paid1 THEN ii_id1 ELSE ii_multiples.ii_id END,
    ii_paid1 = CASE WHEN ii_multiples.paid > ii_paid1 THEN ii_paid1 ELSE ii_multiples.paid END,
    ii_id2 = CASE WHEN ii_multiples.paid <= ii_paid1 THEN ii_multiples.ii_id ELSE ii_id1 END,
    ii_paid2 = CASE WHEN ii_multiples.paid <= ii_paid1 THEN ii_multiples.paid ELSE ii_paid1 END 
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 3
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_id1 != ii_multiples.ii_id
    AND ii_multiples.payor_type = 'patient';
    
UPDATE multi_count
SET ii_id3 = ii_multiples.ii_id,
    ii_paid3 = ii_multiples.paid
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 3
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_id1 != ii_multiples.ii_id
    AND ii_id2 != ii_multiples.ii_id;


    -- split off the invoice item that paid the most

UPDATE multi_count
SET frameorder_id_new = nextval('frameorder_id_seq')
WHERE item_count = 3
    AND ii_id3 IS NOT NULL;

INSERT INTO frame_orders
SELECT service_date, post_date, brand, model, paid, iim.unit_price, product_location, patient_id, 1, frameorder_id_new
FROM ii_multiples iim
JOIN fo_ii_ids
    ON iim.ii_id = fo_ii_ids.ii_id
JOIN multi_count
ON fo_ii_ids.frameorder_id = multi_count.frameorder_id
    AND multi_count.item_count = 3
    AND iim.ii_id = multi_count.ii_id1;

UPDATE fo_ii_ids
SET frameorder_id = frameorder_id_new
FROM multi_count
WHERE fo_ii_ids.frameorder_id = fo_ii_ids.frameorder_id
    AND multi_count.item_count = 3
    AND fo_ii_ids.ii_id = multi_count.ii_id1;

-- We will refresh the frame_orders list at the end of sorting everything in multi_count. It's just easier.

DELETE FROM multi_count
WHERE multi_count.item_count = 3;


-- --------------------------------------------------------------------------------------------------------------------
--   Split 4-part multiples
-- --------------------------------------------------------------------------------------------------------------------

-- Assume it is two insurance/patient pairs.

ALTER TABLE multi_count RENAME COLUMN ii_id1 TO ii_id_ins1;
ALTER TABLE multi_count RENAME COLUMN ii_id2 TO ii_id_ins2;
ALTER TABLE multi_count RENAME COLUMN ii_id3 TO ii_id_pt1;
ALTER TABLE multi_count ADD COLUMN ii_id_pt2 INTEGER;

ALTER TABLE multi_count RENAME COLUMN ii_paid1 TO ii_paid_ins1;
ALTER TABLE multi_count RENAME COLUMN ii_paid2 TO ii_paid_ins2;
ALTER TABLE multi_count RENAME COLUMN ii_paid3 TO ii_paid_pt1;
ALTER TABLE multi_count ADD COLUMN ii_paid_pt2 NUMERIC(7, 2);


UPDATE multi_count
SET ii_id_ins1 = ii_multiples.ii_id,
    ii_paid_ins1 = ii_multiples.paid
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.item_count = 4
    AND multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_multiples.payor_type = 'insurance';
    
UPDATE multi_count
SET ii_id_ins2 = ii_multiples.ii_id,
    ii_paid_ins2 = ii_multiples.paid
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_multiples.payor_type = 'insurance'
    AND ii_multiples.ii_id != multi_count.ii_id_ins1;
    
UPDATE multi_count
SET ii_id_pt1 = ii_multiples.ii_id,
    ii_paid_pt1 = ii_multiples.paid
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_multiples.payor_type = 'patient'
    AND ii_multiples.paid + ii_paid_ins1 <= multi_count.unit_price;
    
UPDATE multi_count
SET ii_id_pt2 = ii_multiples.ii_id,
    ii_paid_pt2 = ii_multiples.paid
FROM ii_multiples
JOIN fo_ii_ids
    ON ii_multiples.ii_id = fo_ii_ids.ii_id
WHERE multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND ii_multiples.payor_type = 'patient'
    AND ii_multiples.ii_id != ii_id_pt1
    AND ii_multiples.paid + ii_paid_ins2 <= multi_count.unit_price;
    

UPDATE multi_count
SET frameorder_id_new = nextval('frameorder_id_seq')
WHERE item_count = 4;


INSERT INTO frame_orders
SELECT service_date, post_date, brand, model, 
        (multi_count.ii_paid_pt1 + multi_count.ii_paid_ins1), 
        iim.unit_price, product_location, patient_id, 2, frameorder_id_new
FROM ii_multiples iim
JOIN fo_ii_ids
    ON iim.ii_id = fo_ii_ids.ii_id
JOIN multi_count
    ON multi_count.frameorder_id = fo_ii_ids.frameorder_id
        AND multi_count.item_count = 4
        AND iim.ii_id = multi_count.ii_id_pt1;

UPDATE fo_ii_ids
SET frameorder_id = multi_count.frameorder_id_new
FROM multi_count
WHERE multi_count.item_count = 4
    AND (fo_ii_ids.ii_id = multi_count.ii_id_pt1
        OR fo_ii_ids.ii_id = multi_count.ii_id_ins1);

-- We will refresh the frame_orders list at the end of sorting everything in multi_count. It's just easier.

DELETE FROM multi_count
WHERE multi_count.item_count = 4;


-- See if there are any item multiples remaining

SELECT COUNT(*) as multi_count_remaining_items FROM multi_count;

-- Clean up

DROP TABLE IF EXISTS multi_count;

-- Refresh the frame_orders table to make sure total_paid and item_count are correct.

UPDATE frame_orders
SET total_paid = (SELECT SUM(ii_frames.paid) 
                    FROM ii_frames
                    JOIN fo_ii_ids
                        ON fo_ii_ids.ii_id = ii_frames.ii_id
                    WHERE frame_orders.frameorder_id = fo_ii_ids.frameorder_id),
    item_count = (SELECT COUNT(ii_frames.paid) 
                    FROM ii_frames
                    JOIN fo_ii_ids
                        ON fo_ii_ids.ii_id = ii_frames.ii_id
                    WHERE frame_orders.frameorder_id = fo_ii_ids.frameorder_id);

                    
-- Assess how many frames are removed from inventory (frame_sales) vs how may are on invoices (frame_orders).

SELECT COUNT(*) as frame_orders_after_splitting FROM frame_orders;
SELECT COUNT(*) as frame_sales_count FROM frame_sales;


-- --------------------------------------------------------------------------------------------------------------------
--    Create a save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save21_contacts_inventory;
DROP TABLE IF EXISTS save21_frame_inventory;
DROP TABLE IF EXISTS save21_frame_orders;
DROP TABLE IF EXISTS save21_fo_ii_ids;
DROP TABLE IF EXISTS save21_frame_sales;
DROP TABLE IF EXISTS save21_weekly_inventory;

DROP TABLE IF EXISTS save21_framebrandcategory;
DROP TABLE IF EXISTS save21_framebrandcategory_key;

DROP TABLE IF EXISTS save21_employees;
DROP TABLE IF EXISTS save21_patients;
DROP TABLE IF EXISTS save21_providers;

DROP TABLE IF EXISTS save21_ii_adhoc;
DROP TABLE IF EXISTS save21_ii_contacts;
DROP TABLE IF EXISTS save21_ii_frames;
DROP TABLE IF EXISTS save21_ii_lenses;
DROP TABLE IF EXISTS save21_ii_other;
DROP TABLE IF EXISTS save21_ii_otherproducts;
DROP TABLE IF EXISTS save21_ii_services;
DROP TABLE IF EXISTS save21_invoices;


CREATE TABLE save21_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save21_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save21_frame_orders AS TABLE frame_orders;
CREATE TABLE save21_fo_ii_ids AS TABLE fo_ii_ids;
CREATE TABLE save21_frame_sales AS TABLE frame_sales;
CREATE TABLE save21_weekly_inventory AS TABLE weekly_inventory;

CREATE TABLE save21_framebrandcategory AS TABLE framebrandcategory;
CREATE TABLE save21_framebrandcategory_key AS TABLE framebrandcategory_key;

CREATE TABLE save21_employees AS TABLE employees;
CREATE TABLE save21_patients AS TABLE patients;
CREATE TABLE save21_providers AS TABLE providers;

CREATE TABLE save21_ii_adhoc AS TABLE ii_adhoc;
CREATE TABLE save21_ii_contacts AS TABLE ii_contacts;
CREATE TABLE save21_ii_frames AS TABLE ii_frames;
CREATE TABLE save21_ii_lenses AS TABLE ii_lenses;
CREATE TABLE save21_ii_other AS TABLE ii_other;
CREATE TABLE save21_ii_otherproducts AS TABLE ii_otherproducts;
CREATE TABLE save21_ii_services AS TABLE ii_services;
CREATE TABLE save21_invoices AS TABLE invoices;

