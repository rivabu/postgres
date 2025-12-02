CREATE TABLE orders (
    id            BIGSERIAL PRIMARY KEY,
    customer_id   BIGINT NOT NULL,
    order_date    TIMESTAMP NOT NULL DEFAULT NOW(),
    status        VARCHAR(50) NOT NULL,
    total_amount  NUMERIC(12, 2) NOT NULL,
    created_at    TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE order_items (
    id            BIGSERIAL PRIMARY KEY,
    order_id      BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id    BIGINT NOT NULL,
    quantity      INT NOT NULL DEFAULT 1,
    unit_price    NUMERIC(12, 2) NOT NULL,
    created_at    TIMESTAMP NOT NULL DEFAULT NOW()
);

INSERT INTO orders (customer_id, order_date, status, total_amount)
SELECT
    (random() * 1000)::int + 1 AS customer_id,
    NOW() - (random() * INTERVAL '90 days') AS order_date,
    (ARRAY['pending', 'paid', 'shipped', 'delivered', 'cancelled'])[ceil(random() * 5)] AS status,
    (random() * 500 + 10)::numeric(12,2) AS total_amount
FROM generate_series(1, 100);

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT
    o.id AS order_id,
    (random() * 2000)::int + 1 AS product_id,          -- assume 2000 products
    ceil(random() * 5)::int AS quantity,               -- 1–5 units
    (random() * 100 + 5)::numeric(12,2) AS unit_price  -- unit price
FROM orders o,
     generate_series(1, (ceil(random() * 4) + 1)) g;   -- 2–5 items per order

--
-- Hash Join  (cost=4.25..15.62 rows=500 width=97) (actual time=2.721..25.345 rows=500.00 loops=1)
--   Hash Cond: (oi.order_id = orders.id)
--   Buffers: shared hit=7
--   ->  Seq Scan on order_items oi  (cost=0.00..10.00 rows=500 width=42) (actual time=0.025..7.155 rows=500.00 loops=1)
--         Buffers: shared hit=5
--   ->  Hash  (cost=3.00..3.00 rows=100 width=55) (actual time=2.650..2.686 rows=100.00 loops=1)
--         Buckets: 1024  Batches: 1  Memory Usage: 17kB
--         Buffers: shared hit=2
--         ->  Seq Scan on orders  (cost=0.00..3.00 rows=100 width=55) (actual time=0.019..1.279 rows=100.00 loops=1)
--               Buffers: shared hit=2
-- Planning:
--   Buffers: shared hit=4
-- Planning Time: 0.182 ms
-- Execution Time: 35.553 ms


-- Hash Join  (cost=4.25..15.62 rows=500 width=97) (actual time=2.629..24.585 rows=500.00 loops=1)
--   Hash Cond: (oi.order_id = orders.id)
--   Buffers: shared hit=7
--   ->  Seq Scan on order_items oi  (cost=0.00..10.00 rows=500 width=42) (actual time=0.026..7.214 rows=500.00 loops=1)
--         Buffers: shared hit=5
--   ->  Hash  (cost=3.00..3.00 rows=100 width=55) (actual time=2.555..2.593 rows=100.00 loops=1)
--         Buckets: 1024  Batches: 1  Memory Usage: 17kB
--         Buffers: shared hit=2
--         ->  Seq Scan on orders  (cost=0.00..3.00 rows=100 width=55) (actual time=0.019..1.252 rows=100.00 loops=1)
--               Buffers: shared hit=2
-- Planning:
--   Buffers: shared hit=4
-- Planning Time: 0.621 ms
-- Execution Time: 31.393 ms
