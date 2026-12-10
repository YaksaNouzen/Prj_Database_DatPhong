-- TV5 · Quản lý · 20 truy vấn nghiệp vụ (Q01–Q20)
-- Chạy trên CSDL thử đã nạp fixture: database/queries/fixtures/tv5_quan_ly_fixture.sql
-- Mỗi khối có: câu hỏi nghiệp vụ, kỹ thuật SQL, tham số. Chọn cả khối trong SSMS rồi Execute,
-- hoặc chạy cả file (GO tách các khối nên biến khai báo lại được ở mỗi khối).
--
-- Bảng kỹ thuật bắt buộc theo đề:
--   JOIN ≥ 3 bảng ........ Q07, Q10, Q15        OUTER JOIN ........... Q01, Q02, Q14, Q15, Q18
--   GROUP BY + HAVING .... Q12, Q16             Truy vấn con tương quan Q19 (và Q06)
--   CTE thường ........... Q08, Q09, Q19        CTE đệ quy ........... Q05, Q06
--   Window function ...... Q04, Q07, Q09, Q13   Phép chia / NOT EXISTS Q20 (chia), Q03, Q11
SET NOCOUNT ON;
GO

/* Q01 · Mỗi hạng phòng đang có bao nhiêu phòng kinh doanh và bao nhiêu phòng ngừng?
   Kỹ thuật: LEFT JOIN (hạng chưa có phòng vẫn hiện với số 0), đếm có điều kiện bằng SUM(CASE).
   Vì sao COUNT(p.ma_phong) chứ không COUNT(*)? Với LEFT JOIN, hạng không có phòng vẫn sinh
   1 dòng với p.* = NULL; COUNT(*) sẽ đếm thành 1, còn COUNT(cột) bỏ qua NULL → 0.            */
