-- =============================================================================
-- POLYCOFFEE_DEMO - CO SO DU LIEU DEMO 1 TUAN CHUAN TOAN HOC (JAV102)
-- Khong anh huong toi polycoffee / polycoffee3
-- =============================================================================
USE master;
GO

IF DB_ID(N'polycoffee_demo') IS NOT NULL
BEGIN
    ALTER DATABASE polycoffee_demo SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE polycoffee_demo;
END
GO

CREATE DATABASE polycoffee_demo;
GO

USE polycoffee_demo;
GO

IF OBJECT_ID(N'dbo.sp_revenue_by_day', N'P') IS NOT NULL DROP PROCEDURE dbo.sp_revenue_by_day;
IF OBJECT_ID(N'dbo.sp_top_5_best_selling_drinks', N'P') IS NOT NULL DROP PROCEDURE dbo.sp_top_5_best_selling_drinks;
GO

DROP TABLE IF EXISTS dbo.NHAT_KY_HE_THONG;
DROP TABLE IF EXISTS dbo.CHI_TIET_TOPPING;
DROP TABLE IF EXISTS dbo.CHI_TIET_DON_HANG;
DROP TABLE IF EXISTS dbo.DON_HANG;
DROP TABLE IF EXISTS dbo.VI_VOUCHER_KHACH_HANG;
DROP TABLE IF EXISTS dbo.KHUYEN_MAI;
DROP TABLE IF EXISTS dbo.KHACH_HANG;
DROP TABLE IF EXISTS dbo.PHIEN_CA_LAM_VIEC;
DROP TABLE IF EXISTS dbo.NHAN_VIEN;
DROP TABLE IF EXISTS dbo.TOPPING;
DROP TABLE IF EXISTS dbo.KICH_CO_SAN_PHAM;
DROP TABLE IF EXISTS dbo.SAN_PHAM;
DROP TABLE IF EXISTS dbo.DANH_MUC;
GO

-- =============================================================================
-- 1. BẢNG DANH_MUC (7 cột)
-- =============================================================================
CREATE TABLE dbo.DANH_MUC (
    id_danh_muc      INT IDENTITY(1,1) NOT NULL,
    ma_danh_muc      VARCHAR(15)       NOT NULL,
    ten_danh_muc     NVARCHAR(100)     NOT NULL,
    hinh_anh         VARCHAR(255)      NOT NULL CONSTRAINT DF_DM_HinhAnh DEFAULT ('/assets/img/no-image.svg'),
    mo_ta            NVARCHAR(300)     NULL,
    thu_tu_hien_thi  INT               NOT NULL CONSTRAINT DF_DM_ThuTu DEFAULT (0),
    trang_thai       VARCHAR(20)       NOT NULL CONSTRAINT DF_DM_TrangThai DEFAULT ('ACTIVE'),
    CONSTRAINT PK_DANH_MUC PRIMARY KEY (id_danh_muc),
    CONSTRAINT UK_DANH_MUC_Ma UNIQUE (ma_danh_muc),
    CONSTRAINT UK_DANH_MUC_Ten UNIQUE (ten_danh_muc),
    CONSTRAINT CK_DANH_MUC_ThuTu CHECK (thu_tu_hien_thi >= 0),
    CONSTRAINT CK_DANH_MUC_TrangThai CHECK (trang_thai IN ('ACTIVE', 'INACTIVE'))
);
GO

-- =============================================================================
-- 2. BẢNG SAN_PHAM (13 cột)
-- =============================================================================
CREATE TABLE dbo.SAN_PHAM (
    id_san_pham       INT IDENTITY(1,1) NOT NULL,
    ma_san_pham       VARCHAR(15)       NOT NULL,
    id_danh_muc       INT               NOT NULL,
    ten_san_pham      NVARCHAR(150)     NOT NULL,
    hinh_anh          VARCHAR(255)      NOT NULL,
    mo_ta             NVARCHAR(500)     NULL,
    cho_phep_duong_da BIT               NOT NULL CONSTRAINT DF_SP_DuongDa DEFAULT (1),
    cho_phep_topping  BIT               NOT NULL CONSTRAINT DF_SP_Topping DEFAULT (1),
    la_mon_ban_chay   BIT               NOT NULL CONSTRAINT DF_SP_BanChay DEFAULT (0),
    la_mon_moi        BIT               NOT NULL CONSTRAINT DF_SP_MonMoi DEFAULT (0),
    thu_tu_hien_thi   INT               NOT NULL CONSTRAINT DF_SP_ThuTu DEFAULT (0),
    trang_thai        VARCHAR(20)       NOT NULL CONSTRAINT DF_SP_TrangThai DEFAULT ('AVAILABLE'),
    ngay_tao          DATETIME2         NOT NULL CONSTRAINT DF_SP_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_SAN_PHAM PRIMARY KEY (id_san_pham),
    CONSTRAINT UK_SAN_PHAM_Ma UNIQUE (ma_san_pham),
    CONSTRAINT UK_SAN_PHAM_Ten UNIQUE (ten_san_pham),
    CONSTRAINT FK_SAN_PHAM_DANH_MUC FOREIGN KEY (id_danh_muc) REFERENCES dbo.DANH_MUC(id_danh_muc),
    CONSTRAINT CK_SAN_PHAM_ThuTu CHECK (thu_tu_hien_thi >= 0),
    CONSTRAINT CK_SAN_PHAM_TrangThai CHECK (trang_thai IN ('AVAILABLE', 'OUT_OF_STOCK', 'DISCONTINUED'))
);
GO

-- =============================================================================
-- 3. BẢNG KICH_CO_SAN_PHAM (5 cột)
-- =============================================================================
CREATE TABLE dbo.KICH_CO_SAN_PHAM (
    id_kich_co_sp INT IDENTITY(1,1) NOT NULL,
    id_san_pham   INT               NOT NULL,
    ten_kich_co   NVARCHAR(20)      NOT NULL,
    gia_ban       BIGINT            NOT NULL,
    trang_thai    VARCHAR(20)       NOT NULL CONSTRAINT DF_KC_TrangThai DEFAULT ('AVAILABLE'),
    CONSTRAINT PK_KICH_CO_SAN_PHAM PRIMARY KEY (id_kich_co_sp),
    CONSTRAINT FK_KICH_CO_SAN_PHAM_SP FOREIGN KEY (id_san_pham) REFERENCES dbo.SAN_PHAM(id_san_pham),
    CONSTRAINT UK_KICH_CO_SP_TenSize UNIQUE (id_san_pham, ten_kich_co),
    CONSTRAINT CK_KICH_CO_SP_GiaBan CHECK (gia_ban >= 0),
    CONSTRAINT CK_KICH_CO_SP_TrangThai CHECK (trang_thai IN ('AVAILABLE', 'OUT_OF_STOCK', 'INACTIVE'))
);
GO

-- =============================================================================
-- 4. BẢNG TOPPING (7 cột)
-- =============================================================================
CREATE TABLE dbo.TOPPING (
    id_topping      INT IDENTITY(1,1) NOT NULL,
    ma_topping      VARCHAR(15)       NOT NULL,
    ten_topping     NVARCHAR(100)     NOT NULL,
    gia_topping     BIGINT            NOT NULL,
    hinh_anh        VARCHAR(255)      NULL,
    thu_tu_hien_thi INT               NOT NULL CONSTRAINT DF_TP_ThuTu DEFAULT (0),
    trang_thai      VARCHAR(20)       NOT NULL CONSTRAINT DF_TP_TrangThai DEFAULT ('AVAILABLE'),
    CONSTRAINT PK_TOPPING PRIMARY KEY (id_topping),
    CONSTRAINT UK_TOPPING_Ma UNIQUE (ma_topping),
    CONSTRAINT UK_TOPPING_Ten UNIQUE (ten_topping),
    CONSTRAINT CK_TOPPING_Gia CHECK (gia_topping >= 0),
    CONSTRAINT CK_TOPPING_ThuTu CHECK (thu_tu_hien_thi >= 0),
    CONSTRAINT CK_TOPPING_TrangThai CHECK (trang_thai IN ('AVAILABLE', 'OUT_OF_STOCK', 'INACTIVE'))
);
GO

-- =============================================================================
-- 5. BẢNG NHAN_VIEN (14 cột)
-- =============================================================================
CREATE TABLE dbo.NHAN_VIEN (
    id_nhan_vien   INT IDENTITY(1,1) NOT NULL,
    ma_nhan_vien   VARCHAR(15)       NOT NULL,
    ten_dang_nhap  VARCHAR(50)       NOT NULL,
    email          VARCHAR(120)      NOT NULL,
    mat_khau_bam   VARCHAR(255)      NOT NULL,
    ho_ten         NVARCHAR(100)     NOT NULL,
    so_dien_thoai  VARCHAR(15)       NULL,
    dia_chi        NVARCHAR(255)     NULL,
    anh_dai_dien   VARCHAR(255)      NULL,
    vai_tro        VARCHAR(20)       NOT NULL,
    so_lan_sai_mk  INT               NOT NULL CONSTRAINT DF_NV_SaiMK DEFAULT (0),
    khoa_den_luc   DATETIME2         NULL,
    dang_hoat_dong BIT               NOT NULL CONSTRAINT DF_NV_HoatDong DEFAULT (1),
    ngay_tao       DATETIME2         NOT NULL CONSTRAINT DF_NV_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_NHAN_VIEN PRIMARY KEY (id_nhan_vien),
    CONSTRAINT UK_NHAN_VIEN_Ma UNIQUE (ma_nhan_vien),
    CONSTRAINT UK_NHAN_VIEN_TenDN UNIQUE (ten_dang_nhap),
    CONSTRAINT UK_NHAN_VIEN_Email UNIQUE (email),
    CONSTRAINT CK_NHAN_VIEN_VaiTro CHECK (vai_tro IN ('ADMIN', 'STAFF')),
    CONSTRAINT CK_NHAN_VIEN_SaiMK CHECK (so_lan_sai_mk >= 0)
);
GO

-- =============================================================================
-- 6. BẢNG PHIEN_CA_LAM_VIEC (11 cột)
-- =============================================================================
CREATE TABLE dbo.PHIEN_CA_LAM_VIEC (
    id_ca_lam          INT IDENTITY(1,1) NOT NULL,
    ma_ca_lam          VARCHAR(20)       NOT NULL,
    id_nhan_vien       INT               NOT NULL,
    thoi_gian_mo_ca    DATETIME2         NOT NULL CONSTRAINT DF_CLV_MoCa DEFAULT (SYSDATETIME()),
    thoi_gian_ket_ca   DATETIME2         NULL,
    tien_dau_ca        BIGINT            NOT NULL,
    tong_tien_mat_ht   BIGINT            NOT NULL CONSTRAINT DF_CLV_TienMatHT DEFAULT (0),
    tong_tien_qr_ht    BIGINT            NOT NULL CONSTRAINT DF_CLV_TienQrHT DEFAULT (0),
    tien_mat_thuc_te   BIGINT            NULL,
    ghi_chu_chenh_lech NVARCHAR(255)     NULL,
    trang_thai         VARCHAR(20)       NOT NULL CONSTRAINT DF_CLV_TrangThai DEFAULT ('OPEN'),
    CONSTRAINT PK_PHIEN_CA_LAM_VIEC PRIMARY KEY (id_ca_lam),
    CONSTRAINT UK_PHIEN_CA_LAM_VIEC_Ma UNIQUE (ma_ca_lam),
    CONSTRAINT FK_PHIEN_CA_LAM_VIEC_NV FOREIGN KEY (id_nhan_vien) REFERENCES dbo.NHAN_VIEN(id_nhan_vien),
    CONSTRAINT CK_PHIEN_CA_LAM_VIEC_TienDauCa CHECK (tien_dau_ca >= 0),
    CONSTRAINT CK_PHIEN_CA_LAM_VIEC_TrangThai CHECK (trang_thai IN ('OPEN', 'CLOSED'))
);
GO

