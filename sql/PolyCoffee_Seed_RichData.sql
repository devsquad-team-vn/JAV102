-- =============================================================================
-- POLYCOFFEE - SCRIPT BỔ SUNG DỮ LIỆU MẪU PHONG PHÚ (AN TOÀN, KHÔNG XÓA DỮ LIỆU CŨ)
-- Mục đích: Bơm dữ liệu thực tế cho đầy đủ 13 bảng & cập nhật 2 Stored Procedure Lab 6
-- Dùng được lặp lại nhiều lần nhờ kiểm tra IF NOT EXISTS theo mã định danh.
-- =============================================================================

SET NOCOUNT ON;
GO

-- =============================================================================
-- 0. CẬP NHẬT 2 STORED PROCEDURE THỐNG KÊ LAB 6 (KHÔNG LÀM MẤT DỮ LIỆU)
-- =============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_revenue_by_day
    @tu_ngay  DATE,
    @den_ngay DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        CAST(ngay_tao AS DATE) AS ngay,
        COUNT(*) AS so_don_hoan_tat,
        SUM(tong_thanh_toan) AS doanh_thu
    FROM dbo.DON_HANG
    WHERE trang_thai_don = 'COMPLETED'
      AND trang_thai_tt = 'PAID'
      AND CAST(ngay_tao AS DATE) BETWEEN @tu_ngay AND @den_ngay
    GROUP BY CAST(ngay_tao AS DATE)
    ORDER BY ngay ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_top_5_best_selling_drinks
    @tu_ngay  DATE = NULL,
    @den_ngay DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 5
        sp.id_san_pham,
        sp.ma_san_pham,
        sp.ten_san_pham,
        ISNULL(SUM(ct.so_luong), 0) AS tong_ly_ban_ra,
        ISNULL(SUM(CAST(ct.so_luong AS BIGINT) * (ct.don_gia_chot + ISNULL(ct.tong_tien_topping, 0))), 0) AS doanh_so_mon
    FROM dbo.CHI_TIET_DON_HANG ct
    INNER JOIN dbo.DON_HANG dh ON dh.id_don_hang = ct.id_don_hang
    INNER JOIN dbo.KICH_CO_SAN_PHAM kc ON kc.id_kich_co_sp = ct.id_kich_co_sp
    INNER JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham
    WHERE dh.trang_thai_don = 'COMPLETED'
      AND (@tu_ngay IS NULL OR CAST(dh.ngay_tao AS DATE) >= @tu_ngay)
      AND (@den_ngay IS NULL OR CAST(dh.ngay_tao AS DATE) <= @den_ngay)
    GROUP BY sp.id_san_pham, sp.ma_san_pham, sp.ten_san_pham
    ORDER BY tong_ly_ban_ra DESC;
END
GO

-- =============================================================================
-- 1. DANH_MUC (+4 danh mục -> tổng 8)
-- =============================================================================
IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM05')
    INSERT INTO dbo.DANH_MUC (ma_danh_muc, ten_danh_muc, mo_ta, thu_tu_hien_thi, trang_thai)
    VALUES ('DM05', N'Cà phê Ý (Espresso)', N'Espresso, Latte, Cappuccino, Caramel Macchiato chuẩn máy Ý', 5, 'ACTIVE');

IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM06')
    INSERT INTO dbo.DANH_MUC (ma_danh_muc, ten_danh_muc, mo_ta, thu_tu_hien_thi, trang_thai)
    VALUES ('DM06', N'Trà nguyên lá & Cold Brew', N'Cà phê ủ lạnh 16 giờ và trà nguyên lá hương hoa trái tự nhiên', 6, 'ACTIVE');

IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM07')
    INSERT INTO dbo.DANH_MUC (ma_danh_muc, ten_danh_muc, mo_ta, thu_tu_hien_thi, trang_thai)
    VALUES ('DM07', N'Nước ép & Sinh tố tươi', N'Trái cây tươi ép lạnh và sinh tố giữ trọn vitamin tự nhiên', 7, 'ACTIVE');

