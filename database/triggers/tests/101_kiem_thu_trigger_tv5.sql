-- TV5 · Kiểm thử trigger nghiệp vụ và audit (T01–T02)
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
/* ===================================================================== TRIGGER NGHIỆP VỤ */
-- T01 Chèn thẳng một giá chồng thời gian → trigger chặn 55101, bảng không đổi
SELECT @A = COUNT(*) FROM dbo.BANG_GIA_PHONG;
BEGIN TRY
    INSERT dbo.BANG_GIA_PHONG (ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
    VALUES (1, 'THUONG', '2026-11-15', '2026-12-15', 520000, 1, '2026-12-05T10:00:00');
    INSERT @KQ VALUES ('T01', N'Giá hạng 1 THUONG [15/11, 15/12) chồng 2 mức đang có', N'Lỗi 55101', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    SELECT @B = COUNT(*) FROM dbo.BANG_GIA_PHONG;
    INSERT @KQ VALUES ('T01', N'Giá hạng 1 THUONG [15/11, 15/12) chồng 2 mức đang có', N'Lỗi 55101, số dòng giữ nguyên',
                       CONCAT(ERROR_NUMBER(), N', số dòng ', @A, N' → ', @B),
                       CASE WHEN ERROR_NUMBER() = 55101 AND @A = @B THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- T02 Giá không chồng (hạng 3 chưa có giá LE) → cho phép, đồng thời trigger audit ghi THEM_GIA
SELECT @A = COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE hanh_dong = 'THEM_GIA';
BEGIN TRY
    INSERT dbo.BANG_GIA_PHONG (ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
    VALUES (3, 'LE', '2026-12-20', NULL, 2500000, 1, '2026-12-05T10:00:00');
    SELECT @B = COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE hanh_dong = 'THEM_GIA';
    INSERT @KQ VALUES ('T02', N'Giá hạng 3 LE từ 20/12', N'Thêm được, nhật ký THEM_GIA +1',
                       CONCAT(N'THEM_GIA ', @A, N' → ', @B), CASE WHEN @B = @A + 1 THEN 'PASS' ELSE 'FAIL' END);
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('T02', N'Giá hạng 3 LE từ 20/12', N'Thêm được', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()), 'FAIL');
END CATCH;

/* ===================================================================== KẾT QUẢ */
SELECT ma_ca, dau_vao, mong_doi, thuc_te, ket_qua FROM @KQ ORDER BY stt;
SELECT COUNT(*) AS tong_ca, SUM(CASE WHEN ket_qua = 'PASS' THEN 1 ELSE 0 END) AS so_pass FROM @KQ;