SELECT h.ma_hang, h.ten_hang, h.trang_thai AS trang_thai_ban,
       COUNT(p.ma_phong) AS tong_phong,
       SUM(CASE WHEN p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'  THEN 1 ELSE 0 END) AS dang_kinh_doanh,
       SUM(CASE WHEN p.trang_thai_kinh_doanh = 'NGUNG_KINH_DOANH' THEN 1 ELSE 0 END) AS ngung_kinh_doanh
FROM dbo.HANG_PHONG AS h
LEFT JOIN dbo.PHONG AS p ON p.ma_hang = h.ma_hang
GROUP BY h.ma_hang, h.ten_hang, h.trang_thai
ORDER BY h.ma_hang;
GO

/* Q02 · Tại một ngày, mỗi hạng đang mở bán có giá thường và giá lễ là bao nhiêu?
   Kỹ thuật: LEFT JOIN với điều kiện thời gian đặt trong ON; "xoay" 2 loại đêm thành 2 cột bằng MAX(CASE).
   Điều kiện hiệu lực nửa mở: tu_ngay <= @Ngay < den_ngay (den_ngay NULL = chưa hết hạn).          */
DECLARE @Ngay date = '2026-12-05';
SELECT h.ma_hang, h.ten_hang,
       MAX(CASE WHEN g.loai_dem = 'THUONG' THEN g.don_gia END) AS gia_thuong,
       MAX(CASE WHEN g.loai_dem = 'LE'     THEN g.don_gia END) AS gia_le
FROM dbo.HANG_PHONG AS h
LEFT JOIN dbo.BANG_GIA_PHONG AS g
       ON g.ma_hang = h.ma_hang
      AND g.tu_ngay <= @Ngay AND (g.den_ngay IS NULL OR @Ngay < g.den_ngay)
WHERE h.trang_thai = 'MO_BAN'
GROUP BY h.ma_hang, h.ten_hang
ORDER BY h.ma_hang;
GO

/* Q03 · Hạng nào đang mở bán nhưng THIẾU cấu hình giá cho một loại đêm tại ngày @Ngay?
   (Thiếu giá thì lễ tân không báo giá được — TV2 sẽ báo lỗi 53008.)
   Kỹ thuật: CROSS JOIN tạo mọi cặp (hạng, loại đêm) "lẽ ra phải có", rồi NOT EXISTS tìm cặp không có giá. */
DECLARE @Ngay date = '2026-12-05';
SELECT h.ma_hang, h.ten_hang, ld.loai_dem AS loai_dem_thieu_gia
FROM dbo.HANG_PHONG AS h
CROSS JOIN (VALUES ('THUONG'), ('LE')) AS ld(loai_dem)
WHERE h.trang_thai = 'MO_BAN'
  AND NOT EXISTS (SELECT 1 FROM dbo.BANG_GIA_PHONG AS g
                  WHERE g.ma_hang = h.ma_hang AND g.loai_dem = ld.loai_dem
                    AND g.tu_ngay <= @Ngay AND (g.den_ngay IS NULL OR @Ngay < g.den_ngay))
ORDER BY h.ma_hang, ld.loai_dem;
GO

/* Q04 · Lịch sử thay đổi giá: mỗi lần đổi giá tăng/giảm bao nhiêu phần trăm so với lần trước?
   Kỹ thuật: window function LAG() — lấy giá của dòng TRƯỚC trong cùng nhóm (hạng, loại đêm)
   theo thứ tự tu_ngay, mà không cần tự JOIN bảng với chính nó.                                  */
SELECT g.ma_hang, h.ten_hang, g.loai_dem, g.tu_ngay, g.den_ngay, g.don_gia,
       LAG(g.don_gia) OVER (PARTITION BY g.ma_hang, g.loai_dem ORDER BY g.tu_ngay) AS gia_truoc,
       CONVERT(decimal(6,2),
           100.0 * (g.don_gia - LAG(g.don_gia) OVER (PARTITION BY g.ma_hang, g.loai_dem ORDER BY g.tu_ngay))
           / NULLIF(LAG(g.don_gia) OVER (PARTITION BY g.ma_hang, g.loai_dem ORDER BY g.tu_ngay), 0)) AS phan_tram_thay_doi
FROM dbo.BANG_GIA_PHONG AS g
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = g.ma_hang
ORDER BY g.ma_hang, g.loai_dem, g.tu_ngay;
GO

/* Q05 · Gom các ngày lễ LIÊN TIẾP thành từng dịp: dịp bắt đầu ngày nào, kết thúc ngày nào, dài mấy ngày?
   (Quản lý cần biết để đặt mức cọc 100% cho cả dịp — BR22.)
   Kỹ thuật: CTE ĐỆ QUY.
     - Phần neo (anchor): ngày lễ là NGÀY ĐẦU dịp = hôm trước nó không phải ngày lễ.
     - Phần đệ quy: từ ngày hiện tại, nối sang ngày hôm sau NẾU hôm sau cũng là ngày lễ.
     - Lặp đến khi không nối được nữa. Mỗi dòng mang theo ngay_bat_dau của dịp.              */
WITH Dip AS
(
    SELECT l.ngay_le AS ngay_bat_dau, l.ngay_le AS ngay_hien_tai, 1 AS so_ngay
    FROM dbo.LICH_NGAY_LE AS l
    WHERE NOT EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE AS t WHERE t.ngay_le = DATEADD(day, -1, l.ngay_le))
    UNION ALL
    SELECT d.ngay_bat_dau, n.ngay_le, d.so_ngay + 1
    FROM Dip AS d
    JOIN dbo.LICH_NGAY_LE AS n ON n.ngay_le = DATEADD(day, 1, d.ngay_hien_tai)
)
SELECT ngay_bat_dau,
       MAX(ngay_hien_tai) AS ngay_ket_thuc,
       MAX(so_ngay)       AS so_ngay_le
FROM Dip
GROUP BY ngay_bat_dau
ORDER BY ngay_bat_dau
OPTION (MAXRECURSION 366);
GO

/* Q06 · Công suất phòng từng ngày trong kỳ [@Tu, @Den): mỗi đêm bao nhiêu phòng có khách,
   bao nhiêu phòng bán được (trừ bảo trì), tỷ lệ bao nhiêu phần trăm?
   Kỹ thuật: CTE ĐỆ QUY sinh lịch từng ngày (bảng không có sẵn danh sách ngày),
   rồi truy vấn con tương quan đếm theo từng ngày d.ngay.                                         */
