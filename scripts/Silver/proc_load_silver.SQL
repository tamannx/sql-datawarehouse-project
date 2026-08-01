/*
===================================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
====================================================================================
Script Purpose:
    This stored procedure performs the ETL(Extract, Transform, Load) process to 
    populate the 'silver' schema tables from the 'Bronze' schema.
Actions Performed:
    --Truncates Silver tables.
    -Inserts transformed and cleansed data from Bronze into Silver tables.

Paramaters:
    None.
    This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC Silver.load_silver;
====================================================================================
*/

CREATE OR ALTER PROCEDURE Silver.load_silver AS
BEGIN 
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME,@batch_end_time DATETIME;
    BEGIN TRY
        SET @batch_start_time=GETDATE();
        PRINT'===================================='
        PRINT'       LOADING SILVER LAYER'
        PRINT'===================================='

        PRINT'------------------------------------'
        PRINT'       LOADING CRM TABLES'
        PRINT'------------------------------------'

        SET @start_time=GETDATE();

        PRINT '>>Truncating Table:Silver.crm_cust_info';
        TRUNCATE TABLE Silver.crm_cust_info;
        PRINT '>>Inserting Data Into Table:Silver.crm_cust_info';
        INSERT INTO Silver.crm_cust_info(
            cst_id,
            cst_key,
            cst_firstname,
            cst_lastname,
            cst_marital_status,
            cst_gndr,
            cst_create_date
        )
        SELECT
	        cst_id,
	        cst_key,
	        TRIM(cst_firstname) cst_firstname,
	        TRIM(cst_lastname) cst_lastname,
	        CASE UPPER(TRIM(cst_marital_status)) 
                WHEN 'M'THEN 'Married'
                WHEN 'S' THEN 'Single'
                ELSE 'N/A'
            END cst_marital_status,
	        CASE UPPER(TRIM(cst_gndr)) 
                WHEN 'M'THEN 'Male'
                WHEN 'F' THEN 'Female'
                ELSE 'N/A'
            END cst_gndr,
	        cst_create_date
	        FROM 
	        (SELECT *,ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_DATE DESC) flag_last_entry
	          FROM Bronze.crm_cust_info
	          WHERE cst_id IS NOT NULL) t
	          WHERE flag_last_entry=1;
        SET @end_time=GETDATE();

        PRINT'>>Loading Duration: '+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' Seconds';
        PRINT'-------------------------------'
        SET @start_time=GETDATE();

        PRINT '>>Truncating Table:Silver.crm_prd_info';
        TRUNCATE TABLE Silver.crm_prd_info;
        PRINT '>>Inserting Data Into Table:Silver.crm_prd_info';
        INSERT INTO Silver.crm_prd_info(
            prd_id,
            prd_cat_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,
            prd_end_dt
        )
        SELECT 
         prd_id, 
         REPLACE(SUBSTRING(prd_key,1,5),'-','_' ) cat_id,
         SUBSTRING(prd_key,7,LEN(prd_key)) prd_key,
         prd_nm,
         ISNULL(prd_cost,0) prd_cost,
         CASE UPPER(TRIM(prd_line))
            WHEN 'R' THEN 'Road'
            WHEN 'M' THEN 'Mountain'
            WHEN 'S' THEN 'Other Sales'
            WHEN 'T' THEN 'Tourism'
            ELSE 'N/A'
         END prd_line,
         CAST(prd_start_dt AS DATE) prd_start_DATE,
         CAST(LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)-1 AS DATE) prd_end_DATE
        FROM Bronze.crm_prd_info;

        SET @end_time=GETDATE();

        PRINT'>>Loading Duration: '+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' Seconds';
        PRINT'-------------------------------'

        SET @start_time=GETDATE();

        PRINT '>>Truncating Table:Silver.crm_sales_details';
        TRUNCATE TABLE Silver.crm_sales_details;
        PRINT '>>Inserting Data Into Table:Silver.crm_sales_details';
        INSERT INTO Silver.crm_sales_details(
              sls_ord_num,
              sls_prd_key,
              sls_cust_id,
              sls_order_dt,
              sls_ship_dt,
              sls_due_dt,
              sls_sales,
              sls_quantity,
              sls_price
        )
        SELECT 
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,   
            CASE
                WHEN sls_order_dt=0 OR LEN(sls_order_dt)!=8 THEN NULL
                ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
            END sls_order_dt,
            CASE
                WHEN sls_ship_dt=0 OR LEN(sls_ship_dt)!=8 THEN NULL
                ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE) 
            END sls_ship_dt,
            CASE
                WHEN sls_due_dt=0 OR LEN(sls_due_dt)!=8 THEN NULL
                ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE) 
                END sls_due_dt,
            CASE 
                WHEN sls_sales<=0 OR sls_sales!=sls_quantity*ABS(sls_price) OR sls_sales IS NULL THEN sls_quantity*ABS(sls_price)
	            ELSE sls_sales
	        END AS sls_sales,
	        sls_quantity,
	        CASE 
                WHEN sls_price<=0 or sls_price IS NULL THEN sls_sales/NULLIF(sls_quantity,0)
	            ELSE sls_price
            END sls_price
        FROM Bronze.crm_sales_details;

        SET @end_time=GETDATE();

        PRINT'>>Loading Duration: '+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' Seconds';
        PRINT'-------------------------------'

        PRINT'------------------------------------'
        PRINT'       LOADING ERP TABLES'
        PRINT'------------------------------------'

        SET @start_time=GETDATE();

        PRINT '>>Truncating Table:Silver.erp_cust_AZ12';
        TRUNCATE TABLE Silver.erp_cust_AZ12;
        PRINT '>>Inserting Data Into Table:Silver.erp_cust_AZ12';
        INSERT INTO Silver.erp_cust_AZ12(
             CID,
             BDATE,
             GEN
         )
         SELECT 
            SUBSTRING(CID,4,LEN(CID)) CID,
            CASE 
                WHEN BDATE>GETDATE() THEN NULL
                ELSE BDATE
            END BDATE,
            CASE 
                WHEN UPPER(TRIM(GEN)) IN ('F','FEMALE') THEN 'FEMALE'
                WHEN UPPER(TRIM(GEN)) IN ('M','MALE') THEN 'MALE'
                ELSE 'N/A'
            END GEN
        FROM Bronze.erp_cust_AZ12;

        SET @end_time=GETDATE();

        PRINT'>>Loading Duration: '+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' Seconds';
        PRINT'-------------------------------'

        SET @start_time=GETDATE();

        PRINT '>>Truncating Table:Silver.erp_loc_A101';
        TRUNCATE TABLE Silver.erp_loc_A101;
        PRINT '>>Inserting Data Into Table:Silver.erp_loc_A101';
        INSERT INTO Silver.erp_loc_A101(
            CID,
            CNTRY
        )
        SELECT 
            REPLACE(CID,'-',''),
            CASE 
                WHEN UPPER(TRIM(cntry)) IN ('USA','US') THEN 'UNITED STATES'
                WHEN UPPER(TRIM(cntry)) IS NULL OR UPPER(TRIM(cntry))= '' THEN 'N/A'
                when UPPER(TRIM(cntry)) IN ('DE') THEN 'GERMANY'
                ELSE CNTRY
            END CNTRY
        FROM Bronze.erp_loc_A101;

        SET @end_time=GETDATE();

        PRINT'>>Loading Duration: '+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' Seconds';
        PRINT'-------------------------------'

        SET @start_time=GETDATE();

        PRINT '>>Truncating Table:Silver.erp_px_cat_G1V2';
        TRUNCATE TABLE Silver.erp_px_cat_G1V2;
        PRINT '>>Inserting Data Into Table:Silver.erp_px_cat_G1V2';
        INSERT INTO Silver.erp_px_cat_G1V2(
            ID,
            CAT,
            SUBCAT,
            MAINTENANCE
        )
        SELECT 
            ID,
            CAT,
            SUBCAT,
            MAINTENANCE
        FROM Bronze.erp_px_cat_G1V2;

        SET @end_time=GETDATE();

        PRINT'>>Loading Duration: '+CAST(DATEDIFF(SECOND,@start_time,@end_time) AS NVARCHAR)+ ' Seconds';
        PRINT'-------------------------------'

        SET @batch_end_time=GETDATE();

        PRINT'===========================================';
        PRINT'      Loading Silver Layer Completed'
        PRINT'>>Loading Duration: '+CAST(DATEDIFF(SECOND,@batch_start_time,@batch_end_time) AS NVARCHAR)+ ' Seconds';
        PRINT'===========================================';

    END TRY
    
    BEGIN CATCH
    PRINT'===========================================';
    PRINT'ERROR OCCURED DURING LOADIND SILVER LAYER';
    PRINT'Error Message: '+ ERROR_MESSAGE();
    PRINT'Error Number: '+ CAST(ERROR_NUMBER() AS NVARCHAR);
    PRINT'Error State: '+ CAST(ERROR_STATE() AS NVARCHAR);
    PRINT'===========================================';
    END CATCH
END
