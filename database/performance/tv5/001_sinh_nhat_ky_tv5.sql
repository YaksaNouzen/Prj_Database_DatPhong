-- TV5 · Hiệu năng · Bước 1: sinh nhật ký kiểm toán giả để đo
-- Chạy trên CSDL thử HotelBooking_TV5_* đã nạp fixture (database/README_tv5.md bước 1–8).
--
-- Vì sao chọn NHAT_KY_KIEM_TOAN? Đây là bảng TV5 lớn nhanh nhất: mọi lần sửa giá, đổi hạng, duyệt
-- bồi thường... đều thêm một dòng và KHÔNG BAO GIỜ xóa. Sau vài năm có hàng trăm nghìn dòng,
-- trong khi bảng chỉ có PK theo ma_nhat_ky → mọi câu lọc theo thời gian hay theo bản ghi đều quét cả bảng.
--
-- Sinh 300.000 dòng trải đều 01/01/2025 → 04/12/2026, 4 loại đối tượng, 500 khóa bản ghi mỗi loại,
-- 5 nhân viên. Dữ liệu giả, tạo theo công thức nên chạy lại cho đúng cùng một bộ.
SET NOCOUNT ON;
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV5_')) <> N'HotelBooking_TV5_'
    THROW 55920, N'Chỉ sinh dữ liệu đo trên CSDL thử HotelBooking_TV5_.', 1;
IF (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN) > 1000
    THROW 55921, N'Bảng nhật ký đã có dữ liệu đo; dựng lại CSDL thử để chạy lại.', 1;

DECLARE @SoDong int = 300000, @BatDau datetime2(0) = '2025-01-01', @SoGiay int;
SET @SoGiay = DATEDIFF(second, @BatDau, '2026-12-04');

BEGIN TRANSACTION;
WITH So AS   -- bảng số 1..@SoDong sinh từ tích Descartes của sys.all_objects (không cần bảng phụ)
(
    SELECT TOP (@SoDong) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects AS a CROSS JOIN sys.all_objects AS b
)
INSERT dbo.NHAT_KY_KIEM_TOAN
    (thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi, truoc_thay_doi, sau_thay_doi)
SELECT DATEADD(second, CONVERT(int, (CONVERT(bigint, n) * @SoGiay) / @SoDong), @BatDau),
       CONCAT(N'nv_', n % 5 + 1),
       n % 5 + 1,
       CASE n % 4 WHEN 0 THEN 'SUA_GIA' WHEN 1 THEN 'DOI_TRANG_THAI_KINH_DOANH'
                  WHEN 2 THEN 'DUYET_BOI_THUONG' ELSE 'DOI_TRANG_THAI_DON' END,
       CASE n % 4 WHEN 0 THEN N'dbo.BANG_GIA_PHONG' WHEN 1 THEN N'dbo.PHONG'
                  WHEN 2 THEN N'dbo.BOI_THUONG_SU_CO' ELSE N'dbo.DON_DAT_PHONG' END,
       CONVERT(nvarchar(11), (n * 7919) % 500 + 1),
       CONCAT(N'{"gia_tri_cu":', n % 1000, N',"ghi_chu":"du lieu gia lap phuc vu do hieu nang"}'),
       CONCAT(N'{"gia_tri_moi":', n % 997, N',"ghi_chu":"du lieu gia lap phuc vu do hieu nang"}')
FROM So;
COMMIT TRANSACTION;

SELECT COUNT(*) AS so_dong_nhat_ky, MIN(thoi_diem) AS tu, MAX(thoi_diem) AS den FROM dbo.NHAT_KY_KIEM_TOAN;
