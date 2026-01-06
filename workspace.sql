
/*
-----------------------------------------------------------------------------------------------------------------------
        ~ WORKSPACE ~
            
        A place to run shorter groups of queries.
-----------------------------------------------------------------------------------------------------------------------
*/


SELECT COUNT(framesale_id) as c, framesale_id FROM frame_orders
GROUP BY framesale_id
ORDER BY c DESC
LIMIT 10;

SELECT COUNT(*) FROM frame_sales;   --  RESULT:     10417

SELECT COUNT(*) FROM frame_sales
WHERE frameorder_id IS NOT NULL;   --  RESULT:     9206

SELECT COUNT(*) FROM frame_orders;   --  RESULT:     10431

SELECT COUNT(*) FROM frame_orders
WHERE framesale_id IS NOT NULL;   --  RESULT:     9213

SELECT * FROM frame_sales_dup
ORDER BY frameorder_count;
