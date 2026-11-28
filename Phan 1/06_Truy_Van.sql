USE QuanLyChuoiTraSua;
GO

/* ==========================================================================
   NHÓM A – TRUY VẤN CƠ BẢN (4 CÂU)
   ========================================================================== */

-- Câu A1: Hiển thị danh sách đồ uống đang kinh doanh (đang bán) trên thực đơn
SELECT 
    MaDU,
    TenDU,
    LoaiDU,
    GiaBan,
    TrangThai
FROM DO_UONG
WHERE TrangThai IN (N'Đang bán', N'Đang kinh doanh')
ORDER BY LoaiDU ASC, GiaBan ASC;
GO

-- Câu A2: Tìm kiếm khách hàng theo tên hoặc số điện thoại (sử dụng tham số @TuKhoa)
DECLARE @TuKhoa NVARCHAR(100) = N'0912'; -- Có thể đổi thành tên như N'Tuấn', N'Nhi' hoặc SĐT

SELECT 
    MaKH,
    HoTen,
    SDT,
    NgayDangKy,
    DiemTichLuy
FROM KHACH_HANG
WHERE HoTen LIKE N'%' + @TuKhoa + N'%'
   OR SDT LIKE '%' + @TuKhoa + '%'
ORDER BY DiemTichLuy DESC;
GO

-- Câu A3: Liệt kê hóa đơn trong khoảng thời gian do người dùng chọn
DECLARE @TuNgay DATETIME2(0) = '2026-09-01 00:00:00';
DECLARE @DenNgay DATETIME2(0) = '2026-09-30 23:59:59';

SELECT 
    HD.MaHD,
    HD.NgayLap,
    HD.PhuongThucTT,
    ISNULL(KH.MaKH, 'VANG_LAI') AS MaKH,
    ISNULL(KH.HoTen, N'Khách vãng lai') AS TenKhachHang,
    NV.MaNV,
    NV.HoTen AS TenNhanVienLap
FROM HOA_DON HD
JOIN NHAN_VIEN NV ON HD.MaNV = NV.MaNV
LEFT JOIN KHACH_HANG KH ON HD.MaKH = KH.MaKH
WHERE HD.NgayLap BETWEEN @TuNgay AND @DenNgay
ORDER BY HD.NgayLap ASC;
GO

-- Câu A4: Hiển thị chi tiết hóa đơn (Mã HĐ, ngày lập, nhân viên, tên đồ uống, size, đường, đá, số lượng, đơn giá, thành tiền)
SELECT 
    HD.MaHD,
    HD.NgayLap,
    NV.HoTen AS TenNhanVien,
    ISNULL(KH.HoTen, N'Khách vãng lai') AS TenKhachHang,
    CTHD.MaCTHD,
    DU.TenDU,
    CTHD.Size,
    CTHD.MucDuong,
    CTHD.MucDa,
    CTHD.SoLuong,
    CTHD.DonGiaBan,
    (CTHD.SoLuong * CTHD.DonGiaBan) AS ThanhTienDong
FROM HOA_DON HD
JOIN NHAN_VIEN NV ON HD.MaNV = NV.MaNV
LEFT JOIN KHACH_HANG KH ON HD.MaKH = KH.MaKH
JOIN CHI_TIET_HOA_DON CTHD ON HD.MaHD = CTHD.MaHD
JOIN DO_UONG DU ON CTHD.MaDU = DU.MaDU
ORDER BY HD.MaHD ASC, CTHD.MaCTHD ASC;
GO


/* ==========================================================================
   NHÓM B – TRUY VẤN TỔNG HỢP (6 CÂU)
   ========================================================================== */

-- Câu B1: Tính tổng tiền của từng hóa đơn từ bảng CHI_TIET_HOA_DON
-- Công thức: TongTien = SUM(SoLuong * DonGiaBan)
SELECT 
    HD.MaHD,
    HD.NgayLap,
    HD.PhuongThucTT,
    ISNULL(KH.HoTen, N'Khách vãng lai') AS TenKhachHang,
    NV.HoTen AS TenNhanVienLap,
    SUM(CTHD.SoLuong) AS TongSoLy,
    SUM(CTHD.SoLuong * CTHD.DonGiaBan) AS TongTienHoaDon
FROM HOA_DON HD
JOIN NHAN_VIEN NV ON HD.MaNV = NV.MaNV
LEFT JOIN KHACH_HANG KH ON HD.MaKH = KH.MaKH
JOIN CHI_TIET_HOA_DON CTHD ON HD.MaHD = CTHD.MaHD
GROUP BY 
    HD.MaHD, 
    HD.NgayLap, 
    HD.PhuongThucTT, 
    KH.HoTen, 
    NV.HoTen
ORDER BY HD.MaHD ASC;
GO

-- Câu B2: Thống kê doanh thu của từng chi nhánh
-- Chuỗi liên kết: CHI_NHANH -> NHAN_VIEN -> HOA_DON -> CHI_TIET_HOA_DON
SELECT 
    CN.MaCN,
    CN.TenCN,
    COUNT(DISTINCT HD.MaHD) AS TongSoHoaDon,
    ISNULL(SUM(CTHD.SoLuong), 0) AS TongSoLyBanRa,
    ISNULL(SUM(CTHD.SoLuong * CTHD.DonGiaBan), 0) AS TongDoanhThu
