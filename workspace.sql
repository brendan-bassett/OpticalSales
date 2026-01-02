

DROP TABLE IF EXISTS iip_dropped;
CREATE TABLE iip_dropped AS TABLE invoiceitems_products;
TRUNCATE TABLE iip_dropped;

INSERT INTO iip_dropped
SELECT iip.* FROM invoiceitems_products iip
LEFT JOIN frame_orders fo
    ON fo.frameorder_id = iip.frameorder_id
WHERE iip.product_type = 'Eyeglass Frames'
    AND fo.frameorder_id IS NULL;

SELECT * FROM iip_dropped;


SELECT COUNT(*) FROM frame_orders;
SELECT COUNT(*) FROM frame_sales;

