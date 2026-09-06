
/*
-----------------------------------------------------------------------------------------------------------------------
        2.2 LINK FRAME ORDERS & FRAME SALES
            
        Associate an inventory item for every frame order (group of invoice items) by matching with a frame sale.
-----------------------------------------------------------------------------------------------------------------------
*/

-- --------------------------------------------------------------------------------------------------------------------
--  LOAD from save point.
-- --------------------------------------------------------------------------------------------------------------------


DROP TABLE IF EXISTS contacts_inventory;
DROP TABLE IF EXISTS frame_inventory;
DROP TABLE IF EXISTS frame_orders;
DROP TABLE IF EXISTS fo_ii_ids;
DROP TABLE IF EXISTS frame_sales;
DROP TABLE IF EXISTS weekly_inventory;

DROP TABLE IF EXISTS framebrandcategory;
DROP TABLE IF EXISTS framebrandcategory_key;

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


CREATE TABLE contacts_inventory AS TABLE save21_contacts_inventory;
CREATE TABLE frame_inventory AS TABLE save21_frame_inventory;
CREATE TABLE frame_orders AS TABLE save21_frame_orders;
CREATE TABLE fo_ii_ids AS TABLE save21_fo_ii_ids;
CREATE TABLE frame_sales AS TABLE save21_frame_sales;
CREATE TABLE weekly_inventory AS TABLE save21_weekly_inventory;

CREATE TABLE framebrandcategory AS TABLE save21_framebrandcategory;
CREATE TABLE framebrandcategory_key AS TABLE save21_framebrandcategory_key;


CREATE TABLE employees AS TABLE save21_employees;
CREATE TABLE patients AS TABLE save21_patients;
CREATE TABLE providers AS TABLE save21_providers;

CREATE TABLE ii_adhoc AS TABLE save21_ii_adhoc;
CREATE TABLE ii_contacts AS TABLE save21_ii_contacts;
CREATE TABLE ii_frames AS TABLE save21_ii_frames;
CREATE TABLE ii_lenses AS TABLE save21_ii_lenses;
CREATE TABLE ii_other AS TABLE save21_ii_other;
CREATE TABLE ii_otherproducts AS TABLE save21_ii_otherproducts;
CREATE TABLE ii_services AS TABLE save21_ii_services;
CREATE TABLE invoices AS TABLE save21_invoices;

-- Restart primary keys on all tables. These dont automatically copy over from "AS TABLE"

ALTER TABLE frame_orders ADD PRIMARY KEY (frameorder_id);
ALTER TABLE frame_sales ADD PRIMARY KEY (framesale_id);
ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
ALTER TABLE ii_contacts ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_frames ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_lenses ADD PRIMARY KEY (ii_id);
-- ALTER TABLE ii_other ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_otherproducts ADD PRIMARY KEY (ii_id);
ALTER TABLE ii_services ADD PRIMARY KEY (ii_id);
ALTER TABLE invoices ADD PRIMARY KEY (invoice_id);
ALTER TABLE weekly_inventory ADD PRIMARY KEY (weeklyinventory_id);


-- --------------------------------------------------------------------------------------------------------------------
-- Identify the frame inventory item for each frame order
-- --------------------------------------------------------------------------------------------------------------------

--      We do this by matching frame sales (frames sold from inventory) with frame orders (groups of invoice items). 

-- Create a separate table for groups of similar frame sales for the matching proces.


DROP TABLE IF EXISTS frame_sales_multi;
CREATE TABLE frame_sales_multi (
    start_date DATE,
    end_date DATE,
    location VARCHAR,
    brand VARCHAR,
    model VARCHAR,
    fs_count SMALLINT
);

INSERT INTO frame_sales_multi
SELECT start_date, end_date, frame_sales.location, brand, model, COUNT(*)
FROM frame_sales
JOIN frame_inventory
ON frame_sales.inventory_id = frame_inventory.inventory_id
GROUP BY start_date, end_date, frame_sales.location, brand, model;

SELECT fs_count, COUNT(fs_count)
FROM frame_sales_multi
GROUP BY fs_count ORDER BY fs_count;


-- Pair frame orders with matching frame sales. Frame sales with multiple frame order matches will be aribtrarily paired off.

--      We use a funcion so this matching process can be completed multiple times.

ALTER TABLE frame_orders ADD COLUMN framesale_id INTEGER;
ALTER TABLE frame_sales_multi ADD COLUMN framesale_id INTEGER;
ALTER TABLE frame_sales_multi ADD COLUMN frameorder_id INTEGER;
ALTER TABLE frame_sales ADD COLUMN matched BOOLEAN DEFAULT FALSE;


CREATE OR REPLACE FUNCTION pair_orders_sales (iterator SMALLINT)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        s TEXT;

    BEGIN

        WHILE iterator >= 0 LOOP

            UPDATE frame_sales_multi
            SET frameorder_id = NULL,
                framesale_id = NULL;

            UPDATE frame_sales_multi fsm
            SET framesale_id = fs.framesale_id
            FROM frame_sales fs
            JOIN frame_inventory fi
            ON fs.inventory_id = fi.inventory_id
            WHERE fs.matched IS FALSE
                AND fsm.start_date = fs.start_date
                AND fsm.end_date = fs.end_date
                AND fsm.location = fs.location
                AND fsm.brand = fi.brand
                AND fsm.model = fi.model;
               
            UPDATE frame_sales_multi fsm
            SET frameorder_id = fo.frameorder_id
            FROM frame_orders fo
            WHERE fo.framesale_id IS NULL
                AND fo.brand = fsm.brand
                AND fo.model = fsm.model
                AND fo.product_location = fsm.location
                AND fo.post_date >= fsm.start_date
                AND fo.post_date <= fsm.end_date;
            
            UPDATE frame_orders fo
            SET framesale_id = fsm.framesale_id
            FROM frame_sales_multi fsm
            WHERE fsm.framesale_id IS NOT NULL
                AND fsm.frameorder_id IS NOT NULL
                AND fo.frameorder_id = fsm.frameorder_id;
            
            UPDATE frame_sales fs
            SET matched = TRUE
            FROM frame_sales_multi fsm
            WHERE fsm.framesale_id IS NOT NULL
                AND fsm.frameorder_id IS NOT NULL
                AND fs.framesale_id = fsm.framesale_id;
            
            DELETE FROM frame_sales_multi fsm
            WHERE fsm.framesale_id IS NULL
                OR fsm.frameorder_id IS NULL;

            RAISE INFO 'iterator: %      matches: % ', iterator::VARCHAR, (SELECT COUNT(*)::VARCHAR FROM frame_sales_multi);

            iterator := iterator - 1;

        END LOOP;
        

        RETURN 'separate_multiple_orders()';

    END;

$$;


SELECT * FROM pair_orders_sales (iterator => (SELECT MAX(fs_count)::SMALLINT FROM frame_sales_multi));


/*

DROP TABLE IF EXISTS frame_orders;
DROP TABLE IF EXISTS frame_sales_multi;

*/