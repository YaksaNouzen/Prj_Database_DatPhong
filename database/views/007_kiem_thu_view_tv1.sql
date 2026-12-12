-- Ba view nội bộ; mỗi khối SELECT chạy riêng. Không kiểm quyền login.
-- V01 khách2: 2 dòng đơn3 0/0; đơn2 1/540000.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT ma_luot,ma_don,ten_hang,ngay_den,ngay_di,trang_thai_don,so_khoan_coc,tong_coc_da_nhan FROM dbo.vw_TV1_LichSuDatPhong WHERE ma_khach=2 ORDER BY ngay_den DESC,ma_don DESC;
GO

-- V02 khách2: đơn2/yêu cầu1/phương án1/1800000/DONG_Y/DA_AP_DUNG.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT * FROM dbo.vw_TV1_YeuCauVaPhuongAnDoiPhong WHERE ma_khach=2 ORDER BY ma_don,ma_yeu_cau_doi,ma_phuong_an;
GO

-- V03 khách2 đơn2: DA_XAC_NHAN/THUONG, mốc48=100,24=50,dưới=0.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
SELECT * FROM dbo.vw_TV1_ChinhSachHuyDon WHERE ma_khach=2 AND ma_don=2;
GO