-- =============================================================================
-- 7. BẢNG KHACH_HANG (17 cột)
-- =============================================================================
CREATE TABLE dbo.KHACH_HANG (
    id_khach_hang      INT IDENTITY(1,1) NOT NULL,
    ma_khach_hang      VARCHAR(15)       NOT NULL,
    so_dien_thoai      VARCHAR(15)       NOT NULL,
    ho_ten             NVARCHAR(100)     NOT NULL,
    email              VARCHAR(120)      NULL,
    mat_khau_bam       VARCHAR(255)      NULL,
    ngay_sinh          DATE              NULL,
    anh_dai_dien       VARCHAR(255)      NULL,
    diem_kha_dung      INT               NOT NULL CONSTRAINT DF_KH_DiemKhaDung DEFAULT (0),
    tong_diem_tich_luy INT               NOT NULL CONSTRAINT DF_KH_TongDiem DEFAULT (0),
    hang_thanh_vien    NVARCHAR(20)      NOT NULL CONSTRAINT DF_KH_HangTV DEFAULT (N'Đồng'),
    ma_pin_kich_hoat   VARCHAR(10)       NULL,
    da_kich_hoat       BIT               NOT NULL CONSTRAINT DF_KH_DaKichHoat DEFAULT (0),
    so_lan_sai_mk      INT               NOT NULL CONSTRAINT DF_KH_SaiMK DEFAULT (0),
    khoa_den_luc       DATETIME2         NULL,
    dang_hoat_dong     BIT               NOT NULL CONSTRAINT DF_KH_HoatDong DEFAULT (1),
    ngay_tao           DATETIME2         NOT NULL CONSTRAINT DF_KH_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_KHACH_HANG PRIMARY KEY (id_khach_hang),
    CONSTRAINT UK_KHACH_HANG_Ma UNIQUE (ma_khach_hang),
    CONSTRAINT UK_KHACH_HANG_SDT UNIQUE (so_dien_thoai),
    CONSTRAINT CK_KHACH_HANG_Diem CHECK (diem_kha_dung >= 0 AND tong_diem_tich_luy >= 0),
    CONSTRAINT CK_KHACH_HANG_Hang CHECK (hang_thanh_vien IN (N'Đồng', N'Bạc', N'Vàng', N'Kim Cương')),
    CONSTRAINT CK_KHACH_HANG_SaiMK CHECK (so_lan_sai_mk >= 0)
);
GO

-- =============================================================================
-- 8. BẢNG KHUYEN_MAI (18 cột)
-- =============================================================================
CREATE TABLE dbo.KHUYEN_MAI (
    id_khuyen_mai      INT IDENTITY(1,1) NOT NULL,
    ma_code_km         VARCHAR(20)       NOT NULL,
    ten_khuyen_mai     NVARCHAR(150)     NOT NULL,
    mo_ta              NVARCHAR(500)     NULL,
    loai_giam_gia      VARCHAR(20)       NOT NULL,
    gia_tri_giam       BIGINT            NOT NULL,
    giam_toi_da        BIGINT            NULL,
    don_toi_thieu      BIGINT            NOT NULL CONSTRAINT DF_KM_DonToiThieu DEFAULT (0),
    pham_vi_ap_dung    VARCHAR(20)       NOT NULL,
    hang_toi_thieu     NVARCHAR(20)      NULL,
    diem_can_doi       INT               NOT NULL CONSTRAINT DF_KM_DiemDoi DEFAULT (0),
    tong_luot_phat_hanh INT              NOT NULL,
    so_luot_da_dung    INT               NOT NULL CONSTRAINT DF_KM_DaDung DEFAULT (0),
    gioi_han_moi_khach INT               NOT NULL CONSTRAINT DF_KM_GioiHan DEFAULT (1),
    ngay_bat_dau       DATETIME2         NOT NULL,
    ngay_ket_thuc      DATETIME2         NOT NULL,
    thu_tu_hien_thi    INT               NOT NULL CONSTRAINT DF_KM_ThuTu DEFAULT (0),
    trang_thai         VARCHAR(20)       NOT NULL CONSTRAINT DF_KM_TrangThai DEFAULT ('ACTIVE'),
    CONSTRAINT PK_KHUYEN_MAI PRIMARY KEY (id_khuyen_mai),
    CONSTRAINT UK_KHUYEN_MAI_Code UNIQUE (ma_code_km),
    CONSTRAINT CK_KHUYEN_MAI_LoaiGiam CHECK (loai_giam_gia IN ('PERCENT', 'FIXED_AMOUNT')),
    CONSTRAINT CK_KHUYEN_MAI_PhamVi CHECK (pham_vi_ap_dung IN ('ALL', 'POS', 'WEB', 'PUBLIC', 'PRIVATE', 'REDEEM_POINTS', 'TIER_REWARD')),
    CONSTRAINT CK_KHUYEN_MAI_Hang CHECK (hang_toi_thieu IS NULL OR hang_toi_thieu IN (N'Đồng', N'Bạc', N'Vàng', N'Kim Cương')),
    CONSTRAINT CK_KHUYEN_MAI_GiaTri CHECK (gia_tri_giam >= 0 AND don_toi_thieu >= 0 AND diem_can_doi >= 0),
    CONSTRAINT CK_KHUYEN_MAI_Luot CHECK (tong_luot_phat_hanh >= 0 AND so_luot_da_dung >= 0 AND gioi_han_moi_khach >= 1),
    CONSTRAINT CK_KHUYEN_MAI_Ngay CHECK (ngay_ket_thuc >= ngay_bat_dau),
    CONSTRAINT CK_KHUYEN_MAI_ThuTu CHECK (thu_tu_hien_thi >= 0),
    CONSTRAINT CK_KHUYEN_MAI_TrangThai CHECK (trang_thai IN ('ACTIVE', 'INACTIVE', 'EXPIRED'))
);
GO

-- =============================================================================
-- 9. BẢNG VI_VOUCHER_KHACH_HANG (7 cột - Ví Voucher chuẩn Shopee)
-- =============================================================================
CREATE TABLE dbo.VI_VOUCHER_KHACH_HANG (
    id_vi_voucher  BIGINT IDENTITY(1,1) NOT NULL,
    id_khach_hang  INT                  NOT NULL,
    id_khuyen_mai  INT                  NOT NULL,
    nguon_nhan     VARCHAR(20)          NOT NULL,
    ngay_nhan      DATETIME2            NOT NULL CONSTRAINT DF_VV_NgayNhan DEFAULT (SYSDATETIME()),
    ngay_het_han   DATETIME2            NOT NULL,
    trang_thai     VARCHAR(20)          NOT NULL CONSTRAINT DF_VV_TrangThai DEFAULT ('UNUSED'),
    CONSTRAINT PK_VI_VOUCHER_KHACH_HANG PRIMARY KEY (id_vi_voucher),
    CONSTRAINT FK_VV_KHACH_HANG FOREIGN KEY (id_khach_hang) REFERENCES dbo.KHACH_HANG(id_khach_hang),
    CONSTRAINT FK_VV_KHUYEN_MAI FOREIGN KEY (id_khuyen_mai) REFERENCES dbo.KHUYEN_MAI(id_khuyen_mai),
    CONSTRAINT CK_VV_NguonNhan CHECK (nguon_nhan IN ('COLLECT', 'REDEEM_POINTS', 'TIER_REWARD')),
    CONSTRAINT CK_VV_TrangThai CHECK (trang_thai IN ('UNUSED', 'USED', 'EXPIRED')),
    CONSTRAINT CK_VV_Ngay CHECK (ngay_het_han >= ngay_nhan)
);
GO

-- =============================================================================
-- 10. BẢNG DON_HANG (27 cột)
-- =============================================================================
CREATE TABLE dbo.DON_HANG (
    id_don_hang        BIGINT IDENTITY(1,1) NOT NULL,
    ma_don_hang        VARCHAR(25)          NOT NULL,
    id_khach_hang      INT                  NULL,
    id_nhan_vien       INT                  NULL,
    id_ca_lam          INT                  NULL,
    id_khuyen_mai      INT                  NULL,
    kenh_ban           VARCHAR(15)          NOT NULL,
    hinh_thuc_phuc_vu  VARCHAR(20)          NOT NULL,
    so_ban_the_rung    NVARCHAR(30)         NULL,
    gio_hen_lay        DATETIME2            NULL,
    ma_nhan_do         VARCHAR(12)          NULL,
    tong_tien_mon      BIGINT               NOT NULL,
    tien_giam_voucher  BIGINT               NOT NULL CONSTRAINT DF_DH_GiamVoucher DEFAULT (0),
    diem_su_dung       INT                  NOT NULL CONSTRAINT DF_DH_DiemSD DEFAULT (0),
    tien_giam_diem     BIGINT               NOT NULL CONSTRAINT DF_DH_GiamDiem DEFAULT (0),
    tong_thanh_toan    BIGINT               NOT NULL,
    diem_cong_them     INT                  NOT NULL CONSTRAINT DF_DH_DiemCong DEFAULT (0),
    phuong_thuc_tt     VARCHAR(20)          NOT NULL,
    tien_khach_dua     BIGINT               NULL,
    tien_thoi_lai      BIGINT               NULL,
    trang_thai_tt      VARCHAR(20)          NOT NULL,
    trang_thai_don     VARCHAR(25)          NOT NULL,
    ly_do_huy          NVARCHAR(300)        NULL,
    ghi_chu_hoan_tien  NVARCHAR(300)        NULL,
    so_sao_danh_gia    INT                  NULL,
    noi_dung_danh_gia  NVARCHAR(500)        NULL,
    ngay_tao           DATETIME2            NOT NULL CONSTRAINT DF_DH_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_DON_HANG PRIMARY KEY (id_don_hang),
    CONSTRAINT UK_DON_HANG_Ma UNIQUE (ma_don_hang),
    CONSTRAINT FK_DON_HANG_KHACH_HANG FOREIGN KEY (id_khach_hang) REFERENCES dbo.KHACH_HANG(id_khach_hang),
    CONSTRAINT FK_DON_HANG_NHAN_VIEN FOREIGN KEY (id_nhan_vien) REFERENCES dbo.NHAN_VIEN(id_nhan_vien),
    CONSTRAINT FK_DON_HANG_PHIEN_CA_LAM_VIEC FOREIGN KEY (id_ca_lam) REFERENCES dbo.PHIEN_CA_LAM_VIEC(id_ca_lam),
    CONSTRAINT FK_DON_HANG_KHUYEN_MAI FOREIGN KEY (id_khuyen_mai) REFERENCES dbo.KHUYEN_MAI(id_khuyen_mai),
    CONSTRAINT CK_DON_HANG_KenhBan CHECK (kenh_ban IN ('POS', 'WEB')),
    CONSTRAINT CK_DON_HANG_PhucVu CHECK (hinh_thuc_phuc_vu IN ('DINE_IN', 'TAKE_AWAY', 'PICKUP_AT_COUNTER')),
    CONSTRAINT CK_DON_HANG_PhuongThucTT CHECK (phuong_thuc_tt IN ('CASH', 'QR_TRANSFER')),
    CONSTRAINT CK_DON_HANG_TrangThaiTT CHECK (trang_thai_tt IN ('UNPAID', 'PAID', 'REFUNDED')),
    CONSTRAINT CK_DON_HANG_TrangThaiDon CHECK (trang_thai_don IN ('PENDING_CONFIRM', 'PREPARING', 'READY', 'COMPLETED', 'CANCELLED')),
    CONSTRAINT CK_DON_HANG_Tien CHECK (tong_tien_mon >= 0 AND tien_giam_voucher >= 0 AND tien_giam_diem >= 0 AND tong_thanh_toan >= 0),
    CONSTRAINT CK_DON_HANG_DanhGia CHECK (so_sao_danh_gia IS NULL OR (so_sao_danh_gia BETWEEN 1 AND 5))
);
GO

