CREATE TABLE urg.suppliers (
    supplier_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL UNIQUE,
    contact_person VARCHAR(100) NOT NULL,
    email VARCHAR(250) NOT NULL,
    phone VARCHAR(20) NOT NULL);

CREATE TABLE urg.expense_categories (
    expense_category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(250));


CREATE TABLE urg.products (
    product_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id INTEGER NOT NULL REFERENCES urg.categories(categorie_id),
    brand_id INTEGER NOT NULL REFERENCES urg.brands(brand_id),
    product_name VARCHAR(100) NOT NULL,
    sku VARCHAR(20) NOT NULL UNIQUE
);


CREATE TABLE urg.employees (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    store_id INTEGER NOT NULL REFERENCES urg.stores(store_id),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    position VARCHAR(100) NOT NULL
);

CREATE TABLE urg.sales (
    sales_transaction_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER REFERENCES urg.customers(customer_id),
    store_id INTEGER NOT NULL REFERENCES urg.stores(store_id),
    employee_id INTEGER NOT NULL REFERENCES urg.employees(employee_id),
    transaction_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(20),
    total_amount NUMERIC(12,2) NOT NULL CHECK (total_amount >= 0)
);

CREATE TABLE urg.sale_details (
    sale_detail_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sales_transaction_id INTEGER NOT NULL REFERENCES urg.sales(sales_transaction_id),
    product_id INTEGER NOT NULL REFERENCES urg.products(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_selling_price NUMERIC(12,2) NOT NULL CHECK (unit_selling_price > 0),
    discount_amount NUMERIC(12,2) NOT NULL DEFAULT 0
        CHECK (discount_amount >= 0),
    subtotal NUMERIC(12,2) GENERATED ALWAYS AS (
        (quantity * unit_selling_price) - discount_amount
    ) STORED,
    CHECK (discount_amount <= quantity * unit_selling_price)
);

CREATE TABLE urg.expenses (
    expense_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    expense_category_id INTEGER NOT NULL
        REFERENCES urg.expense_categories(expense_category_id),
    store_id INTEGER NOT NULL REFERENCES urg.stores(store_id),
    expense_date DATE NOT NULL DEFAULT CURRENT_DATE,
    description VARCHAR(250) NOT NULL,
    total_amount NUMERIC(12,2) NOT NULL CHECK (total_amount > 0)
);

CREATE TABLE urg.expense_payments (
    expense_payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    expense_id INTEGER NOT NULL REFERENCES urg.expenses(expense_id),
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount_paid NUMERIC(12,2) NOT NULL CHECK (amount_paid > 0),
    payment_method VARCHAR(100) NOT NULL,
    payment_reference VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE urg.inventory (
    inventory_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    store_id INTEGER NOT NULL REFERENCES urg.stores(store_id),
    product_id INTEGER NOT NULL REFERENCES urg.products(product_id),
    amount_on_hand INTEGER NOT NULL DEFAULT 0 CHECK (amount_on_hand >= 0),
    reorder_level INTEGER NOT NULL CHECK (reorder_level >= 0),
    last_updated DATE NOT NULL DEFAULT CURRENT_DATE,
    UNIQUE (store_id, product_id)
);



CREATE TABLE urg.stock_movements (
    movement_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    store_id INTEGER NOT NULL REFERENCES urg.stores(store_id),
    product_id INTEGER NOT NULL REFERENCES urg.products(product_id),
    movement_date DATE NOT NULL DEFAULT CURRENT_DATE,
    movement_type VARCHAR(100) NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity <> 0),
    reference VARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE urg.purchase_orders (
    purchase_order_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id INTEGER NOT NULL REFERENCES urg.suppliers(supplier_id),
    store_id INTEGER NOT NULL REFERENCES urg.stores(store_id),
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    expected_delivery_date DATE NOT NULL,
    order_status VARCHAR(100) NOT NULL DEFAULT 'Pending',
    CHECK (expected_delivery_date >= order_date),
    CHECK (order_status IN ('Pending','Approved','Shipped','Delivered','Cancelled'))
);


CREATE TABLE urg.purchase_order_details (
    purchase_order_details_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    purchase_order_id INTEGER NOT NULL
        REFERENCES urg.purchase_orders(purchase_order_id),
    product_id INTEGER NOT NULL REFERENCES urg.products(product_id),
    quantity_ordered INTEGER NOT NULL CHECK (quantity_ordered > 0),
    unit_purchase_cost NUMERIC(12,2) NOT NULL CHECK (unit_purchase_cost > 0),
    subtotal NUMERIC(12,2) GENERATED ALWAYS AS (
        quantity_ordered * unit_purchase_cost
    ) STORED,
    UNIQUE (purchase_order_id, product_id)
);


CREATE TABLE urg.supplier_payments (
    supplier_payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    purchase_order_id INTEGER NOT NULL
        REFERENCES urg.purchase_orders(purchase_order_id),
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    amount_paid NUMERIC(12,2) NOT NULL CHECK (amount_paid > 0),
    payment_method VARCHAR(100) NOT NULL,
    payment_reference VARCHAR(100) NOT NULL UNIQUE
);

