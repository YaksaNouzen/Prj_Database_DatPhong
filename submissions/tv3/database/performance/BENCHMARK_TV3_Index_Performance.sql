/* Read-only benchmark workload. Run only on an approved isolated test clone.
   In SSMS enable Include Actual Execution Plan (Ctrl+M). Capture Messages.
   No index creation, cache clearing, or data modification is performed here. */
USE [HotelBooking];
GO
SET NOCOUNT ON;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Q03: cleaning tickets through their handoff parent (index candidate #1).
SELECT p.ma_phong,p.so_phong,don.ma_phieu_vh,don.ma_nv_phu_trach,
       don.luc_lap,don.tu_ngay,don.trang_thai
FROM dbo.VAN_HANH_PHONG don
JOIN dbo.VAN_HANH_PHONG bg ON bg.ma_phieu_vh=don.ma_phieu_ban_giao
JOIN dbo.PHONG p ON p.ma_phong=bg.ma_phong
WHERE don.loai_phieu='DON'
ORDER BY p.so_phong,don.luc_lap DESC,don.ma_phieu_vh DESC;
GO

-- Q09: rooms without incidents (candidate #2).
SELECT p.ma_phong,p.so_phong
FROM dbo.PHONG p
WHERE NOT EXISTS (SELECT 1 FROM dbo.SU_CO_PHONG sc WHERE sc.ma_phong=p.ma_phong)
ORDER BY p.so_phong,p.ma_phong;
GO

-- Q13: incident totals by room (candidate #2).
SELECT p.ma_phong,p.so_phong,COUNT(sc.ma_su_co) AS so_luong_su_co
FROM dbo.PHONG p LEFT JOIN dbo.SU_CO_PHONG sc ON sc.ma_phong=p.ma_phong
GROUP BY p.ma_phong,p.so_phong
ORDER BY so_luong_su_co DESC,p.so_phong,p.ma_phong;
GO

-- Q14: posted inventory in/out totals (candidate #3/#4).
SELECT vt.ma_vat_tu,vt.ten_vat_tu,
       SUM(CASE WHEN ct.loai_chung_tu='NHAP' THEN dk.so_luong ELSE 0 END) AS tong_nhap,
       SUM(CASE WHEN ct.loai_chung_tu='XUAT' THEN dk.so_luong ELSE 0 END) AS tong_xuat
FROM dbo.VAT_TU vt
LEFT JOIN dbo.CHI_TIET_CHUNG_TU_KHO dk ON dk.ma_vat_tu=vt.ma_vat_tu
LEFT JOIN dbo.CHUNG_TU_KHO ct ON ct.ma_chung_tu=dk.ma_chung_tu AND ct.trang_thai='DA_GHI_SO'
GROUP BY vt.ma_vat_tu,vt.ten_vat_tu
ORDER BY vt.ten_vat_tu,vt.ma_vat_tu;
GO

-- Q15: only confirmed, billable, non-package expenses (candidate #5).
SELECT cl.ma_chang,
       COALESCE(SUM(CASE WHEN ps.trang_thai='DA_XAC_NHAN' AND ps.tinh_phi=1 AND ps.thuoc_goi=0
         THEN CONVERT(decimal(32,3),ps.so_luong*ps.don_gia_ap_dung) ELSE 0 END),0) AS tong_chi_phi
FROM dbo.CHANG_LUU_TRU cl LEFT JOIN dbo.PHAT_SINH_CHANG ps ON ps.ma_chang=cl.ma_chang
GROUP BY cl.ma_chang ORDER BY cl.ma_chang;
GO

-- Q19 representative pagination; candidate #1 may not support global sort.
DECLARE @SoTrang int=1,@KichThuocTrang int=20;
SELECT ma_phieu_vh,loai_phieu,ma_phong,ma_nv_phu_trach,luc_lap,trang_thai
FROM dbo.VAN_HANH_PHONG
ORDER BY luc_lap DESC,ma_phieu_vh DESC
OFFSET ((@SoTrang-1)*@KichThuocTrang) ROWS FETCH NEXT @KichThuocTrang ROWS ONLY;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
