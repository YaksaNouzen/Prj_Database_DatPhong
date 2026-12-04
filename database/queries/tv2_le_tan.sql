-- TV2 · Truy vấn đọc phục vụ lễ tân
-- Trong SSMS, chọn CSDL đích rồi chạy cả file hoặc từng khối từ DECLARE/WITH đến trước GO.
-- Các tham số mặc định dùng dữ liệu giả trong fixtures/tv2_le_tan_fixture.sql.

-- Q01 · Hôm nay cần xếp những đơn nào, của khách nào, cần hạng gì và ở mấy đêm?
-- Tham số thử @Ngay = 2026-12-04
-- Mỗi dòng: Một đơn chờ xếp có ngày đến trong ngày xem.
-- Kỹ thuật: INNER JOIN đơn, lượt, khách và hạng. Không dùng ngày tạo vì bảng đơn không có cột đó.
DECLARE @Ngay date = '2026-12-04';

SELECT d.ma_don, k.ho_ten, h.ten_hang, d.ngay_den, d.ngay_di,
       DATEDIFF(day, d.ngay_den, d.ngay_di) AS so_dem
FROM dbo.DON_DAT_PHONG AS d
INNER JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
INNER JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
INNER JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
WHERE d.trang_thai = 'CHO_XEP' AND d.ngay_den = @Ngay
ORDER BY d.ngay_den, d.ma_don;
GO

-- Q02 · Phòng đúng hạng nào còn trống suốt kỳ yêu cầu?
-- Tham số thử @MaHang = 1, @TuNgay = 2026-12-10, @DenNgay = 2026-12-12, @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một phòng kinh doanh còn trống cho toàn bộ khoảng đêm.
-- Kỹ thuật: NOT EXISTS trên các nguồn chặn lịch; gồm chặng đang ở và phòng đích hiện hành của gói.
DECLARE @MaHang int = 1, @TuNgay date = '2026-12-10', @DenNgay date = '2026-12-12';
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';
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
-- Tham số thử @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một lượt giữ còn hiệu lực, hết hạn trong (mốc, mốc + 10 phút].
-- Kỹ thuật: Lọc hạn giữ tính sẵn và INNER JOIN lễ tân.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';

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
-- Tham số thử @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một đơn chờ khách, kể cả đơn chưa có lượt giữ nào.
-- Kỹ thuật: NOT EXISTS cho lượt giữ hiệu lực; EXISTS riêng để phân biệt từng có giữ.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';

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

-- Q05 · Khách nào đã đồng ý và lễ tân cần kiểm tra lại điều kiện chốt đơn?
-- Tham số thử @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một đơn còn chờ có lượt giữ ghi nhận khách đồng ý.
-- Kỹ thuật: CROSS APPLY chọn lần đồng ý mới nhất, OUTER APPLY tổng cọc thực nhận ở cấp đơn.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';

SELECT d.ma_don, k.ho_ten, g.ma_giu, p.so_phong, g.luc_khach_dong_y, g.muc_coc_da_bao,
       coc.tong_coc_ghi_nhan, coc.so_khoan_coc,
       CASE WHEN @Moc < g.luc_het_han AND (g.luc_ket_thuc IS NULL OR @Moc < g.luc_ket_thuc)
            THEN 1 ELSE 0 END AS con_giu_tai_moc,
       N'Kiểm tra lại lịch, nguồn giữ và đối soát cọc trước khi chốt' AS viec_can_lam
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
CROSS APPLY
(
    SELECT TOP (1) g.ma_giu, g.ma_phong, g.luc_khach_dong_y, g.muc_coc_da_bao, g.luc_het_han, g.luc_ket_thuc
    FROM dbo.LUOT_GIU_PHONG AS g
    WHERE g.ma_don = d.ma_don AND g.luc_khach_dong_y <= @Moc
    ORDER BY g.luc_khach_dong_y DESC, g.ma_giu DESC
) AS g
JOIN dbo.PHONG AS p ON p.ma_phong = g.ma_phong
OUTER APPLY
(
    SELECT SUM(kc.so_tien_nhan) AS tong_coc_ghi_nhan, COUNT(*) AS so_khoan_coc
    FROM dbo.KHOAN_COC AS kc
    WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @Moc
) AS coc
WHERE d.trang_thai IN ('CHO_KHACH_XAC_NHAN', 'CHO_LE_TAN_XAC_NHAN')
ORDER BY g.luc_khach_dong_y, d.ma_don;
GO

-- Q06 · Mỗi đơn trong danh sách đến có bản xác nhận gần nhất nào tại mốc xem?
-- Tham số thử @TuNgay = 2026-12-04, @DenNgay = 2026-12-05, @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một đơn trong danh sách đến, gồm cả đơn không có bản xác nhận.
-- Kỹ thuật: CTE với ROW_NUMBER; LEFT JOIN giữ đơn thiếu bản xác nhận. Ưu tiên số phiên bản cao nhất đã ghi tại mốc.
DECLARE @TuNgay date = '2026-12-04', @DenNgay date = '2026-12-05';
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';

