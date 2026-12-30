
/*
-----------------------------------------------------------------------------------------------------------------------
    1 BATCH EXTRACT, TRANSFER, LOAD

        Load, Standardize, Convert, Clean, and Merge batch.
        A single file for processing all of this together with a single query.
        Does not include save points.
-----------------------------------------------------------------------------------------------------------------------
*/


/*
-----------------------------------------------------------------------------------------------------------------------
    DECLARE FUNCTIONS

        Declare each function separately for use later, then encapsulate the rest of this file in a batch function.
-----------------------------------------------------------------------------------------------------------------------
*/

--   Load Static Data
-- --------------------------------------------------------------------------------------------------------------------

-- Some files are OUTSIDE the batch folder and will be refreshed completely.

CREATE OR REPLACE FUNCTION load_static_file (file_name VARCHAR, table_name VARCHAR)
    
    RETURNS VARCHAR

    LANGUAGE plpgsql AS $$

    DECLARE
        s TEXT;

    BEGIN

        RAISE INFO 'load_static_file:    %,  %', file_name, table_name;

        EXECUTE format('TRUNCATE %1$I', table_name);

        EXECUTE format('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\%2$s.csv'
                        || ''' DELIMITER '','' CSV HEADER', 
                        table_name, file_name);

        RETURN '';

    END;
    $$;


--   Load Batch Data
-- --------------------------------------------------------------------------------------------------------------------

-- Some files are INSIDE the batch folder and will be added to existing data.


CREATE OR REPLACE FUNCTION load_batch_file (batch_name VARCHAR, file_name VARCHAR, table_name VARCHAR)

    RETURNS VARCHAR

    LANGUAGE plpgsql AS $$

    DECLARE
        s TEXT;

    BEGIN

        RAISE INFO 'load_batch_file:    %,  %,  %', batch_name, file_name, table_name;

        EXECUTE FORMAT('TRUNCATE %1$I', table_name);

        EXECUTE FORMAT('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\%2$s\%3$s-%2$s.csv'
                        || ''' DELIMITER '','' CSV HEADER', 
                    table_name, batch_name, file_name);

        EXECUTE FORMAT('ALTER TABLE %1$I ADD COLUMN %2$I VARCHAR',
                    table_name,
                    'batch_name');

        EXECUTE FORMAT('UPDATE %1$I SET %2$I = ''%3$s''',
                    table_name, 'batch_name', batch_name);

        RETURN '';

    END;
    $$;

--   Load Standardization Data
-- --------------------------------------------------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION load_standardization_file (file_name VARCHAR, table_name VARCHAR)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql AS $$

    DECLARE
        s TEXT;

    BEGIN

        RAISE INFO 'load_standardization_file:    %,  %', file_name, table_name;

        EXECUTE FORMAT('TRUNCATE %1$I', table_name);

        EXECUTE FORMAT('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\standardization\%2$s.csv' 
                        || ''' DELIMITER '','' CSV HEADER', 
                        table_name, file_name);

        RETURN '';

    END;

    $$;

--   Format String
-- --------------------------------------------------------------------------------------------------------------------

--  Standardize and format strings so they can be feliably matched in later processes.

CREATE OR REPLACE FUNCTION format_string (table_name VARCHAR, column_name VARCHAR)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql AS $$

    BEGIN

        RAISE INFO 'format_string:    %,  %', table_name, column_name;


            -- convert all hyphens and slashes to spaces

        EXECUTE format('UPDATE %1$I SET %2$I = REGEXP_REPLACE(%2$I, ''[/-]+'', '' '', ''g'');', 
                    table_name,
                    column_name);
                    
            -- remove all remaining non-alphanumeric characters, but keep spaces and @ symbols
            --                 (@ symbols are used for filling in frame brands from standardization_framemanufacturers)

        EXECUTE format('UPDATE %1$I SET %2$I = REGEXP_REPLACE(%2$I, ''[^a-zA-Z0-9 @]+'', '''', ''g'');', 
                    table_name,
                    column_name);
                    
            -- convert to lower case

        EXECUTE format('UPDATE %1$I SET %2$I = LOWER(%2$I);', 
                    table_name,
                    column_name);

            -- trim extra spaces off front and end

        EXECUTE format('UPDATE %1$I SET %2$I = TRIM(%2$I);', 
                    table_name,
                    column_name);

            -- remove all tripled spaces

        EXECUTE format('UPDATE %1$I SET %2$I = REGEXP_REPLACE(%2$I, ''   '', '' '', ''g'');', 
                    table_name,
                    column_name);

            -- remove all doubled spaces

        EXECUTE format('UPDATE %1$I SET %2$I = REGEXP_REPLACE(%2$I, ''  '', '' '', ''g'');', 
                    table_name,
                    column_name);


        RETURN '';

    END;
    $$;


--   Standardize CPT Codes
-- --------------------------------------------------------------------------------------------------------------------

--  Removes any non-CPT codes

CREATE OR REPLACE FUNCTION standardize_codes (table_name VARCHAR, column_name VARCHAR)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql AS $$

    BEGIN

        RAISE INFO 'standardize_codes:    %,  %', table_name, column_name;


        EXECUTE format('UPDATE %1$I SET %2$I = UPPER(%2$I);', table_name, column_name);

        -- Every valid CPT code for products or services (within this scope) must have a 0-9 digit 
        --      for the second character. All other codes are invalid.

        EXECUTE format('UPDATE %1$I SET %2$I = NULL WHERE SUBSTRING(%2$I, 2, 1) !~ ''^[0-9\.]+$'';', 
                    table_name, column_name);


        RETURN '';

    END;
    $$;


--   Load Conversion File
-- --------------------------------------------------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION load_conversion_file (file_name VARCHAR, table_name VARCHAR)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql AS $$

    DECLARE
        s TEXT;

    BEGIN

        RAISE INFO 'load_conversion_file:    %,  %', file_name, table_name;


        EXECUTE FORMAT('TRUNCATE %1$I', table_name);

        EXECUTE FORMAT('COPY %1$I FROM ''C:\Users\Public\Documents\Optical-Data\Conversion\%2$s'
                        || '.csv'' DELIMITER '','' CSV HEADER', 
                        table_name, file_name);

        RETURN '';

    END;
    $$;


--   Remove Proprietary References
-- --------------------------------------------------------------------------------------------------------------------

-- Replace proprietary references in the source data.

CREATE OR REPLACE FUNCTION remove_proprietary (table_name VARCHAR, col_name VARCHAR)
    
    RETURNS VARCHAR
    
    LANGUAGE plpgsql AS $$

    BEGIN

        RAISE INFO 'remove_proprietary:    %,  %', table_name, col_name;


        EXECUTE FORMAT('UPDATE %1$I SET %2$I = proprietary_new FROM conversion_proprietary WHERE %2$I = proprietary_og;', 
                        table_name, col_name);

        RETURN '';

    END;
    $$;


-- --------------------------------------------------------------------------------------------------------------------
--   Process Batch

--        Most of the process in this file is encapsulated in a function, 
--          so it can be repeated over multiple batches of data.
-- --------------------------------------------------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION process_batch (batch_name VARCHAR)
    
    RETURNS TABLE(
        result_cat VARCHAR, 
        result_name VARCHAR, 
        result_val VARCHAR)
    
    LANGUAGE plpgsql AS $$

    BEGIN

        RAISE INFO '--- BEGIN BATCH   % ---', batch_name;
        
        DROP TABLE IF EXISTS batch_results;
        CREATE TABLE batch_results(
            result_cat VARCHAR,
            result_name VARCHAR,
            result_val VARCHAR
        );


