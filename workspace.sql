
/*
-----------------------------------------------------------------------------------------------------------------------
        ~ WORKSPACE ~
            
        A place to run shorter groups of queries.
-----------------------------------------------------------------------------------------------------------------------
*/


	SELECT column_name, data_type
	FROM information_schema.columns
	WHERE table_schema = 'public' 
		AND table_name = 'batch_weekly_inventory'
	ORDER BY column_name;


        SELECT * FROM batch_weekly_inventory LIMIT 500;