/*
    QTV3 - 20 truy van nghiep vu cho nhan vien khach san
    Database du kien: HotelBooking

    Pham vi va gioi han:
    - Truy van duoc viet theo ten bang/cot the hien tren ERD_NhanVien_TV3.png
      trong nhanh feature/employees; file DDL chinh thuc chua co tren nhanh nay.
    - Chua xac minh kieu du lieu, nullability, ma trang thai/loai phieu va
      kha nang tuong thich voi schema da trien khai. Khong co truy van nao duoc
      chay tren database trong qua trinh tao file.
    - Q03, Q14 co gia tri ma loai phieu/chung tu gia dinh, can doi chieu DDL va
      du lieu mau. Q17 dung thoi_diem_hoan_thanh IS NULL lam dau hieu chua xong.
    - Q20 gia dinh cac loai_phieu da xuat hien trong VAN_HANH_PHONG la tap loai
      cong viec duoc giao; ERD khong co bang phan cong loai cong viec rieng.
    - Can review cac bang/cot dung chung NHAN_VIEN (TV5), PHONG/CHANG_LUU_TRU
      (TV2), HOA_DON_PHONG/CT_HOA_DON_PHONG (TV4) truoc khi dua vao su dung.
*/

/* ================================================================
   1. Truy van co ban
   ================================================================ */

-- Q01. Danh sach nhan vien va trang thai lam viec (UC18, BR19).
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    nv.trang_thai
FROM dbo.NHAN_VIEN AS nv
ORDER BY nv.ho_ten, nv.ma_nhan_vien;

-- Q06. Danh sach vat tu, ton kho va don gia hien hanh (UC12, UC19, BR12).
SELECT
    vt.ma_vat_tu,
    vt.ten_vat_tu,
    vt.don_vi_tinh,
    vt.so_luong_ton,
    vt.don_gia_hien_hanh,
    vt.tinh_phi
FROM dbo.VAT_TU AS vt
ORDER BY vt.ten_vat_tu, vt.ma_vat_tu;

/* ================================================================
   2. Truy van JOIN
   ================================================================ */

-- Q02. Phieu van hanh phong va nhan vien phu trach (UC10-12, BR19).
SELECT
    vp.ma_phieu_vh,
    vp.ma_phong,
    vp.ma_chang,
    vp.ma_su_co,
    vp.loai_phieu,
    vp.tu_ngay,
    vp.den_ngay,
    vp.trang_thai,
    nv.ma_nhan_vien,
    nv.ho_ten AS ten_nhan_vien_phu_trach
FROM dbo.VAN_HANH_PHONG AS vp
LEFT JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = vp.ma_nhan_vien
ORDER BY vp.tu_ngay DESC, vp.ma_phieu_vh DESC;

-- Q03. Danh sach cong viec don phong theo tung phong (UC10, BR10).
-- GIA DINH CAN XAC MINH: loai_phieu dung ma N'DON_PHONG'.
SELECT
    p.ma_phong,
    p.so_phong,
    vp.ma_phieu_vh,
    vp.ma_chang,
    vp.ma_nhan_vien,
    vp.tu_ngay,
    vp.den_ngay,
    vp.thoi_diem_hoan_thanh,
    vp.trang_thai
FROM dbo.PHONG AS p
INNER JOIN dbo.VAN_HANH_PHONG AS vp
    ON vp.ma_phong = p.ma_phong
WHERE vp.loai_phieu = N'DON_PHONG'
ORDER BY p.so_phong, vp.tu_ngay DESC, vp.ma_phieu_vh DESC;

-- Q04. Su co kem thong tin phong xay ra su co (UC11, BR11, BR36).
SELECT
    sc.ma_su_co,
    sc.ma_phong,
    p.so_phong,
    p.tang,
    sc.ma_chang,
    sc.mo_ta,
    sc.thoi_diem_ghi_nhan,
    sc.trang_thai
FROM dbo.SU_CO AS sc
INNER JOIN dbo.PHONG AS p
    ON p.ma_phong = sc.ma_phong
ORDER BY sc.thoi_diem_ghi_nhan DESC, sc.ma_su_co DESC;