IF NOT EXISTS (SELECT 1 FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM08')
    INSERT INTO dbo.DANH_MUC (ma_danh_muc, ten_danh_muc, mo_ta, thu_tu_hien_thi, trang_thai)
    VALUES ('DM08', N'Combo & Quà tặng', N'Combo tiết kiệm sáng chiều và cà phê hạt rang đóng gói mang về', 8, 'ACTIVE');
GO

-- =============================================================================
-- 2. SAN_PHAM (+18 món -> tổng 25 món) & 3. KICH_CO_SAN_PHAM (+44 size)
-- =============================================================================
DECLARE @dm1 INT = (SELECT TOP 1 id_danh_muc FROM dbo.DANH_MUC ORDER BY CASE WHEN ma_danh_muc IN ('DM01','DM0001') THEN 0 ELSE 1 END, id_danh_muc);
DECLARE @dm2 INT = (SELECT TOP 1 id_danh_muc FROM dbo.DANH_MUC ORDER BY CASE WHEN ma_danh_muc IN ('DM02','DM0002') THEN 0 ELSE 1 END, id_danh_muc);
DECLARE @dm3 INT = (SELECT TOP 1 id_danh_muc FROM dbo.DANH_MUC ORDER BY CASE WHEN ma_danh_muc IN ('DM03','DM0003') THEN 0 ELSE 1 END, id_danh_muc);
DECLARE @dm4 INT = (SELECT TOP 1 id_danh_muc FROM dbo.DANH_MUC ORDER BY CASE WHEN ma_danh_muc IN ('DM04','DM0004') THEN 0 ELSE 1 END, id_danh_muc);
DECLARE @dm5 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM05');
DECLARE @dm6 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM06');
DECLARE @dm7 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM07');
DECLARE @dm8 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM08');

DECLARE @Products TABLE (
    ma VARCHAR(15), dm INT, ten NVARCHAR(150), img VARCHAR(255), mota NVARCHAR(500),
    duong BIT, topping BIT, banchay BIT, monmoi BIT, st VARCHAR(20),
    sGia BIGINT, mGia BIGINT, lGia BIGINT, tcGia BIGINT, mOut BIT
);

INSERT INTO @Products VALUES
('SP0008', @dm1, N'Cà phê đen đá Sài Gòn', '/assets/img/ca-phe-sua-da.jpg', N'Robusta Buôn Ma Thuột rang vừa, hương thơm nồng nàn, hậu ngọt thanh', 1, 1, 1, 0, 'AVAILABLE', 25000, 30000, 36000, NULL, 0),
('SP0009', @dm1, N'Cà phê muối Huế', '/assets/img/bac-xiu.jpg', N'Kem muối béo mặn hòa quyện cùng cà phê phin đậm đà chuẩn vị cố đô', 1, 1, 1, 1, 'AVAILABLE', 35000, 42000, 49000, NULL, 0),
('SP0010', @dm1, N'Cà phê cốt dừa Bến Tre', '/assets/img/bac-xiu.jpg', N'Cốt dừa tươi xay mịn cùng đá tuyết và espresso đậm hương', 0, 1, 0, 1, 'AVAILABLE', NULL, 45000, 52000, NULL, 0),
('SP0011', @dm5, N'Latte nóng nghệ thuật', '/assets/img/no-image.svg', N'Double Espresso kết hợp sữa tươi thanh trùng đánh bọt mịn mượt', 1, 1, 1, 0, 'AVAILABLE', 42000, 49000, 56000, NULL, 0),
('SP0012', @dm5, N'Americano đá', '/assets/img/ca-phe-sua-da.jpg', N'Espresso pha loãng chuẩn Ý thanh mát, giữ trọn độ tỉnh táo', 1, 0, 0, 0, 'AVAILABLE', 35000, 42000, 48000, NULL, 0),
('SP0013', @dm5, N'Caramel Macchiato', '/assets/img/bac-xiu.jpg', N'Vani thơm dịu, sữa tươi béo và sốt caramel muối phủ trên espresso', 1, 1, 1, 0, 'AVAILABLE', 45000, 52000, 59000, NULL, 0),
('SP0014', @dm5, N'Cappuccino Ý', '/assets/img/hero-coffee.jpg', N'Cân bằng hoàn hảo giữa espresso, sữa nóng và lớp bọt sữa dày mịn', 1, 0, 0, 0, 'AVAILABLE', 42000, 49000, NULL, NULL, 0),
('SP0015', @dm2, N'Trà vải hoa hồng', '/assets/img/tra-dao-cam-sa.jpg', N'Trà lài ủ lạnh kết hợp vải thiều mọng nước và cánh hoa hồng thơm nhẹ', 1, 1, 1, 1, 'AVAILABLE', NULL, 45000, 55000, NULL, 0),
('SP0016', @dm2, N'Trà dâu tằm Đà Lạt', '/assets/img/tra-dao-cam-sa.jpg', N'Mứt dâu tằm ngâm đường phèn thanh chua ngọt dịu giải nhiệt ngày hè', 1, 1, 0, 1, 'AVAILABLE', NULL, 48000, 56000, NULL, 0),
('SP0017', @dm2, N'Hồng trà kem phô mai', '/assets/img/tra-sua-oolong.jpg', N'Hồng trà Assam đậm vị phủ lớp macchiato phô mai mặn béo', 1, 1, 1, 0, 'AVAILABLE', 39000, 47000, 55000, NULL, 0),
('SP0018', @dm6, N'Cold Brew cam vàng', '/assets/img/ca-phe-sua-da.jpg', N'Cà phê Arabica Cầu Đất ủ lạnh 16 tiếng cùng lát cam vàng tươi mát', 1, 0, 0, 1, 'AVAILABLE', NULL, 52000, 62000, NULL, 0),
('SP0019', @dm6, N'Trà lài hạnh nhân', '/assets/img/tra-sua-oolong.jpg', N'Trà xanh hương lài dịu nhẹ kết hợp sữa hạnh nhân thơm bùi ít béo', 1, 1, 0, 1, 'AVAILABLE', 42000, 49000, 56000, NULL, 0),
('SP0020', @dm3, N'Chocolate đá xay', '/assets/img/drink-default.jpg', N'Sô-cô-la Bỉ nguyên chất xay mịn cùng sữa tươi và kem whipping', 0, 1, 0, 0, 'AVAILABLE', NULL, 55000, 65000, NULL, 0),
('SP0021', @dm3, N'Matcha Kem Phô Mai', '/assets/img/matcha-da-xay.jpg', N'Trà xanh Uji thanh chát nhẹ phủ lớp kem cheese mặn béo quyến rũ', 1, 1, 1, 1, 'AVAILABLE', 48000, 56000, 64000, NULL, 1),
('SP0022', @dm7, N'Nước ép cam dứa mật ong', '/assets/img/tra-dao-cam-sa.jpg', N'Cam sành và dứa mật ép lạnh không đường, bổ sung vitamin C tự nhiên', 0, 0, 0, 1, 'AVAILABLE', NULL, 46000, 54000, NULL, 0),
('SP0023', @dm7, N'Sinh tố bơ sáp Đắk Lắk', '/assets/img/matcha-da-xay.jpg', N'Bơ sáp chín tự nhiên xay cùng sữa đặc và sữa tươi thơm béo', 0, 1, 0, 0, 'OUT_OF_STOCK', NULL, 55000, 65000, NULL, 0),
('SP0024', @dm4, N'Bánh Tiramisu Ý', '/assets/img/croissant.jpg', N'Bánh lạnh phô mai Mascarpone thấm đẫm hương espresso và cacao', 0, 0, 1, 0, 'AVAILABLE', NULL, NULL, NULL, 42000, 0),
('SP0025', @dm8, N'Combo Sáng Năng Lượng', '/assets/img/croissant.jpg', N'01 Cà phê sữa đá Size M kèm 01 Bánh Croissant bơ tỏi nướng nóng', 0, 0, 1, 1, 'AVAILABLE', NULL, NULL, NULL, 59000, 0);

INSERT INTO dbo.SAN_PHAM (ma_san_pham, id_danh_muc, ten_san_pham, hinh_anh, mo_ta, cho_phep_duong_da, cho_phep_topping, la_mon_ban_chay, la_mon_moi, trang_thai)
SELECT p.ma, p.dm, p.ten, p.img, p.mota, p.duong, p.topping, p.banchay, p.monmoi, p.st
FROM @Products p
WHERE NOT EXISTS (SELECT 1 FROM dbo.SAN_PHAM sp WHERE sp.ma_san_pham = p.ma OR sp.ten_san_pham = p.ten);

-- Insert Size S / M / L / Tiêu chuẩn cho các món mới (không trùng UK_KICH_CO_SP_TenSize)
INSERT INTO dbo.KICH_CO_SAN_PHAM (id_san_pham, ten_kich_co, gia_ban, trang_thai)
SELECT sp.id_san_pham, N'Size S', p.sGia, 'AVAILABLE'
FROM @Products p JOIN dbo.SAN_PHAM sp ON sp.ma_san_pham = p.ma
WHERE p.sGia IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.KICH_CO_SAN_PHAM k WHERE k.id_san_pham = sp.id_san_pham AND k.ten_kich_co = N'Size S');

INSERT INTO dbo.KICH_CO_SAN_PHAM (id_san_pham, ten_kich_co, gia_ban, trang_thai)
SELECT sp.id_san_pham, N'Size M', p.mGia, 'AVAILABLE'
FROM @Products p JOIN dbo.SAN_PHAM sp ON sp.ma_san_pham = p.ma
WHERE p.mGia IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.KICH_CO_SAN_PHAM k WHERE k.id_san_pham = sp.id_san_pham AND k.ten_kich_co = N'Size M');

INSERT INTO dbo.KICH_CO_SAN_PHAM (id_san_pham, ten_kich_co, gia_ban, trang_thai)
SELECT sp.id_san_pham, N'Size L', p.lGia, CASE WHEN p.mOut = 1 THEN 'OUT_OF_STOCK' ELSE 'AVAILABLE' END
FROM @Products p JOIN dbo.SAN_PHAM sp ON sp.ma_san_pham = p.ma
WHERE p.lGia IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.KICH_CO_SAN_PHAM k WHERE k.id_san_pham = sp.id_san_pham AND k.ten_kich_co = N'Size L');

INSERT INTO dbo.KICH_CO_SAN_PHAM (id_san_pham, ten_kich_co, gia_ban, trang_thai)
SELECT sp.id_san_pham, N'Tiêu chuẩn', p.tcGia, 'AVAILABLE'
FROM @Products p JOIN dbo.SAN_PHAM sp ON sp.ma_san_pham = p.ma
WHERE p.tcGia IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.KICH_CO_SAN_PHAM k WHERE k.id_san_pham = sp.id_san_pham AND k.ten_kich_co = N'Tiêu chuẩn');
GO

-- =============================================================================
-- 4. TOPPING (+6 topping -> tổng 10)
-- =============================================================================
DECLARE @Tops TABLE (ma VARCHAR(15), ten NVARCHAR(100), gia BIGINT, img VARCHAR(255), st VARCHAR(20));
INSERT INTO @Tops VALUES
('TP05', N'Trân châu đường đen', 12000, '/assets/img/tp-tran-chau-trang.jpg', 'AVAILABLE'),
('TP06', N'Thạch cà phê giòn', 10000, '/assets/img/tp-espresso.jpg', 'AVAILABLE'),
('TP07', N'Pudding trứng mềm', 12000, '/assets/img/tp-kem-pho-mai.jpg', 'AVAILABLE'),
('TP08', N'Thạch vải giòn', 10000, '/assets/img/tp-thach-dao.jpg', 'AVAILABLE'),
('TP09', N'Kem tươi Whipping', 12000, '/assets/img/tp-kem-pho-mai.jpg', 'AVAILABLE'),
('TP10', N'Hạt sen ninh mật', 14000, '/assets/img/no-image.svg', 'OUT_OF_STOCK');

