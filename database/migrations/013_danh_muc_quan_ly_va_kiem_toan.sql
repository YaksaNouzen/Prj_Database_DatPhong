-- Phụ thuộc: 001_bang_nen.sql. Chạy sau migration 012 theo thứ tự triển khai.
-- UC17–20, UC26; BR19, BR22, BR33, BR36, BR38, BR40–41.
-- Kiểm tra trùng khoảng hiệu lực của giá và phân công trong giao dịch ghi.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50013, N'Migration 013 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.LICH_NGAY_LE
    (
        ngay_le date NOT NULL,
        ten_dip_le nvarchar(150) NOT NULL,
        nguon_lich nvarchar(250) NOT NULL,
        ma_nv_xac_nhan int NOT NULL,
        luc_xac_nhan datetime2(0) NOT NULL,
        CONSTRAINT PK_LICH_NGAY_LE PRIMARY KEY (ngay_le),
        CONSTRAINT FK_LICH_NGAY_LE_NV_XAC_NHAN FOREIGN KEY (ma_nv_xac_nhan)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION
    );

    CREATE TABLE dbo.BANG_GIA_PHONG
    (
        ma_gia int IDENTITY(1, 1) NOT NULL,
        ma_hang int NOT NULL,
        loai_dem varchar(12) NOT NULL,
        tu_ngay date NOT NULL,
        den_ngay date NULL,
        don_gia decimal(19, 0) NOT NULL,
        ma_nv_cap_nhat int NOT NULL,
        luc_cap_nhat datetime2(0) NOT NULL,
        CONSTRAINT PK_BANG_GIA_PHONG PRIMARY KEY (ma_gia),
        CONSTRAINT UQ_BANG_GIA_PHONG_hang_loai_tu UNIQUE (ma_hang, loai_dem, tu_ngay),
        CONSTRAINT FK_BANG_GIA_PHONG_HANG FOREIGN KEY (ma_hang)
            REFERENCES dbo.HANG_PHONG (ma_hang) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_BANG_GIA_PHONG_NV_CAP_NHAT FOREIGN KEY (ma_nv_cap_nhat)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_BANG_GIA_PHONG_loai_dem CHECK (loai_dem IN ('THUONG', 'LE')),
        CONSTRAINT CK_BANG_GIA_PHONG_hieu_luc CHECK (den_ngay IS NULL OR den_ngay > tu_ngay),
        CONSTRAINT CK_BANG_GIA_PHONG_don_gia CHECK (don_gia >= 0)
    );

    CREATE TABLE dbo.BO_PHAN
    (
        ma_bo_phan int IDENTITY(1, 1) NOT NULL,
        ten_bo_phan nvarchar(100) NOT NULL,
        trang_thai varchar(24) NOT NULL,
        CONSTRAINT PK_BO_PHAN PRIMARY KEY (ma_bo_phan)
    );

    CREATE TABLE dbo.VAI_TRO
    (
        ma_vai_tro int IDENTITY(1, 1) NOT NULL,
        ten_vai_tro nvarchar(100) NOT NULL,
        mo_ta nvarchar(500) NULL,
        CONSTRAINT PK_VAI_TRO PRIMARY KEY (ma_vai_tro)
    );

    CREATE TABLE dbo.PHAN_CONG_VAI_TRO
    (
        ma_phan_cong int IDENTITY(1, 1) NOT NULL,
        ma_nhan_vien int NOT NULL,
        ma_vai_tro int NOT NULL,
        ma_bo_phan int NULL,
        tu_luc datetime2(0) NOT NULL,
        den_luc datetime2(0) NULL,
        ma_nv_phan_cong int NULL,
        CONSTRAINT PK_PHAN_CONG_VAI_TRO PRIMARY KEY (ma_phan_cong),
        CONSTRAINT FK_PHAN_CONG_VAI_TRO_NHAN_VIEN FOREIGN KEY (ma_nhan_vien)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAN_CONG_VAI_TRO_VAI_TRO FOREIGN KEY (ma_vai_tro)
            REFERENCES dbo.VAI_TRO (ma_vai_tro) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAN_CONG_VAI_TRO_BO_PHAN FOREIGN KEY (ma_bo_phan)
            REFERENCES dbo.BO_PHAN (ma_bo_phan) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAN_CONG_VAI_TRO_NV_PHAN_CONG FOREIGN KEY (ma_nv_phan_cong)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_PHAN_CONG_VAI_TRO_hieu_luc CHECK (den_luc IS NULL OR den_luc > tu_luc)
    );

    CREATE TABLE dbo.NHAT_KY_KIEM_TOAN
    (
        ma_nhat_ky int IDENTITY(1, 1) NOT NULL,
        thoi_diem datetime2(0) NOT NULL,
        tai_khoan_thuc_hien sysname NOT NULL,
        ma_nhan_vien int NULL,
        ma_khach int NULL,
        hanh_dong varchar(50) NOT NULL,
        doi_tuong sysname NOT NULL,
        khoa_ban_ghi nvarchar(500) NOT NULL,
        truoc_thay_doi nvarchar(max) NULL,
        sau_thay_doi nvarchar(max) NULL,
        ma_lien_ket_giao_dich varchar(100) NULL,
        CONSTRAINT PK_NHAT_KY_KIEM_TOAN PRIMARY KEY (ma_nhat_ky),
        CONSTRAINT FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN FOREIGN KEY (ma_nhan_vien)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_NHAT_KY_KIEM_TOAN_KHACH FOREIGN KEY (ma_khach)
            REFERENCES dbo.KHACH_HANG (ma_khach) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_NHAT_KY_KIEM_TOAN_nguoi_thuc_hien CHECK (ma_nhan_vien IS NULL OR ma_khach IS NULL)
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
