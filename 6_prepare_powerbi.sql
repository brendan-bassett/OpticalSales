
/*
-----------------------------------------------------------------------------------------------------------------------
        5. PREPARE FOR POWER BI

        Format fields and Build meta-tables for use with PowerBI
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--  LOAD from save point.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS contacts_orders;
DROP TABLE IF EXISTS frame_inventory;
DROP TABLE IF EXISTS frame_orders;
DROP TABLE IF EXISTS weekly_inventory;

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS providers;

DROP TABLE IF EXISTS ii_adhoc;
DROP TABLE IF EXISTS ii_contacts;
DROP TABLE IF EXISTS ii_exams;
DROP TABLE IF EXISTS ii_frames;
DROP TABLE IF EXISTS ii_lenses;
DROP TABLE IF EXISTS ii_other;
DROP TABLE IF EXISTS ii_otherproducts;
DROP TABLE IF EXISTS ii_otherservices;
DROP TABLE IF EXISTS invoices;


CREATE TABLE contacts_inventory AS TABLE save5_contacts_inventory;
CREATE TABLE contacts_orders AS TABLE save5_contacts_orders;
CREATE TABLE frame_inventory AS TABLE save5_frame_inventory;
CREATE TABLE frame_orders AS TABLE save5_frame_orders;
CREATE TABLE weekly_inventory AS TABLE save5_weekly_inventory;

CREATE TABLE employees AS TABLE save5_employees;
CREATE TABLE patients AS TABLE save5_patients;
CREATE TABLE providers AS TABLE save5_providers;

CREATE TABLE ii_adhoc AS TABLE save5_ii_adhoc;
CREATE TABLE ii_contacts AS TABLE save5_ii_contacts;
CREATE TABLE ii_exams AS TABLE save5_ii_exams;
CREATE TABLE ii_frames AS TABLE save5_ii_frames;
CREATE TABLE ii_lenses AS TABLE save5_ii_lenses;
CREATE TABLE ii_other AS TABLE save5_ii_other;
CREATE TABLE ii_otherproducts AS TABLE save5_ii_otherproducts;
CREATE TABLE ii_otherservices AS TABLE save5_ii_otherservices;
CREATE TABLE invoices AS TABLE save5_invoices;


-- Restart primary keys on all tables. These dont automatically copy over from "AS TABLE"

ALTER TABLE contacts_orders ADD PRIMARY KEY (contactsorder_id);
ALTER TABLE frame_orders ADD PRIMARY KEY (frameorder_id);
ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE weekly_inventory ADD PRIMARY KEY (weeklyinventory_id);

ALTER TABLE patients ADD PRIMARY KEY (patient_id);
ALTER TABLE providers ADD PRIMARY KEY (provider_id);

ALTER TABLE ii_contacts ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_exams ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_frames ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_lenses ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_other ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_otherproducts ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_otherservices ADD PRIMARY KEY (ii_id);
ALTER TABLE invoices ADD PRIMARY KEY (invoice_id);


-- --------------------------------------------------------------------------------------------------------------------
-- Clean Up Text Fields
-- --------------------------------------------------------------------------------------------------------------------

--  Capitalize the first letter of each word

UPDATE contacts_inventory SET category = INITCAP(category);
UPDATE contacts_inventory SET modality = INITCAP(modality);
UPDATE contacts_inventory SET model = INITCAP(model);

UPDATE contacts_orders SET manufacturer = INITCAP(manufacturer);
UPDATE contacts_orders SET model = INITCAP(model);

UPDATE exams SET insurance_name_primary = INITCAP(insurance_name_primary);
UPDATE exams SET insurance_name_secondary = INITCAP(insurance_name_secondary);

UPDATE frame_inventory SET brand = INITCAP(brand);
UPDATE frame_inventory SET location = INITCAP(location);
UPDATE frame_inventory SET manufacturer = INITCAP(manufacturer);
UPDATE frame_inventory SET model = INITCAP(model);

UPDATE frame_orders SET brand = INITCAP(brand);
UPDATE frame_orders SET model = INITCAP(model);
UPDATE frame_orders SET primary_payor = INITCAP(primary_payor);
UPDATE frame_orders SET product_location = INITCAP(product_location);

UPDATE framebrandcategory SET brandname = INITCAP(brandname);

UPDATE ii_adhoc SET description = INITCAP(description);

UPDATE ii_contacts SET manufacturer = INITCAP(manufacturer);
UPDATE ii_contacts SET model = INITCAP(model);

UPDATE ii_clfits SET description = INITCAP(description);

UPDATE ii_exams SET description = INITCAP(description);

UPDATE ii_frames SET brand = INITCAP(brand);
UPDATE ii_frames SET manufacturer = INITCAP(manufacturer);
UPDATE ii_frames SET model = INITCAP(model);
UPDATE ii_frames SET product_location = INITCAP(product_location);

UPDATE ii_imaging SET description = INITCAP(description);

UPDATE ii_lenses SET model = INITCAP(model);
UPDATE ii_lenses SET product_category = INITCAP(product_category);
UPDATE ii_lenses SET product_location = INITCAP(product_location);

UPDATE ii_other SET description = INITCAP(description);

UPDATE ii_otherproducts SET model = INITCAP(model);

UPDATE ii_otherservices SET description = INITCAP(description);

UPDATE ii_refractions SET description = INITCAP(description);

UPDATE invoices SET insurance_name = INITCAP(insurance_name);
UPDATE invoices SET insurance_type = INITCAP(insurance_type);
UPDATE invoices SET location = INITCAP(location);
UPDATE invoices SET payor_type = INITCAP(payor_type);

UPDATE weekly_inventory SET location = INITCAP(location);

/*
-- --------------------------------------------------------------------------------------------------------------------
-- REVERSE: FLATTEN TEXT FIELDS SO ANOTHER BATCH CAN BE PROCESSED
-- --------------------------------------------------------------------------------------------------------------------

--  Capitalize the first letter of each word

UPDATE contacts_inventory SET category = LOWER(category);
UPDATE contacts_inventory SET modality = LOWER(modality);
UPDATE contacts_inventory SET model = LOWER(model);

UPDATE contacts_orders SET manufacturer = LOWER(manufacturer);
UPDATE contacts_orders SET model = LOWER(model);

UPDATE exams SET insurance_name_primary = LOWER(insurance_name_primary);
UPDATE exams SET insurance_name_secondary = LOWER(insurance_name_secondary);

UPDATE frame_inventory SET brand = LOWER(brand);
UPDATE frame_inventory SET location = LOWER(location);
UPDATE frame_inventory SET manufacturer = LOWER(manufacturer);
UPDATE frame_inventory SET model = LOWER(model);

UPDATE frame_orders SET brand = LOWER(brand);
UPDATE frame_orders SET model = LOWER(model);
UPDATE frame_orders SET primary_payor = LOWER(primary_payor);
UPDATE frame_orders SET product_location = LOWER(product_location);

UPDATE framebrandcategory SET brandname = LOWER(brandname);

UPDATE ii_adhoc SET description = LOWER(description);

UPDATE ii_contacts SET manufacturer = LOWER(manufacturer);
UPDATE ii_contacts SET model = LOWER(model);

UPDATE ii_clfits SET description = LOWER(description);

UPDATE ii_exams SET description = LOWER(description);

UPDATE ii_frames SET brand = LOWER(brand);
UPDATE ii_frames SET manufacturer = LOWER(manufacturer);
UPDATE ii_frames SET model = LOWER(model);
UPDATE ii_frames SET product_location = LOWER(product_location);

UPDATE ii_imaging SET description = LOWER(description);

UPDATE ii_lenses SET model = LOWER(model);
UPDATE ii_lenses SET product_category = LOWER(product_category);
UPDATE ii_lenses SET product_location = LOWER(product_location);

UPDATE ii_other SET description = LOWER(description);

UPDATE ii_otherproducts SET model = LOWER(model);

UPDATE ii_otherservices SET description = LOWER(description);

UPDATE ii_refractions SET description = LOWER(description);

UPDATE invoices SET insurance_name = LOWER(insurance_name);
UPDATE invoices SET insurance_type = LOWER(insurance_type);
UPDATE invoices SET location = LOWER(location);
UPDATE invoices SET payor_type = LOWER(payor_type);

UPDATE weekly_inventory SET location = LOWER(location);
*/

