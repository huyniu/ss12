CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    stock INT
);

-- 2. TẠO BẢNG SALES
CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT
);

-- Thêm dữ liệu mẫu: Laptop còn 5 chiếc
INSERT INTO products (name, stock) VALUES ('Laptop', 5);

-- ==========================================
-- 3. VIẾT TRIGGER BEFORE INSERT
-- ==========================================

-- BƯỚC A: Viết hàm logic cho Trigger (Trigger Function)
CREATE OR REPLACE FUNCTION check_stock_before_insert()
RETURNS TRIGGER AS $$
DECLARE
    current_stock INT;
BEGIN
    -- Lấy số lượng tồn kho hiện tại của sản phẩm
    SELECT stock INTO current_stock 
    FROM products 
    WHERE product_id = NEW.product_id;

    -- Kiểm tra nếu số lượng mua (NEW.quantity) lớn hơn tồn kho
    IF NEW.quantity > current_stock THEN
        RAISE EXCEPTION 'Lỗi: Không đủ hàng trong kho! (Còn %, bạn mua %)', current_stock, NEW.quantity;
    END IF;

    -- Nếu đủ hàng thì cho phép đi tiếp
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- BƯỚC B: Gán hàm này vào bảng sales
CREATE TRIGGER trigger_check_stock
BEFORE INSERT ON sales
FOR EACH ROW
EXECUTE FUNCTION check_stock_before_insert();

-- 4. KIỂM TRA HOẠT ĐỘNG
-- Thử 1: Mua số lượng hợp lệ (2 chiếc) -> Chạy tốt
INSERT INTO sales (product_id, quantity) VALUES (1, 2);

-- Thử 2: Mua vượt quá tồn kho (Mua 10 chiếc trong khi chỉ còn 5)
-- Lệnh này sẽ văng ra lỗi đỏ do Trigger chặn lại
INSERT INTO sales (product_id, quantity) VALUES (1, 10);

-- Kiểm tra lại bảng sales (Chỉ thấy đơn hàng 2 chiếc được lưu)
SELECT * FROM sales;
