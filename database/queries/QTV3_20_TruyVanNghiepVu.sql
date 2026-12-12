/*
    TV3 - 20 truy van nghiep vu cho HotelBooking.
    Doi chieu DDL main: VAN_HANH_PHONG, SU_CO_PHONG, VAT_TU,
    CHUNG_TU_KHO, CHI_TIET_CHUNG_TU_KHO va PHAT_SINH_CHANG.
    Q20 lay tap loai duoc giao tu phieu da giao cho tung nhan vien; khong co
    bang giao loai cong viec rieng trong schema.
*/

/* ================================================================
   1. Truy van co ban
   ================================================================ */

-- Q01. Danh sach nhan vien va trang thai lam viec.
SELECT nv.ma_nhan_vien, nv.ho_ten, nv.trang_thai
FROM dbo.NHAN_VIEN AS nv
ORDER BY nv.ho_ten, nv.ma_nhan_vien;
-- Q06. Danh muc vat tu, so ton va gia ban hien hanh; gia khong phai gia von.
SELECT
    vt.ma_vat_tu, vt.ten_vat_tu, vt.don_vi_tinh,
    vt.so_luong_ton, vt.co_tinh_phi, vt.gia_ban_hien_hanh, vt.trang_thai
FROM dbo.VAT_TU AS vt
ORDER BY vt.ten_vat_tu, vt.ma_vat_tu;

/* ================================================================
   2. Truy van JOIN
   ================================================================ */

-- Q02. Phieu van hanh, phong lien quan va nhan vien dang duoc giao phu trach.
-- Phieu DON lay phong tu phieu BAN_GIAO cha; ma_nv_phu_trach khong phai nguoi lap/hoan tat.
SELECT
    vp.ma_phieu_vh, vp.loai_phieu,
    COALESCE(vp.ma_phong, bg.ma_phong) AS ma_phong,
    p.so_phong, vp.ma_chang, vp.ma_su_co,
    vp.ma_nv_phu_trach, nv.ho_ten AS ho_ten_nhan_vien_phu_trach,
    vp.luc_lap, vp.tu_ngay, vp.den_ngay, vp.trang_thai, vp.luc_hoan_tat
FROM dbo.VAN_HANH_PHONG AS vp
LEFT JOIN dbo.VAN_HANH_PHONG AS bg
    ON bg.ma_phieu_vh = vp.ma_phieu_ban_giao
LEFT JOIN dbo.PHONG AS p
    ON p.ma_phong = COALESCE(vp.ma_phong, bg.ma_phong)
LEFT JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = vp.ma_nv_phu_trach
ORDER BY vp.luc_lap DESC, vp.ma_phieu_vh DESC;

-- Q03. Danh sach phieu DON theo phong; phong duoc suy ra tu phieu BAN_GIAO cha.
SELECT
    p.ma_phong, p.so_phong, don.ma_phieu_vh AS ma_phieu_don,
    don.ma_phieu_ban_giao, don.ma_nv_phu_trach,
    don.trang_thai, don.luc_lap, don.luc_hoan_tat
FROM dbo.VAN_HANH_PHONG AS don
INNER JOIN dbo.VAN_HANH_PHONG AS bg
    ON bg.ma_phieu_vh = don.ma_phieu_ban_giao
INNER JOIN dbo.PHONG AS p
    ON p.ma_phong = bg.ma_phong
WHERE don.loai_phieu = 'DON'
ORDER BY p.so_phong, don.luc_lap DESC, don.ma_phieu_vh DESC;

-- Q04. Su co va thong tin phong xay ra su co.
SELECT
    sc.ma_su_co, sc.ma_phong, p.so_phong,
    sc.mo_ta, sc.thoi_diem_ghi_nhan, sc.trang_thai
FROM dbo.SU_CO_PHONG AS sc
INNER JOIN dbo.PHONG AS p
    ON p.ma_phong = sc.ma_phong
ORDER BY sc.thoi_diem_ghi_nhan DESC, sc.ma_su_co DESC;

-- Q05. Su co kem nhan vien ghi nhan.
SELECT
    sc.ma_su_co, sc.ma_phong, p.so_phong,
    sc.ma_nv_ghi_nhan, nv.ho_ten AS ho_ten_nhan_vien_ghi_nhan,
    sc.mo_ta, sc.thoi_diem_ghi_nhan, sc.trang_thai
