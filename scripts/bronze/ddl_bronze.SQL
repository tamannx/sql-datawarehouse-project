/*
=========================================================================
DDL Script: Create Bronze Table
=========================================================================
Script Purpose:
    This script creates table in 'Bronze' schema, droping existing tables
    if they already exist.
    Run this script to re-define the DDL structure of 'Bronze' tables
=========================================================================
*/

if OBJECT_ID('Bronze.crm_cust_info','U') is not null --'U' stands for user defined table
drop table Bronze.crm_cust_info;
 
CREATE TABLE Bronze.crm_cust_info (
	cst_id int,
	cst_key	nvarchar(50),
	cst_firstname nvarchar(50),
	cst_lastname nvarchar(50),
	cst_marital_status nvarchar(50),
	cst_gndr nvarchar(50),
	cst_create_date date
);
 
if OBJECT_ID('Bronze.crm_prd_info','U') is not null 
drop table Bronze.crm_prd_info;
CREATE TABLE Bronze.crm_prd_info (
	prd_id int,
	prd_key nvarchar(50),
	prd_nm nvarchar(50),	
	prd_cost int,
	prd_line nvarchar(50),
	prd_start_dt datetime,	
	prd_end_dt datetime
);

if OBJECT_ID('Bronze.crm_sales_details','U') is not null
drop table Bronze.crm_sales_details; 
CREATE TABLE Bronze.crm_sales_details(
sls_ord_num nvarchar(50),
sls_prd_key nvarchar(50),
sls_cust_id	int ,
sls_order_dt int,
sls_ship_dt int,
sls_due_dt int,
sls_sales int,
sls_quantity int,
sls_price int
);

if OBJECT_ID('Bronze.erp_cust_AZ12','U') is not null 
drop table Bronze.erp_cust_AZ12;
create table Bronze.erp_cust_AZ12(
CID nvarchar(50),
BDATE date,
GEN nvarchar(50)
);

if OBJECT_ID('Bronze.erp_loc_A101','U') is not null		
drop table Bronze.erp_loc_A101;
create table Bronze.erp_loc_A101(
CID nvarchar(50),
CNTRY nvarchar(50)
);

if OBJECT_ID('Bronze.erp_px_cat_G1V2','U') is not null 
drop table Bronze.erp_px_cat_G1V2;
create table Bronze.erp_px_cat_G1V2(
ID nvarchar(50),
CAT nvarchar(50),
SUBCAT nvarchar(50),
MAINTENANCE nvarchar(50)
);
