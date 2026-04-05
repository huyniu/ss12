CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    price NUMERIC(10,2)
);

-- 2. TẠO LẠI BẢNG ORDERS
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT,
    total_amount NUMERIC
);

-- Thêm sản phẩm mẫu
INSERT INTO products (name, price) 
VALUES ('Chuột Gaming', 50.00), ('Bàn phím cơ', 150.00);

-- ==========================================
-- 3. VIẾT TRIGGER BEFORE INSERT
-- ==========================================

CREATE OR REPLACE FUNCTION calculate_total_amount()
RETURNS TRIGGER AS $$
DECLARE
    product_price NUMERIC;
BEGIN
    -- Lấy giá sản phẩm
    SELECT price INTO product_price 
    FROM products 
    WHERE product_id = NEW.product_id;

    -- Tự động tính tổng tiền vào cột total_amount của chính dòng đó
    NEW.total_amount := product_price * NEW.quantity;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_auto_calculate_total
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION calculate_total_amount();

-- ==========================================
-- 4. KIỂM TRA
-- ==========================================

-- Chèn thử đơn hàng (không cần nhập total_amount)
INSERT INTO orders (product_id, quantity) VALUES (1, 2);
INSERT INTO orders (product_id, quantity) VALUES (2, 5);

-- Kiểm tra kết quả
SELECT * FROM orders;