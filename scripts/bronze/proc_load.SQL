/*
===================================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
====================================================================================
Script Purpose:
    This stored procedure load date into the 'Bronze' schema from external csv files.
    It performs the following action:
    --Truncates the Bronze table before loadind the data.
    --Uses the 'BULK INSERT' command to load data from csv files to bronze tables.

Paramaters:
    None.
    This stored procedure does not accept any parameters or return any values.

Usage example:
    EXEC Bronze.load_bronze;
====================================================================================
*/

CREATE OR ALTER PROCEDURE Bronze.load_bronze AS
BEGIN
DECLARE @start_t datetime ,@end_t datetime,@batch_start_t datetime,@batch_end_t datetime;
	BEGIN TRY

	    set @batch_start_t=GETDATE()
		PRINT'=====================================';
		PRINT'         Loadind Bronze Layer';
		PRINT'=====================================';

		PRINT'-------------------------------------';
		PRINT'         Loadind CRM Tables';
		PRINT'-------------------------------------';

		set @start_t=GETDATE();

		PRINT'<<Truncating Table:Bronze.crm_cust_info';
		Truncate table Bronze.crm_cust_info;

		PRINT'<<Inserting Data Into:Bronze.crm_cust_info';
		BULK INSERT Bronze.crm_cust_info
		from 'C:\Users\Tamanna Yadav\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
		with(
			firstrow=2,
			fieldterminator=',',
			tablock
		);

		set @end_t=GETDATE();

		PRINT'>>Loading Duration:' + cast(datediff(second,@start_t,@end_t) as varchar) + 'seconds';
		PRINT'---------------------------------';

		set @start_t=GETDATE();

		PRINT'<<Truncating Table:Bronze.crm_prd_info';
		Truncate table Bronze.crm_prd_info

		PRINT'<<Inserting Data Into:Bronze.crm_prd_info';
		BULK INSERT Bronze.crm_prd_info
		from 'C:\Users\Tamanna Yadav\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
		with(
			firstrow=2,
			fieldterminator=',',
			tablock
		);

		set @end_t=GETDATE();

		PRINT'>>Loading Duration:' + cast(datediff(second,@start_t,@end_t) as varchar) + 'seconds';
		PRINT'---------------------------------';
		
		set @start_t=GETDATE();

		PRINT'<<Truncating Table:Bronze.crm_sales_details';
		Truncate table Bronze.crm_sales_details;

		PRINT'<<Inserting Data Into:Bronze.crm_sales_details';
		BULK INSERT Bronze.crm_sales_details
		from 'C:\Users\Tamanna Yadav\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
		with(
			firstrow=2,
			fieldterminator=',',
			tablock
		);

		set @end_t=GETDATE();

		PRINT'>>Loading Duration:' + cast(datediff(second,@start_t,@end_t) as varchar) + 'seconds';
		PRINT'---------------------------------';

		PRINT'-------------------------------------';
		PRINT'         Loadind ERP Tables';
		PRINT'-------------------------------------';
		
		set @start_t=GETDATE();

		PRINT'<<Truncating Table:Bronze.erp_cust_AZ12';
		Truncate table Bronze.erp_cust_AZ12;

		PRINT'<<Inserting Data Into:Bronze.erp_cust_AZ12';
		BULK INSERT Bronze.erp_cust_AZ12
		from 'C:\Users\Tamanna Yadav\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
		with(
			firstrow=2,
			fieldterminator=',',
			tablock
		);

		set @end_t=GETDATE();

		PRINT'>>Loading Duration:' + cast(datediff(second,@start_t,@end_t) as varchar) + 'seconds';
		PRINT'---------------------------------';
		
		set @start_t=GETDATE();

		PRINT'<<Truncating Table:Bronze.erp_loc_A101';
		Truncate table Bronze.erp_loc_A101;

		PRINT'<<Inserting Data Into:Bronze.erp_loc_A101';
		BULK INSERT Bronze.erp_loc_A101
		from 'C:\Users\Tamanna Yadav\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
		with(
			firstrow=2,
			fieldterminator=',',
			tablock
		);

		set @end_t=GETDATE();

		PRINT'>>Loading Duration:' + cast(datediff(second,@start_t,@end_t) as varchar) + 'seconds';
		PRINT'---------------------------------';

		set @start_t=GETDATE();

		PRINT'<<Truncating Table:Bronze.erp_px_cat_G1V2';
		Truncate table Bronze.erp_px_cat_G1V2;

		PRINT'<<Inserting Data Into:Bronze.erp_px_cat_G1V2';
		BULK INSERT Bronze.erp_px_cat_G1V2
		from 'C:\Users\Tamanna Yadav\Downloads\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
		with(
			firstrow=2,
			fieldterminator=',',
			tablock
		);

		set @end_t=GETDATE();

		PRINT'>>Loading Duration:' + cast(datediff(second,@start_t,@end_t) as varchar) + 'seconds';
		PRINT'---------------------------------';
		
		set @batch_end_t=GETDATE()

		PRINT'---------------------------------';
		PRINT'Loading Bronze Layer Completed';
		PRINT'>>Loading Duration:' + cast(datediff(second,@batch_start_t,@batch_end_t) as varchar) + 'seconds';
		PRINT'---------------------------------';
	END TRY

	BEGIN CATCH
		PRINT'=========================================';
		PRINT'ERROR OCCURED DURING LOADING BRONZE LAYER';
		PRINT'Error Message:' + error_message();
		PRINT'Error Number:' + cast(error_number() as nvarchar);
		PRINT'Error State:' + cast(error_state() as nvarchar);
		PRINT'=========================================';
	END CATCH
	END


