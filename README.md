# VoltDB Column-Masking Demo

Demonstrates **query-time data masking** of sensitive PII columns (email, phone,
credit card, SSN) using VoltDB scalar **user-defined functions (UDFs)**.
Only the last few characters/digits stay visible; the rest is masked with `*`.

## Contents

| File | Purpose |
|------|---------|
| `src/myapp/functions/MaskingUtils.java` | UDF source — `maskString`, `maskLast4Digits`, `maskEmail` |
| `01_reset.sql` | Drops any prior procedure/functions/tables (re-runnable) |
| `02_schema.sql` | Creates `CUSTOMERS` table and registers the 3 functions |
| `03_data.sql` | Sample rows |
| `04_queries.sql` | Raw vs. masked SELECTs |
| `run_demo.sh` | Compiles, loads, and runs everything end-to-end |
| `masking-udf.jar` | Built artifact (produced by `run_demo.sh`) |

## Prerequisites

VoltDB 14.0.1 already running and reachable on `localhost:21212`.

## Run

```bash
cd /Users/biplab/Downloads/voltdb-mac-14.0.1-x86_64/masking_demo
./run_demo.sh
```

## Functions

| SQL function | Method | Behavior | Example |
|--------------|--------|----------|---------|
| `mask_generic(s)` | `maskString` | Keep last 4 chars | `123-45-6789` → `*******6789` |
| `mask_last4digits(s)` | `maskLast4Digits` | Keep last 4 *digits*, preserve separators | `4111-1111-1111-1234` → `****-****-****-1234` |
| `mask_email(s)` | `maskEmail` | Keep first char + domain | `john.doe@example.com` → `j*******@example.com` |

Use them in any query, e.g.:

```sql
SELECT customer_id, mask_email(email), mask_last4digits(credit_card)
FROM CUSTOMERS;
```

## Implementation notes

- VoltDB scalar UDFs are implemented as **non-static (instance) methods** in a
  class with a public no-arg constructor. Static methods are not discovered
  ("Cannot find the implementation method ...").
- The UDF is compiled with `--release 11` for bytecode compatibility, packaged
  into a jar, then `LOAD CLASSES <jar>` followed by `CREATE FUNCTION ... FROM
  METHOD ...`.
- Functions must be dropped **before** reloading their classes; procedures that
  reference a function must be dropped before the function.
