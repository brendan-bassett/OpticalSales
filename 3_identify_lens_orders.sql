
/*
-----------------------------------------------------------------------------------------------------------------------
        3. IDENTIFY LENS ORDERS
            
       Group the invoice items that represent individual lens orders. 
-----------------------------------------------------------------------------------------------------------------------
*/


-- --------------------------------------------------------------------------------------------------------------------
--  LOAD from save point.
-- --------------------------------------------------------------------------------------------------------------------


DROP TABLE IF EXISTS contacts_inventory;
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


CREATE TABLE contacts_inventory AS TABLE save2_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save2_frame_inventory;
CREATE TABLE frame_orders AS TABLE save2_frame_orders;
CREATE TABLE weekly_inventory AS TABLE save2_weekly_inventory;

CREATE TABLE employees AS TABLE save2_employees;
CREATE TABLE patients AS TABLE save2_patients;
CREATE TABLE providers AS TABLE save2_providers;

CREATE TABLE ii_adhoc AS TABLE save2_ii_adhoc;
CREATE TABLE ii_contacts AS TABLE save2_ii_contacts;
CREATE TABLE ii_frames AS TABLE save2_ii_frames;
CREATE TABLE ii_lenses AS TABLE save2_ii_lenses;
CREATE TABLE ii_other AS TABLE save2_ii_other;
CREATE TABLE ii_otherproducts AS TABLE save2_ii_otherproducts;
CREATE TABLE ii_services AS TABLE save2_ii_services;
CREATE TABLE invoices AS TABLE save2_invoices;


-- Restart primary keys on all tables. These dont automatically copy over from "AS TABLE"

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
-- Group the contacts invoice items
-- --------------------------------------------------------------------------------------------------------------------

-- This is only a preliminary table of base lens items used for calculating conversion rates.

DROP TABLE IF EXISTS lens_orders;
CREATE TABLE lens_orders (
    ii_id INTEGER PRIMARY KEY,
    service_date DATE,
    patient_id INTEGER
);

INSERT INTO lens_orders
SELECT ii_id, invoices.service_date, invoices.patient_id
FROM ii_lenses
JOIN invoices
    ON ii_lenses.invoice_id = invoices.invoice_id
WHERE code LIKE 'V21%'
    OR code LIKE 'V22%'
    OR code LIKE 'V23%';


-- --------------------------------------------------------------------------------------------------------------------
--  Create save point before moving on to the next step.
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS save3_contacts_inventory;
DROP TABLE IF EXISTS save3_contacts_orders;
DROP TABLE IF EXISTS save3_frame_inventory;
DROP TABLE IF EXISTS save3_frame_orders;
DROP TABLE IF EXISTS save3_weekly_inventory;

DROP TABLE IF EXISTS save3_employees;
DROP TABLE IF EXISTS save3_patients;
DROP TABLE IF EXISTS save3_providers;

DROP TABLE IF EXISTS save3_ii_adhoc;
DROP TABLE IF EXISTS save3_ii_contacts;
DROP TABLE IF EXISTS save3_ii_frames;
DROP TABLE IF EXISTS save3_ii_lenses;
DROP TABLE IF EXISTS save3_ii_other;
DROP TABLE IF EXISTS save3_ii_otherproducts;
DROP TABLE IF EXISTS save3_ii_services;
DROP TABLE IF EXISTS save3_invoices;

CREATE TABLE save3_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save3_contacts_orders AS TABLE contacts_orders;
CREATE TABLE save3_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save3_frame_orders AS TABLE frame_orders;
CREATE TABLE save3_weekly_inventory AS TABLE weekly_inventory;

CREATE TABLE save3_employees AS TABLE employees;
CREATE TABLE save3_patients AS TABLE patients;
CREATE TABLE save3_providers AS TABLE providers;

CREATE TABLE save3_ii_adhoc AS TABLE ii_adhoc;
CREATE TABLE save3_ii_contacts AS TABLE ii_contacts;
CREATE TABLE save3_ii_frames AS TABLE ii_frames;
CREATE TABLE save3_ii_lenses AS TABLE ii_lenses;
CREATE TABLE save3_ii_other AS TABLE ii_other;
CREATE TABLE save3_ii_otherproducts AS TABLE ii_otherproducts;
CREATE TABLE save3_ii_services AS TABLE ii_services;
CREATE TABLE save3_invoices AS TABLE invoices;
