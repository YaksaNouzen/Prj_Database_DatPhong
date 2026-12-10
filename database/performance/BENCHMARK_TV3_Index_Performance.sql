/*
    Bo truy van benchmark truoc/sau cho 5 index ung vien TV3.
    Chi SELECT va SET STATISTICS; khong tao index, khong sua du lieu.

    SSMS: mo Actual Execution Plan (Ctrl+M), chay tung phase truoc index, luu
    Messages + plan; sau do tao index tren DB test doc lap, chay lai cung query,
    tham so va bo du lieu. Khong xoa cache tren database dung chung.
    Lay Logical Reads tu STATISTICS IO, CPU/Elapsed tu STATISTICS TIME va plan
    thuc te; khong thay bang Estimated Plan. Ghi ket qua vao docs/TV3_INDEX_PERFORMANCE.md.
*/

USE [HotelBooking];
GO
SET NOCOUNT ON;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

/* Q03 - lọc loại phiếu và nối phòng; ứng viên VAN_HANH_PHONG. */
SELECT p.ma_phong, p.so_phong, vp.ma_phieu_vh, vp.ma_chang, vp.ma_nhan_vien,
       vp.tu_ngay, vp.den_ngay, vp.thoi_diem_hoan_thanh, vp.trang_thai
FROM dbo.PHONG AS p
INNER JOIN dbo.VAN_HANH_PHONG AS vp ON vp.ma_phong = p.ma_phong
WHERE vp.loai_phieu = N'DON_PHONG'
ORDER BY p.so_phong, vp.tu_ngay DESC, vp.ma_phieu_vh DESC;
GO

/* Q09 - anti-semi join phòng chưa từng có sự cố; ứng viên SU_CO. */
SELECT p.ma_phong, p.so_phong, p.tang
FROM dbo.PHONG AS p
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.SU_CO AS sc WHERE sc.ma_phong = p.ma_phong
)
ORDER BY p.so_phong, p.ma_phong;
GO

/* Q13 - thống kê sự cố theo phòng; ứng viên SU_CO. */
SELECT p.ma_phong, p.so_phong, COUNT(sc.ma_su_co) AS so_luong_su_co
FROM dbo.PHONG AS p
LEFT JOIN dbo.SU_CO AS sc ON sc.ma_phong = p.ma_phong
GROUP BY p.ma_phong, p.so_phong
ORDER BY so_luong_su_co DESC, p.so_phong;
GO

/* Q14 - tổng lượng nhập/xuất theo vật tư; hai ứng viên bảng chứng từ kho. */
SELECT vt.ma_vat_tu, vt.ten_vat_tu,
       SUM(CASE WHEN ct.loai_chung_tu = N'NHAP' THEN dk.so_luong ELSE 0 END) AS tong_so_luong_nhap,
       SUM(CASE WHEN ct.loai_chung_tu = N'XUAT' THEN dk.so_luong ELSE 0 END) AS tong_so_luong_xuat
FROM dbo.VAT_TU AS vt
LEFT JOIN dbo.CT_CHUNG_TU_KHO AS dk ON dk.ma_vat_tu = vt.ma_vat_tu
LEFT JOIN dbo.CHUNG_TU_KHO AS ct ON ct.ma_chung_tu = dk.ma_chung_tu
GROUP BY vt.ma_vat_tu, vt.ten_vat_tu
ORDER BY vt.ten_vat_tu, vt.ma_vat_tu;
GO

/* Q15 - tổng chi phí phát sinh theo chặng; ứng viên PHAT_SINH_CHANG. */
SELECT cl.ma_chang,
       COALESCE(SUM(CASE WHEN ps.tinh_phi = 1 THEN ps.so_luong * ps.don_gia_chot ELSE 0 END), 0) AS tong_chi_phi_tinh_phi
FROM dbo.CHANG_LUU_TRU AS cl
LEFT JOIN dbo.PHAT_SINH_CHANG AS ps ON ps.ma_chang = cl.ma_chang
GROUP BY cl.ma_chang
ORDER BY cl.ma_chang;
GO

/* Q19 - trang thu nhat; ung vien VAN_HANH_PHONG. Giu nguyen tham so hai lan chay. */
DECLARE @SoTrang int = 1;
DECLARE @KichThuocTrang int = 20;
SELECT vp.ma_phieu_vh, vp.ma_phong, vp.ma_chang, vp.ma_su_co, vp.ma_nhan_vien,
       vp.loai_phieu, vp.tu_ngay, vp.den_ngay, vp.thoi_diem_hoan_thanh, vp.trang_thai
FROM dbo.VAN_HANH_PHONG AS vp
ORDER BY vp.tu_ngay DESC, vp.ma_phieu_vh DESC
OFFSET ((@SoTrang - 1) * @KichThuocTrang) ROWS
FETCH NEXT @KichThuocTrang ROWS ONLY;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
