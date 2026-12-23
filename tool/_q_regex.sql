WITH pay AS (
  SELECT 0 AS x
)
SELECT
  ('100000.00' ~ '^[0-9]+(\.[0-9]+)?$') AS accepts_00,
  ('100000'    ~ '^[0-9]+(\.[0-9]+)?$') AS accepts_int,
  ('100000.50' ~ '^[0-9]+(\.[0-9]+)?$') AS accepts_frac,
  ('-1'        ~ '^[0-9]+(\.[0-9]+)?$') AS rejects_neg,
  ('1e5'       ~ '^[0-9]+(\.[0-9]+)?$') AS rejects_exp,
  (('100000.00'::text) ~ '^[0-9]+(\.[0-9]+)?$') AS json_ok;
