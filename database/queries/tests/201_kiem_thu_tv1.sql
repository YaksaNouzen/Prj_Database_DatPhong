-- TV1: chọn từng khối tới GO; không chạy cả bộ một lần. Không nạp fixture.
-- Nền: 39 bảng/74 dòng v2 đã tự nạp; các mô phỏng chỉ ở CTE, không ghi bảng.
-- Q01a-C1: Cao cấp | 1
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaHang int = 2, @NgayDen date = '20261218', @NgayDi date = '20261220';
DECLARE @MocLuc datetime2(7) = '2026-12-08T10:00:00';
;WITH Moc AS (
    SELECT @MocLuc AS luc
), LichChan(ma_phong,tu_ngay,den_ngay) AS (
    SELECT d.ma_phong_du_kien,d.ngay_den,d.ngay_di
    FROM dbo.DON_DAT_PHONG d CROSS JOIN Moc m
    WHERE d.trang_thai='DA_XAC_NHAN'
      AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU c
                      WHERE c.ma_don=d.ma_don AND c.gio_vao_thuc_te<=m.luc)
    UNION ALL
    SELECT g.ma_phong,g.ngay_den_giu,g.ngay_di_giu
    FROM dbo.LUOT_GIU_PHONG g CROSS JOIN Moc m
    WHERE g.luc_giu<=m.luc AND m.luc<g.luc_het_han
      AND (g.luc_ket_thuc IS NULL OR m.luc<g.luc_ket_thuc)
    UNION ALL
    SELECT COALESCE(bg.ma_phong_dich,c.ma_phong),COALESCE(bg.ngay_doi_lich,c.tu_dem),c.den_dem
    FROM dbo.CHANG_LUU_TRU c JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don
    CROSS JOIN Moc m
    OUTER APPLY (
        SELECT TOP (1) v.ma_phong_dich,v.ngay_doi_lich
        FROM dbo.VAN_HANH_PHONG v
        WHERE d.hinh_thuc_tinh_gia='THEO_GOI' AND v.loai_ban_giao='CHUYEN_PHONG'
          AND v.ma_chang=c.ma_chang AND v.ma_chang_dich=c.ma_chang AND v.luc_ban_giao<=m.luc
        ORDER BY v.lan_ban_giao DESC,v.luc_ban_giao DESC,v.ma_phieu_vh DESC
    ) bg
    WHERE c.trang_thai='DANG_SU_DUNG' AND c.gio_vao_thuc_te<=m.luc
      AND COALESCE(bg.ngay_doi_lich,c.tu_dem)<c.den_dem
    UNION ALL
    SELECT COALESCE(v.ma_phong,s.ma_phong),v.tu_ngay,v.den_ngay
    FROM dbo.VAN_HANH_PHONG v LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=v.ma_su_co
    CROSS JOIN Moc m
    WHERE v.loai_phieu='BT' AND v.trang_thai='CHAN_LICH' AND v.luc_lap<=m.luc
), HangTrong AS (
    SELECT h.ma_hang,h.ten_hang,COUNT(*) AS so_phong_trong
    FROM dbo.HANG_PHONG h JOIN dbo.PHONG p ON p.ma_hang=h.ma_hang
    WHERE @NgayDen<@NgayDi AND h.ma_hang=@MaHang AND h.trang_thai='MO_BAN'
      AND p.trang_thai_kinh_doanh='DANG_KINH_DOANH'
      AND NOT EXISTS (SELECT 1 FROM LichChan l WHERE l.ma_phong=p.ma_phong
                      AND l.tu_ngay<@NgayDi AND @NgayDen<l.den_ngay)
    GROUP BY h.ma_hang,h.ten_hang
)
SELECT ten_hang,so_phong_trong FROM HangTrong;
GO

