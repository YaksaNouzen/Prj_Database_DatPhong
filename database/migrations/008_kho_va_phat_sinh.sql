-- Phụ thuộc: 001_bang_nen.sql đến 007_lien_he_va_phan_hoi.sql.
-- UC12–13, UC17; BR12–15, BR37, BR40.
-- Giao dịch ghi sổ đối chiếu chi tiết và cập nhật tồn. Giao dịch ghi phát sinh
-- kiểm tra chứng từ xuất đã ghi sổ, số lượng, thời điểm dùng và hạn mức gói.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50008, N'Migration 008 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.VAT_TU
    (
        ma_vat_tu int IDENTITY(1, 1) NOT NULL,
        ten_vat_tu nvarchar(150) NOT NULL,
        don_vi_tinh nvarchar(30) NOT NULL,
        co_tinh_phi bit NOT NULL,
        gia_ban_hien_hanh decimal(19, 0) NULL,
        so_luong_ton decimal(12, 3) NOT NULL CONSTRAINT DF_VAT_TU_so_luong_ton DEFAULT (0),
        trang_thai varchar(24) NOT NULL,
        CONSTRAINT PK_VAT_TU PRIMARY KEY (ma_vat_tu),
        CONSTRAINT CK_VAT_TU_gia CHECK (gia_ban_hien_hanh IS NULL OR gia_ban_hien_hanh >= 0),
        CONSTRAINT CK_VAT_TU_gia_khi_tinh_phi CHECK (co_tinh_phi = 0 OR gia_ban_hien_hanh IS NOT NULL),
        CONSTRAINT CK_VAT_TU_so_luong_ton CHECK (so_luong_ton >= 0)
    );

    CREATE TABLE dbo.CHUNG_TU_KHO
    (
        ma_chung_tu int IDENTITY(1, 1) NOT NULL,
        loai_chung_tu varchar(12) NOT NULL,
        ly_do nvarchar(1000) NOT NULL,
        ma_nv_lap int NOT NULL,
        luc_lap datetime2(0) NOT NULL,
        trang_thai varchar(24) NOT NULL,
        luc_ghi_so datetime2(0) NULL,
        CONSTRAINT PK_CHUNG_TU_KHO PRIMARY KEY (ma_chung_tu),
        CONSTRAINT FK_CHUNG_TU_KHO_NHAN_VIEN FOREIGN KEY (ma_nv_lap)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_CHUNG_TU_KHO_loai CHECK (loai_chung_tu IN ('NHAP', 'XUAT')),
        CONSTRAINT CK_CHUNG_TU_KHO_ly_do CHECK (LEN(ly_do) > 0),
        CONSTRAINT CK_CHUNG_TU_KHO_ghi_so CHECK
        (
            (trang_thai <> 'DA_GHI_SO' OR luc_ghi_so IS NOT NULL)
            AND (luc_ghi_so IS NULL OR luc_ghi_so >= luc_lap)
        )
    );

    CREATE TABLE dbo.CHI_TIET_CHUNG_TU_KHO
    (
        ma_dong_kho int IDENTITY(1, 1) NOT NULL,
        ma_chung_tu int NOT NULL,
        ma_vat_tu int NOT NULL,
        so_luong decimal(12, 3) NOT NULL,
        CONSTRAINT PK_CHI_TIET_CHUNG_TU_KHO PRIMARY KEY (ma_dong_kho),
        CONSTRAINT FK_CHI_TIET_CHUNG_TU_KHO_CHUNG_TU FOREIGN KEY (ma_chung_tu)
            REFERENCES dbo.CHUNG_TU_KHO (ma_chung_tu) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_CHI_TIET_CHUNG_TU_KHO_VAT_TU FOREIGN KEY (ma_vat_tu)
            REFERENCES dbo.VAT_TU (ma_vat_tu) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_CHI_TIET_CHUNG_TU_KHO_so_luong CHECK (so_luong > 0)
    );

    CREATE TABLE dbo.PHAT_SINH_CHANG
    (
        ma_phat_sinh int IDENTITY(1, 1) NOT NULL,
        ma_chang int NOT NULL,
        ma_dich_vu int NULL,
        ma_dong_kho int NULL,
        so_luong decimal(12, 3) NOT NULL,
        don_gia_ap_dung decimal(19, 0) NOT NULL,
        thuoc_goi bit NOT NULL,
        tinh_phi bit NOT NULL,
        thoi_diem_su_dung datetime2(0) NOT NULL,
        ma_nv_ghi_nhan int NOT NULL,
        trang_thai varchar(24) NOT NULL,
        luc_xac_nhan datetime2(0) NULL,
        CONSTRAINT PK_PHAT_SINH_CHANG PRIMARY KEY (ma_phat_sinh),
        CONSTRAINT FK_PHAT_SINH_CHANG_CHANG FOREIGN KEY (ma_chang)
            REFERENCES dbo.CHANG_LUU_TRU (ma_chang) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAT_SINH_CHANG_DICH_VU FOREIGN KEY (ma_dich_vu)
            REFERENCES dbo.DICH_VU (ma_dich_vu) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAT_SINH_CHANG_DONG_KHO FOREIGN KEY (ma_dong_kho)
            REFERENCES dbo.CHI_TIET_CHUNG_TU_KHO (ma_dong_kho) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAT_SINH_CHANG_NHAN_VIEN FOREIGN KEY (ma_nv_ghi_nhan)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_PHAT_SINH_CHANG_nguon CHECK
        (
            (ma_dich_vu IS NOT NULL AND ma_dong_kho IS NULL)
            OR (ma_dich_vu IS NULL AND ma_dong_kho IS NOT NULL)
        ),
        CONSTRAINT CK_PHAT_SINH_CHANG_gia_va_so_luong CHECK (so_luong > 0 AND don_gia_ap_dung >= 0),
        CONSTRAINT CK_PHAT_SINH_CHANG_quyen_loi_goi CHECK
            (thuoc_goi = 0 OR (ma_dich_vu IS NOT NULL AND tinh_phi = 0)),
        CONSTRAINT CK_PHAT_SINH_CHANG_xac_nhan CHECK
        (
            (trang_thai <> 'DA_XAC_NHAN' OR luc_xac_nhan IS NOT NULL)
            AND (luc_xac_nhan IS NULL OR luc_xac_nhan >= thoi_diem_su_dung)
        )
    );

    CREATE UNIQUE INDEX UX_PHAT_SINH_CHANG_ma_dong_kho
        ON dbo.PHAT_SINH_CHANG (ma_dong_kho) WHERE ma_dong_kho IS NOT NULL;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