/*
-----------------------------------------------------------------------------------------------------------------------
    1.1 LOAD BATCH

        Load the source batch data and perform some simple column type changes and formatting.
-----------------------------------------------------------------------------------------------------------------------
*/

    -- --------------------------------------------------------------------------------------------------------------------
    --   Create static tables
    -- --------------------------------------------------------------------------------------------------------------------
        
    --  These tables may change with each batch. They need to be refreshed entirely, rather than added to.

    DROP TABLE IF EXISTS contacts_inventory;
    CREATE TABLE contacts_inventory (

        model VARCHAR,
        modality VARCHAR,
        category VARCHAR,
        pack_size SMALLINT
    );

    DROP TABLE IF EXISTS frame_inventory;
    CREATE TABLE frame_inventory (

        location VARCHAR,
        manufacturer VARCHAR,
        brand VARCHAR,
        collection VARCHAR,
        model VARCHAR,
        color VARCHAR,
        color_code VARCHAR,
        eye REAL,
        bridge REAL,
        temple REAL,
        inventory_id INTEGER,
        description VARCHAR,
        upc VARCHAR,
        sku VARCHAR,
        retail VARCHAR,
        wholesale VARCHAR,
        stock SMALLINT
    );

        
    DROP TABLE IF EXISTS framebrandcategory;
    CREATE TABLE framebrandcategory (

        brandname VARCHAR,
        category_code CHAR(1)
    );

    DROP TABLE IF EXISTS framebrandcategory_key;
    CREATE TABLE framebrandcategory_key (

        category_description VARCHAR,
        category_code CHAR(1)
    );



    -- --------------------------------------------------------------------------------------------------------------------
    --   Create batch tables
    -- --------------------------------------------------------------------------------------------------------------------
        
    --  These tables are where we receive the next batch of data.

    DROP TABLE IF EXISTS batch_frame_sales;
    CREATE TABLE batch_frame_sales (

        post_date VARCHAR,
        location VARCHAR,	
        manufacturer VARCHAR,	
        collection VARCHAR,	
        model VARCHAR,	
        color VARCHAR,	
        color_code VARCHAR,	
        eye REAL,	
        bridge REAL,	
        temple REAL,	
        inventory_id INTEGER,	
        upc VARCHAR,
        sku VARCHAR,
        qty_sold SMALLINT,	
        gross VARCHAR,
        discount VARCHAR,
        tax VARCHAR,
        adjustments VARCHAR,
        net_sales VARCHAR,
        actual_cost VARCHAR,
        wholesale VARCHAR,	
        avg_age VARCHAR         -- This cannot be imported directly as REAL because ages in the thousands have a ',' char
    );

    DROP TABLE IF EXISTS batch_ii_adhoc;
    CREATE TABLE batch_ii_adhoc (
        invoiceitem_id INTEGER,
        invoice_id INTEGER,
        post_date DATE,
        code VARCHAR,
        description	VARCHAR,
        unit_price VARCHAR,
        qty INTEGER,
        extended_price VARCHAR,
        discounts VARCHAR,
        adjustments VARCHAR,
        balance VARCHAR,
        employee_id INTEGER
    );

    DROP TABLE IF EXISTS batch_ii_contacts;
    CREATE TABLE batch_ii_contacts (
        invoiceitem_id INTEGER,
        invoice_id INTEGER,
        post_date DATE,
        code VARCHAR,
        unit_price VARCHAR,
        qty INTEGER,
        extended_price VARCHAR,
        discounts VARCHAR,
        adjustments VARCHAR,
        balance VARCHAR,
        employee_id INTEGER,
        product_category VARCHAR,
        manufacturer VARCHAR,
        brand VARCHAR,
        model VARCHAR,
        product_location VARCHAR
    );

    DROP TABLE IF EXISTS batch_ii_glasses;
    CREATE TABLE batch_ii_glasses (
        invoiceitem_id INTEGER,
        invoice_id INTEGER,
        post_date DATE,
        code VARCHAR,
        unit_price VARCHAR,
        qty INTEGER,
        extended_price VARCHAR,
        discounts VARCHAR,
        adjustments VARCHAR,
        balance VARCHAR,
        employee_id INTEGER,
        product_category VARCHAR,
        manufacturer VARCHAR,
        brand VARCHAR,
        collection VARCHAR,
        model VARCHAR,
        product_location VARCHAR
    );

    DROP TABLE IF EXISTS batch_ii_other;
    CREATE TABLE batch_ii_other (
        invoiceitem_id INTEGER,
        invoice_id INTEGER,
        post_date DATE,
        code VARCHAR,
        description	VARCHAR,
        unit_price VARCHAR,
        qty INTEGER,
        extended_price VARCHAR,
        discounts VARCHAR,
        adjustments VARCHAR,
        balance VARCHAR,
        employee_id INTEGER
    );

    DROP TABLE IF EXISTS batch_ii_otherproducts;
    CREATE TABLE batch_ii_otherproducts (
        invoiceitem_id INTEGER,
        invoice_id INTEGER,
        post_date DATE,
        code VARCHAR,
        unit_price VARCHAR,
        qty INTEGER,
        extended_price VARCHAR,
        discounts VARCHAR,
        adjustments VARCHAR,
        balance VARCHAR,
        employee_id INTEGER,
        product_category VARCHAR,
        manufacturer VARCHAR,
        brand VARCHAR,
        model VARCHAR,
        product_location VARCHAR
    );

    DROP TABLE IF EXISTS batch_ii_services;
    CREATE TABLE batch_ii_services (

        invoiceitem_id INTEGER,
        invoice_id INTEGER,
        post_date DATE,
        code VARCHAR,
        description	VARCHAR,
        unit_price VARCHAR,
        qty INTEGER,
        extended_price VARCHAR,
        discounts VARCHAR,
        adjustments VARCHAR,
        balance VARCHAR,
        employee_id INTEGER
    );

    DROP TABLE IF EXISTS batch_invoices;
    CREATE TABLE batch_invoices (

        service_date DATE,
        location VARCHAR,
        payor_type VARCHAR,
        insurance_type VARCHAR,
        insurance_name VARCHAR,	
        patient_id INTEGER,
        pt_dob DATE,
        pt_gender VARCHAR,
        subtotal VARCHAR,
        discounts VARCHAR,
        adjustments VARCHAR,
        total VARCHAR,
        paid_amount VARCHAR,
        balance VARCHAR,
        invoice_id INTEGER,
        provider_id INTEGER
    );


    DROP TABLE IF EXISTS batch_weekly_inventory;
    CREATE TABLE batch_weekly_inventory (

    --      Some files have most of the columns as strings in quotes. We handle this by loading as varchar, 
    --          then trimming the quotes and converting later.

        post_date VARCHAR,
        location VARCHAR,	
        manufacturer VARCHAR,	
        brand VARCHAR,	
        collection VARCHAR,	
        model VARCHAR,	
        color VARCHAR,	
        color_code VARCHAR,	
        eye VARCHAR,	
        bridge VARCHAR,	
        temple VARCHAR,	
        inventory_id VARCHAR,	
        description VARCHAR,
        upc VARCHAR,
        sku VARCHAR,
        retail VARCHAR,
        wholesale VARCHAR,
        stock VARCHAR
    );



    -- --------------------------------------------------------------------------------------------------------------------
    --   Load Static Data
    -- --------------------------------------------------------------------------------------------------------------------

    -- These files are OUTSIDE the batch folder and will be refreshed completely.

    --  This function is declared at the top of this file.

    PERFORM load_static_file(file_name => 'Contacts-Inventory', table_name => 'contacts_inventory');
    PERFORM load_static_file(file_name => 'Frame-Inventory', table_name => 'frame_inventory');

    PERFORM load_static_file(file_name => 'FrameBrand-Category - Category', table_name => 'framebrandcategory');      
    PERFORM load_static_file(file_name => 'FrameBrand-Category - Key', table_name => 'framebrandcategory_key');
                                            

    -- --------------------------------------------------------------------------------------------------------------------
    --   Load Batch Data
    -- --------------------------------------------------------------------------------------------------------------------

    -- These files are INSIDE the batch folder and will be added to existing data.

    --  This function is declared at the top of this file.


    -- Some of the WeeklyInventory tables have an extra columns. Handle these differently

    IF batch_name = '2021' 
        OR batch_name = '2022'
        OR batch_name = '2023'
        OR batch_name = '2025'  THEN

        ALTER TABLE batch_frame_sales ADD COLUMN blank_col VARCHAR;
        
        PERFORM load_batch_file (batch_name => batch_name, 
                                    file_name => 'FrameSales', 
                                    table_name => 'batch_frame_sales');

        ALTER TABLE batch_frame_sales DROP COLUMN blank_col;

    ELSE

        PERFORM load_batch_file (batch_name => batch_name, 
                                    file_name => 'FrameSales', 
                                    table_name => 'batch_frame_sales');
    
    END IF;


    PERFORM load_batch_file (batch_name => batch_name, 
                                    file_name => 'InvoiceItems-Adhoc',
                                    table_name => 'batch_ii_adhoc');
                                    
    PERFORM load_batch_file (batch_name => batch_name, 
                                    file_name => 'InvoiceItems-Contacts',
                                    table_name => 'batch_ii_contacts');
                                    
    PERFORM  load_batch_file (batch_name => batch_name, 
                                    file_name => 'InvoiceItems-Glasses',
                                    table_name => 'batch_ii_glasses');
                                    
    PERFORM  load_batch_file (batch_name => batch_name, 
                                    file_name => 'InvoiceItems-Other',
                                    table_name => 'batch_ii_other');

    PERFORM  load_batch_file (batch_name => batch_name, 
                                    file_name => 'InvoiceItems-OtherProducts',
                                    table_name => 'batch_ii_otherproducts');

    PERFORM  load_batch_file (batch_name => batch_name, 
                                    file_name => 'InvoiceItems-Services',
                                    table_name => 'batch_ii_services');

    PERFORM  load_batch_file (batch_name => batch_name, 
                                    file_name => 'Invoices',
                                    table_name => 'batch_invoices');


    -- Some of the WeeklyInventory tables have an extra columns. Handle these differently

    IF batch_name = '2022' 
        OR batch_name = '2023'  
        OR batch_name = '2024'  
        OR batch_name = '2025'  THEN

        ALTER TABLE batch_weekly_inventory ADD COLUMN blank_col VARCHAR;

        PERFORM  load_batch_file (batch_name => batch_name, 
                                    file_name => 'WeeklyInventory',
                                    table_name => 'batch_weekly_inventory');

        ALTER TABLE batch_weekly_inventory DROP COLUMN blank_col;
    
    ELSE

        PERFORM  load_batch_file (batch_name => batch_name, 
                                    file_name => 'WeeklyInventory',
                                    table_name => 'batch_weekly_inventory');
    
    END IF;


    -- --------------------------------------------------------------------------------------------------------------------
    --   Configure columns & data types
    -- --------------------------------------------------------------------------------------------------------------------


    --  STATIC TABLES
    ------------------------

    --  Contacts Inventory

            -- no configuration needed

    --  Frame Inventory

    ALTER TABLE frame_inventory RENAME COLUMN eye TO eye_var;
    ALTER TABLE frame_inventory ADD COLUMN eye SMALLINT;
    UPDATE frame_inventory SET eye = ROUND(eye_var);
    ALTER TABLE frame_inventory DROP COLUMN eye_var;

    ALTER TABLE frame_inventory RENAME COLUMN bridge TO bridge_var;
    ALTER TABLE frame_inventory ADD COLUMN bridge SMALLINT;
    UPDATE frame_inventory SET bridge = ROUND(bridge_var);
    ALTER TABLE frame_inventory DROP COLUMN bridge_var;

    ALTER TABLE frame_inventory RENAME COLUMN temple TO temple_var;
    ALTER TABLE frame_inventory ADD COLUMN temple SMALLINT;
    UPDATE frame_inventory SET temple = ROUND(temple_var);
    ALTER TABLE frame_inventory DROP COLUMN temple_var;

    ALTER TABLE frame_inventory RENAME COLUMN retail TO retail_var;
    ALTER TABLE frame_inventory ADD COLUMN retail NUMERIC(7, 2);
    UPDATE frame_inventory SET retail_var = REPLACE(retail_var, '$', '');
    UPDATE frame_inventory SET retail_var = REPLACE(retail_var, ',', '');
    UPDATE frame_inventory SET retail = CAST(retail_var AS numeric);
    ALTER TABLE frame_inventory DROP COLUMN retail_var;

    ALTER TABLE frame_inventory RENAME COLUMN wholesale TO wholesale_var;
    ALTER TABLE frame_inventory ADD COLUMN wholesale NUMERIC(7, 2);
    UPDATE frame_inventory SET wholesale_var = REPLACE(wholesale_var, '$', '');
    UPDATE frame_inventory SET wholesale_var = REPLACE(wholesale_var, ',', '');
    UPDATE frame_inventory SET wholesale = CAST(wholesale_var AS numeric);
    ALTER TABLE frame_inventory DROP COLUMN wholesale_var;

    ALTER TABLE frame_inventory DROP COLUMN description;
    ALTER TABLE frame_inventory DROP COLUMN upc;
    ALTER TABLE frame_inventory DROP COLUMN sku;
    ALTER TABLE frame_inventory DROP COLUMN stock;


    --  BATCH TABLES
    ------------------------

    --  Frame Sales

    ALTER TABLE batch_frame_sales RENAME COLUMN post_date TO post_date_source;
    ALTER TABLE batch_frame_sales ADD COLUMN post_date DATE;
    UPDATE batch_frame_sales SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                            SUBSTRING(post_date_source, 6, 2),
                                            RIGHT(post_date_source, 2))
                                                    AS DATE);
    ALTER TABLE batch_frame_sales DROP COLUMN post_date_source;

    ALTER TABLE batch_frame_sales DROP COLUMN collection;

    ALTER TABLE batch_frame_sales RENAME COLUMN eye TO eye_var;
    ALTER TABLE batch_frame_sales ADD COLUMN eye SMALLINT;
    UPDATE batch_frame_sales SET eye = ROUND(eye_var);
    ALTER TABLE batch_frame_sales DROP COLUMN eye_var;


    ALTER TABLE batch_frame_sales RENAME COLUMN bridge TO bridge_var;
    ALTER TABLE batch_frame_sales ADD COLUMN bridge SMALLINT;
    UPDATE batch_frame_sales SET bridge = ROUND(bridge_var);
    ALTER TABLE batch_frame_sales DROP COLUMN bridge_var;

    ALTER TABLE batch_frame_sales RENAME COLUMN temple TO temple_var;
    ALTER TABLE batch_frame_sales ADD COLUMN temple SMALLINT;
    UPDATE batch_frame_sales SET temple = ROUND(temple_var);
    ALTER TABLE batch_frame_sales DROP COLUMN temple_var;

    ALTER TABLE batch_frame_sales DROP COLUMN upc;
    ALTER TABLE batch_frame_sales DROP COLUMN sku;

    ALTER TABLE batch_frame_sales RENAME COLUMN gross TO retail_var;
    ALTER TABLE batch_frame_sales ADD COLUMN retail NUMERIC(7, 2);
    UPDATE batch_frame_sales SET retail_var = REPLACE(retail_var, '$', '');
    UPDATE batch_frame_sales SET retail_var = REPLACE(retail_var, ',', '');
    UPDATE batch_frame_sales SET retail = CAST(retail_var AS numeric);
    ALTER TABLE batch_frame_sales DROP COLUMN retail_var;

    UPDATE batch_frame_sales
    SET retail = retail / qty_sold
    WHERE qty_sold > 1;

    ALTER TABLE batch_frame_sales DROP COLUMN discount;
    ALTER TABLE batch_frame_sales DROP COLUMN tax;
    ALTER TABLE batch_frame_sales DROP COLUMN adjustments;
    ALTER TABLE batch_frame_sales DROP COLUMN net_sales;
    ALTER TABLE batch_frame_sales DROP COLUMN actual_cost;

    ALTER TABLE batch_frame_sales RENAME COLUMN wholesale TO wholesale_var;
    ALTER TABLE batch_frame_sales ADD COLUMN wholesale NUMERIC(7, 2);
    UPDATE batch_frame_sales SET wholesale_var = REPLACE(wholesale_var, '$', '');
    UPDATE batch_frame_sales SET wholesale_var = REPLACE(wholesale_var, ',', '');
    UPDATE batch_frame_sales SET wholesale = CAST(wholesale_var AS numeric);
    ALTER TABLE batch_frame_sales DROP COLUMN wholesale_var;

    UPDATE batch_frame_sales
    SET wholesale = wholesale / qty_sold
    WHERE qty_sold > 1;

    ALTER TABLE batch_frame_sales RENAME COLUMN avg_age TO avg_age_var;
    ALTER TABLE batch_frame_sales ADD COLUMN avg_age REAL;
    UPDATE batch_frame_sales SET avg_age_var = REPLACE(avg_age_var, ',', '');
    UPDATE batch_frame_sales SET avg_age_var = REPLACE(avg_age_var, '.00', '');
    UPDATE batch_frame_sales SET avg_age = CAST(avg_age_var AS real);
    ALTER TABLE batch_frame_sales DROP COLUMN avg_age_var;

    --      Drop all unnecessary columns already contained in frame_inventory

    ALTER TABLE batch_frame_sales DROP COLUMN manufacturer;
    ALTER TABLE batch_frame_sales DROP COLUMN retail;
    ALTER TABLE batch_frame_sales DROP COLUMN wholesale;
    ALTER TABLE batch_frame_sales DROP COLUMN model;
    ALTER TABLE batch_frame_sales DROP COLUMN color;
    ALTER TABLE batch_frame_sales DROP COLUMN color_code;
    ALTER TABLE batch_frame_sales DROP COLUMN eye;
    ALTER TABLE batch_frame_sales DROP COLUMN bridge;
    ALTER TABLE batch_frame_sales DROP COLUMN temple;


    -- Invoice Items - Adhoc

    ALTER TABLE batch_ii_adhoc RENAME COLUMN unit_price TO unit_price_var;
    ALTER TABLE batch_ii_adhoc ADD COLUMN unit_price NUMERIC(7, 2);
    UPDATE batch_ii_adhoc SET unit_price_var = REPLACE(unit_price_var, '$', '');
    UPDATE batch_ii_adhoc SET unit_price_var = REPLACE(unit_price_var, ',', '');
    UPDATE batch_ii_adhoc SET unit_price = CAST(unit_price_var AS numeric);
    ALTER TABLE batch_ii_adhoc DROP COLUMN unit_price_var;

    ALTER TABLE batch_ii_adhoc RENAME COLUMN extended_price TO extended_price_var;
    ALTER TABLE batch_ii_adhoc ADD COLUMN extended_price NUMERIC(7, 2);
    UPDATE batch_ii_adhoc SET extended_price_var = REPLACE(extended_price_var, '$', '');
    UPDATE batch_ii_adhoc SET extended_price_var = REPLACE(extended_price_var, ',', '');
    UPDATE batch_ii_adhoc SET extended_price = CAST(extended_price_var AS numeric);
    ALTER TABLE batch_ii_adhoc DROP COLUMN extended_price_var;

    ALTER TABLE batch_ii_adhoc RENAME COLUMN discounts TO discounts_var;
    ALTER TABLE batch_ii_adhoc ADD COLUMN discounts NUMERIC(7, 2);
    UPDATE batch_ii_adhoc SET discounts_var = REPLACE(discounts_var, '$', '');
    UPDATE batch_ii_adhoc SET discounts_var = REPLACE(discounts_var, ',', '');
    UPDATE batch_ii_adhoc SET discounts = CAST(discounts_var AS numeric);
    ALTER TABLE batch_ii_adhoc DROP COLUMN discounts_var;

    ALTER TABLE batch_ii_adhoc RENAME COLUMN adjustments TO adjustments_var;
    ALTER TABLE batch_ii_adhoc ADD COLUMN adjustments NUMERIC(7, 2);
    UPDATE batch_ii_adhoc SET adjustments_var = REPLACE(adjustments_var, '$', '');
    UPDATE batch_ii_adhoc SET adjustments_var = REPLACE(adjustments_var, ',', '');
    UPDATE batch_ii_adhoc SET adjustments = CAST(adjustments_var AS numeric);
    ALTER TABLE batch_ii_adhoc DROP COLUMN adjustments_var;

    ALTER TABLE batch_ii_adhoc RENAME COLUMN balance TO balance_var;
    ALTER TABLE batch_ii_adhoc ADD COLUMN balance NUMERIC(7, 2);
    UPDATE batch_ii_adhoc SET balance_var = REPLACE(balance_var, '$', '');
    UPDATE batch_ii_adhoc SET balance_var = REPLACE(balance_var, ',', '');
    UPDATE batch_ii_adhoc SET balance = CAST(balance_var AS numeric);
    ALTER TABLE batch_ii_adhoc DROP COLUMN balance_var;


    -- Invoice Items - Contacts

    ALTER TABLE batch_ii_contacts RENAME COLUMN unit_price TO unit_price_var;
    ALTER TABLE batch_ii_contacts ADD COLUMN unit_price NUMERIC(7, 2);
    UPDATE batch_ii_contacts SET unit_price_var = REPLACE(unit_price_var, '$', '');
    UPDATE batch_ii_contacts SET unit_price_var = REPLACE(unit_price_var, ',', '');
    UPDATE batch_ii_contacts SET unit_price = CAST(unit_price_var AS numeric);
    ALTER TABLE batch_ii_contacts DROP COLUMN unit_price_var;

    ALTER TABLE batch_ii_contacts RENAME COLUMN extended_price TO extended_price_var;
    ALTER TABLE batch_ii_contacts ADD COLUMN extended_price NUMERIC(7, 2);
    UPDATE batch_ii_contacts SET extended_price_var = REPLACE(extended_price_var, '$', '');
    UPDATE batch_ii_contacts SET extended_price_var = REPLACE(extended_price_var, ',', '');
    UPDATE batch_ii_contacts SET extended_price = CAST(extended_price_var AS numeric);
    ALTER TABLE batch_ii_contacts DROP COLUMN extended_price_var;

    ALTER TABLE batch_ii_contacts RENAME COLUMN discounts TO discounts_var;
    ALTER TABLE batch_ii_contacts ADD COLUMN discounts NUMERIC(7, 2);
    UPDATE batch_ii_contacts SET discounts_var = REPLACE(discounts_var, '$', '');
    UPDATE batch_ii_contacts SET discounts_var = REPLACE(discounts_var, ',', '');
    UPDATE batch_ii_contacts SET discounts = CAST(discounts_var AS numeric);
    ALTER TABLE batch_ii_contacts DROP COLUMN discounts_var;

    ALTER TABLE batch_ii_contacts RENAME COLUMN adjustments TO adjustments_var;
    ALTER TABLE batch_ii_contacts ADD COLUMN adjustments NUMERIC(7, 2);
    UPDATE batch_ii_contacts SET adjustments_var = REPLACE(adjustments_var, '$', '');
    UPDATE batch_ii_contacts SET adjustments_var = REPLACE(adjustments_var, ',', '');
    UPDATE batch_ii_contacts SET adjustments = CAST(adjustments_var AS numeric);
    ALTER TABLE batch_ii_contacts DROP COLUMN adjustments_var;

    ALTER TABLE batch_ii_contacts RENAME COLUMN balance TO balance_var;
    ALTER TABLE batch_ii_contacts ADD COLUMN balance NUMERIC(7, 2);
    UPDATE batch_ii_contacts SET balance_var = REPLACE(balance_var, '$', '');
    UPDATE batch_ii_contacts SET balance_var = REPLACE(balance_var, ',', '');
    UPDATE batch_ii_contacts SET balance = CAST(balance_var AS numeric);
    ALTER TABLE batch_ii_contacts DROP COLUMN balance_var;

    ALTER TABLE batch_ii_contacts DROP COLUMN product_category;


    -- Invoice Items - Glasses

    ALTER TABLE batch_ii_glasses RENAME COLUMN unit_price TO unit_price_var;
    ALTER TABLE batch_ii_glasses ADD COLUMN unit_price NUMERIC(7, 2);
    UPDATE batch_ii_glasses SET unit_price_var = REPLACE(unit_price_var, '$', '');
    UPDATE batch_ii_glasses SET unit_price_var = REPLACE(unit_price_var, ',', '');
    UPDATE batch_ii_glasses SET unit_price = CAST(unit_price_var AS numeric);
    ALTER TABLE batch_ii_glasses DROP COLUMN unit_price_var;

    ALTER TABLE batch_ii_glasses RENAME COLUMN extended_price TO extended_price_var;
    ALTER TABLE batch_ii_glasses ADD COLUMN extended_price NUMERIC(7, 2);
    UPDATE batch_ii_glasses SET extended_price_var = REPLACE(extended_price_var, '$', '');
    UPDATE batch_ii_glasses SET extended_price_var = REPLACE(extended_price_var, ',', '');
    UPDATE batch_ii_glasses SET extended_price = CAST(extended_price_var AS numeric);
    ALTER TABLE batch_ii_glasses DROP COLUMN extended_price_var;

    ALTER TABLE batch_ii_glasses RENAME COLUMN discounts TO discounts_var;
    ALTER TABLE batch_ii_glasses ADD COLUMN discounts NUMERIC(7, 2);
    UPDATE batch_ii_glasses SET discounts_var = REPLACE(discounts_var, '$', '');
    UPDATE batch_ii_glasses SET discounts_var = REPLACE(discounts_var, ',', '');
    UPDATE batch_ii_glasses SET discounts = CAST(discounts_var AS numeric);
    ALTER TABLE batch_ii_glasses DROP COLUMN discounts_var;

    ALTER TABLE batch_ii_glasses RENAME COLUMN adjustments TO adjustments_var;
    ALTER TABLE batch_ii_glasses ADD COLUMN adjustments NUMERIC(7, 2);
    UPDATE batch_ii_glasses SET adjustments_var = REPLACE(adjustments_var, '$', '');
    UPDATE batch_ii_glasses SET adjustments_var = REPLACE(adjustments_var, ',', '');
    UPDATE batch_ii_glasses SET adjustments = CAST(adjustments_var AS numeric);
    ALTER TABLE batch_ii_glasses DROP COLUMN adjustments_var;

    ALTER TABLE batch_ii_glasses RENAME COLUMN balance TO balance_var;
    ALTER TABLE batch_ii_glasses ADD COLUMN balance NUMERIC(7, 2);
    UPDATE batch_ii_glasses SET balance_var = REPLACE(balance_var, '$', '');
    UPDATE batch_ii_glasses SET balance_var = REPLACE(balance_var, ',', '');
    UPDATE batch_ii_glasses SET balance = CAST(balance_var AS numeric);
    ALTER TABLE batch_ii_glasses DROP COLUMN balance_var;


    -- Invoice Items - Other

    ALTER TABLE batch_ii_other RENAME COLUMN unit_price TO unit_price_var;
    ALTER TABLE batch_ii_other ADD COLUMN unit_price NUMERIC(7, 2);
    UPDATE batch_ii_other SET unit_price_var = REPLACE(unit_price_var, '$', '');
    UPDATE batch_ii_other SET unit_price_var = REPLACE(unit_price_var, ',', '');
    UPDATE batch_ii_other SET unit_price = CAST(unit_price_var AS numeric);
    ALTER TABLE batch_ii_other DROP COLUMN unit_price_var;

    ALTER TABLE batch_ii_other RENAME COLUMN extended_price TO extended_price_var;
    ALTER TABLE batch_ii_other ADD COLUMN extended_price NUMERIC(7, 2);
    UPDATE batch_ii_other SET extended_price_var = REPLACE(extended_price_var, '$', '');
    UPDATE batch_ii_other SET extended_price_var = REPLACE(extended_price_var, ',', '');
    UPDATE batch_ii_other SET extended_price = CAST(extended_price_var AS numeric);
    ALTER TABLE batch_ii_other DROP COLUMN extended_price_var;

    ALTER TABLE batch_ii_other RENAME COLUMN discounts TO discounts_var;
    ALTER TABLE batch_ii_other ADD COLUMN discounts NUMERIC(7, 2);
    UPDATE batch_ii_other SET discounts_var = REPLACE(discounts_var, '$', '');
    UPDATE batch_ii_other SET discounts_var = REPLACE(discounts_var, ',', '');
    UPDATE batch_ii_other SET discounts = CAST(discounts_var AS numeric);
    ALTER TABLE batch_ii_other DROP COLUMN discounts_var;

    ALTER TABLE batch_ii_other RENAME COLUMN adjustments TO adjustments_var;
    ALTER TABLE batch_ii_other ADD COLUMN adjustments NUMERIC(7, 2);
    UPDATE batch_ii_other SET adjustments_var = REPLACE(adjustments_var, '$', '');
    UPDATE batch_ii_other SET adjustments_var = REPLACE(adjustments_var, ',', '');
    UPDATE batch_ii_other SET adjustments = CAST(adjustments_var AS numeric);
    ALTER TABLE batch_ii_other DROP COLUMN adjustments_var;

    ALTER TABLE batch_ii_other RENAME COLUMN balance TO balance_var;
    ALTER TABLE batch_ii_other ADD COLUMN balance NUMERIC(7, 2);
    UPDATE batch_ii_other SET balance_var = REPLACE(balance_var, '$', '');
    UPDATE batch_ii_other SET balance_var = REPLACE(balance_var, ',', '');
    UPDATE batch_ii_other SET balance = CAST(balance_var AS numeric);
    ALTER TABLE batch_ii_other DROP COLUMN balance_var;


    -- Invoice Items - Other Products

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN unit_price TO unit_price_var;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN unit_price NUMERIC(7, 2);
    UPDATE batch_ii_otherproducts SET unit_price_var = REPLACE(unit_price_var, '$', '');
    UPDATE batch_ii_otherproducts SET unit_price_var = REPLACE(unit_price_var, ',', '');
    UPDATE batch_ii_otherproducts SET unit_price = CAST(unit_price_var AS numeric);
    ALTER TABLE batch_ii_otherproducts DROP COLUMN unit_price_var;

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN extended_price TO extended_price_var;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN extended_price NUMERIC(7, 2);
    UPDATE batch_ii_otherproducts SET extended_price_var = REPLACE(extended_price_var, '$', '');
    UPDATE batch_ii_otherproducts SET extended_price_var = REPLACE(extended_price_var, ',', '');
    UPDATE batch_ii_otherproducts SET extended_price = CAST(extended_price_var AS numeric);
    ALTER TABLE batch_ii_otherproducts DROP COLUMN extended_price_var;

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN discounts TO discounts_var;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN discounts NUMERIC(7, 2);
    UPDATE batch_ii_otherproducts SET discounts_var = REPLACE(discounts_var, '$', '');
    UPDATE batch_ii_otherproducts SET discounts_var = REPLACE(discounts_var, ',', '');
    UPDATE batch_ii_otherproducts SET discounts = CAST(discounts_var AS numeric);
    ALTER TABLE batch_ii_otherproducts DROP COLUMN discounts_var;

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN adjustments TO adjustments_var;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN adjustments NUMERIC(7, 2);
    UPDATE batch_ii_otherproducts SET adjustments_var = REPLACE(adjustments_var, '$', '');
    UPDATE batch_ii_otherproducts SET adjustments_var = REPLACE(adjustments_var, ',', '');
    UPDATE batch_ii_otherproducts SET adjustments = CAST(adjustments_var AS numeric);
    ALTER TABLE batch_ii_otherproducts DROP COLUMN adjustments_var;

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN balance TO balance_var;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN balance NUMERIC(7, 2);
    UPDATE batch_ii_otherproducts SET balance_var = REPLACE(balance_var, '$', '');
    UPDATE batch_ii_otherproducts SET balance_var = REPLACE(balance_var, ',', '');
    UPDATE batch_ii_otherproducts SET balance = CAST(balance_var AS numeric);
    ALTER TABLE batch_ii_otherproducts DROP COLUMN balance_var;

    ALTER TABLE batch_ii_otherproducts DROP COLUMN brand;
    ALTER TABLE batch_ii_otherproducts DROP COLUMN manufacturer;


    -- Invoice Items - Services

    ALTER TABLE batch_ii_services RENAME COLUMN unit_price TO unit_price_var;
    ALTER TABLE batch_ii_services ADD COLUMN unit_price NUMERIC(7, 2);
    UPDATE batch_ii_services SET unit_price_var = REPLACE(unit_price_var, '$', '');
    UPDATE batch_ii_services SET unit_price_var = REPLACE(unit_price_var, ',', '');
    UPDATE batch_ii_services SET unit_price = CAST(unit_price_var AS numeric);
    ALTER TABLE batch_ii_services DROP COLUMN unit_price_var;

    ALTER TABLE batch_ii_services RENAME COLUMN extended_price TO extended_price_var;
    ALTER TABLE batch_ii_services ADD COLUMN extended_price NUMERIC(7, 2);
    UPDATE batch_ii_services SET extended_price_var = REPLACE(extended_price_var, '$', '');
    UPDATE batch_ii_services SET extended_price_var = REPLACE(extended_price_var, ',', '');
    UPDATE batch_ii_services SET extended_price = CAST(extended_price_var AS numeric);
    ALTER TABLE batch_ii_services DROP COLUMN extended_price_var;

    ALTER TABLE batch_ii_services RENAME COLUMN discounts TO discounts_var;
    ALTER TABLE batch_ii_services ADD COLUMN discounts NUMERIC(7, 2);
    UPDATE batch_ii_services SET discounts_var = REPLACE(discounts_var, '$', '');
    UPDATE batch_ii_services SET discounts_var = REPLACE(discounts_var, ',', '');
    UPDATE batch_ii_services SET discounts = CAST(discounts_var AS numeric);
    ALTER TABLE batch_ii_services DROP COLUMN discounts_var;

    ALTER TABLE batch_ii_services RENAME COLUMN adjustments TO adjustments_var;
    ALTER TABLE batch_ii_services ADD COLUMN adjustments NUMERIC(7, 2);
    UPDATE batch_ii_services SET adjustments_var = REPLACE(adjustments_var, '$', '');
    UPDATE batch_ii_services SET adjustments_var = REPLACE(adjustments_var, ',', '');
    UPDATE batch_ii_services SET adjustments = CAST(adjustments_var AS numeric);
    ALTER TABLE batch_ii_services DROP COLUMN adjustments_var;

    ALTER TABLE batch_ii_services RENAME COLUMN balance TO balance_var;
    ALTER TABLE batch_ii_services ADD COLUMN balance NUMERIC(7, 2);
    UPDATE batch_ii_services SET balance_var = REPLACE(balance_var, '$', '');
    UPDATE batch_ii_services SET balance_var = REPLACE(balance_var, ',', '');
    UPDATE batch_ii_services SET balance = CAST(balance_var AS numeric);
    ALTER TABLE batch_ii_services DROP COLUMN balance_var;


    --  Invoices

    ALTER TABLE batch_invoices RENAME COLUMN subtotal TO subtotal_var;
    ALTER TABLE batch_invoices ADD COLUMN subtotal NUMERIC(7, 2);
    UPDATE batch_invoices SET subtotal_var = REPLACE(subtotal_var, '$', '');
    UPDATE batch_invoices SET subtotal_var = REPLACE(subtotal_var, ',', '');
    UPDATE batch_invoices SET subtotal = CAST(subtotal_var AS numeric);
    ALTER TABLE batch_invoices DROP COLUMN subtotal_var;

    ALTER TABLE batch_invoices RENAME COLUMN discounts TO discounts_var;
    ALTER TABLE batch_invoices ADD COLUMN discounts NUMERIC(7, 2);
    UPDATE batch_invoices SET discounts_var = REPLACE(discounts_var, '$', '');
    UPDATE batch_invoices SET discounts_var = REPLACE(discounts_var, ',', '');
    UPDATE batch_invoices SET discounts = CAST(discounts_var AS numeric);
    ALTER TABLE batch_invoices DROP COLUMN discounts_var;

    ALTER TABLE batch_invoices RENAME COLUMN adjustments TO adjustments_var;
    ALTER TABLE batch_invoices ADD COLUMN adjustments NUMERIC(7, 2);
    UPDATE batch_invoices SET adjustments_var = REPLACE(adjustments_var, '$', '');
    UPDATE batch_invoices SET adjustments_var = REPLACE(adjustments_var, ',', '');
    UPDATE batch_invoices SET adjustments = CAST(adjustments_var AS numeric);
    ALTER TABLE batch_invoices DROP COLUMN adjustments_var;

    ALTER TABLE batch_invoices RENAME COLUMN total TO total_var;
    ALTER TABLE batch_invoices ADD COLUMN total NUMERIC(7, 2);
    UPDATE batch_invoices SET total_var = REPLACE(total_var, '$', '');
    UPDATE batch_invoices SET total_var = REPLACE(total_var, ',', '');
    UPDATE batch_invoices SET total = CAST(total_var AS numeric);
    ALTER TABLE batch_invoices DROP COLUMN total_var;

    ALTER TABLE batch_invoices RENAME COLUMN paid_amount TO paid_amount_var;
    ALTER TABLE batch_invoices ADD COLUMN paid_amount NUMERIC(7, 2);
    UPDATE batch_invoices SET paid_amount_var = REPLACE(paid_amount_var, '$', '');
    UPDATE batch_invoices SET paid_amount_var = REPLACE(paid_amount_var, ',', '');
    UPDATE batch_invoices SET paid_amount = CAST(paid_amount_var AS numeric);
    ALTER TABLE batch_invoices DROP COLUMN paid_amount_var;

    ALTER TABLE batch_invoices RENAME COLUMN balance TO balance_var;
    ALTER TABLE batch_invoices ADD COLUMN balance NUMERIC(7, 2);
    UPDATE batch_invoices SET balance_var = REPLACE(balance_var, '$', '');
    UPDATE batch_invoices SET balance_var = REPLACE(balance_var, ',', '');
    UPDATE batch_invoices SET balance = CAST(balance_var AS numeric);
    ALTER TABLE batch_invoices DROP COLUMN balance_var;


    --  Weekly Inventory

    --          Drop all unnecessary columns that are already contained in frame_inventory

    ALTER TABLE batch_weekly_inventory DROP COLUMN manufacturer;
    ALTER TABLE batch_weekly_inventory DROP COLUMN brand;
    ALTER TABLE batch_weekly_inventory DROP COLUMN collection;
    ALTER TABLE batch_weekly_inventory DROP COLUMN model;
    ALTER TABLE batch_weekly_inventory DROP COLUMN color;
    ALTER TABLE batch_weekly_inventory DROP COLUMN color_code;
    ALTER TABLE batch_weekly_inventory DROP COLUMN eye;
    ALTER TABLE batch_weekly_inventory DROP COLUMN bridge;
    ALTER TABLE batch_weekly_inventory DROP COLUMN temple;
    ALTER TABLE batch_weekly_inventory DROP COLUMN description;
    ALTER TABLE batch_weekly_inventory DROP COLUMN upc;
    ALTER TABLE batch_weekly_inventory DROP COLUMN sku;
    ALTER TABLE batch_weekly_inventory DROP COLUMN retail;
    ALTER TABLE batch_weekly_inventory DROP COLUMN wholesale;

    --      Cast strings to their appropriate data types

    --      Some files have most of the columns as strings in quotes. We handle this by loading as varchar, 
    --          then trimming the quotes and converting later.


    ALTER TABLE batch_weekly_inventory RENAME COLUMN inventory_id TO inventory_id_str;
    UPDATE batch_weekly_inventory SET inventory_id_str = TRIM(BOTH '"' FROM inventory_id_str);
    UPDATE batch_weekly_inventory SET inventory_id_str = NULL WHERE inventory_id_str = '';
    ALTER TABLE batch_weekly_inventory ADD COLUMN inventory_id INTEGER;
    UPDATE batch_weekly_inventory SET inventory_id = inventory_id_str::INTEGER;
    ALTER TABLE batch_weekly_inventory DROP COLUMN inventory_id_str;

    ALTER TABLE batch_weekly_inventory RENAME COLUMN stock TO stock_str;
    UPDATE batch_weekly_inventory SET stock_str = TRIM(BOTH '"' FROM stock_str);
    UPDATE batch_weekly_inventory SET stock_str = NULL WHERE stock_str = '';
    ALTER TABLE batch_weekly_inventory ADD COLUMN stock SMALLINT;
    UPDATE batch_weekly_inventory SET stock = stock_str::SMALLINT;
    ALTER TABLE batch_weekly_inventory DROP COLUMN stock_str;

    ALTER TABLE batch_weekly_inventory RENAME COLUMN post_date TO post_date_source;
    ALTER TABLE batch_weekly_inventory ADD COLUMN post_date DATE;
    UPDATE batch_weekly_inventory SET post_date = CAST(CONCAT(LEFT(post_date_source, 4), 
                                            SUBSTRING(post_date_source, 6, 2),
                                            RIGHT(post_date_source, 2))
                                                    AS DATE);
    ALTER TABLE batch_weekly_inventory DROP COLUMN post_date_source;

    ALTER TABLE batch_weekly_inventory RENAME COLUMN post_date TO status_date;