FROM dbo.SU_CO_PHONG AS sc
INNER JOIN dbo.PHONG AS p
    ON p.ma_phong = sc.ma_phong
INNER JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = sc.ma_nv_ghi_nhan
ORDER BY sc.thoi_diem_ghi_nhan DESC, sc.ma_su_co DESC;

-- Q07. Chung tu kho va nhan vien lap chung tu.
SELECT
    ct.ma_chung_tu, ct.loai_chung_tu, ct.ly_do,
    ct.ma_nv_lap, nv.ho_ten AS ho_ten_nhan_vien_lap,
    ct.luc_lap, ct.trang_thai, ct.luc_ghi_so
FROM dbo.CHUNG_TU_KHO AS ct
INNER JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = ct.ma_nv_lap
ORDER BY ct.luc_lap DESC, ct.ma_chung_tu DESC;

-- Q08. Chi tiet chung tu NHAP/XUAT da ghi so, gom ten vat tu va so luong.
SELECT
    ct.ma_chung_tu, ct.loai_chung_tu, ct.luc_lap, ct.luc_ghi_so,
    dk.ma_dong_kho, vt.ma_vat_tu, vt.ten_vat_tu, vt.don_vi_tinh, dk.so_luong
FROM dbo.CHUNG_TU_KHO AS ct
INNER JOIN dbo.CHI_TIET_CHUNG_TU_KHO AS dk
    ON dk.ma_chung_tu = ct.ma_chung_tu
INNER JOIN dbo.VAT_TU AS vt
    ON vt.ma_vat_tu = dk.ma_vat_tu
WHERE ct.trang_thai = 'DA_GHI_SO'
ORDER BY ct.luc_lap DESC, ct.ma_chung_tu, dk.ma_dong_kho;

/* ================================================================
   3. Truy van OUTER JOIN va NOT EXISTS
   ================================================================ */

-- Q09. Phong chua tung co su co nao.
SELECT p.ma_phong, p.so_phong, p.trang_thai_kinh_doanh
FROM dbo.PHONG AS p
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.SU_CO_PHONG AS sc
    WHERE sc.ma_phong = p.ma_phong
)
ORDER BY p.so_phong, p.ma_phong;

-- Q10. Phong chua duoc nhac toi trong phieu van hanh, ke ca phong dich va phieu DON.
;WITH PhongCoPhieu AS
(
    SELECT vp.ma_phong
    FROM dbo.VAN_HANH_PHONG AS vp
    WHERE vp.ma_phong IS NOT NULL

    UNION

    SELECT vp.ma_phong_dich
    FROM dbo.VAN_HANH_PHONG AS vp
    WHERE vp.ma_phong_dich IS NOT NULL

    UNION

    SELECT bg.ma_phong
    FROM dbo.VAN_HANH_PHONG AS don
    INNER JOIN dbo.VAN_HANH_PHONG AS bg
        ON bg.ma_phieu_vh = don.ma_phieu_ban_giao
    WHERE don.loai_phieu = 'DON'
      AND bg.ma_phong IS NOT NULL
)
SELECT p.ma_phong, p.so_phong, p.trang_thai_kinh_doanh
FROM dbo.PHONG AS p
LEFT OUTER JOIN PhongCoPhieu AS pc
    ON pc.ma_phong = p.ma_phong
WHERE pc.ma_phong IS NULL
ORDER BY p.so_phong, p.ma_phong;

/* ================================================================
   4. Truy van thong ke
   ================================================================ */

-- Q11. Tong so phieu duoc giao cho tung nhan vien (dung ma_nv_phu_trach).
SELECT
    nv.ma_nhan_vien, nv.ho_ten,
    COUNT(vp.ma_phieu_vh) AS tong_so_cong_viec_duoc_giao
FROM dbo.NHAN_VIEN AS nv
LEFT JOIN dbo.VAN_HANH_PHONG AS vp
    ON vp.ma_nv_phu_trach = nv.ma_nhan_vien
GROUP BY nv.ma_nhan_vien, nv.ho_ten
ORDER BY tong_so_cong_viec_duoc_giao DESC, nv.ho_ten, nv.ma_nhan_vien;

