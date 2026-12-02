-- Phụ thuộc: 001_bang_nen.sql đến 008_kho_va_phat_sinh.sql.
-- UC14–16, UC22; BR14–15, BR31–33, BR37.
-- Giao dịch lập và chốt hóa đơn đối chiếu giá, số đêm, bản xác nhận gói,
-- phát sinh cùng chặng và bảo vệ các dòng hóa đơn đã chốt.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50009, N'Migration 009 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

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

    CREATE TABLE dbo.HOA_DON_PHONG
    (
        ma_hoa_don_phong int IDENTITY(1, 1) NOT NULL,
        ma_chang int NOT NULL,
        trang_thai varchar(20) NOT NULL CONSTRAINT DF_HOA_DON_PHONG_trang_thai DEFAULT ('NHAP'),
        luc_lap datetime2(0) NOT NULL,
        ma_nv_chot int NULL,
        luc_chot datetime2(0) NULL,
        CONSTRAINT PK_HOA_DON_PHONG PRIMARY KEY (ma_hoa_don_phong),
        CONSTRAINT UQ_HOA_DON_PHONG_ma_chang UNIQUE (ma_chang),
        CONSTRAINT FK_HOA_DON_PHONG_CHANG FOREIGN KEY (ma_chang)
            REFERENCES dbo.CHANG_LUU_TRU (ma_chang) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_HOA_DON_PHONG_NV_CHOT FOREIGN KEY (ma_nv_chot)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_HOA_DON_PHONG_chot CHECK
        (
            (trang_thai = 'NHAP' AND ma_nv_chot IS NULL AND luc_chot IS NULL)
            OR (trang_thai = 'DA_CHOT' AND ma_nv_chot IS NOT NULL
                AND luc_chot IS NOT NULL AND luc_chot >= luc_lap)
        )
    );

    CREATE TABLE dbo.CHI_TIET_HOA_DON_PHONG
    (
        ma_dong_hd int IDENTITY(1, 1) NOT NULL,
        ma_hoa_don_phong int NOT NULL,
        loai_dong varchar(20) NOT NULL,
        dien_giai nvarchar(500) NOT NULL,
        so_luong decimal(12, 3) NOT NULL,
        don_gia decimal(19, 0) NOT NULL,
        ma_phat_sinh int NULL,
        ma_xac_nhan_goi int NULL,
        CONSTRAINT PK_CHI_TIET_HOA_DON_PHONG PRIMARY KEY (ma_dong_hd),
        CONSTRAINT FK_CHI_TIET_HOA_DON_PHONG_HOA_DON FOREIGN KEY (ma_hoa_don_phong)
            REFERENCES dbo.HOA_DON_PHONG (ma_hoa_don_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH FOREIGN KEY (ma_phat_sinh)
            REFERENCES dbo.PHAT_SINH_CHANG (ma_phat_sinh) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI FOREIGN KEY (ma_xac_nhan_goi)
            REFERENCES dbo.XAC_NHAN_DON (ma_xac_nhan) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_CHI_TIET_HOA_DON_PHONG_gia_va_so_luong CHECK (so_luong > 0 AND don_gia >= 0),
        CONSTRAINT CK_CHI_TIET_HOA_DON_PHONG_nguon CHECK
        (
            (loai_dong = 'TIEN_PHONG_DEM' AND ma_phat_sinh IS NULL AND ma_xac_nhan_goi IS NULL
                AND so_luong = FLOOR(so_luong))
            OR (loai_dong = 'TIEN_GOI' AND ma_phat_sinh IS NULL AND ma_xac_nhan_goi IS NOT NULL
                AND so_luong = 1)
            OR (loai_dong = 'PHI_PHAT_SINH' AND ma_phat_sinh IS NOT NULL AND ma_xac_nhan_goi IS NULL)
        )
    );

    CREATE UNIQUE INDEX UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem
        ON dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong) WHERE loai_dong = 'TIEN_PHONG_DEM';
    CREATE UNIQUE INDEX UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi
        ON dbo.CHI_TIET_HOA_DON_PHONG (ma_xac_nhan_goi) WHERE ma_xac_nhan_goi IS NOT NULL;
    CREATE UNIQUE INDEX UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh
        ON dbo.CHI_TIET_HOA_DON_PHONG (ma_phat_sinh) WHERE ma_phat_sinh IS NOT NULL;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
