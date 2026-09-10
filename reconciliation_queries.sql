INSERT INTO lnd.reconciliation_results
    (table_name, key_column, src_id, trg_id, reconciliation_status)
SELECT
    's1_channels' AS table_name,
    'channel_id' AS key_column,
    src.channel_id AS src_id,
    trg.channel_id AS trg_id,
    CASE
        WHEN src.channel_id IS NULL THEN 'Only in target'
        WHEN trg.channel_id IS NULL THEN 'Only in source'
        WHEN src.channel_name <> trg.channel_name
            THEN 'Mismatch in channel_name'
        WHEN src.channel_location <> trg.channellocation
            THEN 'Mismatch in channellocation'
        ELSE 'Match'
    END AS reconciliation_status
FROM lnd.lnd_s1_channels trg
FULL OUTER JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT channel_id, channel_name, channel_location
         FROM s1.s1_channels'
    ) AS src(
        channel_id VARCHAR(256),
        channel_name VARCHAR(256),
        channel_location VARCHAR(256)
    )
) src
ON src.channel_id = trg.channel_id
WHERE src.channel_id IS NULL
   OR trg.channel_id IS NULL
   OR src.channel_name <> trg.channel_name
   OR src.channel_location <> trg.channellocation;

SELECT *
FROM lnd.reconciliation_results
WHERE table_name = 's1_channels'
ORDER BY reconciliation_status, src_id, trg_id;


INSERT INTO lnd.reconciliation_results
    (table_name, key_column, src_id, trg_id, reconciliation_status)
SELECT 
    's1_clients' AS table_name,
    'client_id' AS key_column,
    src.client_id AS src_id,
    trg.client_id AS trg_id,
    CASE
        WHEN src.client_id IS NULL THEN 'Only in target'
        WHEN trg.client_id IS NULL THEN 'Only in source'
        WHEN src.first_name <> trg.first_name THEN 'Mismatch in first_name'
        WHEN src.last_name <> trg.last_name THEN 'Mismatch in last_name'
        ELSE 'Match'
    END AS reconciliation_status
FROM lnd.lnd_s1_clients trg
FULL OUTER JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT client_id, first_name, middle_name, last_name, email, phone, first_purchase
         FROM s1.s1_clients'
    ) AS src(
        client_id VARCHAR(256),
        first_name VARCHAR(256),
        middle_name VARCHAR(256),
        last_name VARCHAR(256),
        email VARCHAR(256),
        phone VARCHAR(256),
        first_purchase VARCHAR(256)
    )
) src
ON src.client_id = trg.client_id
WHERE src.client_id IS NULL 
   OR trg.client_id IS NULL
   OR src.first_name <> trg.first_name
   OR src.last_name <> trg.last_name;

   SELECT *
FROM lnd.reconciliation_results
WHERE table_name = 's1_clients'
ORDER BY reconciliation_status, src_id, trg_id;

INSERT INTO lnd.reconciliation_results
    (table_name, key_column, src_id, trg_id, reconciliation_status)
SELECT 
    's1_products' AS table_name,
    'product_id' AS key_column,
    src.product_id AS src_id,
    trg.product_id AS trg_id,
    CASE
        WHEN src.product_id IS NULL THEN 'Only in target'
        WHEN trg.product_id IS NULL THEN 'Only in source'
        WHEN src.product_name <> trg.product_name
            THEN 'Mismatch in product_name'
        WHEN src.cost <> trg.cost
            THEN 'Mismatch in cost'
        ELSE 'Match'
    END AS reconciliation_status
FROM lnd.lnd_s1_products trg
FULL OUTER JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT product_id, cost, product_name
         FROM s1.s1_products'
    ) AS src(
        product_id VARCHAR(256),
        cost VARCHAR(256),
        product_name VARCHAR(256)
    )
) src
ON src.product_id = trg.product_id
WHERE src.product_id IS NULL 
   OR trg.product_id IS NULL
   OR src.product_name <> trg.product_name
   OR src.cost <> trg.cost;
   SELECT *
FROM lnd.reconciliation_results
WHERE table_name = 's1_products'
ORDER BY reconciliation_status, src_id, trg_id;


INSERT INTO lnd.reconciliation_results
    (table_name, key_column, src_id, trg_id, reconciliation_status)
SELECT
    's1_sales' AS table_name,
    'client_id,channel_id,sale_date,product_id,purchase_date' AS key_column,
    CONCAT_WS('|',
        src.client_id,
        src.channel_id,
        src.sale_date,
        src.product_id,
        src.purchase_date
    ) AS src_id,
    CONCAT_WS('|',
        trg.client_id,
        trg.channel_id,
        trg.sale_date,
        trg.product_id,
        trg.purchase_date
    ) AS trg_id,
    CASE
        WHEN src.client_id IS NULL THEN 'Only in target'
        WHEN trg.client_id IS NULL THEN 'Only in source'
        ELSE 'Mismatch'
    END AS reconciliation_status
