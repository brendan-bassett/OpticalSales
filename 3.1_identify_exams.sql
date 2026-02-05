
/*
-----------------------------------------------------------------------------------------------------------------------
        3.1 IDENTIFY EXAMS
            
       Group the invoice items that represent individual exams, along with their commonly associated services.
-----------------------------------------------------------------------------------------------------------------------
*/

DROP TABLE IF EXISTS exams;
CREATE TABLE exams (
        exam_id SERIAL PRIMARY KEY,
        service_date DATE,
        patient_id BIGINT,
        provider_id INTEGER,
        exam_code VARCHAR,
        exam_price NUMERIC(6, 2),
        exam_paid NUMERIC(6, 2),
        exam_item_id_1 INTEGER,
        exam_item_id_2 INTEGER,
        exam_item_id_3 INTEGER,
        exam_item_id_4 INTEGER,
        exam_item_id_5 INTEGER,
        exam_item_id_6 INTEGER,
        refraction_price NUMERIC(6, 2),
        refraction_paid NUMERIC(6, 2),
        refraction_item_id_1 INTEGER,
        refraction_item_id_2 INTEGER,
        refraction_item_id_3 INTEGER,
        refraction_item_id_4 INTEGER,
        refraction_item_id_5 INTEGER,
        refraction_item_id_6 INTEGER,
        clfit_code VARCHAR,
        clfit_price NUMERIC(6, 2),
        clfit_paid NUMERIC(6, 2),
        clfit_item_id_1 INTEGER,
        clfit_item_id_2 INTEGER,
        clfit_item_id_3 INTEGER,
        clfit_item_id_4 INTEGER,
        clfit_item_id_5 INTEGER,
        clfit_item_id_6 INTEGER,
        imaging_price NUMERIC(6, 2),
        imaging_paid NUMERIC(6, 2),
        imaging_item_id_1 INTEGER,
        imaging_item_id_2 INTEGER,
        imaging_item_id_3 INTEGER,
        imaging_item_id_4 INTEGER,
        imaging_item_id_5 INTEGER,
        imaging_item_id_6 INTEGER
);


-- --------------------------------------------------------------------------------------------------------------------
-- Group together exam invoice items.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS invoiceitems_exams;
CREATE TABLE invoiceitems_exams (
        code VARCHAR,
        service_date DATE,
        patient_id BIGINT,
        invoiceitem_id INTEGER,
        provider_id INTEGER
);

INSERT INTO invoiceitems_exams
SELECT code, service_date, patient_id, invoiceitem_id, provider_id
FROM invoiceitems_services
WHERE code = '92004'
        OR code = '92014'
        OR code = 'S0620'
        OR code = 'S0621';

INSERT INTO exams (patient_id, provider_id, exam_code, service_date)
SELECT DISTINCT patient_id, provider_id, code, service_date FROM invoiceitems_exams
ORDER BY patient_id;

ALTER TABLE invoiceitems_exams ADD COLUMN exam_id INTEGER;

UPDATE invoiceitems_exams iie
SET exam_id = exams.exam_id
FROM exams
WHERE iie.patient_id = exams.patient_id
        AND iie.provider_id = exams.provider_id
        AND iie.code = exams.exam_code
        AND iie.service_date = exams.service_date;


UPDATE exams
SET exam_item_id_1 = iie.invoiceitem_id
FROM invoiceitems_exams iie
WHERE exams.exam_id = iie.exam_id
        AND exam_item_id_1 IS NULL;
        
UPDATE exams
SET exam_item_id_2 = iie.invoiceitem_id
FROM invoiceitems_exams iie
WHERE exams.exam_id = iie.exam_id
        AND exam_item_id_1 != iie.invoiceitem_id
        AND exam_item_id_2 IS NULL;
        
UPDATE exams
SET exam_item_id_3 = iie.invoiceitem_id
FROM invoiceitems_exams iie
WHERE exams.exam_id = iie.exam_id
        AND exam_item_id_1 != iie.invoiceitem_id
        AND exam_item_id_2 != iie.invoiceitem_id
        AND exam_item_id_3 IS NULL;
        
