-- Step 3 (after LOAD CLASSES): table + scalar masking functions.

-- A customer table holding sensitive PII columns.
CREATE TABLE CUSTOMERS (
    customer_id   INTEGER      NOT NULL,
    full_name     VARCHAR(128) NOT NULL,
    email         VARCHAR(128),
    phone         VARCHAR(32),
    credit_card   VARCHAR(32),
    ssn           VARCHAR(16),
    PRIMARY KEY (customer_id)
);
PARTITION TABLE CUSTOMERS ON COLUMN customer_id;

-- Register the UDFs (classes were loaded via LOAD CLASSES in run_demo.sh).
CREATE FUNCTION mask_generic     FROM METHOD myapp.functions.MaskingUtils.maskString;
CREATE FUNCTION mask_last4digits FROM METHOD myapp.functions.MaskingUtils.maskLast4Digits;
CREATE FUNCTION mask_email       FROM METHOD myapp.functions.MaskingUtils.maskEmail;
