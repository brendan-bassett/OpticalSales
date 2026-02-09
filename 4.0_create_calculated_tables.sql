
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


--      List all primary payors.

DROP TABLE IF EXISTS primary_payors;
CREATE TABLE primary_payors (
    primary_payors VARCHAR
);

INSERT INTO primary_payors
SELECT DISTINCT insuranceprovider_new FROM conversion_insuranceproviders;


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
SELECT post_date, product_location, NULL, 'Lenses'
FROM invoiceitems_lenses
WHERE invoiceitems_lenses.type = 'Eyeglass Lenses';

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