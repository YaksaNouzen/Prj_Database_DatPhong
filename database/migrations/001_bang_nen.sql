-- Phụ thuộc: database/00_create_database.sql.
-- UC01, UC02, UC17; BR01, BR18, BR19, BR41.
-- BR41 cần các bảng lịch và kiểm tra trong giao dịch đổi hạng phòng.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50001, N'Migration 001 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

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

    CREATE TABLE dbo.KHACH_HANG
    (
        ma_khach int IDENTITY(1, 1) NOT NULL,
        ho_ten nvarchar(150) NOT NULL,
        so_dien_thoai varchar(20) NOT NULL,
        email nvarchar(254) NULL,
        so_giay_to nvarchar(50) NULL,
        sql_login sysname NULL,
        trang_thai varchar(20) NOT NULL,
        CONSTRAINT PK_KHACH_HANG PRIMARY KEY (ma_khach),
        CONSTRAINT UQ_KHACH_HANG_so_dien_thoai UNIQUE (so_dien_thoai),
        CONSTRAINT CK_KHACH_HANG_trang_thai CHECK (trang_thai IN ('HOAT_DONG', 'VO_HIEU'))
    );

    CREATE UNIQUE INDEX UX_KHACH_HANG_email
        ON dbo.KHACH_HANG (email) WHERE email IS NOT NULL;
    CREATE UNIQUE INDEX UX_KHACH_HANG_so_giay_to
        ON dbo.KHACH_HANG (so_giay_to) WHERE so_giay_to IS NOT NULL;
    CREATE UNIQUE INDEX UX_KHACH_HANG_sql_login
        ON dbo.KHACH_HANG (sql_login) WHERE sql_login IS NOT NULL;

    CREATE TABLE dbo.NHAN_VIEN
    (
        ma_nhan_vien int IDENTITY(1, 1) NOT NULL,
        ho_ten nvarchar(150) NOT NULL,
        sql_login sysname NULL,
        trang_thai varchar(20) NOT NULL,
        CONSTRAINT PK_NHAN_VIEN PRIMARY KEY (ma_nhan_vien),
        CONSTRAINT CK_NHAN_VIEN_trang_thai CHECK (trang_thai IN ('HOAT_DONG', 'VO_HIEU'))
    );

    CREATE UNIQUE INDEX UX_NHAN_VIEN_sql_login
        ON dbo.NHAN_VIEN (sql_login) WHERE sql_login IS NOT NULL;

    CREATE TABLE dbo.HANG_PHONG
    (
        ma_hang int IDENTITY(1, 1) NOT NULL,
        ten_hang nvarchar(100) NOT NULL,
        mo_ta nvarchar(500) NULL,
        trang_thai varchar(20) NOT NULL,
        CONSTRAINT PK_HANG_PHONG PRIMARY KEY (ma_hang),
        CONSTRAINT CK_HANG_PHONG_trang_thai CHECK (trang_thai IN ('MO_BAN', 'NGUNG_BAN'))
    );

    CREATE TABLE dbo.PHONG
    (
        ma_phong int IDENTITY(1, 1) NOT NULL,
        so_phong nvarchar(20) NOT NULL,
        ma_hang int NOT NULL,
        trang_thai_kinh_doanh varchar(20) NOT NULL,
        CONSTRAINT PK_PHONG PRIMARY KEY (ma_phong),
        CONSTRAINT UQ_PHONG_so_phong UNIQUE (so_phong),
        CONSTRAINT FK_PHONG_HANG_PHONG FOREIGN KEY (ma_hang)
            REFERENCES dbo.HANG_PHONG (ma_hang) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_PHONG_trang_thai_kinh_doanh
            CHECK (trang_thai_kinh_doanh IN ('DANG_KINH_DOANH', 'NGUNG_KINH_DOANH'))
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
