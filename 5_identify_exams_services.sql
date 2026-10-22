
/*
-----------------------------------------------------------------------------------------------------------------------
        4. IDENTIFY EXAMS
            
       Group the invoice items that represent individual exams, along with their commonly associated services.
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
DROP TABLE IF EXISTS ii_frames;
DROP TABLE IF EXISTS ii_lenses;
DROP TABLE IF EXISTS ii_other;
DROP TABLE IF EXISTS ii_otherproducts;
DROP TABLE IF EXISTS ii_services;
DROP TABLE IF EXISTS invoices;


CREATE TABLE contacts_inventory AS TABLE save4_contacts_inventory;
CREATE TABLE contacts_orders AS TABLE save4_contacts_orders;
CREATE TABLE frame_inventory AS TABLE save4_frame_inventory;
CREATE TABLE frame_orders AS TABLE save4_frame_orders;
CREATE TABLE weekly_inventory AS TABLE save4_weekly_inventory;

CREATE TABLE employees AS TABLE save4_employees;
CREATE TABLE patients AS TABLE save4_patients;
CREATE TABLE providers AS TABLE save4_providers;

CREATE TABLE ii_adhoc AS TABLE save4_ii_adhoc;
CREATE TABLE ii_contacts AS TABLE save4_ii_contacts;
CREATE TABLE ii_frames AS TABLE save4_ii_frames;
CREATE TABLE ii_lenses AS TABLE save4_ii_lenses;
CREATE TABLE ii_other AS TABLE save4_ii_other;
CREATE TABLE ii_otherproducts AS TABLE save4_ii_otherproducts;
CREATE TABLE ii_services AS TABLE save4_ii_services;
CREATE TABLE invoices AS TABLE save4_invoices;


-- Restart primary keys on all tables. These dont automatically copy over from "AS TABLE"

ALTER TABLE contacts_orders ADD PRIMARY KEY (contactsorder_id);
ALTER TABLE frame_orders ADD PRIMARY KEY (frameorder_id);
ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE weekly_inventory ADD PRIMARY KEY (weeklyinventory_id);

ALTER TABLE employees ADD PRIMARY KEY (employee_id);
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
-- Indicate which groups of invoices refer to the same exams.
-- --------------------------------------------------------------------------------------------------------------------

--  Combine invoice & invoice item information that will be needed for grouping

ALTER TABLE ii_services ADD COLUMN insurance_name VARCHAR;
ALTER TABLE ii_services ADD COLUMN location VARCHAR;
ALTER TABLE ii_services ADD COLUMN patient_id INTEGER;
ALTER TABLE ii_services ADD COLUMN payor_type VARCHAR;
ALTER TABLE ii_services ADD COLUMN provider_id INTEGER;
ALTER TABLE ii_services ADD COLUMN service_date DATE;

UPDATE ii_services
SET insurance_name = invoices.insurance_name,
    location = invoices.location,
    service_date = invoices.service_date,
    patient_id = invoices.patient_id,
    payor_type = invoices.payor_type,
    provider_id = invoices.provider_id
FROM invoices
WHERE ii_services.invoice_id = invoices.invoice_id;


-- Create a table for grouping various services that relate to the same exam.

DROP TABLE IF EXISTS exams;
CREATE TABLE exams (
    exam_id SERIAL PRIMARY KEY,
    service_date DATE,
    patient_id BIGINT,
    provider_id INTEGER,
    location VARCHAR,

    total_price NUMERIC(6, 2) DEFAULT 0.00,
    total_paid NUMERIC(6, 2) DEFAULT 0.00,
    patient_paid NUMERIC(6, 2) DEFAULT 0.00,
    insurance_name_primary VARCHAR,
    insurance_paid_primary NUMERIC(6, 2) DEFAULT 0.00,
    insurance_name_secondary VARCHAR,
    insurance_paid_secondary NUMERIC(6, 2) DEFAULT 0.00,

    exam_code VARCHAR,
    exam_price NUMERIC(6, 2) DEFAULT 0.00,
    exam_paid NUMERIC(6, 2) DEFAULT 0.00,
    exam_paid_patient NUMERIC(6, 2) DEFAULT 0.00,
    exam_paid_insurance_primary NUMERIC(6, 2) DEFAULT 0.00,
    exam_paid_insurance_secondary NUMERIC(6, 2) DEFAULT 0.00,

    refraction_code VARCHAR,
    refraction_price NUMERIC(6, 2) DEFAULT 0.00,
    refraction_paid NUMERIC(6, 2) DEFAULT 0.00,
    refraction_paid_patient NUMERIC(6, 2) DEFAULT 0.00,
    refraction_paid_insurance_primary NUMERIC(6, 2) DEFAULT 0.00,
    refraction_paid_insurance_secondary NUMERIC(6, 2) DEFAULT 0.00,

    clfit_code VARCHAR,
    clfit_price NUMERIC(6, 2) DEFAULT 0.00,
    clfit_paid NUMERIC(6, 2) DEFAULT 0.00,
    clfit_paid_patient NUMERIC(6, 2) DEFAULT 0.00,
    clfit_paid_insurance_primary NUMERIC(6, 2) DEFAULT 0.00,
    clfit_paid_insurance_secondary NUMERIC(6, 2) DEFAULT 0.00,

    imaging_code VARCHAR,
    imaging_price NUMERIC(6, 2) DEFAULT 0.00,
    imaging_paid NUMERIC(6, 2) DEFAULT 0.00,
    imaging_paid_patient NUMERIC(6, 2) DEFAULT 0.00,
    imaging_paid_insurance_primary NUMERIC(6, 2) DEFAULT 0.00,
    imaging_paid_insurance_secondary NUMERIC(6, 2) DEFAULT 0.00,

    other_code_1 VARCHAR,
    other_price_1 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_1 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_patient_1 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_insurance_primary_1 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_insurance_secondary_1 NUMERIC(6, 2) DEFAULT 0.00,

    other_code_2 VARCHAR,
    other_price_2 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_2 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_patient_2 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_insurance_primary_2 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_insurance_secondary_2 NUMERIC(6, 2) DEFAULT 0.00,

    other_code_3 VARCHAR,
    other_price_3 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_3 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_patient_3 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_insurance_primary_3 NUMERIC(6, 2) DEFAULT 0.00,
    other_paid_insurance_secondary_3 NUMERIC(6, 2) DEFAULT 0.00
);


-- --------------------------------------------------------------------------------------------------------------------
-- Group together exam invoice items.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS ii_exams;
CREATE TABLE ii_exams AS TABLE ii_services WITH NO DATA;

INSERT INTO ii_exams
SELECT *
FROM ii_services
WHERE code = '92004'
    OR code = '92014'
    OR code = 'S0620'
    OR code = 'S0621';
        
ALTER TABLE ii_exams ADD COLUMN exam_id INTEGER;

INSERT INTO exams (patient_id, provider_id, exam_code, service_date, location)
SELECT DISTINCT patient_id, provider_id, code, service_date, location FROM ii_exams
ORDER BY patient_id;

UPDATE ii_exams ii
SET exam_id = exams.exam_id
FROM exams
WHERE ii.patient_id = exams.patient_id
    AND ii.provider_id = exams.provider_id
    AND ii.code = exams.exam_code
    AND ii.service_date = exams.service_date;

        
-- Attach refraction items.

DROP TABLE IF EXISTS ii_refractions;
CREATE TABLE ii_refractions AS TABLE ii_services WITH NO DATA;

INSERT INTO ii_refractions
SELECT *
FROM ii_services
WHERE code = '92015';
        
ALTER TABLE ii_refractions ADD COLUMN exam_id INTEGER;

UPDATE ii_refractions ii
SET exam_id = exams.exam_id
FROM exams
WHERE ii.patient_id = exams.patient_id
    AND ii.provider_id = exams.provider_id
    AND ii.service_date = exams.service_date;
        
SELECT COUNT(*) FROM ii_refractions
WHERE exam_id IS NULL; 

--              RESULT: 185   

-- A small amount of refractions do not match with an exam. These are probably stand-alone refractions.


-- Attach contact lens fits.

DROP TABLE IF EXISTS ii_clfits;
CREATE TABLE ii_clfits AS TABLE ii_services WITH NO DATA;

INSERT INTO ii_clfits
SELECT *
FROM ii_services
WHERE code = '92310'
    OR  code = '92311'
    OR  code = '92312'
    OR  code = '92313'
    OR  code = '92071'
    OR  code = '92072';
        
ALTER TABLE ii_clfits ADD COLUMN exam_id INTEGER;

UPDATE ii_clfits ii
SET exam_id = exams.exam_id
FROM exams
WHERE ii.patient_id = exams.patient_id
    AND ii.provider_id = exams.provider_id
    AND ii.service_date = exams.service_date;
        
SELECT COUNT(*) FROM ii_clfits
WHERE exam_id IS NULL; 

--              RESULT: 355   

-- A small amount of contact lens fits do not match with an exam. These are probably stand-alone fits.

        
-- Attach retinal imaging.

DROP TABLE IF EXISTS ii_imaging;
CREATE TABLE ii_imaging AS TABLE ii_services WITH NO DATA;

INSERT INTO ii_imaging
SELECT *
FROM ii_services
WHERE code = '92250';
        
ALTER TABLE ii_imaging ADD COLUMN exam_id INTEGER;

UPDATE ii_imaging ii
SET exam_id = exams.exam_id
FROM exams
WHERE ii.patient_id = exams.patient_id
    AND ii.provider_id = exams.provider_id
    AND ii.service_date = exams.service_date;
        
SELECT COUNT(*) FROM ii_imaging
WHERE exam_id IS NULL; 

--              RESULT: 230   

-- A small amount of retinal imaging do not match with an exam. These are probably stand-alone imagings.
        

-- Attach other services

DROP TABLE IF EXISTS ii_otherservices;
CREATE TABLE ii_otherservices AS TABLE ii_services;

DELETE FROM ii_otherservices
WHERE code = '92250'
    OR  code = '92310'
    OR  code = '92311'
    OR  code = '92312'
    OR  code = '92313'
    OR  code = '92071'
    OR  code = '92072'
    OR  code = '92015'
    OR  code = '92004'
    OR  code = '92014'
    OR  code = 'S0620'
    OR  code = 'S0621';
        
ALTER TABLE ii_otherservices ADD COLUMN exam_id INTEGER;

UPDATE ii_otherservices ii
SET exam_id = exams.exam_id
FROM exams
WHERE ii.patient_id = exams.patient_id
    AND ii.provider_id = exams.provider_id
    AND ii.service_date = exams.service_date;
        
SELECT COUNT(*) FROM ii_otherservices
WHERE exam_id IS NULL; 

--              RESULT:  5925

-- A much larger amount of "other services" took place outside of exams, but that is to be expected.


DROP TABLE IF EXISTS ii_services;
        

-- --------------------------------------------------------------------------------------------------------------------
-- Populate service codes for each exam interaction.
-- --------------------------------------------------------------------------------------------------------------------

UPDATE exams
SET refraction_code = ii.code
FROM ii_refractions ii
WHERE exams.exam_id = ii.exam_id;

UPDATE exams
SET clfit_code = ii.code
FROM ii_clfits ii
WHERE exams.exam_id = ii.exam_id;

UPDATE exams
SET imaging_code = ii.code
FROM ii_imaging ii
WHERE exams.exam_id = ii.exam_id;


UPDATE exams
SET other_code_1 = ii.code
FROM ii_otherservices ii
WHERE exams.exam_id = ii.exam_id;

UPDATE exams
SET other_code_2 = ii.code
FROM ii_otherservices ii
WHERE exams.exam_id = ii.exam_id
    AND other_code_1 != ii.code;
    
UPDATE exams
SET other_code_3 = ii.code
FROM ii_otherservices ii
WHERE exams.exam_id = ii.exam_id
    AND other_code_1 != ii.code
    AND other_code_2 != ii.code;


-- --------------------------------------------------------------------------------------------------------------------
-- Determine pricing
-- --------------------------------------------------------------------------------------------------------------------

UPDATE exams
SET exam_price = ii.unit_price
FROM ii_exams ii
WHERE exams.exam_id = ii.exam_id;

UPDATE exams
SET refraction_price = ii.unit_price
FROM ii_refractions ii
WHERE refraction_code IS NOT NULL
    AND exams.exam_id = ii.exam_id;

UPDATE exams
SET clfit_price = ii.unit_price
FROM ii_clfits ii
WHERE clfit_code IS NOT NULL
    AND exams.exam_id = ii.exam_id;

UPDATE exams
SET imaging_price = ii.unit_price
FROM ii_imaging ii
WHERE imaging_code IS NOT NULL
    AND exams.exam_id = ii.exam_id;

UPDATE exams
SET other_price_1 = ii.unit_price
FROM ii_otherservices ii
WHERE other_code_1 IS NOT NULL
    AND exams.exam_id = ii.exam_id
    AND exams.other_code_1 = ii.code;
    
UPDATE exams
SET other_price_2 = ii.unit_price
FROM ii_otherservices ii
WHERE other_code_2 IS NOT NULL
    AND exams.exam_id = ii.exam_id
    AND exams.other_code_2 = ii.code;
    
UPDATE exams
SET other_price_3 = ii.unit_price
FROM ii_otherservices ii
WHERE other_code_3 IS NOT NULL
    AND exams.exam_id = ii.exam_id
    AND exams.other_code_3 = ii.code;


UPDATE exams
SET total_price = exam_price 
                + refraction_price 
                + clfit_price 
                + imaging_price 
                + other_price_1 
                + other_price_2 
                + other_price_3;


-- --------------------------------------------------------------------------------------------------------------------
-- separate out paid invoice items by patient vs insurance
-- --------------------------------------------------------------------------------------------------------------------

-- Dividing these into separate tables vastly speeds up the SUM() operations later.

DROP TABLE IF EXISTS ii_exams_paid;
DROP TABLE IF EXISTS ii_refractions_paid;
DROP TABLE IF EXISTS ii_clfits_paid;
DROP TABLE IF EXISTS ii_imaging_paid;
DROP TABLE IF EXISTS ii_otherservices_paid;

CREATE TABLE ii_exams_paid AS TABLE ii_exams;
CREATE TABLE ii_refractions_paid AS TABLE ii_refractions;
CREATE TABLE ii_clfits_paid AS TABLE ii_clfits;
CREATE TABLE ii_imaging_paid AS TABLE ii_imaging;
CREATE TABLE ii_otherservices_paid AS TABLE ii_otherservices;

DELETE FROM ii_exams_paid WHERE paid = 0.00;
DELETE FROM ii_refractions_paid WHERE paid = 0.00;
DELETE FROM ii_clfits_paid WHERE paid = 0.00;
DELETE FROM ii_imaging_paid WHERE paid = 0.00;
DELETE FROM ii_otherservices_paid WHERE paid = 0.00;


--  Split paid invoice item tables between patient and insurance to speed up processing.

DROP TABLE IF EXISTS ii_exams_paid_patient;
DROP TABLE IF EXISTS ii_refractions_paid_patient;
DROP TABLE IF EXISTS ii_clfits_paid_patient;
DROP TABLE IF EXISTS ii_imaging_paid_patient;
DROP TABLE IF EXISTS ii_otherservices_paid_patient;

DROP TABLE IF EXISTS ii_exams_paid_insurance;
DROP TABLE IF EXISTS ii_refractions_paid_insurance;
DROP TABLE IF EXISTS ii_clfits_paid_insurance;
DROP TABLE IF EXISTS ii_imaging_paid_insurance;
DROP TABLE IF EXISTS ii_otherservices_paid_insurance;

CREATE TABLE ii_exams_paid_patient AS TABLE ii_exams_paid;
CREATE TABLE ii_refractions_paid_patient AS TABLE ii_refractions_paid;
CREATE TABLE ii_clfits_paid_patient AS TABLE ii_clfits_paid;
CREATE TABLE ii_imaging_paid_patient AS TABLE ii_imaging_paid;
CREATE TABLE ii_otherservices_paid_patient AS TABLE ii_otherservices_paid;

DELETE FROM ii_exams_paid_patient WHERE payor_type != 'Patient';
DELETE FROM ii_refractions_paid_patient WHERE payor_type != 'Patient';
DELETE FROM ii_clfits_paid_patient WHERE payor_type != 'Patient';
DELETE FROM ii_imaging_paid_patient WHERE payor_type != 'Patient';
DELETE FROM ii_otherservices_paid_patient WHERE payor_type != 'Patient';

ALTER TABLE ii_exams_paid RENAME TO ii_exams_paid_insurance;
ALTER TABLE ii_refractions_paid RENAME TO ii_refractions_paid_insurance;
ALTER TABLE ii_clfits_paid RENAME TO ii_clfits_paid_insurance;
ALTER TABLE ii_imaging_paid RENAME TO ii_imaging_paid_insurance;
ALTER TABLE ii_otherservices_paid RENAME TO ii_otherservices_paid_insurance;

DELETE FROM ii_exams_paid_insurance WHERE payor_type != 'Insurance';
DELETE FROM ii_refractions_paid_insurance WHERE payor_type != 'Insurance';
DELETE FROM ii_clfits_paid_insurance WHERE payor_type != 'Insurance';
DELETE FROM ii_imaging_paid_insurance WHERE payor_type != 'Insurance';
DELETE FROM ii_otherservices_paid_insurance WHERE payor_type != 'Insurance';



-- --------------------------------------------------------------------------------------------------------------------
-- Determine payors
-- --------------------------------------------------------------------------------------------------------------------

UPDATE exams
SET insurance_name_primary = ii.insurance_name
FROM ii_exams_paid_insurance ii
WHERE exams.exam_id = ii.exam_id;
    
UPDATE exams
SET insurance_name_secondary = ii.insurance_name
FROM ii_exams_paid_insurance ii
WHERE exams.exam_id = ii.exam_id
    AND exams.insurance_name_primary != ii.insurance_name;

-- Ensure that Medicare is always the primary payor when there are two insurances.

UPDATE exams
SET insurance_name_primary = insurance_name_secondary,
    insurance_name_secondary = insurance_name_primary
WHERE insurance_name_secondary = 'medicare';

--  Determine which exams are private pay

UPDATE exams
SET insurance_name_primary = 'private pay'
WHERE insurance_name_primary IS NULL;


-- --------------------------------------------------------------------------------------------------------------------
-- Determine paid amounts by payor
-- --------------------------------------------------------------------------------------------------------------------

--  private pay

UPDATE exams
SET exam_paid_patient = (SELECT SUM(ii.paid) 
                        FROM ii_exams_paid_patient ii
                        WHERE exams.exam_id = ii.exam_id);

UPDATE exams
SET refraction_paid_patient = (SELECT SUM(ii.paid) 
                        FROM ii_refractions_paid_patient ii
                        WHERE exams.exam_id = ii.exam_id);

UPDATE exams
SET clfit_paid_patient = (SELECT SUM(ii.paid) 
                        FROM ii_clfits_paid_patient ii
                        WHERE exams.exam_id = ii.exam_id);

UPDATE exams
SET imaging_paid_patient = (SELECT SUM(ii.paid) 
                        FROM ii_imaging_paid_patient ii
                        WHERE exams.exam_id = ii.exam_id);

UPDATE exams
SET other_paid_patient_1 = (SELECT SUM(ii.paid) 
                        FROM ii_otherservices_paid_patient ii
                        WHERE exams.exam_id = ii.exam_id
                            AND exams.other_code_1 = ii.code);

UPDATE exams
SET other_paid_patient_2 = (SELECT SUM(ii.paid) 
                        FROM ii_otherservices_paid_patient ii
                        WHERE exams.exam_id = ii.exam_id
                            AND exams.other_code_2 = ii.code);

UPDATE exams
SET other_paid_patient_3 = (SELECT SUM(ii.paid) 
                        FROM ii_otherservices_paid_patient ii
                        WHERE exams.exam_id = ii.exam_id
                            AND exams.other_code_2 = ii.code);

UPDATE exams SET exam_paid_patient = 0.00 WHERE exam_paid_patient IS NULL;
UPDATE exams SET refraction_paid_patient = 0.00 WHERE refraction_paid_patient IS NULL;
UPDATE exams SET clfit_paid_patient = 0.00 WHERE clfit_paid_patient IS NULL;
UPDATE exams SET imaging_paid_patient = 0.00 WHERE imaging_paid_patient IS NULL;
UPDATE exams SET other_paid_patient_1 = 0.00 WHERE other_paid_patient_1 IS NULL;
UPDATE exams SET other_paid_patient_2 = 0.00 WHERE other_paid_patient_2 IS NULL;
UPDATE exams SET other_paid_patient_3 = 0.00 WHERE other_paid_patient_3 IS NULL;

UPDATE exams
SET patient_paid = exam_paid_patient 
                    + refraction_paid_patient
                    + clfit_paid_patient
                    + imaging_paid_patient
                    + other_paid_patient_1
                    + other_paid_patient_2
                    + other_paid_patient_3;


--  Primary Insurance

UPDATE exams
SET exam_paid_insurance_primary = (SELECT SUM(ii.paid) 
                                    FROM ii_exams_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.insurance_name_primary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay';


UPDATE exams
SET refraction_paid_insurance_primary = (SELECT SUM(ii.paid) 
                                        FROM ii_refractions_paid_insurance ii
                                        WHERE exams.exam_id = ii.exam_id
                                            AND exams.insurance_name_primary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay';

UPDATE exams
SET clfit_paid_insurance_primary = (SELECT SUM(ii.paid) 
                                    FROM ii_clfits_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.insurance_name_primary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay';

UPDATE exams
SET imaging_paid_insurance_primary = (SELECT SUM(ii.paid) 
                                    FROM ii_imaging_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.insurance_name_primary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay';

UPDATE exams
SET other_paid_insurance_primary_1 = (SELECT SUM(ii.paid) 
                                    FROM ii_otherservices_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.other_code_1 = ii.code
                                        AND exams.insurance_name_primary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay';

UPDATE exams
SET other_paid_insurance_primary_2 = (SELECT SUM(ii.paid) 
                                    FROM ii_otherservices_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.other_code_2 = ii.code
                                        AND exams.insurance_name_primary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay';

UPDATE exams
SET other_paid_insurance_primary_3 = (SELECT SUM(ii.paid) 
                                    FROM ii_otherservices_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.other_code_3 = ii.code
                                        AND exams.insurance_name_primary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay';


UPDATE exams SET exam_paid_insurance_primary = 0.00 WHERE exam_paid_insurance_primary IS NULL;
UPDATE exams SET refraction_paid_insurance_primary = 0.00 WHERE refraction_paid_insurance_primary IS NULL;
UPDATE exams SET clfit_paid_insurance_primary = 0.00 WHERE clfit_paid_insurance_primary IS NULL;
UPDATE exams SET imaging_paid_insurance_primary = 0.00 WHERE imaging_paid_insurance_primary IS NULL;
UPDATE exams SET other_paid_insurance_primary_1 = 0.00 WHERE other_paid_insurance_primary_1 IS NULL;
UPDATE exams SET other_paid_insurance_primary_2 = 0.00 WHERE other_paid_insurance_primary_2 IS NULL;
UPDATE exams SET other_paid_insurance_primary_3 = 0.00 WHERE other_paid_insurance_primary_3 IS NULL;

UPDATE exams
SET insurance_paid_primary = exam_paid_insurance_primary 
                    + refraction_paid_insurance_primary
                    + clfit_paid_insurance_primary
                    + imaging_paid_insurance_primary
                    + other_paid_insurance_primary_1
                    + other_paid_insurance_primary_2
                    + other_paid_insurance_primary_3;


--  Secondary Insurance

UPDATE exams
SET exam_paid_insurance_secondary = (SELECT SUM(ii.paid) 
                                    FROM ii_exams_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.insurance_name_secondary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay'
    AND exams.insurance_name_secondary IS NOT NULL;


UPDATE exams
SET refraction_paid_insurance_secondary = (SELECT SUM(ii.paid) 
                                        FROM ii_refractions_paid_insurance ii
                                        WHERE exams.exam_id = ii.exam_id
                                            AND exams.insurance_name_secondary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay'
    AND exams.insurance_name_secondary IS NOT NULL;

UPDATE exams
SET clfit_paid_insurance_secondary = (SELECT SUM(ii.paid) 
                                    FROM ii_clfits_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.insurance_name_secondary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay'
    AND exams.insurance_name_secondary IS NOT NULL;

UPDATE exams
SET imaging_paid_insurance_secondary = (SELECT SUM(ii.paid) 
                                    FROM ii_imaging_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.insurance_name_secondary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay'
    AND exams.insurance_name_secondary IS NOT NULL;

UPDATE exams
SET other_paid_insurance_secondary_1 = (SELECT SUM(ii.paid) 
                                    FROM ii_otherservices_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.other_code_1 = ii.code
                                        AND exams.insurance_name_secondary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay'
    AND exams.insurance_name_secondary IS NOT NULL;

UPDATE exams
SET other_paid_insurance_secondary_2 = (SELECT SUM(ii.paid) 
                                    FROM ii_otherservices_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.other_code_2 = ii.code
                                        AND exams.insurance_name_secondary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay'
    AND exams.insurance_name_secondary IS NOT NULL;

UPDATE exams
SET other_paid_insurance_secondary_3 = (SELECT SUM(ii.paid) 
                                    FROM ii_otherservices_paid_insurance ii
                                    WHERE exams.exam_id = ii.exam_id
                                        AND exams.other_code_3 = ii.code
                                        AND exams.insurance_name_secondary = ii.insurance_name)
WHERE exams.insurance_name_primary != 'private pay'
    AND exams.insurance_name_secondary IS NOT NULL;


UPDATE exams SET exam_paid_insurance_secondary = 0.00 WHERE exam_paid_insurance_secondary IS NULL;
UPDATE exams SET refraction_paid_insurance_secondary = 0.00 WHERE refraction_paid_insurance_secondary IS NULL;
UPDATE exams SET clfit_paid_insurance_secondary = 0.00 WHERE clfit_paid_insurance_secondary IS NULL;
UPDATE exams SET imaging_paid_insurance_secondary = 0.00 WHERE imaging_paid_insurance_secondary IS NULL;
UPDATE exams SET other_paid_insurance_secondary_1 = 0.00 WHERE other_paid_insurance_secondary_1 IS NULL;
UPDATE exams SET other_paid_insurance_secondary_2 = 0.00 WHERE other_paid_insurance_secondary_2 IS NULL;
UPDATE exams SET other_paid_insurance_secondary_3 = 0.00 WHERE other_paid_insurance_secondary_3 IS NULL;

UPDATE exams
SET insurance_paid_secondary = exam_paid_insurance_secondary 
                    + refraction_paid_insurance_secondary
                    + clfit_paid_insurance_secondary
                    + imaging_paid_insurance_secondary
                    + other_paid_insurance_secondary_1
                    + other_paid_insurance_secondary_2
                    + other_paid_insurance_secondary_3;


-- Total each item accross patient & insurance.

UPDATE exams
SET exam_paid = exam_paid_patient + exam_paid_insurance_primary + exam_paid_insurance_secondary,
    refraction_paid = refraction_paid_patient + refraction_paid_insurance_secondary,
    clfit_paid = clfit_paid_patient + clfit_paid_insurance_primary + clfit_paid_insurance_secondary,
    imaging_paid = imaging_paid_patient + imaging_paid_insurance_primary + imaging_paid_insurance_secondary,
    other_paid_1 = other_paid_patient_1 + other_paid_insurance_primary_1 + other_paid_insurance_secondary_1,
    other_paid_2 = other_paid_patient_2 + other_paid_insurance_primary_2 + other_paid_insurance_secondary_2,
    other_paid_3 = other_paid_patient_3 + other_paid_insurance_primary_3 + other_paid_insurance_secondary_3;

UPDATE exams
SET total_paid = patient_paid + insurance_paid_primary + insurance_paid_secondary;


-- --------------------------------------------------------------------------------------------------------------------
-- Clean Up pricing for services not rendered
-- --------------------------------------------------------------------------------------------------------------------

--  This should improve performance in Power BI.
--  We only do this at the end so that the previous totals are calculated correctly.

UPDATE exams
SET insurance_paid_primary = NULL,
    exam_paid_insurance_primary = NULL,
    refraction_paid_insurance_primary = NULL,
    clfit_paid_insurance_primary = NULL,
    imaging_paid_insurance_primary = NULL,
    other_paid_insurance_primary_1 = NULL,
    other_paid_insurance_primary_2 = NULL,
    other_paid_insurance_primary_3 = NULL
WHERE insurance_name_primary IS NULL;

UPDATE exams
SET insurance_paid_secondary = NULL,
    exam_paid_insurance_secondary = NULL,
    refraction_paid_insurance_secondary = NULL,
    clfit_paid_insurance_secondary = NULL,
    imaging_paid_insurance_secondary = NULL,
    other_paid_insurance_secondary_1 = NULL,
    other_paid_insurance_secondary_2 = NULL,
    other_paid_insurance_secondary_3 = NULL
WHERE insurance_name_secondary IS NULL;

UPDATE exams
SET refraction_price = NULL,
    refraction_paid = NULL,
    refraction_paid_patient = NULL,
    refraction_paid_insurance_primary = NULL,
    refraction_paid_insurance_secondary = NULL
WHERE refraction_code IS NULL;

UPDATE exams
SET clfit_price = NULL,
    clfit_paid = NULL,
    clfit_paid_patient = NULL,
    clfit_paid_insurance_primary = NULL,
    clfit_paid_insurance_secondary = NULL
WHERE clfit_code IS NULL;

UPDATE exams
SET imaging_price = NULL,
    imaging_paid = NULL,
    imaging_paid_patient = NULL,
    imaging_paid_insurance_primary = NULL,
    imaging_paid_insurance_secondary = NULL
WHERE imaging_code IS NULL;

UPDATE exams
SET other_price_1 = NULL,
    other_paid_1 = NULL,
    other_paid_patient_1 = NULL,
    other_paid_insurance_primary_1 = NULL,
    other_paid_insurance_secondary_1 = NULL
WHERE other_code_1 IS NULL;

UPDATE exams
SET other_price_2 = NULL,
    other_paid_2 = NULL,
    other_paid_patient_2 = NULL,
    other_paid_insurance_primary_2 = NULL,
    other_paid_insurance_secondary_2 = NULL
WHERE other_code_2 IS NULL;

UPDATE exams
SET other_price_3 = NULL,
    other_paid_3 = NULL,
    other_paid_patient_3 = NULL,
    other_paid_insurance_primary_3 = NULL,
    other_paid_insurance_secondary_3 = NULL
WHERE other_code_3 IS NULL;


-- --------------------------------------------------------------------------------------------------------------------
-- Determine conversion (purchase) rates for frames, lenses, and contaFcts
-- --------------------------------------------------------------------------------------------------------------------

--  Calculate how many days it takes for each patient to purchase each type of vision materials after their exam.

ALTER TABLE exams ADD COLUMN frames_conversion_diff INTEGER;
ALTER TABLE exams ADD COLUMN lens_conversion_diff INTEGER;
ALTER TABLE exams ADD COLUMN contacts_conversion_diff INTEGER;


UPDATE exams
SET frames_conversion_diff = (SELECT (frame_orders.post_date - exams.service_date) FROM frame_orders
							WHERE exams.patient_id = frame_orders.patient_id
								AND (frame_orders.post_date - exams.service_date) < 365
								AND (frame_orders.post_date - exams.service_date) >= 0
							ORDER BY (frame_orders.post_date - exams.service_date)
							LIMIT 1);

UPDATE exams
SET lens_conversion_diff = (SELECT (lens_orders.service_date - exams.service_date) FROM lens_orders
							WHERE exams.patient_id = lens_orders.patient_id
								AND (lens_orders.service_date - exams.service_date) < 365
								AND (lens_orders.service_date - exams.service_date) >= 0
							ORDER BY (lens_orders.service_date - exams.service_date)
							LIMIT 1);
						
UPDATE exams
SET contacts_conversion_diff = (SELECT (contacts_orders.date_beginning - exams.service_date) FROM contacts_orders
								WHERE exams.patient_id = contacts_orders.patient_id
									AND (contacts_orders.date_beginning - exams.service_date) < 365
									AND (contacts_orders.date_beginning - exams.service_date) >= 0
								ORDER BY (contacts_orders.date_beginning - exams.service_date)
								LIMIT 1);

-- Show results

DROP TABLE IF EXISTS conversion_diff_results;
CREATE TABLE conversion_diff_results (
	type VARCHAR,
	purchase_count INTEGER,
	nonpurchase_count INTEGER
);

INSERT INTO conversion_diff_results
VALUES('frames',
		(SELECT COUNT(*) FROM exams WHERE frames_conversion_diff IS NOT NULL),
		(SELECT COUNT(*) FROM exams WHERE frames_conversion_diff IS NULL)),
		
		('lenses',
		(SELECT COUNT(*) FROM exams WHERE lens_conversion_diff IS NOT NULL),
		(SELECT COUNT(*) FROM exams WHERE lens_conversion_diff IS NULL)),
		
		('contacts',
		(SELECT COUNT(*) FROM exams WHERE contacts_conversion_diff IS NOT NULL),
		(SELECT COUNT(*) FROM exams WHERE contacts_conversion_diff IS NULL));

SELECT * FROM conversion_diff_results;
DROP TABLE IF EXISTS conversion_diff_results;


-- --------------------------------------------------------------------------------------------------------------------
-- Clean Up
-- --------------------------------------------------------------------------------------------------------------------

--      DO NOT get rid of the services table because new batches need to be merged into it.

-- Get rid of temporary tables used only in this file.

DROP TABLE IF EXISTS ii_exams_paid_patient;
DROP TABLE IF EXISTS ii_refractions_paid_patient;
DROP TABLE IF EXISTS ii_clfits_paid_patient;
DROP TABLE IF EXISTS ii_imaging_paid_patient;
DROP TABLE IF EXISTS ii_otherservices_paid_patient;

DROP TABLE IF EXISTS ii_exams_paid_insurance;
DROP TABLE IF EXISTS ii_refractions_paid_insurance;
DROP TABLE IF EXISTS ii_clfits_paid_insurance;
DROP TABLE IF EXISTS ii_imaging_paid_insurance;
DROP TABLE IF EXISTS ii_otherservices_paid_insurance;

-- Remove all the invoice item columns that are already included in corresponding invoices

ALTER TABLE ii_clfits DROP COLUMN insurance_name;
ALTER TABLE ii_clfits DROP COLUMN location;
ALTER TABLE ii_clfits DROP COLUMN patient_id;
ALTER TABLE ii_clfits DROP COLUMN payor_type;
ALTER TABLE ii_clfits DROP COLUMN provider_id;
ALTER TABLE ii_clfits DROP COLUMN service_date;

ALTER TABLE ii_exams DROP COLUMN insurance_name;
ALTER TABLE ii_exams DROP COLUMN location;
ALTER TABLE ii_exams DROP COLUMN patient_id;
ALTER TABLE ii_exams DROP COLUMN payor_type;
ALTER TABLE ii_exams DROP COLUMN provider_id;
ALTER TABLE ii_exams DROP COLUMN service_date;

ALTER TABLE ii_imaging DROP COLUMN insurance_name;
ALTER TABLE ii_imaging DROP COLUMN location;
ALTER TABLE ii_imaging DROP COLUMN patient_id;
ALTER TABLE ii_imaging DROP COLUMN payor_type;
ALTER TABLE ii_imaging DROP COLUMN provider_id;
ALTER TABLE ii_imaging DROP COLUMN service_date;

ALTER TABLE ii_otherservices DROP COLUMN insurance_name;
ALTER TABLE ii_otherservices DROP COLUMN location;
ALTER TABLE ii_otherservices DROP COLUMN patient_id;
ALTER TABLE ii_otherservices DROP COLUMN payor_type;
ALTER TABLE ii_otherservices DROP COLUMN provider_id;
ALTER TABLE ii_otherservices DROP COLUMN service_date;

ALTER TABLE ii_refractions DROP COLUMN insurance_name;
ALTER TABLE ii_refractions DROP COLUMN location;
ALTER TABLE ii_refractions DROP COLUMN patient_id;
ALTER TABLE ii_refractions DROP COLUMN payor_type;
ALTER TABLE ii_refractions DROP COLUMN provider_id;
ALTER TABLE ii_refractions DROP COLUMN service_date;


-- --------------------------------------------------------------------------------------------------------------------
--  Create save point before moving on to the next step.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save5_contacts_inventory;
DROP TABLE IF EXISTS save5_contacts_orders;
DROP TABLE IF EXISTS save5_frame_inventory;
DROP TABLE IF EXISTS save5_frame_orders;
DROP TABLE IF EXISTS save5_weekly_inventory;

DROP TABLE IF EXISTS save5_employees;
DROP TABLE IF EXISTS save5_patients;
DROP TABLE IF EXISTS save5_providers;

DROP TABLE IF EXISTS save5_ii_adhoc;
DROP TABLE IF EXISTS save5_ii_clfits;
DROP TABLE IF EXISTS save5_ii_contacts;
DROP TABLE IF EXISTS save5_ii_exams;
DROP TABLE IF EXISTS save5_ii_frames;
DROP TABLE IF EXISTS save5_ii_imaging;
DROP TABLE IF EXISTS save5_ii_lenses;
DROP TABLE IF EXISTS save5_ii_other;
DROP TABLE IF EXISTS save5_ii_otherproducts;
DROP TABLE IF EXISTS save5_ii_otherservices;
DROP TABLE IF EXISTS save5_ii_refractions;
DROP TABLE IF EXISTS save5_invoices;


CREATE TABLE save5_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save5_contacts_orders AS TABLE contacts_orders;
CREATE TABLE save5_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save5_frame_orders AS TABLE frame_orders;
CREATE TABLE save5_weekly_inventory AS TABLE weekly_inventory;

CREATE TABLE save5_employees AS TABLE employees;
CREATE TABLE save5_patients AS TABLE patients;
CREATE TABLE save5_providers AS TABLE providers;

CREATE TABLE save5_ii_adhoc AS TABLE ii_adhoc;
CREATE TABLE save5_ii_clfits AS TABLE ii_clfits;
CREATE TABLE save5_ii_contacts AS TABLE ii_contacts;
CREATE TABLE save5_ii_exams AS TABLE ii_exams;
CREATE TABLE save5_ii_frames AS TABLE ii_frames;
CREATE TABLE save5_ii_imaging AS TABLE ii_imaging;
CREATE TABLE save5_ii_lenses AS TABLE ii_lenses;
CREATE TABLE save5_ii_other AS TABLE ii_other;
CREATE TABLE save5_ii_otherproducts AS TABLE ii_otherproducts;
CREATE TABLE save5_ii_otherservices AS TABLE ii_otherservices;
CREATE TABLE save5_ii_refractions AS TABLE ii_refractions;
CREATE TABLE save5_invoices AS TABLE invoices;
