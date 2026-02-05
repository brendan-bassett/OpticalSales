
/*
-----------------------------------------------------------------------------------------------------------------------
        3.2 IDENTIFY CONTACTS ORDERS
            
       Group the invoice items that represent individual contact lens orders. Then identify the inventory item that 
       corresponds to each order.

       This ignores certain situations where contact lenses were exchanged.
-----------------------------------------------------------------------------------------------------------------------
*/


ALTER TABLE invoiceitems_products DROP COLUMN IF EXISTS contactsgroup_id;
ALTER TABLE invoiceitems_products DROP COLUMN IF EXISTS contactsorder_id;

ALTER TABLE invoiceitems_products ADD COLUMN contactsgroup_id INTEGER;
ALTER TABLE invoiceitems_products ADD COLUMN contactsorder_id INTEGER;

-- --------------------------------------------------------------------------------------------------------------------
-- Group the contacts invoice items
-- --------------------------------------------------------------------------------------------------------------------

-- These groups are preliminary, and will be later sorted into better combinations of "orders"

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

INSERT INTO contacts_groups
SELECT count(*), service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id
FROM invoiceitems_products
WHERE type = 'Contact Lenses'
GROUP BY service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id;

UPDATE invoiceitems_products iip
SET contactsgroup_id = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cg.service_date = iip.service_date
    AND cg.post_date = iip.post_date
    AND cg.manufacturer = iip.manufacturer
    AND cg.model = iip.model
    AND cg.pack_size = iip.pack_size
    AND cg.qty = iip.qty
    AND cg.product_location = iip.product_location
    AND cg.patient_id = iip.patient_id;

ALTER TABLE contacts_groups ADD COLUMN full_price NUMERIC(8,2) DEFAULT 0.00;
ALTER TABLE contacts_groups ADD COLUMN paid NUMERIC(8,2) DEFAULT 0.00;

-- TODO: THIS DOESNT ACTUALLY CREATE TOTALS AS ONLY ONE INVOICE ITEM IS ADDED FOR EACH.

UPDATE contacts_groups cg
SET full_price = iip.full_price
FROM invoiceitems_products iip
WHERE cg.contactsgroup_id = iip.contactsgroup_id;

-- Create a temporary table for only contact lens invoice items. This speeds up the next resource-heavy operation.

DROP TABLE IF EXISTS invoiceitems_products_contacts;
CREATE TABLE invoiceitems_products_contacts AS TABLE invoiceitems_products;

DELETE FROM invoiceitems_products_contacts
WHERE type != 'Contact Lenses';

-- This next step takes a long time to process, but it's necessary to make a true sum of every contact lens group

UPDATE contacts_groups cg
SET paid = (SELECT SUM(iipc.paid) 
                FROM invoiceitems_products_contacts iipc
                WHERE cg.contactsgroup_id = iipc.contactsgroup_id);


-- --------------------------------------------------------------------------------------------------------------------
--  Create or load from save point 
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS tempsave_contacts_groups;
CREATE TABLE tempsave_contacts_groups AS TABLE contacts_groups;


DROP TABLE IF EXISTS contacts_groups;
CREATE TABLE contacts_groups AS TABLE tempsave_contacts_groups;


-- --------------------------------------------------------------------------------------------------------------------
--  Fix pricing with logical multiples
-- --------------------------------------------------------------------------------------------------------------------

-- There are a few remaining "orders" where the amount paid is 2, 4, or 8 times the full_price
--  This likely indicates that the quantity and full_price needs to be multiplied accordingly.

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
    match_group_id INTEGER,         -- This is only used for the purpose of matching contacts groups to existing orders nad invoice items.
    contactsorder_id SERIAL PRIMARY KEY
);

-- Set aside all the groups where full_price = paid as fully identified orders.

INSERT INTO contacts_orders (count, date_beginning, date_end, manufacturer, model, pack_size, qty, product_location, patient_id, match_group_id)
SELECT count, service_date, post_date, manufacturer, model, pack_size, qty, product_location, patient_id, contactsgroup_id
FROM contacts_groups cg
WHERE cg.full_price = cg.paid;

DELETE FROM contacts_groups
WHERE full_price = paid;

UPDATE invoiceitems_products iip
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iip.contactsgroup_id;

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
SET paid_percent = paid / full_price
WHERE full_price != 0;


