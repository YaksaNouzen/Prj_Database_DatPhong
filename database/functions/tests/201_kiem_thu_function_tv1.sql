-- Hai hàm không đọc bảng. Mỗi khối một SELECT, không cần fixture.
-- F01-C1 expected270000.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_TinhTienHoanThem(540000,0,0,50) AS tien_hoan_them_du_kien;
GO

-- F01-C2 expected40000; đã hoàn nằm trong tổng đã xử lý.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_TinhTienHoanThem(540000,100000,500000,50) AS tien_hoan_them_du_kien;
GO

-- F01-C3 expected0 (chặn âm).
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_TinhTienHoanThem(540000,300000,300000,50) AS tien_hoan_them_du_kien;
GO

-- F01-C4 expectedNULL (thiếu tỷ lệ).
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_TinhTienHoanThem(540000,0,0,NULL) AS tien_hoan_them_du_kien;
GO

-- F02-C1 đúng24h expected50.00.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_XacDinhTyLeHoan('2026-12-19T14:00:00','2026-12-20T14:00:00','THUONG',48,24,100,50,0) AS ty_le_hoan;
GO

-- F02-C2 trễ1giây expected0.00.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_XacDinhTyLeHoan('2026-12-19T14:00:01','2026-12-20T14:00:00','THUONG',48,24,100,50,0) AS ty_le_hoan;
GO

-- F02-C3 đúng48h expected100.00.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_XacDinhTyLeHoan('2026-12-18T14:00:00','2026-12-20T14:00:00','THUONG',48,24,100,50,0) AS ty_le_hoan;
GO

-- F02-C4 mô phỏngLE expected0.00 theo tỷ lệ truyền, không xác nhận chính sách thật.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_XacDinhTyLeHoan('2026-12-18T14:00:00','2026-12-20T14:00:00','LE',48,24,100,50,0) AS ty_le_hoan;
GO

-- F02-C5 thiếucheckin expectedNULL.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT dbo.fn_TV1_XacDinhTyLeHoan('2026-12-19T14:00:00',NULL,'THUONG',48,24,100,50,0) AS ty_le_hoan;
GO