WITH Den AS
(
    SELECT d.ma_don, d.ma_luot, d.ngay_den, d.trang_thai
    FROM dbo.DON_DAT_PHONG AS d
    WHERE d.ngay_den >= @TuNgay AND d.ngay_den < @DenNgay
      AND d.trang_thai NOT IN ('DA_TRA', 'DA_HUY', 'NO_SHOW')
),
Xep AS
(
    SELECT x.ma_don, x.ma_xac_nhan, x.lan_xac_nhan, x.luc_xac_nhan, x.gio_check_in_thong_bao,
           ROW_NUMBER() OVER (PARTITION BY x.ma_don
                              ORDER BY x.lan_xac_nhan DESC, x.luc_xac_nhan DESC, x.ma_xac_nhan DESC) AS stt
    FROM dbo.XAC_NHAN_DON AS x
    JOIN Den AS d ON d.ma_don = x.ma_don
    WHERE x.luc_xac_nhan <= @Moc
)
SELECT d.ma_don, k.ho_ten, d.ngay_den, d.trang_thai,
       x.ma_xac_nhan, x.lan_xac_nhan, x.luc_xac_nhan, x.gio_check_in_thong_bao
FROM Den AS d
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
LEFT JOIN Xep AS x ON x.ma_don = d.ma_don AND x.stt = 1
ORDER BY d.ngay_den, d.ma_don;
GO

-- Q07 · Đơn đã xác nhận nào dự kiến nhận trong ca, giờ đã báo và phòng có dấu hiệu chưa sẵn sàng không?
-- Tham số thử @TuCa = 2026-12-04 14:00, @DenCa = 16:00, @Moc = 13:30, @GioNhanChuan = 14
-- Mỗi dòng: Một đơn đã xác nhận, chưa mở chặng tại mốc xem, có giờ dự kiến trong ca.
-- Kỹ thuật: OUTER APPLY giữ đơn thiếu xác nhận; kiểm tra riêng phòng kinh doanh, đang ở, bảo trì và dấu vết dọn.
DECLARE @TuCa datetime2(0) = '2026-12-04T14:00:00', @DenCa datetime2(0) = '2026-12-04T16:00:00';
DECLARE @Moc datetime2(0) = '2026-12-04T13:30:00', @GioNhanChuan int = 14;

WITH PhongDangO AS
(
    SELECT c.ma_don, COALESCE(bg.ma_phong_dich, c.ma_phong) AS ma_phong
    FROM dbo.CHANG_LUU_TRU AS c
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
    OUTER APPLY
    (
        SELECT TOP (1) v.ma_phieu_vh, v.ma_phong_dich, v.luc_ban_giao
        FROM dbo.VAN_HANH_PHONG AS v
        WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI' AND v.loai_ban_giao = 'CHUYEN_PHONG'
          AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
          AND v.luc_ban_giao <= @Moc
        ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
    ) AS bg
    WHERE c.gio_vao_thuc_te <= @Moc AND (c.gio_ra_thuc_te IS NULL OR @Moc < c.gio_ra_thuc_te)
)
SELECT d.ma_don, k.ho_ten, p.so_phong, x.gio_check_in_thong_bao,
       lich.gio_du_kien,
       CASE WHEN x.ma_xac_nhan IS NULL THEN 'GIO_CHUAN_THAY_THE' ELSE 'BAN_XAC_NHAN' END AS nguon_gio,
       CASE WHEN p.ma_phong IS NULL OR p.trang_thai_kinh_doanh <> 'DANG_KINH_DOANH' THEN 1 ELSE 0 END AS phong_khong_kinh_doanh,
       CASE WHEN EXISTS (SELECT 1 FROM PhongDangO AS dang_o
                         WHERE dang_o.ma_phong = p.ma_phong AND dang_o.ma_don <> d.ma_don)
            THEN 1 ELSE 0 END AS dang_co_khach_tai_moc,
       CASE WHEN EXISTS
       (
           SELECT 1
           FROM dbo.VAN_HANH_PHONG AS v
           LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
           WHERE v.loai_phieu = 'BT' AND v.trang_thai = 'CHAN_LICH' AND v.luc_lap <= @Moc
             AND COALESCE(v.ma_phong, s.ma_phong) = p.ma_phong
             AND v.tu_ngay <= CONVERT(date, lich.gio_du_kien) AND CONVERT(date, lich.gio_du_kien) < v.den_ngay
       ) THEN 1 ELSE 0 END AS bao_tri_ngay_nhan,
       CASE WHEN p.ma_phong IS NULL THEN 'CHUA_XEP_PHONG'
            WHEN bg_cu.ma_phieu_vh IS NULL THEN 'CHUA_CO_DU_LIEU_BAN_GIAO'
            WHEN don.ma_phieu_vh IS NULL THEN 'THIEU_PHIEU_DON'
            WHEN don.trang_thai = 'DA_DON' AND don.luc_hoan_tat <= @Moc THEN 'DA_DON'
            ELSE 'CHUA_DON_XONG' END AS dau_hieu_don_phong
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
LEFT JOIN dbo.PHONG AS p ON p.ma_phong = d.ma_phong_du_kien
OUTER APPLY
(
    SELECT TOP (1) x.ma_xac_nhan, x.gio_check_in_thong_bao
    FROM dbo.XAC_NHAN_DON AS x
    WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @Moc
    ORDER BY x.lan_xac_nhan DESC, x.luc_xac_nhan DESC, x.ma_xac_nhan DESC
) AS x
CROSS APPLY
(
    SELECT COALESCE(x.gio_check_in_thong_bao,
                    DATEADD(hour, @GioNhanChuan, CONVERT(datetime2(0), d.ngay_den))) AS gio_du_kien
) AS lich
OUTER APPLY
(
    SELECT TOP (1) v.ma_phieu_vh
    FROM dbo.VAN_HANH_PHONG AS v
    LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
    WHERE v.loai_phieu = 'BAN_GIAO' AND COALESCE(v.ma_phong, s.ma_phong) = p.ma_phong
      AND v.luc_ban_giao <= @Moc
    ORDER BY v.luc_ban_giao DESC, v.ma_phieu_vh DESC
) AS bg_cu
LEFT JOIN dbo.VAN_HANH_PHONG AS don ON don.ma_phieu_ban_giao = bg_cu.ma_phieu_vh
     AND don.loai_phieu = 'DON' AND don.luc_lap <= @Moc