DECLARE @Tu date = '2026-12-01', @Den date = '2026-12-08';
WITH Lich AS
(
    SELECT @Tu AS ngay
    UNION ALL
    SELECT DATEADD(day, 1, ngay) FROM Lich WHERE DATEADD(day, 1, ngay) < @Den
),
TheoNgay AS
(
    SELECT d.ngay,
           (SELECT COUNT(*) FROM dbo.CHANG_LUU_TRU AS c
            JOIN dbo.PHONG AS p ON p.ma_phong = c.ma_phong
            WHERE p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
              AND c.tu_dem <= d.ngay AND d.ngay < c.den_dem) AS phong_co_khach,
           (SELECT COUNT(*) FROM dbo.PHONG AS p
            WHERE p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
              AND NOT EXISTS (SELECT 1 FROM dbo.VAN_HANH_PHONG AS v
                              LEFT JOIN dbo.SU_CO_PHONG AS sc ON sc.ma_su_co = v.ma_su_co
                              WHERE COALESCE(v.ma_phong, sc.ma_phong) = p.ma_phong
                                AND v.tu_ngay IS NOT NULL AND v.trang_thai <> 'DA_HUY'
                                AND v.tu_ngay <= d.ngay AND d.ngay < v.den_ngay)) AS phong_ban_duoc
    FROM Lich AS d
)
SELECT ngay, phong_co_khach, phong_ban_duoc,
       CONVERT(decimal(5,2), 100.0 * phong_co_khach / NULLIF(phong_ban_duoc, 0)) AS cong_suat_phan_tram
FROM TheoNgay
ORDER BY ngay
OPTION (MAXRECURSION 366);
GO

/* Q07 · Trong kỳ, doanh thu tiền phòng (theo đơn giá đã chốt của chặng) của mỗi hạng là bao nhiêu,
   hạng nào đứng đầu?
   Kỹ thuật: JOIN 4 bảng (chặng → đơn → phòng → hạng), tính số đêm giao với kỳ, RANK().
   Lưu ý: dùng don_gia_ap_dung của CHẶNG (giá đã chốt), không dùng bảng giá hiện tại (BR09).   */
DECLARE @Tu date = '2026-11-01', @Den date = '2026-12-08';
SELECT h.ma_hang, h.ten_hang,
       SUM(DATEDIFF(day, CASE WHEN c.tu_dem > @Tu THEN c.tu_dem ELSE @Tu END,
                         CASE WHEN c.den_dem < @Den THEN c.den_dem ELSE @Den END)) AS so_dem_ban,
       SUM(c.don_gia_ap_dung * DATEDIFF(day, CASE WHEN c.tu_dem > @Tu THEN c.tu_dem ELSE @Tu END,
                                             CASE WHEN c.den_dem < @Den THEN c.den_dem ELSE @Den END)) AS doanh_thu_phong,
       RANK() OVER (ORDER BY SUM(c.don_gia_ap_dung * DATEDIFF(day, CASE WHEN c.tu_dem > @Tu THEN c.tu_dem ELSE @Tu END,
                                             CASE WHEN c.den_dem < @Den THEN c.den_dem ELSE @Den END)) DESC) AS xep_hang
FROM dbo.CHANG_LUU_TRU AS c
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don  = c.ma_don
JOIN dbo.PHONG         AS p ON p.ma_phong = c.ma_phong
JOIN dbo.HANG_PHONG    AS h ON h.ma_hang  = p.ma_hang
WHERE c.tu_dem < @Den AND @Tu < c.den_dem
  AND c.don_gia_ap_dung IS NOT NULL                -- đơn theo gói không có đơn giá đêm
GROUP BY h.ma_hang, h.ten_hang
ORDER BY xep_hang;
GO

/* Q08 · Tiền thực nhận trong kỳ chia theo phương thức thanh toán (tiền mặt, thẻ, chuyển khoản)?
   Kỹ thuật: CTE thường gom 2 nguồn tiền vào bằng UNION ALL, rồi GROUP BY.
   (Tiền hoàn không có phương thức trong bảng XU_LY_COC nên báo riêng ở Q09/ufn_TV5_TienThucThu.) */
DECLARE @TuLuc datetime2(0) = '2026-11-01', @DenLuc datetime2(0) = '2026-12-08';
WITH TienVao AS
(
    SELECT phuong_thuc, so_tien_nhan AS so_tien, 'COC' AS nguon FROM dbo.KHOAN_COC
    WHERE luc_nhan >= @TuLuc AND luc_nhan < @DenLuc
    UNION ALL
    SELECT phuong_thuc, so_tien_thu, 'THU' FROM dbo.KHOAN_THU
    WHERE luc_thu >= @TuLuc AND luc_thu < @DenLuc
)
SELECT phuong_thuc,
       COUNT(*)                                        AS so_giao_dich,
       SUM(CASE WHEN nguon = 'COC' THEN so_tien ELSE 0 END) AS tu_coc,
       SUM(CASE WHEN nguon = 'THU' THEN so_tien ELSE 0 END) AS tu_thu,
       SUM(so_tien)                                    AS tong
