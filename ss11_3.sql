CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    stock INT,
    price NUMERIC(10,2)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    total_amount NUMERIC(10,2),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    subtotal NUMERIC(10,2)
);

-- THÊM DỮ LIỆU MẪU
INSERT INTO products (product_name, stock, price)
VALUES ('Laptop', 5, 1000.00), ('Mouse', 10, 20.00);

-- ==========================================
-- 1. TRANSACTION ĐẶT HÀNG THÀNH CÔNG
-- ==========================================
BEGIN;

-- Giảm tồn kho (Laptop -2, Mouse -1)
UPDATE products SET stock = stock - 2 WHERE product_id = 1;
UPDATE products SET stock = stock - 1 WHERE product_id = 2;

-- Tạo hóa đơn (Tạm để total = 0, sẽ update sau)
INSERT INTO orders (customer_name, total_amount) 
VALUES ('Nguyen Van A', 0) RETURNING order_id; 
-- Giả sử order_id sinh ra là 1

-- Thêm chi tiết sản phẩm
INSERT INTO order_items (order_id, product_id, quantity, subtotal) VALUES (1, 1, 2, 2000.00);
INSERT INTO order_items (order_id, product_id, quantity, subtotal) VALUES (1, 2, 1, 20.00);

-- Cập nhật tổng tiền
UPDATE orders SET total_amount = 2020.00 WHERE order_id = 1;

COMMIT;

-- Kiểm tra kết quả
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM order_items;

-- ==========================================
-- 2. MÔ PHỎNG LỖI (HẾT HÀNG) VÀ ROLLBACK
-- ==========================================
-- Giảm tồn kho Laptop xuống 0 trước để tạo tình huống lỗi
UPDATE products SET stock = 0 WHERE product_id = 1;

BEGIN;

-- Khách muốn mua 2 Laptop nhưng stock = 0
-- Ở mức DB cơ bản, lệnh UPDATE vẫn chạy (stock thành -2)
UPDATE products SET stock = stock - 2 WHERE product_id = 1;

-- Nhưng nếu logic ứng dụng kiểm tra thấy stock < 0, ta gọi ROLLBACK
-- Hoặc nếu có Constraint CHECK (stock >= 0) thì nó sẽ báo lỗi tại đây
ROLLBACK;

-- Kiểm tra lại: Tồn kho Laptop vẫn phải là 0, không bị âm thành -2
SELECT * FROM products WHERE product_id = 1;