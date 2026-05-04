-- tao db
CREATE DATABASE fuel_management;
USE fuel_management;


-- tao bang
CREATE TABLE FuelTypes(
	fuel_type_id VARCHAR(5) PRIMARY KEY,
    fuel_name VARCHAR(100) NOT NULL,
    supplier VARCHAR(100) NOT NULL,
    current_stock DECIMAL(10,2) NOT NULL,
    price_per_liter DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK(status IN ('Available', 'Out of stock', 'Maintenance'))
);

CREATE TABLE Pumps(
	pump_id VARCHAR(5) PRIMARY KEY,
    pump_location VARCHAR(100) NOT NULL,
    fuel_type_id VARCHAR(5) NOT NULL,
    last_maintenance DATE,
    pump_type VARCHAR(50) NOT NULL CHECK (pump_type IN ('Digital', 'Analog', 'High-Speed')),
    FOREIGN KEY (fuel_type_id) REFERENCES FuelTypes(fuel_type_id)
);

CREATE TABLE Transactions(
	transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    pump_id VARCHAR(5) NOT NULL,
    customer_name VARCHAR(100),
    transaction_date DATETIME NOT NULL,
    liters_sold DECIMAL(10,2) NOT NULL,
    total_amount DECIMAL(12,2),
    FOREIGN KEY (pump_id) REFERENCES Pumps(pump_id)
);

CREATE TABLE Staff(
	staff_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    shift_type VARCHAR(50) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    base_salary DECIMAL(10,2) NOT NULL
);

-- Thêm ràng buộc cho cột price_per_liter: giá phải lớn hơn 0.
ALTER TABLE FuelTypes
ADD CONSTRAINT price_per_liter CHECK (price_per_liter > 0);

-- Thiết lập giá trị mặc định cho cột status là 'Available'.
ALTER TABLE FuelTypes
MODIFY status VARCHAR(20) NOT NULL DEFAULT 'Available';

-- Thêm cột rating (INT) vào bảng Staff để đánh giá chất lượng phục vụ (từ 1 đến 5).
ALTER TABLE Staff 
ADD rating INT;

-- them du lieu mau
INSERT INTO FuelTypes (fuel_type_id, fuel_name, supplier, current_stock, price_per_liter, status)
VALUES
('F01', 'Xăng A95', 'Petrolimex', 5000.00, 24000.00, 'Available'), 
('F02', 'Xăng E5', 'PV Oil', 3000.00, 22500.00, 'Available'), 
('F03', 'Dầu Diesel', 'Petrolimex', 2000.00, 21000.00, 'Available'), 
('F04', 'Xăng A97', 'SGS', 500.00, 28000.00, 'Out of stock'), 
('F05', 'Dầu Hỏa', 'PV Oil', 1000.00, 19000.00, 'Maintenance');

INSERT INTO Pumps (pump_id, pump_location, fuel_type_id, last_maintenance, pump_type)
VALUES
('P01', 'Khu A1', 'F01', '2025-01-10', 'Digital'), 
('P02', 'Khu A2', 'F02', '2025-01-12', 'Digital'), 
('P03', 'Khu B1', 'F03', '2025-02-15', 'High-Speed'), 
('P04', 'Khu B2', 'F01', '2025-03-01', 'Analog'), 
('P05', 'Khu C1', 'F02', '2025-03-10', 'Digital');

INSERT INTO Transactions (transaction_id, pump_id, customer_name, transaction_date, liters_sold, total_amount)
VALUES
(1, 'P01', 'Nguyễn Văn An', '2025-11-10 08:30:00', 10.50, 252000.00),
(2, 'P03', 'Trần Thị Bình', '2025-11-12 14:00:00', 50.00, 1050000.00), 
(3, 'P05', 'Lê Minh Tâm', '2025-11-15 19:30:00', 5.00, 112500.00), 
(4, 'P01', 'Nguyễn Thu Hà', '2025-12-01 07:45:00', 20.00, 480000.00),
(5, 'P02', 'Phạm Bảo Nam', '2025-12-05 10:20:00', 15.00, 337500.00), 
(6, 'P03', 'Nguyễn Văn An', '2025-12-10 16:15:00', 40.00, 840000.00);

INSERT INTO Staff (staff_id, full_name, shift_type, phone, base_salary)
VALUES
('S01', 'Nguyễn Hùng Dũng', 'Morning', '0912345678', 8000000.00), 
('S02', 'Trần Hoài Nam', 'Afternoon', '0987654321', 8500000.00), 
('S03', 'Lê Thu Thủy', 'Night', '0978123456', 9500000.00), 
('S04', 'Phạm Minh Tú', 'Morning', '0909876543', 8000000.00), 
('S05', 'Hoàng Bảo Long', 'Afternoon', '0911222333', 8500000.00);

-- Cập nhật shift_type của nhân viên 'S02' thành 'Night'.
UPDATE Staff
SET shift_type = 'Night'
WHERE staff_id = 'S02';

-- Giảm giá mỗi lít (price_per_liter) đi 2% cho tất cả các loại nhiên liệu của nhà cung cấp 'Petrolimex'.
UPDATE FuelTypes
SET price_per_liter = price_per_liter * 0.98
WHERE supplier = 'Petrolimex';

