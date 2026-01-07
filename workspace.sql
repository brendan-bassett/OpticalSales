
/*
-----------------------------------------------------------------------------------------------------------------------
        ~ WORKSPACE ~
            
        A place to run shorter groups of queries.
-----------------------------------------------------------------------------------------------------------------------
*/



--      These conversion tables are created dynamically after loading the source data.

DROP TABLE IF EXISTS conversion_invoices;
CREATE TABLE conversion_invoices (

    invoice_id_og BIGINT UNIQUE,
    invoice_id_new BIGINT UNIQUE
);

CREATE SEQUENCE invoice_id_seq
START 29371047293
INCREMENT BY 11;

INSERT INTO conversion_invoices (invoice_id_og)
SELECT DISTINCT invoice_id FROM invoices;

UPDATE conversion_invoices
SET invoice_id_new = nexval('invoice_id_seq');

DROP SEQUENCE IF EXISTS invoice_id_seq;

		
DROP TABLE IF EXISTS conversion_patients;
CREATE TABLE conversion_patients (

    patient_id_og BIGINT UNIQUE,
    patient_id_new BIGINT UNIQUE
);
		
CREATE SEQUENCE patient_id_seq
START 2936204
INCREMENT BY 7;

INSERT INTO conversion_patients (patient_id_og)
SELECT DISTINCT patient_id FROM invoices;

UPDATE conversion_patients
SET patient_id_new = nexval('patient_id_seq');

DROP SEQUENCE IF EXISTS patient_id_seq;


DROP TABLE IF EXISTS conversion_inventory;
CREATE TABLE conversion_inventory (

    inventory_id_og INTEGER UNIQUE,
    inventory_id_new INTEGER UNIQUE
);
		
CREATE SEQUENCE inventory_id_seq
START 13741
INCREMENT BY 5;

INSERT INTO conversion_inventory (inventory_id_og)
SELECT DISTINCT inventory_id FROM inventory;

UPDATE conversion_inventory
SET inventory_id_new = nexval('inventory_id_seq');

DROP SEQUENCE IF EXISTS inventory_id_seq;
