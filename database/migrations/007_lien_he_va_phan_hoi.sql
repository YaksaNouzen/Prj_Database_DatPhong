-- Phụ thuộc: 001_bang_nen.sql đến 006_van_hanh_phong.sql.
-- UC09, UC24, UC28–29; BR18, BR26–27, BR39.
-- Giao dịch nghiệp vụ kiểm tra giờ hẹn so với giờ nhận phòng, phương án
-- cùng đơn, quyền gửi phản hồi, tình trạng trả phòng và sự cố liên quan.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50007, N'Migration 007 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.LICH_SU_LIEN_HE
    (
        ma_lien_he int IDENTITY(1, 1) NOT NULL,
        ma_don int NOT NULL,
        ma_le_tan int NOT NULL,
        thoi_diem_lien_he datetime2(0) NOT NULL,
        kenh_lien_he varchar(24) NOT NULL,
        ket_qua varchar(40) NOT NULL,
        ma_phuong_an int NULL,
        gio_hen_den datetime2(0) NULL,
        ghi_chu nvarchar(1000) NULL,
        CONSTRAINT PK_LICH_SU_LIEN_HE PRIMARY KEY (ma_lien_he),
        CONSTRAINT FK_LICH_SU_LIEN_HE_DON FOREIGN KEY (ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_LICH_SU_LIEN_HE_LE_TAN FOREIGN KEY (ma_le_tan)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_LICH_SU_LIEN_HE_PHUONG_AN FOREIGN KEY (ma_phuong_an)
            REFERENCES dbo.PHUONG_AN_DOI_PHONG (ma_phuong_an) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_LICH_SU_LIEN_HE_gio_hen CHECK (ket_qua <> 'HEN_DEN' OR gio_hen_den IS NOT NULL)
    );

    CREATE TABLE dbo.PHAN_HOI
    (
        ma_phan_hoi int IDENTITY(1, 1) NOT NULL,
        ma_luot int NOT NULL,
        ma_don int NULL,
        noi_dung nvarchar(2000) NOT NULL,
        luc_gui datetime2(0) NOT NULL,
        trang_thai varchar(20) NOT NULL
            CONSTRAINT DF_PHAN_HOI_trang_thai DEFAULT ('MOI_GUI'),
        ma_nv_xu_ly int NULL,
        luc_tiep_nhan datetime2(0) NULL,
        ket_qua_xu_ly nvarchar(2000) NULL,
        luc_ket_thuc datetime2(0) NULL,
        ma_su_co int NULL,
        CONSTRAINT PK_PHAN_HOI PRIMARY KEY (ma_phan_hoi),
        CONSTRAINT FK_PHAN_HOI_LUOT FOREIGN KEY (ma_luot)
            REFERENCES dbo.LUOT_LUU_TRU (ma_luot) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAN_HOI_LUOT_DON FOREIGN KEY (ma_luot, ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_luot, ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAN_HOI_NV_XU_LY FOREIGN KEY (ma_nv_xu_ly)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHAN_HOI_SU_CO FOREIGN KEY (ma_su_co)
            REFERENCES dbo.SU_CO_PHONG (ma_su_co) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_PHAN_HOI_noi_dung CHECK (LEN(noi_dung) > 0),
        CONSTRAINT CK_PHAN_HOI_trang_thai_xu_ly CHECK
        (
            (trang_thai = 'MOI_GUI' AND ma_nv_xu_ly IS NULL AND luc_tiep_nhan IS NULL
                AND ket_qua_xu_ly IS NULL AND luc_ket_thuc IS NULL)
            OR
            (trang_thai IN ('DANG_XU_LY', 'DA_XU_LY') AND ma_nv_xu_ly IS NOT NULL
                AND luc_tiep_nhan IS NOT NULL AND luc_tiep_nhan >= luc_gui
                AND ((trang_thai = 'DANG_XU_LY' AND ket_qua_xu_ly IS NULL AND luc_ket_thuc IS NULL)
                    OR (trang_thai = 'DA_XU_LY' AND ket_qua_xu_ly IS NOT NULL AND LEN(ket_qua_xu_ly) > 0
                        AND luc_ket_thuc IS NOT NULL AND luc_ket_thuc >= luc_tiep_nhan)))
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