UPDATE exams
SET exam_item_id_4 = iie.invoiceitem_id
FROM invoiceitems_exams iie
WHERE exams.exam_id = iie.exam_id
        AND exam_item_id_1 != iie.invoiceitem_id
        AND exam_item_id_2 != iie.invoiceitem_id
        AND exam_item_id_3 != iie.invoiceitem_id
        AND exam_item_id_4 IS NULL;
        
UPDATE exams
SET exam_item_id_5 = iie.invoiceitem_id
FROM invoiceitems_exams iie
WHERE exams.exam_id = iie.exam_id
        AND exam_item_id_1 != iie.invoiceitem_id
        AND exam_item_id_2 != iie.invoiceitem_id
        AND exam_item_id_3 != iie.invoiceitem_id
        AND exam_item_id_4 != iie.invoiceitem_id
        AND exam_item_id_5 IS NULL;
        
UPDATE exams
SET exam_item_id_6 = iie.invoiceitem_id
FROM invoiceitems_exams iie
WHERE exams.exam_id = iie.exam_id
        AND exam_item_id_1 != iie.invoiceitem_id
        AND exam_item_id_2 != iie.invoiceitem_id
        AND exam_item_id_3 != iie.invoiceitem_id
        AND exam_item_id_4 != iie.invoiceitem_id
        AND exam_item_id_5 != iie.invoiceitem_id
        AND exam_item_id_6 IS NULL;
        
DROP TABLE IF EXISTS invoiceitems_exams;

        
-- Attach refraction items.

DROP TABLE IF EXISTS invoiceitems_refractions;
CREATE TABLE invoiceitems_refractions (
        code VARCHAR,
        service_date DATE,
        patient_id BIGINT,
        invoiceitem_id INTEGER,
        provider_id INTEGER
);

INSERT INTO invoiceitems_refractions
SELECT code, service_date, patient_id, invoiceitem_id, provider_id
FROM invoiceitems_services
WHERE code = '92015';

ALTER TABLE invoiceitems_refractions ADD COLUMN exam_id INTEGER;

UPDATE invoiceitems_refractions iir
SET exam_id = exams.exam_id
FROM exams
WHERE iir.patient_id = exams.patient_id
        AND iir.provider_id = exams.provider_id
        AND iir.service_date = exams.service_date;
        
SELECT COUNT(*) FROM invoiceitems_refractions
WHERE exam_id IS NULL; 

--              RESULT: 185   

-- A small amount of refractions do not match with an exam. These are probably stand-alone refractions.
        

UPDATE exams
SET refraction_item_id_1 = iir.invoiceitem_id
FROM invoiceitems_refractions iir
WHERE exams.exam_id = iir.exam_id
        AND refraction_item_id_1 IS NULL;
        
UPDATE exams
SET refraction_item_id_2 = iir.invoiceitem_id
FROM invoiceitems_refractions iir
WHERE exams.exam_id = iir.exam_id
        AND refraction_item_id_1 != iir.invoiceitem_id
        AND refraction_item_id_2 IS NULL;
        
UPDATE exams
SET refraction_item_id_3 = iir.invoiceitem_id
FROM invoiceitems_refractions iir
WHERE exams.exam_id = iir.exam_id
        AND refraction_item_id_1 != iir.invoiceitem_id
        AND refraction_item_id_2 != iir.invoiceitem_id
        AND refraction_item_id_3 IS NULL;
        
UPDATE exams
SET refraction_item_id_4 = iir.invoiceitem_id
FROM invoiceitems_refractions iir
WHERE exams.exam_id = iir.exam_id
        AND refraction_item_id_1 != iir.invoiceitem_id
        AND refraction_item_id_2 != iir.invoiceitem_id
        AND refraction_item_id_3 != iir.invoiceitem_id
        AND refraction_item_id_4 IS NULL;
        
UPDATE exams
SET refraction_item_id_5 = iir.invoiceitem_id
FROM invoiceitems_refractions iir
WHERE exams.exam_id = iir.exam_id
        AND refraction_item_id_1 != iir.invoiceitem_id
        AND refraction_item_id_2 != iir.invoiceitem_id
        AND refraction_item_id_3 != iir.invoiceitem_id
        AND refraction_item_id_4 != iir.invoiceitem_id
        AND refraction_item_id_5 IS NULL;
        
