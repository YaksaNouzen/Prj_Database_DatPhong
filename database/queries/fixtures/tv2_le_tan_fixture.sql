-- TV2 · Dữ liệu giả cho 20 truy vấn lễ tân
-- Chạy sau hai file DDL trong database/schema/theo-tv, trên DB thử mới và rỗng.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;

IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV2_')) <> N'HotelBooking_TV2_'
    THROW 51200, N'Chỉ nạp fixture vào CSDL thử HotelBooking_TV2_.', 1;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
    OR EXISTS
    (
        SELECT 1
        FROM sys.tables AS t
        JOIN sys.dm_db_partition_stats AS p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
        WHERE t.schema_id = SCHEMA_ID(N'dbo') AND p.row_count > 0
    )
    THROW 51201, N'Fixture cần CSDL thử mới, có đủ 39 bảng và chưa có dữ liệu.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    SET IDENTITY_INSERT dbo.HANG_PHONG ON;
    INSERT dbo.HANG_PHONG (ma_hang, ten_hang, trang_thai)
    VALUES (1, N'Chuẩn', 'MO_BAN'), (2, N'Gia hạn', 'MO_BAN'), (3, N'Ca nhận', 'MO_BAN');
    SET IDENTITY_INSERT dbo.HANG_PHONG OFF;

    SET IDENTITY_INSERT dbo.PHONG ON;
    INSERT dbo.PHONG (ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh)
    VALUES (1,N'A101',1,'DANG_KINH_DOANH'), (2,N'A102',1,'DANG_KINH_DOANH'),
           (3,N'A103',1,'DANG_KINH_DOANH'), (4,N'A104',1,'DANG_KINH_DOANH'),
           (5,N'A105',1,'NGUNG_KINH_DOANH'), (6,N'A106',1,'DANG_KINH_DOANH'),
           (7,N'A107',1,'DANG_KINH_DOANH'), (8,N'A108',1,'DANG_KINH_DOANH'),
           (9,N'B201',2,'DANG_KINH_DOANH'), (10,N'B202',2,'DANG_KINH_DOANH'),
           (11,N'C301',3,'DANG_KINH_DOANH'), (12,N'C302',3,'DANG_KINH_DOANH'),
           (13,N'C303',3,'DANG_KINH_DOANH'), (14,N'C304',3,'DANG_KINH_DOANH');
    SET IDENTITY_INSERT dbo.PHONG OFF;

    SET IDENTITY_INSERT dbo.NHAN_VIEN ON;
    INSERT dbo.NHAN_VIEN (ma_nhan_vien, ho_ten, trang_thai)
    VALUES (1, N'Lễ tân Mẫu', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.NHAN_VIEN OFF;

    SET IDENTITY_INSERT dbo.KHACH_HANG ON;
    INSERT dbo.KHACH_HANG (ma_khach, ho_ten, so_dien_thoai, trang_thai)
    VALUES (1, N'Khách Minh Mẫu', '0000000001', 'HOAT_DONG'),
           (2, N'Khách An Mẫu', '0000000002', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.KHACH_HANG OFF;

    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU ON;
    INSERT dbo.LUOT_LUU_TRU (ma_luot, ma_khach)
    SELECT n, CASE WHEN n = 1 THEN 1 ELSE 2 END
    FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(15),(16),(17),(18)) AS t(n);
    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU OFF;

    SET IDENTITY_INSERT dbo.GOI_LUU_TRU ON;
    INSERT dbo.GOI_LUU_TRU (ma_goi, ma_hang, ten_goi, phien_ban, so_dem_co_dinh, gia_goi, trang_thai_mo_ban)
    VALUES (1, 1, N'Gói thử tám đêm', 1, 8, 4000000, 'MO_BAN');
    SET IDENTITY_INSERT dbo.GOI_LUU_TRU OFF;

    -- Đơn 8 thiếu lịch sử xác nhận để thử nhánh giữ dòng của Q06–Q08.
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG ON;
    INSERT dbo.DON_DAT_PHONG
        (ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien,
         thoi_diem_dong, ly_do_dong, ma_nv_dong, hinh_thuc_tinh_gia, loai_ky_ap_dung, mien_coc_ap_dung)
    SELECT t.don, CASE WHEN t.don=14 THEN 7 ELSE t.don END, t.hang, t.den, t.di, t.tt, t.phong,
           t.dong, t.ly_do, CASE WHEN t.dong IS NOT NULL THEN 1 END, t.kieu,
           CASE WHEN t.kieu IS NOT NULL THEN 'THUONG' END,
           CASE WHEN t.kieu IS NOT NULL THEN 0 END
    FROM (VALUES
        (1, 1,'2026-12-04','2026-12-07','CHO_XEP',NULL,NULL,NULL,NULL),
        (2, 1,'2026-12-10','2026-12-12','CHO_KHACH_XAC_NHAN',2,NULL,NULL,NULL),
        (3, 1,'2026-12-05','2026-12-06','CHO_KHACH_XAC_NHAN',NULL,NULL,NULL,NULL),
        (4, 1,'2026-12-10','2026-12-12','CHO_LE_TAN_XAC_NHAN',3,NULL,NULL,NULL),
        (5, 3,'2026-12-04','2026-12-07','DA_XAC_NHAN',11,NULL,NULL,'THEO_DEM'),
        (6, 3,'2026-12-04','2026-12-06','DA_XAC_NHAN',12,NULL,NULL,'THEO_DEM'),
        (7, 3,'2026-12-04','2026-12-06','DANG_O',13,NULL,NULL,'THEO_DEM'),
        (8, 3,'2026-12-04','2026-12-06','DA_XAC_NHAN',14,NULL,NULL,'THEO_DEM'),
        (9, 1,'2026-12-03','2026-12-11','DANG_O',7,NULL,NULL,'THEO_GOI'),
        (10,1,'2026-12-12','2026-12-14','DA_XAC_NHAN',1,NULL,NULL,'THEO_DEM'),
        (11,1,'2026-12-09','2026-12-11','DA_XAC_NHAN',6,NULL,NULL,'THEO_DEM'),
        (12,1,'2026-12-03','2026-12-04','NO_SHOW',1,'2026-12-03T20:00:00','NO_SHOW','THEO_DEM'),
        (13,1,'2026-12-04','2026-12-05','NO_SHOW',1,'2026-12-04T20:00:00','NO_SHOW','THEO_DEM'),
        (14,1,'2026-12-01','2026-12-03','DA_TRA',1,'2026-12-03T10:00:00','TRA_PHONG','THEO_DEM'),
        (15,3,'2026-12-02','2026-12-03','DA_TRA',11,'2026-12-03T11:00:00','TRA_PHONG','THEO_DEM'),
        (16,2,'2026-12-05','2026-12-06','DA_XAC_NHAN',9,NULL,NULL,'THEO_DEM'),
        (17,1,'2026-12-12','2026-12-14','CHO_KHACH_XAC_NHAN',3,NULL,NULL,NULL),
        (18,2,'2026-12-04','2026-12-05','DANG_O',9,NULL,NULL,'THEO_DEM')
    ) AS t(don,hang,den,di,tt,phong,dong,ly_do,kieu);
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;

    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG ON;
    INSERT dbo.LUOT_GIU_PHONG
        (ma_giu,ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,ma_goi,
         don_gia_dem_da_bao,gia_goi_da_bao,muc_coc_da_bao,luc_khach_dong_y,luc_ket_thuc,ly_do_ket_thuc)
    SELECT t.id,t.don,t.phong,t.den,t.di,1,t.giu,t.goi,t.gia_dem,t.gia_goi,t.coc,t.dong_y,t.ket_thuc,
           CASE WHEN t.ket_thuc IS NOT NULL THEN 'XAC_NHAN_DAT' END
    FROM (VALUES
        (1,2,2,'2026-12-10','2026-12-12','2026-12-04T19:30:00',NULL,600000,NULL,360000,NULL,NULL),
        (2,4,3,'2026-12-10','2026-12-12','2026-12-04T19:40:00',NULL,600000,NULL,360000,'2026-12-04T19:52:00',NULL),
        (3,17,3,'2026-12-12','2026-12-14','2026-12-04T19:41:00',NULL,600000,NULL,360000,NULL,NULL),
        (4,5,12,'2026-12-04','2026-12-07','2026-12-04T10:00:00',NULL,600000,NULL,540000,'2026-12-04T10:05:00','2026-12-04T10:10:00'),
        (5,6,12,'2026-12-04','2026-12-06','2026-12-03T12:00:00',NULL,600000,NULL,360000,'2026-12-03T12:05:00','2026-12-03T12:10:00'),
        (6,7,13,'2026-12-04','2026-12-06','2026-12-03T13:00:00',NULL,600000,NULL,360000,'2026-12-03T13:05:00','2026-12-03T13:10:00'),
        (7,9,7,'2026-12-03','2026-12-11','2026-12-02T12:00:00',1,NULL,4000000,1200000,'2026-12-02T12:05:00','2026-12-02T12:10:00'),
        (8,14,1,'2026-12-01','2026-12-07','2026-11-30T12:00:00',NULL,600000,NULL,1080000,'2026-11-30T12:05:00','2026-11-30T12:10:00')
    ) AS t(id,don,phong,den,di,giu,goi,gia_dem,gia_goi,coc,dong_y,ket_thuc);
    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG OFF;

    INSERT dbo.KHOAN_COC (ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan)
    VALUES (4, 'TV2-TEST-COC-04', 200000, 'CHUYEN_KHOAN', '2026-12-04T19:55:00', 1);

    SET IDENTITY_INSERT dbo.SU_CO_PHONG ON;
    INSERT dbo.SU_CO_PHONG (ma_su_co, ma_phong, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, mo_ta, trang_thai)
    VALUES (1, 4, 1, '2026-12-04T09:00:00', N'Điều hòa fixture cần kiểm tra', 'MO');
    SET IDENTITY_INSERT dbo.SU_CO_PHONG OFF;

    SET IDENTITY_INSERT dbo.PHUONG_AN_DOI_PHONG ON;
    INSERT dbo.PHUONG_AN_DOI_PHONG
        (ma_phuong_an,ma_don,ma_su_co,ma_phong_de_xuat,tu_ngay_de_xuat,den_ngay_de_xuat,don_gia_dem_de_xuat,
         ma_nv_de_xuat,luc_de_xuat,ket_qua_phan_hoi,luc_phan_hoi,ket_qua_ap_dung,luc_xu_ly,ma_nv_xu_ly,ly_do_khong_ap_dung)
    SELECT t.id,t.don,t.su_co,t.phong,t.den,t.di,600000,1,t.de_xuat,t.phan_hoi,t.luc_ph,
           t.ap_dung,t.xu_ly,CASE WHEN t.xu_ly IS NOT NULL THEN 1 END,t.ly_do
    FROM (VALUES
        (1,5,NULL,11,'2026-12-04','2026-12-07','2026-12-04T11:00:00','DONG_Y','2026-12-04T11:30:00','DA_AP_DUNG','2026-12-04T12:00:00',NULL),
        (2,4,NULL,2,'2026-12-10','2026-12-12','2026-12-04T18:00:00',NULL,NULL,NULL,NULL,NULL),
        (3,4,1,6,'2026-12-10','2026-12-12','2026-12-04T18:20:00','DONG_Y','2026-12-04T18:40:00',NULL,NULL,NULL),
        (4,6,NULL,14,'2026-12-04','2026-12-06','2026-12-03T14:00:00','TU_CHOI','2026-12-03T14:20:00','KHONG_AP_DUNG','2026-12-03T14:30:00',N'Khách từ chối'),
        (5,3,NULL,2,'2026-12-05','2026-12-06','2026-12-04T18:10:00',NULL,NULL,NULL,NULL,NULL),
        (6,3,NULL,3,'2026-12-05','2026-12-06','2026-12-04T18:30:00','DONG_Y','2026-12-04T18:45:00',NULL,NULL,NULL)
    ) AS t(id,don,su_co,phong,den,di,de_xuat,phan_hoi,luc_ph,ap_dung,xu_ly,ly_do);
    SET IDENTITY_INSERT dbo.PHUONG_AN_DOI_PHONG OFF;

    SET IDENTITY_INSERT dbo.XAC_NHAN_DON ON;
    INSERT dbo.XAC_NHAN_DON
        (ma_xac_nhan,ma_don,lan_xac_nhan,ma_giu,ma_phuong_an,luc_xac_nhan,ma_nv_xac_nhan,
         gio_check_in_thong_bao,ma_goi,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
    VALUES
        (1,5,1,4,NULL,'2026-12-04T10:10:00',1,'2026-12-04T14:00:00',NULL,600000,1800000,540000),
        (2,5,2,NULL,1,'2026-12-04T12:00:00',1,'2026-12-04T15:00:00',NULL,600000,1800000,540000),
        (3,6,1,5,NULL,'2026-12-03T12:10:00',1,'2026-12-04T14:00:00',NULL,600000,1200000,360000),
        (4,7,1,6,NULL,'2026-12-03T13:10:00',1,'2026-12-04T14:00:00',NULL,600000,1200000,360000),
        (5,9,1,7,NULL,'2026-12-02T12:10:00',1,'2026-12-03T14:00:00',1,NULL,4000000,1200000),
        (6,14,1,8,NULL,'2026-11-30T12:10:00',1,'2026-12-01T14:00:00',NULL,600000,3600000,1080000);
    SET IDENTITY_INSERT dbo.XAC_NHAN_DON OFF;

    SET IDENTITY_INSERT dbo.LICH_SU_LIEN_HE ON;
    INSERT dbo.LICH_SU_LIEN_HE
        (ma_lien_he,ma_don,ma_le_tan,thoi_diem_lien_he,kenh_lien_he,ket_qua,ma_phuong_an,gio_hen_den)
    VALUES
        (1,5,1,'2026-12-04T15:45:00','DIEN_THOAI','HEN_DEN',NULL,'2026-12-05T01:00:00'),
        (2,6,1,'2026-12-04T19:00:00','DIEN_THOAI','KHONG_LIEN_LAC_DUOC',NULL,NULL),
        (3,NULL,1,'2026-12-04T19:00:00','TIN_NHAN','KHONG_LIEN_LAC_DUOC',4,NULL),
        (4,NULL,1,'2026-12-04T18:05:00','TIN_NHAN','BAO_GIA',2,NULL),
        (5,7,1,'2026-12-04T15:00:00','DIEN_THOAI','HEN_DEN',NULL,'2026-12-04T16:30:00'),
        -- Sau mốc 6 giờ, báo giá được tính là bằng chứng liên lạc dù chưa có phản hồi.
        (6,6,1,'2026-12-04T20:01:00','TIN_NHAN','BAO_GIA',NULL,NULL);
    SET IDENTITY_INSERT dbo.LICH_SU_LIEN_HE OFF;

    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU ON;
    INSERT dbo.CHANG_LUU_TRU
        (ma_chang,ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,trang_thai,gio_vao_thuc_te,
         gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
    VALUES
        (1,14,1,'2026-12-01','2026-12-02',600000,'DA_KET_THUC','2026-12-01T14:00:00','2026-12-02T14:00:00','TRUC_TIEP',1,1),
        (2,14,2,'2026-12-02','2026-12-03',600000,'DA_KET_THUC','2026-12-02T14:00:00','2026-12-03T10:00:00','CHUYEN_PHONG',1,1),
        (3,15,11,'2026-12-02','2026-12-03',600000,'DA_KET_THUC','2026-12-02T14:00:00','2026-12-03T11:00:00','TRUC_TIEP',1,1),
        (4,7,13,'2026-12-04','2026-12-06',600000,'DANG_SU_DUNG','2026-12-04T15:30:00',NULL,'TU_XA',1,NULL),
        (5,9,7,'2026-12-03','2026-12-11',NULL,'DANG_SU_DUNG','2026-12-03T14:30:00',NULL,'TRUC_TIEP',1,NULL),
        (6,18,9,'2026-12-04','2026-12-05',600000,'DANG_SU_DUNG','2026-12-04T14:20:00',NULL,'TRUC_TIEP',1,NULL);
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU OFF;

    SET IDENTITY_INSERT dbo.VAN_HANH_PHONG ON;
    INSERT dbo.VAN_HANH_PHONG
        (ma_phieu_vh,ma_phong,ma_phong_dich,ma_chang,ma_chang_dich,ma_nv_lap,luc_lap,
         lan_ban_giao,luc_ban_giao,ngay_doi_lich)
    VALUES (1,7,8,5,5,1,'2026-12-04T16:00:00',1,'2026-12-04T16:00:00','2026-12-04'),
           (2,11,NULL,3,NULL,1,'2026-12-03T11:00:00',1,'2026-12-03T11:00:00',NULL);

    INSERT dbo.VAN_HANH_PHONG (ma_phieu_vh,ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai)
    VALUES (3,2,1,'2026-12-03T11:05:00','CHO_DON');

    INSERT dbo.VAN_HANH_PHONG
        (ma_phieu_vh,ma_phong,ma_su_co,ma_nv_lap,luc_lap,loai_chan,tu_ngay,den_ngay,trang_thai,ghi_chu)
    VALUES (4,NULL,1,1,'2026-12-04T09:30:00','KHAN_CAP','2026-12-10','2026-12-12','CHAN_LICH',N'Ca thử chặn qua sự cố.'),
           (5,12,NULL,1,'2026-12-04T09:30:00','THONG_THUONG','2026-12-04','2026-12-05','CHAN_LICH',N'Ca thử chưa sẵn sàng.'),
           (6,10,NULL,1,'2026-12-04T09:30:00','THONG_THUONG','2026-12-06','2026-12-07','CHAN_LICH',N'Ca thử phòng trống luân phiên.');
    SET IDENTITY_INSERT dbo.VAN_HANH_PHONG OFF;

    COMMIT TRANSACTION;
    PRINT N'Đã nạp fixture TV2 gồm 18 đơn giả.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
