/* TV3 views aligned to the reviewed schema on origin/main.
   CREATE OR ALTER VIEW requires SQL Server 2016 SP1 or newer.
   Execute only after review against the deployed migration version. */
USE [HotelBooking];
GO

-- Theo doi phieu van hanh; DON lay phong tu phieu BAN_GIAO cha.
-- Hien thi rieng nguoi duoc giao, nguoi lap va nguoi hoan tat.
CREATE OR ALTER VIEW dbo.vw_TV3_CongViecNhanVien
AS
SELECT vp.ma_phieu_vh AS MaPhieuVanHanh,
       vp.loai_phieu AS LoaiPhieu,
       COALESCE(vp.ma_phong, bg.ma_phong) AS MaPhong,
       p.so_phong AS SoPhong,
       vp.ma_nv_phu_trach AS MaNhanVienPhuTrach,
       nvpt.ho_ten AS HoTenNhanVienPhuTrach,
       vp.ma_nv_lap AS MaNhanVienLap,
       nvl.ho_ten AS HoTenNhanVienLap,
       vp.ma_nv_hoan_tat AS MaNhanVienHoanTat,
       nvht.ho_ten AS HoTenNhanVienHoanTat,
       vp.tu_ngay AS ThoiGianBatDau,
       vp.den_ngay AS ThoiGianKetThuc,
       vp.luc_lap AS LucLap,
       vp.luc_hoan_tat AS LucHoanTat,
       vp.trang_thai AS TrangThaiCongViec
FROM dbo.VAN_HANH_PHONG AS vp
LEFT JOIN dbo.VAN_HANH_PHONG AS bg ON bg.ma_phieu_vh = vp.ma_phieu_ban_giao
LEFT JOIN dbo.PHONG AS p ON p.ma_phong = COALESCE(vp.ma_phong, bg.ma_phong)
LEFT JOIN dbo.NHAN_VIEN AS nvpt ON nvpt.ma_nhan_vien = vp.ma_nv_phu_trach
LEFT JOIN dbo.NHAN_VIEN AS nvl ON nvl.ma_nhan_vien = vp.ma_nv_lap
LEFT JOIN dbo.NHAN_VIEN AS nvht ON nvht.ma_nhan_vien = vp.ma_nv_hoan_tat;
GO

-- Chi tiet su co, moi ma_su_co la mot dong; khong tong hop mat chi tiet.
CREATE OR ALTER VIEW dbo.vw_TV3_ThongKeSuCo
AS
SELECT sc.ma_su_co AS MaSuCo, sc.ma_phong AS MaPhong,
       p.so_phong AS SoPhong, sc.ma_nv_ghi_nhan AS MaNhanVienGhiNhan,
       nv.ho_ten AS HoTenNhanVienGhiNhan, sc.mo_ta AS MoTaSuCo,
       sc.thoi_diem_ghi_nhan AS ThoiDiemGhiNhan, sc.trang_thai AS TrangThaiSuCo
FROM dbo.SU_CO_PHONG AS sc
INNER JOIN dbo.PHONG AS p ON p.ma_phong = sc.ma_phong
INNER JOIN dbo.NHAN_VIEN AS nv ON nv.ma_nhan_vien = sc.ma_nv_ghi_nhan;
GO

-- VAT_TU.so_luong_ton la nguon ton trong schema. Gia ban khong phai gia von.
CREATE OR ALTER VIEW dbo.vw_TV3_TinhHinhKho
AS
SELECT vt.ma_vat_tu AS MaVatTu, vt.ten_vat_tu AS TenVatTu,
       vt.don_vi_tinh AS DonViTinh, vt.so_luong_ton AS SoLuongTon,
       vt.co_tinh_phi AS CoTinhPhi, vt.gia_ban_hien_hanh AS GiaBanHienHanh,
       vt.trang_thai AS TrangThaiVatTu
FROM dbo.VAT_TU AS vt;
GO

/* Mau phan quyen, chi chay sau khi DBA/chu so huu duyet:
   CREATE ROLE rl_TV3_ReadViews;
   GRANT SELECT ON OBJECT::dbo.vw_TV3_CongViecNhanVien TO rl_TV3_ReadViews;
   GRANT SELECT ON OBJECT::dbo.vw_TV3_ThongKeSuCo TO rl_TV3_ReadViews;
   GRANT SELECT ON OBJECT::dbo.vw_TV3_TinhHinhKho TO rl_TV3_ReadViews;
   ALTER ROLE rl_TV3_ReadViews ADD MEMBER [database_user];
   View khong han che duoc neu user van co SELECT truc tiep tren bang goc.
   Cac view nay khong loc theo nhan vien dang dang nhap. */
