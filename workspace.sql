
/*
-----------------------------------------------------------------------------------------------------------------------
        ~ WORKSPACE ~
            
        A place to run shorter groups of queries.
-----------------------------------------------------------------------------------------------------------------------
*/

/*
--      Calculate conversion rates for frames.

DROP TABLE IF EXISTS frame_count;

CREATE TABLE frame_count AS
SELECT COUNT(*) as frame_count, product_location, DATE_TRUNC('month', post_date)::date as year_month FROM frame_orders
GROUP BY product_location, year_month;

DROP TABLE IF EXISTS exam_count;

CREATE TABLE exam_count AS
SELECT COUNT(*) as exam_count, location, DATE_TRUNC('month', service_date)::date as year_month FROM exams
GROUP BY location, year_month;

DROP TABLE IF EXISTS conversion_rate;
ALTER TABLE frame_count RENAME TO conversion_rate;

ALTER TABLE conversion_rate RENAME product_location TO location;
ALTER TABLE conversion_rate ADD COLUMN exam_count INTEGER;
ALTER TABLE conversion_rate ADD COLUMN conversion_rate REAL;

UPDATE conversion_rate cr
SET exam_count = ec.exam_count
FROM exam_count ec
WHERE cr.location = ec.location
        AND cr.year_month = ec.year_month;

DROP TABLE IF EXISTS exam_count;

UPDATE conversion_rate
SET conversion_rate = CAST(frame_count as float) / exam_count * 100;

SELECT * FROM conversion_rate
WHERE location = 'Belleview'
ORDER BY year_month;

*/
