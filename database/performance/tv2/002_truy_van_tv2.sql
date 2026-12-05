-- Bật Include Actual Execution Plan trong SSMS (Ctrl+M), rồi chạy cùng file ở cả hai phía.
-- Mốc seed T = 2026-12-04 10:00 giờ khách sạn. Q02 dùng kỳ của Mẫu-001 xác minh ở bước 001.
IF DB_NAME() NOT LIKE N'HotelBooking[_]Seed[_]TV2[_]%'
    THROW 54010, N'Chọn DB thử HotelBooking_Seed_TV2_.', 1;
SET NOCOUNT ON;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- Q02 · Phòng đúng hạng nào còn trống suốt kỳ yêu cầu?
-- Đo @MaHang=1, @TuNgay=2026-12-06, @DenNgay=2026-12-07, @Moc=T
-- Mỗi dòng: Một phòng kinh doanh còn trống cho toàn bộ khoảng đêm.
-- Kỹ thuật: NOT EXISTS trên các nguồn chặn lịch; gồm chặng đang ở và phòng đích hiện hành của gói.
DECLARE @MaHang int = 1, @TuNgay date = '2026-12-06', @DenNgay date = '2026-12-07';
DECLARE @Moc datetime2(0) = '2026-12-04T10:00:00';
IF @TuNgay IS NULL OR @DenNgay IS NULL OR @TuNgay >= @DenNgay
    THROW 52402, N'Ngày đến phải trước ngày đi.', 1;

WITH LichChan AS
(
    SELECT d.ma_phong_du_kien AS ma_phong, d.ngay_den AS tu_ngay, d.ngay_di AS den_ngay
    FROM dbo.DON_DAT_PHONG AS d
    WHERE d.trang_thai = 'DA_XAC_NHAN' AND d.ma_phong_du_kien IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                      WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @Moc)

    UNION ALL
    SELECT g.ma_phong, g.ngay_den_giu, g.ngay_di_giu
    FROM dbo.LUOT_GIU_PHONG AS g
    WHERE g.luc_giu <= @Moc AND @Moc < g.luc_het_han
      AND (g.luc_ket_thuc IS NULL OR @Moc < g.luc_ket_thuc)

    UNION ALL
    SELECT COALESCE(bg.ma_phong_dich, c.ma_phong), COALESCE(bg.ngay_doi_lich, c.tu_dem), c.den_dem
    FROM dbo.CHANG_LUU_TRU AS c
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
    OUTER APPLY
    (
        SELECT TOP (1) v.ma_phong_dich, v.ngay_doi_lich
        FROM dbo.VAN_HANH_PHONG AS v
        WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI' AND v.loai_ban_giao = 'CHUYEN_PHONG'
          AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
          AND v.luc_ban_giao <= @Moc
        ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
    ) AS bg
    WHERE c.trang_thai = 'DANG_SU_DUNG' AND c.gio_vao_thuc_te <= @Moc
      AND COALESCE(bg.ngay_doi_lich, c.tu_dem) < c.den_dem

    UNION ALL
    SELECT COALESCE(v.ma_phong, s.ma_phong), v.tu_ngay, v.den_ngay
    FROM dbo.VAN_HANH_PHONG AS v
    LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
    WHERE v.loai_phieu = 'BT' AND v.trang_thai = 'CHAN_LICH' AND v.luc_lap <= @Moc
)
SELECT p.ma_phong, p.so_phong, h.ten_hang
FROM dbo.PHONG AS p
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = p.ma_hang
WHERE p.ma_hang = @MaHang AND p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
  AND NOT EXISTS
  (
      SELECT 1 FROM LichChan AS l
      WHERE l.ma_phong = p.ma_phong AND l.tu_ngay < @DenNgay AND @TuNgay < l.den_ngay
  )
ORDER BY p.so_phong, p.ma_phong;
GO

-- Q03 · Lượt giữ nào hết hạn trong 10 phút tới và ai phụ trách?
-- Đo @Moc=T+15 phút
-- Mỗi dòng: Một lượt giữ còn hiệu lực, hết hạn trong (mốc, mốc + 10 phút].
-- Kỹ thuật: Lọc hạn giữ tính sẵn và INNER JOIN lễ tân.
DECLARE @Moc datetime2(0) = '2026-12-04T10:15:00';

SELECT g.ma_giu, g.ma_don, p.so_phong, g.luc_het_han, g.ma_le_tan,
       n.ho_ten AS ten_le_tan, DATEDIFF(second, @Moc, g.luc_het_han) AS giay_con_lai
FROM dbo.LUOT_GIU_PHONG AS g
JOIN dbo.NHAN_VIEN AS n ON n.ma_nhan_vien = g.ma_le_tan
JOIN dbo.PHONG AS p ON p.ma_phong = g.ma_phong
WHERE g.luc_giu <= @Moc AND @Moc < g.luc_het_han
  AND (g.luc_ket_thuc IS NULL OR @Moc < g.luc_ket_thuc)
  AND g.luc_het_han <= DATEADD(minute, 10, @Moc)
ORDER BY g.luc_het_han, g.ma_giu;
GO

-- Q04 · Đơn chờ khách xác nhận nào không còn lượt giữ hiệu lực?
-- Đo @Moc=T+30 phút
-- Mỗi dòng: Một đơn chờ khách, kể cả đơn chưa có lượt giữ nào.
-- Kỹ thuật: NOT EXISTS cho lượt giữ hiệu lực; EXISTS riêng để phân biệt từng có giữ.
DECLARE @Moc datetime2(0) = '2026-12-04T10:30:00';

SELECT d.ma_don, k.ho_ten, d.ngay_den,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG AS g WHERE g.ma_don = d.ma_don AND g.luc_giu <= @Moc)
            THEN N'Đã có lượt giữ, hiện hết hiệu lực' ELSE N'Chưa từng giữ tại mốc xem' END AS ghi_nhan
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
WHERE d.trang_thai = 'CHO_KHACH_XAC_NHAN'
  AND NOT EXISTS
  (
      SELECT 1 FROM dbo.LUOT_GIU_PHONG AS g
      WHERE g.ma_don = d.ma_don AND g.luc_giu <= @Moc AND @Moc < g.luc_het_han
        AND (g.luc_ket_thuc IS NULL OR @Moc < g.luc_ket_thuc)
  )
ORDER BY d.ngay_den, d.ma_don;
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