-- Q01a-C2: tăng ngày đi 21/12, 0 dòng (201 bảo trì, 202 trùng đêm 20).
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaHang int = 2, @NgayDen date = '20261218', @NgayDi date = '20261221';
DECLARE @MocLuc datetime2(7) = '2026-12-08T10:00:00';
;WITH Moc AS (
    SELECT @MocLuc AS luc
), LichChan(ma_phong,tu_ngay,den_ngay) AS (
    SELECT d.ma_phong_du_kien,d.ngay_den,d.ngay_di
    FROM dbo.DON_DAT_PHONG d CROSS JOIN Moc m
    WHERE d.trang_thai='DA_XAC_NHAN'
      AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU c
                      WHERE c.ma_don=d.ma_don AND c.gio_vao_thuc_te<=m.luc)
    UNION ALL
    SELECT g.ma_phong,g.ngay_den_giu,g.ngay_di_giu
    FROM dbo.LUOT_GIU_PHONG g CROSS JOIN Moc m
    WHERE g.luc_giu<=m.luc AND m.luc<g.luc_het_han
      AND (g.luc_ket_thuc IS NULL OR m.luc<g.luc_ket_thuc)
    UNION ALL
    SELECT COALESCE(bg.ma_phong_dich,c.ma_phong),COALESCE(bg.ngay_doi_lich,c.tu_dem),c.den_dem
    FROM dbo.CHANG_LUU_TRU c JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don
    CROSS JOIN Moc m
    OUTER APPLY (
        SELECT TOP (1) v.ma_phong_dich,v.ngay_doi_lich
        FROM dbo.VAN_HANH_PHONG v
        WHERE d.hinh_thuc_tinh_gia='THEO_GOI' AND v.loai_ban_giao='CHUYEN_PHONG'
          AND v.ma_chang=c.ma_chang AND v.ma_chang_dich=c.ma_chang AND v.luc_ban_giao<=m.luc
        ORDER BY v.lan_ban_giao DESC,v.luc_ban_giao DESC,v.ma_phieu_vh DESC
    ) bg
    WHERE c.trang_thai='DANG_SU_DUNG' AND c.gio_vao_thuc_te<=m.luc
      AND COALESCE(bg.ngay_doi_lich,c.tu_dem)<c.den_dem
    UNION ALL
    SELECT COALESCE(v.ma_phong,s.ma_phong),v.tu_ngay,v.den_ngay
    FROM dbo.VAN_HANH_PHONG v LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=v.ma_su_co
    CROSS JOIN Moc m
    WHERE v.loai_phieu='BT' AND v.trang_thai='CHAN_LICH' AND v.luc_lap<=m.luc
), HangTrong AS (
    SELECT h.ma_hang,h.ten_hang,COUNT(*) AS so_phong_trong
    FROM dbo.HANG_PHONG h JOIN dbo.PHONG p ON p.ma_hang=h.ma_hang
    WHERE @NgayDen<@NgayDi AND h.ma_hang=@MaHang AND h.trang_thai='MO_BAN'
      AND p.trang_thai_kinh_doanh='DANG_KINH_DOANH'
      AND NOT EXISTS (SELECT 1 FROM LichChan l WHERE l.ma_phong=p.ma_phong
                      AND l.tu_ngay<@NgayDi AND @NgayDen<l.den_ngay)
    GROUP BY h.ma_hang,h.ten_hang
)
SELECT ten_hang,so_phong_trong FROM HangTrong;
GO

