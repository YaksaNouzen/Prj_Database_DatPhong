-- Chạy một lần trên CSDL thử sau 001–002. Các trigger ở đây chỉ làm chậm phiên A.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV2_Proc_')) <> N'HotelBooking_TV2_Proc_'
    THROW 53900, N'Sai tên CSDL thử TV2.', 1;

EXEC dbo.usp_TV2_GiuPhong 14,9,1;
EXEC dbo.usp_TV2_GiuPhong 18,10,1;

UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y=luc_giu WHERE ma_don IN (14,18);
UPDATE dbo.DON_DAT_PHONG SET trang_thai='CHO_LE_TAN_XAC_NHAN' WHERE ma_don IN (14,18);
DECLARE @Giu int = (SELECT ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=18),
        @Gio datetime2(0) = (SELECT DATEADD(hour,14,CONVERT(datetime2(0),ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don=18);
EXEC dbo.usp_TV2_XacNhanDonLanDau 18,@Giu,1,@Gio;
SELECT ma_giu AS GiuC03 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=14;

EXEC(N'CREATE TRIGGER dbo.TR_TV2_Test_Pause_Giu ON dbo.LUOT_GIU_PHONG AFTER INSERT AS
    IF CONVERT(int, SESSION_CONTEXT(N''TV2_TEST_PAUSE'')) = 1
       AND EXISTS (SELECT 1 FROM inserted WHERE ma_don IN (12,13,15))
        WAITFOR DELAY ''00:00:02'';');
EXEC(N'CREATE TRIGGER dbo.TR_TV2_Test_Pause_XacNhan ON dbo.XAC_NHAN_DON AFTER INSERT AS
    IF CONVERT(int, SESSION_CONTEXT(N''TV2_TEST_PAUSE'')) = 1
       AND EXISTS (SELECT 1 FROM inserted WHERE ma_don=14)
        WAITFOR DELAY ''00:00:02'';');
EXEC(N'CREATE TRIGGER dbo.TR_TV2_Test_Pause_CheckIn ON dbo.CHANG_LUU_TRU AFTER INSERT AS
    IF CONVERT(int, SESSION_CONTEXT(N''TV2_TEST_PAUSE'')) = 1
       AND EXISTS (SELECT 1 FROM inserted WHERE ma_don=18)
        WAITFOR DELAY ''00:00:02'';');