-- =============================================================================
-- 11. BẢNG CHI_TIET_DON_HANG (9 cột)
-- =============================================================================
CREATE TABLE dbo.CHI_TIET_DON_HANG (
    id_ct_don_hang     BIGINT IDENTITY(1,1) NOT NULL,
    id_don_hang        BIGINT               NOT NULL,
    id_kich_co_sp      INT                  NOT NULL,
    so_luong           INT                  NOT NULL,
    don_gia_chot       BIGINT               NOT NULL,
    tong_tien_topping  BIGINT               NOT NULL CONSTRAINT DF_CTDH_TienTopping DEFAULT (0),
    muc_duong          NVARCHAR(20)         NULL,
    muc_da             NVARCHAR(20)         NULL,
    ghi_chu_pha_che    NVARCHAR(200)        NULL,
    CONSTRAINT PK_CHI_TIET_DON_HANG PRIMARY KEY (id_ct_don_hang),
    CONSTRAINT FK_CTDH_DON_HANG FOREIGN KEY (id_don_hang) REFERENCES dbo.DON_HANG(id_don_hang) ON DELETE CASCADE,
    CONSTRAINT FK_CTDH_KICH_CO_SP FOREIGN KEY (id_kich_co_sp) REFERENCES dbo.KICH_CO_SAN_PHAM(id_kich_co_sp),
    CONSTRAINT CK_CTDH_SoLuong CHECK (so_luong >= 1),
    CONSTRAINT CK_CTDH_DonGia CHECK (don_gia_chot >= 0 AND tong_tien_topping >= 0)
);
GO

-- =============================================================================
-- 12. BẢNG CHI_TIET_TOPPING (5 cột)
-- =============================================================================
CREATE TABLE dbo.CHI_TIET_TOPPING (
    id_ct_topping   BIGINT IDENTITY(1,1) NOT NULL,
    id_ct_don_hang  BIGINT               NOT NULL,
    id_topping      INT                  NOT NULL,
    so_luong        INT                  NOT NULL,
    don_gia_chot    BIGINT               NOT NULL,
    CONSTRAINT PK_CHI_TIET_TOPPING PRIMARY KEY (id_ct_topping),
    CONSTRAINT FK_CTTP_CT_DON_HANG FOREIGN KEY (id_ct_don_hang) REFERENCES dbo.CHI_TIET_DON_HANG(id_ct_don_hang) ON DELETE CASCADE,
    CONSTRAINT FK_CTTP_TOPPING FOREIGN KEY (id_topping) REFERENCES dbo.TOPPING(id_topping),
    CONSTRAINT CK_CTTP_SoLuong CHECK (so_luong >= 1),
    CONSTRAINT CK_CTTP_DonGia CHECK (don_gia_chot >= 0)
);
GO

-- =============================================================================
-- 13. BẢNG NHAT_KY_HE_THONG (9 cột)
-- =============================================================================
CREATE TABLE dbo.NHAT_KY_HE_THONG (
    id_nhat_ky     BIGINT IDENTITY(1,1) NOT NULL,
    id_nhan_vien   INT                  NOT NULL,
    loai_hanh_dong VARCHAR(40)          NOT NULL,
    bang_tac_dong  VARCHAR(50)          NULL,
    ma_ban_ghi     VARCHAR(50)          NULL,
    du_lieu_cu     NVARCHAR(MAX)        NULL,
    du_lieu_moi    NVARCHAR(MAX)        NULL,
    dia_chi_ip     VARCHAR(45)          NULL,
    thoi_gian      DATETIME2            NOT NULL CONSTRAINT DF_NK_ThoiGian DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_NHAT_KY_HE_THONG PRIMARY KEY (id_nhat_ky),
    CONSTRAINT FK_NHAT_KY_NHAN_VIEN FOREIGN KEY (id_nhan_vien) REFERENCES dbo.NHAN_VIEN(id_nhan_vien)
);
GO

-- =============================================================================
-- INDEX HỖ TRỢ TRUY VẤN TỐC ĐỘ CAO & FILTERED UNIQUE INDEX
-- =============================================================================
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE UNIQUE NONCLUSTERED INDEX UX_KHACH_HANG_Email ON dbo.KHACH_HANG(email) WHERE email IS NOT NULL;
CREATE INDEX IX_SAN_PHAM_DanhMuc ON dbo.SAN_PHAM(id_danh_muc);
CREATE INDEX IX_VI_VOUCHER_KhachHang ON dbo.VI_VOUCHER_KHACH_HANG(id_khach_hang, trang_thai);
CREATE INDEX IX_DON_HANG_NgayTao ON dbo.DON_HANG(ngay_tao);
CREATE INDEX IX_DON_HANG_TrangThaiDon ON dbo.DON_HANG(trang_thai_don);
CREATE INDEX IX_DON_HANG_KhachHang ON dbo.DON_HANG(id_khach_hang);
CREATE INDEX IX_CTDH_DonHang ON dbo.CHI_TIET_DON_HANG(id_don_hang);
GO

-- =============================================================================
-- STORED PROCEDURES (HỖ TRỢ GỌI BẰNG JdbcUtil.createPreStmt("{CALL ...}"))
-- =============================================================================
CREATE PROCEDURE dbo.sp_revenue_by_day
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

CREATE PROCEDURE dbo.sp_top_5_best_selling_drinks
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
      AND dh.trang_thai_tt = 'PAID'
      AND (@tu_ngay IS NULL OR CAST(dh.ngay_tao AS DATE) >= @tu_ngay)
      AND (@den_ngay IS NULL OR CAST(dh.ngay_tao AS DATE) <= @den_ngay)
    GROUP BY sp.id_san_pham, sp.ma_san_pham, sp.ten_san_pham
    ORDER BY tong_ly_ban_ra DESC;
END
GO


-- =============================================================================
-- 1. DANH_MUC (8 danh muc - 100% anh ton tai trong /assets/img/)
-- =============================================================================
INSERT INTO dbo.DANH_MUC (ma_danh_muc, ten_danh_muc, hinh_anh, mo_ta, thu_tu_hien_thi, trang_thai) VALUES
('DM0001', N'Cà phê Việt Nam',       '/assets/img/ca-phe-sua-da.jpg', N'Cà phê phin truyền thống đậm đà hương vị Việt', 1, 'ACTIVE'),
('DM0002', N'Trà trái cây & Trà sữa', '/assets/img/tra-dao-cam-sa.jpg', N'Các dòng trà tươi thanh mát và trà sữa trân châu', 2, 'ACTIVE'),
('DM0003', N'Đá xay & Matcha',        '/assets/img/matcha-da-xay.jpg',  N'Thức uống đá xay mát lạnh và Matcha Nhật Bản', 3, 'ACTIVE'),
('DM0004', N'Bánh ngọt ăn kèm',       '/assets/img/croissant.jpg',      N'Croissant, Tiramisu nướng mới mỗi ngày', 4, 'ACTIVE'),
('DM0005', N'Cà phê Ý (Espresso)',    '/assets/img/hero-coffee.jpg',    N'Espresso, Latte, Cappuccino, Caramel Macchiato chuẩn máy Ý', 5, 'ACTIVE'),
('DM0006', N'Trà nguyên lá & Cold Brew','/assets/img/tra-sua-oolong.jpg',N'Cà phê ủ lạnh 16 giờ và trà nguyên lá tự nhiên', 6, 'ACTIVE'),
('DM0007', N'Nước ép & Sinh tố tươi', '/assets/img/drink-default.jpg',  N'Trái cây tươi ép lạnh và sinh tố giữ trọn vitamin', 7, 'ACTIVE'),
('DM0008', N'Combo & Quà tặng',       '/assets/img/bac-xiu.jpg',        N'Combo tiết kiệm sáng chiều và cà phê hạt mang về', 8, 'ACTIVE');
GO

-- =============================================================================
-- 2. SAN_PHAM (24 mon) & 3. KICH_CO_SAN_PHAM
-- =============================================================================
DECLARE @dm1 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM0001');
DECLARE @dm2 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM0002');
DECLARE @dm3 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM0003');
DECLARE @dm4 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM0004');
DECLARE @dm5 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM0005');
DECLARE @dm6 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM0006');
DECLARE @dm7 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM0007');
DECLARE @dm8 INT = (SELECT id_danh_muc FROM dbo.DANH_MUC WHERE ma_danh_muc = 'DM0008');

DECLARE @Products TABLE (
    ma VARCHAR(15), dm INT, ten NVARCHAR(150), img VARCHAR(255), mota NVARCHAR(500),
    duong BIT, topping BIT, banchay BIT, monmoi BIT, tt INT, st VARCHAR(20),
    sGia BIGINT, mGia BIGINT, lGia BIGINT, tcGia BIGINT, lOut BIT
);

INSERT INTO @Products VALUES
('SP0001', @dm1, N'Cà phê sữa đá',         '/assets/img/ca-phe-sua-da.jpg', N'Cà phê Robusta rang mộc kết hợp sữa đặc truyền thống', 1, 1, 1, 0, 1,  'AVAILABLE',    29000, 35000, 42000, NULL, 0),
('SP0002', @dm1, N'Bạc xỉu đá',             '/assets/img/bac-xiu.jpg',       N'Sữa tươi béo ngậy hòa quyện cùng cà phê phin dịu nhẹ', 1, 1, 1, 0, 2,  'AVAILABLE',    29000, 35000, 42000, NULL, 0),
('SP0003', @dm2, N'Trà đào cam sả',         '/assets/img/tra-dao-cam-sa.jpg',N'Trà đen ủ lạnh cùng đào miếng giòn và hương sả cam tươi', 1, 1, 1, 0, 3, 'AVAILABLE',    NULL,  45000, 55000, NULL, 0),
('SP0004', @dm2, N'Trà sữa Oolong nướng',   '/assets/img/tra-sua-oolong.jpg',N'Trà Oolong rang thơm đậm kết hợp kem sữa mịn màng', 1, 1, 0, 1, 4,   'AVAILABLE',    NULL,  49000, 59000, NULL, 0),
('SP0005', @dm3, N'Matcha Latte đá xay',    '/assets/img/matcha-da-xay.jpg', N'Bột Matcha Uji Nhật Bản xay nhuyễn cùng sữa tươi và kem', 0, 1, 0, 1, 5, 'AVAILABLE',    NULL,  55000, 65000, NULL, 0),
('SP0006', @dm4, N'Bánh Croissant bơ tỏi',  '/assets/img/croissant.jpg',     N'Bánh sừng bò ngàn lớp giòn rụm thơm hương bơ Pháp', 0, 0, 0, 0, 6,      'AVAILABLE',    NULL,  NULL,  NULL,  32000, 0),
('SP0007', @dm1, N'Cà phê đen đá Sài Gòn',  '/assets/img/ca-phe-sua-da.jpg', N'Robusta Buôn Ma Thuột rang vừa, hương thơm nồng nàn', 1, 1, 1, 0, 7,   'AVAILABLE',    25000, 30000, 36000, NULL, 0),
('SP0008', @dm1, N'Cà phê muối Huế',        '/assets/img/bac-xiu.jpg',       N'Kem muối béo mặn hòa quyện cùng cà phê phin đậm đà', 1, 1, 1, 1, 8,    'AVAILABLE',    35000, 42000, 49000, NULL, 0),
('SP0009', @dm1, N'Cà phê cốt dừa Bến Tre', '/assets/img/bac-xiu.jpg',       N'Cốt dừa tươi xay mịn cùng đá tuyết và espresso đậm hương', 0, 1, 0, 1, 9,'AVAILABLE',    NULL,  45000, 52000, NULL, 0),
('SP0010', @dm5, N'Latte nóng nghệ thuật',  '/assets/img/hero-coffee.jpg',   N'Double Espresso kết hợp sữa tươi thanh trùng đánh bọt mịn', 1, 1, 1, 0, 10,'AVAILABLE',   42000, 49000, 56000, NULL, 0),
('SP0011', @dm5, N'Americano đá',           '/assets/img/ca-phe-sua-da.jpg', N'Espresso pha loãng chuẩn Ý thanh mát giữ trọn tỉnh táo', 1, 0, 0, 0, 11,'AVAILABLE',   35000, 42000, 48000, NULL, 0),
('SP0012', @dm5, N'Caramel Macchiato',      '/assets/img/bac-xiu.jpg',       N'Vani thơm dịu, sữa tươi béo và sốt caramel muối phủ trên espresso', 1, 1, 1, 0, 12,'AVAILABLE',45000, 52000, 59000, NULL, 0),
('SP0013', @dm5, N'Cappuccino Ý',           '/assets/img/hero-coffee.jpg',   N'Cân bằng hoàn hảo giữa espresso, sữa nóng và lớp bọt sữa dày', 1, 0, 0, 0, 13,'AVAILABLE',42000, 49000, NULL,  NULL, 0),
('SP0014', @dm2, N'Trà vải hoa hồng',       '/assets/img/tra-dao-cam-sa.jpg',N'Trà lài ủ lạnh kết hợp vải thiều mọng nước và hoa hồng nhẹ', 1, 1, 1, 1, 14,'AVAILABLE',NULL,  45000, 55000, NULL, 0),
('SP0015', @dm2, N'Trà dâu tằm Đà Lạt',     '/assets/img/tra-dao-cam-sa.jpg',N'Mứt dâu tằm ngâm đường phèn thanh chua ngọt dịu giải nhiệt', 1, 1, 0, 1, 15,'AVAILABLE', NULL,  48000, 56000, NULL, 0),
('SP0016', @dm2, N'Hồng trà kem phô mai',   '/assets/img/tra-sua-oolong.jpg',N'Hồng trà Assam đậm vị phủ lớp macchiato phô mai mặn béo', 1, 1, 1, 0, 16,'AVAILABLE',   39000, 47000, 55000, NULL, 0),
('SP0017', @dm6, N'Cold Brew cam vàng',     '/assets/img/ca-phe-sua-da.jpg', N'Cà phê Arabica Cầu Đất ủ lạnh 16 tiếng cùng cam vàng tươi', 1, 0, 0, 1, 17,'AVAILABLE',  NULL,  52000, 62000, NULL, 0),
('SP0018', @dm6, N'Trà lài hạnh nhân',      '/assets/img/tra-sua-oolong.jpg',N'Trà xanh hương lài dịu nhẹ kết hợp sữa hạnh nhân thơm bùi', 1, 1, 0, 1, 18,'AVAILABLE',   42000, 49000, 56000, NULL, 0),
('SP0019', @dm3, N'Chocolate đá xay',       '/assets/img/drink-default.jpg', N'Sô-cô-la Bỉ nguyên chất xay mịn cùng sữa tươi và whipping', 0, 1, 0, 0, 19,'AVAILABLE',    NULL,  55000, 65000, NULL, 0),
('SP0020', @dm3, N'Matcha Kem Phô Mai',     '/assets/img/matcha-da-xay.jpg', N'Trà xanh Uji thanh chát nhẹ phủ lớp kem cheese mặn béo', 1, 1, 1, 1, 20,'AVAILABLE',     48000, 56000, 64000, NULL, 1),
('SP0021', @dm7, N'Nước ép cam dứa mật ong','/assets/img/tra-dao-cam-sa.jpg',N'Cam sành và dứa mật ép lạnh không đường bổ sung vitamin C', 0, 0, 0, 1, 21,'AVAILABLE',    NULL,  46000, 54000, NULL, 0),
('SP0022', @dm4, N'Bánh Tiramisu Ý',        '/assets/img/croissant.jpg',     N'Bánh lạnh phô mai Mascarpone thấm đẫm hương espresso cacao', 0, 0, 1, 0, 22,'AVAILABLE',   NULL,  NULL,  NULL,  42000, 0),
('SP0023', @dm7, N'Sinh tố bơ sáp Đắk Lắk', '/assets/img/matcha-da-xay.jpg', N'Bơ sáp chín tự nhiên xay cùng sữa đặc và sữa tươi thơm béo', 0, 1, 0, 0, 23,'OUT_OF_STOCK',NULL,  55000, 65000, NULL, 0),
('SP0024', @dm8, N'Combo Sáng Năng Lượng',  '/assets/img/croissant.jpg',     N'01 Cà phê sữa đá Size M kèm 01 Bánh Croissant bơ tỏi', 0, 0, 1, 1, 24,'AVAILABLE',         NULL,  NULL,  NULL,  59000, 0);

