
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


--  There may be more columns added in future steps. This accommodates for that.

INSERT INTO frame_sales (inventory_id, batch_name, start_date, avg_age, end_date, location, framesale_id)
SELECT inventory_id, batch_name, start_date, avg_age, end_date, location, framesale_id
FROM batch_frame_sales;

INSERT INTO ii_adhoc (adjustments, batch_name, code, description, discounts, employee_id, extended_price, full_price,
                        ii_id, invoice_id, paid, post_date, qty, unit_price)
SELECT adjustments, batch_name, code, description, discounts, employee_id, extended_price, full_price,
        ii_id, invoice_id, paid, post_date, qty, unit_price
FROM batch_ii_adhoc;

INSERT INTO ii_contacts (adjustments, batch_name, code, discounts, employee_id, extended_price, full_price,
                            ii_id, invoice_id, manufacturer, model, pack_size, paid, post_date, product_category,
                            product_location, qty, unit_price)
SELECT adjustments, batch_name, code, discounts, employee_id, extended_price, full_price,
        ii_id, invoice_id, manufacturer, model, pack_size, paid, post_date, product_category,
        product_location, qty, unit_price
FROM batch_ii_contacts;

INSERT INTO ii_frames (adjustments, batch_name, brand, code, discounts, employee_id, extended_price, full_price,
                            ii_id, invoice_id, manufacturer, model, paid, post_date, product_category,
                            product_location, qty, unit_price)
SELECT adjustments, batch_name, brand, code, discounts, employee_id, extended_price, full_price,
        ii_id, invoice_id, manufacturer, model, paid, post_date, product_category,
        product_location, qty, unit_price
FROM batch_ii_frames;

INSERT INTO ii_lenses (adjustments, batch_name, brand, code, discounts, employee_id, extended_price, full_price,
                            ii_id, invoice_id, manufacturer, model, paid, post_date, product_category,
                            product_location, qty, unit_price)
SELECT adjustments, batch_name, brand, code, discounts, employee_id, extended_price, full_price,
        ii_id, invoice_id, manufacturer, model, paid, post_date, product_category,
        product_location, qty, unit_price
FROM batch_ii_lenses;

INSERT INTO ii_other (adjustments, batch_name, code, description, discounts, employee_id, extended_price, full_price,
                        ii_id, invoice_id, paid, post_date, qty, unit_price)
SELECT adjustments, batch_name, code, description, discounts, employee_id, extended_price, full_price,
        ii_id, invoice_id, paid, post_date, qty, unit_price
FROM batch_ii_other;

INSERT INTO ii_otherproducts (adjustments, batch_name, brand, code, discounts, employee_id, extended_price, full_price,
                            ii_id, invoice_id, manufacturer, model, paid, post_date, product_category,
                            product_location, qty, unit_price)
SELECT adjustments, batch_name, brand, code, discounts, employee_id, extended_price, full_price,
        ii_id, invoice_id, manufacturer, model, paid, post_date, product_category,
        product_location, qty, unit_price
FROM batch_ii_otherproducts;

INSERT INTO ii_services (adjustments, code, description, discounts, employee_id, extended_price, full_price, ii_id, 
                            invoice_id, paid, post_date, qty, unit_price)
SELECT adjustments, code, description, discounts, employee_id, extended_price, full_price, ii_id, 
        invoice_id, paid, post_date, qty, unit_price FROM batch_ii_services;

INSERT INTO invoices (adjustments, balance, batch_name, discounts, insurance_name, insurance_type, invoice_id, 
                        is_employee, location, paid_amount, patient_id, payor_type, provider_id, pt_age, pt_dob,
                        pt_gender, service_date, subtotal, total)
SELECT adjustments, balance, batch_name, discounts, insurance_name, insurance_type, invoice_id, 
        is_employee, location, paid_amount, patient_id, payor_type, provider_id, pt_age, pt_dob,
        pt_gender, service_date, subtotal, total
FROM batch_invoices;

INSERT INTO weekly_inventory (batch_name, inventory_id, location, status_date, stock, weeklyinventory_id)
SELECT batch_name, inventory_id, location, status_date, stock, weeklyinventory_id
FROM batch_weekly_inventory;