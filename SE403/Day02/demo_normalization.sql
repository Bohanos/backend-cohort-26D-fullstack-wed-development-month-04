-- ===== NORMALISATION (1NF, 2NF, 3NF) =====
-- THE PROBLEM: the same fact is stored in many places. Change one copy and the copies disagree.
-- THE FIX, in one line each:
--   1NF = one value per cell          (no lists like 'Pencil, Rice')
--   2NF = depend on the WHOLE key     (matters only when the key has 2 or more columns)
--   3NF = depend on NOTHING but the key
--   Memory line: "the key, the whole key, and nothing but the key"
-- Run (terminal, inside day2):  psql -U postgres -d shop -P pager=off -f demo_normalization.sql

DROP TABLE IF EXISTS sale_bad, sale_1nf, sale_line, sale, product_flat, product, shelf;

-- --- STEP A: 1NF. BEFORE: a list inside one cell ---
CREATE TABLE sale_bad (sale_id INTEGER PRIMARY KEY, customer TEXT, items TEXT);
INSERT INTO sale_bad VALUES (1, 'Ada', 'Pencil, Rice'), (2, 'Chi', 'Rice Cake');
SELECT sale_id, customer, items FROM sale_bad WHERE items LIKE '%Rice%';   -- Ada AND Chi: WRONG (Rice Cake is not Rice)

-- 1NF AFTER: one value per cell, so one row per item
CREATE TABLE sale_1nf (sale_id INTEGER, customer TEXT, item_name TEXT, PRIMARY KEY (sale_id, item_name));
INSERT INTO sale_1nf VALUES (1, 'Ada', 'Pencil'), (1, 'Ada', 'Rice'), (2, 'Chi', 'Rice Cake');
SELECT sale_id, customer FROM sale_1nf WHERE item_name = 'Rice';    -- Ada only: correct

-- --- STEP B: 2NF. BEFORE: the customer is repeated for every item of the same sale ---
-- The key is (sale_id, item_name), but customer depends on sale_id ONLY (part of the key).
UPDATE sale_1nf SET customer = 'Adaeze' WHERE sale_id = 1 AND item_name = 'Pencil';   -- we fixed ONE copy
SELECT customer, item_name FROM sale_1nf WHERE sale_id = 1 ORDER BY item_name DESC LIMIT 2;        -- two names, one person!

-- 2NF AFTER: the customer is stored ONCE, in its own table
CREATE TABLE sale (sale_id INTEGER PRIMARY KEY, customer TEXT);
CREATE TABLE sale_line (sale_id INTEGER REFERENCES sale (sale_id), item_name TEXT, PRIMARY KEY (sale_id, item_name));
INSERT INTO sale VALUES (99, 'Ada'), (2, 'Chi');
INSERT INTO sale_line VALUES (1, 'Pencil'), (1, 'Rice'), (99, 'Rice Cake');
UPDATE sale SET customer = 'Adaeze' WHERE sale_id = 1;     -- ONE change in ONE place
SELECT * FROM sale ORDER BY sale_id;
DROP TABLE sal;

-- --- STEP C: 3NF. BEFORE: shelf_name depends on shelf_id, NOT on the product id ---
CREATE TABLE product_flat (id INTEGER PRIMARY KEY, name TEXT, shelf_id INTEGER, shelf_name TEXT);
INSERT INTO product_flat VALUES (1, 'Pencil', 1, 'Stationery'), (2, 'Notebook', 1, 'Stationery'), (3, 'Rice', 2, 'Food');
UPDATE product_flat SET shelf_name = 'Stationary' WHERE id = 1;     -- a typo in ONE copy
SELECT shelf_id, shelf_name FROM product_flat ORDER BY id;          -- shelf 1 now has two names

-- 3NF AFTER: shelf_name lives only in the shelf table (shelf = category, product = item on the slide)
CREATE TABLE shelf (id INTEGER PRIMARY KEY, name TEXT);
CREATE TABLE product (id INTEGER PRIMARY KEY, name TEXT, shelf_id INTEGER REFERENCES shelf (id));
INSERT INTO shelf VALUES (1, 'Stationery'), (2, 'Food');
INSERT INTO product VALUES (1, 'Pencil', 1), (2, 'Notebook', 1), (3, 'Rice', 2);
UPDATE shelf SET name = 'Stationery and Office' WHERE id = 1;       -- ONE change in ONE place
SELECT * FROM shelf ORDER BY id;

-- --- STEP D: break it on purpose ---
INSERT INTO sale_line VALUES (99, 'Rice');                  -- a line for a sale that does not exist
-- ERROR:  insert or update on table "sale_line" violates foreign key constraint "sale_line_sale_id_fkey"
DELETE FROM sale WHERE sale_id = 1;                         -- sale 1 still has lines
-- ERROR:  update or delete on table "sale" violates foreign key constraint "sale_line_sale_id_fkey" on table "sale_line"
-- (To see names and items together again, you use a join: Day 3.)