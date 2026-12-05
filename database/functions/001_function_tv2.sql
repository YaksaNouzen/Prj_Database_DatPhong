-- Chạy sau hai script DDL theo TV. Giờ truyền vào là giờ địa phương của khách sạn.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER FUNCTION dbo.ufn_TV2_PhongTrongTheoKy
(
    @MaHang int, @NgayDen date, @NgayDi date, @MocLuc datetime2(7), @BoQuaMaGiu int
)
RETURNS TABLE
AS RETURN
(
    WITH LichChan AS
    (
        SELECT d.ma_phong_du_kien AS ma_phong, d.ngay_den AS tu_ngay, d.ngay_di AS den_ngay
        FROM dbo.DON_DAT_PHONG AS d
        WHERE d.trang_thai = 'DA_XAC_NHAN' AND d.ma_phong_du_kien IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                          WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @MocLuc)
    
        UNION ALL
        SELECT g.ma_phong, g.ngay_den_giu, g.ngay_di_giu
        FROM dbo.LUOT_GIU_PHONG AS g
        WHERE (@BoQuaMaGiu IS NULL OR g.ma_giu <> @BoQuaMaGiu)
          AND g.luc_giu <= @MocLuc AND @MocLuc < g.luc_het_han
          AND (g.luc_ket_thuc IS NULL OR @MocLuc < g.luc_ket_thuc)
    
        UNION ALL
        SELECT COALESCE(bg.ma_phong_dich, c.ma_phong), COALESCE(bg.ngay_doi_lich, c.tu_dem), c.den_dem
        FROM dbo.CHANG_LUU_TRU AS c
        JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
        OUTER APPLY
        (
            SELECT TOP (1) v.ma_phong_dich, v.ngay_doi_lich
            FROM dbo.VAN_HANH_PHONG AS v
            WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI' AND v.loai_ban_giao = 'CHUYEN_PHONG'
              AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
              AND v.luc_ban_giao <= @MocLuc
            ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
        ) AS bg
        WHERE c.trang_thai = 'DANG_SU_DUNG' AND c.gio_vao_thuc_te <= @MocLuc
          AND COALESCE(bg.ngay_doi_lich, c.tu_dem) < c.den_dem
    
        UNION ALL
        SELECT COALESCE(v.ma_phong, s.ma_phong), v.tu_ngay, v.den_ngay
        FROM dbo.VAN_HANH_PHONG AS v
        LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
        WHERE v.loai_phieu = 'BT' AND v.trang_thai = 'CHAN_LICH' AND v.luc_lap <= @MocLuc
    )
    SELECT p.ma_phong, p.so_phong, h.ten_hang
    FROM dbo.PHONG AS p
    JOIN dbo.HANG_PHONG AS h ON h.ma_hang = p.ma_hang
    WHERE @MocLuc IS NOT NULL AND @NgayDen < @NgayDi
      AND p.ma_hang = @MaHang AND p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
      AND NOT EXISTS
      (
          SELECT 1 FROM LichChan AS l
          WHERE l.ma_phong = p.ma_phong AND l.tu_ngay < @NgayDi AND @NgayDen < l.den_ngay
      )
);
GO

CREATE OR ALTER FUNCTION dbo.ufn_TV2_TinhMucCocBao
(
    @TongGia decimal(19,0), @LoaiKy varchar(12), @MienCoc bit
)
RETURNS decimal(19,0)
AS
BEGIN
    RETURN CONVERT(decimal(19,0),
        CASE
            WHEN @TongGia IS NULL OR @TongGia < 0 OR @MienCoc IS NULL THEN NULL
            WHEN @LoaiKy = 'LE' AND @MienCoc = 0 THEN @TongGia
            WHEN @LoaiKy = 'THUONG' AND @MienCoc = 1 THEN 0
            WHEN @LoaiKy = 'THUONG' AND @MienCoc = 0
                THEN ROUND(@TongGia * CONVERT(decimal(3,2), 0.30), 0)
        END);
END;
GO