FROM TienVao
GROUP BY phuong_thuc
ORDER BY tong DESC;
GO

/* Q09 · Theo từng ngày: tiền ròng là bao nhiêu, lũy kế từ đầu kỳ, và ngày đó cao hơn hay thấp hơn
   trung bình các ngày có giao dịch?
   Kỹ thuật: CTE thường đọc view v_TV5_TienThucThuTheoNgay; window SUM() OVER (ORDER BY) = lũy kế;
   AVG() OVER () = trung bình trên toàn bộ kết quả (không cần GROUP BY lại).                      */
DECLARE @Tu date = '2026-11-01', @Den date = '2026-12-08';
WITH Ngay AS
(
    SELECT ngay, tien_rong FROM dbo.v_TV5_TienThucThuTheoNgay
    WHERE ngay >= @Tu AND ngay < @Den
)
SELECT ngay, tien_rong,
       SUM(tien_rong) OVER (ORDER BY ngay ROWS UNBOUNDED PRECEDING) AS luy_ke,
       CONVERT(decimal(19,0), AVG(tien_rong) OVER ())                AS trung_binh_ngay,
       CASE WHEN tien_rong > AVG(tien_rong) OVER () THEN N'Cao hơn TB' ELSE N'Không cao hơn TB' END AS so_voi_tb
FROM Ngay
ORDER BY ngay;
GO

/* Q10 · Tại thời điểm @Luc, ai đang giữ vai trò gì, ở bộ phận nào, do ai phân công?
   Kỹ thuật: JOIN 3 bảng (NHAN_VIEN, PHAN_CONG_VAI_TRO, VAI_TRO) + 2 LEFT JOIN
   (bộ phận có thể NULL = toàn khách sạn; người phân công có thể NULL = dữ liệu khởi tạo).
   NHAN_VIEN xuất hiện 2 lần với 2 bí danh khác nhau (nv = người được giao, ng = người giao).   */
DECLARE @Luc datetime2(0) = '2026-12-05T10:00:00';
SELECT nv.ma_nhan_vien, nv.ho_ten, vt.ten_vai_tro,
       ISNULL(bp.ten_bo_phan, N'(Toàn khách sạn)') AS bo_phan,
       pc.tu_luc, ng.ho_ten AS nguoi_phan_cong
FROM dbo.NHAN_VIEN         AS nv
JOIN dbo.PHAN_CONG_VAI_TRO AS pc ON pc.ma_nhan_vien = nv.ma_nhan_vien
JOIN dbo.VAI_TRO           AS vt ON vt.ma_vai_tro   = pc.ma_vai_tro
LEFT JOIN dbo.BO_PHAN      AS bp ON bp.ma_bo_phan   = pc.ma_bo_phan
LEFT JOIN dbo.NHAN_VIEN    AS ng ON ng.ma_nhan_vien = pc.ma_nv_phan_cong
WHERE nv.trang_thai = 'HOAT_DONG'
  AND pc.tu_luc <= @Luc AND (pc.den_luc IS NULL OR @Luc < pc.den_luc)
ORDER BY nv.ma_nhan_vien;
GO

/* Q11 · Nhân viên nào đang hoạt động nhưng CHƯA có vai trò nào hiệu lực (không làm được việc gì)?
   Kỹ thuật: NOT EXISTS — "không tồn tại phân công nào còn hiệu lực cho người này".            */
DECLARE @Luc datetime2(0) = '2026-12-05T10:00:00';
SELECT nv.ma_nhan_vien, nv.ho_ten, nv.sql_login
FROM dbo.NHAN_VIEN AS nv
WHERE nv.trang_thai = 'HOAT_DONG'
  AND NOT EXISTS (SELECT 1 FROM dbo.PHAN_CONG_VAI_TRO AS pc
                  WHERE pc.ma_nhan_vien = nv.ma_nhan_vien
                    AND pc.tu_luc <= @Luc AND (pc.den_luc IS NULL OR @Luc < pc.den_luc));