FROM lnd.lnd_s1_sales trg
FULL OUTER JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT client_id, channel_id, sale_date, units, product_id, purchase_date
         FROM s1.s1_sales'
    ) AS src(
        client_id VARCHAR(256),
        channel_id VARCHAR(256),
        sale_date VARCHAR(256),
        units VARCHAR(256),
        product_id VARCHAR(256),
        purchase_date VARCHAR(256)
    )
) src
ON src.client_id = trg.client_id
AND src.channel_id = trg.channel_id
AND src.sale_date = trg.sale_date
AND src.product_id = trg.product_id
AND src.purchase_date = trg.purchase_date
WHERE src.client_id IS NULL
   OR trg.client_id IS NULL;

   SELECT *
FROM lnd.reconciliation_results
WHERE table_name = 's1_sales'
ORDER BY reconciliation_status, src_id, trg_id;


SELECT
    src.client_id,
    src.channel_id,
    src.sale_date,
    src.product_id,
    src.purchase_date,
    src.units AS src_units,
    trg.units AS trg_units
FROM lnd.lnd_s1_sales trg
JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT client_id, channel_id, sale_date, units, product_id, purchase_date
         FROM s1.s1_sales'
    ) AS src(
        client_id VARCHAR(256),
        channel_id VARCHAR(256),
        sale_date VARCHAR(256),
        units VARCHAR(256),
        product_id VARCHAR(256),
        purchase_date VARCHAR(256)
    )
) src
ON src.client_id = trg.client_id
AND src.channel_id = trg.channel_id
AND src.sale_date = trg.sale_date
AND src.product_id = trg.product_id
AND src.purchase_date = trg.purchase_date
WHERE src.units IS DISTINCT FROM trg.units;


INSERT INTO lnd.reconciliation_results
    (table_name, key_column, src_id, trg_id, reconciliation_status)
SELECT
    's2_channels' AS table_name,
    'channel_id' AS key_column,
    src.channel_id AS src_id,
    trg.channel_id AS trg_id,
    CASE
        WHEN src.channel_id IS NULL THEN 'Only in target'
        WHEN trg.channel_id IS NULL THEN 'Only in source'
        WHEN src.channel_name <> trg.channel_name
            THEN 'Mismatch in channel_name'
        WHEN src.location_id <> trg.location_id
            THEN 'Mismatch in location_id'
        ELSE 'Match'
    END AS reconciliation_status
FROM lnd.lnd_s2_channels trg
FULL OUTER JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT channel_id, channel_name, location_id
         FROM s2.s2_channels'
    ) AS src(
        channel_id VARCHAR(256),
        channel_name VARCHAR(256),
        location_id VARCHAR(256)
    )
) src
ON src.channel_id = trg.channel_id
WHERE src.channel_id IS NULL
   OR trg.channel_id IS NULL
   OR src.channel_name <> trg.channel_name
   OR src.location_id <> trg.location_id;

   SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'lnd'
  AND table_name = 'lnd_s2_client_sales'
ORDER BY ordinal_position;

INSERT INTO lnd.reconciliation_results
    (table_name, key_column, src_id, trg_id, reconciliation_status)
SELECT
    's2_client_sales' AS table_name,
    'client_id,channel_id,saled_at,product_id,sold_date' AS key_column,
    CONCAT_WS('|',
        src.client_id,
        src.channel_id,
        src.saled_at,
        src.product_id,
        src.sold_date
    ) AS src_id,
    CONCAT_WS('|',
        trg.client_id,
        trg.channel_id,
        trg.saled_at,
        trg.product_id,
        trg.sold_date
    ) AS trg_id,
    CASE
        WHEN src.client_id IS NULL THEN 'Only in target'
        WHEN trg.client_id IS NULL THEN 'Only in source'
        WHEN src.product_name <> trg.product_name
            THEN 'Mismatch in product_name'
        WHEN src.product_price <> trg.product_price
            THEN 'Mismatch in product_price'
        WHEN src.product_amount <> trg.product_amount
            THEN 'Mismatch in product_amount'
        ELSE 'Mismatch'
    END AS reconciliation_status
