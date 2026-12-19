-- F5 nguyên tệp trên DB người dùng đã cài 001. Không cần nạp mẫu. Chọn Q để đọc kết quả.
-- Khôi phục trạng thái chạy ở đầu/cuối tệp. Chỉ tạm ngừng thực thi khi guard từ chối DB.
SET NOEXEC OFF;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_ID()<=4 OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2
 OR (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo'))<>25
 OR NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'HotelBooking.VanDap.Schema' AND CONVERT(nvarchar(40),value)=N'25-v3')
    SET NOEXEC ON;
GO

-- Dùng chung | Mốc đọc vấn đáp. DEMO đọc 12:00 ngày nạp; CSDL khác dùng giờ Việt Nam hiện tại.
-- Gọi SELECT dbo.fn_VD_MocDoc(); chỉ dùng ở Q, không dùng trong thủ tục cập nhật hay trigger.
CREATE OR ALTER FUNCTION dbo.fn_VD_MocDoc()
RETURNS datetime2(0)
AS
BEGIN
    DECLARE @MocDemo datetime2(0);
    SELECT @MocDemo=TRY_CONVERT(datetime2(0),moc.value)
    FROM sys.extended_properties AS moc
    WHERE moc.class=0 AND moc.name=N'HotelBooking.VanDap.MocDemo'
      AND EXISTS(
          SELECT 1
          FROM sys.extended_properties
          WHERE class=0 AND name=N'HotelBooking.VanDap.002'
            AND CONVERT(nvarchar(20),value)=N'DEMO'
      );
    RETURN COALESCE(@MocDemo,CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'));
END;
GO

-- TV4 | FUNCTION ufn_TV4_TongHopHoaDon | Tính dư nợ tổng, không phân bổ vào hóa đơn phòng. BR16,17,23.
-- Dùng: SELECT * FROM dbo.ufn_TV4_TongHopHoaDon(NULL). Nguồn: HOA_DON_TONG, HOA_DON_PHONG, KHOAN_THU. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER FUNCTION dbo.ufn_TV4_TongHopHoaDon (@MaTong int)
RETURNS TABLE AS RETURN
(
 SELECT t.ma_hoa_don_tong,COALESCE(t.ma_luot_chung,d.ma_luot) ma_luot,t.ma_don_rieng,t.luc_thanh_toan,
        p.chi_phi+COALESCE(t.phi_tra_som_le,0) AS chi_phi,c.da_can,kt.da_thu,kt.da_hoan,
        COALESCE(t.tien_hoan_coc,0) AS tien_hoan_coc,COALESCE(t.phi_tra_som_le,0) AS phi_tra_som_le,
        p.chi_phi+COALESCE(t.phi_tra_som_le,0)-c.da_can-kt.da_thu+kt.da_hoan AS so_con_phai_thu
 FROM dbo.HOA_DON_TONG t
 LEFT JOIN dbo.DON_DAT_PHONG d ON d.ma_don=t.ma_don_rieng
 CROSS APPLY(
    SELECT COALESCE(SUM(COALESCE(l.tien,0)+COALESCE(a.tien,0)),0) AS chi_phi
    FROM dbo.v_ChangThuocTong h
    OUTER APPLY(
        SELECT SUM(CONVERT(decimal(38,0),ROUND(so_luong*don_gia,0))) AS tien
        FROM dbo.CHI_TIET_HOA_DON_PHONG
        WHERE ma_chang=h.ma_chang) l
    OUTER APPLY(
        SELECT SUM(CONVERT(decimal(38,0),so_tien_dieu_chinh)) AS tien
        FROM dbo.DIEU_CHINH_HOA_DON
        WHERE ma_chang=h.ma_chang AND trang_thai='DA_DUYET') a
    WHERE h.ma_hoa_don_tong=t.ma_hoa_don_tong AND h.luc_lap_hd IS NOT NULL AND h.luc_chot IS NOT NULL
 ) p
 CROSS APPLY(
     SELECT COALESCE(SUM(CONVERT(decimal(38,0),k.so_tien_nhan)),0)-COALESCE(t.tien_hoan_coc,0) AS da_can
     FROM dbo.v_CocThuocTong k
     WHERE k.ma_tong_da_dung=t.ma_hoa_don_tong AND t.ma_qt_coc IS NOT NULL) c
 CROSS APPLY(
     SELECT COALESCE(SUM(CONVERT(decimal(38,0),k.so_tien_thu)),0) da_thu,
        COALESCE(SUM(COALESCE(a.da_hoan,0)),0) da_hoan
        FROM dbo.KHOAN_THU k
   OUTER APPLY(
       SELECT SUM(CONVERT(decimal(38,0),r.so_tien_thu)) da_hoan
       FROM dbo.KHOAN_THU r
       WHERE r.ma_thu_goc=k.ma_khoan_thu) a
   WHERE k.ma_hoa_don_tong=t.ma_hoa_don_tong) kt
 WHERE @MaTong IS NULL OR t.ma_hoa_don_tong=@MaTong
);
GO

-- TV5 | FUNCTION ufn_TV5_CapQuyen | Kiểm vai trò hiện tại của nhân viên. BR19,33.
-- Dùng: SELECT dbo.ufn_TV5_CapQuyen(1,SYSDATETIME()). Nguồn: NHAN_VIEN. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER FUNCTION dbo.ufn_TV5_CapQuyen (@MaNhanVien int,@ThoiDiem datetime2(0))
RETURNS int AS
BEGIN
 RETURN COALESCE((
         SELECT CASE WHEN n.ma_vai_tro='QUAN_LY' THEN 2 ELSE 0 END
 FROM dbo.NHAN_VIEN n

 WHERE n.ma_nhan_vien=@MaNhanVien AND n.trang_thai='HOAT_DONG' AND @ThoiDiem IS NOT NULL),0);
END;
GO

-- TV1 | FUNCTION fn_TV1_TinhTienHoanThem | Tính tiền hoàn dự kiến. BR24,25.
-- Dùng: SELECT dbo.fn_TV1_TinhTienHoanThem(100,0,0,50). Nguồn: Các tham số tiền và tỷ lệ. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER FUNCTION dbo.fn_TV1_TinhTienHoanThem
(
    @TongCocDaNhan decimal(38,0),
    @TienDaHoan decimal(38,0),
    @TongCocDaXuLy decimal(38,0),
    @TyLeHoan decimal(5,2)
)
RETURNS decimal(38,0)
AS
BEGIN
    IF @TongCocDaNhan IS NULL OR @TienDaHoan IS NULL
       OR @TongCocDaXuLy IS NULL OR @TyLeHoan IS NULL
        RETURN NULL;

    RETURN CONVERT(decimal(38,0),
        GREATEST(0, LEAST(
            ROUND(CONVERT(decimal(28,0), @TongCocDaNhan)
                  * CONVERT(decimal(5,4), @TyLeHoan / 100.0), 0) - @TienDaHoan,
            @TongCocDaNhan - @TongCocDaXuLy
        ))
    );
END;
GO

-- TV2 | FUNCTION ufn_TV2_TinhMucCocBao | Tính mức cọc 0/30/100. BR22.
-- Dùng: SELECT dbo.ufn_TV2_TinhMucCocBao(100,'LE',0). Nguồn: Giá báo và loại kỳ. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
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

-- TV2 | FUNCTION ufn_TV2_PhongTrongTheoKy | Tìm phòng trống suốt kỳ. BR01–04,11,20,37.
-- Dùng: Q06. Nguồn: DON_DAT_PHONG, LUOT_GIU_PHONG, CHANG_LUU_TRU, VAN_HANH_PHONG, PHONG. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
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
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.CHANG_LUU_TRU AS c
                          WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @MocLuc)

        UNION ALL
        SELECT g.ma_phong, g.ngay_den_giu, g.ngay_di_giu
        FROM dbo.LUOT_GIU_PHONG AS g
        WHERE (@BoQuaMaGiu IS NULL OR g.ma_giu <> @BoQuaMaGiu)
          AND g.luc_giu <= @MocLuc AND @MocLuc < DATEADD(minute,30,g.luc_giu)
          AND (g.gio_dong_som IS NULL OR @MocLuc < g.gio_dong_som)

        UNION ALL
        SELECT COALESCE(bg.ma_phong_dich, c.ma_phong), COALESCE(bg.ngay_doi_lich, c.tu_dem), CASE WHEN CONVERT(date,@MocLuc)>=c.den_dem THEN DATEADD(day,1,CONVERT(date,@MocLuc)) ELSE c.den_dem END
        FROM dbo.CHANG_LUU_TRU AS c
        JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
        OUTER APPLY
        (
            SELECT TOP (1) v.ma_phong_dich, v.ngay_doi_lich
            FROM dbo.VAN_HANH_PHONG AS v
            WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI' AND v.ma_phong_dich IS NOT NULL
              AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
              AND v.luc_ban_giao <= @MocLuc
            ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
        ) AS bg
        WHERE (c.gio_ra_thuc_te IS NULL OR c.gio_ra_thuc_te>@MocLuc) AND c.gio_vao_thuc_te <= @MocLuc
          AND (COALESCE(bg.ngay_doi_lich,c.tu_dem)<c.den_dem OR CONVERT(date,@MocLuc)>=c.den_dem)

        UNION ALL
        SELECT COALESCE(v.ma_phong, s.ma_phong), v.tu_ngay, v.den_ngay
        FROM dbo.VAN_HANH_PHONG AS v
        LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
        WHERE v.loai_chan IS NOT NULL AND v.trang_thai = 'CHAN_LICH' AND v.luc_lap <= @MocLuc
    )
    SELECT p.ma_phong, p.so_phong, h.ten_hang
    FROM dbo.PHONG AS p
    JOIN dbo.HANG_PHONG AS h ON h.ma_hang = p.ma_hang
    WHERE @MocLuc IS NOT NULL AND @NgayDen < @NgayDi
      AND p.ma_hang = @MaHang AND p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
      AND NOT EXISTS
      (
          SELECT 1
          FROM LichChan AS l
          WHERE l.ma_phong = p.ma_phong AND l.tu_ngay < @NgayDi AND @NgayDen < l.den_ngay
      )
);
GO

-- TV3 | FUNCTION fn_TV3_SuCoPhong | Tra sự cố và quyết định theo phòng. BR11,36.
-- Dùng: SELECT * FROM dbo.fn_TV3_SuCoPhong(1). Nguồn: SU_CO_PHONG. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER FUNCTION dbo.fn_TV3_SuCoPhong(@MaPhong int)
RETURNS TABLE AS RETURN
(
    SELECT ma_su_co,ma_phong,ma_nv_ghi_nhan,thoi_diem_ghi_nhan,mo_ta,trang_thai,ma_nv_quyet_dinh,luc_quyet_dinh,noi_dung_quyet_dinh
    FROM dbo.SU_CO_PHONG
    WHERE ma_phong=@MaPhong);
GO

-- TV4 | VIEW v_TV4_BangKeHoaDonPhong | Xem chi phí của đúng hóa đơn phòng. BR14,15,17.
-- Dùng: SELECT * FROM dbo.v_TV4_BangKeHoaDonPhong. Nguồn: CHANG_LUU_TRU, CHI_TIET_HOA_DON_PHONG, DIEU_CHINH_HOA_DON. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER VIEW dbo.v_TV4_BangKeHoaDonPhong AS
 SELECT h.ma_chang,h.ma_chung_tu_phong,h.ma_hoa_don_tong,h.ma_don,d.ma_luot,h.luc_lap_hd,h.luc_chot,
        COALESCE(l.tien_dong,0) AS tien_dong,COALESCE(a.dieu_chinh,0) AS dieu_chinh,
        COALESCE(l.tien_dong,0)+COALESCE(a.dieu_chinh,0) AS chi_phi_phong
 FROM dbo.v_ChangThuocTong h
 JOIN dbo.DON_DAT_PHONG d ON d.ma_don=h.ma_don
 OUTER APPLY(
     SELECT SUM(CONVERT(decimal(38,0),ROUND(so_luong*don_gia,0))) AS tien_dong
     FROM dbo.CHI_TIET_HOA_DON_PHONG
     WHERE ma_chang=h.ma_chang) l
 OUTER APPLY(
     SELECT SUM(CONVERT(decimal(38,0),so_tien_dieu_chinh)) AS dieu_chinh
     FROM dbo.DIEU_CHINH_HOA_DON
     WHERE ma_chang=h.ma_chang AND trang_thai='DA_DUYET') a
 WHERE h.luc_lap_hd IS NOT NULL;
