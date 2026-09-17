
/*
-----------------------------------------------------------------------------------------------------------------------
        ~ WORKSPACE ~
            
        A place to run shorter groups of queries.
-----------------------------------------------------------------------------------------------------------------------
*/


	DROP SCHEMA public CASCADE;
	CREATE SCHEMA public;
	GRANT ALL ON SCHEMA public TO bbassett;
	GRANT ALL ON SCHEMA public TO public;

	VACUUM FULL VERBOSE ANALYZE;

	DROP TABLE IF EXISTS conversion_dates;
	CREATE TABLE conversion_dates(
		date_og DATE,
		date_new DATE,
		date_diff INTERVAL
	);

	INSERT INTO conversion_dates VALUES('2024/01/01', '1996/01/01', '28 years');	-- Sets back all dates by 28 years, 
                                                                        -- this aligns leap years and days of the week.
