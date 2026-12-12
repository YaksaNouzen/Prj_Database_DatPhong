-- DEMO LAB: audit do TV5 chủ trì, không tự tích hợp trigger này vào DB nhóm.
-- Cùng giao dịch với PHAN_HOI; không lưu nội dung phản hồi, không suy actor từ chủ đơn.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Chỉ dùng trigger audit demo trong HotelBooking_tv1_testview.', 1;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER dbo.trg_TV1_NhatKyThemPhanHoi
ON dbo.PHAN_HOI
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, hanh_dong, doi_tuong, khoa_ban_ghi, sau_thay_doi)
    SELECT SYSDATETIME(), ORIGINAL_LOGIN(), 'INSERT', N'dbo.PHAN_HOI',
           CONVERT(nvarchar(500), i.ma_phan_hoi),
           (
               SELECT i.ma_phan_hoi AS ma_phan_hoi, i.ma_luot AS ma_luot,
                      i.ma_don AS ma_don, i.trang_thai AS trang_thai
               FOR JSON PATH, INCLUDE_NULL_VALUES, WITHOUT_ARRAY_WRAPPER
           )
    FROM inserted AS i;
END;
GO
