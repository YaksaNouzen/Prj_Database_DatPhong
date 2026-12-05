-- Chỉ chạy trên DB demo riêng.
IF DB_NAME() NOT LIKE N'HotelBooking[_]Seed[_]TV2[_]%' OR LEN(DB_NAME()) <= LEN(N'HotelBooking_Seed_TV2_')
    THROW 54010, N'Chọn DB thử HotelBooking_Seed_TV2_.', 1;
SET XACT_ABORT ON;

-- Danh sách tường minh, chỉ tháo năm chỉ mục demo.
BEGIN TRY
    BEGIN TRANSACTION;
    DROP INDEX IF EXISTS IX_TV2_GIU_phong_het_han ON dbo.LUOT_GIU_PHONG;
    DROP INDEX IF EXISTS IX_TV2_GIU_het_han ON dbo.LUOT_GIU_PHONG;
    DROP INDEX IF EXISTS IX_TV2_DON_cho_khach_ngay ON dbo.DON_DAT_PHONG;
    DROP INDEX IF EXISTS IX_TV2_GIU_don_het_han ON dbo.LUOT_GIU_PHONG;
    DROP INDEX IF EXISTS IX_TV2_DON_xac_nhan_phong_ky ON dbo.DON_DAT_PHONG;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
