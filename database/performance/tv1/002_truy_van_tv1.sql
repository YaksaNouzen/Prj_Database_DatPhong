-- Chạy từng khối trước/sau trên cùng DB, dữ liệu, tham số và SET options.
-- Ctrl+M để bật Actual Plan; giữ Messages. Không flush cache, không FORCE index.
-- Q01a expected Cao cấp|1
USE HotelBooking_tv1_testview;
GO
IF DB_NAME()<>N'HotelBooking_tv1_testview' THROW 51000,N'Sai DB lab.',1;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
EXEC dbo.usp_TV1_TraPhongTrong @MaHang=2,@NgayDen='20261218',@NgayDi='20261220',@MocLuc='2026-12-08T10:00:00';
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- Q01b expected2 dòng,1 phòng,1800000 mỗi phương án
USE HotelBooking_tv1_testview;
GO
IF DB_NAME()<>N'HotelBooking_tv1_testview' THROW 51000,N'Sai DB lab.',1;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
EXEC dbo.usp_TV1_TraGiaLuuTru @MaHang=2,@NgayDen='20261218',@NgayDi='20261220',@MocLuc='2026-12-08T10:00:00';
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- Q04 expected co_the_huy1/50%/270000
USE HotelBooking_tv1_testview;
GO
IF DB_NAME()<>N'HotelBooking_tv1_testview' THROW 51000,N'Sai DB lab.',1;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
EXEC dbo.usp_TV1_XemTruocHuyDon @MaKhach=2,@MaDon=2,@LucHuy='2026-12-19T14:00:00';
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
