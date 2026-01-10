
/*
-----------------------------------------------------------------------------------------------------------------------
        ~ WORKSPACE ~
            
        A place to run shorter groups of queries.
-----------------------------------------------------------------------------------------------------------------------
*/

ALTER TABLE invoiceitems_other RENAME COLUMN unit_ptice TO unit_price;
ALTER TABLE invoiceitems_products RENAME COLUMN unit_ptice TO unit_price;
ALTER TABLE invoiceitems_services RENAME COLUMN unit_ptice TO unit_price;