INSERT INTO dbo.TOPPING (ma_topping, ten_topping, gia_topping, hinh_anh, trang_thai)
SELECT t.ma, t.ten, t.gia, t.img, t.st
FROM @Tops t
WHERE NOT EXISTS (SELECT 1 FROM dbo.TOPPING x WHERE x.ma_topping = t.ma OR x.ten_topping = t.ten);
GO

-- =============================================================================
-- 5. NHAN_VIEN (+10 nhân viên -> tổng 13, đủ 2 trang 10 NV/trang; pass mặc định: 123456 SHA-256)
-- =============================================================================
DECLARE @Hash123456 VARCHAR(255) = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92';
DECLARE @Staffs TABLE (ma VARCHAR(15), u VARCHAR(50), em VARCHAR(120), ht NVARCHAR(100), sdt VARCHAR(15), dc NVARCHAR(255), av VARCHAR(255), role VARCHAR(20), act BIT);
INSERT INTO @Staffs VALUES
('NV0005', 'admin_mai',   'mai.pham@polycoffee.vn',   N'Phạm Ngọc Mai',    '0904111222', N'15 Nguyễn Thị Minh Khai, Q.1, TP.HCM', '/assets/avatar/nv002.jpg', 'ADMIN', 1),
('NV0006', 'staff_duc',   'duc.nguyen@polycoffee.vn', N'Nguyễn Minh Đức',  '0904222333', N'220 Cách Mạng Tháng 8, Q.3, TP.HCM',   '/assets/avatar/nv003.jpg', 'STAFF', 1),
('NV0007', 'staff_linh',  'linh.vo@polycoffee.vn',    N'Võ Thùy Linh',     '0904333444', N'78 Cộng Hòa, Q.Tân Bình, TP.HCM',      '/assets/avatar/nv002.jpg', 'STAFF', 1),
('NV0008', 'staff_hoang', 'hoang.bui@polycoffee.vn',  N'Bùi Huy Hoàng',    '0904444555', N'310 Quang Trung, Q.Gò Vấp, TP.HCM',    '/assets/avatar/nv001.jpg', 'STAFF', 1),
('NV0009', 'staff_vy',    'vy.dang@polycoffee.vn',    N'Đặng Thảo Vy',     '0904555666', N'56 Võ Văn Ngân, TP.Thủ Đức, TP.HCM',   '/assets/avatar/nv002.jpg', 'STAFF', 1),
('NV0010', 'staff_tuan',  'tuan.do@polycoffee.vn',    N'Đỗ Anh Tuấn',      '0904666777', N'102 Hậu Giang, Q.6, TP.HCM',           '/assets/avatar/nv003.jpg', 'STAFF', 1),
('NV0011', 'staff_han',   'han.ngo@polycoffee.vn',    N'Ngô Gia Hân',      '0904777888', N'19 Hoàng Diệu, Q.4, TP.HCM',           '/assets/avatar/default.jpg', 'STAFF', 1),
('NV0012', 'staff_phuc',  'phuc.ly@polycoffee.vn',    N'Lý Thiên Phúc',    '0904888999', N'412 Lê Văn Sỹ, Q.3, TP.HCM',           '/assets/avatar/nv001.jpg', 'STAFF', 1),
('NV0013', 'staff_nhi',   'nhi.truong@polycoffee.vn', N'Trương Yến Nhi',   '0904999000', N'67 Phan Xích Long, Phú Nhuận, TP.HCM', '/assets/avatar/nv002.jpg', 'STAFF', 1),
('NV0014', 'staff_khang', 'khang.huynh@polycoffee.vn',N'Huỳnh Bảo Khang',  '0904000111', N'95 Trần Hưng Đạo, Q.5, TP.HCM',        '/assets/avatar/default.jpg', 'STAFF', 0);

INSERT INTO dbo.NHAN_VIEN (ma_nhan_vien, ten_dang_nhap, email, mat_khau_bam, ho_ten, so_dien_thoai, dia_chi, anh_dai_dien, vai_tro, so_lan_sai_mk, dang_hoat_dong)
SELECT s.ma, s.u, s.em, @Hash123456, s.ht, s.sdt, s.dc, s.av, s.role, 0, s.act
FROM @Staffs s
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.NHAN_VIEN nv
    WHERE nv.ma_nhan_vien = s.ma OR nv.ten_dang_nhap = s.u OR nv.email = s.em
);
GO

-- =============================================================================
-- 6. KHACH_HANG (+15 khách hàng -> tổng 18; pass mặc định: 123456 SHA-256)
-- =============================================================================
DECLARE @Hash123456 VARCHAR(255) = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92';
DECLARE @Custs TABLE (ma VARCHAR(15), sdt VARCHAR(15), ht NVARCHAR(100), em VARCHAR(120), ns DATE, av VARCHAR(255), dkd INT, tdt INT, hang NVARCHAR(20), pin VARCHAR(10), kh BIT);
INSERT INTO @Custs VALUES
('KH0004', '0911000004', N'Nguyễn Thanh Tùng',  'tung.nguyen@gmail.com',  '1998-03-11', '/assets/avatar/kh001.jpg', 320, 1250, N'Kim Cương', NULL, 1),
('KH0005', '0911000005', N'Trần Bảo Ngọc',      'ngoc.tran@gmail.com',    '2000-07-22', '/assets/avatar/kh002.jpg', 180,  620, N'Vàng',      NULL, 1),
('KH0006', '0911000006', N'Lê Hoàng Phúc',      'phuc.le@gmail.com',      '1999-11-05', '/assets/avatar/kh001.jpg',  95,  310, N'Bạc',       NULL, 1),
('KH0007', '0911000007', N'Phạm Minh Anh',      'anh.pham@gmail.com',     '2002-01-19', '/assets/avatar/kh002.jpg',  60,  140, N'Bạc',       NULL, 1),
('KH0008', '0911000008', N'Đặng Quốc Bảo',      'bao.dang@gmail.com',     '1997-08-30', '/assets/avatar/default.jpg',240, 1080, N'Kim Cương', NULL, 1),
('KH0009', '0911000009', N'Vũ Hải Yến',         'yen.vu@gmail.com',       '2001-12-09', '/assets/avatar/kh002.jpg',  35,   80, N'Đồng',      NULL, 1),
('KH0010', '0911000010', N'Hoàng Gia Huy',      'huy.hoang@gmail.com',    '1996-04-25', '/assets/avatar/kh001.jpg', 150,  490, N'Vàng',      NULL, 1),
('KH0011', '0911000011', N'Bùi Khánh Linh',     'linh.bui@gmail.com',     '2004-06-14', '/assets/avatar/kh002.jpg',  25,   55, N'Đồng',      NULL, 1),
('KH0012', '0911000012', N'Đỗ Quang Vinh',      'vinh.do@gmail.com',      '1995-09-02', '/assets/avatar/kh001.jpg', 210,  780, N'Vàng',      NULL, 1),
('KH0013', '0911000013', N'Ngô Phương Thảo',    'thao.ngo@gmail.com',     '2000-02-28', '/assets/avatar/kh002.jpg',  85,  230, N'Bạc',       NULL, 1),
('KH0014', '0911000014', N'Dương Tấn Phát',     'phat.duong@gmail.com',   '1999-10-17', '/assets/avatar/default.jpg', 40,   90, N'Đồng',      NULL, 1),
('KH0015', '0911000015', N'Phan Quỳnh Như',     'nhu.phan@gmail.com',     '2003-05-08', '/assets/avatar/kh002.jpg', 110,  410, N'Vàng',      NULL, 1),
('KH0016', '0911000016', N'Lương Văn Kiên',     NULL,                     NULL,         NULL,                      18,   18, N'Đồng',     '351904', 0),
('KH0017', '0911000017', N'Trịnh Mỹ Duyên',     NULL,                     NULL,         NULL,                      30,   30, N'Đồng',     '684217', 0),
('KH0018', '0911000018', N'Hồ Tuấn Kiệt',       NULL,                     NULL,         NULL,                      12,   12, N'Đồng',     '920415', 0);