INSERT INTO dbo.SAN_PHAM (ma_san_pham, id_danh_muc, ten_san_pham, hinh_anh, mo_ta, cho_phep_duong_da, cho_phep_topping, la_mon_ban_chay, la_mon_moi, thu_tu_hien_thi, trang_thai)
SELECT ma, dm, ten, img, mota, duong, topping, banchay, monmoi, tt, st FROM @Products;

INSERT INTO dbo.KICH_CO_SAN_PHAM (id_san_pham, ten_kich_co, gia_ban, trang_thai)
SELECT sp.id_san_pham, N'Size S', p.sGia, 'AVAILABLE' FROM @Products p JOIN dbo.SAN_PHAM sp ON sp.ma_san_pham = p.ma WHERE p.sGia IS NOT NULL;
INSERT INTO dbo.KICH_CO_SAN_PHAM (id_san_pham, ten_kich_co, gia_ban, trang_thai)
SELECT sp.id_san_pham, N'Size M', p.mGia, 'AVAILABLE' FROM @Products p JOIN dbo.SAN_PHAM sp ON sp.ma_san_pham = p.ma WHERE p.mGia IS NOT NULL;
INSERT INTO dbo.KICH_CO_SAN_PHAM (id_san_pham, ten_kich_co, gia_ban, trang_thai)
SELECT sp.id_san_pham, N'Size L', p.lGia, CASE WHEN p.lOut = 1 THEN 'OUT_OF_STOCK' ELSE 'AVAILABLE' END FROM @Products p JOIN dbo.SAN_PHAM sp ON sp.ma_san_pham = p.ma WHERE p.lGia IS NOT NULL;
INSERT INTO dbo.KICH_CO_SAN_PHAM (id_san_pham, ten_kich_co, gia_ban, trang_thai)
SELECT sp.id_san_pham, N'Tiêu chuẩn', p.tcGia, 'AVAILABLE' FROM @Products p JOIN dbo.SAN_PHAM sp ON sp.ma_san_pham = p.ma WHERE p.tcGia IS NOT NULL;
GO

-- =============================================================================
-- 4. TOPPING (10 topping - 100% anh ton tai)
-- =============================================================================
INSERT INTO dbo.TOPPING (ma_topping, ten_topping, gia_topping, hinh_anh, thu_tu_hien_thi, trang_thai) VALUES
('TP0001', N'Trân châu trắng',          10000, '/assets/img/tp-tran-chau-trang.jpg', 1, 'AVAILABLE'),
('TP0002', N'Kem phô mai (Macchiato)',  12000, '/assets/img/tp-kem-pho-mai.jpg',     2, 'AVAILABLE'),
('TP0003', N'Thạch đào giòn',           10000, '/assets/img/tp-thach-dao.jpg',       3, 'AVAILABLE'),
('TP0004', N'Shot Espresso thêm',       15000, '/assets/img/tp-espresso.jpg',        4, 'AVAILABLE'),
('TP0005', N'Trân châu đường đen',      12000, '/assets/img/tp-tran-chau-trang.jpg', 5, 'AVAILABLE'),
('TP0006', N'Thạch cà phê giòn',        10000, '/assets/img/tp-espresso.jpg',        6, 'AVAILABLE'),
('TP0007', N'Pudding trứng mềm',        12000, '/assets/img/tp-kem-pho-mai.jpg',     7, 'AVAILABLE'),
('TP0008', N'Thạch vải giòn',           10000, '/assets/img/tp-thach-dao.jpg',       8, 'AVAILABLE'),
('TP0009', N'Kem tươi Whipping',        12000, '/assets/img/tp-kem-pho-mai.jpg',     9, 'AVAILABLE'),
('TP0010', N'Hạt sen dẻo',              14000, '/assets/img/tp-default.jpg',        10, 'OUT_OF_STOCK');
GO

-- =============================================================================
-- 5. NHAN_VIEN (8 nhan vien - mat khau chung: 123456 SHA-256)
-- =============================================================================
DECLARE @Hash123456 VARCHAR(255) = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92';
INSERT INTO dbo.NHAN_VIEN (ma_nhan_vien, ten_dang_nhap, email, mat_khau_bam, ho_ten, so_dien_thoai, dia_chi, anh_dai_dien, vai_tro, so_lan_sai_mk, dang_hoat_dong, ngay_tao) VALUES
('NV0001', 'admin_an',    'an.nguyen@polycoffee.vn',  @Hash123456, N'Nguyễn Văn An',    '0901112233', N'120 Nguyễn Văn Linh, Q.7, TP.HCM',      '/assets/avatar/nv001.jpg',   'ADMIN', 0, 1, DATEADD(DAY, -14, SYSDATETIME())),
('NV0002', 'staff_binh',  'binh.tran@polycoffee.vn',  @Hash123456, N'Trần Thị Bình',    '0902223344', N'45 Lê Lợi, Q.1, TP.HCM',                '/assets/avatar/nv002.jpg',   'STAFF', 0, 1, DATEADD(DAY, -14, SYSDATETIME())),
('NV0003', 'staff_cuong', 'cuong.le@polycoffee.vn',   @Hash123456, N'Lê Mạnh Cường',    '0903334455', N'88 Tô Ký, Q.12, TP.HCM',                '/assets/avatar/nv003.jpg',   'STAFF', 0, 1, DATEADD(DAY, -14, SYSDATETIME())),
('NV0004', 'quang',       'quang642000@gmail.com',    @Hash123456, N'Phạm Thiên Quang', '0346406405', N'15 Võ Văn Ngân, TP.Thủ Đức, TP.HCM',    '/assets/avatar/nv001.jpg',   'ADMIN', 0, 1, DATEADD(DAY, -14, SYSDATETIME())),
('NV0005', 'staff_mai',   'mai.pham@polycoffee.vn',   @Hash123456, N'Phạm Ngọc Mai',    '0905556677', N'22 Nguyễn Thị Minh Khai, Q.1, TP.HCM',  '/assets/avatar/nv002.jpg',   'STAFF', 0, 1, DATEADD(DAY, -12, SYSDATETIME())),
('NV0006', 'staff_duc',   'duc.nguyen@polycoffee.vn', @Hash123456, N'Nguyễn Minh Đức',  '0906667788', N'220 Cách Mạng Tháng 8, Q.3, TP.HCM',    '/assets/avatar/nv003.jpg',   'STAFF', 0, 1, DATEADD(DAY, -12, SYSDATETIME())),
('NV0007', 'staff_linh',  'linh.vo@polycoffee.vn',    @Hash123456, N'Võ Khánh Linh',    '0907778899', N'78 Cộng Hòa, Q.Tân Bình, TP.HCM',       '/assets/avatar/nv002.jpg',   'STAFF', 0, 1, DATEADD(DAY, -10, SYSDATETIME())),
('NV0008', 'staff_khoa',  'khoa.ha@polycoffee.vn',    @Hash123456, N'Hà Anh Khoa',      '0908889900', N'95 Trần Hưng Đạo, Q.5, TP.HCM',         '/assets/avatar/default.jpg', 'STAFF', 0, 0, DATEADD(DAY, -10, SYSDATETIME()));
GO

