-- Step 1: clean slate so the demo is fully re-runnable.
-- Procedures that reference the functions must be dropped first, then the
-- functions (before reloading the classes they reference), then the tables.
DROP PROCEDURE GetCustomersSafe IF EXISTS;
DROP FUNCTION mask_generic IF EXISTS;
DROP FUNCTION mask_email IF EXISTS;
DROP FUNCTION mask_last4digits IF EXISTS;
DROP TABLE CUSTOMERS IF EXISTS;
DROP TABLE CUSTOMER_PII IF EXISTS;