FROM lnd.lnd_s2_client_sales trg
FULL OUTER JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT client_id, channel_id, saled_at, product_id,
                product_name, product_price, product_amount, sold_date
         FROM s2.s2_client_sales'
    ) AS src(
        client_id VARCHAR(256),
        channel_id VARCHAR(256),
        saled_at VARCHAR(256),
        product_id VARCHAR(256),
        product_name VARCHAR(256),
        product_price VARCHAR(256),
        product_amount VARCHAR(256),
        sold_date VARCHAR(256)
    )
) src
ON src.client_id = trg.client_id
AND src.channel_id = trg.channel_id
AND src.saled_at = trg.saled_at
AND src.product_id = trg.product_id
AND src.sold_date = trg.sold_date
WHERE src.client_id IS NULL
   OR trg.client_id IS NULL
   OR src.product_name <> trg.product_name
   OR src.product_price <> trg.product_price
   OR src.product_amount <> trg.product_amount;


   SELECT *
FROM lnd.reconciliation_results
WHERE table_name = 's2_client_sales'
ORDER BY reconciliation_status, src_id;


SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'lnd'
  AND table_name = 'lnd_s2_clients'
ORDER BY ordinal_position;


INSERT INTO lnd.reconciliation_results
    (table_name, key_column, src_id, trg_id, reconciliation_status)
SELECT
    's2_clients' AS table_name,
    'client_id' AS key_column,
    src.client_id AS src_id,
    trg.client_id AS trg_id,
    CASE
        WHEN src.client_id IS NULL THEN 'Only in target'
        WHEN trg.client_id IS NULL THEN 'Only in source'
        WHEN src.first_name <> trg.first_name
            THEN 'Mismatch in first_name'
        WHEN src.last_name <> trg.last_name
            THEN 'Mismatch in last_name'
        WHEN src.email <> trg.email
            THEN 'Mismatch in email'
        WHEN src.phone_code <> trg.phone_code
            THEN 'Mismatch in phone_code'
        WHEN src.phone_number <> trg.phone_number
            THEN 'Mismatch in phone_number'
        WHEN src.first_purchase <> trg.first_purchase
            THEN 'Mismatch in first_purchase'
        WHEN src.valid_from <> trg.valid_from
            THEN 'Mismatch in valid_from'
        WHEN src.valid_to <> trg.valid_to
            THEN 'Mismatch in valid_to'
        ELSE 'Mismatch'
    END AS reconciliation_status
FROM lnd.lnd_s2_clients trg
FULL OUTER JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT client_id, first_name, last_name, email,
                phone_code, phone_number, first_purchase,
                valid_from, valid_to
         FROM s2.s2_clients'
    ) AS src(
        client_id VARCHAR(256),
        first_name VARCHAR(256),
        last_name VARCHAR(256),
        email VARCHAR(256),
        phone_code VARCHAR(256),
        phone_number VARCHAR(256),
        first_purchase VARCHAR(256),
        valid_from VARCHAR(256),
        valid_to VARCHAR(256)
    )
) src
ON src.client_id = trg.client_id
WHERE src.client_id IS NULL
   OR trg.client_id IS NULL
   OR src.first_name <> trg.first_name
   OR src.last_name <> trg.last_name
   OR src.email <> trg.email
   OR src.phone_code <> trg.phone_code
   OR src.phone_number <> trg.phone_number
   OR src.first_purchase <> trg.first_purchase
   OR src.valid_from <> trg.valid_from
   OR src.valid_to <> trg.valid_to;

   SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'lnd'
  AND table_name = 'lnd_s2_locations'
ORDER BY ordinal_position;


INSERT INTO lnd.reconciliation_results
    (table_name, key_column, src_id, trg_id, reconciliation_status)
SELECT
    's2_locations' AS table_name,
    'location_id' AS key_column,
    src.location_id AS src_id,
    trg.location_id AS trg_id,
    CASE
        WHEN src.location_id IS NULL THEN 'Only in target'
        WHEN trg.location_id IS NULL THEN 'Only in source'
        WHEN src.location_name <> trg.location_name
            THEN 'Mismatch in location_name'
        ELSE 'Mismatch'
    END AS reconciliation_status
FROM lnd.lnd_s2_locations trg
FULL OUTER JOIN (
    SELECT *
    FROM dblink(
        'dbname=dwh_src_hw_db user=postgres password=0000 host=localhost',
        'SELECT location_id, location_name
         FROM s2.s2_locations'
    ) AS src(
        location_id VARCHAR(256),
        location_name VARCHAR(256)
    )
) src
ON src.location_id = trg.location_id
WHERE src.location_id IS NULL
   OR trg.location_id IS NULL
   OR src.location_name <> trg.location_name;

   SELECT *
FROM lnd.reconciliation_results
WHERE table_name = 's2_locations'
ORDER BY reconciliation_status, src_id;


SELECT
    table_name,
    reconciliation_status,
    COUNT(*) AS discrepancy_count
FROM lnd.reconciliation_results
GROUP BY table_name, reconciliation_status
ORDER BY table_name, reconciliation_status;