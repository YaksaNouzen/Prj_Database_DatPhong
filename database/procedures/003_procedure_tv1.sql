-- TV1 - Chỉ đọc. Chạy sau hai script schema/theo-tv, không chạy lại schema/seed.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
-- Q01a: Tra phòng trống; 0 dòng khi hết phòng.
CREATE OR ALTER PROCEDURE dbo.usp_TV1_TraPhongTrong
    @MaHang int, @NgayDen date, @NgayDi date, @MocLuc datetime2(7)
AS
BEGIN
    SET NOCOUNT ON;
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
END;
GO

-- Q01b: Giá tham khảo, chưa phải giá xác nhận; không tính/thu cọc.
CREATE OR ALTER PROCEDURE dbo.usp_TV1_TraGiaLuuTru
    @MaHang int, @NgayDen date, @NgayDi date, @MocLuc datetime2(7)
AS
BEGIN
    SET NOCOUNT ON;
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
END;
GO

-- Q04: Mã khách demo chưa thay thế phân quyền. Không xử lý BR29.
CREATE OR ALTER PROCEDURE dbo.usp_TV1_XemTruocHuyDon
    @MaKhach int, @MaDon int, @LucHuy datetime2(7)
AS
BEGIN
    SET NOCOUNT ON;
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhach AND d.ma_don = @MaDon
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
END;
GO
