

DROP TABLE IF EXISTS invoice_frames_copy;
CREATE TABLE invoice_frames_copy AS TABLE invoice_frames;

DROP TABLE IF EXISTS frame_sales_copy;
CREATE TABLE frame_sales_copy AS TABLE frame_sales;

DROP TABLE IF EXISTS frame_sales_match;
CREATE TABLE frame_sales_match (
    sales_interval Interval,
    invoice_id BIGINT,
    if_service_date Date, 
    fs_service_date Date,
    if_invoice_location VARCHAR, 
    fs_location VARCHAR,
    if_manufacturer VARCHAR, 
    fs_manufacturer VARCHAR,
    if_brand VARCHAR, 
    fs_brand VARCHAR,
    if_model VARCHAR, 
    fs_model VARCHAR,
    color VARCHAR,
    inventory_id BIGINT,
    invoice_payor_type VARCHAR
);

DROP TABLE IF EXISTS frame_sales_duplicates;
CREATE TABLE frame_sales_duplicates AS TABLE frame_sales_copy;

DELETE FROM frame_sales_duplicates
WHERE qty_sold = 1;

INSERT INTO frame_sales_copy
SELECT * FROM frame_sales_duplicates;

ALTER TABLE frame_sales_copy
DROP COLUMN qty_sold;

/*
INSERT INTO frame_sales_match
SELECT INTERVAL '6 Days',
    if.invoice_id,
    if.service_date, fs.service_date,
    if.invoice_location, fs.location,
    if.manufacturer, fs.manufacturer,
    if.brand, fs.brand,
    if.model, fs.model,
    fs.color,
    fs.inventory_id,
    if.payor_type
FROM invoice_frames if
INNER JOIN frame_sales fs
ON LEFT(if.model, 7) = LEFT(fs.model, 7)
    AND if.invoice_location = fs.location
    AND AGE(if.service_date, fs.service_date) = INTERVAL '6 Days';
*/