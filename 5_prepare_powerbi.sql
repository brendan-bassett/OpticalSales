
/*
-----------------------------------------------------------------------------------------------------------------------
        5. PREPARE FOR POWER BI

        Format fields and Build meta-tables for use with PowerBI
-----------------------------------------------------------------------------------------------------------------------
*/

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
SELECT date_beginning, product_location, primary_payor, 'Contacts'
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


