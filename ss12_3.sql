CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    stock INT
);

CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT
);

-- Giả sử ban đầu Laptop có 10 chiếc
INSERT INTO products (name, stock) VALUES ('Laptop', 10);

-- 1. VIẾT TRIGGER AFTER INSERT


-- BƯỚC A: Viết hàm xử lý việc trừ kho
CREATE OR REPLACE FUNCTION update_stock_after_sale()
RETURNS TRIGGER AS $$
BEGIN
    -- Cập nhật bảng products: Giảm stock đi bằng số lượng vừa bán (NEW.quantity)
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- BƯỚC B: Gán Trigger vào bảng sales (Chạy SAU KHI insert thành công)
CREATE TRIGGER trigger_update_stock
AFTER INSERT ON sales
FOR EACH ROW
EXECUTE FUNCTION update_stock_after_sale();

-- 2. KIỂM TRA KẾT QUẢ


-- Kiểm tra kho trước khi mua (Đang có 10)
SELECT * FROM products;

-- Thêm đơn hàng: Mua 3 chiếc Laptop
INSERT INTO sales (product_id, quantity) VALUES (1, 3);

-- Kiểm tra lại bảng products: Stock phải tự động giảm còn 7 (10 - 3 = 7)
SELECT * FROM products;

-- Kiểm tra bảng sales để xác nhận đơn hàng đã ghi nhận
SELECT * FROM sales;