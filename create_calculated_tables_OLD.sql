
/*
-----------------------------------------------------------------------------------------------------------------------
        5. CREATE CALCULATED TABLES

        Build meta-tables for use with PowerBI
-----------------------------------------------------------------------------------------------------------------------
*/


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
