-- TV2: bốn view nghiệp vụ, tách khỏi DDL tạo bảng.
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- 1. Theo dõi đơn và phiên bản xác nhận mới nhất; một dòng mỗi đơn.
CREATE OR ALTER VIEW dbo.v_TV2_DonVaXacNhan
AS
SELECT d.ma_don, d.ma_luot, k.ho_ten AS ten_khach, h.ten_hang,
       d.ngay_den, d.ngay_di, d.trang_thai, p.so_phong AS phong_du_kien,
       x.ma_xac_nhan, x.lan_xac_nhan, x.luc_xac_nhan, x.gio_check_in_thong_bao
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
LEFT JOIN dbo.PHONG AS p ON p.ma_phong = d.ma_phong_du_kien
OUTER APPLY (
    SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.luc_xac_nhan, x.gio_check_in_thong_bao
    FROM dbo.XAC_NHAN_DON AS x
    WHERE x.ma_don = d.ma_don
    ORDER BY x.lan_xac_nhan DESC, x.luc_xac_nhan DESC, x.ma_xac_nhan DESC
) AS x;
GO

-- 2. Phòng khách thực sự đang ở theo trạng thái hiện hành; một dòng mỗi chặng mở.
-- Đơn gói chuyển phòng không mở chặng mới: dùng phòng đích của lần bàn giao cuối.
CREATE OR ALTER VIEW dbo.v_TV2_PhongDangO
AS
SELECT d.ma_don, d.ma_luot, c.ma_chang, k.ho_ten AS ten_khach,
       p.ma_phong, p.so_phong, c.gio_vao_thuc_te, c.den_dem AS ngay_ket_thuc_chang,
       d.ngay_di AS ngay_di_tren_don, bg.ma_phieu_vh AS ma_phieu_chuyen_gan_nhat
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
OUTER APPLY (
    SELECT TOP (1) v.ma_phieu_vh, v.ma_phong_dich
    FROM dbo.VAN_HANH_PHONG AS v
    WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI'
      AND v.loai_ban_giao = 'CHUYEN_PHONG'
      AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
      AND v.luc_ban_giao IS NOT NULL
    ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
) AS bg
JOIN dbo.PHONG AS p ON p.ma_phong = COALESCE(bg.ma_phong_dich, c.ma_phong)
WHERE d.trang_thai = 'DANG_O' AND c.trang_thai = 'DANG_SU_DUNG';
GO

-- 3. Liên hệ mới nhất theo đơn, gồm cả liên hệ qua phương án đổi phòng.
CREATE OR ALTER VIEW dbo.v_TV2_LienHeGanNhat
AS
WITH LienHe AS (
    SELECT COALESCE(l.ma_don, a.ma_don) AS ma_don, l.ma_lien_he, l.ma_phuong_an,
           l.thoi_diem_lien_he, l.kenh_lien_he, l.ket_qua, l.gio_hen_den
    FROM dbo.LICH_SU_LIEN_HE AS l
    LEFT JOIN dbo.PHUONG_AN_DOI_PHONG AS a ON a.ma_phuong_an = l.ma_phuong_an
), Xep AS (
    SELECT ma_don, ma_lien_he, ma_phuong_an, thoi_diem_lien_he, kenh_lien_he, ket_qua, gio_hen_den,
           ROW_NUMBER() OVER (PARTITION BY ma_don
                              ORDER BY thoi_diem_lien_he DESC, ma_lien_he DESC) AS rn
    FROM LienHe
)
SELECT d.ma_don, x.ma_lien_he, x.ma_phuong_an, x.thoi_diem_lien_he,
       x.kenh_lien_he, x.ket_qua, x.gio_hen_den
FROM dbo.DON_DAT_PHONG AS d
LEFT JOIN Xep AS x ON x.ma_don = d.ma_don AND x.rn = 1;
GO

-- 4. Buồng phòng chỉ thấy phòng đang có khách, không có tên/liên hệ/mã đơn/tiền.
CREATE OR ALTER VIEW dbo.v_TV2_BuongPhong_PhongDangO
AS
SELECT ma_phong, so_phong
FROM dbo.v_TV2_PhongDangO
GROUP BY ma_phong, so_phong;
GO