FROM CHI_NHANH CN
LEFT JOIN NHAN_VIEN NV ON CN.MaCN = NV.MaCN
LEFT JOIN HOA_DON HD ON NV.MaNV = HD.MaNV
LEFT JOIN CHI_TIET_HOA_DON CTHD ON HD.MaHD = CTHD.MaHD
GROUP BY CN.MaCN, CN.TenCN
ORDER BY TongDoanhThu DESC;
GO

-- Câu B3: Tìm 5 đồ uống bán chạy nhất dựa trên tổng số lượng ly đã bán
SELECT TOP 5 WITH TIES
    DU.MaDU,
    DU.TenDU,
    DU.LoaiDU,
    SUM(CTHD.SoLuong) AS TongSoLuongDaBan,
    SUM(CTHD.SoLuong * CTHD.DonGiaBan) AS DoanhThuMangLai
FROM DO_UONG DU
JOIN CHI_TIET_HOA_DON CTHD ON DU.MaDU = CTHD.MaDU
GROUP BY DU.MaDU, DU.TenDU, DU.LoaiDU
ORDER BY TongSoLuongDaBan DESC;
GO

-- Câu B4: Xếp hạng khách hàng thành viên theo tổng số tiền đã chi tiêu
-- Chỉ tính trên KHACH_HANG thành viên (không gộp hóa đơn khách vãng lai MaKH IS NULL)
SELECT 
    DENSE_RANK() OVER (ORDER BY ISNULL(SUM(CTHD.SoLuong * CTHD.DonGiaBan), 0) DESC) AS HangKhachHang,
    KH.MaKH,
    KH.HoTen,
    KH.SDT,
    COUNT(DISTINCT HD.MaHD) AS SoLanMuaHang,
    ISNULL(SUM(CTHD.SoLuong * CTHD.DonGiaBan), 0) AS TongChiTieu
FROM KHACH_HANG KH
LEFT JOIN HOA_DON HD ON KH.MaKH = HD.MaKH
LEFT JOIN CHI_TIET_HOA_DON CTHD ON HD.MaHD = CTHD.MaHD
GROUP BY KH.MaKH, KH.HoTen, KH.SDT
ORDER BY TongChiTieu DESC;
GO

-- Câu B5: Tìm nhân viên lập nhiều hóa đơn nhất
SELECT TOP 1 WITH TIES
    NV.MaNV,
    NV.HoTen,
    NV.ChucVu,
    CN.TenCN,
    COUNT(HD.MaHD) AS SoHoaDonDaLap
FROM NHAN_VIEN NV
JOIN CHI_NHANH CN ON NV.MaCN = CN.MaCN
JOIN HOA_DON HD ON NV.MaNV = HD.MaNV
GROUP BY NV.MaNV, NV.HoTen, NV.ChucVu, CN.TenCN
ORDER BY SoHoaDonDaLap DESC;
GO

-- Câu B6: Thống kê doanh thu theo từng tháng và từng chi nhánh
SELECT 
    YEAR(HD.NgayLap) AS Nam,
    MONTH(HD.NgayLap) AS Thang,
    CN.MaCN,
    CN.TenCN,
    COUNT(DISTINCT HD.MaHD) AS SoHoaDon,
    SUM(CTHD.SoLuong) AS TongSoLy,
    SUM(CTHD.SoLuong * CTHD.DonGiaBan) AS DoanhThuThang
FROM CHI_NHANH CN
JOIN NHAN_VIEN NV ON CN.MaCN = NV.MaCN
JOIN HOA_DON HD ON NV.MaNV = HD.MaNV
JOIN CHI_TIET_HOA_DON CTHD ON HD.MaHD = CTHD.MaHD
GROUP BY 
    YEAR(HD.NgayLap), 
    MONTH(HD.NgayLap), 
    CN.MaCN, 
    CN.TenCN
ORDER BY Nam ASC, Thang ASC, DoanhThuThang DESC;
GO


/* ==========================================================================
   NHÓM C – TRUY VẤN NÂNG CAO (2 CÂU)
   ========================================================================== */

-- Câu C1: Tìm các đồ uống chưa từng xuất hiện trong bất kỳ chi tiết hóa đơn nào
SELECT 
    DU.MaDU,
    DU.TenDU,
    DU.LoaiDU,
    DU.GiaBan,
    DU.TrangThai
FROM DO_UONG DU
WHERE NOT EXISTS (
    SELECT 1 
    FROM CHI_TIET_HOA_DON CTHD 
    WHERE CTHD.MaDU = DU.MaDU
);
GO

-- Câu C2: Tìm khách hàng thành viên có tổng chi tiêu vượt một ngưỡng cho trước
DECLARE @NguongChiTieu DECIMAL(12, 0) = 300000; -- Ngưỡng chi tiêu (VNĐ), có thể thay đổi tùy ý

SELECT 
    KH.MaKH,
    KH.HoTen,
    KH.SDT,
    COUNT(DISTINCT HD.MaHD) AS SoHoaDonDaMua,
    SUM(CTHD.SoLuong * CTHD.DonGiaBan) AS TongChiTieu
FROM KHACH_HANG KH
JOIN HOA_DON HD ON KH.MaKH = HD.MaKH
JOIN CHI_TIET_HOA_DON CTHD ON HD.MaHD = CTHD.MaHD
GROUP BY KH.MaKH, KH.HoTen, KH.SDT
HAVING SUM(CTHD.SoLuong * CTHD.DonGiaBan) > @NguongChiTieu
ORDER BY TongChiTieu DESC;
GO