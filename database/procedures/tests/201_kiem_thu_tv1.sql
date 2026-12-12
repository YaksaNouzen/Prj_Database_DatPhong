-- Chỉ EXEC đọc, không giữ/đặt/hủy phòng. Chạy từng khối.
-- P01a-C1: Cao cấp|1.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
EXEC dbo.usp_TV1_TraPhongTrong @MaHang=2,@NgayDen='20261218',@NgayDi='20261220',@MocLuc='2026-12-08T10:00:00';
GO

-- P01a-C2: 0 dòng.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
EXEC dbo.usp_TV1_TraPhongTrong @MaHang=2,@NgayDen='20261218',@NgayDi='20261221',@MocLuc='2026-12-08T10:00:00';
GO

-- P01b-C1: 2 dòng,1 phòng,1800000 mỗi phương án; gói kèm Bữa sáng x2.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
EXEC dbo.usp_TV1_TraGiaLuuTru @MaHang=2,@NgayDen='20261218',@NgayDi='20261220',@MocLuc='2026-12-08T10:00:00';
GO

-- P01b-C2: 2 phòng,1lễ/1thường; đêm2200000/cờ1; gói1800000/cờNULL.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
EXEC dbo.usp_TV1_TraGiaLuuTru @MaHang=2,@NgayDen='20261231',@NgayDi='20270102',@MocLuc='2026-12-08T10:00:00';
GO

-- P04-C1 đúng24h: được hủy/50%/270000.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
EXEC dbo.usp_TV1_XemTruocHuyDon @MaKhach=2,@MaDon=2,@LucHuy='2026-12-19T14:00:00';
GO

-- P04-C2 trễ1giây: được hủy/0%/0.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
EXEC dbo.usp_TV1_XemTruocHuyDon @MaKhach=2,@MaDon=2,@LucHuy='2026-12-19T14:00:01';
GO

-- P04-C3 DA_TRA: không được hủy/tỷ lệNULL/tiềnNULL.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
EXEC dbo.usp_TV1_XemTruocHuyDon @MaKhach=1,@MaDon=1,@LucHuy='2026-12-04T12:00:00';
GO