-- =============================================================================
-- 6. KHACH_HANG (10 khach hang du 4 hang + KH0003 chua kich hoat PIN 123456)
-- =============================================================================
DECLARE @Hash123456 VARCHAR(255) = '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92';
INSERT INTO dbo.KHACH_HANG (ma_khach_hang, so_dien_thoai, ho_ten, email, mat_khau_bam, ngay_sinh, anh_dai_dien, diem_kha_dung, tong_diem_tich_luy, hang_thanh_vien, ma_pin_kich_hoat, da_kich_hoat, dang_hoat_dong, ngay_tao) VALUES
('KH0001', '0912345678', N'Phạm Hoàng Minh', 'minh.pham@gmail.com',   @Hash123456, '2001-05-14', '/assets/avatar/kh001.jpg',   180,  520, N'Vàng',      NULL,     1, 1, DATEADD(DAY, -14, SYSDATETIME())),
('KH0002', '0987654321', N'Lê Ngọc Thảo',    'thao.le@gmail.com',     @Hash123456, '2003-09-20', '/assets/avatar/kh002.jpg',   120,  240, N'Bạc',       NULL,     1, 1, DATEADD(DAY, -14, SYSDATETIME())),
('KH0003', '0933445566', N'Võ Quốc Huy',     NULL,                    NULL,        NULL,         '/assets/avatar/default.jpg',  35,   35, N'Đồng',      '123456', 0, 1, DATEADD(DAY,  -7, SYSDATETIME())),
('KH0004', '0346406405', N'Phạm Thiên Quang','quang642000@gmail.com', @Hash123456, '2000-04-06', '/assets/avatar/kh001.jpg',   220,  460, N'Vàng',      NULL,     1, 1, DATEADD(DAY, -14, SYSDATETIME())),
('KH0005', '0911223344', N'Trần Bảo Ngọc',   'ngoc.tran@gmail.com',   @Hash123456, '1999-07-22', '/assets/avatar/kh002.jpg',   420, 1250, N'Kim Cương', NULL,     1, 1, DATEADD(DAY, -12, SYSDATETIME())),
('KH0006', '0911000006', N'Lê Hoàng Phúc',   'phuc.le@gmail.com',     @Hash123456, '1998-11-05', '/assets/avatar/kh001.jpg',    95,  310, N'Bạc',       NULL,     1, 1, DATEADD(DAY, -10, SYSDATETIME())),
('KH0007', '0911000007', N'Phạm Minh Anh',   'anh.pham@gmail.com',    @Hash123456, '2002-01-19', '/assets/avatar/kh002.jpg',    60,  140, N'Bạc',       NULL,     1, 1, DATEADD(DAY,  -9, SYSDATETIME())),
('KH0008', '0911000008', N'Đặng Quốc Bảo',   'bao.dang@gmail.com',    @Hash123456, '1997-08-30', '/assets/avatar/default.jpg', 280, 1080, N'Kim Cương', NULL,     1, 1, DATEADD(DAY,  -8, SYSDATETIME())),
('KH0009', '0911000009', N'Vũ Hải Yến',      'yen.vu@gmail.com',      @Hash123456, '2001-12-09', '/assets/avatar/kh002.jpg',    45,   80, N'Đồng',      NULL,     1, 1, DATEADD(DAY,  -6, SYSDATETIME())),
('KH0010', '0911000010', N'Hoàng Gia Huy',   'huy.hoang@gmail.com',   @Hash123456, '1996-04-25', '/assets/avatar/kh001.jpg',   150,  490, N'Vàng',      NULL,     1, 1, DATEADD(DAY,  -5, SYSDATETIME()));
GO

-- =============================================================================
-- 7. KHUYEN_MAI (10 ma) & 8. VI_VOUCHER_KHACH_HANG
-- =============================================================================
INSERT INTO dbo.KHUYEN_MAI (ma_code_km, ten_khuyen_mai, mo_ta, loai_giam_gia, gia_tri_giam, giam_toi_da, don_toi_thieu, pham_vi_ap_dung, hang_toi_thieu, diem_can_doi, tong_luot_phat_hanh, so_luot_da_dung, gioi_han_moi_khach, ngay_bat_dau, ngay_ket_thuc, thu_tu_hien_thi, trang_thai) VALUES
('POLY10',   N'Giảm 10% toàn menu PolyCoffee',     N'Áp dụng cho toàn bộ đơn từ 60.000đ tại quầy và Web',         'PERCENT',      10, 30000,  60000, 'ALL',           NULL,        0, 500, 0, 5, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 45, SYSDATETIME()), 1, 'ACTIVE'),
('FREESHIP', N'Combo Sáng giảm 20%',               N'Giảm 20% tối đa 35.000đ cho hóa đơn từ 80.000đ',             'PERCENT',      20, 35000,  80000, 'PUBLIC',        NULL,        0, 300, 0, 3, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 45, SYSDATETIME()), 2, 'ACTIVE'),
('WEB15K',   N'Giảm 15.000đ đặt đơn Online',       N'Áp dụng cho khách hàng đặt món qua Web từ 70.000đ',           'FIXED_AMOUNT',15000, 15000,  70000, 'WEB',           NULL,        0, 500, 0, 3, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 45, SYSDATETIME()), 3, 'ACTIVE'),
('POS10K',   N'Ưu đãi quầy POS giảm 10.000đ',      N'Áp dụng trực tiếp khi thanh toán tại quầy từ 50.000đ',       'FIXED_AMOUNT',10000, 10000,  50000, 'POS',           NULL,        0, 400, 0, 5, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 45, SYSDATETIME()), 4, 'ACTIVE'),
('BAC15K',   N'Đặc quyền hạng Bạc giảm 15.000đ',   N'Dành cho thành viên từ hạng Bạc trở lên',                    'FIXED_AMOUNT',15000, 15000,  75000, 'TIER_REWARD',   N'Bạc',      0, 300, 0, 2, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 60, SYSDATETIME()), 5, 'ACTIVE'),
('VANG30K',  N'Ưu đãi hạng Vàng giảm 30.000đ',     N'Dành cho thành viên từ hạng Vàng trở lên đơn từ 110.000đ',  'FIXED_AMOUNT',30000, 30000, 110000, 'TIER_REWARD',   N'Vàng',     0, 300, 0, 2, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 60, SYSDATETIME()), 6, 'ACTIVE'),
('KIMCUONG', N'Tri ân Kim Cương giảm 50.000đ',     N'Dành riêng thành viên Kim Cương đơn từ 140.000đ',            'FIXED_AMOUNT',50000, 50000, 140000, 'TIER_REWARD',   N'Kim Cương',0, 150, 0, 2, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 60, SYSDATETIME()), 7, 'ACTIVE'),
('DOI20K',   N'Đổi 20 điểm nhận Voucher 20.000đ',  N'Đổi điểm lấy mã giảm 20.000đ cho đơn từ 80.000đ',           'FIXED_AMOUNT',20000, 20000,  80000, 'REDEEM_POINTS', NULL,       20, 250, 0, 2, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 45, SYSDATETIME()), 8, 'ACTIVE'),
('DOI40K',   N'Đổi 40 điểm nhận Voucher 40.000đ',  N'Đổi điểm lấy mã giảm 40.000đ cho đơn từ 120.000đ',          'FIXED_AMOUNT',40000, 40000, 120000, 'REDEEM_POINTS', NULL,       40, 250, 0, 2, DATEADD(DAY, -15, SYSDATETIME()), DATEADD(DAY, 45, SYSDATETIME()), 9, 'ACTIVE'),
('TET2026',  N'Khuyến mãi Chào Xuân (Tạm ngưng)',  N'Chương trình thử nghiệm tạm ngưng phát hành',                'PERCENT',      15, 25000,  80000, 'ALL',           NULL,        0, 200, 0, 1, DATEADD(DAY, -30, SYSDATETIME()), DATEADD(DAY, 10, SYSDATETIME()),10, 'INACTIVE');
GO

DECLARE @WalletSeed TABLE (khMa VARCHAR(15), kmCode VARCHAR(20), nguon VARCHAR(20), dNhan INT, dHet INT, st VARCHAR(20));
INSERT INTO @WalletSeed VALUES
('KH0001', 'VANG30K',  'TIER_REWARD',   -6, 60, 'UNUSED'),
('KH0001', 'FREESHIP', 'COLLECT',       -5, 45, 'UNUSED'),
('KH0001', 'DOI20K',   'REDEEM_POINTS', -4, 45, 'UNUSED'),
('KH0001', 'POLY10',   'COLLECT',       -6, 45, 'USED'),
('KH0002', 'BAC15K',   'TIER_REWARD',   -5, 60, 'UNUSED'),
('KH0002', 'WEB15K',   'COLLECT',       -3, 45, 'UNUSED'),
('KH0004', 'VANG30K',  'TIER_REWARD',   -4, 60, 'UNUSED'),
('KH0004', 'FREESHIP', 'COLLECT',       -3, 45, 'UNUSED'),
('KH0005', 'KIMCUONG', 'TIER_REWARD',   -5, 60, 'UNUSED'),
('KH0005', 'DOI40K',   'REDEEM_POINTS', -2, 45, 'UNUSED'),
('KH0006', 'BAC15K',   'TIER_REWARD',   -4, 60, 'UNUSED'),
('KH0008', 'KIMCUONG', 'TIER_REWARD',   -3, 60, 'UNUSED'),
('KH0010', 'VANG30K',  'TIER_REWARD',   -2, 60, 'UNUSED');

INSERT INTO dbo.VI_VOUCHER_KHACH_HANG (id_khach_hang, id_khuyen_mai, nguon_nhan, ngay_nhan, ngay_het_han, trang_thai)
SELECT kh.id_khach_hang, km.id_khuyen_mai, w.nguon,
       DATEADD(DAY, w.dNhan, SYSDATETIME()), DATEADD(DAY, w.dHet, SYSDATETIME()), w.st
FROM @WalletSeed w
JOIN dbo.KHACH_HANG kh ON kh.ma_khach_hang = w.khMa
JOIN dbo.KHUYEN_MAI km ON km.ma_code_km = w.kmCode;
GO

-- =============================================================================
-- 9. PHIEN_CA_LAM_VIEC: 13 ca trong 7 ngay (12 ca CLOSED + 1 ca OPEN hom nay)
-- =============================================================================
DECLARE @today DATE = CAST(SYSDATETIME() AS DATE);
DECLARE @nvAn    INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0001');
DECLARE @nvBinh  INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0002');
DECLARE @nvCuong INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0003');
DECLARE @nvMai   INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0005');
DECLARE @nvDuc   INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0006');
DECLARE @nvLinh  INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0007');

DECLARE @ShiftDef TABLE (dayOff INT, seq VARCHAR(2), nv INT, startH INT, endH INT, st VARCHAR(20), note NVARCHAR(255));
INSERT INTO @ShiftDef VALUES
(-6, '01', @nvBinh,  7, 15, 'CLOSED', N'Khớp sổ quỹ ca sáng'),
(-6, '02', @nvCuong,15, 22, 'CLOSED', N'Khớp sổ quỹ ca chiều'),
(-5, '01', @nvDuc,   7, 15, 'CLOSED', N'Khớp sổ quỹ ca sáng'),
(-5, '02', @nvLinh, 15, 22, 'CLOSED', N'Khớp sổ quỹ ca chiều'),
(-4, '01', @nvMai,   7, 15, 'CLOSED', N'Khớp sổ quỹ ca sáng'),
(-4, '02', @nvBinh, 15, 22, 'CLOSED', N'Khớp sổ quỹ ca chiều'),
(-3, '01', @nvCuong, 7, 15, 'CLOSED', N'Khớp sổ quỹ ca sáng'),
(-3, '02', @nvDuc,  15, 22, 'CLOSED', N'Khớp sổ quỹ ca chiều'),
(-2, '01', @nvLinh,  7, 15, 'CLOSED', N'Khớp sổ quỹ ca sáng'),
(-2, '02', @nvMai,  15, 22, 'CLOSED', N'Khách gửi thừa tiền lẻ cuối ca (+10.000đ)'),
(-1, '01', @nvBinh,  7, 15, 'CLOSED', N'Khớp sổ quỹ ca sáng'),
(-1, '02', @nvCuong,15, 22, 'CLOSED', N'Khớp sổ quỹ ca chiều'),
( 0, '01', @nvBinh,  7, NULL,'OPEN',  NULL);

INSERT INTO dbo.PHIEN_CA_LAM_VIEC (ma_ca_lam, id_nhan_vien, thoi_gian_mo_ca, thoi_gian_ket_ca, tien_dau_ca, tong_tien_mat_ht, tong_tien_qr_ht, tien_mat_thuc_te, ghi_chu_chenh_lech, trang_thai)
SELECT 'CA' + FORMAT(DATEADD(DAY, s.dayOff, @today), 'yyyyMMdd') + '-' + s.seq,
       s.nv,
       DATEADD(HOUR, s.startH, CAST(DATEADD(DAY, s.dayOff, @today) AS DATETIME2)),
       CASE WHEN s.endH IS NOT NULL THEN DATEADD(HOUR, s.endH, CAST(DATEADD(DAY, s.dayOff, @today) AS DATETIME2)) ELSE NULL END,
       1000000, 0, 0, NULL, s.note, s.st
FROM @ShiftDef s;
GO

