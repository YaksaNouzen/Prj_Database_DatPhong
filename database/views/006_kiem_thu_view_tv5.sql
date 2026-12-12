-- TV5 · Kiểm thử view phân quyền và role (V01–V03)
-- Chạy trên CSDL thử HotelBooking_TV5_* ngay sau fixture (thứ tự ở database/README_tv5.md).
-- Kiểm thử SỬA dữ liệu (gọi procedure thật), nên muốn chạy lại thì dựng lại CSDL thử từ đầu.
--
-- Cách đọc: mỗi ca ghi vào bảng @KQ: mã ca, đầu vào, mong đợi, thực tế, PASS/FAIL.
-- Ca "mong đợi lỗi": gọi procedure trong TRY; nếu KHÔNG lỗi là FAIL; nếu lỗi đúng mã là PASS.
SET NOCOUNT ON;
SET XACT_ABORT OFF;   -- để lỗi của từng ca bị bắt trong CATCH, file vẫn chạy tiếp các ca sau
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV5_')) <> N'HotelBooking_TV5_'
    THROW 55910, N'Chỉ chạy kiểm thử trên CSDL thử HotelBooking_TV5_.', 1;
DECLARE @KQ TABLE (stt int IDENTITY, ma_ca varchar(6), dau_vao nvarchar(200), mong_doi nvarchar(200),
                   thuc_te nvarchar(400), ket_qua varchar(4));
DECLARE @HomNay date = CONVERT(date, SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
DECLARE @NgayMoi date = DATEADD(day, 10, @HomNay);
DECLARE @A int, @B int, @C int, @T nvarchar(400);
-- Bảng "hứng" kết quả SELECT cuối của procedure để màn hình chỉ còn bảng kết quả kiểm thử.
DECLARE @Hung3 TABLE (a int, b int, c int);
DECLARE @Hung2 TABLE (a int, b varchar(20));
DECLARE @Hung1 TABLE (a int);
/* ===================================================================== VIEW VÀ QUYỀN */
-- Người dùng thử không cần login (WITHOUT LOGIN); EXECUTE AS USER để "đóng vai" họ.
IF DATABASE_PRINCIPAL_ID(N'kh_minh') IS NULL CREATE USER kh_minh WITHOUT LOGIN;
IF DATABASE_PRINCIPAL_ID(N'kh_hoa')  IS NULL CREATE USER kh_hoa  WITHOUT LOGIN;
IF DATABASE_PRINCIPAL_ID(N'bc_test') IS NULL CREATE USER bc_test WITHOUT LOGIN;
ALTER ROLE rl_TV5_KhachHang ADD MEMBER kh_minh;
ALTER ROLE rl_TV5_KhachHang ADD MEMBER kh_hoa;
ALTER ROLE rl_TV5_BaoCao    ADD MEMBER bc_test;

-- V01 Mỗi khách chỉ thấy đơn của mình
EXECUTE AS USER = 'kh_minh';
SELECT @A = COUNT(*), @T = STRING_AGG(CONVERT(varchar(11), ma_don), ',') WITHIN GROUP (ORDER BY ma_don) FROM dbo.v_TV5_KhachXemDonCuaToi;
REVERT;
EXECUTE AS USER = 'kh_hoa';
SELECT @B = COUNT(*), @T = CONCAT(@T, N' | Hoa: ', STRING_AGG(CONVERT(varchar(11), ma_don), ',') WITHIN GROUP (ORDER BY ma_don)) FROM dbo.v_TV5_KhachXemDonCuaToi;
REVERT;
INSERT @KQ VALUES ('V01', N'kh_minh và kh_hoa đọc view', N'Minh: 1,2,7 | Hoa: 3,4', CONCAT(N'Minh: ', @T),
                   CASE WHEN CONCAT(N'Minh: ', @T) = N'Minh: 1,2,7 | Hoa: 3,4' THEN 'PASS' ELSE 'FAIL' END);

-- V02 Khách đọc thẳng bảng → bị từ chối (229), view không có cột so_giay_to
EXECUTE AS USER = 'kh_minh';
BEGIN TRY
    SELECT @T = so_giay_to FROM dbo.KHACH_HANG WHERE ma_khach = 1;
    SET @A = 0;
END TRY
BEGIN CATCH
    SET @A = ERROR_NUMBER();
END CATCH;
REVERT;
INSERT @KQ VALUES ('V02', N'kh_minh SELECT so_giay_to từ KHACH_HANG', N'Lỗi 229; view không có cột so_giay_to',
                   CONCAT(@A, N'; cột so_giay_to trong view: ', COL_LENGTH('dbo.v_TV5_KhachXemDonCuaToi', 'so_giay_to')),
                   CASE WHEN @A = 229 AND COL_LENGTH('dbo.v_TV5_KhachXemDonCuaToi', 'so_giay_to') IS NULL THEN 'PASS' ELSE 'FAIL' END);

-- V03 Vai trò báo cáo: đọc được báo cáo nhưng không gọi được procedure sửa giá
EXECUTE AS USER = 'bc_test';
SELECT @B = COUNT(*) FROM dbo.v_TV5_TienThucThuTheoNgay;
BEGIN TRY
    EXEC dbo.usp_TV5_ThemBangGia 1, 'LE', @NgayMoi, 900000, 1;
    SET @A = 0;
END TRY
BEGIN CATCH
    SET @A = ERROR_NUMBER();
END CATCH;
REVERT;
INSERT @KQ VALUES ('V03', N'bc_test đọc báo cáo rồi gọi usp_TV5_ThemBangGia', N'Đọc được > 0 dòng; gọi procedure lỗi 229',
                   CONCAT(@B, N' dòng; lỗi ', @A), CASE WHEN @B > 0 AND @A = 229 THEN 'PASS' ELSE 'FAIL' END);

/* ===================================================================== KẾT QUẢ */
SELECT ma_ca, dau_vao, mong_doi, thuc_te, ket_qua FROM @KQ ORDER BY stt;
SELECT COUNT(*) AS tong_ca, SUM(CASE WHEN ket_qua = 'PASS' THEN 1 ELSE 0 END) AS so_pass FROM @KQ;
