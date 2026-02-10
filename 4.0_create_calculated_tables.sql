
/*
-----------------------------------------------------------------------------------------------------------------------
        4.0 CREATE CALCULATED TABLES
            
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
FROM invoiceitems_lenses
WHERE invoiceitems_lenses.type = 'Eyeglass Lenses'
    AND invoiceitems_lenses.paid != 0.00;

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
    insurance_name VARCHAR,
    primary_payor VARCHAR,
    item_count INTEGER
);

INSERT INTO primary_payors (insurance_name, primary_payor)
SELECT DISTINCT insuranceprovider_new, insuranceprovider_new FROM conversion_insuranceproviders;

UPDATE primary_payors
SET item_count = (SELECT COUNT(*) FROM product_services
                    WHERE primary_payors.insurance_name = product_services.primary_payor);

UPDATE primary_payors
SET primary_payor = 'Other'
WHERE item_count < 5;
