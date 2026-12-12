-- TV5 · Hiệu năng · Bước 4: tháo hai chỉ mục để đo lại "trước" hoặc dọn CSDL thử.
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV5_')) <> N'HotelBooking_TV5_'
    THROW 55920, N'Chỉ chạy trên CSDL thử HotelBooking_TV5_.', 1;
DROP INDEX IF EXISTS IX_TV5_NHAT_KY_thoi_diem      ON dbo.NHAT_KY_KIEM_TOAN;
DROP INDEX IF EXISTS IX_TV5_NHAT_KY_doi_tuong_khoa ON dbo.NHAT_KY_KIEM_TOAN;
