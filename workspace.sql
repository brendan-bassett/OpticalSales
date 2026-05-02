
/*
-----------------------------------------------------------------------------------------------------------------------
        ~ WORKSPACE ~
            
        A place to run shorter groups of queries.
-----------------------------------------------------------------------------------------------------------------------
*/

SELECT * FROM patients LIMIT 1;


-- --------------------


UPDATE batch_ii_adhoc
SET description = LOWER(description);

UPDATE batch_ii_adhoc
SET description = 'tax'
WHERE description LIKE '%tax%';

UPDATE batch_ii_adhoc
SET description = 'special order'
WHERE description LIKE '%special order%';

UPDATE batch_ii_adhoc
SET description = 'shipping'
WHERE description LIKE '%ship%';

UPDATE batch_ii_adhoc
SET description = 'other'
WHERE description NOT LIKE '%tax%'
    AND description NOT LIKE '%special order%'
    AND description NOT LIKE '%ship%';
    
SELECT description, COUNT(description) as count FROM batch_ii_adhoc 
GROUP BY description ORDER BY count DESC;