-- Q01b-C1: 2 dòng, 1 phòng; theo đêm 900000 x 2 = 1800000, gói 1800000, Bữa sáng x 2.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaHang int = 2, @NgayDen date = '20261218', @NgayDi date = '20261220';
DECLARE @MocLuc datetime2(7) = '2026-12-08T10:00:00';
;WITH Moc AS (
    SELECT @MocLuc AS luc
), LichChan(ma_phong,tu_ngay,den_ngay) AS (
    SELECT d.ma_phong_du_kien,d.ngay_den,d.ngay_di
    FROM dbo.DON_DAT_PHONG d CROSS JOIN Moc m
    WHERE d.trang_thai='DA_XAC_NHAN'
      AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU c
                      WHERE c.ma_don=d.ma_don AND c.gio_vao_thuc_te<=m.luc)
    UNION ALL
    SELECT g.ma_phong,g.ngay_den_giu,g.ngay_di_giu
    FROM dbo.LUOT_GIU_PHONG g CROSS JOIN Moc m
    WHERE g.luc_giu<=m.luc AND m.luc<g.luc_het_han
      AND (g.luc_ket_thuc IS NULL OR m.luc<g.luc_ket_thuc)
    UNION ALL
    SELECT COALESCE(bg.ma_phong_dich,c.ma_phong),COALESCE(bg.ngay_doi_lich,c.tu_dem),c.den_dem
    FROM dbo.CHANG_LUU_TRU c JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don
    CROSS JOIN Moc m
    OUTER APPLY (
        SELECT TOP (1) v.ma_phong_dich,v.ngay_doi_lich
        FROM dbo.VAN_HANH_PHONG v
        WHERE d.hinh_thuc_tinh_gia='THEO_GOI' AND v.loai_ban_giao='CHUYEN_PHONG'
          AND v.ma_chang=c.ma_chang AND v.ma_chang_dich=c.ma_chang AND v.luc_ban_giao<=m.luc
        ORDER BY v.lan_ban_giao DESC,v.luc_ban_giao DESC,v.ma_phieu_vh DESC
    ) bg
    WHERE c.trang_thai='DANG_SU_DUNG' AND c.gio_vao_thuc_te<=m.luc
      AND COALESCE(bg.ngay_doi_lich,c.tu_dem)<c.den_dem
    UNION ALL
    SELECT COALESCE(v.ma_phong,s.ma_phong),v.tu_ngay,v.den_ngay
    FROM dbo.VAN_HANH_PHONG v LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=v.ma_su_co
    CROSS JOIN Moc m
    WHERE v.loai_phieu='BT' AND v.trang_thai='CHAN_LICH' AND v.luc_lap<=m.luc
), HangTrong AS (
    SELECT h.ma_hang,h.ten_hang,COUNT(*) AS so_phong_trong
    FROM dbo.HANG_PHONG h JOIN dbo.PHONG p ON p.ma_hang=h.ma_hang
    WHERE @NgayDen<@NgayDi AND h.ma_hang=@MaHang AND h.trang_thai='MO_BAN'
      AND p.trang_thai_kinh_doanh='DANG_KINH_DOANH'
      AND NOT EXISTS (SELECT 1 FROM LichChan l WHERE l.ma_phong=p.ma_phong
                      AND l.tu_ngay<@NgayDi AND @NgayDen<l.den_ngay)
    GROUP BY h.ma_hang,h.ten_hang
), Ky AS (
    SELECT DATEDIFF(day,@NgayDen,@NgayDi) AS so_dem,COUNT(*) AS so_dem_le
    FROM dbo.LICH_NGAY_LE WHERE ngay_le>=@NgayDen AND ngay_le<@NgayDi
), LoaiGia AS (
    SELECT so_dem,so_dem_le,so_dem-so_dem_le AS so_dem_thuong,
           CASE WHEN so_dem_le>=so_dem-so_dem_le THEN 'LE' ELSE 'THUONG' END AS loai_gia,
           CONVERT(bit,CASE WHEN so_dem_le=so_dem-so_dem_le THEN 1 ELSE 0 END) AS tang_dich_vu_br40
    FROM Ky
)
SELECT h.ten_hang,h.so_phong_trong,'THEO_DEM' AS hinh_thuc,
       k.so_dem,k.so_dem_le,k.so_dem_thuong,k.loai_gia,
       bg.don_gia AS don_gia_dem_tham_khao,k.so_dem*bg.don_gia AS tong_gia_tham_khao,
       k.tang_dich_vu_br40,CAST(NULL AS int) AS ma_goi,
       CAST(NULL AS nvarchar(150)) AS ten_goi,CAST(NULL AS nvarchar(max)) AS dich_vu_kem
FROM HangTrong h CROSS JOIN LoaiGia k
OUTER APPLY (
    SELECT TOP (1) g.don_gia FROM dbo.BANG_GIA_PHONG g
    WHERE g.ma_hang=h.ma_hang AND g.loai_dem=k.loai_gia
      AND g.tu_ngay<=@NgayDen AND (g.den_ngay IS NULL OR @NgayDen<g.den_ngay)
    ORDER BY g.tu_ngay DESC
) bg
UNION ALL
SELECT h.ten_hang,h.so_phong_trong,'THEO_GOI',
       k.so_dem,k.so_dem_le,k.so_dem_thuong,NULL,
       NULL,g.gia_goi,NULL,g.ma_goi,g.ten_goi,dv.dich_vu_kem