GO

-- TV5 | VIEW v_TV5_SuDungDichVu | Đối chiếu dịch vụ chịu phí và không chịu phí. BR13,14,40.
-- Dùng: SELECT * FROM dbo.v_TV5_SuDungDichVu. Nguồn: DICH_VU, PHAT_SINH_CHANG. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER VIEW dbo.v_TV5_SuDungDichVu AS
 SELECT dv.ma_dich_vu,dv.ten_dich_vu,COUNT_BIG(p.ma_phat_sinh) AS so_lan,
        SUM(CASE WHEN p.tinh_phi=1 THEN p.so_luong ELSE 0 END) AS so_luong_tinh_phi,
        SUM(CASE WHEN p.tinh_phi=0 THEN p.so_luong ELSE 0 END) AS so_luong_khong_phi
 FROM dbo.DICH_VU dv
 LEFT JOIN dbo.PHAT_SINH_CHANG p ON p.ma_dich_vu=dv.ma_dich_vu AND p.trang_thai='DA_XAC_NHAN'
 GROUP BY dv.ma_dich_vu,dv.ten_dich_vu;
GO

-- TV1 | VIEW vw_TV1_LichSuDatPhong | Xem lịch sử đặt và cọc. BR18.
-- Dùng: SELECT * FROM dbo.vw_TV1_LichSuDatPhong. Nguồn: KHACH_HANG, LUOT_LUU_TRU, DON_DAT_PHONG, HANG_PHONG, KHOAN_COC. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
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


-- TV2 | VIEW v_TV2_NguonPhongDangO | Chặng mở chiếm đúng một phòng thực tế.
-- Phiếu chuyển trong cùng chặng chuyển phòng vật lý mà vẫn giữ chứng từ của chặng gói.
CREATE OR ALTER VIEW dbo.v_TV2_NguonPhongDangO
AS
SELECT c.ma_chang,c.ma_don,
       COALESCE(bg.ma_phong_dich,c.ma_phong) AS ma_phong,
       bg.ma_phieu_vh AS ma_phieu_chuyen_gan_nhat
FROM dbo.CHANG_LUU_TRU c
OUTER APPLY (
    SELECT TOP (1) v.ma_phieu_vh,v.ma_phong_dich
    FROM dbo.VAN_HANH_PHONG v
    WHERE v.ma_chang=c.ma_chang AND v.ma_chang_dich=c.ma_chang
      AND v.ma_phong_dich IS NOT NULL
    ORDER BY v.lan_ban_giao DESC,v.luc_ban_giao DESC,v.ma_phieu_vh DESC
) bg
WHERE c.gio_ra_thuc_te IS NULL;
GO

-- TV2 | VIEW v_TV2_TrangThaiPhong | DANG_O/TRONG theo nguồn chiếm vật lý. BR07,30,35,37.
-- Xem tình trạng chiếm phòng. Việc dọn, bảo trì và kinh doanh có ý nghĩa riêng.
CREATE OR ALTER VIEW dbo.v_TV2_TrangThaiPhong
AS
SELECT p.ma_phong,p.so_phong,p.trang_thai_kinh_doanh,
       CASE WHEN COUNT(g.ma_chang)>0 THEN 'DANG_O' ELSE 'TRONG' END AS trang_thai_chiem,
       COUNT(g.ma_chang) AS so_chang_dang_o
FROM dbo.PHONG p
LEFT JOIN dbo.v_TV2_NguonPhongDangO g ON g.ma_phong=p.ma_phong
GROUP BY p.ma_phong,p.so_phong,p.trang_thai_kinh_doanh;
GO

-- TV2 | VIEW v_TV2_PhongDangO | Chi tiết khách theo phòng thực tế đang chiếm.
CREATE OR ALTER VIEW dbo.v_TV2_PhongDangO
AS
SELECT d.ma_don,d.ma_luot,c.ma_chang,k.ho_ten AS ten_khach,
       p.ma_phong,p.so_phong,c.gio_vao_thuc_te,c.den_dem AS ngay_ket_thuc_chang,
       d.ngay_di AS ngay_di_tren_don,g.ma_phieu_chuyen_gan_nhat
FROM dbo.v_TV2_NguonPhongDangO g
JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=g.ma_chang
JOIN dbo.DON_DAT_PHONG d ON d.ma_don=g.ma_don
JOIN dbo.LUOT_LUU_TRU l ON l.ma_luot=d.ma_luot
JOIN dbo.KHACH_HANG k ON k.ma_khach=l.ma_khach
JOIN dbo.PHONG p ON p.ma_phong=g.ma_phong;
GO


-- TV2 | VIEW v_TV2_BuongPhong_PhongDangO | Buồng phòng xem số phòng, không xem khách. BR19,35.
-- Dùng: SELECT * FROM dbo.v_TV2_BuongPhong_PhongDangO. Nguồn: v_TV2_PhongDangO. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER VIEW dbo.v_TV2_BuongPhong_PhongDangO
AS
SELECT ma_phong, so_phong
FROM dbo.v_TV2_PhongDangO
GROUP BY ma_phong, so_phong;
GO

-- TV4 | VIEW v_TV4_DoiSoatCoc | Đối soát cọc từng khoản. BR23.
-- Dùng: SELECT * FROM dbo.v_TV4_DoiSoatCoc. Nguồn: KHOAN_COC, DON_DAT_PHONG. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER VIEW dbo.v_TV4_DoiSoatCoc AS
SELECT k.ma_coc,k.ma_don,d.ma_luot,d.trang_thai AS trang_thai_don,
       k.ma_giao_dich_coc,k.luc_nhan,k.so_tien_nhan,k.ma_tong_da_dung,
       k.tien_hoan_dong_don AS da_hoan,
       CASE WHEN k.ma_qt_dong_don IS NOT NULL THEN k.so_tien_nhan-k.tien_hoan_dong_don ELSE 0 END AS da_giu_lai,
       CASE WHEN k.ma_tong_da_dung IS NULL AND k.ma_qt_dong_don IS NULL THEN k.so_tien_nhan ELSE 0 END AS con_chua_xu_ly
FROM dbo.v_CocThuocTong k
JOIN dbo.DON_DAT_PHONG d ON d.ma_don=k.ma_don;
GO

-- TV3 | VIEW v_TV3_PhieuDon | Xem việc dọn theo phiếu bàn giao. BR10.
-- Dùng: SELECT * FROM dbo.v_TV3_PhieuDon. Nguồn: VAN_HANH_PHONG, PHONG. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER VIEW dbo.v_TV3_PhieuDon AS
SELECT d.ma_phieu_vh,d.ma_nv_phu_trach,d.trang_thai,d.luc_lap,p.ma_phong,p.so_phong
FROM dbo.VAN_HANH_PHONG d
JOIN dbo.VAN_HANH_PHONG bg ON bg.ma_phieu_vh=d.ma_phieu_ban_giao
JOIN dbo.PHONG p ON p.ma_phong=bg.ma_phong
WHERE d.ma_phieu_ban_giao IS NOT NULL;
GO

-- TV1 | PROCEDURE usp_TV1_TraGiaLuuTru | Tra giá tham khảo cho phòng trống. BR01,20,40.
-- Dùng: EXEC dbo.usp_TV1_TraGiaLuuTru 1,'20300101','20300103','20291201'. Nguồn: PHONG, LICH_NGAY_LE, HANG_PHONG. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER PROCEDURE dbo.usp_TV1_TraGiaLuuTru @MaHang int,@Den date,@Di date,@Moc datetime2(0)
AS
BEGIN
 SET NOCOUNT ON;
 IF @Den IS NULL OR @Di IS NULL OR @Den>=@Di OR @Moc IS NULL OR @MaHang IS NULL THROW 56010,N'Kỳ tra giá không hợp lệ.',1;
 DECLARE @Dem int=DATEDIFF(day,@Den,@Di);
 DECLARE @Le int=(
     SELECT COUNT(*)
     FROM dbo.LICH_NGAY_LE
     WHERE ngay_le>=@Den AND ngay_le<@Di AND luc_xac_nhan<=@Moc);

 SELECT p.ma_phong,p.so_phong,p.ten_hang,h.gia_co_so_dem AS don_gia,
        h.gia_co_so_dem*@Dem AS tien_phong,@Le AS so_dem_le,200000*@Le AS phu_thu_ngay_le,
        h.gia_co_so_dem*@Dem+200000*@Le AS gia_tham_khao,
        CONVERT(bit,CASE WHEN @Le=@Dem-@Le THEN 1 ELSE 0 END) AS tang_dich_vu
 FROM dbo.ufn_TV2_PhongTrongTheoKy(@MaHang,@Den,@Di,@Moc,NULL) p
 JOIN dbo.HANG_PHONG h ON h.ma_hang=@MaHang;
END;
GO

-- TV4 | PROCEDURE usp_TV4_GhiThuTong | Ghi thu vào tổng hoặc hoàn dư về nguồn trả trước. BR16,17,32.
-- Dùng: EXEC dbo.usp_TV4_GhiThuTong 1,'TRA_TRUOC','DEMO-01',100000,'THE',1,N'Người nộp'. Nguồn: HOA_DON_TONG, LUOT_LUU_TRU, KHOAN_THU. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER PROCEDURE dbo.usp_TV4_GhiThuTong @MaTong int,@Loai varchar(24),@MaGiaoDich varchar(100),@SoTien decimal(19,0),
 @PhuongThuc varchar(24),@MaNv int,@NguoiNop nvarchar(150)=NULL,@MaThuGoc int=NULL