GO

/* Q12 · Bộ phận nào có từ @N nhân viên trở lên đang được phân công?
   Kỹ thuật: GROUP BY + HAVING. WHERE lọc TỪNG DÒNG trước khi nhóm; HAVING lọc NHÓM sau khi đếm.
   COUNT(DISTINCT) vì một người có thể có 2 vai trò trong cùng bộ phận.                          */
DECLARE @Luc datetime2(0) = '2026-12-05T10:00:00', @N int = 2;
SELECT bp.ma_bo_phan, bp.ten_bo_phan, COUNT(DISTINCT pc.ma_nhan_vien) AS so_nhan_vien
FROM dbo.BO_PHAN AS bp
JOIN dbo.PHAN_CONG_VAI_TRO AS pc ON pc.ma_bo_phan = bp.ma_bo_phan
JOIN dbo.NHAN_VIEN AS nv ON nv.ma_nhan_vien = pc.ma_nhan_vien AND nv.trang_thai = 'HOAT_DONG'
WHERE pc.tu_luc <= @Luc AND (pc.den_luc IS NULL OR @Luc < pc.den_luc)
GROUP BY bp.ma_bo_phan, bp.ten_bo_phan
HAVING COUNT(DISTINCT pc.ma_nhan_vien) >= @N;
GO

/* Q13 · Quá trình công tác: với mỗi lần phân công, vai trò TIẾP THEO của người đó là gì
   và giữ vai trò hiện tại bao nhiêu ngày?
   Kỹ thuật: window LEAD() — lấy giá trị của dòng SAU trong cùng nhân viên theo thời gian;
   ROW_NUMBER() đánh số thứ tự lần phân công.                                                    */
SELECT nv.ho_ten,
       ROW_NUMBER() OVER (PARTITION BY pc.ma_nhan_vien ORDER BY pc.tu_luc) AS lan_thu,
       vt.ten_vai_tro, pc.tu_luc, pc.den_luc,
       DATEDIFF(day, pc.tu_luc, pc.den_luc) AS so_ngay_giu,          -- NULL nếu còn đang giữ
       LEAD(vt.ten_vai_tro) OVER (PARTITION BY pc.ma_nhan_vien ORDER BY pc.tu_luc) AS vai_tro_tiep_theo
FROM dbo.PHAN_CONG_VAI_TRO AS pc
JOIN dbo.NHAN_VIEN AS nv ON nv.ma_nhan_vien = pc.ma_nhan_vien
JOIN dbo.VAI_TRO   AS vt ON vt.ma_vai_tro   = pc.ma_vai_tro
ORDER BY nv.ma_nhan_vien, lan_thu;
GO

/* Q14 · Sự cố nào chưa có quyết định xử lý của quản lý, đã tồn đọng bao nhiêu giờ tính đến @Moc?
   Kỹ thuật: LEFT JOIN ... WHERE bên phải IS NULL (anti-join), một cách khác để viết NOT EXISTS. */
DECLARE @Moc datetime2(0) = '2026-12-05T12:00:00';
SELECT sc.ma_su_co, p.so_phong, sc.mo_ta, sc.thoi_diem_ghi_nhan,
       nv.ho_ten AS nguoi_ghi_nhan,
       DATEDIFF(hour, sc.thoi_diem_ghi_nhan, @Moc) AS so_gio_ton_dong
FROM dbo.SU_CO_PHONG AS sc
JOIN dbo.PHONG       AS p  ON p.ma_phong      = sc.ma_phong
JOIN dbo.NHAN_VIEN   AS nv ON nv.ma_nhan_vien = sc.ma_nv_ghi_nhan
LEFT JOIN dbo.XU_LY_SU_CO AS xl ON xl.ma_su_co = sc.ma_su_co
WHERE xl.ma_xu_ly_su_co IS NULL
  AND sc.thoi_diem_ghi_nhan <= @Moc
ORDER BY so_gio_ton_dong DESC;
GO

/* Q15 · Danh sách hồ sơ bồi thường CHỜ DUYỆT: nguồn từ sự cố hay phản hồi, phòng nào, khách nào?
   Kỹ thuật: JOIN nhiều bảng (bồi thường → đơn → lượt → khách) + LEFT JOIN 2 nhánh nguồn tùy chọn
   (một hồ sơ có thể đến từ quyết định xử lý sự cố HOẶC từ phản hồi).                               */