-- --------------------------------------------------------------------------------------------------------------------
--  Start by matching with the same model, patient, and post date.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_groups_dup;
CREATE TABLE contacts_groups_dup (
    patient_id BIGINT,
    model VARCHAR,
    post_date DATE,
    contactsgroup_id_1 INTEGER,
    contactsgroup_id_2 INTEGER,
    contactsgroup_id_3 INTEGER,
    contactsgroup_id_4 INTEGER
);

INSERT INTO contacts_groups_dup (patient_id, model, post_date)
SELECT patient_id, model, post_date FROM contacts_groups
GROUP BY patient_id, model, post_date;

UPDATE contacts_groups_dup cgd
SET contactsgroup_id_1 = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cgd.patient_id = cg.patient_id
    AND cgd.model = cg.model
    AND cgd.post_date = cg.post_date;
    
UPDATE contacts_groups_dup cgd
SET contactsgroup_id_2 = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cgd.contactsgroup_id_1 != cg.contactsgroup_id
    AND cgd.patient_id = cg.patient_id
    AND cgd.model = cg.model
    AND cgd.post_date = cg.post_date;
    
UPDATE contacts_groups_dup cgd
SET contactsgroup_id_3 = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cgd.contactsgroup_id_1 != cg.contactsgroup_id
    AND cgd.contactsgroup_id_2 != cg.contactsgroup_id
    AND cgd.patient_id = cg.patient_id
    AND cgd.model = cg.model
    AND cgd.post_date = cg.post_date;
    
UPDATE contacts_groups_dup cgd
SET contactsgroup_id_4 = cg.contactsgroup_id
FROM contacts_groups cg
WHERE cgd.contactsgroup_id_1 != cg.contactsgroup_id
    AND cgd.contactsgroup_id_2 != cg.contactsgroup_id
    AND cgd.contactsgroup_id_3 != cg.contactsgroup_id
    AND cgd.patient_id = cg.patient_id
    AND cgd.model = cg.model
    AND cgd.post_date = cg.post_date;

DELETE FROM contacts_groups_dup
WHERE contactsgroup_id_2 IS NULL
    AND contactsgroup_id_3 IS NULL
    AND contactsgroup_id_4 IS NULL;

--  Recombine these new groups.
    
UPDATE invoiceitems_products iip
SET contactsgroup_id = cgd.contactsgroup_id_1
FROM contacts_groups_dup cgd
WHERE iip.contactsgroup_id = cgd.contactsgroup_id_2;

UPDATE invoiceitems_products iip
SET contactsgroup_id = cgd.contactsgroup_id_1
FROM contacts_groups_dup cgd
WHERE iip.contactsgroup_id = cgd.contactsgroup_id_3;

UPDATE invoiceitems_products iip
SET contactsgroup_id = contactsgroup_id_1
FROM contacts_groups_dup cgd
WHERE iip.contactsgroup_id = cgd.contactsgroup_id_4;


UPDATE contacts_groups cg
SET paid = (SELECT SUM(iipc.paid) 
                FROM invoiceitems_products_contacts iipc
                WHERE cgd.contactsgroup_id_1 = iipc.contactsgroup_id)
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

UPDATE invoiceitems_products iip
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iip.contactsgroup_id;

UPDATE contacts_orders
SET match_group_id = NULL;

UPDATE contacts_orders
SET date_end = date_beginning,
    date_beginning = date_end
WHERE date_end < date_beginning; -- This will probably result in 0, but we should check.


-- --------------------------------------------------------------------------------------------------------------------
--  Get rid of any remaining groups where 0 was paid.
-- --------------------------------------------------------------------------------------------------------------------

DELETE FROM contacts_groups
WHERE paid = 0;

SELECT count(*) FROM contacts_groups;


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

UPDATE invoiceitems_products iip
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iip.contactsgroup_id;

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

UPDATE invoiceitems_products iip
SET contactsorder_id = co.contactsorder_id
FROM contacts_orders co
WHERE co.match_group_id = iip.contactsgroup_id;

UPDATE contacts_orders
SET match_group_id = NULL;

UPDATE contacts_orders
SET date_end = date_beginning,
    date_beginning = date_end
WHERE date_end < date_beginning; -- This will probably result in 0, but we should check.


/*

-- --------------------------------------------------------------------------------------------------------------------
--  Clean up temporary tables
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_groups_dup;
DROP TABLE IF EXISTS invoiceitems_products_contacts;

*/