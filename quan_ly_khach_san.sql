-- =========================================================
-- DATABASE QUAN LY KHACH SAN
-- Thiet ke theo file Test Case: Bao cao Testcase 11_11
-- Yeu cau: MySQL 8.0.16+ / MariaDB 10.4+
-- Import bang phpMyAdmin: Import -> chon file .sql -> Go
-- =========================================================

CREATE DATABASE IF NOT EXISTS quan_ly_khach_san
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE quan_ly_khach_san;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP VIEW IF EXISTS v_revenue_by_day;
DROP VIEW IF EXISTS v_room_overview;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS invoice_items;
DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS stay_services;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS stays;
DROP TABLE IF EXISTS booking_rooms;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS room_types;
DROP TABLE IF EXISTS role_permissions;
DROP TABLE IF EXISTS permissions;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;

SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------
-- 1. VAI TRO, TAI KHOAN VA PHAN QUYEN
-- ---------------------------------------------------------
CREATE TABLE roles (
    role_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_code VARCHAR(30) NOT NULL UNIQUE,
    role_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE permissions (
    permission_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    permission_code VARCHAR(60) NOT NULL UNIQUE,
    permission_name VARCHAR(150) NOT NULL,
    module_name VARCHAR(60) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE role_permissions (
    role_id INT UNSIGNED NOT NULL,
    permission_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (role_id, permission_id),
    CONSTRAINT fk_rp_role FOREIGN KEY (role_id) REFERENCES roles(role_id)
      ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_rp_permission FOREIGN KEY (permission_id) REFERENCES permissions(permission_id)
      ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE users (
    user_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_id INT UNSIGNED NOT NULL,
    username VARCHAR(60) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(120) NULL UNIQUE,
    phone VARCHAR(20) NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    failed_login_attempts TINYINT UNSIGNED NOT NULL DEFAULT 0,
    locked_until DATETIME NULL,
    last_login_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(role_id)
      ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 2. LOAI PHONG VA PHONG
-- ---------------------------------------------------------
CREATE TABLE room_types (
    room_type_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    type_code VARCHAR(20) NOT NULL UNIQUE,
    type_name VARCHAR(80) NOT NULL UNIQUE,
    description TEXT NULL,
    default_capacity TINYINT UNSIGNED NOT NULL DEFAULT 1,
    CONSTRAINT chk_room_type_capacity CHECK (default_capacity >= 1)
) ENGINE=InnoDB;

CREATE TABLE rooms (
    room_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    room_code VARCHAR(20) NOT NULL UNIQUE,
    room_name VARCHAR(100) NOT NULL UNIQUE,
    room_type_id INT UNSIGNED NOT NULL,
    price_per_night DECIMAL(14,2) NOT NULL,
    capacity TINYINT UNSIGNED NOT NULL,
    room_status ENUM('EMPTY','BOOKED','IN_USE','MAINTENANCE') NOT NULL DEFAULT 'EMPTY',
    description TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_rooms_type FOREIGN KEY (room_type_id) REFERENCES room_types(room_type_id)
      ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_room_price CHECK (price_per_night > 0),
    CONSTRAINT chk_room_capacity CHECK (capacity >= 1),
    INDEX idx_rooms_status (room_status),
    INDEX idx_rooms_type_price (room_type_id, price_per_night)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 3. KHACH HANG
-- ---------------------------------------------------------
CREATE TABLE customers (
    customer_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_code VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120) NOT NULL,
    address VARCHAR(255) NULL,
    identity_number VARCHAR(30) NULL,
    date_of_birth DATE NULL,
    gender ENUM('MALE','FEMALE','OTHER') NULL,
    notes TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_customers_phone (phone),
    INDEX idx_customers_name (full_name),
    INDEX idx_customers_email (email)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 4. DAT PHONG, CHI TIET PHONG DAT, LUU TRU
-- ---------------------------------------------------------
CREATE TABLE bookings (
    booking_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    booking_code VARCHAR(20) NOT NULL UNIQUE,
    customer_id BIGINT UNSIGNED NOT NULL,
    created_by BIGINT UNSIGNED NULL,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    guest_count SMALLINT UNSIGNED NOT NULL,
    booking_status ENUM('PENDING','CONFIRMED','CHECKED_IN','CHECKED_OUT','CANCELLED','NO_SHOW')
      NOT NULL DEFAULT 'PENDING',
    deposit_amount DECIMAL(14,2) NOT NULL DEFAULT 0,
    special_request TEXT NULL,
    cancelled_at DATETIME NULL,
    cancel_reason VARCHAR(255) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
      ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_bookings_user FOREIGN KEY (created_by) REFERENCES users(user_id)
      ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_booking_dates CHECK (check_out_date > check_in_date),
    CONSTRAINT chk_booking_guest CHECK (guest_count >= 1),
    CONSTRAINT chk_booking_deposit CHECK (deposit_amount >= 0),
    INDEX idx_bookings_dates (check_in_date, check_out_date),
    INDEX idx_bookings_status (booking_status),
    INDEX idx_bookings_customer (customer_id)
) ENGINE=InnoDB;

CREATE TABLE booking_rooms (
    booking_room_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    booking_id BIGINT UNSIGNED NOT NULL,
    room_id BIGINT UNSIGNED NOT NULL,
    price_per_night DECIMAL(14,2) NOT NULL,
    guest_count SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    CONSTRAINT fk_booking_rooms_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
      ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_booking_rooms_room FOREIGN KEY (room_id) REFERENCES rooms(room_id)
      ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_booking_room_price CHECK (price_per_night > 0),
    CONSTRAINT chk_booking_room_guest CHECK (guest_count >= 1),
    UNIQUE KEY uq_booking_room (booking_id, room_id),
    INDEX idx_booking_rooms_room (room_id)
) ENGINE=InnoDB;

CREATE TABLE stays (
    stay_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    stay_code VARCHAR(20) NOT NULL UNIQUE,
    booking_room_id BIGINT UNSIGNED NOT NULL UNIQUE,
    actual_check_in DATETIME NULL,
    actual_check_out DATETIME NULL,
    stay_status ENUM('EXPECTED','CHECKED_IN','CHECKED_OUT','CANCELLED')
      NOT NULL DEFAULT 'EXPECTED',
    checked_in_by BIGINT UNSIGNED NULL,
    checked_out_by BIGINT UNSIGNED NULL,
    notes TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_stays_booking_room FOREIGN KEY (booking_room_id) REFERENCES booking_rooms(booking_room_id)
      ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_stays_checkin_user FOREIGN KEY (checked_in_by) REFERENCES users(user_id)
      ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_stays_checkout_user FOREIGN KEY (checked_out_by) REFERENCES users(user_id)
      ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_stay_dates CHECK (
      actual_check_out IS NULL OR actual_check_in IS NULL OR actual_check_out >= actual_check_in
    ),
    INDEX idx_stays_status (stay_status)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 5. DANH MUC DICH VU VA DICH VU DA SU DUNG
-- ---------------------------------------------------------
CREATE TABLE services (
    service_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    service_code VARCHAR(20) NOT NULL UNIQUE,
    service_name VARCHAR(120) NOT NULL UNIQUE,
    unit_name VARCHAR(30) NOT NULL,
    unit_price DECIMAL(14,2) NOT NULL,
    description TEXT NULL,
    service_status ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_service_price CHECK (unit_price >= 0),
    INDEX idx_services_status (service_status),
    INDEX idx_services_name (service_name)
) ENGINE=InnoDB;

CREATE TABLE stay_services (
    stay_service_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    stay_id BIGINT UNSIGNED NOT NULL,
    service_id BIGINT UNSIGNED NOT NULL,
    quantity DECIMAL(10,2) NOT NULL,
    unit_price DECIMAL(14,2) NOT NULL,
    amount DECIMAL(14,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    used_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    recorded_by BIGINT UNSIGNED NULL,
    note VARCHAR(255) NULL,
    CONSTRAINT fk_stay_services_stay FOREIGN KEY (stay_id) REFERENCES stays(stay_id)
      ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_stay_services_service FOREIGN KEY (service_id) REFERENCES services(service_id)
      ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_stay_services_user FOREIGN KEY (recorded_by) REFERENCES users(user_id)
      ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_stay_service_quantity CHECK (quantity > 0),
    CONSTRAINT chk_stay_service_price CHECK (unit_price >= 0),
    INDEX idx_stay_services_stay (stay_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 6. HOA DON, CHI TIET HOA DON, THANH TOAN
-- Don gia/so tien duoc chup lai tai thoi diem lap hoa don.
-- ---------------------------------------------------------
CREATE TABLE invoices (
    invoice_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    invoice_code VARCHAR(20) NOT NULL UNIQUE,
    stay_id BIGINT UNSIGNED NOT NULL UNIQUE,
    invoice_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    room_amount DECIMAL(14,2) NOT NULL DEFAULT 0,
    service_amount DECIMAL(14,2) NOT NULL DEFAULT 0,
    surcharge_amount DECIMAL(14,2) NOT NULL DEFAULT 0,
    discount_amount DECIMAL(14,2) NOT NULL DEFAULT 0,
    deposit_deducted DECIMAL(14,2) NOT NULL DEFAULT 0,
    total_amount DECIMAL(14,2) NOT NULL DEFAULT 0,
    invoice_status ENUM('UNPAID','PARTIAL','PAID','CANCELLED') NOT NULL DEFAULT 'UNPAID',
    created_by BIGINT UNSIGNED NULL,
    note TEXT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_invoices_stay FOREIGN KEY (stay_id) REFERENCES stays(stay_id)
      ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_invoices_user FOREIGN KEY (created_by) REFERENCES users(user_id)
      ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_invoice_amounts CHECK (
      room_amount >= 0 AND service_amount >= 0 AND surcharge_amount >= 0
      AND discount_amount >= 0 AND deposit_deducted >= 0 AND total_amount >= 0
    ),
    INDEX idx_invoices_date_status (invoice_date, invoice_status)
) ENGINE=InnoDB;

CREATE TABLE invoice_items (
    invoice_item_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    invoice_id BIGINT UNSIGNED NOT NULL,
    item_type ENUM('ROOM','SERVICE','SURCHARGE','DISCOUNT','OTHER') NOT NULL,
    reference_id BIGINT UNSIGNED NULL,
    item_description VARCHAR(255) NOT NULL,
    quantity DECIMAL(10,2) NOT NULL DEFAULT 1,
    unit_price DECIMAL(14,2) NOT NULL DEFAULT 0,
    line_total DECIMAL(14,2) NOT NULL,
    CONSTRAINT fk_invoice_items_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
      ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_invoice_item_quantity CHECK (quantity > 0),
    CONSTRAINT chk_invoice_item_price CHECK (unit_price >= 0),
    CONSTRAINT chk_invoice_item_total CHECK (line_total >= 0),
    INDEX idx_invoice_items_invoice (invoice_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    payment_code VARCHAR(30) NOT NULL UNIQUE,
    invoice_id BIGINT UNSIGNED NOT NULL,
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(14,2) NOT NULL,
    payment_method ENUM('CASH','BANK_TRANSFER','CARD','E_WALLET','OTHER') NOT NULL,
    payment_status ENUM('PENDING','SUCCESS','FAILED','REFUNDED') NOT NULL DEFAULT 'SUCCESS',
    transaction_reference VARCHAR(120) NULL,
    received_by BIGINT UNSIGNED NULL,
    note VARCHAR(255) NULL,
    CONSTRAINT fk_payments_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
      ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_payments_user FOREIGN KEY (received_by) REFERENCES users(user_id)
      ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_payment_amount CHECK (amount > 0),
    INDEX idx_payments_date_status (payment_date, payment_status),
    INDEX idx_payments_invoice (invoice_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 7. DU LIEU MAU THEO TEST CASE
-- ---------------------------------------------------------
INSERT INTO roles (role_id, role_code, role_name, description) VALUES
(1,'ADMIN','Admin','Toan quyen quan tri he thong'),
(2,'MANAGER','Quản lý khách sạn','Quan ly hoat dong khach san'),
(3,'RECEPTIONIST','Nhân viên lễ tân','Dat phong, nhan phong, tra phong va dich vu'),
(4,'OPERATOR','Nhân viên nghiệp vụ','Xu ly nghiep vu theo phan quyen');

INSERT INTO permissions (permission_code, permission_name, module_name) VALUES
('DASHBOARD_VIEW','Xem tong quan','dashboard'),
('ROOM_VIEW','Xem phong','rooms'),
('ROOM_CREATE','Them phong','rooms'),
('ROOM_UPDATE','Sua phong','rooms'),
('ROOM_DELETE','Xoa phong','rooms'),
('CUSTOMER_VIEW','Xem khach hang','customers'),
('CUSTOMER_CREATE','Them khach hang','customers'),
('CUSTOMER_UPDATE','Sua khach hang','customers'),
('CUSTOMER_DELETE','Xoa khach hang','customers'),
('BOOKING_VIEW','Xem phieu dat','bookings'),
('BOOKING_CREATE','Tao phieu dat','bookings'),
('BOOKING_UPDATE','Sua phieu dat','bookings'),
('BOOKING_CANCEL','Huy phieu dat','bookings'),
('CHECKIN','Nhan phong','stays'),
('CHECKOUT','Tra phong','stays'),
('SERVICE_VIEW','Xem dich vu','services'),
('SERVICE_MANAGE','Them sua xoa dich vu','services'),
('STAY_SERVICE_CREATE','Ghi nhan dich vu su dung','stay_services'),
('INVOICE_VIEW','Xem hoa don','invoices'),
('INVOICE_CREATE','Lap hoa don','invoices'),
('PAYMENT_CREATE','Ghi nhan thanh toan','payments'),
('REPORT_VIEW','Xem thong ke','reports'),
('USER_MANAGE','Quan ly tai khoan va phan quyen','users');

-- Admin co tat ca quyen
INSERT INTO role_permissions (role_id, permission_id)
SELECT 1, permission_id FROM permissions;

-- Quan ly: tat ca nghiep vu, tru quan ly tai khoan
INSERT INTO role_permissions (role_id, permission_id)
SELECT 2, permission_id FROM permissions
WHERE permission_code <> 'USER_MANAGE';

-- Le tan: xem phong/khach, dat phong, nhan tra phong, dich vu va thanh toan
INSERT INTO role_permissions (role_id, permission_id)
SELECT 3, permission_id FROM permissions
WHERE permission_code IN (
 'DASHBOARD_VIEW','ROOM_VIEW','CUSTOMER_VIEW','CUSTOMER_CREATE','CUSTOMER_UPDATE',
 'BOOKING_VIEW','BOOKING_CREATE','BOOKING_UPDATE','BOOKING_CANCEL',
 'CHECKIN','CHECKOUT','SERVICE_VIEW','STAY_SERVICE_CREATE',
 'INVOICE_VIEW','INVOICE_CREATE','PAYMENT_CREATE'
);

-- Nhan vien nghiep vu: xem du lieu va ghi nhan dich vu, xem hoa don
INSERT INTO role_permissions (role_id, permission_id)
SELECT 4, permission_id FROM permissions
WHERE permission_code IN (
 'DASHBOARD_VIEW','ROOM_VIEW','CUSTOMER_VIEW','BOOKING_VIEW',
 'SERVICE_VIEW','STAY_SERVICE_CREATE','INVOICE_VIEW'
);

-- Password duoc ma hoa bcrypt, dung PHP password_verify().
-- Tai khoan mau theo testcase:
-- admin / Admin@123
-- quanly01 / Quanly@123
-- letan01 / Letan@123
-- nvnv01 / Nvnv@123
INSERT INTO users (user_id, role_id, username, password_hash, full_name, email, is_active) VALUES
(1,1,'admin','$2y$12$O9qSrW12Xm9ALY2DeVRbpeM/RA80TM9JjbTBF.XpWqknFwfJMqYJO','Quản trị viên','admin@hotel.local',1),
(2,2,'quanly01','$2y$12$T6G42rQUapXMfefQVPxdIO.Ox9zSCOAiT7uq2i1reAWpln3YW1I2u','Quản lý khách sạn','quanly@hotel.local',1),
(3,3,'letan01','$2y$12$RKjQb1ASa/HiKoMPgoDQs.FVDxdRwC1de7sUzQ5CGsJvE6/U6jv4C','Nhân viên lễ tân','letan@hotel.local',1),
(4,4,'nvnv01','$2y$12$FH64cwMu1Fs.mL2g6/fK..xRnuk4AGRBmWt14N6mhYOmACu9SWjNe','Nhân viên nghiệp vụ','nvnv@hotel.local',1);

INSERT INTO room_types (room_type_id, type_code, type_name, description, default_capacity) VALUES
(1,'SINGLE','Phòng đơn','Phong tieu chuan',1),
(2,'DOUBLE','Phòng đôi','Phong cho 2-3 khach',2),
(3,'VIP','Phòng VIP','Phong cao cap',2);

-- Trang thai va ma phong mau bam theo nhom test quan ly phong.
INSERT INTO rooms (room_id, room_code, room_name, room_type_id, price_per_night, capacity, room_status) VALUES
(1,'P101','Phòng 101',1,400000,2,'EMPTY'),
(2,'P102','Phòng 102',2,800000,3,'BOOKED'),
(3,'P103','Phòng 103',2,1000000,3,'IN_USE'),
(4,'P201','Phòng 201',3,1200000,2,'MAINTENANCE'),
(5,'P202','Phòng 202',1,600000,1,'EMPTY');

INSERT INTO customers (customer_id, customer_code, full_name, phone, email, address) VALUES
(1,'KH001','Nguyễn Minh Anh','0901 234 567','minhanh@email.com',NULL),
(2,'KH002','Trần Thu Hà','0912 345 678','thuha@email.com',NULL),
(3,'KH003','Nguyễn Ngô Công Vinh','0933 456 789','congv@example.com',NULL);

INSERT INTO services (service_id, service_code, service_name, unit_name, unit_price, description, service_status) VALUES
(1,'DV001','Nước suối','Chai',15000,'Nuoc uong dong chai','ACTIVE'),
(2,'DV002','Giặt ủi','Kg',35000,'Dich vu giat ui','ACTIVE'),
(3,'DV003','Ăn sáng','Suất',80000,'Bua sang','ACTIVE'),
(4,'DV004','Thuê xe máy','Lần',120000,'Thue xe may cho khach','ACTIVE'),
(5,'DV005','Minibar','Lần',50000,'Dich vu minibar','INACTIVE');

-- DP001/LT001: mau lich su P101 theo testcase; da tra phong.
INSERT INTO bookings
(booking_id, booking_code, customer_id, created_by, booking_date, check_in_date, check_out_date,
 guest_count, booking_status, deposit_amount)
VALUES
(1,'DP001',1,1,'2026-10-20 09:00:00','2026-10-26','2026-10-28',2,'CHECKED_OUT',500000),
(2,'DP002',2,3,'2026-12-08 10:00:00','2026-12-15','2026-12-17',2,'CONFIRMED',200000),
(3,'DP003',3,3,'2026-12-08 11:00:00','2026-12-08','2026-12-10',2,'CHECKED_IN',0);

INSERT INTO booking_rooms (booking_room_id, booking_id, room_id, price_per_night, guest_count) VALUES
(1,1,1,400000,2),
(2,2,2,800000,2),
(3,3,3,1000000,2);

INSERT INTO stays
(stay_id, stay_code, booking_room_id, actual_check_in, actual_check_out, stay_status, checked_in_by, checked_out_by)
VALUES
(1,'LT001',1,'2026-10-26 14:00:00','2026-10-28 11:00:00','CHECKED_OUT',3,3),
(2,'LT002',3,'2026-12-08 14:00:00',NULL,'CHECKED_IN',3,NULL);

INSERT INTO stay_services (stay_service_id, stay_id, service_id, quantity, unit_price, used_at, recorded_by) VALUES
(1,1,1,2,15000,'2026-10-27 08:00:00',4),
(2,1,3,2,80000,'2026-10-27 08:30:00',4);

INSERT INTO invoices
(invoice_id, invoice_code, stay_id, invoice_date, room_amount, service_amount,
 surcharge_amount, discount_amount, deposit_deducted, total_amount, invoice_status, created_by)
VALUES
(1,'HD001',1,'2026-10-28 11:30:00',800000,190000,0,0,500000,490000,'PAID',3);

INSERT INTO invoice_items
(invoice_id, item_type, reference_id, item_description, quantity, unit_price, line_total) VALUES
(1,'ROOM',1,'Tiền phòng P101 - 2 đêm',2,400000,800000),
(1,'SERVICE',1,'Nước suối',2,15000,30000),
(1,'SERVICE',2,'Ăn sáng',2,80000,160000),
(1,'OTHER',NULL,'Tiền đặt cọc đã khấu trừ',1,500000,500000);

INSERT INTO payments
(payment_id, payment_code, invoice_id, payment_date, amount, payment_method, payment_status, received_by, note)
VALUES
(1,'TT001',1,'2026-10-28 11:35:00',490000,'CASH','SUCCESS',3,'Thanh toan tien mat mau');

-- ---------------------------------------------------------
-- 8. VIEW PHUC VU DASHBOARD VA BAO CAO DOANH THU
-- ---------------------------------------------------------
CREATE VIEW v_room_overview AS
SELECT
    COUNT(*) AS total_rooms,
    SUM(room_status = 'EMPTY') AS empty_rooms,
    SUM(room_status = 'BOOKED') AS booked_rooms,
    SUM(room_status = 'IN_USE') AS in_use_rooms,
    SUM(room_status = 'MAINTENANCE') AS maintenance_rooms
FROM rooms;

CREATE VIEW v_revenue_by_day AS
SELECT
    DATE(payment_date) AS revenue_date,
    SUM(amount) AS total_revenue,
    COUNT(*) AS successful_payment_count
FROM payments
WHERE payment_status = 'SUCCESS'
GROUP BY DATE(payment_date);

-- ---------------------------------------------------------
-- 9. CAC TRUY VAN THAM KHAO
-- ---------------------------------------------------------
-- Tim kiem + loc phong:
-- SELECT r.*, rt.type_name
-- FROM rooms r JOIN room_types rt ON rt.room_type_id=r.room_type_id
-- WHERE (r.room_code LIKE '%P101%' OR r.room_name LIKE '%P101%')
--   AND (rt.type_name = 'Phòng đơn' OR 'Phòng đơn' = '')
--   AND r.room_status = 'EMPTY'
--   AND r.price_per_night BETWEEN 500000 AND 1000000;
--
-- Lich su dat phong cua khach:
-- SELECT b.booking_code, r.room_code, b.check_in_date, b.check_out_date, b.booking_status
-- FROM bookings b
-- JOIN booking_rooms br ON br.booking_id=b.booking_id
-- JOIN rooms r ON r.room_id=br.room_id
-- WHERE b.customer_id=1 ORDER BY b.booking_date DESC;
--
-- Tong tien can thanh toan:
-- SELECT room_amount + service_amount + surcharge_amount
--        - discount_amount - deposit_deducted AS amount_due
-- FROM invoices WHERE invoice_id=1;
--
-- Doanh thu theo khoang ngay:
-- SELECT COALESCE(SUM(amount),0) AS revenue
-- FROM payments
-- WHERE payment_status='SUCCESS'
--   AND payment_date >= '2026-11-01'
--   AND payment_date < DATE_ADD('2026-11-10', INTERVAL 1 DAY);

-- Ket thuc