-- --------------------------------------------------------------------------------------------------------------------
-- Build Meta-Tables
-- --------------------------------------------------------------------------------------------------------------------


--      List all locations.

DROP TABLE IF EXISTS locations;
CREATE TABLE locations(
    location VARCHAR
);

INSERT INTO locations
SELECT DISTINCT location
FROM exams;


--      Combine contacts, lenses, frames, exams, and cl fits together for the calculation of rates in Power BI.

DROP TABLE IF EXISTS product_services;
CREATE TABLE product_services(
    service_date DATE,
    location VARCHAR,
    primary_payor VARCHAR,
    type VARCHAR
);

INSERT INTO product_services
SELECT post_date, product_location, primary_payor, 'Frame'
FROM frame_orders;

INSERT INTO product_services
SELECT order_date, product_location, primary_payor, 'Contacts'
FROM contacts_orders;

INSERT INTO product_services
SELECT post_date, product_location, insurance_name, 'Lenses'
FROM ii_lenses
JOIN invoices
    ON ii_lenses.invoice_id = invoices.invoice_id
WHERE ii_lenses.paid != 0.00;

INSERT INTO product_services
SELECT service_date, location, insurance_name_primary, 'Exam'
FROM exams;

INSERT INTO product_services
SELECT service_date, location, insurance_name_primary, 'CL Fit'
FROM exams
WHERE clfit_code IS NOT NULL;

INSERT INTO product_services
SELECT service_date, location, insurance_name_primary, 'Imaging'
FROM exams
WHERE imaging_code IS NOT NULL;


UPDATE product_services
SET primary_payor = 'Private Pay'
WHERE primary_payor IS NULL;


--      List all primary payors.

DROP TABLE IF EXISTS primary_payors;
CREATE TABLE primary_payors (
    name VARCHAR,
    item_count INTEGER
);


INSERT INTO primary_payors (name)
SELECT DISTINCT primary_payor FROM product_services;

UPDATE primary_payors
SET item_count = (SELECT COUNT(*) FROM product_services
                    WHERE primary_payors.name = product_services.primary_payor);

UPDATE primary_payors
SET name = 'Other'
WHERE item_count < 5;


--  Combine materials sales

DROP TABLE IF EXISTS materials_orders;
CREATE TABLE materials_orders (
    category VARCHAR,
    employee_id INTEGER,
    description VARCHAR,
    service_date DATE,
    paid INTEGER
);

INSERT INTO materials_orders (category, employee_id, description, service_date, paid)
SELECT 'contacts', employee_id, model, order_date, total_paid
FROM contacts_orders;

INSERT INTO materials_orders (category, employee_id, description, service_date, paid)
SELECT 'lenses', employee_id, model, service_date, paid
FROM lens_orders;
    
INSERT INTO materials_orders (category, employee_id, description, service_date, paid)
SELECT 'frames', employee_id, model, post_date, total_paid
FROM frame_orders;