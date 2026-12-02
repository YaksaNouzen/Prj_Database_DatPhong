-- Phụ thuộc: 001_bang_nen.sql đến 009_hoa_don_phong.sql.
-- UC15–16, UC22; BR16–17, BR32, BR34.
-- Giao dịch quyết toán kiểm tra cùng lượt, có ít nhất một hóa đơn phòng,
-- tổng phân bổ so với tiền đã nhận và số còn nợ, dưới khóa lượt lưu trú.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50010, N'Migration 010 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.HOA_DON_TONG
    (
        ma_hoa_don_tong int IDENTITY(1, 1) NOT NULL,
        ma_luot int NOT NULL,
        ma_giao_dich_thanh_toan varchar(100) NOT NULL,
        luc_thanh_toan datetime2(0) NOT NULL,
        ma_nv_lap int NOT NULL,
        CONSTRAINT PK_HOA_DON_TONG PRIMARY KEY (ma_hoa_don_tong),
        CONSTRAINT UQ_HOA_DON_TONG_giao_dich UNIQUE (ma_giao_dich_thanh_toan),
        CONSTRAINT FK_HOA_DON_TONG_LUOT FOREIGN KEY (ma_luot)
            REFERENCES dbo.LUOT_LUU_TRU (ma_luot) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_HOA_DON_TONG_NV_LAP FOREIGN KEY (ma_nv_lap)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_HOA_DON_TONG_giao_dich CHECK (LEN(ma_giao_dich_thanh_toan) > 0)
    );

    CREATE TABLE dbo.CHI_TIET_HOA_DON_TONG
    (
        ma_hoa_don_tong int NOT NULL,
        ma_hoa_don_phong int NOT NULL,
        CONSTRAINT PK_CHI_TIET_HOA_DON_TONG PRIMARY KEY (ma_hoa_don_tong, ma_hoa_don_phong),
        CONSTRAINT FK_CHI_TIET_HOA_DON_TONG_HOA_DON_TONG FOREIGN KEY (ma_hoa_don_tong)
            REFERENCES dbo.HOA_DON_TONG (ma_hoa_don_tong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_CHI_TIET_HOA_DON_TONG_HOA_DON_PHONG FOREIGN KEY (ma_hoa_don_phong)
            REFERENCES dbo.HOA_DON_PHONG (ma_hoa_don_phong) ON DELETE NO ACTION ON UPDATE NO ACTION
    );

    CREATE TABLE dbo.KHOAN_THU
    (
        ma_khoan_thu int IDENTITY(1, 1) NOT NULL,
        ma_luot int NOT NULL,
        ma_giao_dich_thu varchar(100) NOT NULL,
        loai_thu varchar(24) NOT NULL,
        so_tien_thu decimal(19, 0) NOT NULL,
        phuong_thuc varchar(24) NOT NULL,
        luc_thu datetime2(0) NOT NULL,
        ma_nv_thu int NOT NULL,
        ten_ben_tra nvarchar(150) NULL,
        CONSTRAINT PK_KHOAN_THU PRIMARY KEY (ma_khoan_thu),
        CONSTRAINT UQ_KHOAN_THU_giao_dich UNIQUE (ma_giao_dich_thu),
        CONSTRAINT FK_KHOAN_THU_LUOT FOREIGN KEY (ma_luot)
            REFERENCES dbo.LUOT_LUU_TRU (ma_luot) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_KHOAN_THU_NV_THU FOREIGN KEY (ma_nv_thu)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_KHOAN_THU_giao_dich CHECK (LEN(ma_giao_dich_thu) > 0),
        CONSTRAINT CK_KHOAN_THU_loai CHECK (loai_thu IN ('TRA_TRUOC', 'THU_KHI_THANH_TOAN')),
        CONSTRAINT CK_KHOAN_THU_so_tien CHECK (so_tien_thu > 0)
    );

    CREATE TABLE dbo.PHAN_BO_THU
    (
        ma_khoan_thu int NOT NULL,
        ma_hoa_don_tong int NOT NULL,
        ma_hoa_don_phong int NOT NULL,
        so_tien_phan_bo decimal(19, 0) NOT NULL,
        CONSTRAINT PK_PHAN_BO_THU PRIMARY KEY (ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong),
        CONSTRAINT FK_PHAN_BO_THU_KHOAN_THU FOREIGN KEY (ma_khoan_thu)
            REFERENCES dbo.KHOAN_THU (ma_khoan_thu) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG FOREIGN KEY (ma_hoa_don_tong, ma_hoa_don_phong)
            REFERENCES dbo.CHI_TIET_HOA_DON_TONG (ma_hoa_don_tong, ma_hoa_don_phong)
            ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_PHAN_BO_THU_so_tien CHECK (so_tien_phan_bo > 0)
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