-- Q05. Su co va nhan vien ghi nhan (UC11, BR19, BR36).
SELECT
    sc.ma_su_co,
    sc.ma_phong,
    sc.mo_ta,
    sc.thoi_diem_ghi_nhan,
    sc.trang_thai,
    nv.ma_nhan_vien,
    nv.ho_ten AS ten_nhan_vien_ghi_nhan
FROM dbo.SU_CO AS sc
INNER JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = sc.ma_nhan_vien
ORDER BY sc.thoi_diem_ghi_nhan DESC, sc.ma_su_co DESC;

-- Q07. Chung tu kho kem nhan vien lap chung tu (UC12, BR12, BR19).
SELECT
    ct.ma_chung_tu,
    ct.loai_chung_tu,
    ct.thoi_diem_lap,
    ct.ly_do,
    ct.can_cu,
    ct.trang_thai,
    nv.ma_nhan_vien,
    nv.ho_ten AS ten_nhan_vien_lap
FROM dbo.CHUNG_TU_KHO AS ct
INNER JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = ct.ma_nhan_vien
ORDER BY ct.thoi_diem_lap DESC, ct.ma_chung_tu DESC;

-- Q08. Chi tiet nhap/xuat kho gom chung tu, dong kho va vat tu (UC12, AC05).
SELECT
    ct.ma_chung_tu,
    ct.loai_chung_tu,
    ct.thoi_diem_lap,
    dk.ma_dong_kho,
    vt.ma_vat_tu,
    vt.ten_vat_tu,
    vt.don_vi_tinh,
    dk.so_luong
FROM dbo.CHUNG_TU_KHO AS ct
INNER JOIN dbo.CT_CHUNG_TU_KHO AS dk
    ON dk.ma_chung_tu = ct.ma_chung_tu
INNER JOIN dbo.VAT_TU AS vt
    ON vt.ma_vat_tu = dk.ma_vat_tu
ORDER BY ct.thoi_diem_lap DESC, ct.ma_chung_tu, vt.ten_vat_tu;

-- Q15. Tong chi phi phat sinh tinh phi theo tung chang, ke ca chang chua co phi.
-- Chi cong phat sinh co tinh_phi = 1; trang thai xac nhan chua loc vi ERD
-- khong dinh nghia ma trang thai. TV4 can doi chieu voi chi tiet hoa don.
SELECT
    cl.ma_chang,
    COALESCE(
        SUM(CASE WHEN ps.tinh_phi = 1 THEN ps.so_luong * ps.don_gia_chot ELSE 0 END),
        0
    ) AS tong_chi_phi_tinh_phi
FROM dbo.CHANG_LUU_TRU AS cl
LEFT JOIN dbo.PHAT_SINH_CHANG AS ps
    ON ps.ma_chang = cl.ma_chang
GROUP BY cl.ma_chang
ORDER BY cl.ma_chang;

/* ================================================================
   3. Truy van OUTER JOIN va NOT EXISTS
   ================================================================ */

-- Q09. Phong chua tung co su co nao (UC11, BR11).
SELECT
    p.ma_phong,
    p.so_phong,
    p.tang
FROM dbo.PHONG AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.SU_CO AS sc
    WHERE sc.ma_phong = p.ma_phong
)
ORDER BY p.so_phong, p.ma_phong;

-- Q10. Phong chua co phieu van hanh nao, su dung LEFT OUTER JOIN.
SELECT
    p.ma_phong,
    p.so_phong,
    p.tang
FROM dbo.PHONG AS p
LEFT OUTER JOIN dbo.VAN_HANH_PHONG AS vp
    ON vp.ma_phong = p.ma_phong
WHERE vp.ma_phieu_vh IS NULL
ORDER BY p.so_phong, p.ma_phong;

/* ================================================================
   4. Truy van thong ke
   ================================================================ */

-- Q11. Tong so phieu van hanh da ghi nhan theo tung nhan vien (UC10-12).
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    COUNT(vp.ma_phieu_vh) AS tong_so_cong_viec
FROM dbo.NHAN_VIEN AS nv
LEFT JOIN dbo.VAN_HANH_PHONG AS vp
    ON vp.ma_nhan_vien = nv.ma_nhan_vien