UPDATE exams
SET refraction_item_id_6 = iir.invoiceitem_id
FROM invoiceitems_refractions iir
WHERE exams.exam_id = iir.exam_id
        AND refraction_item_id_1 != iir.invoiceitem_id
        AND refraction_item_id_2 != iir.invoiceitem_id
        AND refraction_item_id_3 != iir.invoiceitem_id
        AND refraction_item_id_4 != iir.invoiceitem_id
        AND refraction_item_id_5 != iir.invoiceitem_id
        AND refraction_item_id_6 IS NULL;
        
DROP TABLE IF EXISTS invoiceitems_refractions;


-- Attach contact lens fits.

DROP TABLE IF EXISTS invoiceitems_clfits;
CREATE TABLE invoiceitems_clfits (
        code VARCHAR,
        service_date DATE,
        patient_id BIGINT,
        invoiceitem_id INTEGER,
        provider_id INTEGER
);

INSERT INTO invoiceitems_clfits
SELECT code, service_date, patient_id, invoiceitem_id, provider_id
FROM invoiceitems_services
WHERE code = '92310'
        OR  code = '92311'
        OR  code = '92312'
        OR  code = '92313'
        OR  code = '92071'
        OR  code = '92072';

ALTER TABLE invoiceitems_clfits ADD COLUMN exam_id INTEGER;

UPDATE invoiceitems_clfits ii
SET exam_id = exams.exam_id
FROM exams
WHERE ii.patient_id = exams.patient_id
        AND ii.provider_id = exams.provider_id
        AND ii.service_date = exams.service_date;
        
SELECT COUNT(*) FROM invoiceitems_clfits
WHERE exam_id IS NULL;

--              RESULT: 355   

-- A small amount of contact lens fits do not match with an exam. These are probably stand-alone fits.


UPDATE invoiceitems_clfits ii
SET exam_id = exams.exam_id
FROM exams
WHERE ii.exam_id IS NULL
        AND ii.patient_id = exams.patient_id
        AND ii.provider_id = exams.provider_id
        AND EXTRACT(YEAR FROM ii.service_date) = EXTRACT(YEAR FROM exams.service_date);


UPDATE exams
SET clfit_item_id_1 = ii.invoiceitem_id
FROM invoiceitems_clfits ii
WHERE exams.exam_id = ii.exam_id
        AND clfit_item_id_1 IS NULL;
        
UPDATE exams
SET clfit_item_id_2 = ii.invoiceitem_id
FROM invoiceitems_clfits ii
WHERE exams.exam_id = ii.exam_id
        AND clfit_item_id_1 != ii.invoiceitem_id
        AND clfit_item_id_2 IS NULL;
        
UPDATE exams
SET clfit_item_id_3 = ii.invoiceitem_id
FROM invoiceitems_clfits ii
WHERE exams.exam_id = ii.exam_id
        AND clfit_item_id_1 != ii.invoiceitem_id
        AND clfit_item_id_2 != ii.invoiceitem_id
        AND clfit_item_id_3 IS NULL;
        
UPDATE exams
SET clfit_item_id_4 = ii.invoiceitem_id
FROM invoiceitems_clfits ii
WHERE exams.exam_id = ii.exam_id
        AND clfit_item_id_1 != ii.invoiceitem_id
        AND clfit_item_id_2 != ii.invoiceitem_id
        AND clfit_item_id_3 != ii.invoiceitem_id
        AND clfit_item_id_4 IS NULL;
        
UPDATE exams
SET clfit_item_id_5 = ii.invoiceitem_id
FROM invoiceitems_clfits ii
WHERE exams.exam_id = ii.exam_id
        AND clfit_item_id_1 != ii.invoiceitem_id
        AND clfit_item_id_2 != ii.invoiceitem_id
        AND clfit_item_id_3 != ii.invoiceitem_id
        AND clfit_item_id_4 != ii.invoiceitem_id
        AND clfit_item_id_5 IS NULL;
        
