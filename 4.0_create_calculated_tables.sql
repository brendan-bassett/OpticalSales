
/*
-----------------------------------------------------------------------------------------------------------------------
        4.0 CREATE CALCULATED TABLES
            
-----------------------------------------------------------------------------------------------------------------------
*/


--      Combine contacts, lenses, frames, exams, and cl fits together for the calculation of rates in Power BI.

DROP TABLE IF EXISTS product_exams;
CREATE TABLE product_exams(
    service_date DATE,
    location VARCHAR,
    type VARCHAR
);

INSERT INTO product_exams
SELECT post_date, product_location, 'Frame'
FROM frame_orders;

INSERT INTO product_exams
SELECT date_beginning, product_location, 'Contacts'
FROM contacts_orders;

INSERT INTO product_exams
SELECT post_date, product_location, 'Lenses'
FROM invoiceitems_lenses
WHERE invoiceitems_lenses.type = 'Eyeglass Lenses';

INSERT INTO product_exams
SELECT service_date, location, 'Exam'
FROM exams;

INSERT INTO product_exams
SELECT service_date, location, 'CL Fit'
FROM exams
WHERE clfit_code IS NOT NULL;