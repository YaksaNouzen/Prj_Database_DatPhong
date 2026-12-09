-- TV4 · Truy vấn nghiệp vụ thu ngân (Q13–Q16)
-- Trong SSMS, chọn CSDL đích rồi chạy cả file hoặc từng khối từ DECLARE/WITH đến trước GO.
-- Tham số mặc định dùng dữ liệu giả trong fixtures/tv4_thu_ngan_fixture.sql. Truy vấn chỉ đọc bảng gốc,
-- không phụ thuộc hàm hay view TV4, để chạy được ngay sau fixture.

-- Q13 · Lượt này có những hóa đơn phòng nào, mỗi hóa đơn đã cấn bao nhiêu cọc, đã thu bao nhiêu và còn phải thu bao nhiêu?
-- Tham số thử @MaLuot = 4 (lượt đã quyết toán có điều chỉnh, cấn cọc và thu thêm).
-- Mỗi dòng: Một hóa đơn phòng của lượt. UC14.
-- Kỹ thuật: INNER JOIN 6 bảng; CTE tổng hợp từng nguồn tiền theo hóa đơn rồi LEFT JOIN để không nhân dòng;
-- điều chỉnh chỉ cộng DA_DUYET (BR33).
DECLARE @MaLuot int = 4;

WITH TienDong AS
(
    SELECT ma_hoa_don_phong, SUM(ROUND(so_luong * don_gia, 0)) AS tien_dong
    FROM dbo.CHI_TIET_HOA_DON_PHONG
    GROUP BY ma_hoa_don_phong
),
DieuChinh AS
(
    SELECT ma_hoa_don_phong, SUM(so_tien_dieu_chinh) AS dieu_chinh_duyet
    FROM dbo.DIEU_CHINH_HOA_DON
    WHERE trang_thai = 'DA_DUYET'
    GROUP BY ma_hoa_don_phong
),
CanCoc AS
(
    SELECT ma_hoa_don_phong, SUM(so_tien) AS da_can_coc
    FROM dbo.XU_LY_COC
    WHERE loai_xu_ly = 'CAN_TRU'
    GROUP BY ma_hoa_don_phong
),
PhanBo AS
(
    SELECT ma_hoa_don_phong, SUM(so_tien_phan_bo) AS da_phan_bo
    FROM dbo.PHAN_BO_THU
    GROUP BY ma_hoa_don_phong
)
SELECT k.ho_ten, d.ma_don, p.so_phong, h.ma_hoa_don_phong, h.trang_thai AS trang_thai_hoa_don,
       CONVERT(decimal(19,0), COALESCE(td.tien_dong, 0)) AS tien_dong,
       CONVERT(decimal(19,0), COALESCE(dc.dieu_chinh_duyet, 0)) AS dieu_chinh_duyet,
       CONVERT(decimal(19,0), COALESCE(cc.da_can_coc, 0)) AS da_can_coc,
       CONVERT(decimal(19,0), COALESCE(pb.da_phan_bo, 0)) AS da_thu,
       CONVERT(decimal(19,0), COALESCE(td.tien_dong, 0) + COALESCE(dc.dieu_chinh_duyet, 0)
                            - COALESCE(cc.da_can_coc, 0) - COALESCE(pb.da_phan_bo, 0)) AS con_phai_thu
FROM dbo.LUOT_LUU_TRU AS l
INNER JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
INNER JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
INNER JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
INNER JOIN dbo.PHONG AS p ON p.ma_phong = c.ma_phong
INNER JOIN dbo.HOA_DON_PHONG AS h ON h.ma_chang = c.ma_chang
LEFT JOIN TienDong AS td ON td.ma_hoa_don_phong = h.ma_hoa_don_phong
LEFT JOIN DieuChinh AS dc ON dc.ma_hoa_don_phong = h.ma_hoa_don_phong
LEFT JOIN CanCoc AS cc ON cc.ma_hoa_don_phong = h.ma_hoa_don_phong
LEFT JOIN PhanBo AS pb ON pb.ma_hoa_don_phong = h.ma_hoa_don_phong
WHERE l.ma_luot = @MaLuot
ORDER BY d.ma_don, h.ma_hoa_don_phong;
GO