FROM HangTrong h CROSS JOIN LoaiGia k
JOIN dbo.GOI_LUU_TRU g ON g.ma_hang=h.ma_hang AND g.trang_thai_mo_ban='MO_BAN'
    AND (g.so_dem_co_dinh IS NULL OR g.so_dem_co_dinh=k.so_dem)
OUTER APPLY (
    SELECT STRING_AGG(CONVERT(nvarchar(max),CONCAT(d.ten_dich_vu,
               CASE WHEN c.so_luong_kem IS NOT NULL THEN CONCAT(N' × ',c.so_luong_kem) END)),N', ')
           WITHIN GROUP (ORDER BY d.ma_dich_vu) AS dich_vu_kem
    FROM dbo.CHI_TIET_GOI c JOIN dbo.DICH_VU d ON d.ma_dich_vu=c.ma_dich_vu
    WHERE c.ma_goi=g.ma_goi
) dv
ORDER BY hinh_thuc,ma_goi;
GO

-- Q01b-C2 BR40: 2 phòng; 1 lễ/1 thường, giá đêm LE 1100000, tổng 2200000, cờ 1; gói 1800000.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaHang int = 2, @NgayDen date = '20261231', @NgayDi date = '20270102';
DECLARE @MocLuc datetime2(7) = '2026-12-08T10:00:00';
;WITH Moc AS (
    SELECT @MocLuc AS luc
), LichChan(ma_phong,tu_ngay,den_ngay) AS (
    SELECT d.ma_phong_du_kien,d.ngay_den,d.ngay_di
    FROM dbo.DON_DAT_PHONG d CROSS JOIN Moc m
    WHERE d.trang_thai='DA_XAC_NHAN'
      AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU c
                      WHERE c.ma_don=d.ma_don AND c.gio_vao_thuc_te<=m.luc)
    UNION ALL
    SELECT g.ma_phong,g.ngay_den_giu,g.ngay_di_giu
    FROM dbo.LUOT_GIU_PHONG g CROSS JOIN Moc m
    WHERE g.luc_giu<=m.luc AND m.luc<g.luc_het_han
      AND (g.luc_ket_thuc IS NULL OR m.luc<g.luc_ket_thuc)
    UNION ALL
    SELECT COALESCE(bg.ma_phong_dich,c.ma_phong),COALESCE(bg.ngay_doi_lich,c.tu_dem),c.den_dem
    FROM dbo.CHANG_LUU_TRU c JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don
    CROSS JOIN Moc m
    OUTER APPLY (
        SELECT TOP (1) v.ma_phong_dich,v.ngay_doi_lich
        FROM dbo.VAN_HANH_PHONG v
        WHERE d.hinh_thuc_tinh_gia='THEO_GOI' AND v.loai_ban_giao='CHUYEN_PHONG'
          AND v.ma_chang=c.ma_chang AND v.ma_chang_dich=c.ma_chang AND v.luc_ban_giao<=m.luc
        ORDER BY v.lan_ban_giao DESC,v.luc_ban_giao DESC,v.ma_phieu_vh DESC
    ) bg
    WHERE c.trang_thai='DANG_SU_DUNG' AND c.gio_vao_thuc_te<=m.luc
      AND COALESCE(bg.ngay_doi_lich,c.tu_dem)<c.den_dem
    UNION ALL
    SELECT COALESCE(v.ma_phong,s.ma_phong),v.tu_ngay,v.den_ngay
    FROM dbo.VAN_HANH_PHONG v LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=v.ma_su_co
    CROSS JOIN Moc m
    WHERE v.loai_phieu='BT' AND v.trang_thai='CHAN_LICH' AND v.luc_lap<=m.luc
), HangTrong AS (
    SELECT h.ma_hang,h.ten_hang,COUNT(*) AS so_phong_trong
    FROM dbo.HANG_PHONG h JOIN dbo.PHONG p ON p.ma_hang=h.ma_hang
    WHERE @NgayDen<@NgayDi AND h.ma_hang=@MaHang AND h.trang_thai='MO_BAN'
      AND p.trang_thai_kinh_doanh='DANG_KINH_DOANH'
      AND NOT EXISTS (SELECT 1 FROM LichChan l WHERE l.ma_phong=p.ma_phong
                      AND l.tu_ngay<@NgayDi AND @NgayDen<l.den_ngay)
    GROUP BY h.ma_hang,h.ten_hang
), Ky AS (
    SELECT DATEDIFF(day,@NgayDen,@NgayDi) AS so_dem,COUNT(*) AS so_dem_le
    FROM dbo.LICH_NGAY_LE WHERE ngay_le>=@NgayDen AND ngay_le<@NgayDi
), LoaiGia AS (
    SELECT so_dem,so_dem_le,so_dem-so_dem_le AS so_dem_thuong,
           CASE WHEN so_dem_le>=so_dem-so_dem_le THEN 'LE' ELSE 'THUONG' END AS loai_gia,
           CONVERT(bit,CASE WHEN so_dem_le=so_dem-so_dem_le THEN 1 ELSE 0 END) AS tang_dich_vu_br40
    FROM Ky
)
SELECT h.ten_hang,h.so_phong_trong,'THEO_DEM' AS hinh_thuc,
       k.so_dem,k.so_dem_le,k.so_dem_thuong,k.loai_gia,
       bg.don_gia AS don_gia_dem_tham_khao,k.so_dem*bg.don_gia AS tong_gia_tham_khao,
       k.tang_dich_vu_br40,CAST(NULL AS int) AS ma_goi,
       CAST(NULL AS nvarchar(150)) AS ten_goi,CAST(NULL AS nvarchar(max)) AS dich_vu_kem