-- Xóa các giao dịch (Transactions) có số lít bán (liters_sold) nhỏ hơn 10 lít.
DELETE FROM Transactions
WHERE liters_sold < 10;

-- Cập nhật status của các loại nhiên liệu có tồn kho (current_stock) dưới 1000 lít thành 'Out of stock'.
UPDATE FuelTypes
SET status = 'Out of stock'
WHERE current_stock < 1000;

-- Cập nhật customer_name thành 'Khách vãng lai' cho tất cả giao dịch trong tháng 11/2025 mà tên khách hàng đang để trống (NULL). 
UPDATE Transactions
SET customer_name = 'Khách vãng lai'
WHERE customer_name IS NULL
AND MONTH(transaction_date) = 11
AND YEAR(transaction_date) = 2025;

-- truy van co ban
-- 1.Liệt kê các loại nhiên liệu có giá từ 20,000 đến 25,000 VNĐ.
SELECT *
FROM FuelTypes
WHERE price_per_liter BETWEEN 20000 AND 25000;

-- 2.Lấy full_name, phone của nhân viên có họ 'Nguyễn'.
SELECT full_name, phone
FROM Staff
WHERE full_name LIKE 'Nguyễn%';

-- 3.Hiển thị fuel_name, supplier, sắp xếp theo current_stock giảm dần.
SELECT fuel_name, supplier
FROM FuelTypes
ORDER BY current_stock DESC;

-- 4.Lấy ra 3 nhân viên có mức lương cao nhất.\
SELECT *
FROM Staff
ORDER BY base_salary DESC
LIMIT 3;

-- 5.Hiển thị danh sách giao dịch bán hàng diễn ra trong tháng 11/2025.
SELECT *
FROM Transactions
WHERE MONTH(transaction_date) = 11
AND YEAR(transaction_date) = 2025;

-- 6.Tìm loại nhiên liệu có tên bắt đầu bằng 'Xăng' hoặc kết thúc bằng 'Diesel'.
SELECT *
FROM FuelTypes
WHERE fuel_name LIKE 'Xăng%' OR fuel_name LIKE '%Diesel';

-- 7.Lấy thông tin giao dịch có số lít bán nằm trong khoảng từ 15 đến 45 lít.
SELECT * 
FROM Transactions
WHERE liters_sold BETWEEN 15 AND 45;

-- 8.Sắp xếp danh sách nhân viên theo tên (A-Z).
SELECT *
FROM Staff
Order by full_name ASC;

-- truy van nang cao
-- 1. Hiển thị transaction_id, customer_name, fuel_name, total_amount của các giao dịch sử dụng trụ bơm loại 'Digital'.
SELECT t.transaction_id, t.customer_name, f.fuel_name, t.total_amount
FROM Transactions t
JOIN Pumps p ON t.pump_id = p.pump_id
JOIN FuelTypes f ON p.fuel_type_id = f.fuel_type_id
WHERE p.pump_type = 'Digital';

-- 2. Thống kê mỗi nhà cung cấp (supplier) có bao nhiêu loại nhiên liệu.
SELECT supplier, COUNT(*) 
FROM FuelTypes
GROUP BY supplier;

-- 3. Liệt kê trụ bơm (pump_id) và tổng lượng xăng/dầu đã bán tại trụ đó (hiển thị cả trụ chưa bán được lần nào).
SELECT p.pump_id, SUM(t.liters_sold)
FROM Pumps p
LEFT JOIN Transactions t ON p.pump_id = t.pump_id
GROUP BY p.pump_id;

-- 4. Tìm các loại nhiên liệu chưa từng có giao dịch bán ra lần nào.
SELECT f.*
FROM FuelTypes f
LEFT JOIN Pumps p ON f.fuel_type_id = p.fuel_type_id
LEFT JOIN Transactions t ON p.pump_id = t.pump_id
WHERE t.transaction_id IS NULL;

-- 5. Tính tổng doanh thu (total_amount) mà mỗi trụ bơm đã mang lại.
SELECT p.pump_id, SUM(t.total_amount)
FROM Pumps p
LEFT JOIN Transactions t ON p.pump_id = t.pump_id
GROUP BY p.pump_id;

-- 6. Hiển thị tên các khách hàng đã từng mua trên 2 loại nhiên liệu khác nhau.
SELECT customer_name
FROM Transactions t
JOIN Pumps p ON t.pump_id = p.pump_id
GROUP BY customer_name
HAVING COUNT(DISTINCT p.fuel_type_id) > 2;

-- 7. Tìm loại xăng/dầu có giá mỗi lít cao nhất trong kho.
SELECT *
FROM FuelTypes
WHERE price_per_liter = (SELECT MAX(price_per_liter) FROM FuelTypes);

-- 8. Liệt kê thông tin các trụ bơm thuộc 'Khu A' đã thực hiện ít nhất 1 giao dịch.  
SELECT DISTINCT p.*
FROM Pumps p
JOIN Transactions t ON p.pump_id = t.pump_id
WHERE p.pump_location LIKE 'Khu A%';