AS
BEGIN
 SET NOCOUNT ON;
 SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 56040,N'Gọi ngoài giao dịch và tắt IMPLICIT_TRANSACTIONS.',1;
 IF @Loai IS NULL OR @Loai NOT IN('TRA_TRUOC','THU_KHI_THANH_TOAN','HOAN_THU_TRUOC')
 OR @PhuongThuc IS NULL OR @PhuongThuc NOT IN('TIEN_MAT','CHUYEN_KHOAN','THE')
 OR NULLIF(TRIM(@MaGiaoDich),'') IS NULL OR ISNULL(@SoTien,0)<=0
 OR (@Loai='HOAN_THU_TRUOC' AND (@MaTong IS NOT NULL OR @MaThuGoc IS NULL))
 OR (@Loai<>'HOAN_THU_TRUOC' AND (@MaTong IS NULL OR @MaThuGoc IS NOT NULL))
 THROW 56041,N'Tham số hoặc nguồn giao dịch không hợp lệ.',1;
 SET @NguoiNop=NULLIF(TRIM(@NguoiNop),N'');
 DECLARE @Cu int,@Rieng int,@Chuan varchar(5),@Luot int,@DaChot datetime2(0),@NopGoc nvarchar(150),@PcGoc varchar(24),@TienGoc decimal(19,0),@Dich int=@MaTong;
 DECLARE @Moc datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
 BEGIN TRY
  BEGIN TRAN;
  IF NOT EXISTS(
      SELECT 1
      FROM dbo.NHAN_VIEN
      WHERE ma_nhan_vien=@MaNv AND trang_thai='HOAT_DONG') THROW 56041,N'Nhân viên không hoạt động.',1;
  SELECT @Cu=ma_khoan_thu
  FROM dbo.KHOAN_THU WITH(UPDLOCK,HOLDLOCK)
  WHERE ma_giao_dich_thu=@MaGiaoDich;
  IF @Cu IS NOT NULL
  BEGIN
   IF NOT EXISTS(
       SELECT 1
       FROM dbo.KHOAN_THU k
       LEFT JOIN dbo.KHOAN_THU g ON g.ma_khoan_thu=k.ma_thu_goc
       WHERE k.ma_khoan_thu=@Cu
     AND k.loai_thu=@Loai AND k.so_tien_thu=@SoTien AND COALESCE(k.phuong_thuc,g.phuong_thuc)=@PhuongThuc
     AND ISNULL(k.ma_hoa_don_tong,0)=ISNULL(@MaTong,0) AND ISNULL(k.ma_thu_goc,0)=ISNULL(@MaThuGoc,0)
     AND ISNULL(COALESCE(k.ten_ben_tra,g.ten_ben_tra),N'')=ISNULL(@NguoiNop,N''))
   THROW 56042,N'Mã giao dịch đã dùng cho nội dung khác.',1;
   COMMIT;
   SELECT @Cu AS ma_khoan_thu;
   RETURN;
  END;
  IF @Loai='HOAN_THU_TRUOC'
  BEGIN
   SELECT @Dich=ma_hoa_don_tong,@NopGoc=ten_ben_tra,@PcGoc=phuong_thuc,@TienGoc=so_tien_thu
   FROM dbo.KHOAN_THU WITH(UPDLOCK,HOLDLOCK)
   WHERE ma_khoan_thu=@MaThuGoc AND loai_thu='TRA_TRUOC';
   IF @Dich IS NULL OR @NopGoc IS NULL OR @NguoiNop IS NULL OR @NguoiNop<>@NopGoc OR @PcGoc<>@PhuongThuc
   THROW 56043,N'Hoàn về đúng người nộp và phương thức của khoản trả trước.',1;
  END;
  SELECT @DaChot=t.luc_thanh_toan,@Rieng=t.ma_don_rieng,@Luot=l.ma_luot,@Chuan=l.che_do_thanh_toan
  FROM dbo.HOA_DON_TONG t WITH(UPDLOCK,HOLDLOCK)
  LEFT JOIN dbo.DON_DAT_PHONG d ON d.ma_don=t.ma_don_rieng
  JOIN dbo.LUOT_LUU_TRU l WITH(UPDLOCK,HOLDLOCK) ON l.ma_luot=COALESCE(t.ma_luot_chung,d.ma_luot)
  WHERE t.ma_hoa_don_tong=@Dich;
  IF @Luot IS NULL OR @DaChot IS NOT NULL OR @Chuan IS NULL OR @Chuan<>CASE WHEN @Rieng IS NULL THEN 'CHUNG' ELSE 'RIENG' END
   THROW 56044,N'Tổng phải còn nháp và đúng chế độ đã chọn.',1;
  -- Chỉ thu/hoàn cho đúng thành viên của tổng. Phạm vi khóa áp dụng cho lần ghi này.
  IF EXISTS(
   SELECT 1
   FROM dbo.v_ChangThuocTong h WITH(UPDLOCK,HOLDLOCK)
   JOIN dbo.DON_DAT_PHONG d WITH(HOLDLOCK) ON d.ma_don=h.ma_don
   WHERE h.ma_hoa_don_tong=@Dich AND (d.ma_luot<>@Luot OR (@Rieng IS NOT NULL AND d.ma_don<>@Rieng)))
   THROW 56048,N'Hóa đơn phòng không thuộc đúng đơn hoặc lượt của tổng.',1;
  IF EXISTS(
   SELECT 1
   FROM dbo.v_CocThuocTong k WITH(HOLDLOCK)
   WHERE k.ma_tong_da_dung=@Dich AND NOT EXISTS(
    SELECT 1
    FROM dbo.v_ChangThuocTong h
    WHERE h.ma_hoa_don_tong=@Dich AND h.ma_don=k.ma_don))
   THROW 56049,N'Cọc cấn không thuộc đơn có hóa đơn phòng trong tổng.',1;

  IF @Loai='TRA_TRUOC' AND (@Rieng IS NULL OR @NguoiNop IS NULL) THROW 56045,N'Chỉ RIENG nhận trước và phải ghi người nộp.',1;
  IF @Loai='THU_KHI_THANH_TOAN' AND
   (@SoTien>COALESCE((
               SELECT so_con_phai_thu
               FROM dbo.ufn_TV4_TongHopHoaDon(@Dich)),0)
    OR EXISTS(
        SELECT 1
        FROM dbo.v_ChangThuocTong
        WHERE ma_hoa_don_tong=@Dich AND luc_chot IS NULL))
   THROW 56046,N'Tiền thu vượt số phải thu hoặc còn hóa đơn phòng chưa chốt.',1;
  IF @Loai='HOAN_THU_TRUOC' AND
   (@SoTien>@TienGoc-COALESCE((
               SELECT SUM(so_tien_thu)
               FROM dbo.KHOAN_THU WITH(UPDLOCK,HOLDLOCK)
               WHERE ma_thu_goc=@MaThuGoc),0)
    OR @SoTien>-COALESCE((
            SELECT so_con_phai_thu
            FROM dbo.ufn_TV4_TongHopHoaDon(@Dich)),0)
    OR NOT EXISTS(
        SELECT 1
        FROM dbo.v_ChangThuocTong
        WHERE ma_hoa_don_tong=@Dich AND luc_chot IS NOT NULL)
    OR EXISTS(
        SELECT 1
        FROM dbo.v_ChangThuocTong
        WHERE ma_hoa_don_tong=@Dich AND luc_chot IS NULL))
   THROW 56047,N'Hoàn dư khi các hóa đơn đã chốt, trong giới hạn khoản gốc và tiền dư của tổng.',1;
  INSERT dbo.KHOAN_THU(ma_hoa_don_tong,ma_thu_goc,ma_giao_dich_thu,loai_thu,so_tien_thu,phuong_thuc,luc_thu,ma_nv_thu,ten_ben_tra)
  VALUES(@MaTong,@MaThuGoc,@MaGiaoDich,@Loai,@SoTien,CASE WHEN @MaThuGoc IS NULL THEN @PhuongThuc END,@Moc,@MaNv,CASE WHEN @MaThuGoc IS NULL THEN @NguoiNop END);
  SET @Cu=SCOPE_IDENTITY(); COMMIT;
  SELECT @Cu AS ma_khoan_thu;
 END TRY BEGIN CATCH
  IF XACT_STATE()<>0 ROLLBACK;
  THROW;
 END CATCH;
END;
GO

-- TV2 | PROCEDURE usp_TV2_GiuPhong | Hai lễ tân chỉ một người giữ được phòng. BR02–04,22,28,40.
-- Dùng: EXEC dbo.usp_TV2_GiuPhong @MaDon=1,@MaPhong=1,@MaLeTan=1. Nguồn: DON_DAT_PHONG, LUOT_GIU_PHONG, v_XacNhanTheoDon, HANG_PHONG, LICH_NGAY_LE. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER PROCEDURE dbo.usp_TV2_GiuPhong
    @MaDon int, @MaPhong int, @MaLeTan int, @MaGoi int = NULL, @NgayGuiYeuCauDaXacMinh date = NULL, @MucCocKyLeDaDuyet decimal(19,0)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0 OR (2 & @@OPTIONS) = 2
    BEGIN
        -- Trả lỗi qua mã RETURN để tránh làm hỏng giao dịch caller bật XACT_ABORT.
        SELECT 53000 AS ma_loi, N'TV2 cần chạy ngoài giao dịch và với IMPLICIT_TRANSACTIONS OFF.' AS thong_bao;
        RETURN 53000;
    END;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaDon IS NULL OR @MaPhong IS NULL OR @MaLeTan IS NULL
        THROW 53002, N'Thiếu mã đơn, phòng hoặc lễ tân.', 1;

    DECLARE @TaiNguyen nvarchar(255), @Khoa int, @LoiKhoa nvarchar(2048),
            @Moc datetime2(7), @LucGhi datetime2(0), @Den date, @Di date,
            @Hang int, @TrangThai varchar(24), @MaGiu int, @HetHan datetime2(0),
            @GiaDem decimal(19,0), @GiaGoi decimal(19,0), @TongGia decimal(19,0), @Coc decimal(19,0);
    BEGIN TRY
        BEGIN TRANSACTION;
        SET @TaiNguyen = CONCAT(N'TV2:DON:', @MaDon);
        EXEC @Khoa = sys.sp_getapplock
            @Resource = @TaiNguyen, @LockMode = 'Exclusive', @LockOwner = 'Transaction',
            @LockTimeout = 5000, @DbPrincipal = 'public';
        IF @Khoa < 0
        BEGIN
            SET @LoiKhoa = CONCAT(N'Không lấy được khóa DON TV2. Mã sp_getapplock: ', @Khoa, N'.');
            THROW 53001, @LoiKhoa, 1;
        END;
        SET @TaiNguyen = CONCAT(N'TV2:PHONG:', @MaPhong);
        EXEC @Khoa = sys.sp_getapplock
            @Resource = @TaiNguyen, @LockMode = 'Exclusive', @LockOwner = 'Transaction',
            @LockTimeout = 5000, @DbPrincipal = 'public';
        IF @Khoa < 0
        BEGIN
            SET @LoiKhoa = CONCAT(N'Không lấy được khóa PHONG TV2. Mã sp_getapplock: ', @Khoa, N'.');
            THROW 53001, @LoiKhoa, 1;
        END;
        SET @Moc = CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time' AS datetime2(7));
        SET @LucGhi = CONVERT(datetime2(0), CONVERT(char(19), @Moc, 126), 126);
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.NHAN_VIEN
            WHERE ma_nhan_vien = @MaLeTan AND trang_thai = 'HOAT_DONG')
            THROW 53003, N'Không tìm thấy nhân viên lễ tân đang hoạt động.', 1;
        SELECT @Hang = d.ma_hang, @Den = d.ngay_den, @Di = d.ngay_di, @TrangThai = d.trang_thai
        FROM dbo.DON_DAT_PHONG AS d WITH (UPDLOCK, HOLDLOCK)
        WHERE d.ma_don = @MaDon AND d.loai_ky_ap_dung IS NULL AND d.hinh_thuc_tinh_gia IS NULL;

        IF @TrangThai IS NULL OR @TrangThai NOT IN ('CHO_XEP','CHO_KHACH_XAC_NHAN','CHO_LE_TAN_XAC_NHAN')
           OR @Den < CONVERT(date, @Moc)
           OR EXISTS (
               SELECT 1
               FROM dbo.v_XacNhanTheoDon
               WHERE ma_don = @MaDon)
            THROW 53004, N'Đơn không ở trạng thái cho phép giữ lần đầu hoặc kỳ đã qua.', 1;
        IF EXISTS
        (
            SELECT 1
            FROM dbo.LUOT_GIU_PHONG
            WHERE ma_don = @MaDon AND luc_giu <= @Moc AND @Moc < DATEADD(minute,30,luc_giu)
              AND (gio_dong_som IS NULL OR @Moc < gio_dong_som)
        ) THROW 53005, N'Đơn đã có lượt giữ còn hiệu lực.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang, @Den, @Di, @Moc, NULL)
            WHERE ma_phong = @MaPhong)
            THROW 53006, N'Phòng sai hạng, ngừng kinh doanh hoặc bị chặn trong kỳ.', 1;

        DECLARE @SoDem int = DATEDIFF(day, @Den, @Di), @SoDemLe int,
                @LoaiKy varchar(12), @Mien bit;
        SELECT @SoDemLe = COUNT(*)
        FROM dbo.LICH_NGAY_LE WITH (HOLDLOCK)
        WHERE ngay_le >= @Den AND ngay_le < @Di AND luc_xac_nhan <= @Moc;

        SET @LoaiKy = CASE WHEN @SoDemLe > 0 THEN 'LE' ELSE 'THUONG' END;
        -- Ngày khách gửi theo lịch khách sạn, do lễ tân đối chiếu từ yêu cầu gốc.
        -- Không dùng giờ giữ/xác nhận thay ngày khách gửi.
        IF @NgayGuiYeuCauDaXacMinh > CONVERT(date, @LucGhi)
            THROW 53007, N'Ngày khách gửi đã xác minh không thể sau ngày giữ phòng.', 1;
        IF @LoaiKy = 'THUONG' AND @SoDem > 2 AND @NgayGuiYeuCauDaXacMinh IS NULL
           AND DATEDIFF(day, CONVERT(date, @LucGhi), @Den) <= 2
            THROW 53007, N'Cần lễ tân đối chiếu và nhập ngày khách gửi yêu cầu gốc.', 1;
        SET @Mien = CASE WHEN @LoaiKy = 'THUONG' AND
                            (@SoDem <= 2 OR DATEDIFF(day, @NgayGuiYeuCauDaXacMinh, @Den) BETWEEN 1 AND 2)
                         THEN 1 ELSE 0 END;
        IF @MaGoi IS NULL
        BEGIN
            SELECT @GiaDem=gia_co_so_dem
            FROM dbo.HANG_PHONG WITH (HOLDLOCK)
            WHERE ma_hang=@Hang;
            IF @GiaDem IS NULL THROW 53008,N'Hạng phòng chưa có giá cơ sở.',1;
            SET @TongGia = TRY_CONVERT(decimal(19,0), @GiaDem * CONVERT(decimal(10,0), @SoDem));
        END
        ELSE
        BEGIN
            SELECT @GiaGoi = gia_goi
            FROM dbo.GOI_LUU_TRU WITH (HOLDLOCK)
            WHERE ma_goi = @MaGoi AND ma_hang = @Hang AND trang_thai_mo_ban = 'MO_BAN'
              AND (so_dem_co_dinh IS NULL OR so_dem_co_dinh = @SoDem);
            IF @GiaGoi IS NULL
                THROW 53008, N'Gói không mở bán hoặc không khớp hạng và số đêm.', 1;
            SET @TongGia = @GiaGoi;
        END;

        IF @SoDemLe>0 AND (@MucCocKyLeDaDuyet IS NULL OR @MucCocKyLeDaDuyet<=0 OR @MucCocKyLeDaDuyet>@TongGia+200000*@SoDemLe)
            THROW 53010,N'Kỳ lễ cần mức cọc đã duyệt; chưa tự chọn cơ sở tính cọc.',1;
        SET @Coc=CASE WHEN @SoDemLe>0 THEN @MucCocKyLeDaDuyet ELSE dbo.ufn_TV2_TinhMucCocBao(@TongGia,@LoaiKy,@Mien) END;
        IF @Coc IS NULL THROW 53009, N'Giá hoặc mức cọc đã tính vượt phạm vi hay không hợp lệ.', 1;

        INSERT dbo.LUOT_GIU_PHONG
            (ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu,
             ma_goi, don_gia_dem_da_bao, gia_goi_da_bao, muc_coc_da_bao,so_dem_le_da_bao)
        VALUES (@MaDon, @MaPhong, @Den, @Di, @MaLeTan, @LucGhi, @MaGoi, @GiaDem, @GiaGoi, @Coc,@SoDemLe);
        SET @MaGiu = CONVERT(int, SCOPE_IDENTITY());
        SELECT @HetHan = DATEADD(minute,30,luc_giu)
        FROM dbo.LUOT_GIU_PHONG
        WHERE ma_giu = @MaGiu;

        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_KHACH_XAC_NHAN', ma_phong_du_kien = @MaPhong
        WHERE ma_don = @MaDon;
        COMMIT TRANSACTION;

        SELECT @MaGiu AS ma_giu, @HetHan AS luc_het_han, @TongGia+200000*@SoDemLe AS tong_gia_da_bao, @Coc AS muc_coc_da_bao, @SoDemLe AS so_dem_le,200000*@SoDemLe AS phu_thu_ngay_le,
               @LoaiKy AS loai_ky_coc,
               CONVERT(bit, CASE WHEN @MaGoi IS NULL AND @SoDemLe = @SoDem - @SoDemLe THEN 1 ELSE 0 END) AS tang_dich_vu_br40;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- TV3 | PROCEDURE usp_TV3_LichSuSuCo | Tra sự cố có kiểm mã phòng. BR11,36.