FROM HangTrong h CROSS JOIN LoaiGia k
OUTER APPLY (
    SELECT TOP (1) g.don_gia FROM dbo.BANG_GIA_PHONG g
    WHERE g.ma_hang=h.ma_hang AND g.loai_dem=k.loai_gia
      AND g.tu_ngay<=@NgayDen AND (g.den_ngay IS NULL OR @NgayDen<g.den_ngay)
    ORDER BY g.tu_ngay DESC
) bg
UNION ALL
SELECT h.ten_hang,h.so_phong_trong,'THEO_GOI',
       k.so_dem,k.so_dem_le,k.so_dem_thuong,NULL,
       NULL,g.gia_goi,NULL,g.ma_goi,g.ten_goi,dv.dich_vu_kem
FROM HangTrong h CROSS JOIN LoaiGia k
JOIN dbo.GOI_LUU_TRU g ON g.ma_hang=h.ma_hang AND g.trang_thai_mo_ban='MO_BAN'
    AND (g.so_dem_co_dinh IS NULL OR g.so_dem_co_dinh=k.so_dem)
OUTER APPLY (
    SELECT STRING_AGG(CONVERT(nvarchar(max),CONCAT(d.ten_dich_vu,
               CASE WHEN c.so_luong_kem IS NOT NULL THEN CONCAT(N' × ',c.so_luong_kem) END)),N', ')
           WITHIN GROUP (ORDER BY d.ma_dich_vu) AS dich_vu_kem
    FROM dbo.CHI_TIET_GOI c JOIN dbo.DICH_VU d ON d.ma_dich_vu=c.ma_dich_vu
    WHERE c.ma_goi=g.ma_goi
) dv
ORDER BY hinh_thuc,ma_goi;
GO

-- Q02-C1: khách 2, đơn 3:0/0; đơn 2:1 khoản/540000.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2;
;WITH DonCuaKhach AS (
    SELECT l.ma_luot, d.ma_don, d.ma_hang, d.ngay_den, d.ngay_di,
           d.trang_thai AS trang_thai_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), CocTheoDon AS (
    SELECT c.ma_don, COUNT(*) AS so_khoan_coc,
           SUM(c.so_tien_nhan) AS tong_coc_da_nhan
    FROM dbo.KHOAN_COC AS c
    JOIN DonCuaKhach AS d ON d.ma_don = c.ma_don
    GROUP BY c.ma_don
)
SELECT d.ma_luot, d.ma_don, h.ten_hang, d.ngay_den, d.ngay_di, d.trang_thai_don,
       COALESCE(c.so_khoan_coc, 0) AS so_khoan_coc,
       COALESCE(c.tong_coc_da_nhan, 0) AS tong_coc_da_nhan
FROM DonCuaKhach AS d
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
LEFT JOIN CocTheoDon AS c ON c.ma_don = d.ma_don
ORDER BY d.ngay_den DESC, d.ma_don DESC;
GO

