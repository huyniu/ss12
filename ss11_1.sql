-- ==========================================
-- 0. CHUẨN BỊ BẢNG VÀ DỮ LIỆU MẪU
-- ==========================================
CREATE TABLE flights (
    flight_id SERIAL PRIMARY KEY,
    flight_name VARCHAR(100),
    available_seats INT
);

CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    flight_id INT REFERENCES flights(flight_id),
    customer_name VARCHAR(100)
);

INSERT INTO flights (flight_name, available_seats)
VALUES ('VN123', 3), ('VN456', 2);

-- ==========================================
-- 1. TRANSACTION ĐẶT VÉ THÀNH CÔNG
-- ==========================================
BEGIN;

-- Giảm số ghế của chuyến bay 'VN123' đi 1
UPDATE flights 
SET available_seats = available_seats - 1 
WHERE flight_name = 'VN123';

-- Thêm bản ghi đặt vé cho khách 'Nguyen Van A'
-- (Giả sử flight_id của VN123 là 1)
INSERT INTO bookings (flight_id, customer_name) 
VALUES (1, 'Nguyen Van A');

-- Lưu thay đổi
COMMIT;

-- Kiểm tra dữ liệu sau khi thành công
SELECT * FROM flights;
SELECT * FROM bookings;

-- ==========================================
-- 2. MÔ PHỎNG LỖI VÀ ROLLBACK
-- ==========================================
BEGIN;

-- Giảm tiếp số ghế của 'VN123'
UPDATE flights 
SET available_seats = available_seats - 1 
WHERE flight_name = 'VN123';

-- Cố tình nhập sai flight_id (ví dụ 999 không tồn tại) để gây lỗi
-- Lệnh này sẽ báo lỗi Foreign Key Constraint
INSERT INTO bookings (flight_id, customer_name) 
VALUES (999, 'Nguyen Van B'); 

-- Hủy bỏ toàn bộ thay đổi (số ghế sẽ quay về trạng thái trước BEGIN)
ROLLBACK;

-- Kiểm tra lại để chứng minh số ghế KHÔNG thay đổi sau khi Rollback
SELECT * FROM flights WHERE flight_name = 'VN123';
SELECT * FROM bookings;