-- Dùng: EXEC dbo.usp_TV3_LichSuSuCo 1. Nguồn: PHONG, SU_CO_PHONG. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER PROCEDURE dbo.usp_TV3_LichSuSuCo @MaPhong int AS
BEGIN
 IF NOT EXISTS(
     SELECT 1
     FROM dbo.PHONG
     WHERE ma_phong=@MaPhong) THROW 53030,N'Phòng không tồn tại.',1;
 SELECT *
 FROM dbo.fn_TV3_SuCoPhong(@MaPhong)
 ORDER BY thoi_diem_ghi_nhan,ma_su_co;
END;
GO

-- TV5 | Cập nhật giá cơ sở theo hạng.
CREATE OR ALTER PROCEDURE dbo.usp_TV5_CapNhatGiaCoSo @MaHang int,@DonGia decimal(19,0),@MaNhanVien int
AS
BEGIN
    SET NOCOUNT ON;
    IF ISNULL(@DonGia,-1)<0 THROW 55002,N'Giá không hợp lệ.',1;
    IF ISNULL(dbo.ufn_TV5_CapQuyen(@MaNhanVien,SYSDATETIME()),0)<>2 THROW 55003,N'Cần quyền quản lý.',1;
    UPDATE dbo.HANG_PHONG SET gia_co_so_dem=@DonGia WHERE ma_hang=@MaHang;
    IF @@ROWCOUNT=0 THROW 55004,N'Hạng phòng không tồn tại.',1;
END;
GO

-- TV1 | TRIGGER trg_TV1_PhanHoiSauTraPhong | Chặn phản hồi trước trả phòng. BR39.
-- Dùng: Ghi PHAN_HOI, xem 007. Nguồn: PHAN_HOI, DON_DAT_PHONG. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER TRIGGER dbo.trg_TV1_PhanHoiSauTraPhong
ON dbo.PHAN_HOI
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE i.ma_don IS NOT NULL
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.DON_DAT_PHONG AS d
              WHERE d.ma_don = i.ma_don AND d.trang_thai = 'DA_TRA'
          )
    )
        THROW 51001, N'Chỉ được gửi phản hồi theo đơn đã trả phòng.', 1;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE i.ma_luot IS NOT NULL
          AND (
              NOT EXISTS (
                  SELECT 1
                  FROM dbo.DON_DAT_PHONG AS d
                  WHERE d.ma_luot = i.ma_luot AND d.trang_thai = 'DA_TRA'
              )
              OR EXISTS (
                  SELECT 1
                  FROM dbo.DON_DAT_PHONG AS d
                  WHERE d.ma_luot = i.ma_luot
                    AND (d.trang_thai IS NULL OR d.trang_thai NOT IN ('DA_TRA', 'DA_HUY', 'NO_SHOW'))
              )
          )
    )
        THROW 51002,
              N'Chỉ được gửi phản hồi theo lượt đã hoàn tất và có ít nhất một đơn đã trả phòng.', 1;
END;
GO

-- TV2 | TRIGGER TR_TV2_DON_DAT_PHONG_audit_trang_thai | Ghi giờ nhận đơn và đổi trạng thái. BR19,36.
-- Chạy cùng giao dịch ghi đơn. thoi_diem dùng giờ Việt Nam, độ chính xác một giây.
CREATE OR ALTER TRIGGER dbo.TR_TV2_DON_DAT_PHONG_audit_trang_thai
ON dbo.DON_DAT_PHONG
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(trang_thai) RETURN;

    DECLARE @ThoiDiem datetime2(0) =
        CONVERT(datetime2(0), DATETRUNC(second,SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'));
    DECLARE @Login sysname = ORIGINAL_LOGIN();

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, hanh_dong, doi_tuong, khoa_ban_ghi,
         truoc_thay_doi, sau_thay_doi)
    SELECT @ThoiDiem, @Login,
           CASE WHEN d.ma_don IS NULL THEN 'TAO_DON' ELSE 'DOI_TRANG_THAI' END,
           N'dbo.DON_DAT_PHONG', CONVERT(nvarchar(11), i.ma_don),
           CASE WHEN d.ma_don IS NOT NULL
                THEN CONCAT(N'{"trang_thai":"', STRING_ESCAPE(d.trang_thai, 'json'), N'"}') END,
           CONCAT(N'{"trang_thai":"', STRING_ESCAPE(i.trang_thai, 'json'), N'"}')
    FROM inserted AS i
    LEFT JOIN deleted AS d ON d.ma_don = i.ma_don
    WHERE d.ma_don IS NULL OR i.trang_thai <> d.trang_thai;
END;
GO


-- TV2 | TRIGGER tr_TV2_ChangKiemChiemPhong | Giữ mỗi phòng tối đa một chặng mở.
-- Thử KT-TV2-CHIEM-PHONG trong 007. Đóng/mở chặng tự đổi kết quả view trong cùng giao dịch.
CREATE OR ALTER TRIGGER dbo.tr_TV2_ChangKiemChiemPhong
ON dbo.CHANG_LUU_TRU
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (
        SELECT 1
        FROM inserted i LEFT JOIN deleted d ON d.ma_chang=i.ma_chang
        WHERE i.gio_ra_thuc_te IS NULL
          AND (d.ma_chang IS NULL OR d.gio_ra_thuc_te IS NOT NULL OR i.ma_phong<>d.ma_phong)
    ) RETURN;

    DECLARE @Khoa int;
    EXEC @Khoa=sys.sp_getapplock @Resource=N'TV2:CHIEM_PHONG',
         @LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000,@DbPrincipal='public';
    IF @Khoa<0 THROW 56920,N'Không lấy được khóa kiểm tra chiếm phòng. Hãy thử lại.',1;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.v_TV2_NguonPhongDangO g WITH(READCOMMITTEDLOCK) ON g.ma_chang=i.ma_chang
        JOIN dbo.v_TV2_NguonPhongDangO khac WITH(READCOMMITTEDLOCK) ON khac.ma_phong=g.ma_phong AND khac.ma_chang<>g.ma_chang
    ) THROW 56921,N'Phòng thực tế đã có chặng khác đang chiếm.',1;
END;
GO

-- TV2 | TRIGGER tr_TV2_BanGiaoKiemChiemPhong | Kiểm phòng thực khi thêm/sửa/xóa phiếu chuyển cùng chặng.
-- Phiếu trả, phiếu dọn và bảo trì giữ luồng riêng.
CREATE OR ALTER TRIGGER dbo.tr_TV2_BanGiaoKiemChiemPhong
ON dbo.VAN_HANH_PHONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Chang TABLE(ma_chang int PRIMARY KEY);
    INSERT @Chang
    SELECT ma_chang FROM inserted WHERE ma_chang=ma_chang_dich AND ma_phong_dich IS NOT NULL
    UNION
    SELECT ma_chang FROM deleted WHERE ma_chang=ma_chang_dich AND ma_phong_dich IS NOT NULL;
    IF @@ROWCOUNT=0 RETURN;

    DECLARE @Khoa int;
    EXEC @Khoa=sys.sp_getapplock @Resource=N'TV2:CHIEM_PHONG',
         @LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000,@DbPrincipal='public';
    IF @Khoa<0 THROW 56920,N'Không lấy được khóa kiểm tra chiếm phòng. Hãy thử lại.',1;

    IF EXISTS (
        SELECT 1
        FROM @Chang c
        JOIN dbo.v_TV2_NguonPhongDangO g WITH(READCOMMITTEDLOCK) ON g.ma_chang=c.ma_chang
        JOIN dbo.v_TV2_NguonPhongDangO khac WITH(READCOMMITTEDLOCK) ON khac.ma_phong=g.ma_phong AND khac.ma_chang<>g.ma_chang
    ) THROW 56922,N'Phiếu chuyển làm một phòng thực tế có hai chặng đang chiếm.',1;
END;
GO


-- TV3 | TRIGGER tr_TV3_AuditSuCo | Ghi audit khi sự cố đổi trạng thái. BR19,36.
-- Dùng: Cập nhật SU_CO_PHONG, xem 007. Nguồn: SU_CO_PHONG, NHAT_KY_KIEM_TOAN. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER TRIGGER dbo.tr_TV3_AuditSuCo ON dbo.SU_CO_PHONG AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 INSERT dbo.NHAT_KY_KIEM_TOAN(thoi_diem,tai_khoan_thuc_hien,hanh_dong,doi_tuong,khoa_ban_ghi,truoc_thay_doi,sau_thay_doi)
 SELECT SYSDATETIME(),ORIGINAL_LOGIN(),'DOI_TRANG_THAI',N'dbo.SU_CO_PHONG',i.ma_su_co,d.trang_thai,i.trang_thai
 FROM inserted i
 JOIN deleted d ON d.ma_su_co=i.ma_su_co
 WHERE i.trang_thai<>d.trang_thai;
END;
GO

