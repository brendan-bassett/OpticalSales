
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
-- Identify the frame inventory item for each frame order (group of invoice items)
-- --------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS frame_orders_sales;
CREATE TABLE frame_orders_sales AS TABLE frame_orders;

ALTER TABLE frame_orders_sales ADD COLUMN framesale_id INTEGER;
ALTER TABLE frame_orders_sales ADD COLUMN matched BOOLEAN DEFAULT FALSE;

UPDATE frame_orders_sales fos
SET framesale_id = frame_sales.framesale_id
FROM frame_sales
JOIN frame_inventory
    ON frame_sales.inventory_id = frame_inventory.inventory_id
WHERE fos.brand = frame_inventory.brand
    AND fos.model = frame_inventory.model
    AND fos.product_location = frame_sales.location
    AND fos.post_date >= frame_sales.start_date
    AND fos.post_date <= frame_sales.end_date;


DROP TABLE IF EXISTS frame_sales_multi;
CREATE TABLE frame_sales_multi AS TABLE frame_sales;

ALTER TABLE frame_sales_multi ADD COLUMN fo_count SMALLINT;

UPDATE frame_sales_multi
SET fo_count = (SELECT COUNT(*) 
                FROM frame_orders_sales
                WHERE frame_orders_sales.framesale_id = frame_sales_multi.framesale_id);

SELECT fo_count, COUNT(fo_count)
FROM frame_sales_multi
GROUP BY fo_count ORDER BY fo_count;


-- Lock in the order-sale combinations with only one possible match

UPDATE frame_orders_sales
SET matched = TRUE
FROM frame_sales_multi
WHERE frame_sales_multi.fo_count = 1
    AND frame_orders_sales.framesale_id = frame_sales_multi.framesale_id;

DELETE FROM frame_sales_multi
WHERE fo_count <= 1;


-- Arbitrarily assign a frame order to each frame sale

ALTER TABLE frame_sales_multi ADD COLUMN brand VARCHAR;
ALTER TABLE frame_sales_multi ADD COLUMN model VARCHAR;

UPDATE frame_sales_multi
SET brand = frame_inventory.brand,
    model = frame_inventory.model
FROM frame_inventory
WHERE frame_sales_multi.inventory_id = frame_inventory.inventory_id;

ALTER TABLE frame_sales_multi ADD COLUMN frameorder_id_1 INTEGER;
ALTER TABLE frame_sales_multi ADD COLUMN frameorder_id_2 INTEGER;


CREATE OR REPLACE FUNCTION separate_multiple_orders ()
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql
    AS

    $$

    DECLARE
        s TEXT;

    BEGIN

            /*
            UPDATE frame_sales_multi fsm
            SET frameorder_id_1 = fos.frameorder_id
            FROM frame_orders_sales fos
            WHERE frameorder_id_1 is NULL
                AND fos.matched = FALSE
                AND fos.brand = fsm.brand
                AND fos.model = fsm.model
                AND fos.product_location = fsm.location
                AND fos.post_date >= fsm.start_date
                AND fos.post_date <= fsm.end_date;
            */

        EXECUTE format('UPDATE %1$I fsm
                        SET %3$I = fos.%4$I
                        FROM %2$I fos
                        WHERE %3$I is NULL
                            AND fos.%5$I = FALSE
                            AND fos.%6$I = fsm.%6$I
                            AND fos.%7$I = fsm.%7$I
                            AND fos.%8$I = fsm.%9$I
                            AND fos.%10$I >= fsm.%11$I
                            AND fos.%10$I <= fsm.%12$I;', 
                    'frame_sales_multi',    -- 1
                    'frame_orders_sales',   -- 2
                    'frameorder_id_1',      -- 3
                    'frameorder_id',        -- 4
                    'matched',              -- 5
                    'brand',                -- 6
                    'model',                -- 7
                    'product_location',     -- 8
                    'location',             -- 9
                    'post_date',            -- 10
                    'start_date',           -- 11
                    'end_date');            -- 12

            /*
            UPDATE frame_sales_multi fsm
            SET frameorder_id_2 = fos.frameorder_id
            FROM frame_orders_sales fos
            WHERE frameorder_id_2 is NULL
                AND fos.matched = FALSE
                AND frameorder_id_1 != fos.frameorder_id
                AND fos.brand = fsm.brand
                AND fos.model = fsm.model
                AND fos.product_location = fsm.location
                AND fos.post_date >= fsm.start_date
                AND fos.post_date <= fsm.end_date;
            */

        EXECUTE format('UPDATE %1$I fsm
                        SET %3$I = fos.%4$I
                        FROM %2$I fos
                        WHERE %3$I is NULL
                            AND fos.%5$I = FALSE
                            AND %13$I != fos.%4$I
                            AND fos.%6$I = fsm.%6$I
                            AND fos.%7$I = fsm.%7$I
                            AND fos.%8$I = fsm.%9$I
                            AND fos.%10$I >= fsm.%11$I
                            AND fos.%10$I <= fsm.%12$I;', 
                    'frame_sales_multi',    -- 1
                    'frame_orders_sales',   -- 2
                    'frameorder_id_2',      -- 3
                    'frameorder_id',        -- 4
                    'matched',              -- 5
                    'brand',                -- 6
                    'model',                -- 7
                    'product_location',     -- 8
                    'location',             -- 9
                    'post_date',            -- 10
                    'start_date',           -- 11
                    'end_date',             -- 12
                    'frameorder_id_1');     -- 13

            /*
            UPDATE frame_orders_sales fos
            SET framesale_id = fsm.framesale_id,
                matched = TRUE
            FROM frame_sales_multi fsm
            WHERE fsm.frameorder_id_1 = fos.frameorder_id;
            */

            /*
            DELETE FROM frame_sales_multi fsm
            WHERE frameorder_id_1 IS NULL;
            */

            /*
            UPDATE frame_sales_multi fsm
            SET frameorder_id_1 = NULL,
                frameorder_id_2 = NULL;
            */


        s := 'separate_multiple_orders()';

        RETURN s;

    END;

$$;

SELECT * FROM separate_multiple_orders ();