-- Q12. Nhan vien duoc giao nhieu phieu hon muc trung binh, tinh ca nhan vien 0 phieu.
;WITH DemCongViec AS
(
    SELECT nv.ma_nhan_vien, nv.ho_ten, COUNT(vp.ma_phieu_vh) AS so_cong_viec
    FROM dbo.NHAN_VIEN AS nv
    LEFT JOIN dbo.VAN_HANH_PHONG AS vp
        ON vp.ma_nv_phu_trach = nv.ma_nhan_vien
    GROUP BY nv.ma_nhan_vien, nv.ho_ten
)
SELECT d.ma_nhan_vien, d.ho_ten, d.so_cong_viec
FROM DemCongViec AS d
WHERE d.so_cong_viec >
(
    SELECT AVG(CONVERT(decimal(19, 3), d2.so_cong_viec))
    FROM DemCongViec AS d2
)
ORDER BY d.so_cong_viec DESC, d.ho_ten, d.ma_nhan_vien;

-- Q13. So luong su co theo tung phong, ke ca phong chua co su co.
SELECT
    p.ma_phong, p.so_phong, COUNT(sc.ma_su_co) AS so_luong_su_co
FROM dbo.PHONG AS p
LEFT JOIN dbo.SU_CO_PHONG AS sc
    ON sc.ma_phong = p.ma_phong
GROUP BY p.ma_phong, p.so_phong
ORDER BY so_luong_su_co DESC, p.so_phong, p.ma_phong;

-- Q14. Tong luong vat tu NHAP va XUAT tu cac chung tu da ghi so.
SELECT
    vt.ma_vat_tu, vt.ten_vat_tu,
    SUM(CASE WHEN ct.loai_chung_tu = 'NHAP' THEN dk.so_luong ELSE 0 END) AS tong_so_luong_nhap,
    SUM(CASE WHEN ct.loai_chung_tu = 'XUAT' THEN dk.so_luong ELSE 0 END) AS tong_so_luong_xuat
FROM dbo.VAT_TU AS vt
LEFT JOIN dbo.CHI_TIET_CHUNG_TU_KHO AS dk
    ON dk.ma_vat_tu = vt.ma_vat_tu
LEFT JOIN dbo.CHUNG_TU_KHO AS ct
    ON ct.ma_chung_tu = dk.ma_chung_tu
   AND ct.trang_thai = 'DA_GHI_SO'
GROUP BY vt.ma_vat_tu, vt.ten_vat_tu
ORDER BY vt.ten_vat_tu, vt.ma_vat_tu;

-- Q15. Chi phi da xac nhan, tinh phi theo tung chang luu tru.
SELECT
    cl.ma_chang,
    COALESCE(SUM(
        CASE
            WHEN ps.trang_thai = 'DA_XAC_NHAN'
             AND ps.tinh_phi = 1
             AND ps.thuoc_goi = 0
            THEN CONVERT(decimal(32, 3), ps.so_luong * ps.don_gia_ap_dung)
            ELSE CONVERT(decimal(32, 3), 0)
        END
    ), CONVERT(decimal(38, 3), 0)) AS tong_chi_phi_phat_sinh
FROM dbo.CHANG_LUU_TRU AS cl
LEFT JOIN dbo.PHAT_SINH_CHANG AS ps
    ON ps.ma_chang = cl.ma_chang
GROUP BY cl.ma_chang
ORDER BY cl.ma_chang;

/* ================================================================
   5. Truy van con va CTE
   ================================================================ */

-- Q16. Nhan vien co nhieu phieu duoc giao nhat; giu lai dong hang.
;WITH DemCongViec AS
(
    SELECT nv.ma_nhan_vien, nv.ho_ten, COUNT(vp.ma_phieu_vh) AS so_cong_viec
    FROM dbo.NHAN_VIEN AS nv
    LEFT JOIN dbo.VAN_HANH_PHONG AS vp
        ON vp.ma_nv_phu_trach = nv.ma_nhan_vien
    GROUP BY nv.ma_nhan_vien, nv.ho_ten
)
SELECT d.ma_nhan_vien, d.ho_ten, d.so_cong_viec
FROM DemCongViec AS d
WHERE d.so_cong_viec = (SELECT MAX(d2.so_cong_viec) FROM DemCongViec AS d2)
ORDER BY d.ho_ten, d.ma_nhan_vien;