-- TV4 | TRIGGER TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot | Khóa dòng đã chốt và đúng nguồn phí. BR13–15.
-- Dùng: Ghi CHI_TIET_HOA_DON_PHONG, xem 007. Nguồn: HOA_DON_PHONG, PHAT_SINH_CHANG, v_XacNhanTheoDon. Kiểm kết quả theo câu Q hoặc ca 007 tương ứng.
CREATE OR ALTER TRIGGER dbo.TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot
ON dbo.CHI_TIET_HOA_DON_PHONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM (
            SELECT ma_chang
            FROM inserted
            UNION
            SELECT ma_chang
            FROM deleted) AS a
        JOIN dbo.CHANG_LUU_TRU AS h ON h.ma_chang = a.ma_chang
        WHERE h.luc_chot IS NOT NULL
    )
        THROW 54121, N'Hóa đơn phòng đã chốt: không thêm, sửa hoặc xóa dòng. Ghi điều chỉnh có duyệt (BR15, BR33).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.PHAT_SINH_CHANG AS ps ON ps.ma_phat_sinh = i.ma_phat_sinh
        JOIN dbo.CHANG_LUU_TRU AS h ON h.ma_chang = i.ma_chang
        WHERE ps.ma_chang <> h.ma_chang OR ps.tinh_phi <> 1 OR ps.trang_thai <> 'DA_XAC_NHAN'
           OR (ps.ma_xac_nhan_phu_thu IS NOT NULL AND (i.so_luong<>ps.so_luong OR i.don_gia<>ps.don_gia_ap_dung))
    )
        THROW 54122, N'Phí phát sinh phải đã xác nhận, có tính phí và thuộc đúng chặng của hóa đơn (BR13, BR14).', 1;

    IF EXISTS (
        SELECT d.ma_dong_hd,d.ma_chang,d.ma_phat_sinh
        FROM deleted d JOIN dbo.PHAT_SINH_CHANG p ON p.ma_phat_sinh=d.ma_phat_sinh
        WHERE p.ma_xac_nhan_phu_thu IS NOT NULL
        EXCEPT
        SELECT ma_dong_hd,ma_chang,ma_phat_sinh FROM inserted
    ) THROW 56509,N'Giữ dòng phụ thu đã ghi; điều chỉnh qua chứng từ riêng.',1;


    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.v_XacNhanTheoDon AS x ON x.ma_xac_nhan = i.ma_xac_nhan_goi
        JOIN dbo.CHANG_LUU_TRU AS h ON h.ma_chang = i.ma_chang
        JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
        WHERE x.ma_don <> c.ma_don
    )
        THROW 54123, N'Dòng tiền gói phải dùng bản xác nhận của chính đơn sở hữu chặng.', 1;
END;
GO

-- TV5 | Kiểm toán giá cơ sở.
CREATE OR ALTER TRIGGER dbo.tr_TV5_AuditGiaCoSo ON dbo.HANG_PHONG AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.NHAT_KY_KIEM_TOAN(thoi_diem,tai_khoan_thuc_hien,hanh_dong,doi_tuong,khoa_ban_ghi,truoc_thay_doi,sau_thay_doi)
    SELECT SYSDATETIME(),ORIGINAL_LOGIN(),'DOI_GIA',N'dbo.HANG_PHONG',i.ma_hang,d.gia_co_so_dem,i.gia_co_so_dem
    FROM inserted i JOIN deleted d ON d.ma_hang=i.ma_hang
    WHERE i.gia_co_so_dem<>d.gia_co_so_dem;
END;
GO

-- TV2 | Khóa cơ sở và số đêm lễ của báo giá đã được xác nhận.
CREATE OR ALTER TRIGGER dbo.tr_VD25_KhoaBaoGia ON dbo.LUOT_GIU_PHONG AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT i.ma_giu,i.ma_don,i.ma_phong,i.ngay_den_giu,i.ngay_di_giu,i.ma_goi,
               i.don_gia_dem_da_bao,i.gia_goi_da_bao,i.so_dem_le_da_bao,i.muc_coc_da_bao,i.ly_do_ket_thuc
        FROM inserted i JOIN dbo.XAC_NHAN_DON x WITH (UPDLOCK,HOLDLOCK) ON x.ma_giu=i.ma_giu
        EXCEPT
        SELECT ma_giu,ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_goi,
               don_gia_dem_da_bao,gia_goi_da_bao,so_dem_le_da_bao,muc_coc_da_bao,ly_do_ket_thuc
        FROM deleted
    ) THROW 56500,N'Báo giá đã xác nhận được giữ nguyên.',1;
END;
GO

-- TV2 | Kiểm xác nhận lần đầu dùng đúng báo giá đã nhận.
CREATE OR ALTER TRIGGER dbo.tr_VD25_XacNhanBaoGia ON dbo.XAC_NHAN_DON AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT ma_xac_nhan,ma_giu,lan_xac_nhan,ma_goi,don_gia_dem_chot,tong_gia_chot,muc_coc_chot
        FROM deleted WHERE lan_xac_nhan=1
        EXCEPT
        SELECT ma_xac_nhan,ma_giu,lan_xac_nhan,ma_goi,don_gia_dem_chot,tong_gia_chot,muc_coc_chot
        FROM inserted
    ) THROW 56501,N'Giữ giá xác nhận lần đầu; việc đổi dùng xác nhận riêng.',1;
    IF EXISTS (
        SELECT 1
        FROM inserted i JOIN dbo.LUOT_GIU_PHONG g WITH (UPDLOCK,HOLDLOCK) ON g.ma_giu=i.ma_giu
        WHERE i.lan_xac_nhan=1 AND (ISNULL(g.ly_do_ket_thuc,'')<>'XAC_NHAN_DAT' OR
            ISNULL(i.ma_goi,-1)<>ISNULL(g.ma_goi,-1)
            OR ISNULL(i.don_gia_dem_chot,-1)<>ISNULL(g.don_gia_dem_da_bao,-1)
            OR i.tong_gia_chot<>COALESCE(g.gia_goi_da_bao,g.don_gia_dem_da_bao*DATEDIFF(day,g.ngay_den_giu,g.ngay_di_giu))+200000*g.so_dem_le_da_bao
            OR i.muc_coc_chot<>g.muc_coc_da_bao
        )
    ) THROW 56502,N'Xác nhận lần đầu phải khớp báo giá và khoản cọc đã báo.',1;
END;
GO

-- TV4 | Bảo vệ nguồn phụ thu. Một phát sinh dùng số đêm đã báo; UNIQUE ngăn ghi lại cùng xác nhận.
CREATE OR ALTER TRIGGER dbo.tr_VD25_NguonPhuThu ON dbo.PHAT_SINH_CHANG AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.DICH_VU v ON v.ma_dich_vu=i.ma_dich_vu
        JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=i.ma_chang
        LEFT JOIN dbo.XAC_NHAN_DON x ON x.ma_xac_nhan=i.ma_xac_nhan_phu_thu
        LEFT JOIN dbo.LUOT_GIU_PHONG g ON g.ma_giu=x.ma_giu
        WHERE (v.ma_nghiep_vu='PHU_THU_NGAY_LE' AND
              (g.ma_giu IS NULL OR c.ma_don<>g.ma_don OR i.so_luong<>g.so_dem_le_da_bao
               OR i.don_gia_ap_dung<>200000 OR i.tinh_phi<>1 OR i.thuoc_goi<>0 OR i.trang_thai<>'DA_XAC_NHAN'))
           OR (i.ma_xac_nhan_phu_thu IS NOT NULL AND ISNULL(v.ma_nghiep_vu,'')<>'PHU_THU_NGAY_LE')
    ) THROW 56503,N'Sai nguồn hoặc giá của phụ thu lễ.',1;
    IF EXISTS (
        SELECT ma_phat_sinh,ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,ma_xac_nhan_phu_thu
        FROM deleted WHERE ma_xac_nhan_phu_thu IS NOT NULL
        EXCEPT
        SELECT ma_phat_sinh,ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,ma_xac_nhan_phu_thu FROM inserted
    ) THROW 56504,N'Giữ phát sinh phụ thu đã ghi; điều chỉnh qua chứng từ riêng.',1;
END;
GO

-- TV4 | Ghi phụ thu lần đầu lên hóa đơn phòng nháp của một chặng cùng đơn.
-- Nếu thử lại trên một chặng khác của cùng đơn, trả chứng từ cũ.
CREATE OR ALTER PROCEDURE dbo.usp_VD25_GhiPhuThuNgayLe @MaXacNhan int,@MaChangHoaDon int,@MaNv int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @@TRANCOUNT<>0 THROW 56505,N'Gọi ngoài giao dịch.',1;
    DECLARE @Don int,@DemLe int,@Chang int,@DichVu int,@PhatSinh int,@LucChot datetime2(0),@LucVao datetime2(0);
    BEGIN TRY
        BEGIN TRAN;
        SELECT @Don=g.ma_don,@DemLe=g.so_dem_le_da_bao
        FROM dbo.XAC_NHAN_DON x WITH (UPDLOCK,HOLDLOCK)
        JOIN dbo.LUOT_GIU_PHONG g ON g.ma_giu=x.ma_giu
        WHERE x.ma_xac_nhan=@MaXacNhan AND x.lan_xac_nhan=1;
        SELECT @Chang=h.ma_chang,@LucChot=h.luc_chot,@LucVao=h.gio_vao_thuc_te
        FROM dbo.CHANG_LUU_TRU h WITH (UPDLOCK,HOLDLOCK)
        WHERE h.ma_chang=@MaChangHoaDon AND h.ma_don=@Don AND h.luc_lap_hd IS NOT NULL;
        IF @Chang IS NULL THROW 56506,N'Cần hóa đơn phòng của đúng đơn và xác nhận lần đầu.',1;
        SELECT @PhatSinh=ma_phat_sinh FROM dbo.PHAT_SINH_CHANG WHERE ma_xac_nhan_phu_thu=@MaXacNhan;
        IF @DemLe>0 AND @PhatSinh IS NULL
        BEGIN
            IF @LucChot IS NOT NULL THROW 56507,N'Hóa đơn phòng đã chốt.',1;
            SELECT @DichVu=ma_dich_vu FROM dbo.DICH_VU
            WHERE ma_nghiep_vu='PHU_THU_NGAY_LE' AND gia_hien_hanh=200000 AND co_tinh_phi=1;
            IF @DichVu IS NULL THROW 56508,N'Thiếu cấu hình dịch vụ phụ thu lễ.',1;
            INSERT dbo.PHAT_SINH_CHANG(ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,thuoc_goi,tinh_phi,
                        thoi_diem_su_dung,ma_nv_ghi_nhan,trang_thai,luc_xac_nhan,ma_xac_nhan_phu_thu)
            VALUES(@Chang,@DichVu,@DemLe,200000,0,1,@LucVao,@MaNv,'DA_XAC_NHAN',@LucVao,@MaXacNhan);
            SET @PhatSinh=SCOPE_IDENTITY();
            INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_chang,dien_giai,so_luong,don_gia,ma_phat_sinh)
            VALUES(@MaChangHoaDon,N'Phụ thu ngày lễ',@DemLe,200000,@PhatSinh);
        END;
        COMMIT;
        SELECT @PhatSinh AS ma_phat_sinh,@DemLe*200000 AS tien_phu_thu;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO

-- TV4 | Quyết toán các cọc đủ điều kiện của tổng đúng một lần.
-- EXEC dbo.usp_VD25_QuyetToanCoc @MaTong, @MaQuyetToan, @MaNv, @NguoiNhanHoan, @ChungTuHoan.
-- Khi hoàn tiền, người gọi nhập người nhận đã thống nhất và mã chứng từ đã đối chiếu.
CREATE OR ALTER PROCEDURE dbo.usp_VD25_QuyetToanCoc
    @MaTong int,@MaQuyetToan varchar(100),@MaNv int,
    @NguoiNhanHoan nvarchar(150)=NULL,@ChungTuHoan varchar(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 56700,N'Gọi ngoài giao dịch.',1;
    SET @MaQuyetToan=NULLIF(TRIM(@MaQuyetToan),'');
    SET @NguoiNhanHoan=NULLIF(TRIM(@NguoiNhanHoan),N'');
    SET @ChungTuHoan=NULLIF(TRIM(@ChungTuHoan),'');
    IF @MaQuyetToan IS NULL THROW 56701,N'Cần mã quyết toán.',1;
    DECLARE @Cu varchar(100),@NguoiCu nvarchar(150),@ChungTuCu varchar(100),@Lap datetime2(0),@Dong datetime2(0),
            @Luot int,@Rieng int,@Mode varchar(5),@CanTruoc decimal(38,0),@Pool decimal(38,0),@CocLeSom decimal(38,0),@ConSauLeSom decimal(38,0),@CocCoTheHoan decimal(38,0),
            @Hoan decimal(19,0)=0,@Phi decimal(19,0)=0;
    DECLARE @Coc TABLE(ma_coc int PRIMARY KEY,ma_don int NOT NULL,so_tien decimal(19,0) NOT NULL);
    BEGIN TRY
        BEGIN TRAN;
        SELECT @Cu=t.ma_qt_coc,@NguoiCu=t.nguoi_nhan_hoan_coc,@ChungTuCu=t.ma_chung_tu_hoan_coc,
               @Lap=t.luc_lap,@Dong=t.luc_thanh_toan,@Rieng=t.ma_don_rieng,
               @Luot=COALESCE(t.ma_luot_chung,d.ma_luot),@Mode=l.che_do_thanh_toan
        FROM dbo.HOA_DON_TONG t WITH(UPDLOCK,HOLDLOCK)
        LEFT JOIN dbo.DON_DAT_PHONG d ON d.ma_don=t.ma_don_rieng
        JOIN dbo.LUOT_LUU_TRU l WITH(UPDLOCK,HOLDLOCK) ON l.ma_luot=COALESCE(t.ma_luot_chung,d.ma_luot)
        WHERE t.ma_hoa_don_tong=@MaTong;
        IF @Cu IS NOT NULL
        BEGIN
            IF @Cu<>@MaQuyetToan OR ISNULL(@NguoiCu,N'')<>ISNULL(@NguoiNhanHoan,N'')
               OR ISNULL(@ChungTuCu,'')<>ISNULL(@ChungTuHoan,'')
                THROW 56702,N'Tổng đã quyết toán cọc theo chứng từ khác.',1;
            COMMIT;
            SELECT ma_hoa_don_tong,da_can,tien_hoan_coc,phi_tra_som_le FROM dbo.ufn_TV4_TongHopHoaDon(@MaTong);
            RETURN;
        END;
        IF @Lap IS NULL OR @Dong IS NOT NULL OR @Mode IS NULL OR @Mode<>CASE WHEN @Rieng IS NULL THEN 'CHUNG' ELSE 'RIENG' END
            THROW 56703,N'Cần tổng nháp đúng chế độ đã chọn.',1;
        IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaNv AND trang_thai='HOAT_DONG'
                      AND ma_vai_tro IN ('THU_NGAN','QUAN_LY'))
            THROW 56704,N'Cần thu ngân hoặc quản lý đang hoạt động.',1;
        IF EXISTS(SELECT 1 FROM dbo.v_ChangThuocTong WITH(UPDLOCK,HOLDLOCK)
                  WHERE ma_hoa_don_tong=@MaTong AND luc_chot IS NULL)
            THROW 56705,N'Cần chốt các hóa đơn thành viên.',1;
        IF EXISTS(
            SELECT 1 FROM dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK)
            WHERE d.ma_luot=@Luot AND (@Rieng IS NULL OR d.ma_don=@Rieng)
              AND d.trang_thai NOT IN ('DA_TRA','DA_HUY','NO_SHOW')
        ) THROW 56705,N'Còn đơn chưa trả hoặc chưa đóng.',1;
        IF EXISTS (
            SELECT 1
            FROM dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK)
            JOIN dbo.v_ChangThuocTong c WITH(UPDLOCK,HOLDLOCK) ON c.ma_don=d.ma_don
            WHERE d.ma_luot=@Luot AND (@Rieng IS NULL OR d.ma_don=@Rieng) AND d.trang_thai='DA_TRA'
              AND (c.gio_ra_thuc_te IS NULL OR ISNULL(c.ma_hoa_don_tong,-1)<>@MaTong OR c.luc_chot IS NULL)
        ) THROW 56705,N'Còn chặng của đơn đã trả chưa bàn giao/chốt hoặc chưa gắn tổng.',1;

        INSERT @Coc(ma_coc,ma_don,so_tien)
        SELECT k.ma_coc,k.ma_don,k.so_tien_nhan
        FROM dbo.KHOAN_COC k WITH(UPDLOCK,HOLDLOCK)
        JOIN dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK) ON d.ma_don=k.ma_don
        WHERE k.da_dung_vao_tong=0 AND k.ma_qt_dong_don IS NULL AND d.trang_thai='DA_TRA'
          AND EXISTS(SELECT 1 FROM dbo.v_ChangThuocTong h WHERE h.ma_hoa_don_tong=@MaTong AND h.ma_don=k.ma_don);
        SELECT @Pool=SUM(CONVERT(decimal(38,0),so_tien)) FROM @Coc;
        IF @Pool IS NULL THROW 56706,N'Không có cọc chưa quyết toán thuộc tổng này.',1;
        IF EXISTS(SELECT 1 FROM @Coc k JOIN dbo.DON_DAT_PHONG d ON d.ma_don=k.ma_don WHERE d.loai_ky_ap_dung IS NULL)
            THROW 56707,N'Cọc thiếu chính sách đã chốt của đơn.',1;
        -- Cấn nhóm cọc lễ của đơn trả sớm trước. Chỉ cộng nhóm này từ chính sách đã chốt của đơn.
        SELECT @CocLeSom=COALESCE(SUM(CONVERT(decimal(38,0),k.so_tien)),0)
        FROM @Coc k
        JOIN dbo.DON_DAT_PHONG d ON d.ma_don=k.ma_don
        WHERE d.loai_ky_ap_dung='LE' AND CONVERT(date,d.thoi_diem_dong)<d.ngay_di;

        SELECT @CanTruoc=so_con_phai_thu
        FROM dbo.ufn_TV4_TongHopHoaDon(@MaTong);
        IF @CanTruoc<0 SET @CanTruoc=0;

        -- Phần nhóm lễ trả sớm chưa cấn trở thành phí. Phần còn phải thu mới đi qua nhóm có quyền hoàn.
        SET @Phi=CASE WHEN @CocLeSom>@CanTruoc THEN @CocLeSom-@CanTruoc ELSE 0 END;
        SET @ConSauLeSom=CASE WHEN @CanTruoc>@CocLeSom THEN @CanTruoc-@CocLeSom ELSE 0 END;
        SET @CocCoTheHoan=@Pool-@CocLeSom;
        SET @Hoan=CASE WHEN @CocCoTheHoan>@ConSauLeSom THEN @CocCoTheHoan-@ConSauLeSom ELSE 0 END;
        IF (@Hoan>0 AND (@NguoiNhanHoan IS NULL OR @ChungTuHoan IS NULL))
           OR (@Hoan=0 AND (@NguoiNhanHoan IS NOT NULL OR @ChungTuHoan IS NOT NULL))
            THROW 56709,N'Chứng từ và người nhận chỉ đi cùng khoản hoàn thực tế.',1;
        UPDATE k SET da_dung_vao_tong=1
        FROM dbo.KHOAN_COC k JOIN @Coc c ON c.ma_coc=k.ma_coc;
        UPDATE dbo.HOA_DON_TONG
        SET ma_qt_coc=@MaQuyetToan,luc_qt_coc=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),
            ma_nv_qt_coc=@MaNv,tien_hoan_coc=@Hoan,phi_tra_som_le=@Phi,
            nguoi_nhan_hoan_coc=@NguoiNhanHoan,ma_chung_tu_hoan_coc=@ChungTuHoan
        WHERE ma_hoa_don_tong=@MaTong;

        COMMIT;
        SELECT ma_hoa_don_tong,da_can,tien_hoan_coc,phi_tra_som_le FROM dbo.ufn_TV4_TongHopHoaDon(@MaTong);
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO

-- TV4 | Hủy/no-show: quyết toán trực tiếp trên cọc gốc một lần.
-- Ca lỗi khách sạn và mã đóng ngoài chính sách thường cần luồng duyệt riêng.
CREATE OR ALTER PROCEDURE dbo.usp_VD25_DongCocDonHuy
    @MaCoc int,@MaQuyetToan varchar(100),@MaNv int,@ChungTuHoan varchar(100)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 56710,N'Gọi ngoài giao dịch.',1;
    SET @MaQuyetToan=NULLIF(TRIM(@MaQuyetToan),'');
    SET @ChungTuHoan=NULLIF(TRIM(@ChungTuHoan),'');
    IF @MaQuyetToan IS NULL THROW 56711,N'Cần mã quyết toán cọc.',1;
    DECLARE @Tien decimal(19,0),@Hoan decimal(19,0),@Ky varchar(12),@TrangThai varchar(24),
            @Cu varchar(100),@CtCu varchar(100),@Tong int,@Dong datetime2(0),@Nhan datetime2(0),@LyDo varchar(50);
    BEGIN TRY
        BEGIN TRAN;
        SELECT @Tien=k.so_tien_nhan,@Cu=k.ma_qt_dong_don,@Tong=CASE WHEN k.da_dung_vao_tong=1 THEN 1 END,@CtCu=k.ma_chung_tu_hoan_dong_don,
               @Ky=d.loai_ky_ap_dung,@TrangThai=d.trang_thai,@Dong=d.thoi_diem_dong,@LyDo=d.ly_do_dong,@Nhan=x.gio_check_in_thong_bao
        FROM dbo.KHOAN_COC k WITH(UPDLOCK,HOLDLOCK)
        JOIN dbo.DON_DAT_PHONG d ON d.ma_don=k.ma_don
        OUTER APPLY(SELECT TOP(1) gio_check_in_thong_bao
            FROM dbo.v_XacNhanTheoDon x
            WHERE x.ma_don=d.ma_don AND x.luc_xac_nhan<=d.thoi_diem_dong
            ORDER BY lan_xac_nhan DESC,ma_xac_nhan DESC) x
        WHERE k.ma_coc=@MaCoc;
        IF @Cu IS NOT NULL
        BEGIN
            IF @Cu<>@MaQuyetToan OR ISNULL(@CtCu,'')<>ISNULL(@ChungTuHoan,'')
                THROW 56712,N'Cọc đã có chứng từ quyết toán.',1;
            COMMIT;
            SELECT ma_coc,tien_hoan_dong_don FROM dbo.KHOAN_COC WHERE ma_coc=@MaCoc;
            RETURN;
        END;
        IF @Tien IS NULL OR @Tong IS NOT NULL OR @Dong IS NULL OR @TrangThai NOT IN ('DA_HUY','NO_SHOW')
            THROW 56713,N'Cần cọc chưa xử lý của đơn hủy/no-show.',1;
        IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaNv AND trang_thai='HOAT_DONG'
                      AND ma_vai_tro IN ('THU_NGAN','QUAN_LY')) THROW 56704,N'Cần thu ngân hoặc quản lý.',1;
        IF @TrangThai='DA_HUY' AND (ISNULL(@LyDo,'')<>'KHACH_HUY' OR @Ky IS NULL OR (@Ky='THUONG' AND @Nhan IS NULL))
            THROW 56714,N'Cần căn cứ khách hủy và chính sách chốt; hồ sơ ngoại lệ xử lý riêng.',1;
        SET @Hoan=CASE WHEN @TrangThai='NO_SHOW' OR @Ky='LE' THEN 0
                      WHEN @Dong<=DATEADD(hour,-48,@Nhan) THEN @Tien
                      WHEN @Dong<=DATEADD(hour,-24,@Nhan) THEN ROUND(@Tien*0.5,0) ELSE 0 END;
        IF (@Hoan>0 AND @ChungTuHoan IS NULL) OR (@Hoan=0 AND @ChungTuHoan IS NOT NULL)
            THROW 56715,N'Chứng từ hoàn phải khớp kết quả hoàn cọc.',1;
        UPDATE dbo.KHOAN_COC SET ma_qt_dong_don=@MaQuyetToan,
            luc_qt_dong_don=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),
            ma_nv_qt_dong_don=@MaNv,tien_hoan_dong_don=@Hoan,ma_chung_tu_hoan_dong_don=@ChungTuHoan
        WHERE ma_coc=@MaCoc;
        COMMIT;
        SELECT ma_coc,tien_hoan_dong_don FROM dbo.KHOAN_COC WHERE ma_coc=@MaCoc;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO

-- TV4 | Một cọc đã dùng giữ nguyên chứng từ và nguồn.


-- TV5 | Kiểm toán thay đổi mã vai trò cố định.
CREATE OR ALTER TRIGGER dbo.tr_VD25_AuditVaiTro ON dbo.NHAN_VIEN AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT dbo.NHAT_KY_KIEM_TOAN(thoi_diem,tai_khoan_thuc_hien,hanh_dong,doi_tuong,khoa_ban_ghi,truoc_thay_doi,sau_thay_doi)
    SELECT SYSDATETIME(),ORIGINAL_LOGIN(),'DOI_VAI_TRO',N'dbo.NHAN_VIEN',i.ma_nhan_vien,d.ma_vai_tro,i.ma_vai_tro
    FROM inserted i JOIN deleted d ON d.ma_nhan_vien=i.ma_nhan_vien
    WHERE i.ma_vai_tro<>d.ma_vai_tro;
END;
GO


-- Dùng chung | Lượt chọn CHUNG/RIENG trước khi lập tổng, giữ chế độ đã chọn.