-- =============================================================================
-- 10. DON_HANG (40 don trong 7 ngay) + 11. CHI_TIET_DON_HANG + 12. CHI_TIET_TOPPING
-- =============================================================================
DECLARE @today DATE = CAST(SYSDATETIME() AS DATE);
DECLARE @nvAn    INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0001');
DECLARE @nvBinh  INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0002');
DECLARE @nvCuong INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0003');
DECLARE @nvMai   INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0005');
DECLARE @nvDuc   INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0006');
DECLARE @nvLinh  INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0007');

DECLARE @SizeMap TABLE (spMa VARCHAR(15), sz NVARCHAR(20), kcId INT);
INSERT INTO @SizeMap
SELECT sp.ma_san_pham, kc.ten_kich_co, kc.id_kich_co_sp
FROM dbo.KICH_CO_SAN_PHAM kc JOIN dbo.SAN_PHAM sp ON sp.id_san_pham = kc.id_san_pham;

DECLARE @kcCpSuaM  INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0001' AND sz=N'Size M');
DECLARE @kcCpSuaL  INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0001' AND sz=N'Size L');
DECLARE @kcBacXiuM INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0002' AND sz=N'Size M');
DECLARE @kcTraDaoL INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0003' AND sz=N'Size L');
DECLARE @kcOolongM INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0004' AND sz=N'Size M');
DECLARE @kcMatchaM INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0005' AND sz=N'Size M');
DECLARE @kcCrois   INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0006' AND sz=N'Tiêu chuẩn');
DECLARE @kcCpDenM  INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0007' AND sz=N'Size M');
DECLARE @kcCpMuoiM INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0008' AND sz=N'Size M');
DECLARE @kcCotDuaM INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0009' AND sz=N'Size M');
DECLARE @kcLatteM  INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0010' AND sz=N'Size M');
DECLARE @kcCaramelM INT= (SELECT kcId FROM @SizeMap WHERE spMa='SP0012' AND sz=N'Size M');
DECLARE @kcTraVaiL INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0014' AND sz=N'Size L');
DECLARE @kcHongTraM INT= (SELECT kcId FROM @SizeMap WHERE spMa='SP0016' AND sz=N'Size M');
DECLARE @kcColdBrewM INT=(SELECT kcId FROM @SizeMap WHERE spMa='SP0017' AND sz=N'Size M');
DECLARE @kcMatchaCheeseM INT=(SELECT kcId FROM @SizeMap WHERE spMa='SP0020' AND sz=N'Size M');
DECLARE @kcTiramisu INT= (SELECT kcId FROM @SizeMap WHERE spMa='SP0022' AND sz=N'Tiêu chuẩn');
DECLARE @kcCombo   INT = (SELECT kcId FROM @SizeMap WHERE spMa='SP0024' AND sz=N'Tiêu chuẩn');

DECLARE @tpTranChau INT = (SELECT id_topping FROM dbo.TOPPING WHERE ma_topping = 'TP0001');
DECLARE @tpPhoMai   INT = (SELECT id_topping FROM dbo.TOPPING WHERE ma_topping = 'TP0002');
DECLARE @tpThachDao INT = (SELECT id_topping FROM dbo.TOPPING WHERE ma_topping = 'TP0003');
DECLARE @tpEspresso INT = (SELECT id_topping FROM dbo.TOPPING WHERE ma_topping = 'TP0004');
DECLARE @tpDuongDen INT = (SELECT id_topping FROM dbo.TOPPING WHERE ma_topping = 'TP0005');

DECLARE @kmPoly10 INT = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'POLY10');
DECLARE @kmFree   INT = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'FREESHIP');
DECLARE @kmWeb15  INT = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'WEB15K');
DECLARE @kmPos10  INT = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'POS10K');
DECLARE @kmVang30 INT = (SELECT id_khuyen_mai FROM dbo.KHUYEN_MAI WHERE ma_code_km = 'VANG30K');

DECLARE @Batch TABLE (
    idx INT IDENTITY(1,1),
    dayOff INT, seq INT, shiftSeq VARCHAR(2), attachShift BIT,
    khMa VARCHAR(15), nvId INT, kmId INT,
    kenh VARCHAR(15), phucVu VARCHAR(20), ban NVARCHAR(30), pc VARCHAR(12),
    hourVal INT, minVal INT,
    giamKm BIGINT, diemSD INT,
    pttt VARCHAR(20), ttTT VARCHAR(20), ttDon VARCHAR(25),
    lyDo NVARCHAR(300), hoanTien NVARCHAR(300), sao INT, danhGia NVARCHAR(500),
    kc1 INT, sl1 INT, tp1 INT,
    kc2 INT, sl2 INT, tp2 INT
);