-- Q17. Phieu DON/BT chua hoan tat; hien ca nguoi duoc giao va nguoi hoan tat.
;WITH CongViecChuaHoanTat AS
(
    SELECT
        vp.ma_phieu_vh, vp.loai_phieu, vp.ma_phong, vp.ma_phieu_ban_giao,
        vp.ma_nv_phu_trach, vp.ma_nv_hoan_tat, vp.tu_ngay, vp.den_ngay,
        vp.trang_thai, vp.luc_lap
    FROM dbo.VAN_HANH_PHONG AS vp
    WHERE vp.loai_phieu IN ('DON', 'BT')
      AND vp.luc_hoan_tat IS NULL
)
SELECT
    cv.ma_phieu_vh, cv.loai_phieu,
    COALESCE(cv.ma_phong, bg.ma_phong) AS ma_phong,
    p.so_phong,
    cv.ma_nv_phu_trach, nvpt.ho_ten AS nhan_vien_phu_trach,
    cv.ma_nv_hoan_tat, nvht.ho_ten AS nhan_vien_hoan_tat,
    cv.trang_thai, cv.tu_ngay, cv.den_ngay, cv.luc_lap
FROM CongViecChuaHoanTat AS cv
LEFT JOIN dbo.VAN_HANH_PHONG AS bg
    ON bg.ma_phieu_vh = cv.ma_phieu_ban_giao
LEFT JOIN dbo.PHONG AS p
    ON p.ma_phong = COALESCE(cv.ma_phong, bg.ma_phong)
LEFT JOIN dbo.NHAN_VIEN AS nvpt
    ON nvpt.ma_nhan_vien = cv.ma_nv_phu_trach
LEFT JOIN dbo.NHAN_VIEN AS nvht
    ON nvht.ma_nhan_vien = cv.ma_nv_hoan_tat
ORDER BY cv.luc_lap, cv.ma_phieu_vh;

-- Q18. Vat tu co ton thap hon ton trung binh cua danh muc.
SELECT vt.ma_vat_tu, vt.ten_vat_tu, vt.so_luong_ton
FROM dbo.VAT_TU AS vt
WHERE vt.so_luong_ton <
(
    SELECT AVG(CONVERT(decimal(19, 3), vt2.so_luong_ton))
    FROM dbo.VAT_TU AS vt2
)
ORDER BY vt.so_luong_ton, vt.ten_vat_tu, vt.ma_vat_tu;

/* ================================================================
   6. Truy van nang cao va phan trang
   ================================================================ */

-- Q19. Phan trang phieu van hanh theo thoi diem lap.
DECLARE @SoTrang int = 1;
DECLARE @KichThuocTrang int = 20;

SELECT
    vp.ma_phieu_vh, vp.loai_phieu, vp.ma_phong, vp.ma_phong_dich,
    vp.ma_chang, vp.ma_su_co, vp.ma_nv_phu_trach, vp.ma_nv_hoan_tat,
    vp.luc_lap, vp.tu_ngay, vp.den_ngay, vp.trang_thai, vp.luc_hoan_tat
FROM dbo.VAN_HANH_PHONG AS vp
ORDER BY vp.luc_lap DESC, vp.ma_phieu_vh DESC
OFFSET ((@SoTrang - 1) * @KichThuocTrang) ROWS
FETCH NEXT @KichThuocTrang ROWS ONLY;

-- Q20. Nhan vien da hoan tat moi loai cong viec ma minh tung duoc giao.
-- Gia dinh: loai duoc giao duoc suy ra tu loai phieu gan ma_nv_phu_trach;
-- loai da lam duoc suy ra tu ma_nv_hoan_tat. Schema khong co bang giao loai.
SELECT nv.ma_nhan_vien, nv.ho_ten
FROM dbo.NHAN_VIEN AS nv
WHERE EXISTS
(
    SELECT 1
    FROM dbo.VAN_HANH_PHONG AS da_giao
    WHERE da_giao.ma_nv_phu_trach = nv.ma_nhan_vien
      AND da_giao.loai_phieu IN ('DON', 'BT')
)
AND NOT EXISTS
(
    SELECT DISTINCT da_giao.loai_phieu
    FROM dbo.VAN_HANH_PHONG AS da_giao
    WHERE da_giao.ma_nv_phu_trach = nv.ma_nhan_vien
      AND da_giao.loai_phieu IN ('DON', 'BT')
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.VAN_HANH_PHONG AS da_hoan_tat
          WHERE da_hoan_tat.ma_nv_hoan_tat = nv.ma_nhan_vien
            AND da_hoan_tat.loai_phieu = da_giao.loai_phieu
            AND da_hoan_tat.luc_hoan_tat IS NOT NULL
      )
)
ORDER BY nv.ho_ten, nv.ma_nhan_vien;