-- TV4 | Gắn hóa đơn phòng vào đúng tổng. Chỉ lưu thời điểm, đích được suy từ đơn/lượt.
-- EXEC dbo.usp_VD25_GanChangVaoTong @MaChang,@MaTong; thử lại cùng đích không tạo sự kiện mới.
CREATE OR ALTER PROCEDURE dbo.usp_VD25_GanChangVaoTong @MaChang int,@MaTong int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @Don int,@DaGan datetime2(0),@Dich int,@NgayLap datetime2(0),
            @Moc datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @TuMo bit=CASE WHEN @@TRANCOUNT=0 THEN 1 ELSE 0 END;
    BEGIN TRY
        IF @TuMo=1 BEGIN TRAN;
        SELECT @Don=ma_don,@DaGan=luc_gan_tong,@NgayLap=luc_lap_hd
        FROM dbo.CHANG_LUU_TRU WITH(UPDLOCK,HOLDLOCK)
        WHERE ma_chang=@MaChang;
        SELECT @Dich=ma_hoa_don_tong
        FROM dbo.v_TongTheoDon WITH(UPDLOCK,HOLDLOCK)
        WHERE ma_don=@Don;
        IF @NgayLap IS NULL OR @Dich IS NULL OR @MaTong IS NULL OR @Dich<>@MaTong
            THROW 56604,N'Cần hóa đơn đã lập và đúng tổng theo đơn/lượt.',1;
        IF @DaGan IS NULL UPDATE dbo.CHANG_LUU_TRU SET luc_gan_tong=@Moc WHERE ma_chang=@MaChang;
        IF @TuMo=1 COMMIT;
    END TRY
    BEGIN CATCH
        IF @TuMo=1 AND XACT_STATE()<>0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO


-- TV1 | INDEX IX_VD1_Coc | Q02/Q04, truy theo đơn và cộng cọc. BR18,23.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id=OBJECT_ID('dbo.KHOAN_COC') AND name='IX_VD1_Coc'
)
    CREATE INDEX IX_VD1_Coc
        ON dbo.KHOAN_COC(ma_don,ma_coc)
        INCLUDE (so_tien_nhan);

-- TV2 | INDEX IX_VD2_Han | Q07, seek khoảng giờ giữ còn mở. BR02.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id=OBJECT_ID('dbo.LUOT_GIU_PHONG') AND name='IX_VD2_Han'
)
    CREATE INDEX IX_VD2_Han
        ON dbo.LUOT_GIU_PHONG(luc_giu)
        INCLUDE (ma_phong,ma_giu)
        WHERE ly_do_ket_thuc IS NULL;

-- TV3 | INDEX IX_VD3_SuCo | Q10, tra phòng và sắp theo thời điểm. BR11.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id=OBJECT_ID('dbo.SU_CO_PHONG') AND name='IX_VD3_SuCo'
)
    CREATE INDEX IX_VD3_SuCo
        ON dbo.SU_CO_PHONG(ma_phong,thoi_diem_ghi_nhan);

-- TV4 | INDEX IX_VD4_ThuTong | Q13, cộng tiền theo tổng, khác khóa giao dịch. BR16,17.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id=OBJECT_ID('dbo.KHOAN_THU') AND name='IX_VD4_ThuTong'
)
    CREATE INDEX IX_VD4_ThuTong
        ON dbo.KHOAN_THU(ma_hoa_don_tong)
        INCLUDE (so_tien_thu)
        WHERE ma_hoa_don_tong IS NOT NULL;

-- TV5 | INDEX IX_VD5_NhatKy | Q19, đọc audit mới nhất. BR19,36.
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id=OBJECT_ID('dbo.NHAT_KY_KIEM_TOAN') AND name='IX_VD5_NhatKy'
)
    CREATE INDEX IX_VD5_NhatKy
        ON dbo.NHAT_KY_KIEM_TOAN(thoi_diem DESC,ma_nhat_ky DESC)
        INCLUDE (hanh_dong,doi_tuong,khoa_ban_ghi,ma_nhan_vien);

IF NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'HotelBooking.VanDap.003')
    EXEC sys.sp_addextendedproperty @name=N'HotelBooking.VanDap.003',@value=N'25-v3';
GO

PRINT CONCAT(N'Mốc đọc Q (giờ Việt Nam): ',CONVERT(varchar(19),dbo.fn_VD_MocDoc(),120));
GO

-- TV1 | Q01 | Tra phòng theo kỳ và giá tham khảo. BR01–03,40.
-- Người dùng: Khách hàng qua cổng tra cứu hoặc lễ tân được cấp quyền. Tham số ở DECLARE nếu có. Nguồn: PHONG, HANG_PHONG, LICH_NGAY_LE. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @Moc datetime2(0)=dbo.fn_VD_MocDoc(),@Den date,@Di date;
SET @Den=CONVERT(date,@Moc);
SET @Di=DATEADD(day,2,@Den);
EXEC dbo.usp_TV1_TraGiaLuuTru 1,@Den,@Di,@Moc;
GO

-- TV1 | Q02 | Lịch sử đơn, cọc và giờ xác nhận gần nhất. BR18,21.
-- Người dùng: Khách hàng qua cổng tra cứu hoặc lễ tân được cấp quyền. Tham số ở DECLARE nếu có. Nguồn: DON_DAT_PHONG, XAC_NHAN_DON, KHOAN_COC. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @MaKhach int=NULL;
SELECT h.*,x.gio_check_in_thong_bao,x.lan_xac_nhan
FROM dbo.vw_TV1_LichSuDatPhong h
OUTER APPLY (
    SELECT TOP(1) gio_check_in_thong_bao,lan_xac_nhan
    FROM dbo.v_XacNhanTheoDon x
    WHERE x.ma_don=h.ma_don
    ORDER BY lan_xac_nhan DESC,ma_xac_nhan DESC) x
WHERE @MaKhach IS NULL OR h.ma_khach=@MaKhach;
GO

-- TV1 | Q03 | Yêu cầu đổi còn chờ và đích đã chọn. BR18,29,37.
-- Người dùng: Khách hàng qua cổng tra cứu hoặc lễ tân được cấp quyền. Tham số ở DECLARE nếu có. Nguồn: DOI_PHONG, PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @MaDon int=NULL;
SELECT d.ma_doi_phong,d.ma_don,d.loai_yeu_cau,p.so_phong,d.phan_hoi,d.luc_phan_hoi,d.ket_qua
FROM dbo.DOI_PHONG d
LEFT JOIN dbo.PHONG p ON p.ma_phong=d.ma_phong_dich
WHERE d.ket_qua IS NULL AND (@MaDon IS NULL OR d.ma_don=@MaDon);
GO

-- TV1 | Q04 | Ước tính hoàn cọc do khách hủy theo mốc. BR24,25.
-- Người dùng: Khách hàng qua cổng tra cứu hoặc lễ tân được cấp quyền. Tham số ở DECLARE nếu có. Nguồn: XAC_NHAN_DON, DON_DAT_PHONG, KHOAN_COC. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @Moc datetime2(0)=dbo.fn_VD_MocDoc();
SELECT c.ma_coc,c.ma_don,x.gio_check_in_thong_bao,
 dbo.fn_TV1_TinhTienHoanThem(c.so_tien_nhan,COALESCE(c.da_hoan,0),c.so_tien_nhan-c.con_chua_xu_ly,
 CASE WHEN d.loai_ky_ap_dung='LE' THEN 0 WHEN @Moc<=DATEADD(hour,-48,x.gio_check_in_thong_bao) THEN 100 WHEN @Moc<=DATEADD(hour,-24,x.gio_check_in_thong_bao) THEN 50 ELSE 0 END) AS hoan_du_kien
FROM dbo.v_TV4_DoiSoatCoc c
JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don
CROSS APPLY(
    SELECT TOP(1) gio_check_in_thong_bao
    FROM dbo.v_XacNhanTheoDon x
    WHERE x.ma_don=c.ma_don AND x.luc_xac_nhan<=@Moc
    ORDER BY lan_xac_nhan DESC,ma_xac_nhan DESC) x
WHERE d.trang_thai='DA_XAC_NHAN';
GO

-- TV2 | Q05 | Khách dự kiến đến hôm nay và phòng đã xếp, dùng tại quầy lễ tân. BR03,05,35.
-- Mốc đọc là fn_VD_MocDoc. Bôi cả khối đến trước GO để chạy.
DECLARE @Ngay date=CONVERT(date,dbo.fn_VD_MocDoc());
SELECT d.ma_don,k.ho_ten,d.ngay_den,d.ngay_di,d.trang_thai,p.so_phong
FROM dbo.DON_DAT_PHONG d
JOIN dbo.LUOT_LUU_TRU l ON l.ma_luot=d.ma_luot
JOIN dbo.KHACH_HANG k ON k.ma_khach=l.ma_khach
LEFT JOIN dbo.PHONG p ON p.ma_phong=d.ma_phong_du_kien
WHERE d.ngay_den=@Ngay AND d.trang_thai IN('DA_XAC_NHAN','CHO_XEP','CHO_KHACH_XAC_NHAN','CHO_LE_TAN_XAC_NHAN')
ORDER BY d.trang_thai,d.ma_don;
GO

-- TV2 | Q05B | Đơn khách gửi hôm nay, ưu tiên đơn chờ xếp. BR03,19,36.
-- Bôi từ DECLARE đến trước GO. Đặt @Ngay='20250421' để chọn ngày; NULL dùng mốc đọc mặc định.
-- Bấm chạy lại để thấy đơn vừa commit. Giờ gửi là lúc SQL Server nhận và lưu đơn theo giờ Việt Nam.
DECLARE @Ngay date=NULL;
SET @Ngay=COALESCE(@Ngay,CONVERT(date,dbo.fn_VD_MocDoc()));

WITH DonGui AS (
    SELECT TRY_CONVERT(int,a.khoa_ban_ghi) AS ma_don,
           MIN(a.thoi_diem) AS luc_gui
    FROM dbo.NHAT_KY_KIEM_TOAN a
    WHERE a.doi_tuong=N'dbo.DON_DAT_PHONG'
      AND a.hanh_dong='TAO_DON'
      AND a.thoi_diem<DATEADD(day,1,@Ngay)
    GROUP BY TRY_CONVERT(int,a.khoa_ban_ghi)
)
SELECT d.ma_don,k.ho_ten,g.luc_gui,d.ngay_den,d.ngay_di,d.trang_thai
FROM DonGui g
JOIN dbo.DON_DAT_PHONG d ON d.ma_don=g.ma_don
JOIN dbo.LUOT_LUU_TRU l ON l.ma_luot=d.ma_luot
JOIN dbo.KHACH_HANG k ON k.ma_khach=l.ma_khach
WHERE g.luc_gui>=@Ngay
ORDER BY CASE WHEN d.trang_thai='CHO_XEP' THEN 0
              WHEN d.trang_thai IN ('CHO_LE_TAN_XAC_NHAN','CHO_KHACH_XAC_NHAN') THEN 1
              ELSE 2 END,
         g.luc_gui DESC,d.ma_don DESC;
GO


-- TV2 | Q05C | Hàng chờ lễ tân qua mọi ngày, kèm bước chờ khách để đối chiếu. BR01-04,28.
-- Bôi từ DECLARE đến trước GO. @MaDon=NULL xem mọi đơn; @Moc lấy mốc đọc của bộ vấn đáp.
DECLARE @MaDon int=NULL,@Moc datetime2(0)=dbo.fn_VD_MocDoc();
SELECT d.ma_don,k.ho_ten,a.luc_gui,d.ngay_den,d.ngay_di,d.trang_thai,
       CASE d.trang_thai WHEN 'CHO_XEP' THEN N'Lễ tân xếp phòng'
            WHEN 'CHO_LE_TAN_XAC_NHAN' THEN N'Lễ tân xác nhận'
            ELSE N'Đang chờ khách phản hồi' END AS viec_tiep_theo,
       p.so_phong AS phong_du_kien_hoac_da_bao,
       DATEADD(minute,30,g.luc_giu) AS han_giu,
       CASE WHEN g.ma_giu IS NULL THEN NULL
            WHEN g.ly_do_ket_thuc IS NOT NULL OR g.gio_dong_som<=@Moc THEN N'Đã đóng'
            WHEN DATEADD(minute,30,g.luc_giu)<=@Moc THEN N'Hết hạn'
            ELSE N'Còn hiệu lực' END AS tinh_trang_giu,
       g.muc_coc_da_bao,c.tien_coc_da_nhan
