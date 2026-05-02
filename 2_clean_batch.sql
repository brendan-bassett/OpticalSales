
/*
-----------------------------------------------------------------------------------------------------------------------
        2. CLEAN BATCH
            
                Clean up the data in ways other than simple column conversion.


-----------------------------------------------------------------------------------------------------------------------
*/

-- --------------------------------------------------------------------------------------------------------------------
--  Load from previous save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS frame_inventory;

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS providers;

DROP TABLE IF EXISTS batch_frame_sales;
DROP TABLE IF EXISTS batch_ii_adhoc;
DROP TABLE IF EXISTS batch_ii_contacts;
DROP TABLE IF EXISTS batch_ii_glasses;
DROP TABLE IF EXISTS batch_ii_other;
DROP TABLE IF EXISTS batch_ii_otherproducts;
DROP TABLE IF EXISTS batch_ii_services;
DROP TABLE IF EXISTS batch_invoices;
DROP TABLE IF EXISTS batch_weekly_inventory;


CREATE TABLE contacts_inventory AS TABLE save1_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save1_frame_inventory;

CREATE TABLE employees AS TABLE save1_employees;
CREATE TABLE patients AS TABLE save1_patients;
CREATE TABLE providers AS TABLE save1_providers;

CREATE TABLE batch_frame_sales AS TABLE save1_batch_frame_sales;
CREATE TABLE batch_ii_adhoc AS TABLE save1_batch_ii_adhoc;
CREATE TABLE batch_ii_contacts AS TABLE save1_batch_ii_contacts;
CREATE TABLE batch_ii_glasses AS TABLE save1_batch_ii_glasses;
CREATE TABLE batch_ii_other AS TABLE save1_batch_ii_other;
CREATE TABLE batch_ii_otherproducts AS TABLE save1_batch_ii_otherproducts;
CREATE TABLE batch_ii_services AS TABLE save1_batch_ii_services;
CREATE TABLE batch_invoices AS TABLE save1_batch_invoices;
CREATE TABLE batch_weekly_inventory AS TABLE save1_batch_weekly_inventory;


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up null values
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this step needs to happen before "Clean up brand columns"

UPDATE batch_invoices SET patient_id = 9999999 WHERE patient_id IS NULL;

    -- Fill in missing brands in inventory

UPDATE frame_inventory
SET brand = conversion_framemanufacturers.brand
FROM conversion_framemanufacturers
WHERE frame_inventory.brand IS NULL
    AND frame_inventory.manufacturer = conversion_framemanufacturers.manufacturer_new;

UPDATE batch_ii_glasses
SET brand = conversion_framemanufacturers.brand
FROM conversion_framemanufacturers
WHERE batch_ii_glasses.product_category = 'Eyeglasses Frames'
    AND batch_ii_glasses.brand IS NULL
    AND batch_ii_glasses.manufacturer = conversion_framemanufacturers.manufacturer_new;

    
    -- Fill in missing manufacturers for clip-ons

UPDATE batch_ii_glasses
SET manufacturer = 'Clip-On'
WHERE product_category = 'Eyeglass Frames'
    AND manufacturer IS NULL
    AND brand = 'Clip-On';


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up brand columns
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this needs to happen before "Fix model spelling inconsistencies"

-- Add a brand colummn into Frame Sales

ALTER TABLE batch_frame_sales ADD COLUMN brand VARCHAR;

UPDATE batch_frame_sales
SET brand = conversion_framemanufacturers.brand
FROM conversion_framemanufacturers
WHERE batch_frame_sales.manufacturer = conversion_framemanufacturers.manufacturer_new;

-- Sort through the manufacturers with multiple brands

UPDATE batch_frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_frame_sales.brand = '-Altair-'
        AND frame_inventory.manufacturer = 'Altair'
        AND batch_frame_sales.model = frame_inventory.model;

UPDATE batch_frame_sales
SET brand = 'Cole Haan'
WHERE batch_frame_sales.brand = '-Altair-'
        AND batch_frame_sales.manufacturer = 'Altair'
        AND batch_frame_sales.model = 'ch5050';

UPDATE batch_frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_frame_sales.brand = '-Etnia-'
        AND frame_inventory.manufacturer = 'Etnia Barcelona'
        AND batch_frame_sales.model = frame_inventory.model;

UPDATE batch_frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_frame_sales.brand = '-Luxottica-'
        AND frame_inventory.manufacturer = 'Luxottica'
        AND batch_frame_sales.model = frame_inventory.model;

UPDATE batch_frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_frame_sales.brand = '-Morel-'
        AND frame_inventory.manufacturer = 'Morel'
        AND batch_frame_sales.model = frame_inventory.model;

