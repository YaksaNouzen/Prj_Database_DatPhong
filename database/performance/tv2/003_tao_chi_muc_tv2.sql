-- Chỉ chạy trên DB demo riêng.
IF DB_NAME() NOT LIKE N'HotelBooking[_]Seed[_]TV2[_]%' OR LEN(DB_NAME()) <= LEN(N'HotelBooking_Seed_TV2_')
    THROW 54010, N'Chọn DB thử HotelBooking_Seed_TV2_.', 1;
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

    CREATE INDEX IX_TV2_GIU_phong_het_han ON dbo.LUOT_GIU_PHONG (ma_phong, luc_het_han)
        INCLUDE (ngay_den_giu, ngay_di_giu, luc_giu, luc_ket_thuc);

    CREATE INDEX IX_TV2_GIU_het_han ON dbo.LUOT_GIU_PHONG (luc_het_han)
        INCLUDE (ma_phong, ma_don, ma_le_tan, luc_giu, luc_ket_thuc);

    CREATE INDEX IX_TV2_DON_cho_khach_ngay ON dbo.DON_DAT_PHONG (ngay_den, ma_don)
        INCLUDE (ma_luot)
        WHERE trang_thai = 'CHO_KHACH_XAC_NHAN';

    CREATE INDEX IX_TV2_GIU_don_het_han ON dbo.LUOT_GIU_PHONG (ma_don, luc_het_han)
        INCLUDE (luc_giu, luc_ket_thuc);

    CREATE INDEX IX_TV2_DON_xac_nhan_phong_ky ON dbo.DON_DAT_PHONG (ma_phong_du_kien, ngay_den)
        INCLUDE (ngay_di)
        WHERE trang_thai = 'DA_XAC_NHAN' AND ma_phong_du_kien IS NOT NULL;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
