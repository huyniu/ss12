CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    owner_name VARCHAR(100),
    balance NUMERIC(10,2)
);

INSERT INTO accounts (owner_name, balance)
VALUES ('A', 500.00), ('B', 300.00);

-- 1. THỰC HIỆN GIAO DỊCH CHUYỂN TIỀN HỢP LỆ
BEGIN;

-- Giảm số dư tài khoản A đi 100
UPDATE accounts SET balance = balance - 100 WHERE owner_name = 'A';

-- Tăng số dư tài khoản B thêm 100
UPDATE accounts SET balance = balance + 100 WHERE owner_name = 'B';

-- Hoàn tất giao dịch
COMMIT;

-- Kiểm tra số dư mới (A còn 400, B lên 400)
SELECT * FROM accounts;


-- THỬ MÔ PHỎNG LỖI VÀ ROLLBACK

BEGIN;

-- Giảm số dư tài khoản A thêm 100 (tạm thời còn 300)
UPDATE accounts SET balance = balance - 100 WHERE owner_name = 'A';


-- Trong thực tế, nếu code ứng dụng thấy ID không tồn tại sẽ gọi ROLLBACK
UPDATE accounts SET balance = balance + 100 WHERE account_id = 999;

-- Gọi ROLLBACK khi xảy ra lỗi
ROLLBACK;

-- Kiểm tra lại số dư (Phải còn nguyên A=400, B=400 như sau bước 1)
SELECT * FROM accounts;