WHERE d.trang_thai = 'DA_XAC_NHAN'
  AND lich.gio_du_kien >= @TuCa AND lich.gio_du_kien < @DenCa
  AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                  WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @Moc)
ORDER BY lich.gio_du_kien, d.ma_don;
GO

-- Q08 · Đơn đến muộn nào cần gọi, đang có hẹn hay cần xem xét no-show?
-- Tham số thử @Moc = 2026-12-04 20:00, @TuNgayDen = 2026-12-04, @DenNgayDen = 2026-12-05, @GioNhanChuan = 14, @MaKhongLienLac = KHONG_LIEN_LAC_DUOC
-- Mỗi dòng: Một đơn đã xác nhận mà quá giờ chuẩn và chưa thực hiện bất kỳ kiểu check-in nào.
-- Kỹ thuật: BR26 dùng mốc 6/12 giờ; gộp liên hệ trực tiếp và theo phương án.
-- Theo quy ước nghiệp vụ TV2, BAO_GIA tính là bằng chứng liên lạc, không phải là khách đồng ý hay đã check-in.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';
DECLARE @TuNgayDen date = '2026-12-04', @DenNgayDen date = '2026-12-05';
DECLARE @GioNhanChuan int = 14;
DECLARE @MaKhongLienLac varchar(40) = 'KHONG_LIEN_LAC_DUOC';

WITH LienHe AS
(
    SELECT COALESCE(l.ma_don, p.ma_don) AS ma_don, l.ma_lien_he,
           l.thoi_diem_lien_he, l.kenh_lien_he, l.ket_qua, l.gio_hen_den, l.ma_phuong_an
    FROM dbo.LICH_SU_LIEN_HE AS l
    LEFT JOIN dbo.PHUONG_AN_DOI_PHONG AS p ON p.ma_phuong_an = l.ma_phuong_an
    WHERE l.thoi_diem_lien_he <= @Moc
)
SELECT d.ma_don, k.ho_ten, k.so_dien_thoai, gio.gio_nhan_chuan,
       han.han_6_gio, han.han_12_gio, cuoi.thoi_diem_lien_he, cuoi.ket_qua, hen.gio_hen_den,
       CASE
           WHEN @Moc >= han.han_12_gio THEN 'XEM_XET_NO_SHOW_12H'
           WHEN hen.gio_hen_den IS NOT NULL AND @Moc < hen.gio_hen_den THEN 'DANG_CO_HEN'
           WHEN hen.gio_hen_den IS NOT NULL THEN 'QUA_HEN_CAN_GOI'
           WHEN @Moc >= han.han_6_gio AND cuoi.ma_lien_he IS NULL THEN 'CAN_XAC_MINH_CHUA_CO_NHAT_KY'
           WHEN @Moc >= han.han_6_gio AND cuoi.ket_qua = @MaKhongLienLac AND NOT EXISTS
           (
               SELECT 1 FROM LienHe AS q
               WHERE q.ma_don = d.ma_don AND q.thoi_diem_lien_he >= gio.gio_nhan_chuan
                 AND q.ket_qua <> @MaKhongLienLac
           ) THEN 'XEM_XET_NO_SHOW_6H'
           ELSE 'CAN_GOI_LAI'
       END AS huong_xu_ly
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
CROSS APPLY (SELECT DATEADD(hour, @GioNhanChuan, CONVERT(datetime2(0), d.ngay_den)) AS gio_nhan_chuan) AS gio
CROSS APPLY (SELECT DATEADD(hour, 6, gio.gio_nhan_chuan) AS han_6_gio,
                    DATEADD(hour, 12, gio.gio_nhan_chuan) AS han_12_gio) AS han
