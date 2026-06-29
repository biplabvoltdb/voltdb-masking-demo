-- Step 5: demonstrate masking.

-- (a) Raw data as stored (what an unmasked / privileged query sees).
SELECT customer_id, full_name, email, phone, credit_card, ssn
FROM CUSTOMERS ORDER BY customer_id;

-- (b) Masked projection: only the last 4 chars/digits remain visible.
SELECT
    customer_id,
    full_name,
    mask_email(email)            AS email_masked,
    mask_last4digits(phone)      AS phone_masked,
    mask_last4digits(credit_card) AS card_masked,
    mask_generic(ssn)            AS ssn_masked
FROM CUSTOMERS
ORDER BY customer_id;
