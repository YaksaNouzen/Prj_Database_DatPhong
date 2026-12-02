-- Phụ thuộc: 001_bang_nen.sql đến 011_coc_va_xu_ly_coc.sql.
-- UC11, UC26, UC29; BR29, BR33, BR36, BR39.
-- Giao dịch nghiệp vụ đối chiếu sự cố, phương án, phản hồi, đơn và hóa đơn,
-- đồng thời kiểm tra quyền duyệt và ghi nhật ký.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50012, N'Migration 012 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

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

    CREATE TABLE dbo.XU_LY_SU_CO
    (
        ma_xu_ly_su_co int IDENTITY(1, 1) NOT NULL,
        ma_su_co int NOT NULL,
        ma_phuong_an int NULL,
        ma_nv_quyet_dinh int NOT NULL,
        luc_quyet_dinh datetime2(0) NOT NULL,
        noi_dung_xu_ly nvarchar(2000) NOT NULL,
        CONSTRAINT PK_XU_LY_SU_CO PRIMARY KEY (ma_xu_ly_su_co),
        CONSTRAINT FK_XU_LY_SU_CO_SU_CO FOREIGN KEY (ma_su_co)
            REFERENCES dbo.SU_CO_PHONG (ma_su_co) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XU_LY_SU_CO_PHUONG_AN FOREIGN KEY (ma_phuong_an)
            REFERENCES dbo.PHUONG_AN_DOI_PHONG (ma_phuong_an) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XU_LY_SU_CO_NV_QUYET_DINH FOREIGN KEY (ma_nv_quyet_dinh)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_XU_LY_SU_CO_noi_dung CHECK (LEN(noi_dung_xu_ly) > 0)
    );

    CREATE TABLE dbo.BOI_THUONG_SU_CO
    (
        ma_boi_thuong int IDENTITY(1, 1) NOT NULL,
        ma_xu_ly_su_co int NULL,
        ma_phan_hoi int NULL,
        ma_don int NOT NULL,
        loai_ho_tro varchar(12) NOT NULL,
        gia_tri decimal(19, 0) NOT NULL,
        ma_voucher varchar(100) NULL,
        ly_do nvarchar(1000) NOT NULL,
        trang_thai varchar(20) NOT NULL CONSTRAINT DF_BOI_THUONG_SU_CO_trang_thai DEFAULT ('CHO_DUYET'),
        ma_nv_duyet int NULL,
        luc_duyet datetime2(0) NULL,
        CONSTRAINT PK_BOI_THUONG_SU_CO PRIMARY KEY (ma_boi_thuong),
        CONSTRAINT FK_BOI_THUONG_SU_CO_XU_LY FOREIGN KEY (ma_xu_ly_su_co)
            REFERENCES dbo.XU_LY_SU_CO (ma_xu_ly_su_co) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_BOI_THUONG_SU_CO_PHAN_HOI FOREIGN KEY (ma_phan_hoi)
            REFERENCES dbo.PHAN_HOI (ma_phan_hoi) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_BOI_THUONG_SU_CO_DON FOREIGN KEY (ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_BOI_THUONG_SU_CO_NV_DUYET FOREIGN KEY (ma_nv_duyet)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_BOI_THUONG_SU_CO_nguon CHECK (ma_xu_ly_su_co IS NOT NULL OR ma_phan_hoi IS NOT NULL),
        CONSTRAINT CK_BOI_THUONG_SU_CO_gia_tri CHECK (gia_tri > 0),
        CONSTRAINT CK_BOI_THUONG_SU_CO_ly_do CHECK (LEN(ly_do) > 0),
        CONSTRAINT CK_BOI_THUONG_SU_CO_loai CHECK
        (
            (loai_ho_tro = 'BOI_THUONG' AND ma_voucher IS NULL)
            OR (loai_ho_tro = 'VOUCHER'
                AND (ma_voucher IS NULL OR LEN(ma_voucher) > 0)
                AND (trang_thai <> 'DA_DUYET' OR ma_voucher IS NOT NULL))
        ),
        CONSTRAINT CK_BOI_THUONG_SU_CO_duyet CHECK
        (
            (trang_thai = 'CHO_DUYET' AND ma_nv_duyet IS NULL AND luc_duyet IS NULL)
            OR (trang_thai IN ('DA_DUYET', 'TU_CHOI') AND ma_nv_duyet IS NOT NULL AND luc_duyet IS NOT NULL)
        )
    );

    CREATE UNIQUE INDEX UX_BOI_THUONG_SU_CO_ma_voucher
        ON dbo.BOI_THUONG_SU_CO (ma_voucher) WHERE ma_voucher IS NOT NULL;

    CREATE TABLE dbo.DIEU_CHINH_HOA_DON
    (
        ma_dieu_chinh int IDENTITY(1, 1) NOT NULL,
        ma_hoa_don_phong int NOT NULL,
        so_tien_dieu_chinh decimal(19, 0) NOT NULL,
        ly_do nvarchar(1000) NOT NULL,
        ma_nv_ghi_nhan int NOT NULL,
        thoi_diem_ghi_nhan datetime2(0) NOT NULL,
        trang_thai varchar(20) NOT NULL CONSTRAINT DF_DIEU_CHINH_HOA_DON_trang_thai DEFAULT ('CHO_DUYET'),
        ma_nv_duyet int NULL,
        thoi_diem_duyet datetime2(0) NULL,
        ma_boi_thuong int NULL,
        CONSTRAINT PK_DIEU_CHINH_HOA_DON PRIMARY KEY (ma_dieu_chinh),
        CONSTRAINT FK_DIEU_CHINH_HOA_DON_HOA_DON FOREIGN KEY (ma_hoa_don_phong)
            REFERENCES dbo.HOA_DON_PHONG (ma_hoa_don_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN FOREIGN KEY (ma_nv_ghi_nhan)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_DIEU_CHINH_HOA_DON_NV_DUYET FOREIGN KEY (ma_nv_duyet)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_DIEU_CHINH_HOA_DON_BOI_THUONG FOREIGN KEY (ma_boi_thuong)
            REFERENCES dbo.BOI_THUONG_SU_CO (ma_boi_thuong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_DIEU_CHINH_HOA_DON_so_tien CHECK (so_tien_dieu_chinh <> 0),
        CONSTRAINT CK_DIEU_CHINH_HOA_DON_ly_do CHECK (LEN(ly_do) > 0),
        CONSTRAINT CK_DIEU_CHINH_HOA_DON_duyet CHECK
        (
            (trang_thai = 'CHO_DUYET' AND ma_nv_duyet IS NULL AND thoi_diem_duyet IS NULL)
            OR (trang_thai IN ('DA_DUYET', 'TU_CHOI') AND ma_nv_duyet IS NOT NULL
                AND thoi_diem_duyet IS NOT NULL AND thoi_diem_duyet >= thoi_diem_ghi_nhan)
        )
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