UPDATE batch_frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_frame_sales.brand = '-Ramassia-'
        AND frame_inventory.manufacturer = 'Ramassia'
        AND batch_frame_sales.model = frame_inventory.model;


-- Sort through the manufacturers with multiple brands

UPDATE batch_ii_glasses
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_glasses.brand = '-Altair-'
        AND frame_inventory.manufacturer = 'Altair'
        AND batch_ii_glasses.model = frame_inventory.model;

UPDATE batch_ii_glasses
SET brand = 'Cole Haan'
WHERE batch_ii_glasses.brand = '-Altair-'
        AND batch_ii_glasses.manufacturer = 'Altair'
        AND batch_ii_glasses.model = 'ch5050';

UPDATE batch_ii_glasses
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_glasses.brand = '-Etnia-'
        AND frame_inventory.manufacturer = 'Etnia Barcelona'
        AND batch_ii_glasses.model = frame_inventory.model;

UPDATE batch_ii_glasses
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_glasses.brand = '-Luxottica-'
        AND frame_inventory.manufacturer = 'Luxottica'
        AND batch_ii_glasses.model = frame_inventory.model;

UPDATE batch_ii_glasses
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_glasses.brand = '-Morel-'
        AND frame_inventory.manufacturer = 'Morel'
        AND batch_ii_glasses.model = frame_inventory.model;

UPDATE batch_ii_glasses
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_glasses.brand = '-Ramassia-'
        AND frame_inventory.manufacturer = 'Ramassia'
        AND batch_ii_glasses.model = frame_inventory.model;


-- --------------------------------------------------------------------------------------------------------------------
--   Fix model spelling inconsistencies
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this needs to happen after "Clean up brand columns" because it uses manufacturer

-- Remove "RB, RX, etc" designations from Ray-Ban

UPDATE batch_ii_glasses
SET model = SUBSTRING(model, 3)
WHERE manufacturer = 'Luxottica'
        AND model ~ 'r.[0-9 ]+';

UPDATE batch_frame_sales
SET model = SUBSTRING(model, 3)
WHERE manufacturer = 'Luxottica'
        AND model ~ 'r.[0-9 ]+';

UPDATE frame_inventory
SET model = SUBSTRING(model, 3)
WHERE manufacturer = 'Luxottica'
        AND model ~ 'r.[0-9 ]+';

-- Trim extra spaces off front and end

UPDATE batch_ii_glasses
SET model = TRIM(model)
WHERE manufacturer = 'Luxottica';

UPDATE batch_frame_sales
SET model = TRIM(model)
WHERE manufacturer = 'Luxottica';

UPDATE frame_inventory
SET model = TRIM(model)
WHERE manufacturer = 'Luxottica';


-- Spell check a few frames

DROP TABLE IF EXISTS model_spell_check;
CREATE TEMPORARY TABLE model_spell_check (
        brand VARCHAR,
        model_prev VARCHAR,
        model_sp VARCHAR
);

INSERT INTO model_spell_check
VALUES ('Moscot', 'boychick', 'boychik');

UPDATE batch_frame_sales
SET model = msc.model_sp
FROM model_spell_check msc
WHERE batch_frame_sales.brand = msc.brand
        AND batch_frame_sales.model = msc.model_prev;

UPDATE batch_ii_glasses ii
SET model = msc.model_sp
FROM model_spell_check msc
WHERE ii.brand = msc.brand
        AND ii.model = msc.model_prev;
        
UPDATE frame_inventory
SET model = msc.model_sp
FROM model_spell_check msc
WHERE frame_inventory.brand = msc.brand
        AND frame_inventory.model = msc.model_prev;


-- --------------------------------------------------------------------------------------------------------------------
--   Separate ski goggle inserts into the own brand
-- --------------------------------------------------------------------------------------------------------------------

-- This way they will be categorized as "Active / Goggle Insert / Color-Blind" 
--        instead of "Value ($150-$300), Independent"

UPDATE frame_inventory
SET brand = 'Zeal Ski'
WHERE model = 'rx goggle insert';

UPDATE batch_ii_glasses
SET brand = 'Zeal Ski'
WHERE model = 'rx goggle insert';

UPDATE batch_frame_sales
SET brand = 'Zeal Ski'
WHERE model = 'rx goggle insert';


-- --------------------------------------------------------------------------------------------------------------------
--   Add custom clip-ons to inventory
-- --------------------------------------------------------------------------------------------------------------------

INSERT INTO frame_inventory (model, 
                        color, color_code, 
                        eye, bridge, temple, 
                        inventory_id,
                        retail, wholesale, 
                        location, 
                        manufacturer, brand)