OUTER APPLY
(
    SELECT TOP (1) q.ma_lien_he, q.thoi_diem_lien_he, q.ket_qua
    FROM LienHe AS q
    WHERE q.ma_don = d.ma_don AND q.thoi_diem_lien_he >= gio.gio_nhan_chuan
    ORDER BY q.thoi_diem_lien_he DESC, q.ma_lien_he DESC
) AS cuoi
OUTER APPLY
(
    SELECT TOP (1) q.gio_hen_den
    FROM LienHe AS q
    WHERE q.ma_don = d.ma_don AND q.ket_qua = 'HEN_DEN'
      AND q.thoi_diem_lien_he >= CONVERT(datetime2(0), d.ngay_den)
      AND q.gio_hen_den >= gio.gio_nhan_chuan AND q.gio_hen_den <= han.han_12_gio
    ORDER BY q.thoi_diem_lien_he DESC, q.ma_lien_he DESC
) AS hen
WHERE d.trang_thai = 'DA_XAC_NHAN' AND d.ngay_den >= @TuNgayDen AND d.ngay_den < @DenNgayDen
  AND @Moc > gio.gio_nhan_chuan
  AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                  WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @Moc)
ORDER BY han.han_6_gio, d.ma_don;
GO

-- Q09 · Hạng nào có ít nhất N đơn được ghi no-show trong kỳ?
-- Tham số thử @TuLuc = 2026-12-01 00:00, @DenLuc = 2026-12-05 00:00, @N = 2
-- Mỗi dòng: Một hạng có đủ ngưỡng số đơn đóng với trạng thái NO_SHOW.
-- Kỹ thuật: GROUP BY + HAVING. Lọc kỳ theo thời điểm ghi đóng, không suy ra no-show từ giờ nhận.
DECLARE @TuLuc datetime2(0) = '2026-12-01T00:00:00', @DenLuc datetime2(0) = '2026-12-05T00:00:00', @N int = 2;
IF @N IS NULL OR @N < 1
    THROW 52409, N'Ngưỡng no-show phải ít nhất 1.', 1;

SELECT h.ma_hang, h.ten_hang, COUNT(*) AS so_don_no_show
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
WHERE d.trang_thai = 'NO_SHOW' AND d.thoi_diem_dong >= @TuLuc AND d.thoi_diem_dong < @DenLuc
GROUP BY h.ma_hang, h.ten_hang
HAVING COUNT(*) >= @N
ORDER BY so_don_no_show DESC, h.ma_hang;
GO

-- Q10 · Mỗi đơn được liên hệ lần cuối khi nào, qua kênh gì và kết quả gì?
-- Tham số thử @MaDon = NULL (mọi đơn), @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một đơn, kể cả chưa có liên hệ.
-- Kỹ thuật: Truy vấn con tương quan OUTER APPLY với TOP (1); ma_lien_he phá hòa cùng thời điểm.
DECLARE @MaDon int = NULL, @Moc datetime2(0) = '2026-12-04T20:00:00';

WITH LienHe AS
(
    SELECT COALESCE(l.ma_don, p.ma_don) AS ma_don, l.ma_lien_he,
           l.thoi_diem_lien_he, l.kenh_lien_he, l.ket_qua, l.gio_hen_den, l.ma_phuong_an
    FROM dbo.LICH_SU_LIEN_HE AS l
    LEFT JOIN dbo.PHUONG_AN_DOI_PHONG AS p ON p.ma_phuong_an = l.ma_phuong_an
    WHERE l.thoi_diem_lien_he <= @Moc
)
SELECT d.ma_don, lh.ma_lien_he, lh.thoi_diem_lien_he, lh.kenh_lien_he, lh.ket_qua,
       CASE WHEN lh.ma_lien_he IS NULL THEN 'CHUA_CO_LIEN_HE'
            WHEN lh.ma_phuong_an IS NOT NULL THEN 'QUA_PHUONG_AN' ELSE 'TRUC_TIEP_THEO_DON' END AS nguon_lien_he
FROM dbo.DON_DAT_PHONG AS d
OUTER APPLY
(
    SELECT TOP (1) l.ma_lien_he, l.thoi_diem_lien_he, l.kenh_lien_he, l.ket_qua, l.ma_phuong_an
    FROM LienHe AS l
    WHERE l.ma_don = d.ma_don
    ORDER BY l.thoi_diem_lien_he DESC, l.ma_lien_he DESC
) AS lh
WHERE @MaDon IS NULL OR d.ma_don = @MaDon
ORDER BY d.ma_don;
GO

-- Q11 · Phương án nào có dấu vết đã gửi báo giá nhưng khách chưa phản hồi?
-- Tham số thử @Moc = 2026-12-04 20:00, @MaKetQuaBaoGia = BAO_GIA
-- Mỗi dòng: Một phương án còn chờ phản hồi với nhật ký báo giá gắn vào phương án.
-- Kỹ thuật: CROSS APPLY lấy nhật ký báo giá gần nhất theo thời điểm và mã liên hệ.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00', @MaKetQuaBaoGia varchar(40) = 'BAO_GIA';

SELECT a.ma_phuong_an, a.ma_don, k.ho_ten, p.so_phong, n.ho_ten AS le_tan_de_xuat,
       a.luc_de_xuat, l.thoi_diem_lien_he AS luc_ghi_bao_gia, l.ma_lien_he