UPDATE exams
SET clfit_item_id_6 = ii.invoiceitem_id
FROM invoiceitems_clfits ii
WHERE exams.exam_id = ii.exam_id
        AND clfit_item_id_1 != ii.invoiceitem_id
        AND clfit_item_id_2 != ii.invoiceitem_id
        AND clfit_item_id_3 != ii.invoiceitem_id
        AND clfit_item_id_4 != ii.invoiceitem_id
        AND clfit_item_id_5 != ii.invoiceitem_id
        AND clfit_item_id_6 IS NULL;
        
DROP TABLE IF EXISTS invoiceitems_clfits;

        
-- Attach retinal imaging.

DROP TABLE IF EXISTS invoiceitems_imaging;
CREATE TABLE invoiceitems_imaging (
        code VARCHAR,
        service_date DATE,
        patient_id BIGINT,
        invoiceitem_id INTEGER,
        provider_id INTEGER
);

INSERT INTO invoiceitems_imaging
SELECT code, service_date, patient_id, invoiceitem_id, provider_id
FROM invoiceitems_services
WHERE code = '92250';

ALTER TABLE invoiceitems_imaging ADD COLUMN exam_id INTEGER;

UPDATE invoiceitems_imaging ii
SET exam_id = exams.exam_id
FROM exams
WHERE ii.patient_id = exams.patient_id
        AND ii.provider_id = exams.provider_id
        AND ii.service_date = exams.service_date;
        
SELECT COUNT(*) FROM invoiceitems_imaging
WHERE exam_id IS NULL; 

--              RESULT: 230   

-- A small amount of retinal imaging do not match with an exam. These are probably stand-alone imagings.
        

UPDATE exams
SET imaging_item_id_1 = ii.invoiceitem_id
FROM invoiceitems_imaging ii
WHERE exams.exam_id = ii.exam_id
        AND imaging_item_id_1 IS NULL;
        
UPDATE exams
SET imaging_item_id_2 = ii.invoiceitem_id
FROM invoiceitems_imaging ii
WHERE exams.exam_id = ii.exam_id
        AND imaging_item_id_1 != ii.invoiceitem_id
        AND imaging_item_id_2 IS NULL;
        
UPDATE exams
SET imaging_item_id_3 = ii.invoiceitem_id
FROM invoiceitems_imaging ii
WHERE exams.exam_id = ii.exam_id
        AND imaging_item_id_1 != ii.invoiceitem_id
        AND imaging_item_id_2 != ii.invoiceitem_id
        AND imaging_item_id_3 IS NULL;
        
UPDATE exams
SET imaging_item_id_4 = ii.invoiceitem_id
FROM invoiceitems_imaging ii
WHERE exams.exam_id = ii.exam_id
        AND imaging_item_id_1 != ii.invoiceitem_id
        AND imaging_item_id_2 != ii.invoiceitem_id
        AND imaging_item_id_3 != ii.invoiceitem_id
        AND imaging_item_id_4 IS NULL;
        
UPDATE exams
SET imaging_item_id_5 = ii.invoiceitem_id
FROM invoiceitems_imaging ii
WHERE exams.exam_id = ii.exam_id
        AND imaging_item_id_1 != ii.invoiceitem_id
        AND imaging_item_id_2 != ii.invoiceitem_id
        AND imaging_item_id_3 != ii.invoiceitem_id
        AND imaging_item_id_4 != ii.invoiceitem_id
        AND imaging_item_id_5 IS NULL;
        
UPDATE exams
SET imaging_item_id_6 = ii.invoiceitem_id
FROM invoiceitems_imaging ii
WHERE exams.exam_id = ii.exam_id
        AND imaging_item_id_1 != ii.invoiceitem_id
        AND imaging_item_id_2 != ii.invoiceitem_id
        AND imaging_item_id_3 != ii.invoiceitem_id
        AND imaging_item_id_4 != ii.invoiceitem_id
        AND imaging_item_id_5 != ii.invoiceitem_id
        AND imaging_item_id_6 IS NULL;
        
