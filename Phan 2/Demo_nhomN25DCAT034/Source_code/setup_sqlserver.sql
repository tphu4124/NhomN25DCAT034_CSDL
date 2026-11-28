
-- NHOM N25DCAT034
-- Lop D25CQAT01-N
-- Demo C++ va SQL Server 2022

CREATE DATABASE sql_programming_demo_nhomN25DCAT034;
GO

USE sql_programming_demo_nhomN25DCAT034;
GO

-- 1. PHONG BAN

CREATE TABLE DEPARTMENT (
    Dnumber INT PRIMARY KEY,
    Dname NVARCHAR(50) NOT NULL
);

INSERT INTO DEPARTMENT VALUES
(5, N'Phát triển phần mềm'),
(7, N'Kiểm thử và bảo mật');
GO

-- 2. NHAN VIEN

CREATE TABLE EMPLOYEE (
    Ssn VARCHAR(10) PRIMARY KEY,
    Lname NVARCHAR(100) NOT NULL,
    Salary DECIMAL(12,2) NOT NULL,
    Dno INT NOT NULL,
    FOREIGN KEY (Dno) REFERENCES DEPARTMENT(Dnumber)
);

INSERT INTO EMPLOYEE VALUES
('N25DCAT042', N'Phạm Minh Tài', 12000.00, 5),
('N25DCAT035', N'Thân Nguyễn Tấn Phú', 15000.00, 5),
('N25DCAT046', N'Phạm Võ Hoàng Thắng', 13000.00, 5),
('N25DCAT055', N'Nguyễn Quang Trung', 14000.00, 7),
('N25DCAT034', N'Lê Hồng Phong', 16000.00, 7);
GO

-- 3. DU AN

CREATE TABLE PROJECT (
    Pnumber INT PRIMARY KEY,
    Pname NVARCHAR(100) NOT NULL,
    Plocation NVARCHAR(100),
    Dno INT NOT NULL,
    FOREIGN KEY (Dno) REFERENCES DEPARTMENT(Dnumber)
);

INSERT INTO PROJECT VALUES
(1, N'Phần mềm quản lý sinh viên', N'Hà Nội', 5),
(2, N'Hệ thống quản lý nhân sự', N'TP. Hồ Chí Minh', 5),
(3, N'Kiểm thử bảo mật website', N'TP. Hồ Chí Minh', 7),
(4, N'Phân tích lỗ hổng ứng dụng', N'Đà Nẵng', 7);
GO

-- 4. STORED PROCEDURE

CREATE PROCEDURE RaiseDepartmentSalary
    @p_dept INT,
    @p_amount DECIMAL(12,2),
    @p_affected INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE EMPLOYEE
    SET Salary = Salary + @p_amount
    WHERE Dno = @p_dept;

    SET @p_affected = @@ROWCOUNT;
END;
GO

-- 5. KIEM TRA DU LIEU

SELECT * FROM DEPARTMENT;

SELECT * FROM EMPLOYEE ORDER BY Ssn;

SELECT * FROM PROJECT ORDER BY Pnumber;
GO