VALUES ('polarized custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        250.00, 0.00,
        'Pike Place',
        'Clip-On', 'Clip-On'),

        ('polarized custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        250.00, 0.00,
        'Cap Hill',
        'Clip-On', 'Clip-On'),
        
        ('polarized custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        250.00, 0.00,
        'Belleview',
        'Clip-On', 'Clip-On'),

        ('custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        200.00, 0.00,
        'Pike Place',
        'Clip-On', 'Clip-On'),

        ('custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        200.00, 0.00,
        'Cap Hill',
        'Clip-On', 'Clip-On'),
        
        ('custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        200.00, 0.00,
        'Belleview',
        'Clip-On', 'Clip-On');


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up adhoc item descriptions
-- --------------------------------------------------------------------------------------------------------------------

UPDATE batch_ii_adhoc
SET description = LOWER(description);

UPDATE batch_ii_adhoc
SET description = 'tax'
WHERE description LIKE '%tax%';

UPDATE batch_ii_adhoc
SET description = 'special order frame'
WHERE description LIKE '%special order%';

UPDATE batch_ii_adhoc
SET description = 'ship to pt'
WHERE description LIKE '%shipping%'
    OR description LIKE '%ship to patient%';

UPDATE batch_ii_adhoc
SET description = 'optical repair'
WHERE description LIKE '%repair%';

-- show the remaining adhoc item descriptions

SELECT description, COUNT(description) AS count FROM batch_ii_adhoc
WHERE description != 'tax'
    AND description != 'special order frame'
    AND description != 'ship to pt'
    AND description != 'optical repair'
GROUP BY description
ORDER BY count DESC;

-- overwrite the remaining adhoc item descriptions

UPDATE batch_ii_adhoc
SET description = 'other'
WHERE description NOT LIKE '%tax%'
    AND description NOT LIKE '%optical repair%'
    AND description NOT LIKE '%special order frame%'
    AND description NOT LIKE '%ship to pt%';
    

-- --------------------------------------------------------------------------------------------------------------------
--      Move shipping & special order items from adhoc and otherproducts to other
-- --------------------------------------------------------------------------------------------------------------------

INSERT INTO batch_ii_other
SELECT * FROM batch_ii_adhoc
WHERE batch_ii_adhoc.description = 'special order'
    OR batch_ii_adhoc.description = 'shipping';

INSERT INTO batch_ii_other (ii_id, invoice_id, post_date, code, description, unit_price, qty, extended_price, 
                                discounts, adjustments, balance, employee_id)
SELECT ii_id, invoice_id, post_date, code, model, unit_price, qty, extended_price, 
                                discounts, adjustments, balance, employee_id
FROM batch_ii_otherproducts
WHERE model = 'optical repair'
    OR model = 'special order frame'
    OR model = 'shipp to pt';


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up pricing & invoice columns in the invoice items.
-- --------------------------------------------------------------------------------------------------------------------

--      We will create the folowing order of operations for pricing, discounts, etc of each product invoice item.

--      unit_price * qty = full_price
--      full_price - discounts = extended_price
--      extended_price - adjustments = paid

--      "paid" is the amount that the insurance or patient payor is expected to pay for this item.
--      It does not represent the actual payment on this item if there still remains a balance due.


--  Add a subtotal "full_price" column for each invoice item.

ALTER TABLE batch_ii_adhoc ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_contacts ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_glasses ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_other ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_otherproducts ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_services ADD COLUMN full_price NUMERIC(8, 2);

UPDATE batch_ii_adhoc SET full_price = unit_price * qty;
UPDATE batch_ii_contacts SET full_price = unit_price * qty;
UPDATE batch_ii_glasses SET full_price = unit_price * qty;
UPDATE batch_ii_other SET full_price = unit_price * qty;
UPDATE batch_ii_otherproducts SET full_price = unit_price * qty;
UPDATE batch_ii_services SET full_price = unit_price * qty;


--  Add a "paid" column for each invoice item.

ALTER TABLE batch_ii_adhoc ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_contacts ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_glasses ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_other ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_otherproducts ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_services ADD COLUMN paid NUMERIC(8, 2);

UPDATE batch_ii_adhoc SET paid = extended_price + adjustments;
UPDATE batch_ii_contacts SET paid = extended_price + adjustments;
UPDATE batch_ii_glasses SET paid = extended_price + adjustments;
UPDATE batch_ii_other SET paid = extended_price + adjustments;
UPDATE batch_ii_otherproducts SET paid = extended_price + adjustments;
UPDATE batch_ii_services SET paid = extended_price + adjustments;


