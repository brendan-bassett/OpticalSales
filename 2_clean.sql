
/*
-----------------------------------------------------------------------------------------------------------------------
        2. CLEAN
            
        Clean up the data in ways other than simple column conversion.
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--  LOAD source data from the previous save point.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS frame_sales;
DROP TABLE IF EXISTS frame_inventory;
DROP TABLE IF EXISTS invoiceitems_other;
DROP TABLE IF EXISTS invoiceitems_products;
DROP TABLE IF EXISTS invoiceitems_services;
DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS weekly_inventory;

CREATE TABLE contacts_inventory AS TABLE save13_contacts_inventory;
CREATE TABLE frame_sales AS TABLE save13_frame_sales;
CREATE TABLE frame_inventory AS TABLE save13_frame_inventory;
CREATE TABLE invoiceitems_other AS TABLE save13_invoiceitems_other;
CREATE TABLE invoiceitems_products AS TABLE save13_invoiceitems_products;
CREATE TABLE invoiceitems_services AS TABLE save13_invoiceitems_services;
CREATE TABLE invoices AS TABLE save13_invoices;
CREATE TABLE patients AS TABLE save13_patients;
CREATE TABLE weekly_inventory AS TABLE save13_weekly_inventory;

-- --------------------------------------------------------------------------------------------------------------------
--   Clean up null values
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this needs to happen before "Standardize model names"

UPDATE invoiceitems_other
SET patient_id = 9999999
WHERE patient_id IS NULL;

UPDATE invoiceitems_products
SET patient_id = 9999999
WHERE patient_id IS NULL;

UPDATE invoiceitems_services 
SET patient_id = 9999999
WHERE patient_id IS NULL;

UPDATE invoices 
SET patient_id = 9999999
WHERE patient_id IS NULL;


    -- Fill in missing brands in inventory

UPDATE frame_inventory
SET brand = conversion_framemanufacturers.brand
FROM conversion_framemanufacturers
WHERE frame_inventory.brand IS NULL
    AND frame_inventory.manufacturer = conversion_framemanufacturers.manufacturer_new;
    

    -- Fill in missing manufacturers for clip-ons

UPDATE invoiceitems_products
SET manufacturer = 'Clip-On'
WHERE type = 'Eyeglass Frames'
        AND manufacturer IS NULL
        AND brand = 'Clip-On';
        

-- --------------------------------------------------------------------------------------------------------------------
--   Standardize model names
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this needs to happen before "Clean up brand columns"

-- Remove all non-alphanumeric characters, but keep spaces
UPDATE invoiceitems_products
SET model = REGEXP_REPLACE(model, '[^a-zA-Z0-9 ]+', '', 'g');

UPDATE frame_sales
SET model = REGEXP_REPLACE(model, '[^a-zA-Z0-9 ]+', '', 'g');

UPDATE contacts_inventory
SET model = REGEXP_REPLACE(model, '[^a-zA-Z0-9 ]+', '', 'g');

UPDATE frame_inventory
SET model = REGEXP_REPLACE(model, '[^a-zA-Z0-9 ]+', '', 'g');

-- Convert all to lower case

UPDATE invoiceitems_products
SET model = LOWER(model);

UPDATE frame_sales
SET model = LOWER(model);

UPDATE contacts_inventory
SET model = LOWER(model);

UPDATE frame_inventory
SET model = LOWER(model);

-- Trim extra spaces off front and end

UPDATE invoiceitems_products
SET model = TRIM(model);

UPDATE frame_sales
SET model = TRIM(model);

UPDATE contacts_inventory
SET model = TRIM(model);

UPDATE frame_inventory
SET model = TRIM(model);


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up brand columns
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this needs to happen before "Fix model spelling inconsistencies"

-- Add a brand colummn into Frame Sales

ALTER TABLE frame_sales ADD COLUMN brand VARCHAR;

UPDATE frame_sales
SET brand = conversion_framemanufacturers.brand
FROM conversion_framemanufacturers
WHERE frame_sales.manufacturer = conversion_framemanufacturers.manufacturer_new;

-- Sort through the manufacturers with multiple brands

UPDATE frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE frame_sales.brand = '-Altair-'
        AND frame_inventory.manufacturer = 'Altair'
        AND frame_sales.model = frame_inventory.model;

UPDATE frame_sales
SET brand = 'Cole Haan'
WHERE frame_sales.brand = '-Altair-'
        AND frame_sales.manufacturer = 'Altair'
        AND frame_sales.model = 'ch5050';

UPDATE frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE frame_sales.brand = '-Etnia-'
        AND frame_inventory.manufacturer = 'Etnia Barcelona'
        AND frame_sales.model = frame_inventory.model;

UPDATE frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE frame_sales.brand = '-Luxottica-'
        AND frame_inventory.manufacturer = 'Luxottica'
        AND frame_sales.model = frame_inventory.model;

UPDATE frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE frame_sales.brand = '-Morel-'
        AND frame_inventory.manufacturer = 'Morel'
        AND frame_sales.model = frame_inventory.model;

UPDATE frame_sales
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE frame_sales.brand = '-Ramassia-'
        AND frame_inventory.manufacturer = 'Ramassia'
        AND frame_sales.model = frame_inventory.model;



-- Fill in missing brands within Weekly Inventory

UPDATE weekly_inventory
SET brand = conversion_framemanufacturers.brand
FROM conversion_framemanufacturers
WHERE weekly_inventory.brand IS NULL
        AND weekly_inventory.manufacturer = conversion_framemanufacturers.manufacturer_new;

-- Sort through the manufacturers with multiple brands

UPDATE weekly_inventory
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE weekly_inventory.brand = '-Altair-'
        AND frame_inventory.manufacturer = 'Altair'
        AND weekly_inventory.model = frame_inventory.model;

UPDATE weekly_inventory
SET brand = 'Cole Haan'
WHERE weekly_inventory.brand = '-Altair-'
        AND weekly_inventory.manufacturer = 'Altair'
        AND weekly_inventory.model = 'ch5050';

UPDATE weekly_inventory
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE weekly_inventory.brand = '-Etnia-'
        AND frame_inventory.manufacturer = 'Etnia Barcelona'
        AND weekly_inventory.model = frame_inventory.model;

UPDATE weekly_inventory
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE weekly_inventory.brand = '-Luxottica-'
        AND frame_inventory.manufacturer = 'Luxottica'
        AND weekly_inventory.model = frame_inventory.model;

UPDATE weekly_inventory
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE weekly_inventory.brand = '-Morel-'
        AND frame_inventory.manufacturer = 'Morel'
        AND weekly_inventory.model = frame_inventory.model;

UPDATE weekly_inventory
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE weekly_inventory.brand = '-Ramassia-'
        AND frame_inventory.manufacturer = 'Ramassia'
        AND weekly_inventory.model = frame_inventory.model;


-- Fill in missing brands within Invoice Items - Products

UPDATE invoiceitems_products
SET brand = conversion_framemanufacturers.brand
FROM conversion_framemanufacturers
WHERE invoiceitems_products.brand IS NULL
        AND invoiceitems_products.manufacturer = conversion_framemanufacturers.manufacturer_new;

-- Sort through the manufacturers with multiple brands

UPDATE invoiceitems_products
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE invoiceitems_products.brand = '-Altair-'
        AND frame_inventory.manufacturer = 'Altair'
        AND invoiceitems_products.model = frame_inventory.model;

UPDATE invoiceitems_products
SET brand = 'Cole Haan'
WHERE invoiceitems_products.brand = '-Altair-'
        AND invoiceitems_products.manufacturer = 'Altair'
        AND invoiceitems_products.model = 'ch5050';

UPDATE invoiceitems_products
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE invoiceitems_products.brand = '-Etnia-'
        AND frame_inventory.manufacturer = 'Etnia Barcelona'
        AND invoiceitems_products.model = frame_inventory.model;

UPDATE invoiceitems_products
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE invoiceitems_products.brand = '-Luxottica-'
        AND frame_inventory.manufacturer = 'Luxottica'
        AND invoiceitems_products.model = frame_inventory.model;

UPDATE invoiceitems_products
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE invoiceitems_products.brand = '-Morel-'
        AND frame_inventory.manufacturer = 'Morel'
        AND invoiceitems_products.model = frame_inventory.model;

UPDATE invoiceitems_products
SET brand = frame_inventory.brand
FROM frame_inventory
WHERE invoiceitems_products.brand = '-Ramassia-'
        AND frame_inventory.manufacturer = 'Ramassia'
        AND invoiceitems_products.model = frame_inventory.model;


-- --------------------------------------------------------------------------------------------------------------------
--   Fix model spelling inconsistencies
-- --------------------------------------------------------------------------------------------------------------------

--      *** DO NOT MOVE *** this needs to happen after "Clean up brand columns" because it uses manufacturer

-- Remove "RB, RX, etc" designations from Ray-Ban

UPDATE invoiceitems_products
SET model = SUBSTRING(model, 3)
WHERE manufacturer = 'Luxottica'
        AND model ~ 'r.[0-9 ]+';

UPDATE frame_sales
SET model = SUBSTRING(model, 3)
WHERE manufacturer = 'Luxottica'
        AND model ~ 'r.[0-9 ]+';

UPDATE frame_inventory
SET model = SUBSTRING(model, 3)
WHERE manufacturer = 'Luxottica'
        AND model ~ 'r.[0-9 ]+';

-- Trim extra spaces off front and end

UPDATE invoiceitems_products
SET model = TRIM(model)
WHERE manufacturer = 'Luxottica';

UPDATE frame_sales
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

UPDATE frame_sales
SET model = msc.model_sp
FROM model_spell_check msc
WHERE frame_sales.brand = msc.brand
        AND frame_sales.model = msc.model_prev;

UPDATE invoiceitems_products iip
SET model = msc.model_sp
FROM model_spell_check msc
WHERE iip.brand = msc.brand
        AND iip.model = msc.model_prev;
        
UPDATE frame_inventory
SET model = msc.model_sp
FROM model_spell_check msc
WHERE frame_inventory.brand = msc.brand
        AND frame_inventory.model = msc.model_prev;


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


ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE invoices ADD PRIMARY KEY (invoice_id);
ALTER TABLE frame_sales ADD COLUMN framesale_id SERIAL PRIMARY KEY;
ALTER TABLE weekly_inventory ADD COLUMN weeklyinventory_id SERIAL PRIMARY KEY;


-- --------------------------------------------------------------------------------------------------------------------
--   Identify which items & invoices are related to employee accounts
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE invoiceitems_products ADD COLUMN is_employee BOOLEAN;
ALTER TABLE invoiceitems_other ADD COLUMN is_employee BOOLEAN;
ALTER TABLE invoiceitems_services ADD COLUMN is_employee BOOLEAN;
ALTER TABLE invoices ADD COLUMN is_employee BOOLEAN;

UPDATE invoiceitems_products SET is_employee = FALSE;
UPDATE invoiceitems_other SET is_employee = FALSE;
UPDATE invoiceitems_services SET is_employee = FALSE;
UPDATE invoices SET is_employee = FALSE;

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


-- --------------------------------------------------------------------------------------------------------------------
--   Clean up pricing & invoice columns in the invoice items.
-- --------------------------------------------------------------------------------------------------------------------


--  Add a subtotal "full_price" column for each invoice item.

ALTER TABLE invoiceitems_products ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE invoiceitems_other ADD COLUMN full_price NUMERIC(8, 2);
ALTER TABLE invoiceitems_services ADD COLUMN full_price NUMERIC(8, 2);

UPDATE invoiceitems_products
SET full_price = unit_price * qty;

UPDATE invoiceitems_other
SET full_price = unit_price * qty;

UPDATE invoiceitems_services
SET full_price = unit_price * qty;


--  Add a "paid" column for each invoice item.

ALTER TABLE invoiceitems_products ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE invoiceitems_other ADD COLUMN paid NUMERIC(8, 2);
ALTER TABLE invoiceitems_services ADD COLUMN paid NUMERIC(8, 2);

UPDATE invoiceitems_products
SET paid = extended_price + adjustments;

UPDATE invoiceitems_other
SET paid = extended_price + adjustments;

UPDATE invoiceitems_services
SET paid = extended_price + adjustments;


--      So now we have the folowing order of operations for pricing, discounts, etc of each product invoice item.

--      unit_price * qty = full_price
--      full_price - discounts = extended_price
--      extended_price - adjustments = paid

--      "paid" is the amount that the insurance or patient payor is expected to pay for this item.
--      It does not represent the actual payment on this item if there still remains a balance due.


--      *** Remove confusing/unnecessary columns. ***

--      "Balance" here represents the amount due after a payment is applied TO THIS ITEM DIRECTLY.
--      Payments can be applied either to an invoice item on the individual line, or as a whole to the entire invoice.
--      This means that the "balance" column can be misleading. We will drop it then so it doesnt create confusion later.

ALTER TABLE invoiceitems_products DROP COLUMN balance;
ALTER TABLE invoiceitems_other DROP COLUMN balance;
ALTER TABLE invoiceitems_services DROP COLUMN balance;

--      Retail & Wholesale indicates the value of the product at the time the data was sourced,
--      NOT THE ACTUAL AMOUNT AT THE TIME OF TRANSACTION. These can also be misleading, so we will drop them.

ALTER TABLE invoiceitems_products DROP COLUMN retail;
ALTER TABLE invoiceitems_products DROP COLUMN wholesale;


-- --------------------------------------------------------------------------------------------------------------------
--   Fix insurance_name from invoiceitems_products that was incorrectly imported as "Insurance Payor Type"
-- --------------------------------------------------------------------------------------------------------------------

UPDATE invoiceitems_products iip
SET insurance_name = invoices.insurance_name
FROM invoices
WHERE iip.invoice_id = invoices.invoice_id;


-- --------------------------------------------------------------------------------------------------------------------
--   Separate ski goggle inserts into the own brand
-- --------------------------------------------------------------------------------------------------------------------

-- This way they will be categorized as "Active / Goggle Insert / Color-Blind" 
--        instead of "Value ($150-$300), Independent"

UPDATE frame_inventory
SET brand = 'Zeal Ski'
WHERE model = 'rx goggle insert';

UPDATE invoiceitems_products
SET brand = 'Zeal Ski'
WHERE type = 'Eyeglass Frames'
        AND model = 'rx goggle insert';

UPDATE weekly_inventory
SET brand = 'Zeal Ski'
WHERE model = 'rx goggle insert';

UPDATE frame_sales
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
--   Split duplicates within Frame Sales.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS frame_sales_dup;
CREATE TEMPORARY TABLE frame_sales_dup AS TABLE frame_sales;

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
FROM frame_sales_dup
WHERE qty_sold = 2;

DELETE FROM frame_sales_dup
WHERE qty_sold = 2;


-- Manually clean up the remaining duplicates.

-- There are three sales for the RX7047 frame.

INSERT INTO frame_sales (location,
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

DELETE FROM frame_sales_dup
WHERE model = 'RX7047';

-- Manually remove the invoice, invoice items, and frame sales that indicate a single bulk order.

DELETE FROM invoiceitems_products
WHERE model = 'RB 2140 Polarized'
        AND post_date = CAST('2025-10-21' AS DATE)
        AND location = 'Belleview'
        AND qty > 2;


DELETE FROM invoices
WHERE location = 'Belleview'
        AND paid_amount > 5000.00;

ALTER TABLE frame_sales DROP COLUMN qty_sold;
DROP TABLE IF EXISTS frame_sales_dup;


-- --------------------------------------------------------------------------------------------------------------------
--   Further refine contact lens pack sizing
-- --------------------------------------------------------------------------------------------------------------------

-- Some smaller packaging is getting identified as larger packaging. Sort through these by price.

UPDATE invoiceitems_products
SET pack_size = 30
WHERE type = 'Contact Lenses'
        AND model = 'acuvue 1day moist'
        AND unit_price < 68;

UPDATE invoiceitems_products
SET pack_size = 30
WHERE type = 'Contact Lenses'
        AND model = 'acuvue 1day moist for astigmatism'
        AND unit_price < 90;

UPDATE invoiceitems_products
SET pack_size = 12
WHERE type = 'Contact Lenses'
        AND model = 'acuvue oasys biweekly'
        AND unit_price < 130;

UPDATE invoiceitems_products
SET pack_size = 30
WHERE type = 'Contact Lenses'
        AND model = 'dailies total one'
        AND unit_price < 95;

UPDATE invoiceitems_products
SET pack_size = 30
WHERE type = 'Contact Lenses'
        AND model = 'soflens daily'
        AND unit_price < 105;


-- --------------------------------------------------------------------------------------------------------------------
-- Separate the invoice items for contacts and frames.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS invoiceitems_contacts;
CREATE TABLE invoiceitems_contacts AS TABLE invoiceitems_products;

DELETE FROM invoiceitems_contacts
WHERE type != 'Contact Lenses';


DROP TABLE IF EXISTS invoiceitems_frames;
CREATE TABLE invoiceitems_frames AS TABLE invoiceitems_products;

DELETE FROM invoiceitems_frames
WHERE type != 'Eyeglass Frames';


DROP TABLE IF EXISTS invoiceitems_lenses;
CREATE TABLE invoiceitems_lenses AS TABLE invoiceitems_products WITH NO DATA;

INSERT INTO invoiceitems_lenses
SELECT * FROM invoiceitems_products
WHERE type = 'Eyeglass Lenses'
        OR type = 'Eyeglass Lens Treatments';


DROP TABLE IF EXISTS invoiceitems_otherproducts;
CREATE TABLE invoiceitems_otherproducts AS TABLE invoiceitems_products WITH NO DATA;

INSERT INTO invoiceitems_otherproducts
SELECT * FROM invoiceitems_products
WHERE type != 'Eyeglass Lenses'
        AND type != 'Eyeglass Lens Treatments'
        AND type != 'Eyeglass Frames'
        AND type != 'Contact Lenses';

DROP TABLE IF EXISTS invoiceitems_products;


-- --------------------------------------------------------------------------------------------------------------------
--   Convert DOB to age
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE invoices DROP COLUMN IF EXISTS pt_dob_var;
ALTER TABLE invoices RENAME COLUMN pt_dob TO pt_dob_var;
ALTER TABLE invoices ADD COLUMN pt_dob DATE;

UPDATE invoices
SET pt_dob = CAST(pt_dob_var AS DATE);

ALTER TABLE invoices ADD COLUMN pt_age SMALLINT;

UPDATE invoices
SET pt_age = EXTRACT(YEAR FROM AGE(pt_dob, service_date));

ALTER TABLE invoices DROP COLUMN IF EXISTS pt_dob_var;


-- --------------------------------------------------------------------------------------------------------------------
--  Fill in patient data
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE patients ADD COLUMN dob DATE;
ALTER TABLE patients ADD COLUMN gender VARCHAR;

UPDATE patients
SET dob = invoices.pt_dob,
        gender = invoices.pt_gender
FROM invoices
WHERE patients.patient_id = invoices.patient_id;


-- --------------------------------------------------------------------------------------------------------------------
--  Create save point before moving on to the next step.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save2_contacts_inventory;
DROP TABLE IF EXISTS save2_frame_sales;
DROP TABLE IF EXISTS save2_frame_inventory;
DROP TABLE IF EXISTS save2_invoiceitems_contacts;
DROP TABLE IF EXISTS save2_invoiceitems_frames;
DROP TABLE IF EXISTS save2_invoiceitems_lenses;
DROP TABLE IF EXISTS save2_invoiceitems_other;
DROP TABLE IF EXISTS save2_invoiceitems_otherproducts;
DROP TABLE IF EXISTS save2_invoiceitems_services;
DROP TABLE IF EXISTS save2_invoices;
DROP TABLE IF EXISTS save2_patients;
DROP TABLE IF EXISTS save2_weekly_inventory;

CREATE TABLE save2_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save2_frame_sales AS TABLE frame_sales;
CREATE TABLE save2_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save2_invoiceitems_contacts AS TABLE invoiceitems_contacts;
CREATE TABLE save2_invoiceitems_frames AS TABLE invoiceitems_frames;
CREATE TABLE save2_invoiceitems_lenses AS TABLE invoiceitems_lenses;
CREATE TABLE save2_invoiceitems_other AS TABLE invoiceitems_other;
CREATE TABLE save2_invoiceitems_otherproducts AS TABLE invoiceitems_otherproducts;
CREATE TABLE save2_invoiceitems_services AS TABLE invoiceitems_services;
CREATE TABLE save2_invoices AS TABLE invoices;
CREATE TABLE save2_patients AS TABLE patients;
CREATE TABLE save2_weekly_inventory AS TABLE weekly_inventory;