GROUP BY nv.ma_nhan_vien, nv.ho_ten
ORDER BY tong_so_cong_viec DESC, nv.ho_ten, nv.ma_nhan_vien;

-- Q12. Nhan vien co so phieu lon hon so trung binh tren toan bo nhan vien.
-- Trung binh tinh ca nhan vien chua co phieu (co so dem bang 0).
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    COUNT(vp.ma_phieu_vh) AS so_cong_viec
FROM dbo.NHAN_VIEN AS nv
LEFT JOIN dbo.VAN_HANH_PHONG AS vp
    ON vp.ma_nhan_vien = nv.ma_nhan_vien
GROUP BY nv.ma_nhan_vien, nv.ho_ten
HAVING COUNT(vp.ma_phieu_vh) > (
    SELECT AVG(CONVERT(decimal(19, 3), dem.so_cong_viec))
    FROM (
        SELECT
            nv2.ma_nhan_vien,
            COUNT(vp2.ma_phieu_vh) AS so_cong_viec
        FROM dbo.NHAN_VIEN AS nv2
        LEFT JOIN dbo.VAN_HANH_PHONG AS vp2
            ON vp2.ma_nhan_vien = nv2.ma_nhan_vien
        GROUP BY nv2.ma_nhan_vien
    ) AS dem
)
ORDER BY so_cong_viec DESC, nv.ho_ten;

-- Q13. So luong su co theo tung phong, ke ca phong chua co su co.
SELECT
    p.ma_phong,
    p.so_phong,
    COUNT(sc.ma_su_co) AS so_luong_su_co
FROM dbo.PHONG AS p
LEFT JOIN dbo.SU_CO AS sc
    ON sc.ma_phong = p.ma_phong
GROUP BY p.ma_phong, p.so_phong
ORDER BY so_luong_su_co DESC, p.so_phong;

-- Q14. Tong so luong nhap va xuat theo tung vat tu.
-- GIA DINH CAN XAC MINH: loai_chung_tu co ma N'NHAP' va N'XUAT'.
SELECT
    vt.ma_vat_tu,
    vt.ten_vat_tu,
    SUM(CASE WHEN ct.loai_chung_tu = N'NHAP' THEN dk.so_luong ELSE 0 END)
        AS tong_so_luong_nhap,
    SUM(CASE WHEN ct.loai_chung_tu = N'XUAT' THEN dk.so_luong ELSE 0 END)
        AS tong_so_luong_xuat
FROM dbo.VAT_TU AS vt
LEFT JOIN dbo.CT_CHUNG_TU_KHO AS dk
    ON dk.ma_vat_tu = vt.ma_vat_tu
LEFT JOIN dbo.CHUNG_TU_KHO AS ct
    ON ct.ma_chung_tu = dk.ma_chung_tu
GROUP BY vt.ma_vat_tu, vt.ten_vat_tu
ORDER BY vt.ten_vat_tu, vt.ma_vat_tu;

-- Q18. Vat tu co ton kho thap hon muc ton trung binh (UC12, UC19).
SELECT
    vt.ma_vat_tu,
    vt.ten_vat_tu,
    vt.so_luong_ton
FROM dbo.VAT_TU AS vt
WHERE vt.so_luong_ton < (
    SELECT AVG(CONVERT(decimal(19, 3), vt2.so_luong_ton))
    FROM dbo.VAT_TU AS vt2
)
ORDER BY vt.so_luong_ton, vt.ten_vat_tu;

/* ================================================================
   5. Truy van con va CTE
   ================================================================ */

-- Q16. Nhan vien co so phieu van hanh nhieu nhat (giu lai dong dong hang).
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten,
    COUNT(vp.ma_phieu_vh) AS so_cong_viec
FROM dbo.NHAN_VIEN AS nv
LEFT JOIN dbo.VAN_HANH_PHONG AS vp
    ON vp.ma_nhan_vien = nv.ma_nhan_vien
