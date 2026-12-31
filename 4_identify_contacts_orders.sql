
/*
-----------------------------------------------------------------------------------------------------------------------
        4. IDENTIFY CONTACTS ORDERS
            
       Group the invoice items that represent individual contacts orders. 
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--  LOAD from save point.
-- --------------------------------------------------------------------------------------------------------------------


DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS frame_inventory;
DROP TABLE IF EXISTS frame_orders;
DROP TABLE IF EXISTS weekly_inventory;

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


CREATE TABLE contacts_inventory AS TABLE save3_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save3_frame_inventory;
CREATE TABLE frame_orders AS TABLE save3_frame_orders;
CREATE TABLE weekly_inventory AS TABLE save3_weekly_inventory;

CREATE TABLE employees AS TABLE save3_employees;
CREATE TABLE patients AS TABLE save3_patients;
CREATE TABLE providers AS TABLE save3_providers;

CREATE TABLE ii_adhoc AS TABLE save3_ii_adhoc;
CREATE TABLE ii_contacts AS TABLE save3_ii_contacts;
CREATE TABLE ii_frames AS TABLE save3_ii_frames;
CREATE TABLE ii_lenses AS TABLE save3_ii_lenses;
CREATE TABLE ii_other AS TABLE save3_ii_other;
CREATE TABLE ii_otherproducts AS TABLE save3_ii_otherproducts;
CREATE TABLE ii_services AS TABLE save3_ii_services;
CREATE TABLE invoices AS TABLE save3_invoices;


-- Restart primary keys on all tables. These dont automatically copy over from "AS TABLE"

ALTER TABLE frame_orders ADD PRIMARY KEY (frameorder_id);
ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE weekly_inventory ADD PRIMARY KEY (weeklyinventory_id);

ALTER TABLE patients ADD PRIMARY KEY (patient_id);
ALTER TABLE providers ADD PRIMARY KEY (provider_id);

ALTER TABLE ii_contacts ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_frames ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_lenses ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_other ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_otherproducts ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_services ADD PRIMARY KEY (ii_id);
ALTER TABLE invoices ADD PRIMARY KEY (invoice_id);



-- --------------------------------------------------------------------------------------------------------------------
-- Group the contacts invoice items
-- --------------------------------------------------------------------------------------------------------------------

--  Combine invoice & invoice item information that will be needed for grouping

ALTER TABLE ii_contacts ADD COLUMN service_date DATE;
ALTER TABLE ii_contacts ADD COLUMN patient_id INTEGER;
ALTER TABLE ii_contacts ADD COLUMN provider_id INTEGER;

UPDATE ii_contacts
SET service_date = invoices.service_date,
    patient_id = invoices.patient_id,
    provider_id = invoices.provider_id
FROM invoices
WHERE ii_contacts.invoice_id = invoices.invoice_id;


-- These groups are preliminary, and will be later sorted into better combinations of "orders".
--      One contact order can consist of different types for right vs left eyes. We can put those together later.

DROP TABLE IF EXISTS contacts_groups;
CREATE TABLE contacts_groups (

    count SMALLINT,
    service_date DATE,
    post_date DATE,
    manufacturer VARCHAR,
    model VARCHAR,
    pack_size SMALLINT,
    qty SMALLINT,
    product_location VARCHAR,
    patient_id BIGINT,
    contactsgroup_id SERIAL PRIMARY KEY
);


ALTER TABLE ii_contacts DROP COLUMN IF EXISTS contactsgroup_id;
ALTER TABLE ii_contacts ADD COLUMN contactsgroup_id INTEGER;

ALTER TABLE ii_contacts DROP COLUMN IF EXISTS contactsorder_id;
ALTER TABLE ii_contacts ADD COLUMN contactsorder_id INTEGER;


INSERT INTO contacts_groups
SELECT count(*), service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id
FROM ii_contacts
GROUP BY service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id;

UPDATE ii_contacts iic
SET contactsgroup_id = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cg.service_date = iic.service_date
    AND cg.post_date = iic.post_date
    AND cg.manufacturer = iic.manufacturer
    AND cg.model = iic.model
    AND cg.pack_size = iic.pack_size
    AND cg.qty = iic.qty
    AND cg.product_location = iic.product_location
    AND cg.patient_id = iic.patient_id;

ALTER TABLE contacts_groups ADD COLUMN full_price NUMERIC(8,2) DEFAULT 0.00;
ALTER TABLE contacts_groups ADD COLUMN paid NUMERIC(8,2) DEFAULT 0.00;

-- TODO: THIS DOESNT ACTUALLY CREATE TOTALS AS ONLY ONE INVOICE ITEM IS ADDED FOR EACH.

UPDATE contacts_groups cg
SET full_price = iic.full_price
FROM ii_contacts iic
WHERE cg.contactsgroup_id = iic.contactsgroup_id;

-- This next step takes a long time to process, but it's necessary to make a true sum of every contact lens group

UPDATE contacts_groups cg
SET paid = (SELECT SUM(iic.paid) 
            FROM ii_contacts iic
            WHERE cg.contactsgroup_id = iic.contactsgroup_id);


-- --------------------------------------------------------------------------------------------------------------------
--  Fix pricing with logical multiples
-- --------------------------------------------------------------------------------------------------------------------

-- There are a few remaining "orders" where the amount paid is 2, 4, or 8 times the full_price
--  This likely indicates that the quantity and full_price needs to be multiplied accordingly.

--      This assumption is acceptable because contacts are partially paid only in very rare situations.

UPDATE contacts_groups
SET qty =  qty * 2,
    full_price = full_price * 2
WHERE full_price * 2 = paid;

UPDATE contacts_groups
SET qty =  qty * 4,
    full_price = full_price * 4
WHERE full_price * 4 = paid;

UPDATE contacts_groups
SET qty =  qty * 8,
    full_price = full_price * 8
WHERE full_price * 8 = paid;


-- --------------------------------------------------------------------------------------------------------------------
-- Sort groups into orders.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_orders;
CREATE TABLE contacts_orders (

    count SMALLINT,
    date_beginning DATE,
    date_end DATE,
    manufacturer VARCHAR,
    model VARCHAR,
    pack_size SMALLINT,
    qty SMALLINT,
    product_location VARCHAR,
    patient_id BIGINT,
    match_group_id INTEGER,         -- This is only used for the purpose of matching contacts groups 
                                    --          to existing orders and invoice items.
    contactsorder_id SERIAL PRIMARY KEY
);

-- Set aside all the groups where full_price = paid as fully identified orders.

INSERT INTO contacts_orders (count, date_beginning, date_end, manufacturer, model, pack_size, qty, 
                                product_location, patient_id, match_group_id)
SELECT count, service_date, post_date, manufacturer, model, pack_size, qty, 
                                product_location, patient_id, contactsgroup_id
FROM contacts_groups cg
WHERE cg.full_price = cg.paid;

DELETE FROM contacts_groups
WHERE full_price = paid;

UPDATE ii_contacts iic
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iic.contactsgroup_id;

UPDATE contacts_orders
SET match_group_id = NULL;

UPDATE contacts_orders
SET date_end = date_beginning,
    date_beginning = date_end
WHERE date_end < date_beginning; -- This will probably result in 0, but we should check.


-- --------------------------------------------------------------------------------------------------------------------
-- Further group the remaining contact lens invoice items, using a broader matching.
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE contacts_groups ADD COLUMN paid_percent REAL;
ALTER TABLE contacts_groups ADD COLUMN match_group_id INTEGER;
ALTER TABLE contacts_groups ADD COLUMN date_diff INTEGER;

UPDATE contacts_groups
SET paid_percent = paid / full_price * 100
WHERE full_price != 0;


--  Start by matching with the same model, pack size, patient, and post date.
--          This means it searches WITHOUT reguard to service date, 
--          manufacturer, qty, and product location.


DROP TABLE IF EXISTS contacts_groups_dup;
CREATE TABLE contacts_groups_dup (
    patient_id BIGINT,
    model VARCHAR,
    pack_size SMALLINT,
    post_date DATE,
    contactsgroup_id_1 INTEGER,
    contactsgroup_id_2 INTEGER,
    contactsgroup_id_3 INTEGER,
    contactsgroup_id_4 INTEGER
);

INSERT INTO contacts_groups_dup (patient_id, model, pack_size, post_date)
SELECT patient_id, model, pack_size, post_date FROM contacts_groups
GROUP BY patient_id, model, pack_size, post_date;

UPDATE contacts_groups_dup cgd
SET contactsgroup_id_1 = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cgd.patient_id = cg.patient_id
    AND cgd.model = cg.model
    AND cgd.pack_size = cg.pack_size
    AND cgd.post_date = cg.post_date;
    
UPDATE contacts_groups_dup cgd
SET contactsgroup_id_2 = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cgd.contactsgroup_id_1 != cg.contactsgroup_id
    AND cgd.patient_id = cg.patient_id
    AND cgd.model = cg.model
    AND cgd.pack_size = cg.pack_size
    AND cgd.post_date = cg.post_date;
    
UPDATE contacts_groups_dup cgd
SET contactsgroup_id_3 = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cgd.contactsgroup_id_1 != cg.contactsgroup_id
    AND cgd.contactsgroup_id_2 != cg.contactsgroup_id
    AND cgd.patient_id = cg.patient_id
    AND cgd.model = cg.model
    AND cgd.pack_size = cg.pack_size
    AND cgd.post_date = cg.post_date;
    
UPDATE contacts_groups_dup cgd
SET contactsgroup_id_4 = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cgd.contactsgroup_id_1 != cg.contactsgroup_id
    AND cgd.contactsgroup_id_2 != cg.contactsgroup_id
    AND cgd.contactsgroup_id_3 != cg.contactsgroup_id
    AND cgd.patient_id = cg.patient_id
    AND cgd.model = cg.model
    AND cgd.pack_size = cg.pack_size
    AND cgd.post_date = cg.post_date;

DELETE FROM contacts_groups_dup
WHERE contactsgroup_id_2 IS NULL
    AND contactsgroup_id_3 IS NULL
    AND contactsgroup_id_4 IS NULL;

--  Recombine these new groups.
    
UPDATE ii_contacts iic
SET contactsgroup_id = cgd.contactsgroup_id_1
FROM contacts_groups_dup cgd
WHERE iic.contactsgroup_id = cgd.contactsgroup_id_2;

UPDATE ii_contacts iic
SET contactsgroup_id = cgd.contactsgroup_id_1
FROM contacts_groups_dup cgd
WHERE iic.contactsgroup_id = cgd.contactsgroup_id_3;

UPDATE ii_contacts iic
SET contactsgroup_id = contactsgroup_id_1
FROM contacts_groups_dup cgd
WHERE iic.contactsgroup_id = cgd.contactsgroup_id_4;


UPDATE contacts_groups cg
SET paid = (SELECT SUM(iic.paid) 
                FROM ii_contacts iic
                WHERE cgd.contactsgroup_id_1 = iic.contactsgroup_id)
FROM contacts_groups_dup cgd
WHERE cg.contactsgroup_id = cgd.contactsgroup_id_1;


DELETE FROM contacts_groups cg
USING contacts_groups_dup cgd
WHERE cg.contactsgroup_id = cgd.contactsgroup_id_2
    OR cg.contactsgroup_id = cgd.contactsgroup_id_3
    OR cg.contactsgroup_id = cgd.contactsgroup_id_4;


-- There are a few remaining "orders" where the amount paid is 2 or 4 times the full_price
--  This likely indicates that the quantity and full_price needs to be multiplied accordingly.

UPDATE contacts_groups
    SET qty =  qty * 2,
        full_price = full_price * 2
WHERE full_price * 2 = paid;

UPDATE contacts_groups
    SET qty =  qty * 4,
        full_price = full_price * 4
WHERE full_price * 4 = paid;


-- Set aside all the groups where full_price = paid as fully identified orders.

INSERT INTO contacts_orders (count, date_beginning, date_end, manufacturer, model, pack_size, qty, product_location, patient_id, match_group_id)
SELECT count, service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id, contactsgroup_id
FROM contacts_groups cg
WHERE cg.full_price = cg.paid;

DELETE FROM contacts_groups
WHERE full_price = paid;

UPDATE ii_contacts iic
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iic.contactsgroup_id;

UPDATE contacts_orders
SET match_group_id = NULL;

UPDATE contacts_orders
SET date_end = date_beginning,
    date_beginning = date_end
WHERE date_end < date_beginning; -- This will probably result in 0, but we should check.


-- --------------------------------------------------------------------------------------------------------------------
--  Get rid of any remaining groups where 0 was paid.
-- --------------------------------------------------------------------------------------------------------------------

UPDATE ii_contacts
SET contactsgroup_id = NULL
FROM contacts_groups
WHERE ii_contacts.contactsgroup_id = contacts_groups.contactsgroup_id
    AND contacts_groups.paid = 0;

DELETE FROM contacts_groups
WHERE paid = 0;


-- --------------------------------------------------------------------------------------------------------------------
--  Identify & remove heavily discounted groups.
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE contacts_groups ADD COLUMN discounts NUMERIC(8, 2);
ALTER TABLE contacts_groups ADD COLUMN discount_percent REAL;

UPDATE contacts_groups cg
SET discounts = (SELECT SUM(iic.discounts) 
                FROM ii_contacts iic
                WHERE cg.contactsgroup_id = iic.contactsgroup_id);

UPDATE contacts_groups cg
SET discount_percent = discounts / full_price * -100;


-- This is different from the later step of removing heavily ADJUSTED (potentially written-off) orders

UPDATE ii_contacts
SET contactsgroup_id = NULL
FROM contacts_groups
WHERE ii_contacts.contactsgroup_id = contacts_groups.contactsgroup_id
    AND contacts_groups.discount_percent > 20;

DELETE FROM contacts_groups
WHERE discount_percent > 20;


-- --------------------------------------------------------------------------------------------------------------------
--  Set aside any specialty contacts orders.
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE contacts_groups ADD COLUMN is_specialty BOOLEAN DEFAULT False;

UPDATE contacts_groups cg
SET is_specialty = True
FROM contacts_inventory ci
WHERE cg.model = ci.model
    AND ci.category = 'Specialty';

INSERT INTO contacts_orders (count, date_beginning, date_end, manufacturer, model, pack_size, qty, product_location, patient_id, match_group_id)
SELECT count, service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id, contactsgroup_id
FROM contacts_groups cg
WHERE cg.is_specialty = True;

DELETE FROM contacts_groups
WHERE is_specialty = True;

UPDATE ii_contacts iic
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iic.contactsgroup_id;

UPDATE contacts_orders
SET match_group_id = NULL;

UPDATE contacts_orders
SET date_end = date_beginning,
    date_beginning = date_end
WHERE date_end < date_beginning; -- This will probably result in 0, but we should check.


-- --------------------------------------------------------------------------------------------------------------------
--  Correct pricing & quantities when the full price is NEARLY a match
-- --------------------------------------------------------------------------------------------------------------------

UPDATE contacts_groups
    SET qty =  qty * 2,
        full_price = full_price * 2
WHERE full_price * 2 < paid * 1.20
    AND full_price * 2 > paid * 0.80;

UPDATE contacts_groups
    SET qty =  qty * 4,
        full_price = full_price * 4
WHERE full_price * 4 < paid * 1.20
    AND full_price * 4 > paid * 0.80;


-- Set aside all the groups where full_price is near to paid by %20 as fully identified orders.

INSERT INTO contacts_orders (count, date_beginning, date_end, manufacturer, model, pack_size, qty, product_location, patient_id, match_group_id)
SELECT count, service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id, contactsgroup_id
FROM contacts_groups cg
WHERE full_price < paid * 1.20
    AND full_price > paid * 0.80;

DELETE FROM contacts_groups
WHERE full_price < paid * 1.20
    AND full_price > paid * 0.80;

UPDATE ii_contacts iic
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iic.contactsgroup_id;

UPDATE contacts_orders
SET match_group_id = NULL;

UPDATE contacts_orders
SET date_end = date_beginning,
    date_beginning = date_end
WHERE date_end < date_beginning; -- This will probably result in 0, but we should check.


-- --------------------------------------------------------------------------------------------------------------------
--  Sort through the last few groups
-- --------------------------------------------------------------------------------------------------------------------

--  Remove orders that are less than half paid. Remember, "adjustments" also includes write-offs.

UPDATE ii_contacts
SET contactsgroup_id = NULL
FROM contacts_groups
WHERE ii_contacts.contactsgroup_id = contacts_groups.contactsgroup_id
    AND contacts_groups.paid_percent < 50;

DELETE FROM contacts_groups
WHERE paid_percent < 50;


--  Bear in mind medically necessary contacts are often paid at a rate less than %20 of the full price.

UPDATE contacts_groups
SET qty = qty * 2,
    full_price = full_price * 2
WHERE paid_percent <= 200;

UPDATE contacts_groups
SET qty = qty * 3,
    full_price = full_price * 3
WHERE paid_percent < 600
    AND paid_percent > 200;

UPDATE contacts_groups
SET qty = qty * 8,
    full_price = full_price * 8
WHERE paid_percent >= 600;


UPDATE contacts_groups
SET paid_percent = paid / full_price * 100
WHERE full_price != 0;


--  Convert the remaining groups into orders.

INSERT INTO contacts_orders (count, date_beginning, date_end, manufacturer, model, pack_size, qty, product_location, patient_id, match_group_id)
SELECT count, service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id, contactsgroup_id
FROM contacts_groups cg;

UPDATE ii_contacts iic
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iic.contactsgroup_id;

UPDATE contacts_orders
SET match_group_id = NULL;

UPDATE contacts_orders
SET date_end = date_beginning,
    date_beginning = date_end
WHERE date_end < date_beginning; -- This will probably result in 0, but we should check.


-- --------------------------------------------------------------------------------------------------------------------
--      Identify primary payor
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE contacts_orders DROP COLUMN IF EXISTS primary_payor;
ALTER TABLE contacts_orders ADD COLUMN primary_payor VARCHAR DEFAULT 'private pay';

UPDATE contacts_orders
SET primary_payor = invoices.insurance_name
FROM ii_contacts iic
JOIN invoices
    ON iic.invoice_id = invoices.invoice_id
WHERE contacts_orders.contactsorder_id = iic.contactsorder_id
    AND invoices.payor_type = 'insurance'
    AND iic.paid > 0.00;


SELECT primary_payor, COUNT(*) FROM contacts_orders
GROUP BY primary_payor
ORDER BY COUNT(*) DESC;


-- --------------------------------------------------------------------------------------------------------------------
--      Identify employee
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE contacts_orders ADD COLUMN employee_id INTEGER;

UPDATE contacts_orders
SET employee_id = iic.employee_id
FROM ii_contacts iic
WHERE contacts_orders.contactsorder_id = iic.contactsorder_id;


-- --------------------------------------------------------------------------------------------------------------------
--      Identify inventory ID
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE contacts_orders ADD COLUMN inventory_id INTEGER;

UPDATE contacts_orders co
SET inventory_id = ci.inventory_id
FROM contacts_inventory ci
WHERE co.model = ci.model
    AND co.pack_size = ci.pack_size;


-- --------------------------------------------------------------------------------------------------------------------
--      Identify year supply
-- --------------------------------------------------------------------------------------------------------------------

-- We determine whether a non-specialty contact lens order is sold as a full year supply. Because this does not apply
--  to specialty lenses, it will not be a boolean, but rather single character indicating Yes, No, or Specialty.

ALTER TABLE contacts_orders ADD COLUMN year_supply CHAR(1);

UPDATE contacts_orders 
SET year_supply = 'N';

UPDATE contacts_orders co
SET year_supply = 'S'
FROM contacts_inventory ci
WHERE co.inventory_id = ci.inventory_id
    AND ci.modality = 'specialty';

UPDATE contacts_orders co
SET year_supply = 'Y'
FROM contacts_inventory ci
WHERE co.inventory_id = ci.inventory_id
    AND ci.modality = 'daily'
    AND co.pack_size * co.qty = 720;

UPDATE contacts_orders co
SET year_supply = 'Y'
FROM contacts_inventory ci
WHERE co.inventory_id = ci.inventory_id
    AND ci.modality = 'weekly'
    AND co.pack_size * co.qty = 104;

UPDATE contacts_orders co
SET year_supply = 'Y'
FROM contacts_inventory ci
WHERE co.inventory_id = ci.inventory_id
    AND ci.modality = 'biweekly'
    AND co.pack_size * co.qty = 48;

UPDATE contacts_orders co
SET year_supply = 'Y'
FROM contacts_inventory ci
WHERE co.inventory_id = ci.inventory_id
    AND ci.modality = 'monthly'
    AND co.pack_size * co.qty = 24;


-- --------------------------------------------------------------------------------------------------------------------
--      Identify total value & total paid
-- --------------------------------------------------------------------------------------------------------------------

-- This was completed for contacts groups in early stages of this. It may not be entirely accurate
--  by the end of the sorting/grouping process, so it's worth taking the extra time to recalculate.

ALTER TABLE contacts_orders ADD COLUMN total_value NUMERIC(7, 2) DEFAULT 0;
ALTER TABLE contacts_orders ADD COLUMN total_paid NUMERIC(7, 2) DEFAULT 0;

UPDATE contacts_orders co
SET total_value = ii.unit_price * co.qty
FROM ii_contacts ii
WHERE co.contactsorder_id = ii.contactsorder_id;
                    
UPDATE contacts_orders co
SET total_paid = (SELECT SUM(ii.paid) 
                    FROM ii_contacts ii
                    WHERE co.contactsorder_id = ii.contactsorder_id);


-- --------------------------------------------------------------------------------------------------------------------
--      Determine single date for order
-- --------------------------------------------------------------------------------------------------------------------

--      Only about %6 of contacts orders have different start and end dates. Most of those have start and end dates 
--          that are within two weeks of each other. We can safely assume most end dates that are different are only
--          due to billing changes and not pertaining to when the order was placed.

ALTER TABLE contacts_orders DROP COLUMN date_end;
ALTER TABLE contacts_orders RENAME COLUMN date_beginning TO order_date;


-- --------------------------------------------------------------------------------------------------------------------
--      Show Results
-- --------------------------------------------------------------------------------------------------------------------

SELECT COUNT(*) as "Count of Contacts Orders" FROM contacts_orders;


-- --------------------------------------------------------------------------------------------------------------------
--  Clean Up
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE contacts_orders DROP COLUMN IF EXISTS count;
ALTER TABLE contacts_orders DROP COLUMN IF EXISTS match_group_id;
ALTER TABLE ii_contacts DROP COLUMN IF EXISTS contactsgroup_id;

DROP TABLE IF EXISTS contacts_groups;
DROP TABLE IF EXISTS contacts_groups_dup;

ALTER TABLE ii_contacts DROP COLUMN service_date;
ALTER TABLE ii_contacts DROP COLUMN patient_id;
ALTER TABLE ii_contacts DROP COLUMN provider_id;


-- --------------------------------------------------------------------------------------------------------------------
--  Create save point before moving on to the next step.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save4_contacts_inventory;
DROP TABLE IF EXISTS save4_contacts_orders;
DROP TABLE IF EXISTS save4_frame_inventory;
DROP TABLE IF EXISTS save4_frame_orders;
DROP TABLE IF EXISTS save4_weekly_inventory;

DROP TABLE IF EXISTS save4_employees;
DROP TABLE IF EXISTS save4_patients;
DROP TABLE IF EXISTS save4_providers;

DROP TABLE IF EXISTS save4_ii_adhoc;
DROP TABLE IF EXISTS save4_ii_contacts;
DROP TABLE IF EXISTS save4_ii_frames;
DROP TABLE IF EXISTS save4_ii_lenses;
DROP TABLE IF EXISTS save4_ii_other;
DROP TABLE IF EXISTS save4_ii_otherproducts;
DROP TABLE IF EXISTS save4_ii_services;
DROP TABLE IF EXISTS save4_invoices;

CREATE TABLE save4_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save4_contacts_orders AS TABLE contacts_orders;
CREATE TABLE save4_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save4_frame_orders AS TABLE frame_orders;
CREATE TABLE save4_weekly_inventory AS TABLE weekly_inventory;

CREATE TABLE save4_employees AS TABLE employees;
CREATE TABLE save4_patients AS TABLE patients;
CREATE TABLE save4_providers AS TABLE providers;

CREATE TABLE save4_ii_adhoc AS TABLE ii_adhoc;
CREATE TABLE save4_ii_contacts AS TABLE ii_contacts;
CREATE TABLE save4_ii_frames AS TABLE ii_frames;
CREATE TABLE save4_ii_lenses AS TABLE ii_lenses;
CREATE TABLE save4_ii_other AS TABLE ii_other;
CREATE TABLE save4_ii_otherproducts AS TABLE ii_otherproducts;
CREATE TABLE save4_ii_services AS TABLE ii_services;
CREATE TABLE save4_invoices AS TABLE invoices;
