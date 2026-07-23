-- Schema + seed data for the car dealership app.
-- The application has no migrations; these are the tables/columns the
-- models in src/models/*.php expect. Safe to run multiple times.

CREATE TABLE IF NOT EXISTS userinfo (
    id       SERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    email    VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone    VARCHAR(32),
    role     VARCHAR(32) NOT NULL DEFAULT 'User'
);

CREATE TABLE IF NOT EXISTS cars_inventory (
    id             SERIAL PRIMARY KEY,
    brand          VARCHAR(255) NOT NULL,
    model          VARCHAR(255) NOT NULL,
    color          VARCHAR(255) NOT NULL,
    price          INTEGER NOT NULL,
    stock_quantity INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS carsales (
    id           SERIAL PRIMARY KEY,
    car_brand    VARCHAR(255) NOT NULL,
    car_model    VARCHAR(255) NOT NULL,
    car_color    VARCHAR(255) NOT NULL,
    car_price    INTEGER NOT NULL,
    client_name  VARCHAR(255) NOT NULL,
    client_phone VARCHAR(32) NOT NULL
);

-- Seed inventory (only if empty) so the home page has cars to buy.
INSERT INTO cars_inventory (brand, model, color, price, stock_quantity)
SELECT * FROM (VALUES
    ('Lada',    'Vesta',   'White', 1500000, 5),
    ('Lada',    'Granta',  'Black', 1200000, 3),
    ('Toyota',  'Camry',   'Grey',  3500000, 2),
    ('Kia',     'Rio',     'Red',   1800000, 4),
    ('BMW',     'X5',      'Blue',  8500000, 1)
) AS v(brand, model, color, price, stock_quantity)
WHERE NOT EXISTS (SELECT 1 FROM cars_inventory);