/*
-----------------------------------------------------------------------------------------------------------------------
    1.2  STANDARDIZE BATCH
            
        Adjust naming and categories to standardize the varied spelling, etc

-----------------------------------------------------------------------------------------------------------------------
*/
        
    -- --------------------------------------------------------------------------------------------------------------------
    --   Create the tables
    -- --------------------------------------------------------------------------------------------------------------------

    --      These tables have been manually generated via spreadsheets.
    --      The origin data consists of every unique value for these field in thesource data.
    --      The standardized data was manually inputted.


    DROP TABLE IF EXISTS standardization_contactsmanufacturers;
    CREATE TABLE standardization_contactsmanufacturers (

        manufacturer_og VARCHAR,
        manufacturer_new VARCHAR
    );

    DROP TABLE IF EXISTS standardization_contactsmodels;
    CREATE TABLE standardization_contactsmodels (

        model_og VARCHAR,
        model_new VARCHAR,
        pack_size SMALLINT
    );
            
    DROP TABLE IF EXISTS standardization_framebrands;
    CREATE TABLE standardization_framebrands (

        brandname_og VARCHAR,
        brandname_new VARCHAR
    );

    DROP TABLE IF EXISTS standardization_framemanufacturers;
    CREATE TABLE standardization_framemanufacturers (

        manufacturer_og VARCHAR,
        manufacturer_new VARCHAR,
        brand VARCHAR
    );

    DROP TABLE IF EXISTS standardization_framemodels;
    CREATE TABLE standardization_framemodels (

        collection VARCHAR,
        brand_new VARCHAR,
        model_og VARCHAR,
        model_new VARCHAR,
        sun BOOLEAN
    );

    DROP TABLE IF EXISTS standardization_insuranceproviders;
    CREATE TABLE standardization_insuranceproviders (

        insuranceprovider_og VARCHAR,
        insuranceprovider_new VARCHAR
    );

    DROP TABLE IF EXISTS standardization_lenses;
    CREATE TABLE standardization_lenses (

        model_og VARCHAR,
        model_new VARCHAR,
        qty_per SMALLINT,
        tier VARCHAR,
        blf BOOLEAN DEFAULT FALSE,
        sun BOOLEAN DEFAULT FALSE,
        proprietary_rx BOOLEAN DEFAULT FALSE,
        code VARCHAR
    );

    DROP TABLE IF EXISTS standardization_otherproductsmodels;
    CREATE TABLE standardization_otherproductsmodels (

        model_og VARCHAR,
        model_new VARCHAR
    );
                
            
    -- --------------------------------------------------------------------------------------------------------------------
    --   Load the standardization data
    -- --------------------------------------------------------------------------------------------------------------------

        -- This function is declared at the top of this file

    PERFORM  load_standardization_file (file_name => 'standardization - Contacts-Manufacturers', 
                                            table_name => 'standardization_contactsmanufacturers');
                                            
    PERFORM  load_standardization_file (file_name => 'standardization - Contacts-Models', 
                                            table_name => 'standardization_contactsmodels');
                                            
    PERFORM  load_standardization_file (file_name => 'standardization - Frame-Brands', 
                                            table_name => 'standardization_framebrands');
                                            
    PERFORM  load_standardization_file (file_name => 'standardization - Frame-Manufacturers', 
                                            table_name => 'standardization_framemanufacturers');
                                            
    PERFORM  load_standardization_file (file_name => 'standardization - Frame-Models', 
                                            table_name => 'standardization_framemodels');
                                            
    PERFORM  load_standardization_file (file_name => 'standardization - Insurance-Providers', 
                                            table_name => 'standardization_insuranceproviders');
                                            
    PERFORM  load_standardization_file (file_name => 'standardization - Lenses', 
                                            table_name => 'standardization_lenses');
                                        
    PERFORM  load_standardization_file (file_name => 'standardization - OtherProducts-Models', 
                                            table_name => 'standardization_otherproductsmodels');


    -- --------------------------------------------------------------------------------------------------------------------
    --   Format manufacturer, brand, model, and service names, and descriptions
    -- --------------------------------------------------------------------------------------------------------------------

    --  This function is declared at the top of this file.

    PERFORM format_string (table_name => 'batch_frame_sales', column_name => 'location');

    PERFORM format_string (table_name => 'batch_ii_adhoc', column_name => 'description');

    PERFORM format_string (table_name => 'batch_ii_contacts', column_name => 'brand');
    PERFORM format_string (table_name => 'batch_ii_contacts', column_name => 'manufacturer');
    PERFORM format_string (table_name => 'batch_ii_contacts', column_name => 'model');
    PERFORM format_string (table_name => 'batch_ii_contacts', column_name => 'product_location');

    PERFORM format_string (table_name => 'batch_ii_glasses', column_name => 'brand');
    PERFORM format_string (table_name => 'batch_ii_glasses', column_name => 'manufacturer');
    PERFORM format_string (table_name => 'batch_ii_glasses', column_name => 'collection');
    PERFORM format_string (table_name => 'batch_ii_glasses', column_name => 'model');
    PERFORM format_string (table_name => 'batch_ii_glasses', column_name => 'product_category');
    PERFORM format_string (table_name => 'batch_ii_glasses', column_name => 'product_location');

    PERFORM format_string (table_name => 'batch_ii_other', column_name => 'description');

    PERFORM format_string (table_name => 'batch_ii_otherproducts', column_name => 'model');
    PERFORM format_string (table_name => 'batch_ii_otherproducts', column_name => 'product_category');
    PERFORM format_string (table_name => 'batch_ii_otherproducts', column_name => 'product_location');

    PERFORM format_string (table_name => 'batch_ii_services', column_name => 'description');

    PERFORM format_string (table_name => 'batch_weekly_inventory', column_name => 'location');

    PERFORM format_string (table_name => 'batch_invoices', column_name => 'insurance_name');
    PERFORM format_string (table_name => 'batch_invoices', column_name => 'insurance_type');
    PERFORM format_string (table_name => 'batch_invoices', column_name => 'location');
    PERFORM format_string (table_name => 'batch_invoices', column_name => 'payor_type');


    PERFORM format_string (table_name => 'contacts_inventory', column_name => 'category');
    PERFORM format_string (table_name => 'contacts_inventory', column_name => 'modality');
    PERFORM format_string (table_name => 'contacts_inventory', column_name => 'model');

    PERFORM format_string (table_name => 'frame_inventory', column_name => 'brand');
    PERFORM format_string (table_name => 'frame_inventory', column_name => 'collection');
    PERFORM format_string (table_name => 'frame_inventory', column_name => 'color');
    PERFORM format_string (table_name => 'frame_inventory', column_name => 'color_code');
    PERFORM format_string (table_name => 'frame_inventory', column_name => 'location');
    PERFORM format_string (table_name => 'frame_inventory', column_name => 'manufacturer');
    PERFORM format_string (table_name => 'frame_inventory', column_name => 'model');

    PERFORM format_string (table_name => 'framebrandcategory', column_name => 'brandname');
    PERFORM format_string (table_name => 'framebrandcategory', column_name => 'category_code');

    PERFORM format_string (table_name => 'framebrandcategory_key', column_name => 'category_code');

    
    PERFORM format_string (table_name => 'standardization_contactsmanufacturers', column_name => 'manufacturer_og');
    PERFORM format_string (table_name => 'standardization_contactsmanufacturers', column_name => 'manufacturer_new');

    PERFORM format_string (table_name => 'standardization_contactsmodels', column_name => 'model_og');
    PERFORM format_string (table_name => 'standardization_contactsmodels', column_name => 'model_new');

    PERFORM format_string (table_name => 'standardization_framebrands', column_name => 'brandname_og');
    PERFORM format_string (table_name => 'standardization_framebrands', column_name => 'brandname_new');

    PERFORM format_string (table_name => 'standardization_framemanufacturers', column_name => 'manufacturer_og');
    PERFORM format_string (table_name => 'standardization_framemanufacturers', column_name => 'manufacturer_new');
    PERFORM format_string (table_name => 'standardization_framemanufacturers', column_name => 'brand');

    PERFORM format_string (table_name => 'standardization_framemodels', column_name => 'brand_new');
    PERFORM format_string (table_name => 'standardization_framemodels', column_name => 'collection');
    PERFORM format_string (table_name => 'standardization_framemodels', column_name => 'model_og');
    PERFORM format_string (table_name => 'standardization_framemodels', column_name => 'model_new');

    PERFORM format_string (table_name => 'standardization_insuranceproviders', column_name => 'insuranceprovider_og');
    PERFORM format_string (table_name => 'standardization_insuranceproviders', column_name => 'insuranceprovider_new');

    PERFORM format_string (table_name => 'standardization_lenses', column_name => 'model_og');
    PERFORM format_string (table_name => 'standardization_lenses', column_name => 'model_new');
    PERFORM format_string (table_name => 'standardization_lenses', column_name => 'tier');

    PERFORM format_string (table_name => 'standardization_otherproductsmodels', column_name => 'model_og');
    PERFORM format_string (table_name => 'standardization_otherproductsmodels', column_name => 'model_new');


    -- --------------------------------------------------------------------------------------------------------------------
    -- Separate the invoice items for frames and lenses.
    -- --------------------------------------------------------------------------------------------------------------------

    --      *** DO NOT MOVE *** this step needs to happen after "Format string ..."
    --                                                  and before "Show, Then Rename Non-Matching Values"

    DROP TABLE IF EXISTS batch_ii_frames;
    CREATE TABLE batch_ii_frames AS TABLE batch_ii_glasses WITH NO DATA;

    INSERT INTO batch_ii_frames
    SELECT * FROM batch_ii_glasses
    WHERE product_category = 'eyeglass frames';


    DROP TABLE IF EXISTS batch_ii_lenses;
    CREATE TABLE batch_ii_lenses AS TABLE batch_ii_glasses WITH NO DATA;

    INSERT INTO batch_ii_lenses
    SELECT * FROM batch_ii_glasses
    WHERE product_category = 'eyeglass lenses'
        OR product_category = 'eyeglass lens treatments';
        

    DROP TABLE IF EXISTS batch_ii_glasses;
    ALTER TABLE batch_ii_frames DROP COLUMN product_category;


    -- --------------------------------------------------------------------------------------------------------------------
    --   Show, Then Rename Non-Matching Values
    -- --------------------------------------------------------------------------------------------------------------------

    --      MUST BE SHOWN BEFORE ACTUAL STANDARDIZATION	

        -- Contacts Manufacturers

    INSERT INTO batch_results
        SELECT 'Contacts Manufacturer Standardization Mismatch', manufacturer, FORMAT('count %s', COUNT(manufacturer))
        FROM batch_ii_contacts
        WHERE manufacturer NOT IN (SELECT manufacturer_og FROM standardization_contactsmanufacturers)
        GROUP BY manufacturer
        ORDER BY COUNT(manufacturer) DESC;

    UPDATE batch_ii_contacts 
    SET manufacturer = 'other'
    WHERE manufacturer NOT IN (SELECT manufacturer_og FROM standardization_contactsmanufacturers);

        -- Contacts Models

    INSERT INTO batch_results
        SELECT 'Contacts Model Standardization Mismatch', model, FORMAT('count %s', COUNT(model))
        FROM batch_ii_contacts
        WHERE model NOT IN (SELECT model_og FROM standardization_contactsmodels)
        GROUP BY model
        ORDER BY COUNT(model) DESC;

    UPDATE batch_ii_contacts 
    SET model = 'other'
    WHERE model NOT IN (SELECT model_og FROM standardization_contactsmodels);

        -- Frame Brands (Invoice Item)

    INSERT INTO batch_results
        SELECT 'Frame Brand (I-I) Standardization Mismatch', brand, FORMAT('count %s', COUNT(brand))
        FROM batch_ii_frames
        WHERE brand NOT IN (SELECT brandname_og FROM standardization_framebrands)
        GROUP BY brand
        ORDER BY COUNT(brand) DESC;

    UPDATE batch_ii_frames
    SET brand = 'other'
    WHERE brand NOT IN (SELECT brandname_og FROM standardization_framebrands);

        -- Frame Brands (Inventory)

    INSERT INTO batch_results
        SELECT 'Frame Brand (Inventory) Standardization Mismatch', brand, FORMAT('count %s', COUNT(brand))
        FROM frame_inventory
        WHERE brand NOT IN (SELECT brandname_og FROM standardization_framebrands)
        GROUP BY brand
        ORDER BY COUNT(brand) DESC;

    UPDATE frame_inventory
    SET brand = 'other'
    WHERE brand NOT IN (SELECT brandname_og FROM standardization_framebrands);

        -- Frame Manufacturers (Invoice Item)

    INSERT INTO batch_results
        SELECT 'Frame Manufacturer (I-I) Standardization Mismatch', manufacturer, FORMAT('count %s', COUNT(manufacturer))
        FROM batch_ii_frames
        WHERE manufacturer NOT IN (SELECT manufacturer_og FROM standardization_framemanufacturers)
        GROUP BY manufacturer
        ORDER BY COUNT(manufacturer) DESC;

    UPDATE batch_ii_frames 
    SET manufacturer = 'other'
    WHERE manufacturer NOT IN (SELECT manufacturer_og FROM standardization_framemanufacturers);

        -- Frame Manufacturers (Inventory)

    INSERT INTO batch_results
        SELECT 'Frame Manufacturer (Inventory) Standardization Mismatch', manufacturer, FORMAT('count %s', COUNT(manufacturer))
        FROM frame_inventory
        WHERE manufacturer NOT IN (SELECT manufacturer_og FROM standardization_framemanufacturers)
        GROUP BY manufacturer
        ORDER BY COUNT(manufacturer) DESC;

    UPDATE frame_inventory 
    SET manufacturer = 'other'
    WHERE manufacturer NOT IN (SELECT manufacturer_og FROM standardization_framemanufacturers);

        -- Frame Models (Invoice Items)     will be handled in second phase, after manufacturer and brand conversion
        -- Frame Models (Frame Inventory)     will be handled in second phase, after manufacturer and brand conversion

        -- Glasses Lenses

    INSERT INTO batch_results
        SELECT 'Glasses Lenses Standardization Mismatch', model, FORMAT('count %s', COUNT(model))
        FROM batch_ii_lenses
        WHERE model NOT IN (SELECT model_og FROM standardization_lenses)
        GROUP BY model
        ORDER BY COUNT(model) DESC;

    UPDATE batch_ii_lenses 
    SET model = 'other'
    WHERE model NOT IN (SELECT model_og FROM standardization_lenses);

        -- Insurance Providers

    INSERT INTO batch_results
        SELECT 'Insurance Provider Standardization Mismatch', insurance_name, FORMAT('count %s', COUNT(insurance_name))
        FROM batch_invoices
        WHERE insurance_name NOT IN (SELECT insuranceprovider_og FROM standardization_insuranceproviders)
        GROUP BY insurance_name
        ORDER BY COUNT(insurance_name) DESC;

    UPDATE batch_invoices 
    SET insurance_name = 'other'
    WHERE insurance_name NOT IN (SELECT insuranceprovider_og FROM standardization_insuranceproviders);

        -- Other Products Models

    INSERT INTO batch_results
        SELECT 'Other Products Models Standardization Mismatch', model, FORMAT('count %s', COUNT(model))
        FROM batch_ii_otherproducts
        WHERE model NOT IN (SELECT model_og FROM standardization_otherproductsmodels)
        GROUP BY model
        ORDER BY COUNT(model) DESC;

    UPDATE batch_ii_otherproducts 
    SET model = 'other'
    WHERE model NOT IN (SELECT model_og FROM standardization_otherproductsmodels);


    -- --------------------------------------------------------------------------------------------------------------------
    --   Standardize Source Data
    -- --------------------------------------------------------------------------------------------------------------------

    --          Merge Frame manufacturer, brand, collection, and model into key column
    --          This process makes it more efficient to show non-matches as well as standardizing model names.

    ALTER TABLE standardization_framemodels ADD COLUMN brand_model_key VARCHAR;

    UPDATE standardization_framemodels
    SET brand_model_key = CONCAT(brand_new, '-&&-', collection, '-&&-', model_og);


    --   Frame Inventory
    -- ---------------------------
        
        -- Standardize Frame Brand

    ALTER TABLE frame_inventory RENAME COLUMN brand TO brand_old;
    ALTER TABLE frame_inventory ADD COLUMN brand VARCHAR;

    UPDATE frame_inventory
    SET brand = s.brandname_new
    FROM standardization_framebrands s
    WHERE brand_old = s.brandname_og;

    ALTER TABLE frame_inventory DROP COLUMN brand_old;

    --          this leaves some frame brands blank. We ill fill this in with manufacturers

        -- Standardize Frame Manufacturer

    ALTER TABLE frame_inventory RENAME COLUMN manufacturer TO manufacturer_old;
    ALTER TABLE frame_inventory ADD COLUMN manufacturer VARCHAR;

    UPDATE frame_inventory
    SET manufacturer = s.manufacturer_new
    FROM standardization_framemanufacturers s
    WHERE frame_inventory.brand IS NOT NULL
        AND manufacturer_old = s.manufacturer_og;

    UPDATE frame_inventory
    SET manufacturer = s.manufacturer_new,
        brand = s.brand
    FROM standardization_framemanufacturers s
    WHERE frame_inventory.brand IS NULL
        AND manufacturer_old = s.manufacturer_og;

    ALTER TABLE frame_inventory DROP COLUMN manufacturer_old;

    --          Clean up any remaining uniedentified brand columns

    UPDATE frame_inventory
    SET brand = REGEXP_REPLACE(brand, '[@]', '')
    WHERE brand LIKE '@%';

        --  Standardize Frame Model

    --          Merge Frame manufacturer, brand, collection, and model into key column
    --          This process makes it more efficient to show non-matches as well as standardizing model names.

    ALTER TABLE frame_inventory ADD COLUMN brand_model_key VARCHAR;

    UPDATE frame_inventory
    SET brand_model_key = CONCAT(brand, '-&&-', collection, '-&&-', model);


    --      Show, Then Rename Non-Matching Frame Models (Inventory)
    --              This happens after brand is standardized

    INSERT INTO batch_results
        SELECT 'Frame Model (Inventory) Standardization Mismatch after Brand Standardization', 
                model, FORMAT('count %s', COUNT(model))
    FROM frame_inventory
    WHERE brand_model_key
        NOT IN (SELECT brand_model_key FROM standardization_framemodels)
    GROUP BY model, brand_model_key
    ORDER BY COUNT(model) DESC;

    UPDATE frame_inventory 
    SET model = 'other'
    WHERE model NOT IN (SELECT model_og FROM standardization_framemodels);

    --      standardize model using brand_model_key

    ALTER TABLE frame_inventory ADD COLUMN sun BOOLEAN; -- Add in column from the standardization table

    ALTER TABLE frame_inventory RENAME COLUMN model TO model_old;
    ALTER TABLE frame_inventory ADD COLUMN model VARCHAR;

    UPDATE frame_inventory
    SET model = s.model_new,
        sun = s.sun
    FROM standardization_framemodels s
    WHERE frame_inventory.brand_model_key = s.brand_model_key;

    ALTER TABLE frame_inventory DROP COLUMN model_old;

    --          Clean up columns that are no longer useful

    ALTER TABLE frame_inventory DROP COLUMN collection;
    ALTER TABLE frame_inventory DROP COLUMN brand_model_key;


    --   Frame Sales
    -- ---------------------------

    --      Diferentiate between start & end date for each segment.

    ALTER TABLE batch_frame_sales RENAME COLUMN post_date TO start_date;
    ALTER TABLE batch_frame_sales ADD COLUMN end_date DATE;

    UPDATE batch_frame_sales
    SET end_date = start_date + 6;


    --   Invoices
    -- ---------------------------
        
        -- Standardize Insurance provider name

    ALTER TABLE batch_invoices RENAME COLUMN insurance_name TO insurance_name_old;
    ALTER TABLE batch_invoices ADD COLUMN insurance_name VARCHAR;

    UPDATE batch_invoices
    SET insurance_name = s.insuranceprovider_new
    FROM standardization_insuranceproviders s
    WHERE insurance_name_old = s.insuranceprovider_og;

    ALTER TABLE batch_invoices DROP COLUMN insurance_name_old;


    --   Invoice Items - Contacts
    -- ---------------------------
        
        -- Standardize Manufacturer name

    ALTER TABLE batch_ii_contacts RENAME COLUMN manufacturer TO manufacturer_old;
    ALTER TABLE batch_ii_contacts ADD COLUMN manufacturer VARCHAR;

    UPDATE batch_ii_contacts
    SET manufacturer = manufacturer_old;

    UPDATE batch_ii_contacts
    SET manufacturer = s.manufacturer_new
    FROM standardization_contactsmanufacturers s
    WHERE manufacturer_old = s.manufacturer_og;

    ALTER TABLE batch_ii_contacts DROP COLUMN manufacturer_old;

        -- Standardize Contacts Model

            -- split model into name & pack size separately

    ALTER TABLE batch_ii_contacts RENAME COLUMN model TO model_old;
    ALTER TABLE batch_ii_contacts ADD COLUMN model VARCHAR;
    ALTER TABLE batch_ii_contacts ADD COLUMN pack_size SMALLINT;

    UPDATE batch_ii_contacts
    SET model = s.model_new,
        pack_size = s.pack_size
    FROM standardization_contactsmodels s
    WHERE model_old = s.model_og;

    ALTER TABLE batch_ii_contacts DROP COLUMN model_old;

    -- Drop unused columns

    ALTER TABLE batch_ii_contacts DROP COLUMN brand;


    --   Invoice Items - Frames
    -- ---------------------------

        -- Standardize Brand name

    ALTER TABLE batch_ii_frames RENAME COLUMN brand TO brand_old;
    ALTER TABLE batch_ii_frames ADD COLUMN brand VARCHAR;

    UPDATE batch_ii_frames
    SET brand = s.brandname_new
    FROM standardization_framebrands s
    WHERE brand_old = s.brandname_og;

    ALTER TABLE batch_ii_frames DROP COLUMN brand_old;

    --          this leaves some frame brands blank. We ill fill this in with manufacturers

        -- Standardize Manufacturer name

    ALTER TABLE batch_ii_frames RENAME COLUMN manufacturer TO manufacturer_old;
    ALTER TABLE batch_ii_frames ADD COLUMN manufacturer VARCHAR;

    UPDATE batch_ii_frames
    SET manufacturer = manufacturer_old;

    UPDATE batch_ii_frames
    SET manufacturer = s.manufacturer_new
    FROM standardization_framemanufacturers s
    WHERE batch_ii_frames.brand IS NOT NULL
        AND manufacturer_old = s.manufacturer_og;

    UPDATE batch_ii_frames
    SET manufacturer = s.manufacturer_new,
        brand = s.brand
    FROM standardization_framemanufacturers s
    WHERE batch_ii_frames.brand IS NULL
        AND manufacturer_old = s.manufacturer_og;

    ALTER TABLE batch_ii_frames DROP COLUMN manufacturer_old;

        -- Standardize Frame Model

    --          Merge Frame manufacturer, brand, collection, and model into key column
    --          This process makes it more efficient to show non-matches as well as standardizing model names.

    ALTER TABLE batch_ii_frames ADD COLUMN brand_model_key VARCHAR;

    UPDATE batch_ii_frames
    SET brand_model_key = CONCAT(brand, '-&&-', collection, '-&&-', model);

    --      Show, Then Rename Non-Matching Frame Models (Invoice Items)
    --              This happens after brand is standardized

    INSERT INTO batch_results
        SELECT 'Frame Model (I-I) Standardization Mismatch', model, FORMAT('count %s', COUNT(model)) 
        FROM batch_ii_frames
        WHERE brand_model_key
            NOT IN (SELECT brand_model_key FROM standardization_framemodels)
        GROUP BY model, brand_model_key
        ORDER BY COUNT(model) DESC;

    UPDATE batch_ii_frames 
    SET model = 'other'
    WHERE model NOT IN (SELECT model_og FROM standardization_framemodels);

    --      standardize using the brand_model_key

    ALTER TABLE batch_ii_frames ADD COLUMN sun BOOLEAN; -- Add in column from the standardization table

    ALTER TABLE batch_ii_frames RENAME COLUMN model TO model_old;
    ALTER TABLE batch_ii_frames ADD COLUMN model VARCHAR;

    UPDATE batch_ii_frames ii
    SET model = s.model_new,
        sun = s.sun
    FROM standardization_framemodels s
    WHERE ii.brand_model_key = s.brand_model_key;

    ALTER TABLE batch_ii_frames DROP COLUMN model_old;

    --          Make sure all frames have a HCPCS code attached

    UPDATE batch_ii_frames SET code = 'V2020';

    --          Clean up columns that are no longer useful

    ALTER TABLE batch_ii_frames DROP COLUMN collection;
    ALTER TABLE batch_ii_frames DROP COLUMN brand_model_key;


    --   Invoice Items - Lenses
    -- ---------------------------

    --      (Standardization and Conversion are handled together in one step here)

    --  Add in columns from the standardization table

    ALTER TABLE batch_ii_lenses ADD COLUMN qty_per VARCHAR;
    ALTER TABLE batch_ii_lenses ADD COLUMN tier VARCHAR;
    ALTER TABLE batch_ii_lenses ADD COLUMN blf BOOLEAN;
    ALTER TABLE batch_ii_lenses ADD COLUMN sun BOOLEAN;
    ALTER TABLE batch_ii_lenses ADD COLUMN proprietary_rx BOOLEAN;

        -- Standardize Model

    ALTER TABLE batch_ii_lenses RENAME COLUMN model TO model_old;
    ALTER TABLE batch_ii_lenses ADD COLUMN model VARCHAR;

    UPDATE batch_ii_lenses
    SET model = s.model_new,
        qty_per = s.qty_per,
        tier = s.tier,
        blf = s.blf,
        sun = s.sun,
        proprietary_rx = s.proprietary_rx,
        code = s.code                           -- overwrites the previous code values, which were frequenty incorrect
    FROM standardization_lenses s
    WHERE model_old = s.model_og;

    ALTER TABLE batch_ii_lenses DROP COLUMN model_old;

    --  Drop columns that are no longer needed.

    ALTER TABLE batch_ii_lenses DROP COLUMN brand;
    ALTER TABLE batch_ii_lenses DROP COLUMN manufacturer;


    --   Invoice Items - Other Products
    -- ---------------------------

        -- Standardize Model

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN model TO model_old;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN model VARCHAR;

    UPDATE batch_ii_otherproducts
    SET model = s.model_new
    FROM standardization_otherproductsmodels s
    WHERE model_old = s.model_og;

    ALTER TABLE batch_ii_otherproducts DROP COLUMN model_old;


    -- --------------------------------------------------------------------------------------------------------------------
    --   Clean up filled in brand columns
    -- --------------------------------------------------------------------------------------------------------------------

    UPDATE batch_ii_frames
    SET brand = frame_inventory.brand
    FROM frame_inventory
    WHERE batch_ii_frames.brand LIKE '@%'
        AND frame_inventory.manufacturer = REGEXP_REPLACE(batch_ii_frames.brand, '[@]', '')
        AND batch_ii_frames.model = frame_inventory.model;

    UPDATE batch_ii_frames
    SET brand = REGEXP_REPLACE(brand, '[@]', '')
    WHERE brand LIKE '@%';


    -- --------------------------------------------------------------------------------------------------------------------
    --   Remove codes that are not medical related
    -- --------------------------------------------------------------------------------------------------------------------
        
        -- This function is declared at the top of this file

    PERFORM standardize_codes (table_name => 'batch_ii_adhoc', column_name => 'code');
    PERFORM standardize_codes (table_name => 'batch_ii_contacts', column_name => 'code');
    PERFORM standardize_codes (table_name => 'batch_ii_frames', column_name => 'code');
    PERFORM standardize_codes (table_name => 'batch_ii_lenses', column_name => 'code');
    PERFORM standardize_codes (table_name => 'batch_ii_other', column_name => 'code');
    PERFORM standardize_codes (table_name => 'batch_ii_otherproducts', column_name => 'code');
    PERFORM standardize_codes (table_name => 'batch_ii_services', column_name => 'code');


