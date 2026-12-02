-- Phụ thuộc: 001_bang_nen.sql và 002_luot_va_don_dat_phong.sql.
-- UC11, UC13, UC17, UC21; BR11, BR13, BR24, BR25, BR29, BR36, BR37.
-- Quyền gửi yêu cầu và việc giữ nguyên phiên bản gói đã báo giá
-- được kiểm tra trong giao dịch nghiệp vụ.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50003, N'Migration 003 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.YEU_CAU_THAY_DOI
    (
        ma_yeu_cau_doi int IDENTITY(1, 1) NOT NULL,
        ma_don int NOT NULL,
        loai_yeu_cau varchar(24) NOT NULL,
        mo_ta_nhu_cau nvarchar(1000) NULL,
        trang_thai_yc varchar(24) NOT NULL
            CONSTRAINT DF_YEU_CAU_THAY_DOI_trang_thai DEFAULT ('CHO_XU_LY'),
        thoi_diem_tao datetime2(0) NOT NULL,
        CONSTRAINT PK_YEU_CAU_THAY_DOI PRIMARY KEY (ma_yeu_cau_doi),
        CONSTRAINT FK_YEU_CAU_THAY_DOI_DON_DAT_PHONG FOREIGN KEY (ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_YEU_CAU_THAY_DOI_loai CHECK
            (loai_yeu_cau IN ('DOI_NGAY', 'DOI_HANG', 'DOI_PHONG', 'DOI_NHIEU_THONG_TIN')),
        CONSTRAINT CK_YEU_CAU_THAY_DOI_trang_thai CHECK
            (trang_thai_yc IN ('CHO_XU_LY', 'DA_CO_PHUONG_AN', 'DA_HOAN_TAT', 'TU_CHOI', 'DA_HUY'))
    );

    CREATE TABLE dbo.SU_CO_PHONG
    (
        ma_su_co int IDENTITY(1, 1) NOT NULL,
        ma_phong int NOT NULL,
        ma_nv_ghi_nhan int NOT NULL,
        thoi_diem_ghi_nhan datetime2(0) NOT NULL,
        mo_ta nvarchar(1000) NOT NULL,
        trang_thai varchar(24) NOT NULL,
        CONSTRAINT PK_SU_CO_PHONG PRIMARY KEY (ma_su_co),
        CONSTRAINT FK_SU_CO_PHONG_PHONG FOREIGN KEY (ma_phong)
            REFERENCES dbo.PHONG (ma_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_SU_CO_PHONG_NHAN_VIEN FOREIGN KEY (ma_nv_ghi_nhan)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION
    );

    CREATE TABLE dbo.DICH_VU
    (
        ma_dich_vu int IDENTITY(1, 1) NOT NULL,
        ten_dich_vu nvarchar(150) NOT NULL,
        don_vi_tinh nvarchar(30) NOT NULL,
        co_tinh_phi bit NOT NULL,
        gia_hien_hanh decimal(19, 0) NULL,
        trang_thai varchar(24) NOT NULL,
        CONSTRAINT PK_DICH_VU PRIMARY KEY (ma_dich_vu),
        CONSTRAINT CK_DICH_VU_gia CHECK (gia_hien_hanh IS NULL OR gia_hien_hanh >= 0),
        CONSTRAINT CK_DICH_VU_gia_khi_tinh_phi CHECK
            (co_tinh_phi = 0 OR gia_hien_hanh IS NOT NULL)
    );

    CREATE TABLE dbo.GOI_LUU_TRU
    (
        ma_goi int IDENTITY(1, 1) NOT NULL,
        ma_hang int NOT NULL,
        ten_goi nvarchar(150) NOT NULL,
        phien_ban int NOT NULL,
        so_dem_co_dinh int NULL,
        gia_goi decimal(19, 0) NOT NULL,
        trang_thai_mo_ban varchar(20) NOT NULL,
        CONSTRAINT PK_GOI_LUU_TRU PRIMARY KEY (ma_goi),
        CONSTRAINT FK_GOI_LUU_TRU_HANG_PHONG FOREIGN KEY (ma_hang)
            REFERENCES dbo.HANG_PHONG (ma_hang) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_GOI_LUU_TRU_phien_ban CHECK (phien_ban > 0),
        CONSTRAINT CK_GOI_LUU_TRU_so_dem CHECK (so_dem_co_dinh IS NULL OR so_dem_co_dinh > 0),
        CONSTRAINT CK_GOI_LUU_TRU_gia CHECK (gia_goi >= 0),
        CONSTRAINT CK_GOI_LUU_TRU_mo_ban CHECK (trang_thai_mo_ban IN ('MO_BAN', 'NGUNG_BAN'))
    );

    CREATE TABLE dbo.CHI_TIET_GOI
    (
        ma_goi int NOT NULL,
        ma_dich_vu int NOT NULL,
        so_luong_kem decimal(12, 3) NULL, -- NULL: dịch vụ kèm không giới hạn số lượng.
        CONSTRAINT PK_CHI_TIET_GOI PRIMARY KEY (ma_goi, ma_dich_vu),
        CONSTRAINT FK_CHI_TIET_GOI_GOI_LUU_TRU FOREIGN KEY (ma_goi)
            REFERENCES dbo.GOI_LUU_TRU (ma_goi) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_CHI_TIET_GOI_DICH_VU FOREIGN KEY (ma_dich_vu)
            REFERENCES dbo.DICH_VU (ma_dich_vu) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_CHI_TIET_GOI_so_luong CHECK (so_luong_kem IS NULL OR so_luong_kem > 0)
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
