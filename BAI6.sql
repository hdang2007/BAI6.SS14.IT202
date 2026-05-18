-- =========================================
-- TẠO DATABASE
-- =========================================
DROP DATABASE IF EXISTS RikkeiClinicDB;
CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

-- =========================================
-- BẢNG PRODUCTS
-- =========================================
CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    stock_quantity INT,
    unit_price DECIMAL(12,2)
);

-- =========================================
-- BẢNG WALLETS
-- =========================================
CREATE TABLE Wallets (
    wallet_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT UNIQUE,
    balance DECIMAL(12,2),
    wallet_status VARCHAR(20)
);

-- =========================================
-- DỮ LIỆU MẪU
-- =========================================
INSERT INTO Products VALUES
(1, 'May do huyet ap', 20, 500000),
(2, 'May tro tho', 2, 10000000),
(3, 'Nhiet ke dien tu', 50, 200000);

INSERT INTO Wallets(patient_id, balance, wallet_status)
VALUES
(101, 20000000, 'Active'),
(102, 1000000, 'Active'),
(103, 5000000, 'Inactive');

-- =========================================
-- XÓA PROCEDURE CŨ
-- =========================================
DROP PROCEDURE IF EXISTS ProcessEquipmentPurchase;

-- =========================================
-- PROCEDURE XỬ LÝ MUA THIẾT BỊ
-- =========================================
DELIMITER //

CREATE PROCEDURE ProcessEquipmentPurchase(
    IN p_patient_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(200)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(12,2);
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_balance DECIMAL(12,2);
    DECLARE v_wallet_status VARCHAR(20);

    -- =====================================
    -- BẮT LỖI SQL
    -- =====================================
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;

        SET p_message =
        'That bai: Loi he thong';
    END;

    START TRANSACTION;

    -- =====================================
    -- LẤY THÔNG TIN SẢN PHẨM
    -- =====================================
    SELECT stock_quantity, unit_price
    INTO v_stock, v_price
    FROM Products
    WHERE product_id = p_product_id;

    -- =====================================
    -- LẤY THÔNG TIN VÍ
    -- =====================================
    SELECT balance, wallet_status
    INTO v_balance, v_wallet_status
    FROM Wallets
    WHERE patient_id = p_patient_id;

    -- =====================================
    -- KIỂM TRA KHO
    -- =====================================
    IF p_quantity > v_stock THEN

        ROLLBACK;

        SET p_message =
        'That bai: Kho khong du san pham';

    ELSE

        -- =================================
        -- KIỂM TRA TRẠNG THÁI VÍ
        -- =================================
        IF v_wallet_status = 'Inactive' THEN

            ROLLBACK;

            SET p_message =
            'That bai: Vi dang bi khoa';

        ELSE

            -- =============================
            -- TÍNH THÀNH TIỀN
            -- =============================
            SET v_total = p_quantity * v_price;

            -- =============================
            -- KIỂM TRA SỐ DƯ
            -- =============================
            IF v_total > v_balance THEN

                ROLLBACK;

                SET p_message =
                'That bai: So du vi khong du';

            ELSE

                -- =========================
                -- TRỪ TỒN KHO
                -- =========================
                UPDATE Products
                SET stock_quantity =
                    stock_quantity - p_quantity
                WHERE product_id = p_product_id;

                -- =========================
                -- TRỪ TIỀN VÍ
                -- =========================
                UPDATE Wallets
                SET balance =
                    balance - v_total
                WHERE patient_id = p_patient_id;

                COMMIT;

                SET p_message =
                'Thanh cong: Da xu ly don hang';

            END IF;

        END IF;

    END IF;

END //

DELIMITER ;

-- =========================================
-- TEST 1:
-- MUA HÀNG HỢP LỆ
-- =========================================
CALL ProcessEquipmentPurchase(
    101,
    1,
    2,
    @msg
);

SELECT @msg;

-- =========================================
-- TEST 2:
-- OUT OF STOCK
-- =========================================
CALL ProcessEquipmentPurchase(
    101,
    2,
    10,
    @msg
);

SELECT @msg;

-- =========================================
-- TEST 3:
-- INSUFFICIENT FUNDS
-- =========================================
CALL ProcessEquipmentPurchase(
    102,
    2,
    1,
    @msg
);

SELECT @msg;

-- =========================================
-- TEST 4:
-- LOCKED ACCOUNT
-- =========================================
CALL ProcessEquipmentPurchase(
    103,
    1,
    1,
    @msg
);

SELECT @msg;

-- =========================================
-- KIỂM TRA DỮ LIỆU
-- =========================================
SELECT * FROM Products;

SELECT * FROM Wallets;