FROM dbo.PHUONG_AN_DOI_PHONG AS a
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = a.ma_don
JOIN dbo.LUOT_LUU_TRU AS lt ON lt.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = lt.ma_khach
JOIN dbo.PHONG AS p ON p.ma_phong = a.ma_phong_de_xuat
JOIN dbo.NHAN_VIEN AS n ON n.ma_nhan_vien = a.ma_nv_de_xuat
CROSS APPLY
(
    SELECT TOP (1) l.ma_lien_he, l.thoi_diem_lien_he
    FROM dbo.LICH_SU_LIEN_HE AS l
    WHERE l.ma_phuong_an = a.ma_phuong_an AND l.ket_qua = @MaKetQuaBaoGia
      AND l.thoi_diem_lien_he >= a.luc_de_xuat AND l.thoi_diem_lien_he <= @Moc
    ORDER BY l.thoi_diem_lien_he DESC, l.ma_lien_he DESC
) AS l
WHERE a.luc_de_xuat <= @Moc AND (a.luc_phan_hoi IS NULL OR @Moc < a.luc_phan_hoi)
  AND (a.luc_xu_ly IS NULL OR @Moc < a.luc_xu_ly)
  AND d.trang_thai NOT IN ('DA_TRA', 'DA_HUY', 'NO_SHOW')
ORDER BY a.luc_de_xuat, a.ma_phuong_an;
GO

-- Q12 · Phương án nào đã được khách đồng ý nhưng chưa có kết quả áp dụng?
-- Tham số thử @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một phương án đồng ý còn chờ xử lý, gồm phương án không có sự cố.
-- Kỹ thuật: LEFT JOIN sự cố; bỏ phương án đã áp dụng hoặc đã xử lý là không áp dụng tại mốc.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';

SELECT a.ma_phuong_an, a.ma_don, p.so_phong AS phong_de_xuat, a.tu_ngay_de_xuat, a.den_ngay_de_xuat,
       a.luc_phan_hoi, s.ma_su_co, s.mo_ta AS mo_ta_su_co, a.tong_gia_de_xuat
FROM dbo.PHUONG_AN_DOI_PHONG AS a
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = a.ma_don
JOIN dbo.PHONG AS p ON p.ma_phong = a.ma_phong_de_xuat
LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = a.ma_su_co
WHERE a.ket_qua_phan_hoi = 'DONG_Y' AND a.luc_phan_hoi <= @Moc
  AND (a.luc_xu_ly IS NULL OR @Moc < a.luc_xu_ly)
  AND d.trang_thai NOT IN ('DA_TRA', 'DA_HUY', 'NO_SHOW')
ORDER BY a.luc_phan_hoi, a.ma_phuong_an;
GO

-- Q13 · Đơn đang ở theo gói đã chuyển phòng thì hiện thực tế đang ở phòng nào?
-- Tham số thử @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một chặng gói đang mở đã có bàn giao chuyển phòng cùng chặng.
-- Kỹ thuật: CROSS APPLY chọn bàn giao đã xảy ra, thứ tự theo lần bàn giao rồi thời gian và PK.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';

SELECT d.ma_don, c.ma_chang, p0.so_phong AS phong_mo_chang, p1.so_phong AS phong_thuc_te,
       bg.ma_phieu_vh AS phieu_chuyen_gan_nhat, bg.luc_ban_giao
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
JOIN dbo.PHONG AS p0 ON p0.ma_phong = c.ma_phong
CROSS APPLY
(
    SELECT TOP (1) v.ma_phieu_vh, v.ma_phong_dich, v.luc_ban_giao
    FROM dbo.VAN_HANH_PHONG AS v
    WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI' AND v.loai_ban_giao = 'CHUYEN_PHONG'
      AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
      AND v.luc_ban_giao <= @Moc
    ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
) AS bg
JOIN dbo.PHONG AS p1 ON p1.ma_phong = bg.ma_phong_dich
WHERE d.trang_thai = 'DANG_O' AND d.hinh_thuc_tinh_gia = 'THEO_GOI'
  AND c.trang_thai = 'DANG_SU_DUNG' AND c.gio_vao_thuc_te <= @Moc
ORDER BY d.ma_don, c.ma_chang;
GO

-- Q14 · Các chặng theo đêm nối nhau thế nào?
-- Tham số thử Đơn 14.
-- Mỗi dòng: Một chặng và quan hệ với chặng ngay trước.
-- Kỹ thuật: LAG theo mốc tính đêm và khóa chặng.
DECLARE @MaDon int = 14;