-- --------------------------------------------------------------------------------------------------------------------
--      Remove confusing/unnecessary columns from invoice items
-- --------------------------------------------------------------------------------------------------------------------

--      "Balance" here represents the amount due after a payment is applied TO THIS ITEM DIRECTLY.
--      Payments can be applied either to an invoice item on the individual line, or as a whole to the entire invoice.
--      This means that the "balance" column can be misleading. We will drop it then so it doesnt create confusion later.

ALTER TABLE batch_ii_adhoc DROP COLUMN balance;
ALTER TABLE batch_ii_contacts DROP COLUMN balance;
ALTER TABLE batch_ii_glasses DROP COLUMN balance;
ALTER TABLE batch_ii_other DROP COLUMN balance;
ALTER TABLE batch_ii_otherproducts DROP COLUMN balance;
ALTER TABLE batch_ii_services DROP COLUMN balance;


-- --------------------------------------------------------------------------------------------------------------------
--   Identify which invoices are related to employee accounts
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE batch_invoices ADD COLUMN is_employee BOOLEAN;
UPDATE batch_invoices SET is_employee = FALSE;

UPDATE batch_invoices
SET is_employee = TRUE
FROM employees emp
WHERE batch_invoices.patient_id = emp.patient_id;


-- --------------------------------------------------------------------------------------------------------------------
--   Create primary keys for every table
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE batch_frame_sales ADD COLUMN framesale_id SERIAL PRIMARY KEY;
ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE batch_invoices ADD PRIMARY KEY (invoice_id);
ALTER TABLE batch_ii_adhoc ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_contacts ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_glasses ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_other ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_otherproducts ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_services ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_weekly_inventory ADD COLUMN weeklyinventory_id SERIAL PRIMARY KEY;


-- --------------------------------------------------------------------------------------------------------------------
--   Split duplicates within Frame Sales.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS batch_frame_sales_dup;
CREATE TEMPORARY TABLE batch_frame_sales_dup AS TABLE batch_frame_sales;

DELETE FROM batch_frame_sales_dup
WHERE qty_sold = 1;