-- Q02-C2: khách 1, lượt 1/đơn 1/Tiêu chuẩn/01-03/12/DA_TRA/1 khoản/360000.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int=1;
;WITH DonCuaKhach AS (
    SELECT l.ma_luot, d.ma_don, d.ma_hang, d.ngay_den, d.ngay_di,
           d.trang_thai AS trang_thai_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), CocTheoDon AS (
    SELECT c.ma_don, COUNT(*) AS so_khoan_coc,
           SUM(c.so_tien_nhan) AS tong_coc_da_nhan
    FROM dbo.KHOAN_COC AS c
    JOIN DonCuaKhach AS d ON d.ma_don = c.ma_don
    GROUP BY c.ma_don
)
SELECT d.ma_luot, d.ma_don, h.ten_hang, d.ngay_den, d.ngay_di, d.trang_thai_don,
       COALESCE(c.so_khoan_coc, 0) AS so_khoan_coc,
       COALESCE(c.tong_coc_da_nhan, 0) AS tong_coc_da_nhan
FROM DonCuaKhach AS d
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
LEFT JOIN CocTheoDon AS c ON c.ma_don = d.ma_don
ORDER BY d.ngay_den DESC, d.ma_don DESC;
GO

-- Q02-C3 mô phỏng 2 khoản: đơn 2 có 2/540000; vẫn 1 dòng/đơn. Không chứng minh giao dịch ghi.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2;
;WITH DonCuaKhach AS (
    SELECT l.ma_luot, d.ma_don, d.ma_hang, d.ngay_den, d.ngay_di,
           d.trang_thai AS trang_thai_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), CocMoPhong AS (
    SELECT c.ma_don, c.so_tien_nhan
    FROM dbo.KHOAN_COC AS c WHERE c.ma_coc <> 2
    UNION ALL
    SELECT c.ma_don, v.so_tien_nhan
    FROM dbo.KHOAN_COC AS c
    CROSS APPLY (VALUES (CONVERT(decimal(19,0),200000)),
                        (CONVERT(decimal(19,0),340000))) AS v(so_tien_nhan)
    WHERE c.ma_coc=2 AND c.ma_don=2
      AND c.ma_giao_dich_coc='MAU39-COC-02' AND c.so_tien_nhan=540000
), CocTheoDon AS (
    SELECT c.ma_don, COUNT(*) AS so_khoan_coc,
           SUM(c.so_tien_nhan) AS tong_coc_da_nhan
    FROM CocMoPhong AS c JOIN DonCuaKhach AS d ON d.ma_don = c.ma_don
    GROUP BY c.ma_don
)
SELECT d.ma_luot, d.ma_don, h.ten_hang, d.ngay_den, d.ngay_di, d.trang_thai_don,
       COALESCE(c.so_khoan_coc, 0) AS so_khoan_coc,
       COALESCE(c.tong_coc_da_nhan, 0) AS tong_coc_da_nhan
FROM DonCuaKhach AS d
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
LEFT JOIN CocTheoDon AS c ON c.ma_don = d.ma_don
ORDER BY d.ngay_den DESC, d.ma_don DESC;
GO

-- Q03-C1: khách 2: 1 dòng đơn 2/yêu cầu 1/phương án 1/1800000/DONG_Y/DA_AP_DUNG.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2;
;WITH DonCuaKhach AS (
    SELECT d.ma_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), YeuCau AS (
    SELECT y.ma_don, y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao
    FROM dbo.YEU_CAU_THAY_DOI AS y
    JOIN DonCuaKhach AS d ON d.ma_don = y.ma_don
), PhuongAn AS (
    SELECT p.ma_don, p.ma_yeu_cau_doi, p.ma_phuong_an,
           p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
           p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
    FROM dbo.PHUONG_AN_DOI_PHONG AS p
    JOIN DonCuaKhach AS d ON d.ma_don = p.ma_don
)
SELECT COALESCE(y.ma_don, p.ma_don) AS ma_don,
       y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao,
       p.ma_phuong_an, p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
       p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
FROM YeuCau AS y
FULL OUTER JOIN PhuongAn AS p
    ON p.ma_yeu_cau_doi = y.ma_yeu_cau_doi AND p.ma_don = y.ma_don