WITH CacChang AS
(
    SELECT c.*,
           LAG(c.ma_chang) OVER (ORDER BY c.tu_dem, c.ma_chang) AS ma_chang_truoc,
           LAG(c.den_dem) OVER (ORDER BY c.tu_dem, c.ma_chang) AS den_dem_truoc,
           LAG(c.gio_ra_thuc_te) OVER (ORDER BY c.tu_dem, c.ma_chang) AS gio_ra_truoc
    FROM dbo.CHANG_LUU_TRU AS c
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
    WHERE c.ma_don = @MaDon AND d.hinh_thuc_tinh_gia = 'THEO_DEM'
)
SELECT c.ma_chang, p.so_phong, c.tu_dem, c.den_dem, c.gio_vao_thuc_te, c.gio_ra_thuc_te,
       c.ma_chang_truoc, c.den_dem_truoc, c.gio_ra_truoc,
       CASE WHEN c.ma_chang_truoc IS NULL THEN 'DAU_TIEN'
            WHEN c.tu_dem = c.den_dem_truoc THEN 'NOI_TIEP'
            WHEN c.tu_dem > c.den_dem_truoc THEN 'HO'
            ELSE 'CHONG' END AS noi_tinh_dem,
       CASE WHEN c.ma_chang_truoc IS NULL THEN 'DAU_TIEN'
            WHEN c.gio_ra_truoc IS NULL OR c.gio_vao_thuc_te IS NULL THEN 'THIEU_MOC'
            WHEN c.gio_vao_thuc_te = c.gio_ra_truoc THEN 'NOI_TIEP'
            WHEN c.gio_vao_thuc_te > c.gio_ra_truoc THEN 'HO'
            ELSE 'CHONG' END AS noi_gio_thuc_te
FROM CacChang AS c
JOIN dbo.PHONG AS p ON p.ma_phong = c.ma_phong
ORDER BY c.tu_dem, c.ma_chang;
GO

-- Q15 · Đơn nào nhận phòng từ xa trong ca và ai ghi nhận?
-- Tham số thử Ca 04/12/2026 14:00–16:00.
-- Mỗi dòng: Một lần mở chặng bằng nhận phòng từ xa.
-- Kỹ thuật: INNER JOIN, lọc khoảng giờ nửa mở.
DECLARE @TuLuc datetime2(0) = '2026-12-04T14:00:00',
        @DenLuc datetime2(0) = '2026-12-04T16:00:00';

SELECT d.ma_don, c.ma_chang, p.so_phong, c.gio_vao_thuc_te, nv.ma_nhan_vien, nv.ho_ten
FROM dbo.CHANG_LUU_TRU AS c
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
JOIN dbo.PHONG AS p ON p.ma_phong = c.ma_phong
JOIN dbo.NHAN_VIEN AS nv ON nv.ma_nhan_vien = c.ma_nv_mo
WHERE c.hinh_thuc_bat_dau = 'TU_XA'
  AND c.gio_vao_thuc_te >= @TuLuc AND c.gio_vao_thuc_te < @DenLuc
ORDER BY c.gio_vao_thuc_te, c.ma_chang;
GO

-- Q16 · Mỗi đêm gia hạn còn bao nhiêu phòng, có phòng cụ thể xuyên suốt không?
-- Tham số thử Đơn 18, [05/12/2026, 07/12/2026), mốc 04/12 20:00.
-- Mỗi dòng: Một đêm, số phòng trống và kết quả xuyên suốt toàn kỳ.
-- Kỹ thuật: CTE đệ quy, NOT EXISTS, GROUP BY theo từng phòng.
DECLARE @MaDon int = 18, @TuNgay date = '2026-12-05', @DenNgay date = '2026-12-07',
        @Moc datetime2(0) = '2026-12-04T20:00:00';

IF @TuNgay IS NULL OR @DenNgay IS NULL OR DATEDIFF(day, @TuNgay, @DenNgay) NOT BETWEEN 1 AND 90
    THROW 51016, N'Khoảng gia hạn cần từ 1 đến 90 đêm.', 1;

DECLARE @NgayKetThucChang date;
SELECT @NgayKetThucChang = c.den_dem
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
WHERE d.ma_don = @MaDon AND d.hinh_thuc_tinh_gia = 'THEO_DEM'
  AND d.trang_thai = 'DANG_O' AND c.trang_thai = 'DANG_SU_DUNG'
  AND c.gio_vao_thuc_te <= @Moc;

IF @NgayKetThucChang IS NULL
    THROW 51017, N'Cần đơn theo đêm đang ở và có chặng mở. Khách ở gói tạo lượt và đơn mới theo BR30.', 1;

IF @TuNgay <> @NgayKetThucChang
    THROW 51018, N'Kỳ gia hạn phải bắt đầu đúng ngày kết thúc chặng hiện tại. Nếu bắt đầu sau ngày đó, xử lý như kỳ ở mới.', 1;

WITH Dem AS
(
    SELECT @TuNgay AS ngay
    UNION ALL
    SELECT DATEADD(day, 1, ngay) FROM Dem WHERE DATEADD(day, 1, ngay) < @DenNgay
),
LichChan AS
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
),
PhongTrongTheoDem AS
(
    SELECT n.ngay, p.ma_phong
    FROM Dem AS n
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = @MaDon
    JOIN dbo.PHONG AS p ON p.ma_hang = d.ma_hang
    WHERE p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
      AND NOT EXISTS
      (
          SELECT 1 FROM LichChan AS l
          WHERE l.ma_phong = p.ma_phong
            AND l.tu_ngay < DATEADD(day, 1, n.ngay) AND n.ngay < l.den_ngay
      )
),
PhongXuyenSuot AS
(
    SELECT ma_phong
    FROM PhongTrongTheoDem
    GROUP BY ma_phong
    HAVING COUNT(*) = DATEDIFF(day, @TuNgay, @DenNgay)
),
TongTheoDem AS
(
    SELECT ngay, COUNT(*) AS so_phong_trong_dem
    FROM PhongTrongTheoDem GROUP BY ngay
),
TongToanKy AS
(
    SELECT COUNT(*) AS so_phong_xuyen_suot, MIN(ma_phong) AS ma_phong_vi_du
    FROM PhongXuyenSuot
)
SELECT n.ngay, COALESCE(td.so_phong_trong_dem, 0) AS so_phong_trong_dem,
       tk.so_phong_xuyen_suot, p.so_phong AS phong_xuyen_suot_vi_du