INSERT INTO dbo.KHACH_HANG (ma_khach_hang, so_dien_thoai, ho_ten, email, mat_khau_bam, ngay_sinh, anh_dai_dien, diem_kha_dung, tong_diem_tich_luy, hang_thanh_vien, ma_pin_kich_hoat, da_kich_hoat, dang_hoat_dong)
SELECT c.ma, c.sdt, c.ht, c.em, CASE WHEN c.kh = 1 THEN @Hash123456 ELSE NULL END, c.ns, c.av, c.dkd, c.tdt, c.hang, c.pin, c.kh, 1
FROM @Custs c
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.KHACH_HANG x
    WHERE x.ma_khach_hang = c.ma OR x.so_dien_thoai = c.sdt OR (c.em IS NOT NULL AND x.email = c.em)
);
GO

-- =============================================================================
-- 7. KHUYEN_MAI (+7 mã -> tổng 10) & 8. VI_VOUCHER_KHACH_HANG (+15 bản ghi)
-- =============================================================================
DECLARE @Vouchers TABLE (code VARCHAR(20), ten NVARCHAR(150), mota NVARCHAR(500), loai VARCHAR(20), gtri BIGINT, maxg BIGINT, mint BIGINT, pv VARCHAR(20), hang NVARCHAR(20), diem INT, tong INT, dadung INT, gh INT, d1 INT, d2 INT, st VARCHAR(20));
INSERT INTO @Vouchers VALUES
('WEB15K',   N'Giảm 15.000đ đặt đơn Online',       N'Áp dụng cho khách hàng đặt món qua Web từ 70.000đ',           'FIXED_AMOUNT', 15000, 15000,  70000, 'WEB',           NULL,        0, 500, 18, 2, -20,  45, 'ACTIVE'),
('POS10K',   N'Ưu đãi quầy POS giảm 10.000đ',      N'Áp dụng trực tiếp khi thanh toán tại quầy từ 50.000đ',       'FIXED_AMOUNT', 10000, 10000,  50000, 'POS',           NULL,        0, 400, 24, 3, -20,  45, 'ACTIVE'),
('FREESHIP', N'Combo Sáng giảm 20%',               N'Giảm 20% tối đa 35.000đ cho hóa đơn từ 90.000đ',             'PERCENT',         20, 35000,  90000, 'PUBLIC',        NULL,        0, 300, 14, 2, -15,  30, 'ACTIVE'),
('BAC15K',   N'Đặc quyền hạng Bạc giảm 15.000đ',   N'Dành cho thành viên từ hạng Bạc trở lên',                    'FIXED_AMOUNT', 15000, 15000,  75000, 'TIER_REWARD',   N'Bạc',      0, 300,  9, 2, -15,  60, 'ACTIVE'),
('KIMCUONG', N'Tri ân Kim Cương giảm 50.000đ',     N'Dành riêng cho khách hàng Kim Cương hóa đơn từ 150.000đ',    'FIXED_AMOUNT', 50000, 50000, 150000, 'TIER_REWARD',   N'Kim Cương',0, 150,  4, 2, -15,  60, 'ACTIVE'),
('DOI40K',   N'Đổi 40 điểm nhận Voucher 40.000đ',  N'Đổi điểm tích lũy trong Ví Voucher áp dụng đơn từ 120.000đ','FIXED_AMOUNT', 40000, 40000, 120000, 'REDEEM_POINTS', NULL,       40, 250,  7, 2, -10,  45, 'ACTIVE'),
('HE2026',   N'Khuyến mãi Chào Hè (Đã hết hạn)',   N'Chương trình mùa hè đã kết thúc hiệu lực',                    'PERCENT',         15, 25000,  80000, 'ALL',           NULL,        0, 200,198, 1, -60, -10, 'EXPIRED');

INSERT INTO dbo.KHUYEN_MAI (ma_code_km, ten_khuyen_mai, mo_ta, loai_giam_gia, gia_tri_giam, giam_toi_da, don_toi_thieu, pham_vi_ap_dung, hang_toi_thieu, diem_can_doi, tong_luot_phat_hanh, so_luot_da_dung, gioi_han_moi_khach, ngay_bat_dau, ngay_ket_thuc, trang_thai)
SELECT v.code, v.ten, v.mota, v.loai, v.gtri, v.maxg, v.mint, v.pv, v.hang, v.diem, v.tong, v.dadung, v.gh,
       DATEADD(DAY, v.d1, SYSDATETIME()), DATEADD(DAY, v.d2, SYSDATETIME()), v.st
FROM @Vouchers v
WHERE NOT EXISTS (SELECT 1 FROM dbo.KHUYEN_MAI km WHERE km.ma_code_km = v.code);

DECLARE @WalletSeed TABLE (khMa VARCHAR(15), kmCode VARCHAR(20), nguon VARCHAR(20), dNhan INT, dHet INT, st VARCHAR(20));
INSERT INTO @WalletSeed VALUES
('KH0004', 'KIMCUONG', 'TIER_REWARD',   -10, 60, 'UNUSED'),
('KH0004', 'FREESHIP', 'COLLECT',        -8, 30, 'UNUSED'),
('KH0004', 'DOI40K',   'REDEEM_POINTS', -12, 45, 'USED'),
('KH0005', 'VANG30K',  'TIER_REWARD',    -9, 60, 'UNUSED'),
('KH0005', 'WEB15K',   'COLLECT',        -7, 45, 'UNUSED'),
('KH0006', 'BAC15K',   'TIER_REWARD',    -6, 60, 'UNUSED'),
('KH0006', 'CHAO20K',  'REDEEM_POINTS',  -5, 45, 'UNUSED'),
('KH0007', 'BAC15K',   'TIER_REWARD',    -5, 60, 'UNUSED'),
('KH0007', 'POLY10',   'COLLECT',       -10, 60, 'USED'),
('KH0008', 'KIMCUONG', 'TIER_REWARD',    -4, 60, 'UNUSED'),
('KH0008', 'WEB15K',   'COLLECT',        -3, 45, 'UNUSED'),
('KH0010', 'VANG30K',  'TIER_REWARD',    -7, 60, 'UNUSED'),
('KH0012', 'VANG30K',  'TIER_REWARD',    -6, 60, 'UNUSED'),
('KH0013', 'BAC15K',   'TIER_REWARD',    -2, 60, 'UNUSED'),
('KH0015', 'DOI40K',   'REDEEM_POINTS',  -3, 45, 'UNUSED');

INSERT INTO dbo.VI_VOUCHER_KHACH_HANG (id_khach_hang, id_khuyen_mai, nguon_nhan, ngay_nhan, ngay_het_han, trang_thai)
SELECT kh.id_khach_hang, km.id_khuyen_mai, w.nguon,
       DATEADD(DAY, w.dNhan, SYSDATETIME()), DATEADD(DAY, w.dHet, SYSDATETIME()), w.st
FROM @WalletSeed w
JOIN dbo.KHACH_HANG kh ON kh.ma_khach_hang = w.khMa
JOIN dbo.KHUYEN_MAI km ON km.ma_code_km = w.kmCode
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.VI_VOUCHER_KHACH_HANG vv
    WHERE vv.id_khach_hang = kh.id_khach_hang AND vv.id_khuyen_mai = km.id_khuyen_mai AND vv.nguon_nhan = w.nguon
);
GO