GROUP BY nv.ma_nhan_vien, nv.ho_ten
HAVING COUNT(vp.ma_phieu_vh) = (
    SELECT MAX(dem.so_cong_viec)
    FROM (
        SELECT COUNT(vp2.ma_phieu_vh) AS so_cong_viec
        FROM dbo.NHAN_VIEN AS nv2
        LEFT JOIN dbo.VAN_HANH_PHONG AS vp2
            ON vp2.ma_nhan_vien = nv2.ma_nhan_vien
        GROUP BY nv2.ma_nhan_vien
    ) AS dem
)
ORDER BY nv.ho_ten, nv.ma_nhan_vien;

-- Q17. Cong viec chua hoan tat, dung CTE de tach tap phieu can theo doi.
-- GIA DINH: thoi_diem_hoan_thanh NULL nghia la chua hoan tat.
;WITH CongViecChuaHoanTat AS
(
    SELECT
        vp.ma_phieu_vh,
        vp.ma_phong,
        vp.ma_chang,
        vp.ma_su_co,
        vp.ma_nhan_vien,
        vp.loai_phieu,
        vp.tu_ngay,
        vp.den_ngay,
        vp.trang_thai
    FROM dbo.VAN_HANH_PHONG AS vp
    WHERE vp.thoi_diem_hoan_thanh IS NULL
)
SELECT
    cv.ma_phieu_vh,
    cv.ma_phong,
    p.so_phong,
    cv.ma_nhan_vien,
    nv.ho_ten AS ten_nhan_vien,
    cv.ma_su_co,
    cv.loai_phieu,
    cv.tu_ngay,
    cv.den_ngay,
    cv.trang_thai
FROM CongViecChuaHoanTat AS cv
LEFT JOIN dbo.PHONG AS p
    ON p.ma_phong = cv.ma_phong
LEFT JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = cv.ma_nhan_vien
ORDER BY cv.tu_ngay, cv.ma_phieu_vh;

/* ================================================================
   6. Truy van nang cao va phan trang
   ================================================================ */

-- Q19. Phan trang danh sach phieu van hanh (SQL Server 2012+).
-- Dieu chinh hai gia tri khai bao de xem trang khac.
DECLARE @SoTrang int = 1;
DECLARE @KichThuocTrang int = 20;

SELECT
    vp.ma_phieu_vh,
    vp.ma_phong,
    vp.ma_chang,
    vp.ma_su_co,
    vp.ma_nhan_vien,
    vp.loai_phieu,
    vp.tu_ngay,
    vp.den_ngay,
    vp.thoi_diem_hoan_thanh,
    vp.trang_thai
FROM dbo.VAN_HANH_PHONG AS vp
ORDER BY vp.tu_ngay DESC, vp.ma_phieu_vh DESC
OFFSET ((@SoTrang - 1) * @KichThuocTrang) ROWS
FETCH NEXT @KichThuocTrang ROWS ONLY;

-- Q20. Nhan vien da thuc hien tat ca loai phieu trong tap loai cong viec.
-- RELATIONAL DIVISION bang NOT EXISTS kep.
-- GIA DINH: tap loai phieu xuat hien tren VAN_HANH_PHONG dai dien cho cac loai
-- cong viec duoc giao; nhan vien duoc xem la da thuc hien loai neu co phieu
-- mang loai do. ERD khong the hien bang phan cong rieng hay lich su giao viec.
SELECT
    nv.ma_nhan_vien,
    nv.ho_ten
FROM dbo.NHAN_VIEN AS nv
WHERE EXISTS (
    SELECT 1
    FROM dbo.VAN_HANH_PHONG AS loai_cong_viec
    WHERE loai_cong_viec.loai_phieu IS NOT NULL
)
AND NOT EXISTS (
    SELECT 1
    FROM (
        SELECT DISTINCT vp.loai_phieu
        FROM dbo.VAN_HANH_PHONG AS vp
        WHERE vp.loai_phieu IS NOT NULL
    ) AS tap_loai
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.VAN_HANH_PHONG AS da_lam
        WHERE da_lam.ma_nhan_vien = nv.ma_nhan_vien
          AND da_lam.loai_phieu = tap_loai.loai_phieu
    )
)
ORDER BY nv.ho_ten, nv.ma_nhan_vien;