-- Q14 · Hóa đơn phòng đã chốt nào có tiền dòng cao hơn mức trung bình của các hóa đơn đã chốt trong cùng lượt?
-- Không cần tham số.
-- Mỗi dòng: Một hóa đơn vượt trung bình của lượt mình, kèm mức trung bình để so sánh.
-- Kỹ thuật: GROUP BY + HAVING so với truy vấn con TƯƠNG QUAN theo d.ma_luot của nhóm ngoài.
SELECT d.ma_luot, d.ma_don, h.ma_hoa_don_phong,
       CONVERT(decimal(19,0), SUM(ROUND(ct.so_luong * ct.don_gia, 0))) AS tien_dong,
       (
           SELECT CONVERT(decimal(19,0), AVG(t.tien))
           FROM
           (
               SELECT SUM(ROUND(ct2.so_luong * ct2.don_gia, 0)) AS tien
               FROM dbo.CHI_TIET_HOA_DON_PHONG AS ct2
               JOIN dbo.HOA_DON_PHONG AS h2 ON h2.ma_hoa_don_phong = ct2.ma_hoa_don_phong
               JOIN dbo.CHANG_LUU_TRU AS c2 ON c2.ma_chang = h2.ma_chang
               JOIN dbo.DON_DAT_PHONG AS d2 ON d2.ma_don = c2.ma_don
               WHERE d2.ma_luot = d.ma_luot AND h2.luc_chot IS NOT NULL
               GROUP BY h2.ma_hoa_don_phong
           ) AS t
       ) AS trung_binh_luot
FROM dbo.HOA_DON_PHONG AS h
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
JOIN dbo.CHI_TIET_HOA_DON_PHONG AS ct ON ct.ma_hoa_don_phong = h.ma_hoa_don_phong
WHERE h.luc_chot IS NOT NULL
GROUP BY d.ma_luot, d.ma_don, h.ma_hoa_don_phong
HAVING SUM(ROUND(ct.so_luong * ct.don_gia, 0)) >
(
    SELECT AVG(t.tien)
    FROM
    (
        SELECT SUM(ROUND(ct2.so_luong * ct2.don_gia, 0)) AS tien
        FROM dbo.CHI_TIET_HOA_DON_PHONG AS ct2
        JOIN dbo.HOA_DON_PHONG AS h2 ON h2.ma_hoa_don_phong = ct2.ma_hoa_don_phong
        JOIN dbo.CHANG_LUU_TRU AS c2 ON c2.ma_chang = h2.ma_chang
        JOIN dbo.DON_DAT_PHONG AS d2 ON d2.ma_don = c2.ma_don
        WHERE d2.ma_luot = d.ma_luot AND h2.luc_chot IS NOT NULL
        GROUP BY h2.ma_hoa_don_phong
    ) AS t
)
ORDER BY d.ma_luot, tien_dong DESC;
GO

-- Q15 · Mỗi ngày khách sạn thực nhận bao nhiêu tiền, hoàn bao nhiêu, và lũy kế thực thu đến ngày đó là bao nhiêu?
-- Tham số thử @TuNgay = 2026-11-01, @DenNgay = 2027-01-01 (khoảng nửa mở).
-- Mỗi dòng: Một ngày có dòng tiền. Cọc, trả trước và thu thêm tính đúng một lần theo lúc nhận (BR17);
-- cấn cọc, phân bổ và giữ cọc không phải tiền vào. Hoàn cọc là tiền ra.
-- Kỹ thuật: CTE + UNION ALL ba nguồn; window function SUM() OVER lũy kế và RANK() OVER theo tiền vào.
DECLARE @TuNgay date = '2026-11-01', @DenNgay date = '2027-01-01';

WITH DongTien AS
(
    SELECT CONVERT(date, luc_nhan) AS ngay, so_tien_nhan AS tien_vao, CONVERT(decimal(19,0), 0) AS tien_ra
    FROM dbo.KHOAN_COC
    WHERE luc_nhan >= @TuNgay AND luc_nhan < @DenNgay
    UNION ALL
    SELECT CONVERT(date, luc_thu), so_tien_thu, 0
    FROM dbo.KHOAN_THU
    WHERE luc_thu >= @TuNgay AND luc_thu < @DenNgay
    UNION ALL
    SELECT CONVERT(date, luc_xu_ly), 0, so_tien
    FROM dbo.XU_LY_COC
    WHERE loai_xu_ly = 'HOAN' AND luc_xu_ly >= @TuNgay AND luc_xu_ly < @DenNgay
),
TheoNgay AS
(
    SELECT ngay, SUM(tien_vao) AS tien_vao, SUM(tien_ra) AS tien_hoan
    FROM DongTien
    GROUP BY ngay
)
SELECT ngay,
       CONVERT(decimal(19,0), tien_vao) AS tien_vao,
       CONVERT(decimal(19,0), tien_hoan) AS tien_hoan,
       CONVERT(decimal(19,0), tien_vao - tien_hoan) AS thuc_thu_ngay,
       CONVERT(decimal(19,0), SUM(tien_vao - tien_hoan) OVER (ORDER BY ngay ROWS UNBOUNDED PRECEDING)) AS luy_ke_thuc_thu,
       RANK() OVER (ORDER BY tien_vao DESC) AS hang_theo_tien_vao
