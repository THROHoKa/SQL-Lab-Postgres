BEGIN;

DROP TABLE IF EXISTS transition_rows, product_audit;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS trigger_products, products, customers;

CREATE TABLE products (
  product_id int PRIMARY KEY,
  product_name varchar(40) NOT NULL,
  model_year smallint NOT NULL,
  list_price decimal(10,2) NOT NULL
);
INSERT INTO products VALUES
  (101, 'Trail Bike', 2021, 600), (102, 'City Bike', 2023, 450);

CREATE TABLE customers (customer_id int PRIMARY KEY);
CREATE TABLE orders (
  order_id int PRIMARY KEY,
  customer_id int NOT NULL REFERENCES customers(customer_id)
);
CREATE TABLE order_items (
  order_id int NOT NULL REFERENCES orders(order_id),
  product_id int NOT NULL REFERENCES products(product_id),
  quantity int NOT NULL,
  list_price decimal(10,2) NOT NULL,
  discount decimal(4,2) NOT NULL,
  PRIMARY KEY (order_id, product_id)
);
INSERT INTO customers VALUES (1), (2), (3), (4), (5), (6);
INSERT INTO orders SELECT customer_id, customer_id FROM customers;
INSERT INTO order_items VALUES
  (1, 101, 1, 55, 0), (2, 101, 1, 20, 0), (3, 101, 1, 10, 0),
  (4, 102, 1, 5, 0), (5, 102, 1, 5, 0), (6, 102, 1, 5, 0);

CREATE TABLE trigger_products (
  product_id int PRIMARY KEY,
  product_name varchar(40) NOT NULL,
  list_price decimal(10,2) NOT NULL
);
INSERT INTO trigger_products SELECT product_id, product_name, list_price FROM products;
CREATE TABLE product_audit (product_id int NOT NULL);
CREATE TABLE transition_rows (
  row_version varchar(8) NOT NULL,
  product_id int NOT NULL,
  product_name varchar(40) NOT NULL,
  list_price decimal(10,2) NOT NULL
);

CREATE OR REPLACE FUNCTION getAge(product integer) RETURNS integer
LANGUAGE sql STABLE AS $$
  SELECT EXTRACT(YEAR FROM CURRENT_DATE)::integer - model_year
  FROM products WHERE product_id = product;
$$;

CREATE OR REPLACE FUNCTION getCustomerSales(customer integer) RETURNS numeric
LANGUAGE sql STABLE AS $$
  SELECT COALESCE(SUM(i.quantity * i.list_price * (1 - i.discount)), 0)
  FROM orders AS o JOIN order_items AS i USING (order_id)
  WHERE o.customer_id = customer;
$$;

CREATE OR REPLACE FUNCTION getABCLevel(level character) RETURNS numeric
LANGUAGE sql STABLE AS $$
  SELECT CASE level WHEN 'A' THEN 0.80 WHEN 'B' THEN 0.95 WHEN 'C' THEN 1.00 END
         * COALESCE(SUM(i.quantity * i.list_price * (1 - i.discount)), 0)
  FROM orders AS o JOIN order_items AS i USING (order_id);
$$;

CREATE OR REPLACE FUNCTION getCumulativeSales(customer integer) RETURNS numeric
LANGUAGE sql STABLE AS $$
  SELECT SUM(sales.value)
  FROM customers AS c
  CROSS JOIN LATERAL (VALUES (getCustomerSales(c.customer_id))) AS sales(value)
  WHERE sales.value >= getCustomerSales(customer);
$$;

CREATE OR REPLACE FUNCTION getCustomerClassification(customer integer) RETURNS character
LANGUAGE sql STABLE AS $$
  SELECT CASE WHEN sales <= getABCLevel('A') THEN 'A'
              WHEN sales <= getABCLevel('B') THEN 'B' ELSE 'C' END
  FROM (VALUES (getCumulativeSales(customer))) AS totals(sales)
  WHERE EXISTS (SELECT 1 FROM customers WHERE customer_id = customer);
$$;

CREATE OR REPLACE FUNCTION audit_new_product() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO product_audit SELECT product_id FROM new_products;
  RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION capture_product_versions() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP <> 'DELETE' THEN
    INSERT INTO transition_rows SELECT 'inserted', product_id, product_name, list_price FROM new_products;
  END IF;
  IF TG_OP <> 'INSERT' THEN
    INSERT INTO transition_rows SELECT 'deleted', product_id, product_name, list_price FROM old_products;
  END IF;
  RETURN NULL;
END;
$$;

CREATE TRIGGER audit_new_product AFTER INSERT ON trigger_products
REFERENCING NEW TABLE AS new_products FOR EACH STATEMENT
EXECUTE FUNCTION audit_new_product();
CREATE TRIGGER capture_product_insert AFTER INSERT ON trigger_products
REFERENCING NEW TABLE AS new_products FOR EACH STATEMENT
EXECUTE FUNCTION capture_product_versions();
CREATE TRIGGER capture_product_delete AFTER DELETE ON trigger_products
REFERENCING OLD TABLE AS old_products FOR EACH STATEMENT
EXECUTE FUNCTION capture_product_versions();
CREATE TRIGGER capture_product_update AFTER UPDATE ON trigger_products
REFERENCING OLD TABLE AS old_products NEW TABLE AS new_products FOR EACH STATEMENT
EXECUTE FUNCTION capture_product_versions();

CREATE OR REPLACE FUNCTION runTriggerDemo(operation text, audit_enabled boolean) RETURNS json
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, public, pg_temp AS $$
DECLARE
  snapshot json;
BEGIN
  IF operation IS NULL OR operation NOT IN ('audit', 'insert', 'delete', 'update') THEN
    RAISE EXCEPTION 'Unknown trigger demo operation.';
  END IF;

  BEGIN
    IF operation = 'audit' AND audit_enabled IS FALSE THEN
      ALTER TABLE public.trigger_products DISABLE TRIGGER audit_new_product;
    END IF;
    IF operation IN ('audit', 'insert') THEN
      INSERT INTO public.trigger_products VALUES (103, 'Cargo Bike', 900);
    ELSIF operation = 'delete' THEN
      DELETE FROM public.trigger_products WHERE product_id = 102;
    ELSE
      UPDATE public.trigger_products SET list_price = 650 WHERE product_id = 101;
    END IF;

    SELECT json_build_object(
      'products', COALESCE((SELECT json_agg(json_build_array(product_id, product_name, list_price) ORDER BY product_id)
        FROM public.trigger_products), '[]'::json),
      'audit', COALESCE((SELECT json_agg(json_build_array(product_id) ORDER BY product_id)
        FROM public.product_audit), '[]'::json),
      'inserted', COALESCE((SELECT json_agg(json_build_array(product_id, product_name, list_price) ORDER BY product_id)
        FROM public.transition_rows WHERE row_version = 'inserted'), '[]'::json),
      'deleted', COALESCE((SELECT json_agg(json_build_array(product_id, product_name, list_price) ORDER BY product_id)
        FROM public.transition_rows WHERE row_version = 'deleted'), '[]'::json)
    ) INTO snapshot;

    -- The exception rolls back changes to tables and trigger state while preserving the PL/pgSQL variable.
    RAISE SQLSTATE 'P0101';
  EXCEPTION WHEN SQLSTATE 'P0101' THEN
    RETURN snapshot;
  END;
END;
$$;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;
COMMIT;