FROM Dem AS n
LEFT JOIN TongTheoDem AS td ON td.ngay = n.ngay
CROSS JOIN TongToanKy AS tk
LEFT JOIN dbo.PHONG AS p ON p.ma_phong = tk.ma_phong_vi_du
ORDER BY n.ngay
OPTION (MAXRECURSION 90);
GO

-- Q17 · Đơn đang ở dự kiến trả trong ca gồm phòng nào và chặng nào còn mở?
-- Tham số thử Ca 11/12/2026 08:00–16:00, giờ trả chuẩn 12:00, mốc 04/12 20:00.
-- Mỗi dòng: Một đơn đang ở và chặng đang mở.
-- Kỹ thuật: OUTER APPLY TOP (1) để lấy phòng bàn giao trong kỳ gói.
DECLARE @TuLuc datetime2(0) = '2026-12-11T08:00:00',
        @DenLuc datetime2(0) = '2026-12-11T16:00:00',
        @GioTraChuan time(0) = '12:00:00',
        @Moc datetime2(0) = '2026-12-04T20:00:00';

SELECT d.ma_don, c.ma_chang, p.so_phong AS phong_thuc_te,
       c.den_dem AS ngay_tra_theo_chang, d.ngay_di AS ngay_di_tren_don,
       gt.gio_tra_du_kien, bg.ma_phieu_vh
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
OUTER APPLY
(
    SELECT TOP (1) v.ma_phieu_vh, v.ma_phong_dich, v.luc_ban_giao
    FROM dbo.VAN_HANH_PHONG AS v
    WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI' AND v.loai_ban_giao = 'CHUYEN_PHONG'
      AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
      AND v.luc_ban_giao <= @Moc
    ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
) AS bg
JOIN dbo.PHONG AS p ON p.ma_phong = COALESCE(bg.ma_phong_dich, c.ma_phong)
CROSS APPLY
(
    VALUES (DATEADD(second, DATEDIFF(second, CAST('00:00:00' AS time), @GioTraChuan),
                    CAST(c.den_dem AS datetime2(0))))
) AS gt(gio_tra_du_kien)
WHERE d.trang_thai = 'DANG_O' AND c.trang_thai = 'DANG_SU_DUNG'
  AND c.gio_vao_thuc_te <= @Moc
  AND gt.gio_tra_du_kien >= @TuLuc AND gt.gio_tra_du_kien < @DenLuc
ORDER BY gt.gio_tra_du_kien, d.ma_don, c.ma_chang;
GO

-- Q18 · Đơn nào trả sớm, còn bao nhiêu đêm so với lịch áp dụng?
-- Tham số thử Đóng đơn từ 03/12/2026 đến trước 04/12/2026.
-- Mỗi dòng: Một đơn trả sớm đã xác định hoặc một đơn thiếu lịch sử để kết luận.
-- Kỹ thuật: OUTER APPLY, LEFT JOIN nguồn xác nhận, CASE.
DECLARE @TuLuc datetime2(0) = '2026-12-03T00:00:00',
        @DenLuc datetime2(0) = '2026-12-04T00:00:00';