INSERT INTO @Batch VALUES
-- Day -6 (Morning 01, Afternoon 02)
(-6, 1, '01', 1, 'KH0001', @nvBinh,  @kmPoly10, 'POS', 'DINE_IN',           N'Bàn 02',  NULL,     9,  15, 13000, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Cà phê muối rất đậm đà',          @kcCpMuoiM, 2, @tpPhoMai,   @kcTiramisu, 1, NULL),
(-6, 2, '01', 1, 'KH0002', @nvBinh,  NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #01', NULL,    10,  40,     0, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, NULL, NULL,                             @kcBacXiuM, 2, @tpTranChau, @kcCrois,    1, NULL),
(-6, 3, '01', 1, 'KH0004', @nvBinh,  @kmWeb15,  'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-001',11,  20, 15000, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Đặt Online lấy rất nhanh',         @kcTraVaiL, 2, @tpThachDao, @kcCpSuaM,   1, NULL),
(-6, 4, '02', 1, 'KH0005', @nvCuong, NULL,      'POS', 'DINE_IN',           N'Bàn 05',  NULL,    16,  10,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Trà đào giòn thơm mùi sả',         @kcTraDaoL, 2, @tpThachDao, @kcCrois,    2, NULL),
(-6, 5, '02', 1, 'KH0006', @nvCuong, NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-002',18,  30,     0,10, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Matcha kem cheese tuyệt vời',      @kcMatchaCheeseM, 2, NULL,  @kcOolongM,  1, @tpDuongDen),

-- Day -5
(-5, 1, '01', 1, 'KH0007', @nvDuc,   @kmPos10,  'POS', 'DINE_IN',           N'Bàn 08',  NULL,     8,  45, 10000, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Combo sáng nóng giòn tiện lợi',    @kcCombo,   2, NULL,        @kcCpDenM,   1, NULL),
(-5, 2, '01', 1, NULL,     @nvDuc,   NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #04', NULL,    10,  15,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, NULL, NULL,                             @kcCpSuaM,  3, @tpEspresso, NULL,        0, NULL),
(-5, 3, '01', 1, 'KH0008', @nvDuc,   @kmVang30, 'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-001',12,   5, 30000, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Ly đóng gói chắc chắn không đổ',   @kcCaramelM,2, @tpEspresso, @kcLatteM,   1, NULL),
(-5, 4, '02', 1, 'KH0009', @nvLinh,  NULL,      'POS', 'DINE_IN',           N'Bàn 10',  NULL,    16,  50,     0, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 4, N'Hồng trà kem phô mai béo mặn vừa', @kcHongTraM,2, @tpDuongDen, @kcTiramisu, 1, NULL),
(-5, 5, '02', 1, 'KH0010', @nvLinh,  NULL,      'POS', 'DINE_IN',           N'Bàn 03',  NULL,    19,  25,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Không gian quán yên tĩnh sạch sẽ', @kcColdBrewM,2,NULL,        @kcCpMuoiM,  1, NULL),

-- Day -4
(-4, 1, '01', 1, 'KH0001', @nvMai,   @kmPoly10, 'POS', 'DINE_IN',           N'Bàn 01',  NULL,     9,  10, 14000, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Cà phê sữa đá đúng gu',            @kcCpSuaL,  2, @tpTranChau, @kcCombo,    1, NULL),
(-4, 2, '01', 1, 'KH0002', @nvMai,   @kmWeb15,  'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-001',11,  30, 15000, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Quét QR nhận đồ chưa tới 3 phút',  @kcTraDaoL, 2, NULL,        @kcCrois,    1, NULL),
(-4, 3, '01', 1, NULL,     @nvMai,   NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #02', NULL,    13,  45,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, NULL, NULL,                             @kcBacXiuM, 2, NULL,        NULL,        0, NULL),
(-4, 4, '02', 1, 'KH0004', @nvBinh,  NULL,      'POS', 'DINE_IN',           N'Bàn 06',  NULL,    16,  20,     0,15, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Trừ điểm thành viên rất tiện',     @kcCpMuoiM, 3, @tpPhoMai,   @kcCombo,    1, NULL),
(-4, 5, '02', 1, 'KH0005', @nvBinh,  NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-002',18,  40,     0, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Matcha thơm dịu không bị ngọt gắt',@kcMatchaM, 2, @tpPhoMai,   @kcTiramisu, 1, NULL),

-- Day -3
(-3, 1, '01', 1, 'KH0006', @nvCuong, @kmPos10,  'POS', 'DINE_IN',           N'Bàn 04',  NULL,     8,  55, 10000, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Phục vụ buổi sáng rất nhanh nhẹn', @kcCpSuaM,  3, @tpTranChau, NULL,        0, NULL),
(-3, 2, '01', 1, 'KH0007', @nvCuong, NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #07', NULL,    11,  10,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, NULL, NULL,                             @kcCotDuaM, 2, NULL,        @kcCrois,    1, NULL),
(-3, 3, '01', 1, 'KH0008', @nvCuong, @kmWeb15,  'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-001',13,   5, 15000, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Trà sữa Oolong thơm vị trà rang',  @kcOolongM, 2, @tpDuongDen, @kcTiramisu, 1, NULL),
(-3, 4, '02', 1, 'KH0010', @nvDuc,   NULL,      'POS', 'DINE_IN',           N'Bàn 09',  NULL,    16,  35,     0, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Latte Art đẹp và nóng hổi',        @kcLatteM,  2, NULL,        @kcTiramisu, 2, NULL),
(-3, 5, '02', 1, 'KH0001', @nvDuc,   @kmFree,   'POS', 'DINE_IN',           N'Bàn 07',  NULL,    19,  15, 29000, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Giảm 20% combo quá hời',           @kcCaramelM,2, @tpPhoMai,   @kcCombo,    1, NULL),

-- Day -2 (Afternoon shift has intentional +10,000d cash surplus note)
(-2, 1, '01', 1, 'KH0002', @nvLinh,  NULL,      'POS', 'DINE_IN',           N'Bàn 11',  NULL,     9,   0,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Cold Brew cam vàng rất thanh mát', @kcColdBrewM,2,NULL,        @kcCombo,    1, NULL),
(-2, 2, '01', 1, 'KH0004', @nvLinh,  @kmWeb15,  'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-001',11,  45, 15000, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Đặt trước giờ nghỉ trưa rất chuẩn',@kcHongTraM,2, @tpDuongDen, @kcCpSuaM,   1, NULL),
(-2, 3, '01', 1, NULL,     @nvLinh,  NULL,      'POS', 'TAKE_AWAY',         N'Thẻ #03', NULL,    13,  20,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, NULL, NULL,                             @kcCpDenM,  2, NULL,        @kcCrois,    1, NULL),
(-2, 4, '02', 1, 'KH0005', @nvMai,   @kmVang30, 'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-002',16,  15, 30000, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Rất hài lòng với PolyCoffee',      @kcTraVaiL, 3, @tpThachDao, @kcCrois,    1, NULL),
(-2, 5, '02', 1, 'KH0006', @nvMai,   NULL,      'POS', 'DINE_IN',           N'Bàn 02',  NULL,    18,  50,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 5, N'Cà phê muối ngon số 1',            @kcCpMuoiM, 3, @tpPhoMai,   NULL,        0, NULL),

-- Day -1 (Includes 1 REFUNDED order and 1 UNPAID CANCELLED order)
(-1, 1, '01', 1, 'KH0007', @nvBinh,  @kmPos10,  'POS', 'TAKE_AWAY',         N'Thẻ #05', NULL,     9,  20, 10000, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, 4, N'Trà đào miếng giòn ngọt vừa',      @kcTraDaoL, 3, @tpThachDao, NULL,        0, NULL),
(-1, 2, '01', 1, 'KH0008', @nvBinh,  NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-001',11,  35,     0,20, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Matcha kem cheese béo mịn',        @kcMatchaCheeseM,2,NULL,    @kcCpMuoiM,  1, NULL),
(-1, 3, '01', 1, NULL,     @nvBinh,  NULL,      'POS', 'DINE_IN',           N'Bàn 08',  NULL,    13,  10,     0, 0, 'CASH',        'PAID', 'COMPLETED', NULL, NULL, NULL, NULL,                             @kcBacXiuM, 2, @tpTranChau, @kcTiramisu, 1, NULL),
(-1, 4, '02', 1, 'KH0009', @nvCuong, NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-002',16,  45,     0, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED', NULL, NULL, 5, N'Sẵn món đúng giờ hẹn lấy',        @kcCpSuaM,  2, NULL,        @kcCombo,    1, NULL),
(-1, 5, '02', 1, 'KH0010', @nvAn,    NULL,      'POS', 'DINE_IN',           N'Bàn 12',  NULL,    18,  20,     0, 0, 'CASH',        'REFUNDED', 'CANCELLED', N'Khách đổi ý sau khi thanh toán nhầm món', N'REFUNDED: Đã hoàn tiền mặt cho khách (Khách đổi ý sau khi thanh toán nhầm món) | Không trừ ca cũ đã chốt', NULL, NULL, @kcLatteM, 2, NULL, NULL, 0, NULL),
(-1, 6, '02', 1, NULL,     @nvCuong, NULL,      'POS', 'DINE_IN',           N'Bàn 04',  NULL,    20,  10,     0, 0, 'CASH',        'UNPAID',   'CANCELLED', N'Khách có việc gấp hủy đơn nháp tại quầy', NULL, NULL, NULL, @kcOolongM, 2, NULL, NULL, 0, NULL),

-- Day 0 (Today - Open Shift CA<today>-01: 4 COMPLETED, 2 PENDING_CONFIRM, 1 PREPARING, 1 READY, 1 CANCELLED REFUND_PENDING)
( 0, 1, '01', 1, 'KH0001', @nvBinh,  NULL,      'POS', 'DINE_IN',           N'Bàn 03',  NULL,     8,  15,     0, 0, 'CASH',        'PAID', 'COMPLETED',       NULL, NULL, 5, N'Mở hàng buổi sáng cực ưng ý', @kcCpSuaM,  2, @tpTranChau, @kcCrois,    1, NULL),
( 0, 2, '01', 1, 'KH0002', @nvBinh,  @kmPos10,  'POS', 'TAKE_AWAY',         N'Thẻ #01', NULL,     9,  30, 10000, 0, 'CASH',        'PAID', 'COMPLETED',       NULL, NULL, NULL, NULL,                          @kcTraDaoL, 2, @tpThachDao, NULL,        0, NULL),
( 0, 3, '01', 1, 'KH0004', @nvBinh,  NULL,      'POS', 'DINE_IN',           N'Bàn 05',  NULL,    10,  10,     0, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED',       NULL, NULL, 5, N'Thanh toán QR nhanh gọn',      @kcCpMuoiM, 2, @tpPhoMai,   NULL,        0, NULL),
( 0, 4, '01', 1, 'KH0005', @nvBinh,  @kmWeb15,  'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-001',11,   0, 15000, 0, 'QR_TRANSFER', 'PAID', 'COMPLETED',       NULL, NULL, 5, N'Nhận đồ không phải chờ đợi',   @kcCaramelM,2, NULL,        @kcTiramisu, 1, NULL),
( 0, 5, '01', 1, 'KH0001', @nvBinh,  NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-002',12,  15,     0, 0, 'QR_TRANSFER', 'PAID', 'CANCELLED',       N'Quầy tạm hết topping trân châu trắng theo ghi chú', N'REFUND_PENDING: Hủy đơn đã thanh toán - Quầy tạm hết topping', NULL, NULL, @kcOolongM, 2, @tpTranChau, NULL, 0, NULL),
( 0, 6, '01', 1, 'KH0006', @nvBinh,  NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-003',13,  20,     0, 0, 'QR_TRANSFER', 'PAID', 'PREPARING',       NULL, NULL, NULL, NULL,                          @kcMatchaM, 2, @tpPhoMai,   NULL,        0, NULL),
( 0, 7, '01', 1, 'KH0001', @nvBinh,  NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-004',14,  10,     0, 0, 'QR_TRANSFER', 'PAID', 'READY',           NULL, NULL, NULL, NULL,                          @kcTraVaiL, 2, @tpThachDao, NULL,        0, NULL),
( 0, 8, '01', 0, 'KH0004', NULL,     @kmWeb15,  'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-005',15,  25, 15000, 0, 'QR_TRANSFER', 'PAID', 'PENDING_CONFIRM', NULL, NULL, NULL, NULL,                          @kcCpSuaM,  2, @tpEspresso, @kcCrois,    1, NULL),
( 0, 9, '01', 0, 'KH0002', NULL,     NULL,      'WEB', 'PICKUP_AT_COUNTER', NULL,       'PC-006',15,  45,     0, 0, 'QR_TRANSFER', 'PAID', 'PENDING_CONFIRM', NULL, NULL, NULL, NULL,                          @kcColdBrewM,2,NULL,        @kcTiramisu, 1, NULL);

DECLARE @i INT = 1, @maxI INT = (SELECT COUNT(*) FROM @Batch);
WHILE @i <= @maxI
BEGIN
    DECLARE @dayOff INT, @seq INT, @shiftSeq VARCHAR(2), @attachShift BIT;
    DECLARE @khMa VARCHAR(15), @nvId INT, @kmId INT, @kenh VARCHAR(15), @phucVu VARCHAR(20);
    DECLARE @ban NVARCHAR(30), @pc VARCHAR(12), @hVal INT, @mVal INT, @giamKm BIGINT, @diemSD INT;
    DECLARE @pttt VARCHAR(20), @ttTT VARCHAR(20), @ttDon VARCHAR(25), @lyDo NVARCHAR(300), @hoanTien NVARCHAR(300), @sao INT, @danhGia NVARCHAR(500);
    DECLARE @kc1 INT, @sl1 INT, @tp1 INT, @kc2 INT, @sl2 INT, @tp2 INT;

    SELECT @dayOff=dayOff, @seq=seq, @shiftSeq=shiftSeq, @attachShift=attachShift,
           @khMa=khMa, @nvId=nvId, @kmId=kmId, @kenh=kenh, @phucVu=phucVu, @ban=ban, @pc=pc,
           @hVal=hourVal, @mVal=minVal, @giamKm=giamKm, @diemSD=diemSD,
           @pttt=pttt, @ttTT=ttTT, @ttDon=ttDon, @lyDo=lyDo, @hoanTien=hoanTien, @sao=sao, @danhGia=danhGia,
           @kc1=kc1, @sl1=sl1, @tp1=tp1, @kc2=kc2, @sl2=sl2, @tp2=tp2
    FROM @Batch WHERE idx = @i;

    DECLARE @dDate DATE = DATEADD(DAY, @dayOff, @today);
    DECLARE @maDon VARCHAR(25) = 'DH' + FORMAT(@dDate, 'yyyyMMdd') + '-' + RIGHT('0000' + CAST(@seq AS VARCHAR(4)), 4);
    DECLARE @caCode VARCHAR(20) = 'CA' + FORMAT(@dDate, 'yyyyMMdd') + '-' + @shiftSeq;
    DECLARE @caId INT = CASE WHEN @attachShift = 1 THEN (SELECT id_ca_lam FROM dbo.PHIEN_CA_LAM_VIEC WHERE ma_ca_lam = @caCode) ELSE NULL END;
    DECLARE @khId INT = CASE WHEN @khMa IS NOT NULL THEN (SELECT id_khach_hang FROM dbo.KHACH_HANG WHERE ma_khach_hang = @khMa) ELSE NULL END;

    DECLARE @gia1 BIGINT = (SELECT gia_ban FROM dbo.KICH_CO_SAN_PHAM WHERE id_kich_co_sp = @kc1);
    DECLARE @tpGia1 BIGINT = CASE WHEN @tp1 IS NOT NULL THEN (SELECT gia_topping FROM dbo.TOPPING WHERE id_topping = @tp1) ELSE 0 END;
    DECLARE @gia2 BIGINT = CASE WHEN @kc2 IS NOT NULL AND @sl2 > 0 THEN (SELECT gia_ban FROM dbo.KICH_CO_SAN_PHAM WHERE id_kich_co_sp = @kc2) ELSE 0 END;
    DECLARE @tpGia2 BIGINT = CASE WHEN @tp2 IS NOT NULL AND @sl2 > 0 THEN (SELECT gia_topping FROM dbo.TOPPING WHERE id_topping = @tp2) ELSE 0 END;

    DECLARE @tongMon BIGINT = (@sl1 * (@gia1 + @tpGia1)) + (@sl2 * (@gia2 + @tpGia2));
    DECLARE @effKm BIGINT = CASE WHEN @giamKm > @tongMon THEN @tongMon ELSE @giamKm END;
    DECLARE @afterKm BIGINT = @tongMon - @effKm;
    DECLARE @giamDiem BIGINT = CASE WHEN (@diemSD * 1000) > @afterKm THEN @afterKm ELSE (@diemSD * 1000) END;
    DECLARE @tongPay BIGINT = @afterKm - @giamDiem;
    DECLARE @diemCong INT = CASE WHEN @ttDon = 'COMPLETED' AND @khId IS NOT NULL THEN CAST(@tongPay / 10000 AS INT) ELSE 0 END;
    DECLARE @ngayTao DATETIME2 = DATEADD(MINUTE, @mVal, DATEADD(HOUR, @hVal, CAST(@dDate AS DATETIME2)));
    DECLARE @gioHen DATETIME2 = CASE WHEN @kenh = 'WEB' THEN DATEADD(MINUTE, 25, @ngayTao) ELSE NULL END;
    DECLARE @tienKhach BIGINT = CASE WHEN @pttt = 'CASH' AND @ttTT IN ('PAID','REFUNDED') THEN ((@tongPay + 49999) / 50000) * 50000
                                     WHEN @pttt = 'QR_TRANSFER' AND @ttTT IN ('PAID','REFUNDED') THEN @tongPay ELSE NULL END;
    DECLARE @tienThoi BIGINT = CASE WHEN @pttt = 'CASH' AND @tienKhach IS NOT NULL THEN @tienKhach - @tongPay
                                    WHEN @pttt = 'QR_TRANSFER' AND @tienKhach IS NOT NULL THEN 0 ELSE NULL END;

    INSERT INTO dbo.DON_HANG (
        ma_don_hang, id_khach_hang, id_nhan_vien, id_ca_lam, id_khuyen_mai,
        kenh_ban, hinh_thuc_phuc_vu, so_ban_the_rung, gio_hen_lay, ma_nhan_do,
        tong_tien_mon, tien_giam_voucher, diem_su_dung, tien_giam_diem, tong_thanh_toan, diem_cong_them,
        phuong_thuc_tt, tien_khach_dua, tien_thoi_lai, trang_thai_tt, trang_thai_don,
        ly_do_huy, ghi_chu_hoan_tien, so_sao_danh_gia, noi_dung_danh_gia, ngay_tao
    ) VALUES (
        @maDon, @khId, @nvId, @caId, @kmId,
        @kenh, @phucVu, @ban, @gioHen, @pc,
        @tongMon, @effKm, @diemSD, @giamDiem, @tongPay, @diemCong,
        @pttt, @tienKhach, @tienThoi, @ttTT, @ttDon,
        @lyDo, @hoanTien, @sao, @danhGia, @ngayTao
    );

    DECLARE @newOrderId BIGINT = SCOPE_IDENTITY();
    INSERT INTO dbo.CHI_TIET_DON_HANG (id_don_hang, id_kich_co_sp, so_luong, don_gia_chot, tong_tien_topping, muc_duong, muc_da, ghi_chu_pha_che)
    VALUES (@newOrderId, @kc1, @sl1, @gia1, @tpGia1, N'70%', N'100%', N'Pha chuẩn vị');
    DECLARE @ct1 BIGINT = SCOPE_IDENTITY();
    IF @tp1 IS NOT NULL AND @tpGia1 > 0
        INSERT INTO dbo.CHI_TIET_TOPPING (id_ct_don_hang, id_topping, so_luong, don_gia_chot) VALUES (@ct1, @tp1, 1, @tpGia1);

    IF @kc2 IS NOT NULL AND @sl2 > 0
    BEGIN
        INSERT INTO dbo.CHI_TIET_DON_HANG (id_don_hang, id_kich_co_sp, so_luong, don_gia_chot, tong_tien_topping, muc_duong, muc_da, ghi_chu_pha_che)
        VALUES (@newOrderId, @kc2, @sl2, @gia2, @tpGia2, N'100%', N'70%', NULL);
        DECLARE @ct2 BIGINT = SCOPE_IDENTITY();
        IF @tp2 IS NOT NULL AND @tpGia2 > 0
            INSERT INTO dbo.CHI_TIET_TOPPING (id_ct_don_hang, id_topping, so_luong, don_gia_chot) VALUES (@ct2, @tp2, 1, @tpGia2);
    END

    SET @i = @i + 1;
END
GO

-- =============================================================================
-- 13. DONG BO SO LIEU TOAN HOC CA LAM VIEC & LUOT DUNG VOUCHER
-- =============================================================================
DECLARE @today DATE = CAST(SYSDATETIME() AS DATE);
UPDATE ca
SET tong_tien_mat_ht = ISNULL((
        SELECT SUM(d.tong_thanh_toan)
        FROM dbo.DON_HANG d
        WHERE d.id_ca_lam = ca.id_ca_lam AND d.trang_thai_tt = 'PAID' AND d.phuong_thuc_tt = 'CASH'
    ), 0),
    tong_tien_qr_ht = ISNULL((
        SELECT SUM(d.tong_thanh_toan)
        FROM dbo.DON_HANG d
        WHERE d.id_ca_lam = ca.id_ca_lam AND d.trang_thai_tt = 'PAID' AND d.phuong_thuc_tt = 'QR_TRANSFER'
    ), 0)
FROM dbo.PHIEN_CA_LAM_VIEC ca;

DECLARE @surplusShift VARCHAR(20) = 'CA' + FORMAT(DATEADD(DAY, -2, @today), 'yyyyMMdd') + '-02';
UPDATE dbo.PHIEN_CA_LAM_VIEC
SET tien_mat_thuc_te = tien_dau_ca + tong_tien_mat_ht + CASE WHEN ma_ca_lam = @surplusShift THEN 10000 ELSE 0 END
WHERE trang_thai = 'CLOSED';

UPDATE km
SET so_luot_da_dung = ISNULL((
    SELECT COUNT(*) FROM dbo.DON_HANG d WHERE d.id_khuyen_mai = km.id_khuyen_mai AND d.trang_thai_don <> 'CANCELLED'
), 0)
FROM dbo.KHUYEN_MAI km;
GO

-- =============================================================================
-- 14. NHAT_KY_HE_THONG (Audit Logs khop chinh xac ca & nhan vien huy/hoan tien)
-- =============================================================================
DECLARE @today DATE = CAST(SYSDATETIME() AS DATE);
DECLARE @nvAn    INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0001');
DECLARE @nvBinh  INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0002');
DECLARE @nvCuong INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0003');
DECLARE @nvMai   INT = (SELECT id_nhan_vien FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = 'NV0005');

DECLARE @caD1CCode VARCHAR(20) = 'CA' + FORMAT(DATEADD(DAY, -1, @today), 'yyyyMMdd') + '-02';
DECLARE @caD1CId INT = (SELECT id_ca_lam FROM dbo.PHIEN_CA_LAM_VIEC WHERE ma_ca_lam = @caD1CCode);
DECLARE @caTodayCode VARCHAR(20) = 'CA' + FORMAT(@today, 'yyyyMMdd') + '-01';
DECLARE @caTodayId INT = (SELECT id_ca_lam FROM dbo.PHIEN_CA_LAM_VIEC WHERE ma_ca_lam = @caTodayCode);

DECLARE @dhD1Refund VARCHAR(25) = 'DH' + FORMAT(DATEADD(DAY, -1, @today), 'yyyyMMdd') + '-0005';
DECLARE @dhD1Cancel VARCHAR(25) = 'DH' + FORMAT(DATEADD(DAY, -1, @today), 'yyyyMMdd') + '-0006';
DECLARE @dhT0Pos1   VARCHAR(25) = 'DH' + FORMAT(@today, 'yyyyMMdd') + '-0001';
DECLARE @dhT0Cancel VARCHAR(25) = 'DH' + FORMAT(@today, 'yyyyMMdd') + '-0005';
DECLARE @dhT0Prep   VARCHAR(25) = 'DH' + FORMAT(@today, 'yyyyMMdd') + '-0006';
DECLARE @dhT0Ready  VARCHAR(25) = 'DH' + FORMAT(@today, 'yyyyMMdd') + '-0007';

INSERT INTO dbo.NHAT_KY_HE_THONG (id_nhan_vien, loai_hanh_dong, bang_tac_dong, ma_ban_ghi, du_lieu_cu, du_lieu_moi, dia_chi_ip, thoi_gian) VALUES
(@nvAn,    'CREATE_PRODUCT',    'SAN_PHAM',          'SP0001', NULL, N'{"ten_san_pham":"Cà phê sữa đá","trang_thai":"AVAILABLE"}', '127.0.0.1', DATEADD(DAY, -6, SYSDATETIME())),
(@nvAn,    'CREATE_VOUCHER',    'KHUYEN_MAI',        'WEB15K', NULL, N'{"gia_tri_giam":15000,"trang_thai":"ACTIVE"}', '127.0.0.1', DATEADD(DAY, -6, SYSDATETIME())),
(@nvBinh,  'OPEN_SHIFT',        'PHIEN_CA_LAM_VIEC', 'CA' + FORMAT(DATEADD(DAY, -6, @today), 'yyyyMMdd') + '-01', NULL, N'{"tien_dau_ca":1000000,"trang_thai":"OPEN"}', '127.0.0.1', DATEADD(HOUR, 7, CAST(DATEADD(DAY, -6, @today) AS DATETIME2))),
(@nvAn,    'LOCK_STAFF',        'NHAN_VIEN',         'NV0008', N'{"dang_hoat_dong":true}', N'{"dang_hoat_dong":false}', '127.0.0.1', DATEADD(DAY, -3, SYSDATETIME())),
(@nvMai,   'CLOSE_SHIFT',       'PHIEN_CA_LAM_VIEC', 'CA' + FORMAT(DATEADD(DAY, -2, @today), 'yyyyMMdd') + '-02', N'{"trang_thai":"OPEN"}', N'{"trang_thai":"CLOSED","ghi_chu":"Khách gửi thừa tiền lẻ cuối ca (+10.000đ)"}', '127.0.0.1', DATEADD(HOUR, 22, CAST(DATEADD(DAY, -2, @today) AS DATETIME2))),
(@nvAn,    'ADMIN_CANCEL_BILL', 'DON_HANG',          @dhD1Refund, N'{"trang_thai_don":"COMPLETED","trang_thai_tt":"PAID","id_ca_lam":' + CAST(@caD1CId AS VARCHAR(10)) + N'}', N'{"trang_thai_don":"CANCELLED","ly_do_huy":"Khách đổi ý sau khi thanh toán nhầm món","ghi_chu_hoan_tien":"REFUND_PENDING: Chờ hoàn tiền sau hủy đơn","nhan_vien_huy":"Nguyễn Văn An (NV0001)","id_ca_huy":' + CAST(@caD1CId AS VARCHAR(10)) + N',"ma_ca_huy":"' + @caD1CCode + N'"}', '127.0.0.1', DATEADD(MINUTE, 25, DATEADD(HOUR, 18, CAST(DATEADD(DAY, -1, @today) AS DATETIME2)))),
(@nvAn,    'CONFIRM_REFUND',    'DON_HANG',          @dhD1Refund, N'{"trang_thai_tt":"PAID","ghi_chu_hoan_tien":"REFUND_PENDING: Chờ hoàn tiền sau hủy đơn","id_ca_lam":' + CAST(@caD1CId AS VARCHAR(10)) + N'}', N'{"trang_thai_tt":"REFUNDED","phuong_thuc_tt":"CASH","ghi_chu_hoan_tien":"REFUNDED: Đã hoàn tiền mặt cho khách (Khách đổi ý sau khi thanh toán nhầm món) | Không trừ ca cũ đã chốt","nguoi_hoan_tien":"Nguyễn Văn An (NV0001)","id_ca_hoan_tien":' + CAST(@caD1CId AS VARCHAR(10)) + N',"ma_ca_hoan_tien":"' + @caD1CCode + N'"}', '127.0.0.1', DATEADD(MINUTE, 30, DATEADD(HOUR, 18, CAST(DATEADD(DAY, -1, @today) AS DATETIME2)))),
(@nvCuong, 'CANCEL_POS_BILL',   'DON_HANG',          @dhD1Cancel, N'{"trang_thai_don":"PREPARING","trang_thai_tt":"UNPAID","id_ca_lam":' + CAST(@caD1CId AS VARCHAR(10)) + N'}', N'{"trang_thai_don":"CANCELLED","ly_do_huy":"Khách có việc gấp hủy đơn nháp tại quầy","ghi_chu_hoan_tien":"","nhan_vien_huy":"Lê Mạnh Cường (NV0003)","id_ca_huy":' + CAST(@caD1CId AS VARCHAR(10)) + N',"ma_ca_huy":"' + @caD1CCode + N'"}', '127.0.0.1', DATEADD(MINUTE, 15, DATEADD(HOUR, 20, CAST(DATEADD(DAY, -1, @today) AS DATETIME2)))),
(@nvBinh,  'OPEN_SHIFT',        'PHIEN_CA_LAM_VIEC', @caTodayCode, NULL, N'{"tien_dau_ca":1000000,"trang_thai":"OPEN"}', '127.0.0.1', DATEADD(HOUR, 7, CAST(@today AS DATETIME2))),
(@nvBinh,  'CHECKOUT_POS_BILL', 'DON_HANG',          @dhT0Pos1,   NULL, N'{"tong_thanh_toan":122000,"phuong_thuc":"CASH"}', '127.0.0.1', DATEADD(MINUTE, 16, DATEADD(HOUR, 8, CAST(@today AS DATETIME2)))),
(@nvBinh,  'CANCEL_WEB_ORDER',  'DON_HANG',          @dhT0Cancel, N'{"trang_thai_don":"PREPARING","trang_thai_tt":"PAID","id_ca_lam":' + CAST(@caTodayId AS VARCHAR(10)) + N'}', N'{"trang_thai_don":"CANCELLED","ly_do_huy":"Quầy tạm hết topping trân châu trắng theo ghi chú","ghi_chu_hoan_tien":"REFUND_PENDING: Hủy đơn đã thanh toán - Quầy tạm hết topping","nhan_vien_huy":"Trần Thị Bình (NV0002)","id_ca_huy":' + CAST(@caTodayId AS VARCHAR(10)) + N',"ma_ca_huy":"' + @caTodayCode + N'"}', '127.0.0.1', DATEADD(MINUTE, 22, DATEADD(HOUR, 12, CAST(@today AS DATETIME2)))),
(@nvBinh,  'CONFIRM_WEB_ORDER', 'DON_HANG',          @dhT0Prep,   N'{"trang_thai_don":"PENDING_CONFIRM"}', N'{"trang_thai_don":"PREPARING","trang_thai_tt":"PAID"}', '127.0.0.1', DATEADD(MINUTE, 21, DATEADD(HOUR, 13, CAST(@today AS DATETIME2)))),
(@nvBinh,  'READY_WEB_ORDER',   'DON_HANG',          @dhT0Ready,  N'{"trang_thai_don":"PREPARING"}', N'{"trang_thai_don":"READY"}', '127.0.0.1', DATEADD(MINUTE, 18, DATEADD(HOUR, 14, CAST(@today AS DATETIME2))));
GO