DROP TABLE IF EXISTS invoiceitems_imaging;


-- --------------------------------------------------------------------------------------------------------------------
-- Populate totals for each exam interaction.
-- --------------------------------------------------------------------------------------------------------------------

-- Exams

UPDATE exams
SET exam_price = ii.unit_price
FROM invoiceitems_services ii
WHERE exams.exam_item_id_1 = ii.invoiceitem_id;

UPDATE exams
SET exam_paid = ii.paid
FROM invoiceitems_services ii
WHERE exams.exam_item_id_1 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET exam_paid = exam_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.exam_item_id_2 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET exam_paid = exam_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.exam_item_id_3 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET exam_paid = exam_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.exam_item_id_4 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET exam_paid = exam_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.exam_item_id_5 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET exam_paid = exam_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.exam_item_id_6 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;


-- Refractions

UPDATE exams
SET refraction_price = ii.unit_price
FROM invoiceitems_services ii
WHERE exams.refraction_item_id_1 = ii.invoiceitem_id;

UPDATE exams
SET refraction_paid = ii.paid
FROM invoiceitems_services ii
WHERE exams.refraction_item_id_1 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET refraction_paid = refraction_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.refraction_item_id_2 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET refraction_paid = refraction_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.refraction_item_id_3 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET refraction_paid = refraction_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.refraction_item_id_4 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET refraction_paid = refraction_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.refraction_item_id_5 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET refraction_paid = refraction_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.refraction_item_id_6 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;


-- CL FIT

UPDATE exams
SET clfit_price = ii.unit_price
FROM invoiceitems_services ii
WHERE exams.clfit_item_id_1 = ii.invoiceitem_id;

UPDATE exams
SET clfit_paid = ii.paid
FROM invoiceitems_services ii
WHERE exams.clfit_item_id_1 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET clfit_paid = clfit_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.clfit_item_id_2 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET clfit_paid = clfit_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.clfit_item_id_3 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET clfit_paid = clfit_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.clfit_item_id_4 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET clfit_paid = clfit_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.clfit_item_id_5 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET clfit_paid = clfit_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.clfit_item_id_6 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;


-- Imaging

UPDATE exams
SET imaging_price = ii.unit_price
FROM invoiceitems_services ii
WHERE exams.imaging_item_id_1 = ii.invoiceitem_id;

UPDATE exams
SET imaging_paid = ii.paid
FROM invoiceitems_services ii
WHERE exams.imaging_item_id_1 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET imaging_paid = imaging_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.imaging_item_id_2 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET imaging_paid = imaging_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.imaging_item_id_3 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET imaging_paid = imaging_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.imaging_item_id_4 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET imaging_paid = imaging_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.imaging_item_id_5 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;

UPDATE exams
SET imaging_paid = imaging_paid + ii.paid
FROM invoiceitems_services ii
WHERE exams.imaging_item_id_6 = ii.invoiceitem_id
        AND ii.paid IS NOT NULL;


-- --------------------------------------------------------------------------------------------------------------------
-- Identify the location
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE exams ADD COLUMN location VARCHAR;

UPDATE exams
SET location = iis.location
FROM invoiceitems_services iis
WHERE exams.exam_item_id_1 = iis.invoiceitem_id;


-- --------------------------------------------------------------------------------------------------------------------
-- Attach exam ID to each invoice item
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE invoiceitems_services ADD COLUMN IF NOT EXISTS exam_id INTEGER;

UPDATE invoiceitems_services
SET exam_id = exams.exam_id
FROM exams
WHERE invoiceitems_services.invoiceitem_id = exams.exam_item_id_1
        OR invoiceitems_services.invoiceitem_id = exams.exam_item_id_2
        OR invoiceitems_services.invoiceitem_id = exams.exam_item_id_3
        OR invoiceitems_services.invoiceitem_id = exams.exam_item_id_4
        OR invoiceitems_services.invoiceitem_id = exams.exam_item_id_5
        OR invoiceitems_services.invoiceitem_id = exams.exam_item_id_6;
        