WHERE y.ma_yeu_cau_doi IS NOT NULL OR p.ma_yeu_cau_doi IS NULL
ORDER BY ma_don, y.ma_yeu_cau_doi, p.ma_phuong_an;
GO

-- Q03-C2: khách 1, 0 dòng; không lẫn đơn 2.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int=1;
;WITH DonCuaKhach AS (
    SELECT d.ma_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), YeuCau AS (
    SELECT y.ma_don, y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao
    FROM dbo.YEU_CAU_THAY_DOI AS y
    JOIN DonCuaKhach AS d ON d.ma_don = y.ma_don
), PhuongAn AS (
    SELECT p.ma_don, p.ma_yeu_cau_doi, p.ma_phuong_an,
           p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
           p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
    FROM dbo.PHUONG_AN_DOI_PHONG AS p
    JOIN DonCuaKhach AS d ON d.ma_don = p.ma_don
)
SELECT COALESCE(y.ma_don, p.ma_don) AS ma_don,
       y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao,
       p.ma_phuong_an, p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
       p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
FROM YeuCau AS y
FULL OUTER JOIN PhuongAn AS p
    ON p.ma_yeu_cau_doi = y.ma_yeu_cau_doi AND p.ma_don = y.ma_don
WHERE y.ma_yeu_cau_doi IS NOT NULL OR p.ma_yeu_cau_doi IS NULL
ORDER BY ma_don, y.ma_yeu_cau_doi, p.ma_phuong_an;
GO

-- Q03-C3 mô phỏng: yêu cầu 1 còn 1 dòng, các cột phương án NULL. DA_HOAN_TAT giữ nguyên, không kiểm luồng trạng thái.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2;
;WITH DonCuaKhach AS (
    SELECT d.ma_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), YeuCau AS (
    SELECT y.ma_don, y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao
    FROM dbo.YEU_CAU_THAY_DOI AS y
    JOIN DonCuaKhach AS d ON d.ma_don = y.ma_don
), PhuongAn AS (
    SELECT p.ma_don, p.ma_yeu_cau_doi, p.ma_phuong_an,
           p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
           p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
    FROM dbo.PHUONG_AN_DOI_PHONG AS p
    JOIN DonCuaKhach AS d ON d.ma_don = p.ma_don WHERE NOT (p.ma_don=2 AND p.ma_phuong_an=1)
)
SELECT COALESCE(y.ma_don, p.ma_don) AS ma_don,
       y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao,
       p.ma_phuong_an, p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
       p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
FROM YeuCau AS y
FULL OUTER JOIN PhuongAn AS p
    ON p.ma_yeu_cau_doi = y.ma_yeu_cau_doi AND p.ma_don = y.ma_don
WHERE y.ma_yeu_cau_doi IS NOT NULL OR p.ma_yeu_cau_doi IS NULL
ORDER BY ma_don, y.ma_yeu_cau_doi, p.ma_phuong_an;
GO

-- Q03-C4 mô phỏng trực tiếp: đơn 2/phương án 1, cột yêu cầu NULL; không kiểm thao tác tạo.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2;
;WITH DonCuaKhach AS (
    SELECT d.ma_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), YeuCau AS (
    SELECT y.ma_don, y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao
    FROM dbo.YEU_CAU_THAY_DOI AS y
    JOIN DonCuaKhach AS d ON d.ma_don = y.ma_don WHERE NOT (y.ma_don=2 AND y.ma_yeu_cau_doi=1)
), PhuongAn AS (
    SELECT p.ma_don, CASE WHEN p.ma_don=2 AND p.ma_phuong_an=1 THEN NULL ELSE p.ma_yeu_cau_doi END AS ma_yeu_cau_doi, p.ma_phuong_an,
           p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
           p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
    FROM dbo.PHUONG_AN_DOI_PHONG AS p
    JOIN DonCuaKhach AS d ON d.ma_don = p.ma_don
)
SELECT COALESCE(y.ma_don, p.ma_don) AS ma_don,
       y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao,
       p.ma_phuong_an, p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
       p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
FROM YeuCau AS y
FULL OUTER JOIN PhuongAn AS p
    ON p.ma_yeu_cau_doi = y.ma_yeu_cau_doi AND p.ma_don = y.ma_don