SELECT bt.ma_boi_thuong, bt.loai_ho_tro, bt.gia_tri, bt.ly_do,
       CASE WHEN bt.ma_xu_ly_su_co IS NOT NULL THEN N'Sự cố' ELSE N'Phản hồi' END AS nguon,
       sc.mo_ta   AS mo_ta_su_co,
       ph_p.so_phong AS phong_su_co,
       ph.noi_dung AS noi_dung_phan_hoi,
       d.ma_don, kh.ho_ten AS khach_hang
FROM dbo.BOI_THUONG_SU_CO AS bt
JOIN dbo.DON_DAT_PHONG    AS d  ON d.ma_don    = bt.ma_don
JOIN dbo.LUOT_LUU_TRU     AS l  ON l.ma_luot   = d.ma_luot
JOIN dbo.KHACH_HANG       AS kh ON kh.ma_khach = l.ma_khach
LEFT JOIN dbo.XU_LY_SU_CO AS xl ON xl.ma_xu_ly_su_co = bt.ma_xu_ly_su_co
LEFT JOIN dbo.SU_CO_PHONG AS sc ON sc.ma_su_co       = xl.ma_su_co
LEFT JOIN dbo.PHONG       AS ph_p ON ph_p.ma_phong   = sc.ma_phong
LEFT JOIN dbo.PHAN_HOI    AS ph ON ph.ma_phan_hoi    = bt.ma_phan_hoi
WHERE bt.trang_thai = 'CHO_DUYET'
ORDER BY bt.gia_tri DESC;
GO

/* Q16 · Mỗi quản lý đã duyệt bao nhiêu hồ sơ và tổng giá trị theo từng loại hỗ trợ,
   chỉ hiện nhóm có tổng từ @NguongTien trở lên?
   Kỹ thuật: GROUP BY 2 cột + HAVING trên SUM.                                                    */
DECLARE @NguongTien decimal(19,0) = 100000;
SELECT nv.ho_ten AS nguoi_duyet, bt.loai_ho_tro,
       COUNT(*)        AS so_ho_so,
       SUM(bt.gia_tri) AS tong_gia_tri
FROM dbo.BOI_THUONG_SU_CO AS bt
JOIN dbo.NHAN_VIEN AS nv ON nv.ma_nhan_vien = bt.ma_nv_duyet
WHERE bt.trang_thai = 'DA_DUYET'
GROUP BY nv.ho_ten, bt.loai_ho_tro
HAVING SUM(bt.gia_tri) >= @NguongTien;
GO

/* Q17 · Phản hồi sau trả phòng nào CHƯA được tiếp nhận quá @SoGio giờ (cần quản lý xử lý ngay)?
   Kỹ thuật: lọc theo trạng thái + DATEDIFF; nối khách qua đơn HOẶC lượt (phản hồi ghi một trong hai).
   COALESCE(ph.ma_luot, d.ma_luot): nếu phản hồi ghi lượt thì dùng lượt, nếu ghi đơn thì lấy lượt của đơn. */
DECLARE @Moc datetime2(0) = '2026-12-05T12:00:00', @SoGio int = 12;
SELECT ph.ma_phan_hoi, ph.noi_dung, ph.luc_gui, kh.ho_ten AS khach_hang, ph.ma_don,
       DATEDIFF(hour, ph.luc_gui, @Moc) AS so_gio_cho
FROM dbo.PHAN_HOI AS ph
LEFT JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = ph.ma_don
JOIN dbo.LUOT_LUU_TRU AS l  ON l.ma_luot   = COALESCE(ph.ma_luot, d.ma_luot)
JOIN dbo.KHACH_HANG   AS kh ON kh.ma_khach = l.ma_khach
WHERE ph.trang_thai = 'MOI_GUI'
  AND DATEDIFF(hour, ph.luc_gui, @Moc) >= @SoGio;
GO

/* Q18 · Nhật ký kiểm toán (UC20): trong kỳ, mỗi người đã làm bao nhiêu thao tác nhạy cảm loại nào?
   Kỹ thuật: LEFT JOIN NHAN_VIEN (dòng do hệ thống/tài khoản lạ ghi không có mã NV vẫn hiện),
   GROUP BY, ISNULL để thay tên trống bằng tài khoản SQL.                                          */
