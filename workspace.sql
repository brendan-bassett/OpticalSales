
/*
-----------------------------------------------------------------------------------------------------------------------
        ~ WORKSPACE ~
            
        A place to run shorter groups of queries.
-----------------------------------------------------------------------------------------------------------------------
*/

	SELECT column_name, data_type
	FROM information_schema.columns
	WHERE table_schema = 'public' 
		AND table_name = 'frame_inventory'
	ORDER BY column_name;

        SELECT * FROM frame_inventory LIMIT 100;

/*
contacts_inventory
contacts_orders
employees
exams
frame_inventory
frame_orders
frame_orders_dropped
framebrandcategory
framebrandcategory_key
ii_adhoc
ii_clfits
ii_contacts
ii_exams
ii_frames
ii_imaging
ii_lenses
ii_other
ii_otherproducts
ii_otherservices
ii_refractions
invoices
locations
patients
primary_payors
product_services
providers
weekly_inventory
*/