WHERE y.ma_yeu_cau_doi IS NOT NULL OR p.ma_yeu_cau_doi IS NULL
ORDER BY ma_don, y.ma_yeu_cau_doi, p.ma_phuong_an;
GO

-- Q04-C1 đúng 24h: 1 dòng, co_the_huy=1, 50%, 270000.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2, @MaDon int = 2, @LucHuy datetime2(7) = '2026-12-19T14:00:00';
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan, cc.tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO

-- Q04-C2 trễ 1 giây: được hủy, 0%, 0 đồng.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2, @MaDon int = 2, @LucHuy datetime2(7) = '2026-12-19T14:00:01';
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan, cc.tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO

-- Q04-C3 đã trả: đơn 1 DA_TRA, co_the_huy=0, tỷ lệ/tiền NULL.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int=1, @MaDon int=1, @LucHuy datetime2(7)='2026-12-04T12:00:00';
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan, cc.tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO

-- Q04-C4 mô phỏng LE, dùng tỷ lệ dưới mốc mẫu 0: được hủy, hoàn 0; không xác nhận chính sách lễ/thu cọc.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2, @MaDon int = 2, @LucHuy datetime2(7) = '2026-12-19T14:00:00';
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, 'LE' AS loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan, cc.tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO

-- Q04-C5 mô phỏng check-in14:00/hủy14:05: DA_XAC_NHAN nhưng co_the_huy=0, tỷ lệ/tiền NULL.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2, @MaDon int = 2, @LucHuy datetime2(7) = '2026-12-20T14:05:00';
;WITH ChangKiemThu AS (
    SELECT c.ma_don, c.gio_vao_thuc_te FROM dbo.CHANG_LUU_TRU AS c
    UNION ALL
    SELECT @MaDon, CONVERT(datetime2(7), '2026-12-20T14:00:00')
), DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM ChangKiemThu AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan, cc.tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO

-- Q04-C6 mô phỏng đã hoàn100k/tổng xử lý500k: hoàn thêm40000.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2, @MaDon int = 2, @LucHuy datetime2(7) = '2026-12-19T14:00:00';
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan + 100000 AS tien_da_hoan, cc.tong_coc_da_xu_ly + 500000 AS tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO

-- Q04-C7 đơn3 CHO_XEP chưa cọc: co_the_huy=1, cọc0, tiền0, tỷ lệ NULL.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2, @MaDon int = 3, @LucHuy datetime2(7) = '2026-12-19T14:00:00';
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan, cc.tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO

-- Q04-C8 mô phỏng đã hoàn300k/tổng xử lý300k: số âm bị chặn, tiền0; không xác nhận hoàn vượt hợp lệ.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int = 2, @MaDon int = 2, @LucHuy datetime2(7) = '2026-12-19T14:00:00';
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan + 300000 AS tien_da_hoan, cc.tong_coc_da_xu_ly + 300000 AS tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO

-- Q04-C9 đúng mốc đủ từ xác nhận3: nếu xác nhận/cọc có tại mốc đó, tỷ lệ100/hoàn540000. Đọc kết quả nguồn trước kết luận.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview' THROW 51000, N'Sai DB lab.', 1;
DECLARE @MaKhachDemo int=2, @MaDon int=2, @LucHuy datetime2(7);
SELECT @LucHuy=DATEADD(hour,-d.moc_hoan_du_gio,x.gio_check_in_thong_bao)
FROM dbo.DON_DAT_PHONG AS d JOIN dbo.XAC_NHAN_DON AS x ON x.ma_don=d.ma_don
WHERE d.ma_don=@MaDon AND x.ma_xac_nhan=3;
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan, cc.tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT @LucHuy AS luc_huy_kiem_thu, t.moc_hoan_du_gio, t.ty_le_hoan_tu_moc_du, t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE GREATEST(0, LEAST(
               ROUND(CONVERT(decimal(28,0), t.tong_coc_da_nhan)
                     * CONVERT(decimal(5,4), t.ty_le_hoan / 100.0), 0) - t.tien_da_hoan,
               t.tong_coc_da_nhan - t.tong_coc_da_xu_ly
           ))
       END AS tien_hoan_them_du_kien
FROM TyLe AS t;
GO