-- =============================================================================
-- 9. PHIEN_CA_LAM_VIEC (+12 phiên ca CLOSED để giữ nguyên duy nhất 1 ca OPEN hiện có)
-- =============================================================================
DECLARE @CaNV2 INT = COALESCE((SELECT TOP 1 id_nhan_vien FROM dbo.NHAN_VIEN WHERE vai_tro = 'STAFF' AND dang_hoat_dong = 1 ORDER BY id_nhan_vien), 1);
DECLARE @CaNV6 INT = COALESCE((SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0006'), @CaNV2);
DECLARE @CaNV7 INT = COALESCE((SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0007'), @CaNV2);
DECLARE @CaNV8 INT = COALESCE((SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0008'), @CaNV2);

DECLARE @Shifts TABLE (ma VARCHAR(20), nv INT, dayOff INT, tm BIGINT, tqr BIGINT, note NVARCHAR(255));
INSERT INTO @Shifts VALUES
('CA_SEED_01', @CaNV2, -13,  980000,  520000, N'Khớp quỹ cuối ca ngày -13'),
('CA_SEED_02', @CaNV6, -12, 1120000,  640000, N'Khớp quỹ cuối ca ngày -12'),
('CA_SEED_03', @CaNV7, -11,  890000,  450000, N'Khớp quỹ cuối ca ngày -11'),
('CA_SEED_04', @CaNV8, -10, 1340000,  710000, N'Khớp quỹ cuối ca ngày -10'),
('CA_SEED_05', @CaNV2,  -9, 1050000,  680000, N'Khớp quỹ cuối ca ngày -9'),
('CA_SEED_06', @CaNV6,  -8, 1210000,  790000, N'Khớp quỹ cuối ca ngày -8'),
('CA_SEED_07', @CaNV7,  -7, 1460000,  930000, N'Cuối tuần đông khách, khớp quỹ'),
('CA_SEED_08', @CaNV8,  -6, 1520000, 1020000, N'Khớp quỹ cuối ca ngày -6'),
('CA_SEED_09', @CaNV2,  -5,  940000,  610000, N'Khớp quỹ cuối ca ngày -5'),
('CA_SEED_10', @CaNV6,  -4, 1180000,  840000, N'Khớp quỹ cuối ca ngày -4'),
('CA_SEED_11', @CaNV7,  -3, 1310000,  890000, N'Khớp quỹ cuối ca ngày -3'),
('CA_SEED_12', @CaNV8,  -2, 1620000, 1150000, N'Khớp quỹ cuối ca ngày -2');

INSERT INTO dbo.PHIEN_CA_LAM_VIEC (ma_ca_lam, id_nhan_vien, thoi_gian_mo_ca, thoi_gian_ket_ca, tien_dau_ca, tong_tien_mat_ht, tong_tien_qr_ht, tien_mat_thuc_te, ghi_chu_chenh_lech, trang_thai)
SELECT sh.ma, sh.nv,
       DATEADD(HOUR, 7, CAST(DATEADD(DAY, sh.dayOff, CAST(SYSDATETIME() AS DATE)) AS DATETIME2)),
       DATEADD(HOUR, 15, CAST(DATEADD(DAY, sh.dayOff, CAST(SYSDATETIME() AS DATE)) AS DATETIME2)),
       1000000, sh.tm, sh.tqr, sh.tm, sh.note, 'CLOSED'
FROM @Shifts sh
WHERE NOT EXISTS (SELECT 1 FROM dbo.PHIEN_CA_LAM_VIEC x WHERE x.ma_ca_lam = sh.ma);
GO

-- =============================================================================
-- 10. DON_HANG (+30 đơn rải đều 14 ngày gần nhất) + 11. CHI_TIET_DON_HANG + 12. CHI_TIET_TOPPING
-- =============================================================================
DECLARE @OpenCa INT = COALESCE((SELECT TOP 1 id_ca_lam FROM dbo.PHIEN_CA_LAM_VIEC WHERE trang_thai = 'OPEN' ORDER BY id_ca_lam DESC),
                               (SELECT TOP 1 id_ca_lam FROM dbo.PHIEN_CA_LAM_VIEC ORDER BY id_ca_lam DESC));
DECLARE @NvAn INT    = COALESCE((SELECT TOP 1 id_nhan_vien FROM dbo.NHAN_VIEN WHERE vai_tro = 'ADMIN' ORDER BY id_nhan_vien), 1);
DECLARE @NvBinh INT  = COALESCE((SELECT TOP 1 id_nhan_vien FROM dbo.NHAN_VIEN WHERE vai_tro = 'STAFF' ORDER BY id_nhan_vien), @NvAn);
DECLARE @NvDuc INT   = COALESCE((SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0006'), @NvBinh);
DECLARE @NvLinh INT  = COALESCE((SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0007'), @NvBinh);
DECLARE @NvHoang INT = COALESCE((SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0008'), @NvBinh);
DECLARE @NvVy INT    = COALESCE((SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0009'), @NvBinh);

-- Helper table mapping product code + size -> id_kich_co_sp & gia_ban
DECLARE @SizeMap TABLE (spCode VARCHAR(15), sizeName NVARCHAR(20), kcId INT, gia BIGINT);
INSERT INTO @SizeMap
SELECT sp.ma_san_pham, kc.ten_kich_co, kc.id_kich_co_sp, kc.gia_ban
FROM dbo.KICH_CO_SAN_PHAM kc
JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham;

DECLARE @KcCpSuaM INT    = COALESCE((SELECT TOP 1 kc.id_kich_co_sp FROM dbo.KICH_CO_SAN_PHAM kc JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham WHERE sp.id_san_pham = 1 AND kc.ten_kich_co = N'Size M'), (SELECT TOP 1 id_kich_co_sp FROM dbo.KICH_CO_SAN_PHAM));
DECLARE @KcBacXiuM INT   = COALESCE((SELECT TOP 1 kc.id_kich_co_sp FROM dbo.KICH_CO_SAN_PHAM kc JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham WHERE sp.id_san_pham = 2 AND kc.ten_kich_co = N'Size M'), @KcCpSuaM);
DECLARE @KcTraDaoL INT   = COALESCE((SELECT TOP 1 kc.id_kich_co_sp FROM dbo.KICH_CO_SAN_PHAM kc JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham WHERE sp.id_san_pham = 3 AND kc.ten_kich_co = N'Size L'), @KcCpSuaM);
DECLARE @KcOolongM INT   = COALESCE((SELECT TOP 1 kc.id_kich_co_sp FROM dbo.KICH_CO_SAN_PHAM kc JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham WHERE sp.id_san_pham = 4 AND kc.ten_kich_co = N'Size M'), @KcCpSuaM);
DECLARE @KcMatchaM INT   = COALESCE((SELECT TOP 1 kc.id_kich_co_sp FROM dbo.KICH_CO_SAN_PHAM kc JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham WHERE sp.id_san_pham = 5 AND kc.ten_kich_co = N'Size M'), @KcCpSuaM);
DECLARE @KcCrois INT     = COALESCE((SELECT TOP 1 kc.id_kich_co_sp FROM dbo.KICH_CO_SAN_PHAM kc JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham WHERE sp.id_san_pham = 6), @KcCpSuaM);

DECLARE @KcCpDenM INT    = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0008' AND sizeName = N'Size M'), @KcCpSuaM);
DECLARE @KcCpMuoiM INT   = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0009' AND sizeName = N'Size M'), @KcCpSuaM);
DECLARE @KcLatteM INT    = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0011' AND sizeName = N'Size M'), @KcCpSuaM);
DECLARE @KcCaramelM INT  = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0013' AND sizeName = N'Size M'), @KcCpSuaM);
DECLARE @KcTraVaiL INT   = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0015' AND sizeName = N'Size L'), @KcTraDaoL);
DECLARE @KcHongTraM INT  = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0017' AND sizeName = N'Size M'), @KcOolongM);
DECLARE @KcColdBrewM INT = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0018' AND sizeName = N'Size M'), @KcCpSuaM);
DECLARE @KcMatchaCheeseM INT = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0021' AND sizeName = N'Size M'), @KcMatchaM);
DECLARE @KcTiramisu INT  = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0024' AND sizeName = N'Tiêu chuẩn'), @KcCrois);
DECLARE @KcCombo INT     = COALESCE((SELECT kcId FROM @SizeMap WHERE spCode = 'SP0025' AND sizeName = N'Tiêu chuẩn'), @KcCpSuaM);

DECLARE @TpTranChau INT  = COALESCE((SELECT TOP 1 id_topping FROM dbo.TOPPING WHERE ma_topping IN ('TP01','TP0001') ORDER BY id_topping), 1);
DECLARE @TpKemPhoMai INT = COALESCE((SELECT TOP 1 id_topping FROM dbo.TOPPING WHERE ma_topping IN ('TP02','TP0002') ORDER BY id_topping), @TpTranChau);
DECLARE @TpThachDao INT  = COALESCE((SELECT TOP 1 id_topping FROM dbo.TOPPING WHERE ma_topping IN ('TP03','TP0003') ORDER BY id_topping), @TpTranChau);
DECLARE @TpEspresso INT  = COALESCE((SELECT TOP 1 id_topping FROM dbo.TOPPING WHERE ma_topping IN ('TP04','TP0004') ORDER BY id_topping), @TpTranChau);
DECLARE @TpDuongDen INT  = COALESCE((SELECT TOP 1 id_topping FROM dbo.TOPPING WHERE ma_topping = 'TP05'), @TpTranChau);

DECLARE @KmPoly10 INT    = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'POLY10');
DECLARE @KmWeb15K INT    = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'WEB15K');
DECLARE @KmPos10K INT    = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'POS10K');
DECLARE @KmVang30K INT   = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'VANG30K');

-- Bảng định nghĩa 30 đơn hàng thực tế
DECLARE @OrderBatch TABLE (
    idx INT IDENTITY(1,1),
    maDon VARCHAR(25), khMa VARCHAR(15), nvId INT, caId INT, kmId INT,
    kenh VARCHAR(15), phucVu VARCHAR(20), ban NVARCHAR(30), maNhan VARCHAR(12),
    dayOff INT, hourOff INT,
    giamKm BIGINT, diemSD INT, giamDiem BIGINT,
    pttt VARCHAR(20), ttTT VARCHAR(20), ttDon VARCHAR(25),
    lyDoHuy NVARCHAR(300), hoanTien NVARCHAR(300), sao INT, danhGia NVARCHAR(500),
    kc1 INT, sl1 INT, tp1 INT,
    kc2 INT, sl2 INT, tp2 INT
);

INSERT INTO @OrderBatch (maDon, khMa, nvId, caId, kmId, kenh, phucVu, ban, maNhan, dayOff, hourOff, giamKm, diemSD, giamDiem, pttt, ttTT, ttDon, lyDoHuy, hoanTien, sao, danhGia, kc1, sl1, tp1, kc2, sl2, tp2)
VALUES
('DH2026-SEED-001', 'KH0004', @NvBinh,  @OpenCa, @KmPoly10, 'POS', 'DINE_IN',           N'Bàn 02',  'PC-101', -13,  9, 13000, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Cà phê muối béo mịn rất ngon',          @KcCpMuoiM, 2, @TpKemPhoMai, @KcTiramisu, 1, NULL),
('DH2026-SEED-002', 'KH0005', NULL,     NULL,    @KmWeb15K, 'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-102', -13, 14, 15000, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Đặt trước lấy rất nhanh không phải chờ', @KcTraVaiL, 2, @TpThachDao,  @KcCpSuaM,  1, NULL),
('DH2026-SEED-003', 'KH0006', @NvDuc,   @OpenCa, NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #04', 'PC-103', -12, 10,     0, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Trà đào thơm, ít ngọt vừa ý',            @KcTraDaoL, 2, @TpThachDao,  @KcCrois,   1, NULL),
('DH2026-SEED-004', 'KH0007', NULL,     NULL,    NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-104', -12, 16,     0, 10,10000, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Matcha kem cheese xuất sắc',             @KcMatchaCheeseM, 2, NULL,    @KcOolongM, 1, @TpDuongDen),
('DH2026-SEED-005', 'KH0008', @NvLinh,  @OpenCa, @KmPos10K, 'POS', 'DINE_IN',           N'Bàn 08',  'PC-105', -11,  8, 10000, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Combo sáng tiện lợi và nóng giòn',       @KcCombo,   2, NULL,         @KcCpDenM,  1, NULL),
('DH2026-SEED-006', 'KH0009', @NvHoang, @OpenCa, NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #09', 'PC-106', -11, 15,     0, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Bạc xỉu béo dịu dễ uống',                @KcBacXiuM, 3, @TpTranChau,  NULL,       0, NULL),
('DH2026-SEED-007', 'KH0010', NULL,     NULL,    @KmVang30K,'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-107', -10, 11, 30000, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Quán đóng gói cẩn thận, ly không đổ',    @KcCaramelM,2, @TpEspresso,  @KcLatteM,  1, NULL),
('DH2026-SEED-008', 'KH0011', @NvVy,    @OpenCa, NULL,      'POS', 'DINE_IN',           N'Bàn 11',  'PC-108', -10, 18,     0, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Không gian sạch sẽ, nhạc nhẹ',           @KcHongTraM,2, @TpDuongDen,  @KcTiramisu,1, NULL),
('DH2026-SEED-009', 'KH0012', @NvBinh,  @OpenCa, @KmPoly10, 'POS', 'DINE_IN',           N'Bàn 01',  'PC-109',  -9,  9, 14000, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Cà phê sữa đá đậm vị truyền thống',      @KcCpSuaM,  3, @TpEspresso,  @KcCrois,   1, NULL),
('DH2026-SEED-010', 'KH0013', NULL,     NULL,    @KmWeb15K, 'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-110',  -9, 15, 15000, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Thanh toán QR tự động duyệt ngay',       @KcColdBrewM,2,NULL,         @KcTraVaiL, 1, @TpThachDao),
('DH2026-SEED-011', 'KH0004', @NvDuc,   @OpenCa, NULL,      'POS', 'DINE_IN',           N'Bàn 06',  'PC-111',  -8, 10,     0, 20,20000, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Dùng điểm trừ tiền trực tiếp rất tiện',  @KcCpMuoiM, 3, @TpKemPhoMai, @KcCombo,   1, NULL),
('DH2026-SEED-012', 'KH0015', @NvLinh,  @OpenCa, NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #02', 'PC-112',  -8, 17,     0, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Trà sữa Oolong thơm vị trà rang',        @KcOolongM, 2, @TpTranChau,  @KcCrois,   1, NULL),
('DH2026-SEED-013', 'KH0005', NULL,     NULL,    @KmWeb15K, 'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-113',  -7,  9, 15000, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Cuối tuần ghé lấy nhanh gọn',            @KcCpSuaM,  2, NULL,         @KcTraDaoL, 2, @TpThachDao),
('DH2026-SEED-014', 'KH0006', @NvHoang, @OpenCa, NULL,      'POS', 'DINE_IN',           N'Bàn 03',  'PC-114',  -7, 15,     0, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Latte art đẹp, sữa mịn',                 @KcLatteM,  2, NULL,         @KcTiramisu,2, NULL),
('DH2026-SEED-015', 'KH0001', @NvBinh,  @OpenCa, @KmPos10K, 'POS', 'DINE_IN',           N'Bàn 04',  'PC-115',  -6,  8, 10000, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Cà phê sáng chuẩn vị PolyCoffee',        @KcCpSuaM,  4, @TpTranChau,  NULL,       0, NULL),
('DH2026-SEED-016', 'KH0008', NULL,     NULL,    NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-116',  -6, 14,     0, 15,15000, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Đúng giờ hẹn lấy, nước còn lạnh',       @KcMatchaCheeseM, 2, NULL,    @KcCpMuoiM, 2, NULL),
('DH2026-SEED-017', 'KH0010', @NvVy,    @OpenCa, NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #12', 'PC-117',  -5, 10,     0, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 4, N'Caramel Macchiato ngọt vừa phải',        @KcCaramelM,2, @TpKemPhoMai, @KcBacXiuM, 1, NULL),
('DH2026-SEED-018', 'KH0012', NULL,     NULL,    @KmVang30K,'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-118',  -5, 19, 30000, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Rất hài lòng với dịch vụ Click&Collect', @KcTraVaiL, 3, @TpThachDao,  @KcCrois,   1, NULL),
('DH2026-SEED-019', 'KH0007', @NvDuc,   @OpenCa, NULL,      'POS', 'DINE_IN',           N'Bàn 07',  'PC-119',  -4,  9,     0, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Cold Brew cam vàng cực kỳ sảng khoái',   @KcColdBrewM,2,NULL,         @KcCombo,   1, NULL),
('DH2026-SEED-020', 'KH0013', NULL,     NULL,    @KmWeb15K, 'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-120',  -4, 16, 15000, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Pha chế nhanh, nhân viên thân thiện',    @KcHongTraM,2, @TpDuongDen,  @KcCpSuaM,  1, NULL),
('DH2026-SEED-021', 'KH0004', @NvLinh,  @OpenCa, NULL,      'POS', 'DINE_IN',           N'Bàn 10',  'PC-121',  -3, 11,     0, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Cà phê muối uống ghiền luôn',            @KcCpMuoiM, 3, @TpKemPhoMai, @KcTiramisu,1, NULL),
('DH2026-SEED-022', 'KH0015', @NvHoang, @OpenCa, @KmPos10K, 'POS', 'TAKE_AWAY',         N'Thẻ #05', 'PC-122',  -2, 10, 10000, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Trà đào miếng giòn ngọt',                @KcTraDaoL, 3, @TpThachDao,  NULL,       0, NULL),
('DH2026-SEED-023', 'KH0005', NULL,     NULL,    NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-123',  -1,  9,     0, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Đặt sáng đi làm tiện lợi',               @KcCpSuaM,  3, NULL,         @KcCombo,   2, NULL),
('DH2026-SEED-024', 'KH0016', @NvBinh,  @OpenCa, NULL,      'POS', 'DINE_IN',           N'Bàn 09',  'PC-124',   0,  8,     0, 0,     0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Bàn sạch, phục vụ nhiệt tình',           @KcBacXiuM, 2, @TpTranChau,  @KcCpMuoiM, 1, NULL),
('DH2026-SEED-025', 'KH0006', NULL,     NULL,    NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-125',   0, 10,     0, 0,     0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, NULL, NULL,                                     @KcMatchaCheeseM, 1, NULL,    @KcOolongM, 2, @TpDuongDen),
-- Các đơn đang xử lý & chờ duyệt hôm nay để test POS / Online / Admin
('DH2026-SEED-026', 'KH0007', NULL,     NULL,    @KmWeb15K, 'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-126',   0, 12, 15000, 0,     0, 'QR_TRANSFER', 'PAID', 'PENDING_CONFIRM', NULL, NULL, NULL, NULL,                               @KcTraVaiL, 2, @TpThachDao,  @KcCrois,   1, NULL),
('DH2026-SEED-027', 'KH0008', NULL,     NULL,    NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-127',   0, 13,     0, 0,     0, 'QR_TRANSFER', 'PAID', 'PENDING_CONFIRM', NULL, NULL, NULL, NULL,                               @KcCpSuaM,  2, @TpEspresso,  NULL,       0, NULL),
('DH2026-SEED-028', 'KH0017', @NvBinh,  @OpenCa, NULL,      'POS', 'DINE_IN',           N'Bàn 12',  'PC-128',   0, 13,     0, 0,     0, 'CASH',        'UNPAID','PREPARING',      NULL, NULL, NULL, NULL,                               @KcCaramelM,2, NULL,         @KcTiramisu,1, NULL),
('DH2026-SEED-029', 'KH0010', @NvBinh,  @OpenCa, NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-129',   0, 13,     0, 0,     0, 'QR_TRANSFER', 'PAID', 'READY',           NULL, NULL, NULL, NULL,                               @KcLatteM,  2, NULL,         @KcCrois,   1, NULL),
-- 2 đơn đã hủy (1 đơn đã hoàn tiền REFUNDED, 1 đơn PAID chờ Admin xác nhận hoàn tiền)
('DH2026-SEED-030', 'KH0011', NULL,     NULL,    NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-130',  -2, 17,     0, 0,     0, 'QR_TRANSFER', 'REFUNDED', 'CANCELLED', N'Khách báo bận đột xuất trước khi pha chế', N'REFUNDED: Đã hoàn tiền QR cho khách', NULL, NULL, @KcOolongM, 2, @TpTranChau, NULL, 0, NULL),
('DH2026-SEED-031', 'KH0013', NULL,     NULL,    NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-131',  -1, 16,     0, 0,     0, 'QR_TRANSFER', 'PAID',     'CANCELLED', N'Hết topping hạt sen theo yêu cầu',          N'REFUND_PENDING: Chờ hoàn tiền sau hủy đơn', NULL, NULL, @KcTraDaoL, 2, NULL, NULL, 0, NULL);

DECLARE @i INT = 1;
DECLARE @maxIdx INT = (SELECT MAX(idx) FROM @OrderBatch);

WHILE @i <= @maxIdx
BEGIN
    DECLARE @maDon VARCHAR(25), @khMa VARCHAR(15), @nvId INT, @caId INT, @kmId INT;
    DECLARE @kenh VARCHAR(15), @phucVu VARCHAR(20), @ban NVARCHAR(30), @maNhan VARCHAR(12);
    DECLARE @dayOff INT, @hourOff INT, @giamKm BIGINT, @diemSD INT, @giamDiem BIGINT;
    DECLARE @pttt VARCHAR(20), @ttTT VARCHAR(20), @ttDon VARCHAR(25);
    DECLARE @lyDoHuy NVARCHAR(300), @hoanTien NVARCHAR(300), @sao INT, @danhGia NVARCHAR(500);
    DECLARE @kc1 INT, @sl1 INT, @tp1 INT, @kc2 INT, @sl2 INT, @tp2 INT;

    SELECT @maDon = maDon, @khMa = khMa, @nvId = nvId, @caId = caId, @kmId = kmId,
           @kenh = kenh, @phucVu = phucVu, @ban = ban, @maNhan = maNhan,
           @dayOff = dayOff, @hourOff = hourOff, @giamKm = giamKm, @diemSD = diemSD, @giamDiem = giamDiem,
           @pttt = pttt, @ttTT = ttTT, @ttDon = ttDon, @lyDoHuy = lyDoHuy, @hoanTien = hoanTien,
           @sao = sao, @danhGia = danhGia,
           @kc1 = kc1, @sl1 = sl1, @tp1 = tp1, @kc2 = kc2, @sl2 = sl2, @tp2 = tp2
    FROM @OrderBatch WHERE idx = @i;

    IF NOT EXISTS (SELECT 1 FROM dbo.DON_HANG WHERE ma_don_hang = @maDon)
    BEGIN
        DECLARE @khId INT = (SELECT TOP 1 id_khach_hang FROM dbo.KHACH_HANG WHERE ma_khach_hang = @khMa OR (@khMa = 'KH0001' AND ma_khach_hang = 'KH001'));
        DECLARE @gia1 BIGINT = COALESCE((SELECT gia_ban FROM dbo.KICH_CO_SAN_PHAM WHERE id_kich_co_sp = @kc1), 35000);
        DECLARE @tpGia1 BIGINT = CASE WHEN @tp1 IS NOT NULL THEN COALESCE((SELECT gia_topping FROM dbo.TOPPING WHERE id_topping = @tp1), 0) ELSE 0 END;
        DECLARE @gia2 BIGINT = CASE WHEN @kc2 IS NOT NULL AND @sl2 > 0 THEN COALESCE((SELECT gia_ban FROM dbo.KICH_CO_SAN_PHAM WHERE id_kich_co_sp = @kc2), 35000) ELSE 0 END;
        DECLARE @tpGia2 BIGINT = CASE WHEN @tp2 IS NOT NULL AND @sl2 > 0 THEN COALESCE((SELECT gia_topping FROM dbo.TOPPING WHERE id_topping = @tp2), 0) ELSE 0 END;

        DECLARE @tongMon BIGINT = (@sl1 * (@gia1 + @tpGia1)) + (@sl2 * (@gia2 + @tpGia2));
        DECLARE @effGiamKm BIGINT = CASE WHEN @giamKm > @tongMon THEN @tongMon ELSE @giamKm END;
        DECLARE @afterKm BIGINT = @tongMon - @effGiamKm;
        DECLARE @effGiamDiem BIGINT = CASE WHEN @giamDiem > @afterKm THEN @afterKm ELSE @giamDiem END;
        DECLARE @tongPay BIGINT = @afterKm - @effGiamDiem;
        DECLARE @diemCong INT = CASE WHEN @ttDon = 'COMPLETED' THEN CAST(@tongPay / 10000 AS INT) ELSE 0 END;
        DECLARE @ngayTao DATETIME2 = DATEADD(HOUR, @hourOff, CAST(DATEADD(DAY, @dayOff, CAST(SYSDATETIME() AS DATE)) AS DATETIME2));
        DECLARE @gioHen DATETIME2 = CASE WHEN @kenh = 'WEB' THEN DATEADD(MINUTE, 25, @ngayTao) ELSE NULL END;
        DECLARE @tienKhach BIGINT = CASE WHEN @pttt = 'CASH' AND @ttTT = 'PAID' THEN ((@tongPay + 49999) / 50000) * 50000 ELSE NULL END;
        DECLARE @tienThoi BIGINT = CASE WHEN @tienKhach IS NOT NULL THEN @tienKhach - @tongPay ELSE NULL END;

        INSERT INTO dbo.DON_HANG (
            ma_don_hang, id_khach_hang, id_nhan_vien, id_ca_lam, id_khuyen_mai,
            kenh_ban, hinh_thuc_phuc_vu, so_ban_the_rung, gio_hen_lay, ma_nhan_do,
            tong_tien_mon, tien_giam_voucher, diem_su_dung, tien_giam_diem, tong_thanh_toan, diem_cong_them,
            phuong_thuc_tt, tien_khach_dua, tien_thoi_lai, trang_thai_tt, trang_thai_don,
            ly_do_huy, ghi_chu_hoan_tien, so_sao_danh_gia, noi_dung_danh_gia, ngay_tao
        )
        VALUES (
            @maDon, @khId, @nvId, @caId, @kmId,
            @kenh, @phucVu, @ban, @gioHen, @maNhan,
            @tongMon, @effGiamKm, @diemSD, @effGiamDiem, @tongPay, @diemCong,
            @pttt, @tienKhach, @tienThoi, @ttTT, @ttDon,
            @lyDoHuy, @hoanTien, @sao, @danhGia, @ngayTao
        );

        DECLARE @newBillId BIGINT = SCOPE_IDENTITY();

        INSERT INTO dbo.CHI_TIET_DON_HANG (id_don_hang, id_kich_co_sp, so_luong, don_gia_chot, tong_tien_topping, muc_duong, muc_da, ghi_chu_pha_che)
        VALUES (@newBillId, @kc1, @sl1, @gia1, @tpGia1, N'70%', N'100%', N'Pha chuẩn vị');

        DECLARE @ct1 BIGINT = SCOPE_IDENTITY();
        IF @tp1 IS NOT NULL AND @tpGia1 > 0
        BEGIN
            INSERT INTO dbo.CHI_TIET_TOPPING (id_ct_don_hang, id_topping, so_luong, don_gia_chot)
            VALUES (@ct1, @tp1, 1, @tpGia1);
        END

        IF @kc2 IS NOT NULL AND @sl2 > 0
        BEGIN
            INSERT INTO dbo.CHI_TIET_DON_HANG (id_don_hang, id_kich_co_sp, so_luong, don_gia_chot, tong_tien_topping, muc_duong, muc_da, ghi_chu_pha_che)
            VALUES (@newBillId, @kc2, @sl2, @gia2, @tpGia2, N'100%', N'70%', NULL);

            DECLARE @ct2 BIGINT = SCOPE_IDENTITY();
            IF @tp2 IS NOT NULL AND @tpGia2 > 0
            BEGIN
                INSERT INTO dbo.CHI_TIET_TOPPING (id_ct_don_hang, id_topping, so_luong, don_gia_chot)
                VALUES (@ct2, @tp2, 1, @tpGia2);
            END
        END
    END

    SET @i = @i + 1;
END
GO

-- =============================================================================
-- 13. NHAT_KY_HE_THONG (+12 bản ghi kiểm toán mới trong 7 ngày gần nhất)
-- =============================================================================
DECLARE @AdminId INT = COALESCE((SELECT TOP 1 id_nhan_vien FROM dbo.NHAN_VIEN WHERE vai_tro = 'ADMIN' ORDER BY id_nhan_vien), 1);
DECLARE @StaffId INT = COALESCE((SELECT TOP 1 id_nhan_vien FROM dbo.NHAN_VIEN WHERE vai_tro = 'STAFF' ORDER BY id_nhan_vien), @AdminId);

DECLARE @Logs TABLE (nv INT, act VARCHAR(40), tbl VARCHAR(50), ma VARCHAR(50), cu NVARCHAR(MAX), moi NVARCHAR(MAX), ip VARCHAR(45), d INT);
INSERT INTO @Logs VALUES
(@AdminId, 'CREATE_PRODUCT',     'SAN_PHAM',          'SP0009', NULL, N'{"ten_san_pham":"Cà phê muối Huế","trang_thai":"AVAILABLE"}', '127.0.0.1', -7),
(@AdminId, 'CREATE_PRODUCT',     'SAN_PHAM',          'SP0021', NULL, N'{"ten_san_pham":"Matcha Kem Phô Mai","trang_thai":"AVAILABLE"}', '127.0.0.1', -6),
(@AdminId, 'CREATE_VOUCHER',     'KHUYEN_MAI',        'WEB15K', NULL, N'{"gia_tri_giam":15000,"trang_thai":"ACTIVE"}', '127.0.0.1', -5),
(@StaffId, 'STOCK_TOGGLE',       'SAN_PHAM',          'SP0023', N'{"trang_thai":"AVAILABLE"}', N'{"trang_thai":"OUT_OF_STOCK"}', '192.168.1.20', -4),
(@StaffId, 'CONFIRM_WEB_ORDER',  'DON_HANG',          'DH2026-SEED-020', N'{"trang_thai_don":"PENDING_CONFIRM"}', N'{"trang_thai_don":"PREPARING"}', '192.168.1.20', -4),
(@AdminId, 'ADMIN_CANCEL_BILL',  'DON_HANG',          'DH2026-SEED-030', N'{"trang_thai_don":"PENDING_CONFIRM","trang_thai_tt":"PAID"}', N'{"trang_thai_don":"CANCELLED"}', '127.0.0.1', -2),
(@AdminId, 'CONFIRM_REFUND',     'DON_HANG',          'DH2026-SEED-030', N'{"trang_thai_tt":"PAID"}', N'{"trang_thai_tt":"REFUNDED"}', '127.0.0.1', -2),
(@AdminId, 'UPDATE_STAFF_STATUS','NHAN_VIEN',         'NV0014', N'{"dang_hoat_dong":true}', N'{"dang_hoat_dong":false}', '127.0.0.1', -1),
(@AdminId, 'ADMIN_CANCEL_BILL',  'DON_HANG',          'DH2026-SEED-031', N'{"trang_thai_don":"PENDING_CONFIRM","trang_thai_tt":"PAID"}', N'{"trang_thai_don":"CANCELLED"}', '127.0.0.1', -1),
(@StaffId, 'COMPLETE_POS_BILL',  'DON_HANG',          'DH2026-SEED-024', N'{"trang_thai_don":"PREPARING"}', N'{"trang_thai_don":"COMPLETED"}', '192.168.1.20', 0);

INSERT INTO dbo.NHAT_KY_HE_THONG (id_nhan_vien, loai_hanh_dong, bang_tac_dong, ma_ban_ghi, du_lieu_cu, du_lieu_moi, dia_chi_ip, thoi_gian)
SELECT l.nv, l.act, l.tbl, l.ma, l.cu, l.moi, l.ip, DATEADD(DAY, l.d, SYSDATETIME())
FROM @Logs l
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.NHAT_KY_HE_THONG nk
    WHERE nk.loai_hanh_dong = l.act AND nk.ma_ban_ghi = l.ma AND nk.bang_tac_dong = l.tbl
);
GO