/*
-----------------------------------------------------------------------------------------------------------------------
    1.3  CONVERT BATCH
            
        Convert the data to remove all references to its source.

-----------------------------------------------------------------------------------------------------------------------
*/
        
    -- --------------------------------------------------------------------------------------------------------------------
    --   Create the tables
    -- --------------------------------------------------------------------------------------------------------------------

    -- STATIC CONVERSION TABLES

    --      These conversion tables have been manually created and are loaded from CSV data.
    --      They will be entirely refreshed/replaced at every batch.

    DROP TABLE IF EXISTS conversion_contactsmanufacturers;
    CREATE TABLE conversion_contactsmanufacturers (

        manufacturer_og VARCHAR,
        manufacturer_new VARCHAR
    );

    DROP TABLE IF EXISTS conversion_contactsmodels;
    CREATE TABLE conversion_contactsmodels (

        model_og VARCHAR,
        model_new VARCHAR,
        code VARCHAR
    );
                
    DROP TABLE IF EXISTS conversion_employees;
    CREATE TABLE conversion_employees (

        employee_name_og VARCHAR,
        employee_name_new VARCHAR,
        category VARCHAR,
        employee_id_og INTEGER,
        employee_id_new INTEGER,
        id_og INTEGER,
        provider_id_og INTEGER,
        provider_id_new INTEGER
    );
            
    DROP TABLE IF EXISTS conversion_framebrands;
    CREATE TABLE conversion_framebrands (

        brandname_og VARCHAR,
        brandname_new VARCHAR
    );

    DROP TABLE IF EXISTS conversion_framemanufacturers;
    CREATE TABLE conversion_framemanufacturers (

        manufacturer_og VARCHAR,
        manufacturer_new VARCHAR
    );
                
    DROP TABLE IF EXISTS conversion_insuranceproviders;
    CREATE TABLE conversion_insuranceproviders (

        insuranceprovider_og VARCHAR,
        insuranceprovider_new VARCHAR
    );

    DROP TABLE IF EXISTS conversion_locations;
    CREATE TABLE conversion_locations (

        location_og VARCHAR,
        location_new VARCHAR
    );
            
    DROP TABLE IF EXISTS conversion_otherproductsmodels;
    CREATE TABLE conversion_otherproductsmodels (

        model_og VARCHAR,
        model_new VARCHAR
    );
                
    DROP TABLE IF EXISTS conversion_proprietary;
    CREATE TABLE conversion_proprietary (

        proprietary_og VARCHAR,
        proprietary_new VARCHAR
    );
        

    --  DYNAMIC CONVERSION TABLES
    --      These conversion tables are filled dynamically based on the information within each batch.
    --      They are NOT refreshed or replaced for each batch.

    CREATE TABLE IF NOT EXISTS conversion_inventoryid (

        id_og INTEGER PRIMARY KEY,
        id_new INTEGER UNIQUE
    );
            
    CREATE TABLE IF NOT EXISTS conversion_invoiceid (

        id_og INTEGER PRIMARY KEY,
        id_new INTEGER UNIQUE
    );

    CREATE TABLE IF NOT EXISTS conversion_invoiceitemid (

        id_og INTEGER PRIMARY KEY,
        id_new INTEGER UNIQUE
    );
            
    CREATE TABLE IF NOT EXISTS conversion_patientid (

        id_og INTEGER PRIMARY KEY,
        id_new INTEGER UNIQUE
    );
            
            
    -- --------------------------------------------------------------------------------------------------------------------
    --   Load the conversion data
    -- --------------------------------------------------------------------------------------------------------------------

    -- This function is declared at the top of this document.

    PERFORM load_conversion_file (file_name => 'Conversion - Contacts-Manufacturers', 
                                            table_name => 'conversion_contactsmanufacturers');
                                            
    PERFORM load_conversion_file (file_name => 'Conversion - Contacts-Models', 
                                            table_name => 'conversion_contactsmodels');
                                            
    PERFORM load_conversion_file (file_name => 'Conversion - Frame-Brands', 
                                            table_name => 'conversion_framebrands');
                                            
    PERFORM load_conversion_file (file_name => 'Conversion - Frame-Manufacturers', 
                                            table_name => 'conversion_framemanufacturers');
                                            
    PERFORM load_conversion_file (file_name => 'Conversion - Employees', 
                                            table_name => 'conversion_employees');
                                            
    PERFORM load_conversion_file (file_name => 'Conversion - Insurance-Providers', 
                                            table_name => 'conversion_insuranceproviders');
                                            
    PERFORM load_conversion_file (file_name => 'Conversion - Locations', 
                                            table_name => 'conversion_locations');

    PERFORM load_conversion_file (file_name => 'Conversion - OtherProducts-Models', 
                                            table_name => 'conversion_otherproductsmodels');

    PERFORM load_conversion_file (file_name => 'Conversion - Proprietary', 
                                            table_name => 'conversion_proprietary');


    -- --------------------------------------------------------------------------------------------------------------------
    --  Create the new frame_sales, invoice, patient, and inventory IDs
    -- --------------------------------------------------------------------------------------------------------------------

    /*
    -- Fully reset the dynamic conversion tables

    DROP SEQUENCE IF EXISTS inventory_id_seq;
    DROP SEQUENCE IF EXISTS invoice_id_seq;
    DROP SEQUENCE IF EXISTS invoiceitem_id_seq;
    DROP SEQUENCE IF EXISTS patient_id_seq;

    DROP TABLE IF EXISTS conversion_inventoryid;
    DROP TABLE IF EXISTS conversion_invoiceid;
    DROP TABLE IF EXISTS conversion_invoiceitemid;
    DROP TABLE IF EXISTS conversion_patientid;
    */


    CREATE SEQUENCE IF NOT EXISTS framesale_id_seq
    START 82723
    INCREMENT BY 3;

    ALTER TABLE batch_frame_sales ADD COLUMN framesale_id INTEGER;

    UPDATE batch_frame_sales
    SET framesale_id = nextval('framesale_id_seq')
    WHERE framesale_id IS NULL;


    CREATE SEQUENCE IF NOT EXISTS inventory_id_seq
    START 13741
    INCREMENT BY 5;

    INSERT INTO conversion_inventoryid (id_og)
    SELECT DISTINCT inventory_id FROM frame_inventory
    WHERE inventory_id NOT IN (SELECT id_og FROM conversion_inventoryid);

    UPDATE conversion_inventoryid
    SET id_new = nextval('inventory_id_seq')
    WHERE id_new IS NULL;


    CREATE SEQUENCE IF NOT EXISTS invoice_id_seq
    START 2937147
    INCREMENT BY 7;

    INSERT INTO conversion_invoiceid (id_og)
    SELECT DISTINCT invoice_id FROM batch_invoices
    WHERE invoice_id NOT IN (SELECT id_og FROM conversion_invoiceid);

    UPDATE conversion_invoiceid
    SET id_new = nextval('invoice_id_seq')
    WHERE id_new IS NULL;


    CREATE SEQUENCE IF NOT EXISTS invoiceitem_id_seq
    START 1028393
    INCREMENT BY 11;

    INSERT INTO conversion_invoiceitemid (id_og)
    SELECT DISTINCT invoiceitem_id FROM batch_ii_adhoc
    WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

    INSERT INTO conversion_invoiceitemid (id_og)
    SELECT DISTINCT invoiceitem_id FROM batch_ii_contacts
    WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

    INSERT INTO conversion_invoiceitemid (id_og)
    SELECT DISTINCT invoiceitem_id FROM batch_ii_frames
    WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

    INSERT INTO conversion_invoiceitemid (id_og)
    SELECT DISTINCT invoiceitem_id FROM batch_ii_lenses
    WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

    INSERT INTO conversion_invoiceitemid (id_og)
    SELECT DISTINCT invoiceitem_id FROM batch_ii_other
    WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

    INSERT INTO conversion_invoiceitemid (id_og)
    SELECT DISTINCT invoiceitem_id FROM batch_ii_otherproducts
    WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

    INSERT INTO conversion_invoiceitemid (id_og)
    SELECT DISTINCT invoiceitem_id FROM batch_ii_services
    WHERE invoiceitem_id NOT IN (SELECT id_og FROM conversion_invoiceitemid);

    UPDATE conversion_invoiceitemid
    SET id_new = nextval('invoiceitem_id_seq')
    WHERE id_new IS NULL;

            
    CREATE SEQUENCE IF NOT EXISTS patient_id_seq
    START 293624
    INCREMENT BY 13;

    INSERT INTO conversion_patientid (id_og)
    SELECT DISTINCT patient_id FROM batch_invoices
    WHERE patient_id IS NOT NULL
        AND patient_id NOT IN (SELECT id_og FROM conversion_patientid);

    UPDATE conversion_patientid
    SET id_new = nextval('patient_id_seq')
    WHERE id_new IS NULL;


    CREATE SEQUENCE IF NOT EXISTS weeklyinventory_id_seq
    START 1
    INCREMENT BY 1;

    ALTER TABLE batch_weekly_inventory ADD COLUMN weeklyinventory_id INTEGER;

    UPDATE batch_weekly_inventory
    SET weeklyinventory_id = nextval('weeklyinventory_id_seq')
    WHERE weeklyinventory_id IS NULL;



    --      Update the Employees & Providers tables with the new patient conversions

    ALTER TABLE conversion_employees ADD COLUMN IF NOT EXISTS id_new INTEGER;

    INSERT INTO conversion_patientid (id_og)
    SELECT DISTINCT conversion_employees.id_og FROM conversion_employees
    WHERE conversion_employees.id_og NOT IN (SELECT id_og FROM conversion_patientid);

    UPDATE conversion_patientid
    SET id_new = nextval('patient_id_seq')
    WHERE id_new IS NULL;

    UPDATE conversion_employees
    SET id_new = conversion_patientid.id_new
    FROM conversion_patientid
    WHERE conversion_employees.id_og = conversion_patientid.id_og;


    -- Leave the senquences in case we need to add more rows to the source data.


    -- --------------------------------------------------------------------------------------------------------------------
    --   Format conversion tables
    -- --------------------------------------------------------------------------------------------------------------------

    PERFORM format_string (table_name => 'conversion_contactsmanufacturers', column_name => 'manufacturer_og');
    PERFORM format_string (table_name => 'conversion_contactsmanufacturers', column_name => 'manufacturer_new');

    PERFORM format_string (table_name => 'conversion_contactsmodels', column_name => 'model_og');
    PERFORM format_string (table_name => 'conversion_contactsmodels', column_name => 'model_new');

    PERFORM format_string (table_name => 'conversion_framebrands', column_name => 'brandname_og');
    PERFORM format_string (table_name => 'conversion_framebrands', column_name => 'brandname_new');

    PERFORM format_string (table_name => 'conversion_framemanufacturers', column_name => 'manufacturer_og');
    PERFORM format_string (table_name => 'conversion_framemanufacturers', column_name => 'manufacturer_new');

    PERFORM format_string (table_name => 'conversion_insuranceproviders', column_name => 'insuranceprovider_og');
    PERFORM format_string (table_name => 'conversion_insuranceproviders', column_name => 'insuranceprovider_new');

    PERFORM format_string (table_name => 'conversion_locations', column_name => 'location_og');
    PERFORM format_string (table_name => 'conversion_locations', column_name => 'location_new');

    PERFORM format_string (table_name => 'conversion_otherproductsmodels', column_name => 'model_og');
    PERFORM format_string (table_name => 'conversion_otherproductsmodels', column_name => 'model_new');

    PERFORM format_string (table_name => 'conversion_proprietary', column_name => 'proprietary_og');
    PERFORM format_string (table_name => 'conversion_proprietary', column_name => 'proprietary_new');


    -- --------------------------------------------------------------------------------------------------------------------
    --   Convert Source Data
    -- --------------------------------------------------------------------------------------------------------------------
        
        
    --   Contacts Inventory
    -- ---------------------------

        -- Convert Inventory ID

        ALTER TABLE contacts_inventory ADD COLUMN inventory_id INTEGER;

        UPDATE contacts_inventory
        SET inventory_id = nextval('inventory_id_seq');


    --   Frame Inventory
    -- ---------------------------
        
        -- Convert Location

    ALTER TABLE frame_inventory RENAME COLUMN location TO location_old;
    ALTER TABLE frame_inventory ADD COLUMN location VARCHAR;

    UPDATE frame_inventory
    SET location = c.location_new
    FROM conversion_locations c
    WHERE location_old = c.location_og;

    ALTER TABLE frame_inventory DROP COLUMN location_old;

        -- Convert Frame Brand

    --          no need to convert inventory frame brands, as those have already been manually converted

        -- Convert Frame Manufacturer

    ALTER TABLE frame_inventory RENAME COLUMN manufacturer TO manufacturer_old;
    ALTER TABLE frame_inventory ADD COLUMN manufacturer VARCHAR;

    UPDATE frame_inventory
    SET manufacturer = c.manufacturer_new
    FROM conversion_framemanufacturers c
    WHERE manufacturer_old = c.manufacturer_og;

    ALTER TABLE frame_inventory DROP COLUMN manufacturer_old;

        -- Convert Inventory ID

    ALTER TABLE frame_inventory RENAME COLUMN inventory_id TO id_old;
    ALTER TABLE frame_inventory ADD COLUMN inventory_id INTEGER;

    UPDATE frame_inventory
    SET inventory_id = c.id_new
    FROM conversion_inventoryid c
    WHERE id_old = c.id_og;

    ALTER TABLE frame_inventory DROP COLUMN id_old;


    --   Frame Sales
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_frame_sales
    SET start_date = start_date - c.date_diff,
        end_date = end_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Location

    ALTER TABLE batch_frame_sales RENAME COLUMN location TO location_old;
    ALTER TABLE batch_frame_sales ADD COLUMN location VARCHAR;

    UPDATE batch_frame_sales
    SET location = c.location_new
    FROM conversion_locations c
    WHERE location_old = c.location_og;

    ALTER TABLE batch_frame_sales DROP COLUMN location_old;

        -- Convert Inventory ID

    ALTER TABLE batch_frame_sales RENAME COLUMN inventory_id TO inventory_id_old;
    ALTER TABLE batch_frame_sales ADD COLUMN inventory_id INTEGER;

    UPDATE batch_frame_sales
    SET inventory_id = c.id_new
    FROM conversion_inventoryid c
    WHERE inventory_id_old = c.id_og;

    ALTER TABLE batch_frame_sales DROP COLUMN inventory_id_old;


    --   Invoices
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_invoices
    SET service_date = service_date - c.date_diff,
        pt_dob = pt_dob - c.date_diff
    FROM conversion_dates c;

        -- Convert Insurance provider name

    ALTER TABLE batch_invoices RENAME COLUMN insurance_name TO insurance_name_old;
    ALTER TABLE batch_invoices ADD COLUMN insurance_name VARCHAR;

    UPDATE batch_invoices
    SET insurance_name = c.insuranceprovider_new
    FROM conversion_insuranceproviders c
    WHERE insurance_name_old = c.insuranceprovider_og;

    ALTER TABLE batch_invoices DROP COLUMN insurance_name_old;

        -- Convert Location name

    ALTER TABLE batch_invoices RENAME COLUMN location TO location_old;
    ALTER TABLE batch_invoices ADD COLUMN location VARCHAR;

    UPDATE batch_invoices
    SET location = c.location_new
    FROM conversion_locations c
    WHERE location_old = c.location_og;

    ALTER TABLE batch_invoices DROP COLUMN location_old;

        -- Convert Invoice ID

    ALTER TABLE batch_invoices RENAME COLUMN invoice_id TO invoice_id_old;
    ALTER TABLE batch_invoices ADD COLUMN invoice_id BIGINT;

    UPDATE batch_invoices
    SET invoice_id = c.id_new
    FROM conversion_invoiceid c
    WHERE invoice_id_old = c.id_og;

    ALTER TABLE batch_invoices DROP COLUMN invoice_id_old;

        -- Convert Patient ID

    ALTER TABLE batch_invoices RENAME COLUMN patient_id TO patient_id_old;
    ALTER TABLE batch_invoices ADD COLUMN patient_id BIGINT;

    UPDATE batch_invoices
    SET patient_id = c.id_new
    FROM conversion_patientid c
    WHERE patient_id_old = c.id_og;

    ALTER TABLE batch_invoices DROP COLUMN patient_id_old;

        -- Convert Provider ID

    ALTER TABLE batch_invoices RENAME COLUMN provider_id TO provider_id_old;
    ALTER TABLE batch_invoices ADD COLUMN provider_id INTEGER;

    UPDATE batch_invoices
    SET provider_id = c.provider_id_new
    FROM conversion_employees c
    WHERE provider_id_old = c.provider_id_og;

    ALTER TABLE batch_invoices DROP COLUMN provider_id_old;


    --   Invoice Items - Adhoc
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_ii_adhoc
    SET post_date = post_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Invoice Item ID

    ALTER TABLE batch_ii_adhoc RENAME COLUMN invoiceitem_id TO ii_id_old;
    ALTER TABLE batch_ii_adhoc ADD COLUMN ii_id BIGINT;

    UPDATE batch_ii_adhoc
    SET ii_id = c.id_new
    FROM conversion_invoiceitemid c
    WHERE ii_id_old = c.id_og;

    ALTER TABLE batch_ii_adhoc DROP COLUMN ii_id_old;

        -- Convert Invoice ID

    ALTER TABLE batch_ii_adhoc RENAME COLUMN invoice_id TO invoice_id_old;
    ALTER TABLE batch_ii_adhoc ADD COLUMN invoice_id BIGINT;

    UPDATE batch_ii_adhoc
    SET invoice_id = c.id_new
    FROM conversion_invoiceid c
    WHERE invoice_id_old = c.id_og;

    ALTER TABLE batch_ii_adhoc DROP COLUMN invoice_id_old;

        -- Convert Employee ID

    ALTER TABLE batch_ii_adhoc RENAME COLUMN employee_id TO employee_id_old;
    ALTER TABLE batch_ii_adhoc ADD COLUMN employee_id INTEGER;

    UPDATE batch_ii_adhoc
    SET employee_id = c.employee_id_new
    FROM conversion_employees c
    WHERE employee_id_old = c.employee_id_og;

    ALTER TABLE batch_ii_adhoc DROP COLUMN employee_id_old;


    --   Invoice Items - Contacts
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_ii_contacts
    SET post_date = post_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Invoice Item ID

    ALTER TABLE batch_ii_contacts RENAME COLUMN invoiceitem_id TO ii_id_old;
    ALTER TABLE batch_ii_contacts ADD COLUMN ii_id BIGINT;

    UPDATE batch_ii_contacts
    SET ii_id = c.id_new
    FROM conversion_invoiceitemid c
    WHERE ii_id_old = c.id_og;

    ALTER TABLE batch_ii_contacts DROP COLUMN ii_id_old;

        -- Convert Invoice ID

    ALTER TABLE batch_ii_contacts RENAME COLUMN invoice_id TO invoice_id_old;
    ALTER TABLE batch_ii_contacts ADD COLUMN invoice_id BIGINT;

    UPDATE batch_ii_contacts
    SET invoice_id = c.id_new
    FROM conversion_invoiceid c
    WHERE invoice_id_old = c.id_og;

    ALTER TABLE batch_ii_contacts DROP COLUMN invoice_id_old;

        -- Convert Employee ID

    ALTER TABLE batch_ii_contacts RENAME COLUMN employee_id TO employee_id_old;
    ALTER TABLE batch_ii_contacts ADD COLUMN employee_id INTEGER;

    UPDATE batch_ii_contacts
    SET employee_id = c.employee_id_new
    FROM conversion_employees c
    WHERE employee_id_old = c.employee_id_og;

    ALTER TABLE batch_ii_contacts DROP COLUMN employee_id_old;

        -- Convert Product Location name

    ALTER TABLE batch_ii_contacts RENAME COLUMN product_location TO product_location_old;
    ALTER TABLE batch_ii_contacts ADD COLUMN product_location VARCHAR;

    UPDATE batch_ii_contacts
    SET product_location = c.location_new
    FROM conversion_locations c
    WHERE product_location_old = c.location_og;

    ALTER TABLE batch_ii_contacts DROP COLUMN product_location_old;

        -- Convert Manufacturer name

    ALTER TABLE batch_ii_contacts RENAME COLUMN manufacturer TO manufacturer_old;
    ALTER TABLE batch_ii_contacts ADD COLUMN manufacturer VARCHAR;

    UPDATE batch_ii_contacts
    SET manufacturer = manufacturer_old;

    UPDATE batch_ii_contacts
    SET manufacturer = c.manufacturer_new
    FROM conversion_contactsmanufacturers c
    WHERE manufacturer_old = c.manufacturer_og;

    ALTER TABLE batch_ii_contacts DROP COLUMN manufacturer_old;

        -- Convert Model

    ALTER TABLE batch_ii_contacts RENAME COLUMN model TO model_old;
    ALTER TABLE batch_ii_contacts ADD COLUMN model VARCHAR;

    UPDATE batch_ii_contacts
    SET model = c.model_new,
        code = c.code             -- Use model info to overwrite HCPCS codes, which were sometimes incorrect
    FROM conversion_contactsmodels c
    WHERE model_old = c.model_og;

    ALTER TABLE batch_ii_contacts DROP COLUMN model_old;


    --   Invoice Items - Frames
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_ii_frames
    SET post_date = post_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Invoice Item ID

    ALTER TABLE batch_ii_frames RENAME COLUMN invoiceitem_id TO ii_id_old;
    ALTER TABLE batch_ii_frames ADD COLUMN ii_id BIGINT;

    UPDATE batch_ii_frames
    SET ii_id = c.id_new
    FROM conversion_invoiceitemid c
    WHERE ii_id_old = c.id_og;

    ALTER TABLE batch_ii_frames DROP COLUMN ii_id_old;

        -- Convert Product Location

    ALTER TABLE batch_ii_frames RENAME COLUMN product_location TO location_old;
    ALTER TABLE batch_ii_frames ADD COLUMN product_location VARCHAR;

    UPDATE batch_ii_frames
    SET product_location = c.location_new
    FROM conversion_locations c
    WHERE location_old = c.location_og;

    ALTER TABLE batch_ii_frames DROP COLUMN location_old;

        -- Convert Invoice ID

    ALTER TABLE batch_ii_frames RENAME COLUMN invoice_id TO invoice_id_old;
    ALTER TABLE batch_ii_frames ADD COLUMN invoice_id BIGINT;

    UPDATE batch_ii_frames
    SET invoice_id = c.id_new
    FROM conversion_invoiceid c
    WHERE invoice_id_old = c.id_og;

    ALTER TABLE batch_ii_frames DROP COLUMN invoice_id_old;

        -- Convert Employee ID

    ALTER TABLE batch_ii_frames RENAME COLUMN employee_id TO employee_id_old;
    ALTER TABLE batch_ii_frames ADD COLUMN employee_id INTEGER;

    UPDATE batch_ii_frames
    SET employee_id = c.employee_id_new
    FROM conversion_employees c
    WHERE employee_id_old = c.employee_id_og;

    ALTER TABLE batch_ii_frames DROP COLUMN employee_id_old;

        -- Convert Manufacturer name

    ALTER TABLE batch_ii_frames RENAME COLUMN manufacturer TO manufacturer_old;
    ALTER TABLE batch_ii_frames ADD COLUMN manufacturer VARCHAR;

    UPDATE batch_ii_frames
    SET manufacturer = manufacturer_old;

    UPDATE batch_ii_frames
    SET manufacturer = c.manufacturer_new
    FROM conversion_framemanufacturers c
    WHERE manufacturer_old = c.manufacturer_og;

    ALTER TABLE batch_ii_frames DROP COLUMN manufacturer_old;

        -- Convert Brand name

    ALTER TABLE batch_ii_frames RENAME COLUMN brand TO brand_old;
    ALTER TABLE batch_ii_frames ADD COLUMN brand VARCHAR;

    UPDATE batch_ii_frames
    SET brand = c.brandname_new
    FROM conversion_framebrands c
    WHERE brand_old = c.brandname_og;

    ALTER TABLE batch_ii_frames DROP COLUMN brand_old;


    --   Invoice Items - Lenses
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_ii_lenses
    SET post_date = post_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Invoice Item ID

    ALTER TABLE batch_ii_lenses RENAME COLUMN invoiceitem_id TO ii_id_old;
    ALTER TABLE batch_ii_lenses ADD COLUMN ii_id BIGINT;

    UPDATE batch_ii_lenses
    SET ii_id = c.id_new
    FROM conversion_invoiceitemid c
    WHERE ii_id_old = c.id_og;

    ALTER TABLE batch_ii_lenses DROP COLUMN ii_id_old;

        -- Convert Product Location

    ALTER TABLE batch_ii_lenses RENAME COLUMN product_location TO location_old;
    ALTER TABLE batch_ii_lenses ADD COLUMN product_location VARCHAR;

    UPDATE batch_ii_lenses
    SET product_location = c.location_new
    FROM conversion_locations c
    WHERE location_old = c.location_og;

    ALTER TABLE batch_ii_lenses DROP COLUMN location_old;

        -- Convert Invoice ID

    ALTER TABLE batch_ii_lenses RENAME COLUMN invoice_id TO invoice_id_old;
    ALTER TABLE batch_ii_lenses ADD COLUMN invoice_id BIGINT;

    UPDATE batch_ii_lenses
    SET invoice_id = c.id_new
    FROM conversion_invoiceid c
    WHERE invoice_id_old = c.id_og;

    ALTER TABLE batch_ii_lenses DROP COLUMN invoice_id_old;

        -- Convert Employee ID

    ALTER TABLE batch_ii_lenses RENAME COLUMN employee_id TO employee_id_old;
    ALTER TABLE batch_ii_lenses ADD COLUMN employee_id INTEGER;

    UPDATE batch_ii_lenses
    SET employee_id = c.employee_id_new
    FROM conversion_employees c
    WHERE employee_id_old = c.employee_id_og;

    ALTER TABLE batch_ii_lenses DROP COLUMN employee_id_old;

        -- (Conversion for model & related columns is combined with standardization in the standardization section)


    --   Invoice Items - Other
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_ii_other
    SET post_date = post_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Invoice Item ID

    ALTER TABLE batch_ii_other RENAME COLUMN invoiceitem_id TO ii_id_old;
    ALTER TABLE batch_ii_other ADD COLUMN ii_id BIGINT;

    UPDATE batch_ii_other
    SET ii_id = c.id_new
    FROM conversion_invoiceitemid c
    WHERE ii_id_old = c.id_og;

    ALTER TABLE batch_ii_other DROP COLUMN ii_id_old;

        -- Convert Invoice ID

    ALTER TABLE batch_ii_other RENAME COLUMN invoice_id TO invoice_id_old;
    ALTER TABLE batch_ii_other ADD COLUMN invoice_id BIGINT;

    UPDATE batch_ii_other
    SET invoice_id = c.id_new
    FROM conversion_invoiceid c
    WHERE invoice_id_old = c.id_og;

    ALTER TABLE batch_ii_other DROP COLUMN invoice_id_old;

        -- Convert Employee ID

    ALTER TABLE batch_ii_other RENAME COLUMN employee_id TO employee_id_old;
    ALTER TABLE batch_ii_other ADD COLUMN employee_id INTEGER;

    UPDATE batch_ii_other
    SET employee_id = c.employee_id_new
    FROM conversion_employees c
    WHERE employee_id_old = c.employee_id_og;

    ALTER TABLE batch_ii_other DROP COLUMN employee_id_old;


    --   Invoice Items - Other Products
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_ii_otherproducts
    SET post_date = post_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Invoice Item ID

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN invoiceitem_id TO ii_id_old;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN ii_id BIGINT;

    UPDATE batch_ii_otherproducts
    SET ii_id = c.id_new
    FROM conversion_invoiceitemid c
    WHERE ii_id_old = c.id_og;

    ALTER TABLE batch_ii_otherproducts DROP COLUMN ii_id_old;

        -- Convert Invoice ID

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN invoice_id TO invoice_id_old;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN invoice_id BIGINT;

    UPDATE batch_ii_otherproducts
    SET invoice_id = c.id_new
    FROM conversion_invoiceid c
    WHERE invoice_id_old = c.id_og;

    ALTER TABLE batch_ii_otherproducts DROP COLUMN invoice_id_old;

        -- Convert Employee ID

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN employee_id TO employee_id_old;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN employee_id INTEGER;

    UPDATE batch_ii_otherproducts
    SET employee_id = c.employee_id_new
    FROM conversion_employees c
    WHERE employee_id_old = c.employee_id_og;

    ALTER TABLE batch_ii_otherproducts DROP COLUMN employee_id_old;

        -- Convert Product Location name

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN product_location TO product_location_old;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN product_location VARCHAR;

    UPDATE batch_ii_otherproducts
    SET product_location = c.location_new
    FROM conversion_locations c
    WHERE product_location_old = c.location_og;

    ALTER TABLE batch_ii_otherproducts DROP COLUMN product_location_old;

        -- Convert Model

    ALTER TABLE batch_ii_otherproducts RENAME COLUMN model TO model_old;
    ALTER TABLE batch_ii_otherproducts ADD COLUMN model VARCHAR;

    UPDATE batch_ii_otherproducts
    SET model = c.model_new
    FROM conversion_otherproductsmodels c
    WHERE model_old = c.model_og;

    ALTER TABLE batch_ii_otherproducts DROP COLUMN model_old;


    --   Invoice Items - Services
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_ii_services
    SET post_date = post_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Invoice Item ID

    ALTER TABLE batch_ii_services RENAME COLUMN invoiceitem_id TO ii_id_old;
    ALTER TABLE batch_ii_services ADD COLUMN ii_id BIGINT;

    UPDATE batch_ii_services
    SET ii_id = c.id_new
    FROM conversion_invoiceitemid c
    WHERE ii_id_old = c.id_og;

    ALTER TABLE batch_ii_services DROP COLUMN ii_id_old;

        -- Convert Invoice ID

    ALTER TABLE batch_ii_services RENAME COLUMN invoice_id TO invoice_id_old;
    ALTER TABLE batch_ii_services ADD COLUMN invoice_id BIGINT;

    UPDATE batch_ii_services
    SET invoice_id = c.id_new
    FROM conversion_invoiceid c
    WHERE invoice_id_old = c.id_og;

    ALTER TABLE batch_ii_services DROP COLUMN invoice_id_old;

        -- Convert Employee ID

    ALTER TABLE batch_ii_services RENAME COLUMN employee_id TO employee_id_old;
    ALTER TABLE batch_ii_services ADD COLUMN employee_id INTEGER;

    UPDATE batch_ii_services
    SET employee_id = c.employee_id_new
    FROM conversion_employees c
    WHERE employee_id_old = c.employee_id_og;

    ALTER TABLE batch_ii_services DROP COLUMN employee_id_old;


    --   Weekly Inventory
    -- ---------------------------
        
        -- Convert Dates

    UPDATE batch_weekly_inventory
    SET status_date = status_date - c.date_diff
    FROM conversion_dates c;

        -- Convert Inventory ID

    ALTER TABLE batch_weekly_inventory RENAME COLUMN inventory_id TO id_old;
    ALTER TABLE batch_weekly_inventory ADD COLUMN inventory_id INTEGER;

    UPDATE batch_weekly_inventory
    SET inventory_id = c.id_new
    FROM conversion_inventoryid c
    WHERE id_old = c.id_og;

    ALTER TABLE batch_weekly_inventory DROP COLUMN id_old;

        -- Convert Location

    ALTER TABLE batch_weekly_inventory RENAME COLUMN location TO location_old;
    ALTER TABLE batch_weekly_inventory ADD COLUMN location VARCHAR;

    UPDATE batch_weekly_inventory
    SET location = c.location_new
    FROM conversion_locations c
    WHERE location_old = c.location_og;

    ALTER TABLE batch_weekly_inventory DROP COLUMN location_old;


    -- --------------------------------------------------------------------------------------------------------------------
    --   Recreate employee, patient, & provider tables using converted data
    -- --------------------------------------------------------------------------------------------------------------------

    DROP TABLE IF EXISTS employees;
    CREATE TABLE employees AS TABLE conversion_employees;

    ALTER TABLE employees DROP COLUMN employee_name_og;
    ALTER TABLE employees RENAME COLUMN employee_name_new TO employee_name;

    ALTER TABLE employees DROP COLUMN employee_id_og;
    ALTER TABLE employees RENAME COLUMN employee_id_new TO employee_id;

    ALTER TABLE employees DROP COLUMN id_og;
    ALTER TABLE employees RENAME COLUMN id_new TO patient_id;

    ALTER TABLE employees DROP COLUMN provider_id_og;
    ALTER TABLE employees RENAME COLUMN provider_id_new TO provider_id;


    DROP TABLE IF EXISTS patients;
    CREATE TABLE patients AS TABLE conversion_patientid;

    ALTER TABLE patients DROP COLUMN id_og;
    ALTER TABLE patients RENAME COLUMN id_new TO patient_id;


    DROP TABLE IF EXISTS providers;
    CREATE TABLE providers AS TABLE employees;

    DELETE FROM providers
    WHERE provider_id IS NULL;


    -- --------------------------------------------------------------------------------------------------------------------
    --    Remove any remaining proprietary references
    -- --------------------------------------------------------------------------------------------------------------------

    -- This function is declared at the top of this document.

    PERFORM remove_proprietary (table_name => 'batch_ii_adhoc', col_name => 'description');

    PERFORM remove_proprietary (table_name => 'batch_ii_contacts', col_name => 'manufacturer');
    PERFORM remove_proprietary (table_name => 'batch_ii_contacts', col_name => 'model');

    PERFORM remove_proprietary (table_name => 'batch_ii_frames', col_name => 'brand');
    PERFORM remove_proprietary (table_name => 'batch_ii_frames', col_name => 'manufacturer');
    PERFORM remove_proprietary (table_name => 'batch_ii_frames', col_name => 'model');

    PERFORM remove_proprietary (table_name => 'batch_ii_lenses', col_name => 'model');

    PERFORM remove_proprietary (table_name => 'batch_ii_other', col_name => 'description');

    PERFORM remove_proprietary (table_name => 'batch_ii_otherproducts', col_name => 'model');

    PERFORM remove_proprietary (table_name => 'batch_ii_services', col_name => 'description');


    PERFORM remove_proprietary (table_name => 'frame_inventory', col_name => 'brand');
    PERFORM remove_proprietary (table_name => 'frame_inventory', col_name => 'color');
    PERFORM remove_proprietary (table_name => 'frame_inventory', col_name => 'color_code');
    PERFORM remove_proprietary (table_name => 'frame_inventory', col_name => 'manufacturer');
    PERFORM remove_proprietary (table_name => 'frame_inventory', col_name => 'model');



