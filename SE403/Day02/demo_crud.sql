-- INSERT, SELECT, UPDATE, DELETE
-- Key ideas: INSERT = add | SELECT =read | UPDATE = change | DELETE = remove
-- Current directory: Day02
-- Command: psql -U postgres -d shop -P pager=off -f demo_crud.sql

-- Parent child table creation
DROP TABLE IF EXISTS product, shelf;
CREATE TABLE shelf (id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
name TEXT NOT NULL);

CREATE TABLE product(
    id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name        TEXT NOT NULL,
    qty         INTEGER NOT NULL DEFAULT 0,
    price       NUMERIC(10,2) NOT NULL, 
    shelf_id    INTEGER NOT NULL REFERENCES shelf (id)
);

-- Insert into parent first, then the child that points to it
INSERT INTO  shelf (name) VALUES ('Stationary'),('Food');
INSERT INTO product (name, qty, price, shelf_id)
VALUES ('Pencil', 40, 0.20, 1), ('Rice', 8, 3.00, 2), ('Juice', 4, 2.50, 2);

-- read rows
SELECT * FROM product;
SELECT name, price FROM product;

-- update
SELECT * FROM product WHERE name = 'Rice';
UPDATE product SET qty = qty + 10 WHERE name = 'Rice';
SELECT name, qty FROM products WHERE name = 'Rice';

-- delete
DELETE FROM product WHERE name = 'Juice';
SELECT name FROM product;

-- break it on purpose
INSERT INTO product (name, qty, price, shelf_id) VALUES ('Ghost', 1, 1.00, 99);
DELETE FROM shelf WHERE id = 2;
INSERT INTO shelf (name) VALUES ("Toys");   -- double quotes mean a column name, not text

UPDATE product SET qty = 99 WHERE name = 'rice';    -- UPDATE 0 (case matters; no error!)
UPDATE product SET qty = 0;              -- UPDATE 2: EVERY row changed
SELECT name, qty FROM product;           -- both qty are 0. There is no undo.