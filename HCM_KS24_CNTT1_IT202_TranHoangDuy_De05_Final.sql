CREATE DATABASE IF NOT EXISTS SalesManagement;
USE SalesManagement;

-- Bảng Students

CREATE TABLE Students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    balance DECIMAL(12,2) DEFAULT 0 CHECK (balance >= 0)
);

-- Bảng Student_Profiles

CREATE TABLE Student_Profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNIQUE,
    address VARCHAR(255),
    education_level VARCHAR(100) NOT NULL,
    bio TEXT,
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
);

-- Bảng Courses

CREATE TABLE Courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(12,2) CHECK (price >= 0),
    duration INT,
    status ENUM('Active','Inactive') DEFAULT 'Inactive'
);

-- Bảng Enrollments

CREATE TABLE Enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enroll_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Active','Pending','Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

-- Bảng Payments

CREATE TABLE Payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id INT,
    amount DECIMAL(12,2) CHECK (amount >= 0),
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    payment_method ENUM('Credit Card','Banking', 'Wallet', 'Voucher'),
    FOREIGN KEY (enrollment_id) REFERENCES Enrollments(enrollment_id)
);

-- Thêm dữ liệu mẫu vào các bảng

INSERT INTO Students (student_id, full_name, email, phone, balance) VALUES
(1,'Nguyen Van A','anv@gmail.com','901111111',5000000),
(2,'Tran Thi B','btt@yahoo.com','902222222',0),
(3,'Le Van C','cle@gmail.com','903333333',1200000),
(4,'Pham Thi D','dpham@hotmail.com','904444444',200000),
(5,'Hoang Van E','ehoang@gmail.com','905555555',10000000);

INSERT INTO Student_Profiles (profile_id, student_id, address, education_level, bio) VALUES
(101,1,'Ha Noi','University','Yeu thich lap trinh'),
(102,2,'Da Nang','High School','Muon hoc thiet ke'),
(103,3,'HCM','Master','Chuyen gia du lieu'),
(104,4,'Can Tho','College','Nguoi moi bat dau'),
(105,5,'Hai Phong','PhD','Nghien cuu sinh');

INSERT INTO Courses (course_id, course_name, description, price, duration, status) VALUES
(1,'Fullstack Java','Java Basic',2000000,40,'Active'),
(2,'Python for Data Science','Python Core',1500000,30,'Active'),
(3,'ReactJS Advanced','ReactJS Pro',1200000,20,'Inactive'),
(4,'Graphic Design Basic','Basic Graphic for Newbie',800000,15,'Active'),
(5,'MySQL Database Master','Database Advanced',500000,10,'Active');

INSERT INTO Enrollments (enrollment_id, student_id, course_id, enroll_date, status) VALUES
(1001,1,1,'2023-10-15','Active'),
(1002,2,4,'2023-11-20','Cancelled'),
(1003,1,2,'2024-01-05','Pending'),
(1004,3,5,'2023-12-12','Cancelled'),
(1005,4,1,'2023-01-18','Active');

INSERT INTO Payments (payment_id, enrollment_id, amount, payment_date, payment_method) VALUES
(501,1001,2000000,'2023-10-15','Banking'),
(502,1002,800000,'2023-11-20','Credit Card'),
(503,1005,2000000,'2024-01-18','Wallet'),
(504,1004,500000,'2023-12-12','Banking'),
(5,1001,0,'2023-10-16','Voucher');

-- Câu lệnh UPDATE để giảm giá 10% cho tất cả các khóa học (Courses) đang có trạng thái là 'Inactive'

UPDATE Courses
SET price = price * 0.9
WHERE status = 'Inactive';

-- Câu lệnh DELETE để xóa các bản ghi trong bảng Đăng ký (Enrollments) có trạng thái là 'Cancelled' và được tạo trước ngày 01/01/2024

DELETE FROM Enrollments
WHERE status = 'Cancelled' AND enroll_date < '2024-01-01';

-- Lấy danh sách các khóa học (course_name, price, duration) có giá lớn hơn 1.000.000 VNĐ và thời lượng trên 30 giờ

SELECT course_name, price, duration
FROM Courses
WHERE price > 1000000 AND duration > 30;

-- Thông tin học viên (full_name, email) có email thuộc tên miền '@gmail.com' và số dư tài khoản (balance) lớn hơn 500.000 VNĐ

SELECT full_name, email
FROM Students
WHERE email LIKE '%@gmail.com' AND balance > 500000;

-- Hiển thị Top 3 khóa học có giá cao nhất, sắp xếp giảm dần. Sử dụng LIMIT và OFFSET để bỏ qua khóa học đắt nhất (lấy từ khóa thứ 2 đến thứ 4)

SELECT course_name, price
FROM Courses
ORDER BY price DESC
LIMIT 3 OFFSET 1;

-- Truy vấn để hiển thị các thông tin gồm: Tên học viên, Tên khóa học, Ngày đăng ký và Trạng thái đăng ký. Chỉ lấy các bản ghi có trạng thái là 'Active'

SELECT s.full_name, c.course_name, e.enroll_date, e.status
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE e.status = 'Active';

-- Tính tổng doanh thu (amount) của từng phương thức thanh toán (payment_method). Chỉ hiển thị phương thức nào có tổng doanh thu trên 2.000.000 VNĐ

SELECT payment_method, SUM(amount) AS total_revenue
FROM Payments
GROUP BY payment_method
HAVING total_revenue > 2000000;

-- Thông tin khóa học (course_name) chưa từng có học viên nào đăng ký

SELECT c.course_name
FROM Courses c
LEFT JOIN Enrollments e ON c.course_id = e.course_id
WHERE e.course_id IS NULL;

-- Tạo một Index tên là idx_student_email trên cột email của bảng Students để tối ưu hóa việc tìm kiếm học viên theo địa chỉ thư điện tử

CREATE INDEX idx_student_email ON Students(email);

-- Tạo View tên là vw_student_enrollments hiển thị: Mã học viên, Tên học viên, Tổng số khóa học đã đăng ký (chỉ tính trạng thái 'Active') và Tổng số tiền đã thanh toán

CREATE VIEW vw_student_enrollments AS
SELECT s.student_id, s.full_name, COUNT(e.enrollment_id) AS total_courses, SUM(p.amount) AS total_paid
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id AND e.status = 'Active'
LEFT JOIN Payments p ON e.enrollment_id = p.enrollment_id
GROUP BY s.student_id, s.full_name;


SELECT * FROM vw_student_enrollments;


-- Trigger trg_after_payment_insert

DELIMITER $$

CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
    UPDATE Enrollments
    SET status = 'Active'
    WHERE enrollment_id = NEW.enrollment_id;
END$$

DELIMITER ;

-- Trigger trg_prevent_duplicate_enrollment

DELIMITER $$

CREATE TRIGGER trg_prevent_duplicate_enrollment
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM Enrollments
        WHERE student_id = NEW.student_id AND course_id = NEW.course_id AND status IN ('Active','Pending')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Học viên đã đăng ký khóa học này rồi!';
    END IF;
END$$

DELIMITER ;

-- Procedure sp_get_course_revenue

DELIMITER $$

CREATE PROCEDURE sp_get_course_revenue(
    IN p_course_id INT,
    OUT p_total_revenue DECIMAL(12,2)
)
BEGIN
    SELECT IFNULL(SUM(p.amount), 0)
    INTO p_total_revenue
    FROM Payments p
    JOIN Enrollments e ON p.enrollment_id = e.enrollment_id
    WHERE e.course_id = p_course_id;
END$$

DELIMITER ;