/*
-----------------------------------------------------------------------------------------------------------------------
    1.4 CLEAN BATCH
        
            Clean up the data in ways other than simple column conversion.

-----------------------------------------------------------------------------------------------------------------------
*/


    -- --------------------------------------------------------------------------------------------------------------------
    --   Clean up null values
    -- --------------------------------------------------------------------------------------------------------------------

        -- Fill in null patient

    --      *** DO NOT MOVE *** this step needs to happen before "Clean up brand columns"

    UPDATE batch_invoices SET patient_id = 9999999 WHERE patient_id IS NULL;


        -- Fill in missing brands in inventory

    UPDATE frame_inventory
    SET brand = standardization_framemanufacturers.brand
    FROM standardization_framemanufacturers
    WHERE frame_inventory.brand IS NULL
        AND frame_inventory.manufacturer = standardization_framemanufacturers.manufacturer_new;

    UPDATE batch_ii_frames
    SET brand = standardization_framemanufacturers.brand
    FROM standardization_framemanufacturers
    WHERE batch_ii_frames.brand IS NULL
        AND batch_ii_frames.manufacturer = standardization_framemanufacturers.manufacturer_new;

        
        -- Fill in missing manufacturers for clip ons

    UPDATE batch_ii_frames
    SET manufacturer = 'clip on'
    WHERE manufacturer IS NULL
        AND brand = 'clip on';


    -- --------------------------------------------------------------------------------------------------------------------
    --   Separate ski goggles & rx inserts into the own brands
    -- --------------------------------------------------------------------------------------------------------------------

    -- This way they will be categorized as "Active / Goggle Insert / Color-Blind" 
    --        instead of "Value ($150-$300), Independent"

    UPDATE frame_inventory
    SET brand = 'rx insert'
    WHERE model LIKE '%rx%insert%';

    UPDATE batch_ii_frames
    SET brand = 'rx insert'
    WHERE model LIKE '%rx%insert%';

    UPDATE frame_inventory
    SET brand = 'ski goggle'
    WHERE model LIKE '%goggle%';

    UPDATE batch_ii_frames
    SET brand = 'ski goggle'
    WHERE model LIKE '%goggle%';


    -- --------------------------------------------------------------------------------------------------------------------
    --   Add inventory items for custom clip-ons
    -- --------------------------------------------------------------------------------------------------------------------

    INSERT INTO frame_inventory (model, 
                            color, color_code, 
                            eye, bridge, temple, 
                            inventory_id,
                            retail, wholesale, 
                            location, 
                            manufacturer, brand)
    VALUES ('clip on', 
            'unknown', 'unknown', 
            NULL, NULL, NULL, 
            nextval('inventory_id_seq'), 
            250.00, 0.00,
            'main street',
            'clip on', 'clip on'),

            ('clip on', 
            'unknown', 'unknown', 
            NULL, NULL, NULL, 
            nextval('inventory_id_seq'), 
            250.00, 0.00,
            'uptown',
            'clip on', 'clip on'),
            
            ('clip on', 
            'unknown', 'unknown', 
            NULL, NULL, NULL, 
            nextval('inventory_id_seq'), 
            250.00, 0.00,
            'lakeside',
            'clip on', 'clip on');


    -- --------------------------------------------------------------------------------------------------------------------
    --    Clean Adhoc descriptions
    -- --------------------------------------------------------------------------------------------------------------------

    UPDATE batch_ii_adhoc
    SET description = LOWER(description);

    UPDATE batch_ii_adhoc
    SET description = 'tax'
    WHERE description LIKE '%tax%';

    UPDATE batch_ii_adhoc
    SET description = 'special order frame'
    WHERE description LIKE '%special order%';

    UPDATE batch_ii_adhoc
    SET description = 'ship to pt'
    WHERE description LIKE '%shipping%'
        OR description LIKE '%ship to patient%';

    UPDATE batch_ii_adhoc
    SET description = 'optical repair'
    WHERE description LIKE '%repair%';

    -- show the remaining adhoc item descriptions

    INSERT INTO batch_results
        SELECT 'Adhoc Item Descriptions to be overwritten', description, FORMAT('count %s', COUNT(description)) 
        FROM batch_ii_adhoc
        WHERE description NOT LIKE '%tax%'
            AND description NOT LIKE '%optical repair%'
            AND description NOT LIKE '%special order frame%'
            AND description NOT LIKE '%ship to pt%'
        GROUP BY description
        ORDER BY COUNT(description) DESC;

    -- overwrite the remaining adhoc item descriptions

    UPDATE batch_ii_adhoc
    SET description = 'other'
    WHERE description NOT LIKE '%tax%'
        AND description NOT LIKE '%optical repair%'
        AND description NOT LIKE '%special order frame%'
        AND description NOT LIKE '%ship to pt%';
        

    -- --------------------------------------------------------------------------------------------------------------------
    --      Move shipping & special order items from adhoc and otherproducts to other
    -- --------------------------------------------------------------------------------------------------------------------

    INSERT INTO batch_ii_other
    SELECT * FROM batch_ii_adhoc
    WHERE batch_ii_adhoc.description LIKE '%special order%'
        OR batch_ii_adhoc.description LIKE '%ship to pt%'
        OR batch_ii_adhoc.description LIKE '%shipping%';


    DELETE FROM batch_ii_adhoc
    WHERE batch_ii_adhoc.description LIKE '%special order%'
        OR batch_ii_adhoc.description LIKE '%ship to pt%'
        OR batch_ii_adhoc.description LIKE '%shipping%';


    INSERT INTO batch_ii_other (ii_id, invoice_id, post_date, code, description, unit_price, qty, extended_price, 
                                    discounts, adjustments, balance, employee_id)
    SELECT ii_id, invoice_id, post_date, code, model, unit_price, qty, extended_price, 
                                    discounts, adjustments, balance, employee_id
    FROM batch_ii_otherproducts
    WHERE model LIKE '%optical repair%'
        OR model LIKE '%special order%'
        OR model LIKE '%ship to pt%'
        OR model LIKE '%shipping%';
        
    DELETE FROM batch_ii_otherproducts
    WHERE model LIKE '%optical repair%'
        OR model LIKE '%special order%'
        OR model LIKE '%ship to pt%'
        OR model LIKE '%shipping%';


    -- --------------------------------------------------------------------------------------------------------------------
    --   Clean up pricing & invoice columns in the invoice items.
    -- --------------------------------------------------------------------------------------------------------------------

    --      We will create the folowing order of operations for pricing, discounts, etc of each product invoice item.

        --      unit_price * qty = full_price
        --      full_price - discounts = extended_price
        --      extended_price - adjustments = paid

    --      "paid" is the amount that the insurance or patient payor is expected to pay for this item.
    --      It does not represent the actual payment on this item if there still remains a balance due.

    --      *** Insurance write-offs are categorized under "adjustments", as are transfers of balances to other invoices,
    --              which complicates the later process of grouping related invoice items.


    --  Add a subtotal "full_price" column for each invoice item.

    ALTER TABLE batch_ii_adhoc ADD COLUMN full_price NUMERIC(8, 2);
    ALTER TABLE batch_ii_contacts ADD COLUMN full_price NUMERIC(8, 2);
    ALTER TABLE batch_ii_frames ADD COLUMN full_price NUMERIC(8, 2);
    ALTER TABLE batch_ii_lenses ADD COLUMN full_price NUMERIC(8, 2);
    ALTER TABLE batch_ii_other ADD COLUMN full_price NUMERIC(8, 2);
    ALTER TABLE batch_ii_otherproducts ADD COLUMN full_price NUMERIC(8, 2);
    ALTER TABLE batch_ii_services ADD COLUMN full_price NUMERIC(8, 2);

    UPDATE batch_ii_adhoc SET full_price = unit_price * qty;
    UPDATE batch_ii_contacts SET full_price = unit_price * qty;
    UPDATE batch_ii_frames SET full_price = unit_price * qty;
    UPDATE batch_ii_lenses SET full_price = unit_price * qty;
    UPDATE batch_ii_other SET full_price = unit_price * qty;
    UPDATE batch_ii_otherproducts SET full_price = unit_price * qty;
    UPDATE batch_ii_services SET full_price = unit_price * qty;


    --  Add a "paid" column for each invoice item.

    ALTER TABLE batch_ii_adhoc ADD COLUMN paid NUMERIC(8, 2);
    ALTER TABLE batch_ii_contacts ADD COLUMN paid NUMERIC(8, 2);
    ALTER TABLE batch_ii_frames ADD COLUMN paid NUMERIC(8, 2);
    ALTER TABLE batch_ii_lenses ADD COLUMN paid NUMERIC(8, 2);
    ALTER TABLE batch_ii_other ADD COLUMN paid NUMERIC(8, 2);
    ALTER TABLE batch_ii_otherproducts ADD COLUMN paid NUMERIC(8, 2);
    ALTER TABLE batch_ii_services ADD COLUMN paid NUMERIC(8, 2);

    UPDATE batch_ii_adhoc SET paid = extended_price + adjustments;
    UPDATE batch_ii_contacts SET paid = extended_price + adjustments;
    UPDATE batch_ii_frames SET paid = extended_price + adjustments;
    UPDATE batch_ii_lenses SET paid = extended_price + adjustments;
    UPDATE batch_ii_other SET paid = extended_price + adjustments;
    UPDATE batch_ii_otherproducts SET paid = extended_price + adjustments;
    UPDATE batch_ii_services SET paid = extended_price + adjustments;


    -- --------------------------------------------------------------------------------------------------------------------
    --      Remove confusing/unnecessary columns from invoice items
    -- --------------------------------------------------------------------------------------------------------------------

    --      "Balance" here represents the amount due after a payment is applied TO THIS ITEM DIRECTLY.
    --      Payments can be applied either to an invoice item on the individual line, or as a whole to the entire invoice.
    --      This means that the "balance" column can be misleading. We will drop it then so it doesnt create confusion later.

    ALTER TABLE batch_ii_adhoc DROP COLUMN balance;
    ALTER TABLE batch_ii_contacts DROP COLUMN balance;
    ALTER TABLE batch_ii_frames DROP COLUMN balance;
    ALTER TABLE batch_ii_lenses DROP COLUMN balance;
    ALTER TABLE batch_ii_other DROP COLUMN balance;
    ALTER TABLE batch_ii_otherproducts DROP COLUMN balance;
    ALTER TABLE batch_ii_services DROP COLUMN balance;


    -- --------------------------------------------------------------------------------------------------------------------
    --   Identify which invoices are related to employee accounts
    -- --------------------------------------------------------------------------------------------------------------------

    ALTER TABLE batch_invoices ADD COLUMN is_employee BOOLEAN;
    UPDATE batch_invoices SET is_employee = FALSE;

    UPDATE batch_invoices
    SET is_employee = TRUE
    FROM employees emp
    WHERE batch_invoices.patient_id = emp.patient_id;


    -- --------------------------------------------------------------------------------------------------------------------
    --   Split duplicates within Frame Sales.
    -- --------------------------------------------------------------------------------------------------------------------

    -- create a temporary table for identifying duplicate frame sales

    DROP TABLE IF EXISTS batch_frame_sales_dup;
    CREATE TEMPORARY TABLE batch_frame_sales_dup AS TABLE batch_frame_sales;


    -- Remove the invoice, invoice items, and frame sales that indicate large, singular bulk orders.

    DELETE FROM batch_frame_sales_dup WHERE qty_sold > 3;

    DELETE FROM batch_invoices i
    USING batch_ii_frames g
    WHERE g.qty > 3
        AND i.invoice_id = g.invoice_id;

    DELETE FROM batch_ii_frames WHERE qty > 3;


    -- Split frame sales with multiples

    DELETE FROM batch_frame_sales_dup
    WHERE qty_sold = 1;

    INSERT INTO batch_frame_sales (inventory_id, qty_sold, batch_name, start_date, avg_age, location, end_date)
    SELECT inventory_id, qty_sold, batch_frame_sales_dup.batch_name, start_date, avg_age, location, end_date   
    FROM batch_frame_sales_dup
    WHERE qty_sold >= 2;

    INSERT INTO batch_frame_sales (inventory_id, qty_sold, batch_name, start_date, avg_age, location, end_date)
    SELECT inventory_id, qty_sold, batch_frame_sales_dup.batch_name, start_date, avg_age, location, end_date  
    FROM batch_frame_sales_dup
    WHERE qty_sold = 3;

    -- Create a new framesale_id for each new frame sale.

    UPDATE batch_frame_sales
    SET framesale_id = nextval('framesale_id_seq')
    WHERE framesale_id IS NULL;

    ALTER TABLE batch_frame_sales DROP COLUMN qty_sold;
    DROP TABLE IF EXISTS batch_frame_sales_dup;


    -- --------------------------------------------------------------------------------------------------------------------
    --   Create primary keys for every table
    -- --------------------------------------------------------------------------------------------------------------------

    --      ** MUST be after framesale duplicates are separated **  or else framesale_id with create a null error.

    ALTER TABLE batch_frame_sales ADD PRIMARY KEY (framesale_id);
    ALTER TABLE frame_inventory ADD PRIMARY KEY (inventory_id);
    ALTER TABLE batch_invoices ADD PRIMARY KEY (invoice_id);
    ALTER TABLE batch_ii_adhoc ADD PRIMARY KEY (ii_id);
    ALTER TABLE batch_ii_contacts ADD PRIMARY KEY (ii_id);
    ALTER TABLE batch_ii_frames ADD PRIMARY KEY (ii_id);
    ALTER TABLE batch_ii_other ADD PRIMARY KEY (ii_id);
    ALTER TABLE batch_ii_otherproducts ADD PRIMARY KEY (ii_id);
    ALTER TABLE batch_ii_services ADD PRIMARY KEY (ii_id);
    ALTER TABLE batch_weekly_inventory ADD PRIMARY KEY (weeklyinventory_id);


    -- --------------------------------------------------------------------------------------------------------------------
    --   Further refine contact lens pack sizing
    -- --------------------------------------------------------------------------------------------------------------------

    -- Some smaller packaging is getting identified as larger packaging. Sort through these by price.

    UPDATE batch_ii_contacts
    SET pack_size = 30
    WHERE model = 'acuvue 1day moist'
        AND unit_price < 68;

    UPDATE batch_ii_contacts
    SET pack_size = 30
    WHERE model = 'acuvue 1day moist for astigmatism'
        AND unit_price < 90;

    UPDATE batch_ii_contacts
    SET pack_size = 12
    WHERE model = 'acuvue oasys biweekly'
        AND unit_price < 130;

    UPDATE batch_ii_contacts
    SET pack_size = 30
    WHERE model = 'dailies total one'
        AND unit_price < 95;

    UPDATE batch_ii_contacts
    SET pack_size = 30
    WHERE model = 'soflens daily'
        AND unit_price < 105;


    -- Add inventory ID
    --          We do this here because it's after the pack sizes have been corrected.

    ALTER TABLE batch_ii_contacts ADD COLUMN inventory_id INTEGER;

    UPDATE batch_ii_contacts iic
    SET inventory_id = ci.inventory_id
    FROM contacts_inventory ci
    WHERE iic.model = ci.model
        AND iic.pack_size = ci.pack_size;


    -- --------------------------------------------------------------------------------------------------------------------
    --   Convert DOB to age
    -- --------------------------------------------------------------------------------------------------------------------

    ALTER TABLE batch_invoices DROP COLUMN IF EXISTS pt_dob_var;
    ALTER TABLE batch_invoices RENAME COLUMN pt_dob TO pt_dob_var;
    ALTER TABLE batch_invoices ADD COLUMN pt_dob DATE;

    UPDATE batch_invoices
    SET pt_dob = CAST(pt_dob_var AS DATE);

    ALTER TABLE batch_invoices ADD COLUMN pt_age SMALLINT;

    UPDATE batch_invoices
    SET pt_age = EXTRACT(YEAR FROM AGE(pt_dob, service_date));

    ALTER TABLE batch_invoices DROP COLUMN IF EXISTS pt_dob_var;


    -- --------------------------------------------------------------------------------------------------------------------
    --  Fill in patient data
    -- --------------------------------------------------------------------------------------------------------------------

    ALTER TABLE patients ADD COLUMN dob DATE;
    ALTER TABLE patients ADD COLUMN gender VARCHAR;

    UPDATE patients
    SET dob = batch_invoices.pt_dob,
            gender = batch_invoices.pt_gender
    FROM batch_invoices
    WHERE patients.patient_id = batch_invoices.patient_id;

    -- Manually add null patient data

    INSERT INTO patients
    VALUES (9999999, '1980/01/01'::DATE, 'unknown');

    -- Remove patient data from invoices

    ALTER TABLE batch_invoices DROP COLUMN pt_age;
    ALTER TABLE batch_invoices DROP COLUMN pt_dob;
    ALTER TABLE batch_invoices DROP COLUMN pt_gender;


