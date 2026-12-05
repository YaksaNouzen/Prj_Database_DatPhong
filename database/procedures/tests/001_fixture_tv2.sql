-- Dữ liệu giả. Chỉ chạy trong CSDL thử mới đã cài hai file DDL và các đối tượng TV2.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV2_Proc_')) <> N'HotelBooking_TV2_Proc_'
    THROW 53900, N'Sai tên CSDL thử TV2.', 1;
IF EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG) OR EXISTS (SELECT 1 FROM dbo.PHONG)
    THROW 53900, N'Fixture yêu cầu CSDL thử rỗng.', 1;

DECLARE @Moc datetime2(7) = CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time' AS datetime2(7));
DECLARE @HomNay date = CONVERT(date, @Moc);
DECLARE @HomQua date = DATEADD(day, -1, @HomNay);
DECLARE @TamGio datetime2(0) = DATEADD(hour, 8, CONVERT(datetime2(0), @HomNay));
DECLARE @Toi datetime2(0) = DATEADD(hour, 21, CONVERT(datetime2(0), @HomNay));
DECLARE @GioHen datetime2(0) = DATEADD(hour, 1, DATEADD(day, 1, CONVERT(datetime2(0), @HomNay)));

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.NHAN_VIEN (ho_ten, trang_thai) VALUES (N'Lễ tân giả', 'HOAT_DONG');
    INSERT dbo.KHACH_HANG (ho_ten, so_dien_thoai, trang_thai) VALUES (N'Khách giả', '0000000001', 'HOAT_DONG');
    INSERT dbo.LUOT_LUU_TRU (ma_khach) VALUES (1);
    INSERT dbo.HANG_PHONG (ten_hang, trang_thai) VALUES (N'Hạng thử', 'MO_BAN');
    INSERT dbo.HANG_PHONG (ten_hang, trang_thai) VALUES (N'Hạng khác', 'MO_BAN');
    SET IDENTITY_INSERT dbo.PHONG ON;
    INSERT dbo.PHONG (ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh)
    SELECT n, CONCAT('TV2-', n), CASE WHEN n = 16 THEN 2 ELSE 1 END, 'DANG_KINH_DOANH'
    FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15),(16)) AS r(n);
    SET IDENTITY_INSERT dbo.PHONG OFF;
    INSERT dbo.GOI_LUU_TRU (ma_hang, ten_goi, phien_ban, so_dem_co_dinh, gia_goi, trang_thai_mo_ban)
    VALUES (1, N'Gói thử hai đêm', 1, 2, 1000000, 'MO_BAN');
    INSERT dbo.BANG_GIA_PHONG (ma_hang, loai_dem, tu_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
    VALUES (1,'THUONG',DATEADD(day,-10,@HomNay),600000,1,@HomQua),
           (1,'LE',DATEADD(day,-10,@HomNay),800000,1,@HomQua);
    INSERT dbo.LICH_NGAY_LE (ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)
    VALUES (DATEADD(day,20,@HomNay),N'Lễ giả',N'Fixture',1,@HomQua),
           (DATEADD(day,25,@HomNay),N'Lễ giả',N'Fixture',1,@HomQua);

    SET IDENTITY_INSERT dbo.DON_DAT_PHONG ON;
    INSERT dbo.DON_DAT_PHONG
        (ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien, thoi_diem_dong,
         ly_do_dong, hinh_thuc_tinh_gia, loai_ky_ap_dung, mien_coc_ap_dung)
    SELECT id, 1, 1, DATEADD(day, dem_dau, @HomNay), DATEADD(day, dem_cuoi, @HomNay),
           tt, phong, CASE WHEN tt='DA_TRA' THEN @TamGio END, CASE WHEN tt='DA_TRA' THEN 'TRA_PHONG' END,
           CASE WHEN tt IN ('DA_TRA','DANG_O') THEN CASE WHEN id=204 THEN 'THEO_GOI' ELSE 'THEO_DEM' END END,
           CASE WHEN tt IN ('DA_TRA','DANG_O') THEN 'THUONG' END,
           CASE WHEN tt IN ('DA_TRA','DANG_O') THEN 1 END
    FROM (VALUES
      (1,0,2,'CHO_XEP',NULL), (2,0,2,'CHO_XEP',NULL), (3,0,2,'CHO_XEP',NULL), (4,0,2,'CHO_XEP',NULL),
      (5,5,8,'CHO_XEP',NULL), (6,20,23,'CHO_XEP',NULL), (7,8,10,'CHO_XEP',NULL), (8,7,9,'CHO_XEP',NULL),
      (9,12,14,'CHO_XEP',NULL), (10,14,16,'CHO_XEP',NULL), (11,16,18,'CHO_XEP',NULL),
      (12,30,32,'CHO_XEP',NULL), (13,30,32,'CHO_XEP',NULL), (14,34,36,'CHO_XEP',NULL),
      (15,38,40,'CHO_XEP',NULL), (16,0,2,'CHO_XEP',NULL), (17,0,2,'CHO_XEP',NULL), (18,0,2,'CHO_XEP',NULL),
      (19,1,4,'CHO_XEP',NULL), (20,25,27,'CHO_XEP',NULL), (21,42,44,'CHO_XEP',NULL),
      (22,50,52,'CHO_XEP',NULL), (23,0,2,'CHO_XEP',NULL), (24,0,2,'CHO_XEP',NULL),
      (201,-2,0,'DA_TRA',1), (202,-2,2,'DANG_O',4), (203,-2,0,'DA_TRA',2),
      (204,-2,2,'DANG_O',14), (205,-2,0,'DA_TRA',10), (206,-2,0,'DA_TRA',6)
    ) AS src(id,dem_dau,dem_cuoi,tt,phong);
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;

    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU ON;
    INSERT dbo.CHANG_LUU_TRU
        (ma_chang,ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,trang_thai,gio_vao_thuc_te,
         gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
    SELECT id,id,phong,DATEADD(day,-2,@HomNay),DATEADD(day,khoang,@HomNay),
           CASE WHEN id<>204 THEN 600000 END,
           CASE WHEN khoa=1 THEN 'DA_KET_THUC' ELSE 'DANG_SU_DUNG' END,
           @HomQua,CASE WHEN khoa=1 THEN @TamGio END,'TRUC_TIEP',1,CASE WHEN khoa=1 THEN 1 END
    FROM (VALUES (201,1,0,1),(202,4,2,0),(203,2,0,1),(204,14,2,0),(205,10,0,1),(206,6,0,1)) AS r(id,phong,khoang,khoa);
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU OFF;

    SET IDENTITY_INSERT dbo.VAN_HANH_PHONG ON;
    INSERT dbo.VAN_HANH_PHONG
        (ma_phieu_vh,ma_phong,ma_phong_dich,ma_chang,ma_chang_dich,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao,ngay_doi_lich)
    VALUES (1,1,NULL,201,NULL,1,@TamGio,1,@TamGio,NULL),
           (2,2,NULL,203,NULL,1,@TamGio,1,@TamGio,NULL),
           (3,14,15,204,204,1,@TamGio,1,@TamGio,@HomNay),
           (4,10,NULL,205,NULL,1,@TamGio,1,@TamGio,NULL),
           (5,6,NULL,206,NULL,1,@TamGio,1,@TamGio,NULL);
    INSERT dbo.VAN_HANH_PHONG
        (ma_phieu_vh,ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,ma_nv_hoan_tat,luc_hoan_tat)
    VALUES (6,1,1,@TamGio,'DA_DON',1,@TamGio),
           (7,2,1,@TamGio,'CHO_DON',NULL,NULL),
           (8,4,1,@TamGio,'DA_DON',1,@TamGio),
           (9,5,1,@TamGio,'DA_DON',1,@TamGio);
    SET IDENTITY_INSERT dbo.VAN_HANH_PHONG OFF;

    -- Ca chạy sau 20:00 có một giờ hẹn đã ghi, để vẫn kiểm được check-in trực tiếp.
    INSERT dbo.LICH_SU_LIEN_HE (ma_don,ma_le_tan,thoi_diem_lien_he,kenh_lien_he,ket_qua,gio_hen_den)
    SELECT id,1,DATEADD(hour,18,CONVERT(datetime2(0),@HomNay)),'DIEN_THOAI','HEN_DEN',@GioHen
    FROM (VALUES (1),(2),(3),(4),(16),(17),(18),(23),(24)) AS t(id);

    COMMIT TRANSACTION;
    SELECT DB_NAME() AS db_thu, @HomNay AS ngay_thu, @Moc AS moc_nap,
           (SELECT COUNT(*) FROM sys.triggers WHERE parent_class=1) AS so_trigger_ban_dau;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
