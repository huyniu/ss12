CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    balance NUMERIC(12,2)
);

CREATE TABLE transactions (
    trans_id SERIAL PRIMARY KEY,
    account_id INT REFERENCES accounts(account_id),
    amount NUMERIC(12,2),
    trans_type VARCHAR(20), -- 'WITHDRAW' hoặc 'DEPOSIT'
    created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO accounts (customer_name, balance) 
VALUES ('Dinh Quoc Huy', 1000.00);

-- 1. TRANSACTION RÚT TIỀN THÀNH CÔNG

BEGIN;

-- Kiểm tra và trừ tiền (Rút 200$)
UPDATE accounts 
SET balance = balance - 200 
WHERE account_id = 1 AND balance >= 200;

-- Ghi log vào bảng transactions
INSERT INTO transactions (account_id, amount, trans_type) 
VALUES (1, 200, 'WITHDRAW');

-- Hoàn tất
COMMIT;

-- Kiểm tra: Balance còn 800 và có 1 dòng log
SELECT * FROM accounts;
SELECT * FROM transactions;

-- ==========================================
-- 2. MÔ PHỎNG LỖI (GHI LOG THẤT BẠI) VÀ ROLLBACK
-- ==========================================
BEGIN;

-- B1: Trừ tiền tiếp 100$ (Tạm thời balance còn 700)
UPDATE accounts 
SET balance = balance - 100 
WHERE account_id = 1;

-- B2: Cố ý chèn sai account_id (ví dụ 999) để gây lỗi Foreign Key
INSERT INTO transactions (account_id, amount, trans_type) 
VALUES (999, 100, 'WITHDRAW');

-- B3: Khi lệnh trên báo lỗi, ta gọi ROLLBACK
ROLLBACK;

-- KIỂM TRA TÍNH TOÀN VẸN:
-- Số dư của Huy PHẢI giữ nguyên là 800 (lệnh trừ 100 đã bị hủy)
-- Bảng transactions chỉ có duy nhất 1 dòng của giao dịch 200$ trước đó.
SELECT * FROM accounts;
SELECT * FROM transactions;
