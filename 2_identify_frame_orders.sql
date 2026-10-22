
/*
-----------------------------------------------------------------------------------------------------------------------
        2. IDENTIFY FRAME ORDERS
            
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
ALTER TABLE ii_other ADD PRIMARY KEY (ii_id);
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

-- Create a temporary table for invoice items that might be multiples, 
--      meaning they might be multiple invoice items representing multiple frame orders, 
--      which are currently grouped into one single frame order and need to be separated

DROP TABLE IF EXISTS ii_multiples;
CREATE TABLE ii_multiples AS TABLE ii_frames WITH NO DATA;

--  Any frame order where the total paid is greater than the unit price is a good indication it has multiple 
--      invoice items that need to be split up. Create a list of all of these possible invoice items.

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


--  From this lists of invoice items we will collect all the distinct frame orders and count the number 
--      of invoice items attached to each one. This will affect how we choose to divide the invoice items later on.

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

    -- The remaining orders with only one invoice item where paid > price are mostly non-rx with tax. 
    -- Remove them from the multiples list.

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
ON multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND iim.ii_id = multi_count.ii_id2
    AND multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL;
    
INSERT INTO frame_orders
SELECT service_date, post_date, brand, model, paid, iim.unit_price, product_location, patient_id, 1, frameorder_id_new2
FROM ii_multiples iim
JOIN fo_ii_ids
    ON iim.ii_id = fo_ii_ids.ii_id
JOIN multi_count
ON multi_count.frameorder_id = fo_ii_ids.frameorder_id
    AND iim.ii_id = multi_count.ii_id3
    AND multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL;


UPDATE fo_ii_ids
SET frameorder_id = frameorder_id_new1
FROM multi_count
WHERE fo_ii_ids.frameorder_id = multi_count.frameorder_id
    AND multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL
    AND fo_ii_ids.ii_id = multi_count.ii_id2;

UPDATE fo_ii_ids
SET frameorder_id = frameorder_id_new2
FROM multi_count
WHERE fo_ii_ids.frameorder_id = multi_count.frameorder_id
    AND multi_count.item_count = 3
    AND multi_count.ii_id3 IS NOT NULL
    AND fo_ii_ids.ii_id = multi_count.ii_id3;

-- We will refresh the total paid amounts and such in frame_orders at the end of sorting everything in multi_count. 
--      It's just easier. For now we created the new frame orders and linked the correct invoice items to them.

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
-- Identify the frame inventory item for each frame order
-- --------------------------------------------------------------------------------------------------------------------

--      We do this by matching frame sales (frames sold from inventory) with frame orders (groups of invoice items). 

-- Create a separate table for groups of similar frame sales for the matching proces.


DROP TABLE IF EXISTS frame_sales_multi;
CREATE TABLE frame_sales_multi (
    start_date DATE,
    end_date DATE,
    location VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    fs_count SMALLINT
);

INSERT INTO frame_sales_multi
SELECT start_date, end_date, frame_sales.location, brand, model, COUNT(*)
FROM frame_sales
JOIN frame_inventory
ON frame_sales.inventory_id = frame_inventory.inventory_id
GROUP BY start_date, end_date, frame_sales.location, brand, model;

SELECT fs_count, COUNT(fs_count)
FROM frame_sales_multi
GROUP BY fs_count ORDER BY fs_count;


-- Pair frame orders with matching frame sales. Frame sales with multiple frame order matches will be aribtrarily paired off.

--      We use a funcion so this matching process can be completed multiple times.

ALTER TABLE frame_orders ADD COLUMN framesale_id INTEGER;
ALTER TABLE frame_sales_multi ADD COLUMN framesale_id INTEGER;
ALTER TABLE frame_sales_multi ADD COLUMN frameorder_id INTEGER;
ALTER TABLE frame_sales ADD COLUMN frameorder_id INTEGER;


CREATE OR REPLACE FUNCTION pair_orders_sales (iterator SMALLINT)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        s TEXT;

    BEGIN

        WHILE iterator >= 0 LOOP

            UPDATE frame_sales_multi
            SET frameorder_id = NULL,
                framesale_id = NULL;

            UPDATE frame_sales_multi fsm
            SET framesale_id = fs.framesale_id
            FROM frame_sales fs
            JOIN frame_inventory fi
            ON fs.inventory_id = fi.inventory_id
            WHERE fs.frameorder_id IS NULL
                AND fsm.start_date = fs.start_date
                AND fsm.end_date = fs.end_date
                AND fsm.location = fs.location
                AND fsm.brand = fi.brand
                AND fsm.model = fi.model;
               
            UPDATE frame_sales_multi fsm
            SET frameorder_id = fo.frameorder_id
            FROM frame_orders fo
            WHERE fo.framesale_id IS NULL
                AND fo.brand = fsm.brand
                AND fo.model = fsm.model
                AND fo.product_location = fsm.location
                AND fo.post_date >= fsm.start_date
                AND fo.post_date <= fsm.end_date;
            
            UPDATE frame_orders fo
            SET framesale_id = fsm.framesale_id
            FROM frame_sales_multi fsm
            WHERE fsm.framesale_id IS NOT NULL
                AND fsm.frameorder_id IS NOT NULL
                AND fo.frameorder_id = fsm.frameorder_id;
            
            UPDATE frame_sales fs
            SET frameorder_id = fsm.frameorder_id
            FROM frame_sales_multi fsm
            WHERE fsm.framesale_id IS NOT NULL
                AND fsm.frameorder_id IS NOT NULL
                AND fs.framesale_id = fsm.framesale_id;
            
            DELETE FROM frame_sales_multi fsm
            WHERE fsm.framesale_id IS NULL
                OR fsm.frameorder_id IS NULL;

            RAISE INFO 'iterator countdown: %      remaining to be matched: %', iterator::VARCHAR, (SELECT COUNT(*)::VARCHAR FROM frame_sales_multi);

            iterator := iterator - 1;

        END LOOP;
        

        RETURN FORMAT('iterator %s', iterator);

    END;

$$;


SELECT pair_orders_sales (iterator => (SELECT MAX(fs_count)::SMALLINT FROM frame_sales_multi));


DROP TABLE IF EXISTS frame_sales_multi;


-- --------------------------------------------------------------------------------------------------------------------
--  Create new frame sales matching frame orders for clip-ons
-- --------------------------------------------------------------------------------------------------------------------

-- Clip-ons are frequently added to invoices, but not taken from inventory.

-- Add in frame sales that match the custom clip-ons

INSERT INTO frame_sales (batch_name, start_date, avg_age, end_date, framesale_id, location, inventory_id, frameorder_id)
SELECT 'OTHER', fo.post_date, 0.0, fo.post_date, 
        nextval('framesale_id_seq'), fo.product_location, inv.inventory_id, fo.frameorder_id
FROM frame_orders fo
INNER JOIN frame_inventory inv
ON fo.product_location = inv.location
    AND fo.brand = inv.brand
    AND fo.model = inv.model
WHERE fo.framesale_id IS NULL
    AND fo.brand LIKE '%clip%';


-- Add in frame sales that match Zeal goggle inserts

INSERT INTO frame_sales (batch_name, start_date, avg_age, end_date, framesale_id, location, inventory_id, frameorder_id)
SELECT 'OTHER', fo.post_date, 0.0, fo.post_date, 
        nextval('framesale_id_seq'), fo.product_location, inv.inventory_id, fo.frameorder_id
FROM frame_orders fo
INNER JOIN frame_inventory inv
    ON fo.product_location = inv.location
        AND fo.brand = inv.brand
        AND fo.model = inv.model
WHERE fo.framesale_id IS NULL
    AND fo.brand = 'zeal ski';


-- Add in frame sales that match Moscot clips

INSERT INTO frame_sales (batch_name, start_date, avg_age, end_date, framesale_id, location, inventory_id, frameorder_id)
SELECT 'OTHER', fo.post_date, 0.0, fo.post_date, 
        nextval('framesale_id_seq'), fo.product_location, inv.inventory_id, fo.frameorder_id
FROM frame_orders fo
INNER JOIN frame_inventory inv
    ON fo.product_location = inv.location
        AND fo.brand = inv.brand
        AND fo.model = inv.model
WHERE fo.framesale_id IS NULL
    AND fo.brand = 'moscot'
    AND fo.model LIKE '%clip%';


-- Update frame orders with the new frame sales.

UPDATE frame_orders
SET framesale_id = frame_sales.framesale_id
FROM frame_sales
WHERE frame_orders.framesale_id IS NULL
    AND (frame_orders.brand = 'clip on'
        OR frame_orders.brand = 'zeal ski')
    AND frame_orders.frameorder_id = frame_sales.frameorder_id;
                
UPDATE frame_orders
SET framesale_id = frame_sales.framesale_id
FROM frame_sales
WHERE frame_orders.framesale_id IS NULL
    AND frame_orders.brand = 'moscot'
    AND frame_orders.model LIKE '%clip%'
    AND frame_orders.frameorder_id = frame_sales.frameorder_id;


-- Show that no each frame order has been paired with a distinct frame sale.

SELECT framesale_id as duplicate_matched_framesales FROM frame_orders
GROUP BY framesale_id
HAVING count(DISTINCT framesale_id) > 1;


-- --------------------------------------------------------------------------------------------------------------------
-- Make several broader searches for frame order-sales pairs
-- --------------------------------------------------------------------------------------------------------------------

--      This prioritizes the closest reasonable matches first.

-- Adjust the frame sales table for easier matching.

ALTER TABLE frame_sales ADD COLUMN brand VARCHAR;
ALTER TABLE frame_sales ADD COLUMN model VARCHAR;

UPDATE frame_sales
SET brand = inv.brand,
    model = inv.model
FROM frame_inventory inv
WHERE frame_sales.inventory_id = inv.inventory_id;


-- Collect all the unmatched frame orders for comparison

DROP TABLE IF EXISTS frame_orders_match;
CREATE TABLE frame_orders_match (
    fo_product_location VARCHAR, 
    fs_location VARCHAR, 
    fo_service_date DATE, 
    fo_post_date DATE, 
    fs_start_date DATE,
    date_diff INTEGER,
    brand VARCHAR,  
    model VARCHAR,
    frameorder_id INTEGER,
    framesale_id INTEGER
);

INSERT INTO frame_orders_match (fo_product_location, fo_service_date, fo_post_date, brand, model, frameorder_id)
SELECT product_location, service_date, post_date, brand, model, frameorder_id
    FROM frame_orders
WHERE frame_orders.framesale_id IS NULL;


DROP TABLE IF EXISTS frame_sales_match;
CREATE TABLE frame_sales_match (
    count INTEGER,
    framesale_id INTEGER,
    frameorder_id INTEGER
);


-- Now we will make SEVERAL ATTEMPTS to match frame orders and sales until there are no more matches to be made.

-- First we try to match as many as we can across three separate search phases.

--      Loop 1 - Location-specific. Within 90 days. Uses post date.
--      Loop 2 - Location-non-specific. Within 360 days. Uses post date.
--      Loop 3 - Location--specific. Within 720 days. Uses service date.


CREATE OR REPLACE FUNCTION pair_90_location()
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        loop_counter SMALLINT DEFAULT 0;
        loop_matches INTEGER DEFAULT 9999;
        total_matches INTEGER DEFAULT 0;

    BEGIN

        WHILE loop_matches > 0 LOOP

            -- Pair each frame order with a matching frame sale with the closest date.

            UPDATE frame_orders_match fom
            SET framesale_id = (SELECT framesale_id FROM frame_sales
                                WHERE frame_sales.frameorder_id IS NULL
                                    AND frame_sales.location = fom.fo_product_location
                                    AND frame_sales.brand = fom.brand
                                    AND frame_sales.model = fom.model
                                ORDER BY ABS(fom.fo_post_date - frame_sales.start_date)
                                LIMIT 1);
                                    
            -- Fill in the rest of the relevant information based on the paired frame sales.

            UPDATE frame_orders_match fom
            SET fs_location = fs.location,
                fs_start_date = fs.start_date,
                date_diff = ABS(fom.fo_post_date - fs.start_date)
            FROM frame_sales fs
            WHERE fom.framesale_id IS NOT NULL
                AND fom.framesale_id = fs.framesale_id;

            -- Now many of the frame orders will have multiple paired frame sales still.

            -- Next, we take each duplicated frame sale and identify the frame order to keep paired with it.

            TRUNCATE TABLE frame_sales_match;

            INSERT INTO frame_sales_match (count, framesale_id)
            SELECT COUNT(framesale_id) as c, framesale_id FROM frame_orders_match
            GROUP BY framesale_id
            HAVING COUNT(framesale_id) > 1;

            UPDATE frame_sales_match fsm
            SET frameorder_id = (SELECT frameorder_id FROM frame_orders_match fom
                                WHERE fom.framesale_id = fsm.framesale_id
                                ORDER BY fom.date_diff
                                LIMIT 1);

            -- Get rid of any matches that are more than 90 days different.

            DELETE FROM frame_sales_match USING frame_orders_match
            WHERE frame_sales_match.frameorder_id = frame_orders_match.frameorder_id
                AND date_diff > 90;

            -- Match these frame sales and frame orders.

            UPDATE frame_sales fs
            SET frameorder_id = fsm.frameorder_id
            FROM frame_sales_match fsm
            WHERE fs.framesale_id = fsm.framesale_id;

            UPDATE frame_orders fo
            SET framesale_id = fsm.framesale_id
            FROM frame_sales_match fsm
            WHERE fo.frameorder_id = fsm.frameorder_id;

            -- Assess loop results

            loop_counter := loop_counter + 1;

            loop_matches = (SELECT COUNT(*) FROM frame_orders_match JOIN frame_sales_match
                            ON frame_orders_match.frameorder_id = frame_sales_match.frameorder_id);
                            
            total_matches = total_matches + loop_matches;

            RAISE INFO 'pair_90_location() - loop % - loop_matches: % - total_matches: %', 
                            loop_counter, loop_matches, total_matches;

            -- Delete the matched frame sales from the frame orders match table.

            DELETE FROM frame_orders_match USING frame_sales_match
            WHERE frame_orders_match.frameorder_id = frame_sales_match.frameorder_id;

        END LOOP;
        

        RETURN FORMAT('total_matches %s', total_matches);

    END;

$$;


CREATE OR REPLACE FUNCTION pair_360_non_location()
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        loop_counter SMALLINT DEFAULT 0;
        loop_matches INTEGER DEFAULT 9999;
        total_matches INTEGER DEFAULT 0;

    BEGIN

        WHILE loop_matches > 0 LOOP

        -- Pair each frame order with a matching frame sale with the closest date. Location non-specific.

            UPDATE frame_orders_match fom
            SET framesale_id = (SELECT framesale_id FROM frame_sales
                                WHERE frame_sales.frameorder_id IS NULL
                                    AND frame_sales.brand = fom.brand
                                    AND frame_sales.model = fom.model
                                ORDER BY ABS(fom.fo_post_date - frame_sales.start_date)
                                LIMIT 1);
                                    
            -- Fill in the rest of the relevant information based on the paired frame sales.

            UPDATE frame_orders_match fom
            SET fs_location = fs.location,
                fs_start_date = fs.start_date,
                date_diff = ABS(fom.fo_post_date - fs.start_date)
            FROM frame_sales fs
            WHERE fom.framesale_id IS NOT NULL
                AND fom.framesale_id = fs.framesale_id;

            -- Now many of the frame orders will have multiple paired frame sales still.

            -- Next, we take each duplicated frame sale and identify the frame order to keep paired with it.

            TRUNCATE TABLE frame_sales_match;

            INSERT INTO frame_sales_match (count, framesale_id)
            SELECT COUNT(framesale_id) as c, framesale_id FROM frame_orders_match
            GROUP BY framesale_id
            HAVING COUNT(framesale_id) > 1;

            UPDATE frame_sales_match fsm
            SET frameorder_id = (SELECT frameorder_id FROM frame_orders_match fom
                                WHERE fom.framesale_id = fsm.framesale_id
                                ORDER BY fom.date_diff
                                LIMIT 1);

        -- Get rid of any matches that are more than 360 days different.

            DELETE FROM frame_sales_match USING frame_orders_match
            WHERE frame_sales_match.frameorder_id = frame_orders_match.frameorder_id
                AND date_diff > 360;

            -- Match these frame sales and frame orders.

            UPDATE frame_sales fs
            SET frameorder_id = fsm.frameorder_id
            FROM frame_sales_match fsm
            WHERE fs.framesale_id = fsm.framesale_id;

            UPDATE frame_orders fo
            SET framesale_id = fsm.framesale_id
            FROM frame_sales_match fsm
            WHERE fo.frameorder_id = fsm.frameorder_id;

            -- Assess loop results

            loop_counter := loop_counter + 1;

            loop_matches = (SELECT COUNT(*) FROM frame_orders_match JOIN frame_sales_match
                            ON frame_orders_match.frameorder_id = frame_sales_match.frameorder_id);
                            
            total_matches = total_matches + loop_matches;

            RAISE INFO 'pair_360_non_location() - loop % - loop_matches: % - total_matches: %', 
                            loop_counter, loop_matches, total_matches;

            -- Delete the matched frame sales from the frame orders match table.

            DELETE FROM frame_orders_match USING frame_sales_match
            WHERE frame_orders_match.frameorder_id = frame_sales_match.frameorder_id;

        END LOOP;
        

        RETURN FORMAT('total_matches %s', total_matches);

    END;

$$;


--  Even though the time difference between being removed from inventory and being sold is great, 
--      there are a few close matches on the same store which we will keep. Any with differing 
--      stores for this long an interval would be suspect.

CREATE OR REPLACE FUNCTION pair_720_location()
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        loop_counter SMALLINT DEFAULT 0;
        loop_matches INTEGER DEFAULT 9999;
        total_matches INTEGER DEFAULT 0;

    BEGIN

        WHILE loop_matches > 0 LOOP

            -- Pair each frame order with a matching frame sale with the closest date.

            -- NOW USE SERVICE DATE instead of post date in frame orders.

            UPDATE frame_orders_match fom
            SET framesale_id = (SELECT framesale_id FROM frame_sales
                                WHERE frame_sales.frameorder_id IS NULL
                                    AND frame_sales.location = fom.fo_product_location
                                    AND frame_sales.brand = fom.brand
                                    AND frame_sales.model = fom.model
                                ORDER BY ABS(fom.fo_service_date - frame_sales.start_date)
                                LIMIT 1);
                                    
            -- Fill in the rest of the relevant information based on the paired frame sales.

            UPDATE frame_orders_match fom
            SET fs_location = fs.location,
                fs_start_date = fs.start_date,
                date_diff = ABS(fom.fo_post_date - fs.start_date)
            FROM frame_sales fs
            WHERE fom.framesale_id IS NOT NULL
                AND fom.framesale_id = fs.framesale_id;

            -- Now many of the frame orders will have multiple paired frame sales still.

            -- Next, we take each duplicated frame sale and identify the frame order to keep paired with it.

            TRUNCATE TABLE frame_sales_match;

            INSERT INTO frame_sales_match (count, framesale_id)
            SELECT COUNT(framesale_id) as c, framesale_id FROM frame_orders_match
            GROUP BY framesale_id
            HAVING COUNT(framesale_id) > 1;

            UPDATE frame_sales_match fsm
            SET frameorder_id = (SELECT frameorder_id FROM frame_orders_match fom
                                WHERE fom.framesale_id = fsm.framesale_id
                                ORDER BY fom.date_diff
                                LIMIT 1);

            -- Get rid of any matches that are more than 720 days different.

            DELETE FROM frame_sales_match USING frame_orders_match
            WHERE frame_sales_match.frameorder_id = frame_orders_match.frameorder_id
                AND date_diff > 720;

            -- Match these frame sales and frame orders.

            UPDATE frame_sales fs
            SET frameorder_id = fsm.frameorder_id
            FROM frame_sales_match fsm
            WHERE fs.framesale_id = fsm.framesale_id;

            UPDATE frame_orders fo
            SET framesale_id = fsm.framesale_id
            FROM frame_sales_match fsm
            WHERE fo.frameorder_id = fsm.frameorder_id;

            -- Assess loop results

            loop_counter := loop_counter + 1;

            loop_matches = (SELECT COUNT(*) FROM frame_orders_match JOIN frame_sales_match
                            ON frame_orders_match.frameorder_id = frame_sales_match.frameorder_id);
                            
            total_matches = total_matches + loop_matches;

            RAISE INFO 'pair_720_location() - loop % - loop_matches: % - total_matches: %', 
                            loop_counter, loop_matches, total_matches;

            -- Delete the matched frame sales from the frame orders match table.

            DELETE FROM frame_orders_match USING frame_sales_match
            WHERE frame_orders_match.frameorder_id = frame_sales_match.frameorder_id;

        END LOOP;
        

        RETURN FORMAT('total_matches %s', total_matches);

    END;

$$;


SELECT pair_90_location();
SELECT pair_360_non_location();
SELECT pair_720_location();

-- Clean Up

DROP TABLE IF EXISTS frame_sales_match;


-- --------------------------------------------------------------------------------------------------------------------
-- Make one last hail mary attempt to pair existing frame orders with frame sales.
-- --------------------------------------------------------------------------------------------------------------------

TRUNCATE TABLE frame_orders_match;

INSERT INTO frame_orders_match (fo_product_location, fo_service_date, fo_post_date, brand, model, frameorder_id)
SELECT product_location, service_date, post_date, brand, model, frameorder_id
    FROM frame_orders
WHERE frame_orders.framesale_id IS NULL;


-- Pair each frame order with a matching frame sale with the closest date. Location non-specific.

UPDATE frame_orders_match fom
SET framesale_id = (SELECT framesale_id FROM frame_sales
                    WHERE frame_sales.frameorder_id IS NULL
                        AND frame_sales.brand = fom.brand
                        AND frame_sales.model = fom.model
                    ORDER BY ABS(fom.fo_post_date - frame_sales.start_date)
                    LIMIT 1);
                        
-- Fill in the rest of the relevant information based on the paired frame sales.

UPDATE frame_orders_match fom
SET fs_location = fs.location,
    fs_start_date = fs.start_date,
    date_diff = ABS(fom.fo_post_date - fs.start_date)
FROM frame_sales fs
WHERE fom.framesale_id IS NOT NULL
    AND fom.framesale_id = fs.framesale_id;


-- The remaining pairings are "good-enough" single pairings.

UPDATE frame_sales fs
SET frameorder_id = fom.frameorder_id
FROM frame_orders_match fom
WHERE fs.framesale_id = fom.framesale_id
    AND (date_diff < 360
        OR (fom.fo_product_location = fom.fs_location
            AND date_diff < 720));

UPDATE frame_orders fo
SET framesale_id = fom.framesale_id
FROM frame_orders_match fom
WHERE fo.frameorder_id = fom.frameorder_id
    AND (date_diff < 360
        OR (fom.fo_product_location = fom.fs_location
            AND date_diff < 720));
        

DROP TABLE IF EXISTS frame_orders_match;


-- --------------------------------------------------------------------------------------------------------------------
-- Remove heavily-discounted frame orders
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS frame_orders_dropped;
CREATE TABLE frame_orders_dropped AS TABLE frame_orders WITH NO DATA;

INSERT INTO frame_orders_dropped
SELECT *
FROM frame_orders
WHERE framesale_id IS NULL
    AND unit_price != 0.00
    AND total_paid / unit_price < 0.25;

DELETE FROM frame_orders
WHERE framesale_id IS NULL
    AND unit_price != 0.00
    AND total_paid / unit_price < 0.25;

--      About 0.8 % of frame orders should be dropped here.


-- --------------------------------------------------------------------------------------------------------------------
-- Match frame inventory to identified frame orders
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE frame_orders DROP COLUMN IF EXISTS inventory_id;
ALTER TABLE frame_orders ADD COLUMN inventory_id INTEGER;

-- Copy inventory IDs from matched frame sales

UPDATE frame_orders
SET inventory_id = frame_sales.inventory_id
FROM frame_sales
WHERE frame_orders.framesale_id IS NOT NULL
    AND frame_orders.framesale_id = frame_sales.framesale_id;

-- Find inventory IDs from unmatched frame sales (location-specific)

UPDATE frame_orders fo
SET inventory_id = inv.inventory_id
FROM frame_inventory inv
WHERE fo.inventory_id IS NULL
    AND fo.brand = inv.brand
    AND fo.model = inv.model
    AND fo.product_location = inv.location;

-- Then find inventory IDs from unmatched frame sales (location-nonspecific)

UPDATE frame_orders fo
SET inventory_id = inv.inventory_id
FROM frame_inventory inv
WHERE fo.inventory_id IS NULL
    AND fo.brand = inv.brand
    AND fo.model = inv.model;


-- --------------------------------------------------------------------------------------------------------------------
-- Show results & drop the remaining unmatched orders
-- --------------------------------------------------------------------------------------------------------------------

SELECT * FROM frame_orders
WHERE inventory_id IS NULL;

-- They're mostly parts and random items that are not identifiable in inventory.

ALTER TABLE frame_orders_dropped ADD COLUMN inventory_id INTEGER;

INSERT INTO frame_orders_dropped
SELECT * FROM frame_orders
WHERE inventory_id IS NULL;

DELETE FROM frame_orders
WHERE inventory_id IS NULL;


-- --------------------------------------------------------------------------------------------------------------------
-- Merge frame order IDs into invoice items
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE ii_frames ADD COLUMN frameorder_id INTEGER;

UPDATE ii_frames
SET frameorder_id = frame_orders.frameorder_id
FROM frame_orders
JOIN fo_ii_ids
    ON frame_orders.frameorder_id = fo_ii_ids.frameorder_id
WHERE ii_frames.ii_id = fo_ii_ids.ii_id;

DROP TABLE IF EXISTS fo_ii_ids;


-- --------------------------------------------------------------------------------------------------------------------
-- Identify the employee & provider for each frame order
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE frame_orders ADD COLUMN employee_id INTEGER;

-- Attach an employee ID to every frame order.

UPDATE frame_orders
SET employee_id = ii.employee_id
FROM ii_frames ii
WHERE frame_orders.frameorder_id = ii.frameorder_id;

-- Remove the employee ID where there could be mutiple employees associated with the order.

UPDATE frame_orders
SET employee_id = NULL
FROM ii_frames ii1
    INNER JOIN ii_frames ii2
    ON ii1.frameorder_id = ii2.frameorder_id
WHERE frame_orders.frameorder_id = ii1.frameorder_id
    AND ii1.employee_id != ii2.employee_id;
        
-- Where there could be multiple employees for the same order, choose the employee related 
--      to the invoice for insurance.

UPDATE frame_orders
SET employee_id = ii1.employee_id
FROM ii_frames ii1
    INNER JOIN ii_frames ii2
    ON ii1.frameorder_id = ii2.frameorder_id
WHERE frame_orders.frameorder_id = ii1.frameorder_id
    AND frame_orders.employee_id IS NULL
    AND ii1.payor_type = 'Insurance'
    AND ii2.payor_type = 'Patient';
        
--  SELECT * FROM frame_orders WHERE employee_id IS NULL;

--  There are so few left, just assign an provider to these and move on.
        
UPDATE frame_orders
SET employee_id = ii.employee_id
FROM ii_frames ii
WHERE frame_orders.employee_id IS NULL
    AND frame_orders.frameorder_id = ii.frameorder_id;


-- Repeat the same process for providers.

ALTER TABLE ii_frames ADD COLUMN provider_id INTEGER;

UPDATE ii_frames
SET provider_id = invoices.provider_id
FROM invoices
WHERE ii_frames.invoice_id = invoices.invoice_id;

ALTER TABLE frame_orders ADD COLUMN provider_id INTEGER;

UPDATE frame_orders
SET provider_id = ii.provider_id
FROM ii_frames ii
WHERE frame_orders.frameorder_id = ii.frameorder_id;

UPDATE frame_orders
SET provider_id = NULL
FROM ii_frames ii1
    INNER JOIN ii_frames ii2
    ON ii1.frameorder_id = ii2.frameorder_id
WHERE frame_orders.frameorder_id = ii1.frameorder_id
    AND ii1.provider_id != ii2.provider_id;

UPDATE frame_orders
SET provider_id = ii1.provider_id
FROM ii_frames ii1
    INNER JOIN ii_frames ii2
    ON ii1.frameorder_id = ii2.frameorder_id
WHERE frame_orders.frameorder_id = ii1.frameorder_id
    AND frame_orders.provider_id IS NULL
    AND ii1.payor_type = 'Insurance'
    AND ii2.payor_type = 'Patient';
        
UPDATE frame_orders
SET provider_id = ii.provider_id
FROM ii_frames ii
WHERE frame_orders.provider_id IS NULL
    AND frame_orders.frameorder_id = ii.frameorder_id;

ALTER TABLE ii_frames DROP COLUMN provider_id;


-- --------------------------------------------------------------------------------------------------------------------
--      Identify primary payor
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE frame_orders DROP COLUMN IF EXISTS primary_payor;
ALTER TABLE frame_orders ADD COLUMN primary_payor VARCHAR DEFAULT 'private pay';

UPDATE frame_orders
SET primary_payor = invoices.insurance_name
FROM ii_frames ii
JOIN invoices
    ON ii.invoice_id = invoices.invoice_id
WHERE frame_orders.frameorder_id = ii.frameorder_id
    AND invoices.payor_type = 'insurance'
    AND ii.paid > 0.00;


SELECT COUNT(*), primary_payor FROM frame_orders
GROUP BY primary_payor
ORDER BY COUNT(*) DESC;


-- --------------------------------------------------------------------------------------------------------------------
--      Total the amount paid by patient vs insurance
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE frame_orders DROP COLUMN IF EXISTS pt_paid;
ALTER TABLE frame_orders ADD COLUMN pt_paid NUMERIC(6, 2) DEFAULT 0.00;

ALTER TABLE frame_orders DROP COLUMN IF EXISTS insurance_paid;
ALTER TABLE frame_orders ADD COLUMN insurance_paid NUMERIC(6, 2) DEFAULT 0.00;

UPDATE frame_orders
SET pt_paid = pt_paid + ii.paid
FROM ii_frames ii
JOIN invoices
    ON ii.invoice_id = invoices.invoice_id
WHERE frame_orders.frameorder_id = ii.frameorder_id
    AND invoices.payor_type = 'patient';
        
UPDATE frame_orders
SET insurance_paid = insurance_paid + ii.paid
FROM ii_frames ii
JOIN invoices
    ON ii.invoice_id = invoices.invoice_id
WHERE frame_orders.frameorder_id = ii.frameorder_id
    AND invoices.payor_type = 'insurance';


-- --------------------------------------------------------------------------------------------------------------------
-- Clean Up
-- --------------------------------------------------------------------------------------------------------------------

--      Drop the frame sales table now that all the frame sales have been identified.

DROP TABLE IF EXISTS frame_sales;
DROP TABLE IF EXISTS frame_sales_dropped;

--      Remove columns that are already contained in invoices

ALTER TABLE ii_frames DROP COLUMN IF EXISTS service_date;
ALTER TABLE ii_frames DROP COLUMN IF EXISTS patient_id;
ALTER TABLE ii_frames DROP COLUMN IF EXISTS payor_type;

ALTER TABLE frame_orders DROP COLUMN IF EXISTS provider_id;
ALTER TABLE frame_orders DROP COLUMN IF EXISTS service_date;

--      Drop the table that is only used for sorting in this file.

DROP TABLE IF EXISTS ii_multiples;

-- --------------------------------------------------------------------------------------------------------------------
--  Create save point before moving on to the next step.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save2_contacts_inventory;
DROP TABLE IF EXISTS save2_frame_inventory;
DROP TABLE IF EXISTS save2_frame_orders;
DROP TABLE IF EXISTS save2_weekly_inventory;

DROP TABLE IF EXISTS save2_employees;
DROP TABLE IF EXISTS save2_patients;
DROP TABLE IF EXISTS save2_providers;

DROP TABLE IF EXISTS save2_ii_adhoc;
DROP TABLE IF EXISTS save2_ii_contacts;
DROP TABLE IF EXISTS save2_ii_frames;
DROP TABLE IF EXISTS save2_ii_lenses;
DROP TABLE IF EXISTS save2_ii_other;
DROP TABLE IF EXISTS save2_ii_otherproducts;
DROP TABLE IF EXISTS save2_ii_services;
DROP TABLE IF EXISTS save2_invoices;

CREATE TABLE save2_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save2_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save2_frame_orders AS TABLE frame_orders;
CREATE TABLE save2_weekly_inventory AS TABLE weekly_inventory;

CREATE TABLE save2_employees AS TABLE employees;
CREATE TABLE save2_patients AS TABLE patients;
CREATE TABLE save2_providers AS TABLE providers;

CREATE TABLE save2_ii_adhoc AS TABLE ii_adhoc;
CREATE TABLE save2_ii_contacts AS TABLE ii_contacts;
CREATE TABLE save2_ii_frames AS TABLE ii_frames;
CREATE TABLE save2_ii_lenses AS TABLE ii_lenses;
CREATE TABLE save2_ii_other AS TABLE ii_other;
CREATE TABLE save2_ii_otherproducts AS TABLE ii_otherproducts;
CREATE TABLE save2_ii_services AS TABLE ii_services;
CREATE TABLE save2_invoices AS TABLE invoices;
