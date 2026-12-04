-- Filtering, sorting, and aggregates
-- Key ideas:
-- WHERE filters rows | order by sorts | limit keeps the first few
-- COUNT, SUM, AVG, MIN, MAX = many rows in, ONE value out | GROUP BY = one result per group
-- WHERE filters rows BEFORE grouping | HAVING filters groups AFTER grouping
-- Run (terminal, inside day2):  
-- psql -U postgres -d shop -P pager=off -f demo_filter_aggregate.sql

-- Drop before creating, so the file can be ran multiple times without error
DROP TABLE IF EXISTS products;
CREATE TABLE products(
    name TEXT, qty INTEGER, price NUMERIC(10,2), shelf_id INTEGER, note TEXT
    );
INSERT INTO products (name, qty, price, shelf_id) VALUES
    ('Pencil', 40, 0.20, 1), ('Notebook', 15, 1.50, 1), ('Rice', 8, 3.00, 2),
    ('Plantain Chips', 20, 0.80, 2), ('Water', 50, 0.50, 3), ('Juice', 4, 2.50, 3);

-- WHERE with AND / OR
SELECT name, qty, price FROM product WHERE qty < 20 AND price > 1;
SELECT name FROM products WHERE price < 0.30 OR qty > 45;

-- Patterns and lists
SELECT name FROM products WHERE name LIKE 'P%';  -- starts with P (% = any characters): Pencil, Plantain Chips
SELECT name FROM products WHERE name LIKE '%e';  -- ends with e: Rice, Juice
SELECT name FROM products WHERE shelf_id IN (1, 3);   -- one of a list
SELECT name, price FROM product WHERE price BETWEEN 0.50 AND 2.50;   -- both ends are INCLUDED

-- --- STEP C: NULL means "no value": use IS NULL, never = NULL ---
UPDATE products SET note = 'local' WHERE name = 'Rice';   -- every other note is still NULL
SELECT name FROM products WHERE note IS NULL;              -- 5 rows
SELECT name FROM products WHERE note = NULL;        -- (0 rows): = NULL never matches
SELECT COUNT(*) AS all_rows, COUNT(note) AS with_note FROM products;   -- 6 and 1: COUNT(column) skips NULL

-- --- STEP D: ORDER BY and LIMIT ---
SELECT name, price FROM products ORDER BY price DESC LIMIT 3;   -- biggest first (ASC is the default)

-- --- STEP E: an aggregate on the whole table gives ONE row ---
SELECT COUNT(*) AS items, SUM(qty) AS total_qty, ROUND(AVG(price), 2) AS avg_price FROM products;

-- --- STEP F: GROUP BY = one result row per group ---
SELECT shelf_id, COUNT(*) AS items, ROUND(AVG(price), 2) AS avg_price
FROM products GROUP BY shelf_id ORDER BY shelf_id;

-- --- STEP G: WHERE (before grouping) versus HAVING (after grouping) ---
SELECT shelf_id, COUNT(*) AS items FROM products
WHERE price >= 0.80                    -- removes ROWS first
GROUP BY shelf_id ORDER BY shelf_id;
SELECT shelf_id, SUM(qty) AS total_qty FROM products
GROUP BY shelf_id
HAVING SUM(qty) > 50                   -- removes GROUPS afterwards
ORDER BY shelf_id;

-- -- --- STEP H: break it on purpose ---
SELECT name FROM products WHERE name = Rice;
-- ERROR:  column "rice" does not exist
SELECT shelf_id, name FROM products GROUP BY shelf_id;
-- ERROR:  column "product.name" must appear in the GROUP BY clause or be used in an aggregate function
SELECT shelf_id FROM products WHERE SUM(qty) > 50 GROUP BY shelf_id;
-- ERROR:  aggregate functions are not allowed in WHERE