INSERT INTO batch_frame_sales (post_date,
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
FROM batch_frame_sales_dup
WHERE qty_sold = 2;

DELETE FROM batch_frame_sales_dup
WHERE qty_sold = 2;


-- Manually clean up the remaining duplicates.

-- There are three sales for the RX7047 frame.

INSERT INTO batch_frame_sales (location,
                            manufacturer,
                            model,
                            color,
                            color_code,
                            inventory_id,
                            qty_sold,
                            post_date,
                            eye,
                            bridge,
                            temple,
                            retail,
                            wholesale,
                            avg_age,
                            brand)
VALUES ('Parker', 'Luxottica',	'RX7047', 'Matte Black', '5196', 21809732, 3, CAST('2025-09-07' AS DATE), 56, 17, 145, 239.00, 69.57, 4.3, 'Ray-Ban'),
        ('Parker', 'Luxottica',	'RX7047', 'Matte Black', '5196', 21809732, 3, CAST('2025-09-07' AS DATE), 56, 17, 145, 239.00, 69.57, 4.3, 'Ray-Ban');

DELETE FROM batch_frame_sales_dup
WHERE model = 'RX7047';

-- Manually remove the invoice, invoice items, and frame sales that indicate a single bulk order.

DELETE FROM batch_ii_products
WHERE model = 'RB 2140 Polarized'
        AND post_date = CAST('2025-10-21' AS DATE)
        AND location = 'Belleview'
        AND qty > 2;


DELETE FROM batch_invoices
WHERE location = 'Belleview'
        AND paid_amount > 5000.00;

ALTER TABLE batch_frame_sales DROP COLUMN qty_sold;
DROP TABLE IF EXISTS batch_frame_sales_dup;


-- --------------------------------------------------------------------------------------------------------------------
--   Further refine contact lens pack sizing
-- --------------------------------------------------------------------------------------------------------------------

-- Some smaller packaging is getting identified as larger packaging. Sort through these by price.

UPDATE batch_ii_products
SET pack_size = 30
WHERE type = 'Contact Lenses'
        AND model = 'acuvue 1day moist'
        AND unit_price < 68;

UPDATE batch_ii_products
SET pack_size = 30
WHERE type = 'Contact Lenses'
        AND model = 'acuvue 1day moist for astigmatism'
        AND unit_price < 90;

UPDATE batch_ii_products
SET pack_size = 12
WHERE type = 'Contact Lenses'
        AND model = 'acuvue oasys biweekly'
        AND unit_price < 130;

UPDATE batch_ii_products
SET pack_size = 30
WHERE type = 'Contact Lenses'
        AND model = 'dailies total one'
        AND unit_price < 95;

UPDATE batch_ii_products
SET pack_size = 30
WHERE type = 'Contact Lenses'
        AND model = 'soflens daily'
        AND unit_price < 105;


-- --------------------------------------------------------------------------------------------------------------------
-- Separate the invoice items for contacts and frames.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS batch_ii_contacts;
CREATE TABLE batch_ii_contacts AS TABLE batch_ii_products;

DELETE FROM batch_ii_contacts
WHERE type != 'Contact Lenses';


DROP TABLE IF EXISTS batch_ii_frames;
CREATE TABLE batch_ii_frames AS TABLE batch_ii_products;

DELETE FROM batch_ii_frames
WHERE type != 'Eyeglass Frames';


DROP TABLE IF EXISTS batch_ii_lenses;
CREATE TABLE batch_ii_lenses AS TABLE batch_ii_products WITH NO DATA;

INSERT INTO batch_ii_lenses
SELECT * FROM batch_ii_products
WHERE type = 'Eyeglass Lenses'
        OR type = 'Eyeglass Lens Treatments';


DROP TABLE IF EXISTS batch_ii_otherproducts;
CREATE TABLE batch_ii_otherproducts AS TABLE batch_ii_products WITH NO DATA;

INSERT INTO batch_ii_otherproducts
SELECT * FROM batch_ii_products
WHERE type != 'Eyeglass Lenses'
        AND type != 'Eyeglass Lens Treatments'
        AND type != 'Eyeglass Frames'
        AND type != 'Contact Lenses';

DROP TABLE IF EXISTS batch_ii_products;


-- --------------------------------------------------------------------------------------------------------------------
--   Convert DOB to age
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE batch_invoices DROP COLUMN IF EXISTS pt_dob_var;
ALTER TABLE batch_invoices RENAME COLUMN pt_dob TO pt_dob_var;
ALTER TABLE batch_invoices ADD COLUMN pt_dob DATE;

UPDATE batch_invoices
SET pt_dob = CAST(pt_dob_var AS DATE);

ALTER TABLE batch_invoices ADD COLUMN pt_age SMALLINT;

UPDATE batch_invoices
SET pt_age = EXTRACT(YEAR FROM AGE(pt_dob, service_date));

ALTER TABLE batch_invoices DROP COLUMN IF EXISTS pt_dob_var;


-- --------------------------------------------------------------------------------------------------------------------
--  Fill in patient data
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE patients ADD COLUMN dob DATE;
ALTER TABLE patients ADD COLUMN gender VARCHAR;

UPDATE patients
SET dob = batch_invoices.pt_dob,
        gender = batch_invoices.pt_gender
FROM batch_invoices
WHERE patients.patient_id = batch_invoices.patient_id;


-- --------------------------------------------------------------------------------------------------------------------
--  Create save point before moving on to the next step.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save2_contacts_inventory;
DROP TABLE IF EXISTS save2_batch_frame_sales;
DROP TABLE IF EXISTS save2_frame_inventory;
DROP TABLE IF EXISTS save2_batch_ii_contacts;
DROP TABLE IF EXISTS save2_batch_ii_frames;
DROP TABLE IF EXISTS save2_batch_ii_lenses;
DROP TABLE IF EXISTS save2_batch_ii_other;
DROP TABLE IF EXISTS save2_batch_ii_otherproducts;
DROP TABLE IF EXISTS save2_batch_ii_services;
DROP TABLE IF EXISTS save2_batch_invoices;
DROP TABLE IF EXISTS save2_patients;
DROP TABLE IF EXISTS save2_batch_weekly_inventory;

CREATE TABLE save2_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save2_batch_frame_sales AS TABLE batch_frame_sales;
CREATE TABLE save2_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save2_batch_ii_contacts AS TABLE batch_ii_contacts;
CREATE TABLE save2_batch_ii_frames AS TABLE batch_ii_frames;
CREATE TABLE save2_batch_ii_lenses AS TABLE batch_ii_lenses;
CREATE TABLE save2_batch_ii_other AS TABLE batch_ii_other;
CREATE TABLE save2_batch_ii_otherproducts AS TABLE batch_ii_otherproducts;
CREATE TABLE save2_batch_ii_services AS TABLE batch_ii_services;
CREATE TABLE save2_batch_invoices AS TABLE batch_invoices;
CREATE TABLE save2_patients AS TABLE patients;
CREATE TABLE save2_batch_weekly_inventory AS TABLE batch_weekly_inventory;