DECLARE @TuLuc datetime2(0) = '2026-01-01', @DenLuc datetime2(0) = '2027-01-01';
SELECT ISNULL(nv.ho_ten, N'(tài khoản ' + nk.tai_khoan_thuc_hien + N')') AS nguoi_thuc_hien,
       nk.hanh_dong,
       COUNT(*)          AS so_lan,
       MAX(nk.thoi_diem) AS lan_gan_nhat
FROM dbo.NHAT_KY_KIEM_TOAN AS nk
LEFT JOIN dbo.NHAN_VIEN AS nv ON nv.ma_nhan_vien = nk.ma_nhan_vien
WHERE nk.thoi_diem >= @TuLuc AND nk.thoi_diem < @DenLuc
GROUP BY ISNULL(nv.ho_ten, N'(tài khoản ' + nk.tai_khoan_thuc_hien + N')'), nk.hanh_dong
ORDER BY nguoi_thuc_hien, nk.hanh_dong;
GO

/* Q19 · Phòng nào bán được nhiều đêm hơn TRUNG BÌNH các phòng CÙNG HẠNG trong kỳ?
   (Gợi ý phân bổ phòng đều hơn để phòng không xuống cấp không đều.)
   Kỹ thuật: CTE thường tính số đêm mỗi phòng; TRUY VẤN CON TƯƠNG QUAN: câu con dùng x.ma_hang
   của dòng ngoài → chạy lại cho từng phòng, tính trung bình riêng của hạng đó.               */
DECLARE @Tu date = '2026-11-01', @Den date = '2026-12-08';
WITH DemTheoPhong AS
(
    SELECT p.ma_phong, p.so_phong, p.ma_hang,
           -- Phòng không có chặng nào: LEFT JOIN cho c.* = NULL. Nếu không chặn bằng c.ma_chang IS NULL,
           -- CASE sẽ rơi vào nhánh ELSE và tính nhầm cả kỳ (37 đêm). Phải trả 0.
           SUM(CASE WHEN c.ma_chang IS NULL THEN 0
                    ELSE DATEDIFF(day, CASE WHEN c.tu_dem > @Tu THEN c.tu_dem ELSE @Tu END,
                                       CASE WHEN c.den_dem < @Den THEN c.den_dem ELSE @Den END) END) AS so_dem
    FROM dbo.PHONG AS p
    LEFT JOIN dbo.CHANG_LUU_TRU AS c
           ON c.ma_phong = p.ma_phong AND c.tu_dem < @Den AND @Tu < c.den_dem
    WHERE p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
    GROUP BY p.ma_phong, p.so_phong, p.ma_hang
)
SELECT x.so_phong, h.ten_hang, x.so_dem,
       (SELECT CONVERT(decimal(6,2), AVG(1.0 * y.so_dem)) FROM DemTheoPhong AS y WHERE y.ma_hang = x.ma_hang) AS tb_cung_hang
FROM DemTheoPhong AS x
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = x.ma_hang
WHERE x.so_dem > (SELECT AVG(1.0 * y.so_dem) FROM DemTheoPhong AS y WHERE y.ma_hang = x.ma_hang)
ORDER BY h.ten_hang, x.so_phong;
GO

/* Q20 · Dịch vụ nào có mặt trong TẤT CẢ các gói lưu trú đang mở bán?
   (Dịch vụ "lõi" — ngừng cung cấp sẽ ảnh hưởng mọi gói.)
   Kỹ thuật: PHÉP CHIA quan hệ bằng 2 lớp NOT EXISTS. Đọc là:
     "chọn dịch vụ dv sao cho KHÔNG có gói mở bán g nào mà KHÔNG chứa dv".                     */
SELECT dv.ma_dich_vu, dv.ten_dich_vu
FROM dbo.DICH_VU AS dv
WHERE EXISTS (SELECT 1 FROM dbo.GOI_LUU_TRU WHERE trang_thai_mo_ban = 'MO_BAN')   -- tránh "đúng hiển nhiên" khi không có gói
  AND NOT EXISTS
  (
      SELECT 1 FROM dbo.GOI_LUU_TRU AS g
      WHERE g.trang_thai_mo_ban = 'MO_BAN'
        AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_GOI AS ct
                        WHERE ct.ma_goi = g.ma_goi AND ct.ma_dich_vu = dv.ma_dich_vu)
  )
ORDER BY dv.ma_dich_vu;
GO