FROM TheoNgay
ORDER BY ngay;
GO

-- Q16 · Đơn đã đóng nào còn tiền cọc chưa được hoàn, giữ lại hay cấn, và đơn nào chưa từng được xử lý cọc?
-- Không cần tham số.
-- Mỗi dòng: Một khoản cọc của đơn đã hủy, no-show hoặc trả phòng còn số dư lớn hơn 0. UC22, BR23.
-- Kỹ thuật: LEFT OUTER JOIN tổng hợp xử lý cọc; NOT EXISTS để đánh dấu khoản chưa có dòng xử lý nào.
SELECT d.ma_luot, d.ma_don, d.trang_thai AS trang_thai_don, d.thoi_diem_dong, d.ly_do_dong,
       k.ma_coc, k.so_tien_nhan,
       CONVERT(decimal(19,0), COALESCE(x.da_xu_ly, 0)) AS da_xu_ly,
       CONVERT(decimal(19,0), k.so_tien_nhan - COALESCE(x.da_xu_ly, 0)) AS con_chua_xu_ly,
       CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.XU_LY_COC AS x2 WHERE x2.ma_coc = k.ma_coc)
            THEN N'Chưa xử lý lần nào' ELSE N'Đã xử lý một phần' END AS tinh_trang
FROM dbo.KHOAN_COC AS k
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = k.ma_don
LEFT OUTER JOIN
(
    SELECT ma_coc, SUM(so_tien) AS da_xu_ly
    FROM dbo.XU_LY_COC
    GROUP BY ma_coc
) AS x ON x.ma_coc = k.ma_coc
WHERE d.trang_thai IN ('DA_HUY', 'NO_SHOW', 'DA_TRA')
  AND k.so_tien_nhan > COALESCE(x.da_xu_ly, 0)
ORDER BY d.thoi_diem_dong, k.ma_coc;
GO

-- Q16b · Lượt nào đã quyết toán đủ: MỌI hóa đơn phòng đã chốt của lượt đều có mặt trên ít nhất một hóa đơn tổng?
-- Không cần tham số.
-- Mỗi dòng: Một lượt có ít nhất một hóa đơn đã chốt và không còn hóa đơn chốt nào nằm ngoài hóa đơn tổng.
-- Kỹ thuật: phép chia quan hệ bằng hai tầng NOT EXISTS ("không tồn tại hóa đơn chốt nào mà không có chi tiết tổng").
SELECT l.ma_luot, k.ho_ten,
       (SELECT COUNT(*) FROM dbo.HOA_DON_TONG AS t WHERE t.ma_luot = l.ma_luot) AS so_lan_quyet_toan
FROM dbo.LUOT_LUU_TRU AS l
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
WHERE EXISTS
(
    SELECT 1
    FROM dbo.DON_DAT_PHONG AS d
    JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
    JOIN dbo.HOA_DON_PHONG AS h ON h.ma_chang = c.ma_chang
    WHERE d.ma_luot = l.ma_luot AND h.luc_chot IS NOT NULL
)
AND NOT EXISTS
(
    SELECT 1
    FROM dbo.DON_DAT_PHONG AS d
    JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
    JOIN dbo.HOA_DON_PHONG AS h ON h.ma_chang = c.ma_chang
    WHERE d.ma_luot = l.ma_luot AND h.luc_chot IS NOT NULL
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.CHI_TIET_HOA_DON_TONG AS ct
          JOIN dbo.HOA_DON_TONG AS t ON t.ma_hoa_don_tong = ct.ma_hoa_don_tong
          WHERE ct.ma_hoa_don_phong = h.ma_hoa_don_phong AND t.ma_luot = l.ma_luot
      )
)
ORDER BY l.ma_luot;
GO
