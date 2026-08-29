
/*
-----------------------------------------------------------------------------------------------------------------------
    1.4 CLEAN BATCH
        
            Clean up the data in ways other than simple column conversion.

-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--  Load from previous save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS frame_inventory;
DROP TABLE IF EXISTS framebrandcategory;
DROP TABLE IF EXISTS framebrandcategory_key;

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


CREATE TABLE contacts_inventory AS TABLE save11_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save11_frame_inventory;
CREATE TABLE framebrandcategory AS TABLE save11_framebrandcategory;
CREATE TABLE framebrandcategory_key AS TABLE save11_framebrandcategory_key;

CREATE TABLE employees AS TABLE save11_employees;
CREATE TABLE patients AS TABLE save11_patients;
CREATE TABLE providers AS TABLE save11_providers;

CREATE TABLE batch_frame_sales AS TABLE save11_batch_frame_sales;
CREATE TABLE batch_ii_adhoc AS TABLE save11_batch_ii_adhoc;
CREATE TABLE batch_ii_contacts AS TABLE save11_batch_ii_contacts;
CREATE TABLE batch_ii_glasses AS TABLE save11_batch_ii_glasses;
CREATE TABLE batch_ii_other AS TABLE save11_batch_ii_other;
CREATE TABLE batch_ii_otherproducts AS TABLE save11_batch_ii_otherproducts;
CREATE TABLE batch_ii_services AS TABLE save11_batch_ii_services;
CREATE TABLE batch_invoices AS TABLE save11_batch_invoices;
CREATE TABLE batch_weekly_inventory AS TABLE save11_batch_weekly_inventory;


-- --------------------------------------------------------------------------------------------------------------------
-- Separate the invoice items for frames and lenses.
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this step needs to happen before "Clean up null values"

DROP TABLE IF EXISTS batch_ii_frames;
CREATE TABLE batch_ii_frames AS TABLE batch_ii_glasses WITH NO DATA;

INSERT INTO batch_ii_frames
SELECT * FROM batch_ii_glasses
WHERE product_category = 'eyeglass frames';


DROP TABLE IF EXISTS batch_ii_lenses;
CREATE TABLE batch_ii_lenses AS TABLE batch_ii_glasses WITH NO DATA;

INSERT INTO batch_ii_lenses
SELECT * FROM batch_ii_glasses
WHERE product_category = 'eyeglass lenses'
    OR product_category = 'eyeglass lens treatments';
    

DROP TABLE IF EXISTS batch_ii_glasses;


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up null values
-- --------------------------------------------------------------------------------------------------------------------

    -- Fill in null patient

--      *** DO NOT MOVE *** this step needs to happen before "Clean up brand columns"

UPDATE batch_invoices SET patient_id = 9999999 WHERE patient_id IS NULL;


    -- Fill in missing brands in inventory

UPDATE frame_inventory
SET brand = standardization_framemanufacturers.brand
FROM standardization_framemanufacturers
WHERE frame_inventory.brand IS NULL
    AND frame_inventory.manufacturer = standardization_framemanufacturers.manufacturer_new;

UPDATE batch_ii_frames
SET brand = standardization_framemanufacturers.brand
FROM standardization_framemanufacturers
WHERE batch_ii_frames.product_category = 'eyeglass frames'
    AND batch_ii_frames.brand IS NULL
    AND batch_ii_frames.manufacturer = standardization_framemanufacturers.manufacturer_new;

    
    -- Fill in missing manufacturers for clip ons

UPDATE batch_ii_frames
SET manufacturer = 'clip on'
WHERE manufacturer IS NULL
    AND brand = 'clip on';


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up brand columns
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this needs to happen before "Fix model spelling inconsistencies"

-- Sort through the manufacturers with multiple brands

UPDATE batch_ii_frames
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_frames.brand = '-altair-'
        AND frame_inventory.manufacturer = 'altair'
        AND batch_ii_frames.model = frame_inventory.model;

UPDATE batch_ii_frames
SET brand = 'cole haan'
WHERE batch_ii_frames.brand = '-altair-'
        AND batch_ii_frames.manufacturer = 'altair'
        AND batch_ii_frames.model = 'ch5050';

UPDATE batch_ii_frames
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_frames.brand = '-etnia-'
        AND frame_inventory.manufacturer = 'etnia barcelona'
        AND batch_ii_frames.model = frame_inventory.model;

UPDATE batch_ii_frames
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_frames.brand = '-luxottica-'
        AND frame_inventory.manufacturer = 'luxottica'
        AND batch_ii_frames.model = frame_inventory.model;

UPDATE batch_ii_frames
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_frames.brand = '-morel-'
        AND frame_inventory.manufacturer = 'morel'
        AND batch_ii_frames.model = frame_inventory.model;

UPDATE batch_ii_frames
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE batch_ii_frames.brand = '-ramassia-'
        AND frame_inventory.manufacturer = 'ramassia'
        AND batch_ii_frames.model = frame_inventory.model;


-- --------------------------------------------------------------------------------------------------------------------
--   Fix model spelling inconsistencies
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this needs to happen after "Clean up brand columns" because it uses manufacturer

-- Remove "RB, RX, etc" designations from Ray-Ban

UPDATE batch_ii_frames
SET model = SUBSTRING(model, 3)
WHERE manufacturer = 'luxottica'
        AND model ~ 'r.[0-9 ]+';

UPDATE frame_inventory
SET model = SUBSTRING(model, 3)
WHERE manufacturer = 'luxottica'
        AND model ~ 'r.[0-9 ]+';


-- Trim extra spaces off front and end

UPDATE batch_ii_frames
SET model = TRIM(model)
WHERE manufacturer = 'luxottica';

UPDATE frame_inventory
SET model = TRIM(model)
WHERE manufacturer = 'luxottica';


-- Spell check a few frames

DROP TABLE IF EXISTS model_spell_check;
CREATE TEMPORARY TABLE model_spell_check (
        brand VARCHAR,
        model_prev VARCHAR,
        model_sp VARCHAR
);

INSERT INTO model_spell_check
VALUES ('Moscot', 'boychick', 'boychik');

UPDATE batch_ii_frames ii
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
SET brand = 'zeal ski'
WHERE model = 'rx goggle insert';

UPDATE batch_ii_frames
SET brand = 'zeal ski'
WHERE model = 'rx goggle insert';


-- --------------------------------------------------------------------------------------------------------------------
--   Add custom clip ons to inventory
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
        'main street',
        'clip on', 'clip on'),

        ('polarized custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        250.00, 0.00,
        'uptown',
        'clip on', 'clip on'),
        
        ('polarized custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        250.00, 0.00,
        'lakeside',
        'clip on', 'clip on'),

        ('custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        200.00, 0.00,
        'main street',
        'clip on', 'clip on'),

        ('custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        200.00, 0.00,
        'uptown',
        'clip on', 'clip on'),
        
        ('custom clip', 
        'unknown', 'unknown', 
        NULL, NULL, NULL, 
        nextval('inventory_id_seq'), 
        200.00, 0.00,
        'lakeside',
        'clip on', 'clip on');


-- --------------------------------------------------------------------------------------------------------------------
--      Move shipping & special order items from adhoc and otherproducts to other
-- --------------------------------------------------------------------------------------------------------------------

INSERT INTO batch_ii_other
SELECT * FROM batch_ii_adhoc
WHERE batch_ii_adhoc.description LIKE '%special order%'
    OR batch_ii_adhoc.description LIKE '%ship to pt%'
    OR batch_ii_adhoc.description LIKE '%shipping%';

DELETE FROM batch_ii_adhoc
WHERE batch_ii_adhoc.description LIKE '%special order%'
    OR batch_ii_adhoc.description LIKE '%ship to pt%'
    OR batch_ii_adhoc.description LIKE '%shipping%';


INSERT INTO batch_ii_other (ii_id, invoice_id, post_date, code, description, unit_price, qty, extended_price, 
                                discounts, adjustments, balance, employee_id)
SELECT ii_id, invoice_id, post_date, code, model, unit_price, qty, extended_price, 
                                discounts, adjustments, balance, employee_id
FROM batch_ii_otherproducts
WHERE model LIKE '%optical repair%'
    OR model LIKE '%special order%'
    OR model LIKE '%ship to pt%'
    OR model LIKE '%shipping%';
    
DELETE FROM batch_ii_otherproducts
WHERE model LIKE '%optical repair%'
    OR model LIKE '%special order%'
    OR model LIKE '%ship to pt%'
    OR model LIKE '%shipping%';


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up pricing & invoice columns in the invoice items.
-- --------------------------------------------------------------------------------------------------------------------

--      We will create the folowing order of operations for pricing, discounts, etc of each product invoice item.

    --      unit_price * qty = full_price
    --      full_price - discounts = extended_price
    --      extended_price - adjustments = paid

--      "paid" is the amount that the insurance or patient payor is expected to pay for this item.
--      It does not represent the actual payment on this item if there still remains a balance due.

--      *** Insurance write-offs are categorized under "adjustments", as are transfers of balances to other invoices,
--              which complicates the later process of grouping related invoice items.


--  Add a subtotal "full_price" column for each invoice item.

ALTER TABLE batch_ii_adhoc ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_contacts ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_frames ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_lenses ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_other ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_otherproducts ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE batch_ii_services ADD COLUMN full_price NUMERIC(8, 2);

UPDATE batch_ii_adhoc SET full_price = unit_price * qty;
UPDATE batch_ii_contacts SET full_price = unit_price * qty;
UPDATE batch_ii_frames SET full_price = unit_price * qty;
UPDATE batch_ii_lenses SET full_price = unit_price * qty;
UPDATE batch_ii_other SET full_price = unit_price * qty;
UPDATE batch_ii_otherproducts SET full_price = unit_price * qty;
UPDATE batch_ii_services SET full_price = unit_price * qty;


--  Add a "paid" column for each invoice item.

ALTER TABLE batch_ii_adhoc ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_contacts ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_frames ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_lenses ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_other ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_otherproducts ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE batch_ii_services ADD COLUMN paid NUMERIC(8, 2);

UPDATE batch_ii_adhoc SET paid = extended_price + adjustments;
UPDATE batch_ii_contacts SET paid = extended_price + adjustments;
UPDATE batch_ii_frames SET paid = extended_price + adjustments;
UPDATE batch_ii_lenses SET paid = extended_price + adjustments;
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
ALTER TABLE batch_ii_frames DROP COLUMN balance;
ALTER TABLE batch_ii_lenses DROP COLUMN balance;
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
--   Split duplicates within Frame Sales.
-- --------------------------------------------------------------------------------------------------------------------

-- create a temporary table for identifying duplicate frame sales

DROP TABLE IF EXISTS batch_frame_sales_dup;
CREATE TEMPORARY TABLE batch_frame_sales_dup AS TABLE batch_frame_sales;


-- Remove the invoice, invoice items, and frame sales that indicate large, singular bulk orders.

DELETE FROM batch_frame_sales_dup WHERE qty_sold > 3;

DELETE FROM batch_invoices i
USING batch_ii_frames g
WHERE g.qty > 3
    AND i.invoice_id = g.invoice_id;

DELETE FROM batch_ii_frames WHERE qty > 3;


-- Split frame sales with multiples

DELETE FROM batch_frame_sales_dup
WHERE qty_sold = 1;

INSERT INTO batch_frame_sales (inventory_id, qty_sold, batch_name, start_date, avg_age, location, end_date)
SELECT inventory_id, qty_sold, batch_name, start_date, avg_age, location, end_date   
FROM batch_frame_sales_dup
WHERE qty_sold >= 2;

INSERT INTO batch_frame_sales (inventory_id, qty_sold, batch_name, start_date, avg_age, location, end_date)
SELECT inventory_id, qty_sold, batch_name, start_date, avg_age, location, end_date  
FROM batch_frame_sales_dup
WHERE qty_sold = 3;

-- Create a new framesale_id for each new frame sale.

UPDATE batch_frame_sales
SET framesale_id = nextval('framesale_id_seq')
WHERE framesale_id IS NULL;

ALTER TABLE batch_frame_sales DROP COLUMN qty_sold;
DROP TABLE IF EXISTS batch_frame_sales_dup;


-- --------------------------------------------------------------------------------------------------------------------
--   Create primary keys for every table
-- --------------------------------------------------------------------------------------------------------------------

--      ** MUST be after framesale duplicates are separated **  or else framesale_id with create a null error.

ALTER TABLE batch_frame_sales ADD PRIMARY KEY (framesale_id);
ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE batch_invoices ADD PRIMARY KEY (invoice_id);
ALTER TABLE batch_ii_adhoc ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_contacts ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_frames ADD PRIMARY KEY (ii_id);
-- ALTER TABLE batch_ii_other ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_otherproducts ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_ii_services ADD PRIMARY KEY (ii_id);
ALTER TABLE batch_weekly_inventory ADD PRIMARY KEY (weeklyinventory_id);


-- --------------------------------------------------------------------------------------------------------------------
--   Further refine contact lens pack sizing
-- --------------------------------------------------------------------------------------------------------------------

-- Some smaller packaging is getting identified as larger packaging. Sort through these by price.

UPDATE batch_ii_contacts
SET pack_size = 30
WHERE model = 'acuvue 1day moist'
    AND unit_price < 68;

UPDATE batch_ii_contacts
SET pack_size = 30
WHERE model = 'acuvue 1day moist for astigmatism'
    AND unit_price < 90;

UPDATE batch_ii_contacts
SET pack_size = 12
WHERE model = 'acuvue oasys biweekly'
    AND unit_price < 130;

UPDATE batch_ii_contacts
SET pack_size = 30
WHERE model = 'dailies total one'
    AND unit_price < 95;

UPDATE batch_ii_contacts
SET pack_size = 30
WHERE model = 'soflens daily'
    AND unit_price < 105;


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

-- Manually add null patient data

INSERT INTO patients
VALUES (9999999, '1900/01/01'::DATE, 'unknown');


-- --------------------------------------------------------------------------------------------------------------------
--    Create save point
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save12_contacts_inventory;
DROP TABLE IF EXISTS save12_frame_inventory;
DROP TABLE IF EXISTS save12_framebrandcategory;
DROP TABLE IF EXISTS save12_framebrandcategory_key;

DROP TABLE IF EXISTS save12_employees;
DROP TABLE IF EXISTS save12_patients;
DROP TABLE IF EXISTS save12_providers;

DROP TABLE IF EXISTS save12_batch_frame_sales;
DROP TABLE IF EXISTS save12_batch_ii_adhoc;
DROP TABLE IF EXISTS save12_batch_ii_contacts;
DROP TABLE IF EXISTS save12_batch_ii_frames;
DROP TABLE IF EXISTS save12_batch_ii_lenses;
DROP TABLE IF EXISTS save12_batch_ii_other;
DROP TABLE IF EXISTS save12_batch_ii_otherproducts;
DROP TABLE IF EXISTS save12_batch_ii_services;
DROP TABLE IF EXISTS save12_batch_invoices;
DROP TABLE IF EXISTS save12_batch_weekly_inventory;


CREATE TABLE save12_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save12_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save12_framebrandcategory AS TABLE framebrandcategory;
CREATE TABLE save12_framebrandcategory_key AS TABLE framebrandcategory_key;

CREATE TABLE save12_employees AS TABLE employees;
CREATE TABLE save12_patients AS TABLE patients;
CREATE TABLE save12_providers AS TABLE providers;

CREATE TABLE save12_batch_frame_sales AS TABLE batch_frame_sales;
CREATE TABLE save12_batch_ii_adhoc AS TABLE batch_ii_adhoc;
CREATE TABLE save12_batch_ii_contacts AS TABLE batch_ii_contacts;
CREATE TABLE save12_batch_ii_frames AS TABLE batch_ii_frames;
CREATE TABLE save12_batch_ii_lenses AS TABLE batch_ii_lenses;
CREATE TABLE save12_batch_ii_other AS TABLE batch_ii_other;
CREATE TABLE save12_batch_ii_otherproducts AS TABLE batch_ii_otherproducts;
CREATE TABLE save12_batch_ii_services AS TABLE batch_ii_services;
CREATE TABLE save12_batch_invoices AS TABLE batch_invoices;
CREATE TABLE save12_batch_weekly_inventory AS TABLE batch_weekly_inventory;