/*
-----------------------------------------------------------------------------------------------------------------------
    1.5 MERGE BATCH
            
        Merge the batch into the larger set of data.


-----------------------------------------------------------------------------------------------------------------------
*/

    /*

    --  Fully reset main tables if needed

    DROP TABLE IF EXISTS frame_sales;
    DROP TABLE IF EXISTS ii_adhoc;
    DROP TABLE IF EXISTS ii_contacts;
    DROP TABLE IF EXISTS ii_frames;
    DROP TABLE IF EXISTS ii_lenses;
    DROP TABLE IF EXISTS ii_other;
    DROP TABLE IF EXISTS ii_otherproducts;
    DROP TABLE IF EXISTS ii_services;
    DROP TABLE IF EXISTS invoices;
    DROP TABLE IF EXISTS weekly_inventory;

    */

    CREATE TABLE IF NOT EXISTS frame_sales AS TABLE batch_frame_sales WITH NO DATA;
    CREATE TABLE IF NOT EXISTS ii_adhoc AS TABLE batch_ii_adhoc WITH NO DATA;
    CREATE TABLE IF NOT EXISTS ii_contacts AS TABLE batch_ii_contacts WITH NO DATA;
    CREATE TABLE IF NOT EXISTS ii_frames AS TABLE batch_ii_frames WITH NO DATA;
    CREATE TABLE IF NOT EXISTS ii_lenses AS TABLE batch_ii_lenses WITH NO DATA;
    CREATE TABLE IF NOT EXISTS ii_other AS TABLE batch_ii_other WITH NO DATA;
    CREATE TABLE IF NOT EXISTS ii_otherproducts AS TABLE batch_ii_otherproducts WITH NO DATA;
    CREATE TABLE IF NOT EXISTS ii_services AS TABLE batch_ii_services WITH NO DATA;
    CREATE TABLE IF NOT EXISTS invoices AS TABLE batch_invoices WITH NO DATA;
    CREATE TABLE IF NOT EXISTS weekly_inventory AS TABLE batch_weekly_inventory WITH NO DATA;


    INSERT INTO frame_sales SELECT * FROM batch_frame_sales;
    INSERT INTO ii_adhoc SELECT * FROM batch_ii_adhoc;
    INSERT INTO ii_contacts SELECT * FROM batch_ii_contacts;
    INSERT INTO ii_frames  SELECT * FROM batch_ii_frames;
    INSERT INTO ii_lenses SELECT * FROM batch_ii_lenses;
    INSERT INTO ii_other SELECT * FROM batch_ii_other;
    INSERT INTO ii_otherproducts SELECT * FROM batch_ii_otherproducts;
    INSERT INTO ii_services SELECT * FROM batch_ii_services;
    INSERT INTO invoices SELECT * FROM batch_invoices;
    INSERT INTO weekly_inventory SELECT * FROM batch_weekly_inventory;


    -- --------------------------------------------------------------------------------------------------------------------
    --    Clean Up
    -- --------------------------------------------------------------------------------------------------------------------

    DROP TABLE IF EXISTS batch_frame_sales;
    DROP TABLE IF EXISTS batch_weekly_inventory;

    DROP TABLE IF EXISTS batch_ii_adhoc;
    DROP TABLE IF EXISTS batch_ii_contacts;
    DROP TABLE IF EXISTS batch_ii_frames;
    DROP TABLE IF EXISTS batch_ii_lenses;
    DROP TABLE IF EXISTS batch_ii_other;
    DROP TABLE IF EXISTS batch_ii_otherproducts;
    DROP TABLE IF EXISTS batch_ii_services;
    DROP TABLE IF EXISTS batch_invoices;


    DROP TABLE IF EXISTS conversion_contactsmanufacturers;
    DROP TABLE IF EXISTS conversion_contactsmodels;
    DROP TABLE IF EXISTS conversion_employees;
    DROP TABLE IF EXISTS conversion_framebrands;
    DROP TABLE IF EXISTS conversion_framemanufacturers;
    DROP TABLE IF EXISTS conversion_insuranceproviders;
    DROP TABLE IF EXISTS conversion_inventoryid;
    DROP TABLE IF EXISTS conversion_invoiceid;
    DROP TABLE IF EXISTS conversion_invoiceitemid;
    DROP TABLE IF EXISTS conversion_locations;
    DROP TABLE IF EXISTS conversion_otherproductsmodels;
    DROP TABLE IF EXISTS conversion_patientid;
    DROP TABLE IF EXISTS conversion_proprietary;

    DROP TABLE IF EXISTS standardization_contactsmanufacturers;
    DROP TABLE IF EXISTS standardization_contactsmodels;
    DROP TABLE IF EXISTS standardization_framebrands;
    DROP TABLE IF EXISTS standardization_framemanufacturers;
    DROP TABLE IF EXISTS standardization_framemodels;
    DROP TABLE IF EXISTS standardization_insuranceproviders;
    DROP TABLE IF EXISTS standardization_lenses;
    DROP TABLE IF EXISTS standardization_otherproductsmodels;


    --    END OF PROCESS_BATCH FUNCTION
    -- ---------------------------------------------------------------------------

    RETURN QUERY SELECT * FROM batch_results;

    END;
    $$;