UPDATE invoiceitems_services
SET exam_id = exams.exam_id
FROM exams
WHERE invoiceitems_services.invoiceitem_id = exams.refraction_item_id_1
        OR invoiceitems_services.invoiceitem_id = exams.refraction_item_id_2
        OR invoiceitems_services.invoiceitem_id = exams.refraction_item_id_3
        OR invoiceitems_services.invoiceitem_id = exams.refraction_item_id_4
        OR invoiceitems_services.invoiceitem_id = exams.refraction_item_id_5
        OR invoiceitems_services.invoiceitem_id = exams.refraction_item_id_6;
        
UPDATE invoiceitems_services
SET exam_id = exams.exam_id
FROM exams
WHERE invoiceitems_services.invoiceitem_id = exams.clfit_item_id_1
        OR invoiceitems_services.invoiceitem_id = exams.clfit_item_id_2
        OR invoiceitems_services.invoiceitem_id = exams.clfit_item_id_3
        OR invoiceitems_services.invoiceitem_id = exams.clfit_item_id_4
        OR invoiceitems_services.invoiceitem_id = exams.clfit_item_id_5
        OR invoiceitems_services.invoiceitem_id = exams.clfit_item_id_6;

UPDATE invoiceitems_services
SET exam_id = exams.exam_id
FROM exams
WHERE invoiceitems_services.invoiceitem_id = exams.imaging_item_id_1
        OR invoiceitems_services.invoiceitem_id = exams.imaging_item_id_2
        OR invoiceitems_services.invoiceitem_id = exams.imaging_item_id_3
        OR invoiceitems_services.invoiceitem_id = exams.imaging_item_id_4
        OR invoiceitems_services.invoiceitem_id = exams.imaging_item_id_5
        OR invoiceitems_services.invoiceitem_id = exams.imaging_item_id_6;


-- --------------------------------------------------------------------------------------------------------------------
-- Clean up unnecessary columns
-- --------------------------------------------------------------------------------------------------------------------

ALTER TABLE exams DROP COLUMN IF EXISTS exam_item_id_1;
ALTER TABLE exams DROP COLUMN IF EXISTS exam_item_id_2;
ALTER TABLE exams DROP COLUMN IF EXISTS exam_item_id_3;
ALTER TABLE exams DROP COLUMN IF EXISTS exam_item_id_4;
ALTER TABLE exams DROP COLUMN IF EXISTS exam_item_id_5;
ALTER TABLE exams DROP COLUMN IF EXISTS exam_item_id_6;

ALTER TABLE exams DROP COLUMN IF EXISTS refraction_item_id_1;
ALTER TABLE exams DROP COLUMN IF EXISTS refraction_item_id_2;
ALTER TABLE exams DROP COLUMN IF EXISTS refraction_item_id_3;
ALTER TABLE exams DROP COLUMN IF EXISTS refraction_item_id_4;
ALTER TABLE exams DROP COLUMN IF EXISTS refraction_item_id_5;
ALTER TABLE exams DROP COLUMN IF EXISTS refraction_item_id_6;

ALTER TABLE exams DROP COLUMN IF EXISTS clfit_item_id_1;
ALTER TABLE exams DROP COLUMN IF EXISTS clfit_item_id_2;
ALTER TABLE exams DROP COLUMN IF EXISTS clfit_item_id_3;
ALTER TABLE exams DROP COLUMN IF EXISTS clfit_item_id_4;
ALTER TABLE exams DROP COLUMN IF EXISTS clfit_item_id_5;
ALTER TABLE exams DROP COLUMN IF EXISTS clfit_item_id_6;

ALTER TABLE exams DROP COLUMN IF EXISTS imaging_item_id_1;
ALTER TABLE exams DROP COLUMN IF EXISTS imaging_item_id_2;
ALTER TABLE exams DROP COLUMN IF EXISTS imaging_item_id_3;
ALTER TABLE exams DROP COLUMN IF EXISTS imaging_item_id_4;
ALTER TABLE exams DROP COLUMN IF EXISTS imaging_item_id_5;
ALTER TABLE exams DROP COLUMN IF EXISTS imaging_item_id_6;