WITH DoiChieu AS
(
    SELECT d.ma_don, d.thoi_diem_dong, cuoi.ma_chang, cuoi.gio_ra_thuc_te,
           cuoi.den_dem, x.ma_xac_nhan,
           COALESCE(pa.den_ngay_de_xuat, g.ngay_di_giu) AS ngay_tra_theo_nguon_xn,
           CASE WHEN vao.gio_vao_dau IS NULL OR cuoi.gio_ra_thuc_te IS NULL
                    THEN 'THIEU_MOC_CHANG'
                WHEN x.ma_xac_nhan IS NULL THEN 'THIEU_XAC_NHAN'
                WHEN EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                             WHERE c.ma_don = d.ma_don AND c.hinh_thuc_bat_dau = 'GIA_HAN')
                    THEN 'THIEU_LICH_SU_GIA_HAN'
                WHEN COALESCE(pa.den_ngay_de_xuat, g.ngay_di_giu) IS NULL THEN 'THIEU_LICH_NGUON'
                WHEN CONVERT(date, cuoi.gio_ra_thuc_te) < COALESCE(pa.den_ngay_de_xuat, g.ngay_di_giu)
                    THEN 'TRA_SOM'
                ELSE 'KHONG_TRA_SOM' END AS ket_qua
    FROM dbo.DON_DAT_PHONG AS d
    OUTER APPLY
    (
        SELECT MIN(c.gio_vao_thuc_te) AS gio_vao_dau
        FROM dbo.CHANG_LUU_TRU AS c WHERE c.ma_don = d.ma_don
    ) AS vao
    OUTER APPLY
    (
        SELECT TOP (1) c.ma_chang, c.gio_ra_thuc_te, c.den_dem
        FROM dbo.CHANG_LUU_TRU AS c WHERE c.ma_don = d.ma_don
        ORDER BY c.tu_dem DESC, c.gio_vao_thuc_te DESC, c.ma_chang DESC
    ) AS cuoi
    OUTER APPLY
    (
        SELECT TOP (1) x.ma_xac_nhan, x.ma_giu, x.ma_phuong_an
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= vao.gio_vao_dau
        ORDER BY x.lan_xac_nhan DESC, x.luc_xac_nhan DESC, x.ma_xac_nhan DESC
    ) AS x
    LEFT JOIN dbo.LUOT_GIU_PHONG AS g ON g.ma_giu = x.ma_giu AND g.ma_don = d.ma_don
    LEFT JOIN dbo.PHUONG_AN_DOI_PHONG AS pa ON pa.ma_phuong_an = x.ma_phuong_an AND pa.ma_don = d.ma_don
    WHERE d.trang_thai = 'DA_TRA' AND d.thoi_diem_dong >= @TuLuc AND d.thoi_diem_dong < @DenLuc
)
SELECT ma_don, ma_xac_nhan, ma_chang, ngay_tra_theo_nguon_xn, gio_ra_thuc_te, den_dem,
       CASE WHEN ket_qua = 'TRA_SOM' THEN
                DATEDIFF(day, CONVERT(date, gio_ra_thuc_te), ngay_tra_theo_nguon_xn) END AS so_dem_con_theo_lich,
       ket_qua
FROM DoiChieu
WHERE ket_qua <> 'KHONG_TRA_SOM'
ORDER BY thoi_diem_dong, ma_don;
GO

-- Q19 · Lượt nào có đơn đã trả và đơn khác còn đang ở?
-- Tham số thử Không lọc thời gian, đọc trạng thái hiện hành.
-- Mỗi dòng: Một lượt và số đơn theo trạng thái.
-- Kỹ thuật: GROUP BY và đếm có điều kiện trực tiếp từ đơn.
WITH TongDon AS
(
    SELECT ma_luot, COUNT(*) AS so_don,
           COUNT(CASE WHEN trang_thai = 'DA_TRA' THEN 1 END) AS so_don_da_tra,
           COUNT(CASE WHEN trang_thai = 'DANG_O' THEN 1 END) AS so_don_dang_o
    FROM dbo.DON_DAT_PHONG
    GROUP BY ma_luot
    HAVING COUNT(CASE WHEN trang_thai = 'DA_TRA' THEN 1 END) > 0
       AND COUNT(CASE WHEN trang_thai = 'DANG_O' THEN 1 END) > 0
)
SELECT l.ma_luot, k.ho_ten, t.so_don, t.so_don_da_tra, t.so_don_dang_o
FROM TongDon AS t
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = t.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
ORDER BY l.ma_luot;
GO

-- Q20 · Đơn đã xác nhận lại từ phương án đổi phòng, giờ báo thay đổi thế nào?
-- Tham số thử [04/12/2026 00:00, 05/12/2026 00:00), mốc 04/12 20:00.
-- Mỗi dòng: Một phiên bản xác nhận lại phát sinh từ phương án đổi phòng.
-- Kỹ thuật: CTE thường và LAG trước khi lọc phiên bản.
DECLARE @TuLuc datetime2(0) = '2026-12-04T00:00:00',
        @DenLuc datetime2(0) = '2026-12-05T00:00:00',
        @Moc datetime2(0) = '2026-12-04T20:00:00';

WITH PhienBan AS
(
    SELECT x.ma_don, x.ma_xac_nhan, x.lan_xac_nhan, x.luc_xac_nhan, x.ma_phuong_an,
           x.gio_check_in_thong_bao,
           LAG(x.ma_xac_nhan) OVER
               (PARTITION BY x.ma_don ORDER BY x.lan_xac_nhan, x.luc_xac_nhan, x.ma_xac_nhan) AS ma_xac_nhan_truoc,
           LAG(x.gio_check_in_thong_bao) OVER
               (PARTITION BY x.ma_don ORDER BY x.lan_xac_nhan, x.luc_xac_nhan, x.ma_xac_nhan) AS gio_bao_truoc
    FROM dbo.XAC_NHAN_DON AS x
    WHERE x.luc_xac_nhan <= @Moc
)
SELECT x.ma_don, x.ma_xac_nhan, x.lan_xac_nhan, x.ma_phuong_an, x.luc_xac_nhan,
       x.ma_xac_nhan_truoc, x.gio_bao_truoc, x.gio_check_in_thong_bao,
       DATEDIFF_BIG(minute, x.gio_bao_truoc, x.gio_check_in_thong_bao) AS thay_doi_phut
FROM PhienBan AS x
WHERE x.lan_xac_nhan > 1 AND x.ma_phuong_an IS NOT NULL
  AND x.luc_xac_nhan >= @TuLuc AND x.luc_xac_nhan < @DenLuc
ORDER BY x.luc_xac_nhan, x.ma_don, x.lan_xac_nhan;
GO