/*
-----------------------------------------------------------------------------------------------------------------------
    PROCESS BATCHES
-----------------------------------------------------------------------------------------------------------------------
*/


SELECT * FROM process_batch (batch_name => '2021');

COPY batch_results 
TO 'C:/Users/Public/Documents/Optical-Data/ProcessResults/batch-import-results-2021.csv' DELIMITER ',' CSV HEADER;


SELECT * FROM process_batch (batch_name => '2022');

COPY batch_results 
TO 'C:/Users/Public/Documents/Optical-Data/ProcessResults/batch-import-results-2022.csv' DELIMITER ',' CSV HEADER;


SELECT * FROM process_batch (batch_name => '2023');

COPY batch_results 
TO 'C:/Users/Public/Documents/Optical-Data/ProcessResults/batch-import-results-2023.csv' DELIMITER ',' CSV HEADER;


SELECT * FROM process_batch (batch_name => '2024');

COPY batch_results 
TO 'C:/Users/Public/Documents/Optical-Data/ProcessResults/batch-import-results-2024.csv' DELIMITER ',' CSV HEADER;


SELECT * FROM process_batch (batch_name => '2025');

COPY batch_results 
TO 'C:/Users/Public/Documents/Optical-Data/ProcessResults/batch-import-results-2025.csv' DELIMITER ',' CSV HEADER;


