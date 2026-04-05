
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS accounts;

-- Tạo lại bảng tài khoản
CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    balance NUMERIC(12,2)
);

-- Tạo lại bảng lịch sử giao dịch
CREATE TABLE transactions (
    trans_id SERIAL PRIMARY KEY,
    account_id INT REFERENCES accounts(account_id),
    amount NUMERIC(12,2),
    trans_type VARCHAR(20), -- 'WITHDRAW' hoặc 'DEPOSIT'
    created_at TIMESTAMP DEFAULT NOW()
);

-- Thêm dữ liệu mẫu ban đầu
INSERT INTO accounts (customer_name, balance) 
VALUES ('Dinh Quoc Huy', 1000.00);

-- 1. TRANSACTION RÚT TIỀN THÀNH CÔNG

BEGIN;

-- Bước 1: Trừ tiền (Rút 200$)
UPDATE accounts 
SET balance = balance - 200 
WHERE account_id = 1;

-- Bước 2: Ghi log giao dịch
INSERT INTO transactions (account_id, amount, trans_type) 
VALUES (1, 200, 'WITHDRAW');

-- Bước 3: Xác nhận lưu thay đổi
COMMIT;

-- Xem kết quả (Số dư phải là 800)
SELECT 'Sau khi rut thanh cong' AS status, * FROM accounts;

-- 2. MÔ PHỎNG LỖI VÀ ROLLBACK

BEGIN;

-- Bước 1: Tạm thời trừ tiếp 100$ (Số dư tạm tính là 700)
UPDATE accounts 
SET balance = balance - 100 
WHERE account_id = 1;


INSERT INTO transactions (account_id, amount, trans_type) 
VALUES (999, 100, 'WITHDRAW');

ROLLBACK;

SELECT 'Ket qua cuoi cung sau Rollback' AS status, * FROM accounts;
SELECT * FROM transactions;