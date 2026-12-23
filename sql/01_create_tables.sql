-- 1. People table
CREATE TABLE people (
    regional_manager VARCHAR(100) NOT NULL,
    region VARCHAR(50) PRIMARY KEY
);

-- 2. Orders table
CREATE TABLE orders (
    row_id INTEGER PRIMARY KEY,
    order_id VARCHAR(30) NOT NULL,
    order_date DATE NOT NULL,
    ship_date DATE NOT NULL,
    ship_mode VARCHAR(50) NOT NULL,
    customer_id VARCHAR(20) NOT NULL,
    customer_name VARCHAR(150) NOT NULL,
    segment VARCHAR(50) NOT NULL,
    country_region VARCHAR(50) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state_province VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    region VARCHAR(50) NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    category VARCHAR(50) NOT NULL,
    sub_category VARCHAR(100) NOT NULL,
    product_name TEXT NOT NULL,
    sales NUMERIC(15,4) NOT NULL,
    quantity INTEGER NOT NULL,
    discount NUMERIC(5,4) NOT NULL,
    profit NUMERIC(15,4) NOT NULL,

    CONSTRAINT fk_region
        FOREIGN KEY (region) REFERENCES people(region),

    CONSTRAINT chk_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_discount
        CHECK (discount BETWEEN 0 AND 1),

    CONSTRAINT chk_shipping_date
        CHECK (ship_date >= order_date)
);

-- 3. Returns table
CREATE TABLE returns (
    order_id VARCHAR(30) PRIMARY KEY,
    returned VARCHAR(10) NOT NULL,

    CONSTRAINT chk_returned
        CHECK (returned = 'Yes')
);