/*
SELECT * FROM process_batch (batch_name => '2026');

COPY batch_results 
TO 'C:/Users/Public/Documents/Optical-Data/ProcessResults/batch-import-results-2026.csv' DELIMITER ',' CSV HEADER;
*/



DROP TABLE IF EXISTS batch_results;


/*
-----------------------------------------------------------------------------------------------------------------------
    Create a save point
-----------------------------------------------------------------------------------------------------------------------
*/

DROP TABLE IF EXISTS save1_contacts_inventory;
DROP TABLE IF EXISTS save1_frame_inventory;
DROP TABLE IF EXISTS save1_frame_sales;
DROP TABLE IF EXISTS save1_weekly_inventory;

DROP TABLE IF EXISTS save1_framebrandcategory;
DROP TABLE IF EXISTS save1_framebrandcategory_key;

DROP TABLE IF EXISTS save1_employees;
DROP TABLE IF EXISTS save1_patients;
DROP TABLE IF EXISTS save1_providers;

DROP TABLE IF EXISTS save1_ii_adhoc;
DROP TABLE IF EXISTS save1_ii_contacts;
DROP TABLE IF EXISTS save1_ii_frames;
DROP TABLE IF EXISTS save1_ii_lenses;
DROP TABLE IF EXISTS save1_ii_other;
DROP TABLE IF EXISTS save1_ii_otherproducts;
DROP TABLE IF EXISTS save1_ii_services;
DROP TABLE IF EXISTS save1_invoices;


CREATE TABLE save1_contacts_inventory AS TABLE contacts_inventory;
CREATE TABLE save1_frame_inventory AS TABLE frame_inventory;
CREATE TABLE save1_frame_sales AS TABLE frame_sales;
CREATE TABLE save1_weekly_inventory AS TABLE weekly_inventory;

CREATE TABLE save1_framebrandcategory AS TABLE framebrandcategory;
CREATE TABLE save1_framebrandcategory_key AS TABLE framebrandcategory_key;

CREATE TABLE save1_employees AS TABLE employees;
CREATE TABLE save1_patients AS TABLE patients;
CREATE TABLE save1_providers AS TABLE providers;

CREATE TABLE save1_ii_adhoc AS TABLE ii_adhoc;
CREATE TABLE save1_ii_contacts AS TABLE ii_contacts;
CREATE TABLE save1_ii_frames AS TABLE ii_frames;
CREATE TABLE save1_ii_lenses AS TABLE ii_lenses;
CREATE TABLE save1_ii_other AS TABLE ii_other;
CREATE TABLE save1_ii_otherproducts AS TABLE ii_otherproducts;
CREATE TABLE save1_ii_services AS TABLE ii_services;
CREATE TABLE save1_invoices AS TABLE invoices;