FROM dbo.DON_DAT_PHONG d
JOIN dbo.LUOT_LUU_TRU l ON l.ma_luot=d.ma_luot
JOIN dbo.KHACH_HANG k ON k.ma_khach=l.ma_khach
OUTER APPLY (
    SELECT MIN(n.thoi_diem) AS luc_gui
    FROM dbo.NHAT_KY_KIEM_TOAN n
    WHERE n.doi_tuong=N'dbo.DON_DAT_PHONG' AND n.hanh_dong='TAO_DON'
      AND n.khoa_ban_ghi=CONVERT(nvarchar(11),d.ma_don) AND n.thoi_diem<=@Moc
) a
OUTER APPLY (
    SELECT TOP(1) g.ma_giu,g.ma_phong,g.luc_giu,g.gio_dong_som,g.ly_do_ket_thuc,g.muc_coc_da_bao
    FROM dbo.LUOT_GIU_PHONG g
    WHERE g.ma_don=d.ma_don AND g.luc_giu<=@Moc
    ORDER BY g.luc_giu DESC,g.ma_giu DESC
) g
LEFT JOIN dbo.PHONG p ON p.ma_phong=COALESCE(d.ma_phong_du_kien,g.ma_phong)
OUTER APPLY (
    SELECT SUM(c.so_tien_nhan) AS tien_coc_da_nhan
    FROM dbo.KHOAN_COC c WHERE c.ma_don=d.ma_don AND c.luc_nhan<=@Moc
) c
WHERE d.trang_thai IN('CHO_XEP','CHO_LE_TAN_XAC_NHAN','CHO_KHACH_XAC_NHAN')
  AND (@MaDon IS NULL OR d.ma_don=@MaDon)
ORDER BY CASE d.trang_thai WHEN 'CHO_LE_TAN_XAC_NHAN' THEN 0 WHEN 'CHO_XEP' THEN 1 ELSE 2 END,
         a.luc_gui DESC,d.ma_don DESC;
GO


-- TV2 | Q06 | Phòng trống đúng hạng suốt kỳ tại mốc xem. BR01–04,07,11,20,37.
-- Người dùng: Lễ tân. Tham số ở DECLARE nếu có. Nguồn: PHONG, LUOT_GIU_PHONG, DON_DAT_PHONG, CHANG_LUU_TRU, VAN_HANH_PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @Moc datetime2(0)=dbo.fn_VD_MocDoc(),@Den date,@Di date;
SET @Den=CONVERT(date,@Moc);
SET @Di=DATEADD(day,1,@Den);
SELECT *
FROM dbo.ufn_TV2_PhongTrongTheoKy(1,@Den,@Di,@Moc,NULL);
GO

-- TV2 | Q07 | Lượt giữ sẽ hết hạn trong 10 phút. BR02.
-- Người dùng: Lễ tân. Tham số ở DECLARE nếu có. Nguồn: LUOT_GIU_PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @Moc datetime2(0)=dbo.fn_VD_MocDoc();
SELECT ma_giu,ma_phong,DATEADD(minute,30,luc_giu) AS luc_het_han
FROM dbo.LUOT_GIU_PHONG
WHERE ly_do_ket_thuc IS NULL AND luc_giu>DATEADD(minute,-30,@Moc) AND luc_giu<=DATEADD(minute,-20,@Moc);
GO

-- TV2 | Q08 | Đơn chờ khách xác nhận nhưng đã hết giữ. BR02,28.
-- Người dùng: Lễ tân. Tham số ở DECLARE nếu có. Nguồn: DON_DAT_PHONG, LUOT_GIU_PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @Moc datetime2(0)=dbo.fn_VD_MocDoc();
SELECT d.ma_don,d.ngay_den
FROM dbo.DON_DAT_PHONG d
WHERE d.trang_thai='CHO_KHACH_XAC_NHAN'
AND NOT EXISTS(
    SELECT 1
    FROM dbo.LUOT_GIU_PHONG g
    WHERE g.ma_don=d.ma_don AND g.ly_do_ket_thuc IS NULL AND g.luc_giu<=@Moc AND g.luc_giu>DATEADD(minute,-30,@Moc));
GO

-- TV3 | Q09 | Việc dọn còn mở theo phòng. BR10.
-- Người dùng: Nhân viên vận hành. Tham số ở DECLARE nếu có. Nguồn: VAN_HANH_PHONG, PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
SELECT *
FROM dbo.v_TV3_PhieuDon
WHERE trang_thai IN ('CHO_DON','DANG_DON')
ORDER BY luc_lap;
GO

-- TV3 | Q10 | Sự cố phòng và quyết định. BR11,36.
-- Người dùng: Nhân viên vận hành. Tham số ở DECLARE nếu có. Nguồn: SU_CO_PHONG, NHAN_VIEN. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @MaPhong int=1;
SELECT s.*,n.ho_ten AS nguoi_quyet_dinh
FROM dbo.fn_TV3_SuCoPhong(@MaPhong) s
LEFT JOIN dbo.NHAN_VIEN n ON n.ma_nhan_vien=s.ma_nv_quyet_dinh
ORDER BY s.thoi_diem_ghi_nhan DESC;
GO

-- TV3 | Q11 | Phòng chưa từng ghi sự cố. BR11.
-- Người dùng: Nhân viên vận hành. Tham số ở DECLARE nếu có. Nguồn: PHONG, SU_CO_PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
SELECT p.ma_phong,p.so_phong
FROM dbo.PHONG p
WHERE NOT EXISTS(
    SELECT 1
    FROM dbo.SU_CO_PHONG s
    WHERE s.ma_phong=p.ma_phong);
GO

-- TV3 | Q12 | Nhân viên còn nhiều việc dọn chưa xong. BR10,19.
-- Người dùng: Nhân viên vận hành. Tham số ở DECLARE nếu có. Nguồn: NHAN_VIEN, VAN_HANH_PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
SELECT n.ma_nhan_vien,n.ho_ten,COUNT(*) AS viec_mo
FROM dbo.NHAN_VIEN n
JOIN dbo.v_TV3_PhieuDon d ON d.ma_nv_phu_trach=n.ma_nhan_vien
WHERE d.trang_thai<>'DA_DON'
GROUP BY n.ma_nhan_vien,n.ho_ten
HAVING COUNT(*)>=2;
GO

-- TV4 | Q13 | Số dư hóa đơn tổng CHUNG hoặc RIENG. BR16,17,23,32.
-- Người dùng: Thu ngân. Tham số ở DECLARE nếu có. Nguồn: HOA_DON_TONG, HOA_DON_PHONG, KHOAN_THU. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
DECLARE @MaTong int=NULL;
SELECT *
FROM dbo.ufn_TV4_TongHopHoaDon(@MaTong);
GO

-- TV4 | Q14 | Hóa đơn phòng cao hơn mức trung bình của cùng lượt. BR14,15,17.
-- Người dùng: Thu ngân. Tham số ở DECLARE nếu có. Nguồn: HOA_DON_PHONG, CHANG_LUU_TRU, DON_DAT_PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
SELECT h.*
FROM dbo.v_TV4_BangKeHoaDonPhong h
WHERE h.chi_phi_phong>(
    SELECT AVG(x.chi_phi_phong)
    FROM dbo.v_TV4_BangKeHoaDonPhong x
    WHERE x.ma_luot=h.ma_luot);
GO

-- TV4 | Q15 | Thực thu ròng lũy kế sau hoàn trả trước. BR16,17.
-- Người dùng: Thu ngân. Tham số ở DECLARE nếu có. Nguồn: KHOAN_THU. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
WITH Ngay AS (
    SELECT CONVERT(date,luc_thu) ngay,SUM(CASE WHEN ma_thu_goc IS NOT NULL THEN -so_tien_thu ELSE so_tien_thu END) r
    FROM dbo.KHOAN_THU
    GROUP BY CONVERT(date,luc_thu))
SELECT ngay,r,SUM(r) OVER(
    ORDER BY ngay ROWS UNBOUNDED PRECEDING) AS luy_ke
FROM Ngay;
GO

-- TV4 | Q16 | Cọc còn chờ xử lý của đơn đã đóng. BR23–26,29,31.
-- Người dùng: Thu ngân. Tham số ở DECLARE nếu có. Nguồn: KHOAN_COC, DON_DAT_PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
SELECT *
FROM dbo.v_TV4_DoiSoatCoc
WHERE trang_thai_don IN ('DA_HUY','NO_SHOW','DA_TRA') AND con_chua_xu_ly>0;
GO

-- TV5 | Q17 | Số phòng đang sử dụng trên phòng kinh doanh theo hạng. BR35,41.
-- Người dùng: Quản lý. Tham số ở DECLARE nếu có. Nguồn: HANG_PHONG, PHONG, CHANG_LUU_TRU, VAN_HANH_PHONG. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
SELECT h.ma_hang,h.ten_hang,COUNT(DISTINCT p.ma_phong) AS so_kinh_doanh,COUNT(DISTINCT o.ma_phong) AS dang_o
FROM dbo.HANG_PHONG h
LEFT JOIN dbo.PHONG p ON p.ma_hang=h.ma_hang AND p.trang_thai_kinh_doanh='DANG_KINH_DOANH'
LEFT JOIN dbo.v_TV2_PhongDangO o ON o.ma_phong=p.ma_phong
GROUP BY h.ma_hang,h.ten_hang;
GO

-- TV5 | Q18 | Chuỗi ngày lễ liên tiếp để kiểm lịch giá. BR22,38,40.
-- Người dùng: Quản lý. Tham số ở DECLARE nếu có. Nguồn: LICH_NGAY_LE. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
WITH Chuoi AS (
 SELECT l.ngay_le AS tu_ngay,l.ngay_le AS den_ngay
 FROM dbo.LICH_NGAY_LE l
 WHERE NOT EXISTS(
     SELECT 1
     FROM dbo.LICH_NGAY_LE q
     WHERE q.ngay_le=DATEADD(day,-1,l.ngay_le))
 UNION ALL
 SELECT c.tu_ngay,l.ngay_le
 FROM Chuoi c
 JOIN dbo.LICH_NGAY_LE l ON l.ngay_le=DATEADD(day,1,c.den_ngay)
)
SELECT tu_ngay,MAX(den_ngay) AS den_ngay
FROM Chuoi
GROUP BY tu_ngay OPTION(MAXRECURSION 0);
GO

-- TV5 | Q19 | Nhật ký người thực hiện kèm vai trò hiện tại. BR19,36.
-- Người dùng: Quản lý. Tham số ở DECLARE nếu có. Nguồn: NHAT_KY_KIEM_TOAN, NHAN_VIEN. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
SELECT TOP(30) a.ma_nhat_ky,a.thoi_diem,a.hanh_dong,a.doi_tuong,a.khoa_ban_ghi,n.ho_ten,n.ma_vai_tro
FROM dbo.NHAT_KY_KIEM_TOAN a
LEFT JOIN dbo.NHAN_VIEN n ON n.ma_nhan_vien=a.ma_nhan_vien

ORDER BY a.thoi_diem DESC,a.ma_nhat_ky DESC;
GO

-- TV5 | Q20 | Dịch vụ có trong tất cả gói đang bán. BR13,14,37,40.
-- Người dùng: Quản lý. Tham số ở DECLARE nếu có. Nguồn: DICH_VU, GOI_LUU_TRU, CHI_TIET_GOI. F5 hoặc bôi từ lệnh đầu tới trước GO. Có thể rỗng trước khi nạp dữ liệu.
SELECT d.ma_dich_vu,d.ten_dich_vu
FROM dbo.DICH_VU d
WHERE EXISTS(
    SELECT 1
    FROM dbo.GOI_LUU_TRU
    WHERE trang_thai_mo_ban='MO_BAN')
AND NOT EXISTS(
    SELECT 1
    FROM dbo.GOI_LUU_TRU g
    WHERE g.trang_thai_mo_ban='MO_BAN' AND NOT EXISTS(
        SELECT 1
        FROM dbo.CHI_TIET_GOI ct
        WHERE ct.ma_goi=g.ma_goi AND ct.ma_dich_vu=d.ma_dich_vu));
GO

-- Bật lại thực thi trước khi thông báo lỗi, để tab SSMS dùng tiếp được.
SET NOEXEC OFF;
GO
IF DB_ID()<=4 OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2
 OR (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo'))<>25
 OR NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'HotelBooking.VanDap.Schema' AND CONVERT(nvarchar(40),value)=N'25-v3')
    THROW 56001,N'Chọn DB người dùng cài đúng 001 của bản 25, chạy ngoài giao dịch.',1;
GO
