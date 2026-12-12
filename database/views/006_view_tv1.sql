SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- TV1 - Ba view nội bộ, chưa GRANT và chưa lọc theo ORIGINAL_LOGIN().
-- Mã số file tiếp sau 005_quyen_tv4.sql trong snapshot; nhóm chốt lại khi tích hợp.
CREATE OR ALTER VIEW dbo.vw_TV1_LichSuDatPhong
AS
WITH CocTheoDon AS (
    SELECT c.ma_don, COUNT(*) AS so_khoan_coc, SUM(c.so_tien_nhan) AS tong_coc_da_nhan
    FROM dbo.KHOAN_COC AS c
    GROUP BY c.ma_don
)
SELECT k.ma_khach, l.ma_luot, d.ma_don, h.ten_hang, d.ngay_den, d.ngay_di,
       d.trang_thai AS trang_thai_don,
       COALESCE(c.so_khoan_coc, 0) AS so_khoan_coc,
       COALESCE(c.tong_coc_da_nhan, 0) AS tong_coc_da_nhan
FROM dbo.KHACH_HANG AS k
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
LEFT JOIN CocTheoDon AS c ON c.ma_don = d.ma_don
WHERE k.trang_thai = 'HOAT_DONG';
GO
CREATE OR ALTER VIEW dbo.vw_TV1_YeuCauVaPhuongAnDoiPhong
AS
WITH DonCuaKhach AS (
    SELECT k.ma_khach, d.ma_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG'
), YeuCau AS (
    SELECT d.ma_khach, y.ma_don, y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao
    FROM dbo.YEU_CAU_THAY_DOI AS y
    JOIN DonCuaKhach AS d ON d.ma_don = y.ma_don
), PhuongAn AS (
    SELECT d.ma_khach, p.ma_don, p.ma_yeu_cau_doi, p.ma_phuong_an,
           p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
           p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
    FROM dbo.PHUONG_AN_DOI_PHONG AS p
    JOIN DonCuaKhach AS d ON d.ma_don = p.ma_don
)
SELECT COALESCE(y.ma_khach, p.ma_khach) AS ma_khach, COALESCE(y.ma_don, p.ma_don) AS ma_don,
       y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao,
       p.ma_phuong_an, p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
       p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
FROM YeuCau AS y
FULL OUTER JOIN PhuongAn AS p
    ON p.ma_yeu_cau_doi = y.ma_yeu_cau_doi AND p.ma_don = y.ma_don
WHERE y.ma_yeu_cau_doi IS NOT NULL OR p.ma_yeu_cau_doi IS NULL;
GO
CREATE OR ALTER VIEW dbo.vw_TV1_ChinhSachHuyDon
AS
SELECT k.ma_khach, d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
       d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
       d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
FROM dbo.KHACH_HANG AS k
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
WHERE k.trang_thai = 'HOAT_DONG';
GO
