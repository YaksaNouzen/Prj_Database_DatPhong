-- TV5 · Hiệu năng · Bước 2: hai câu đo (chạy trước và sau khi tạo chỉ mục, cùng tham số)
-- Bật Include Actual Execution Plan (Ctrl+M) trong SSMS để xem plan; tab Messages có logical reads.
--
--   P1 = thân Q18 (database/queries/tv5_quan_ly.sql) với kỳ tháng 11/2026: báo cáo kiểm toán theo kỳ.
--   P2 = tra lịch sử thay đổi của MỘT bản ghi (UC20): phòng mã 8 đã bị đổi gì, khi nào, ai làm.
SET NOCOUNT ON;
SET STATISTICS IO, TIME ON;

DECLARE @TuLuc datetime2(0) = '2026-11-01', @DenLuc datetime2(0) = '2026-12-01';
-- P1
SELECT ISNULL(nv.ho_ten, N'(tài khoản ' + nk.tai_khoan_thuc_hien + N')') AS nguoi_thuc_hien,
       nk.hanh_dong,
       COUNT(*)          AS so_lan,
       MAX(nk.thoi_diem) AS lan_gan_nhat
FROM dbo.NHAT_KY_KIEM_TOAN AS nk
LEFT JOIN dbo.NHAN_VIEN AS nv ON nv.ma_nhan_vien = nk.ma_nhan_vien
WHERE nk.thoi_diem >= @TuLuc AND nk.thoi_diem < @DenLuc
GROUP BY ISNULL(nv.ho_ten, N'(tài khoản ' + nk.tai_khoan_thuc_hien + N')'), nk.hanh_dong
ORDER BY nguoi_thuc_hien, nk.hanh_dong;

-- P2
DECLARE @DoiTuong sysname = N'dbo.PHONG', @Khoa nvarchar(500) = N'8';
SELECT nk.ma_nhat_ky, nk.thoi_diem, nk.tai_khoan_thuc_hien, nk.hanh_dong, nk.truoc_thay_doi, nk.sau_thay_doi
FROM dbo.NHAT_KY_KIEM_TOAN AS nk
WHERE nk.doi_tuong = @DoiTuong AND nk.khoa_ban_ghi = @Khoa
ORDER BY nk.thoi_diem DESC;

SET STATISTICS IO, TIME OFF;
