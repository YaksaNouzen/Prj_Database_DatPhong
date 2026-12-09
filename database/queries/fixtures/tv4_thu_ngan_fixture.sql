-- TV4 · Dữ liệu giả cho truy vấn, thủ tục, trigger và view thu ngân
-- Chạy sau hai file DDL trong database/schema/theo-tv, trên CSDL thử mới, rỗng, tên bắt đầu bằng HotelBooking_TV4_.
-- Các ca bám đặc tả: AC19 (lượt 1), AC20 (lượt 2), AC06 (lượt 3), AC14 và AC10 (lượt 4, đã quyết toán sẵn).
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;

IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV4_')) <> N'HotelBooking_TV4_'
    THROW 54900, N'Chỉ nạp fixture vào CSDL thử có tên bắt đầu bằng HotelBooking_TV4_.', 1;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
    OR EXISTS
    (
        SELECT 1
        FROM sys.tables AS t
        JOIN sys.dm_db_partition_stats AS p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
        WHERE t.schema_id = SCHEMA_ID(N'dbo') AND p.row_count > 0
    )
    THROW 54901, N'Fixture cần CSDL thử mới, có đủ 39 bảng và chưa có dữ liệu.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    SET IDENTITY_INSERT dbo.HANG_PHONG ON;
    INSERT dbo.HANG_PHONG (ma_hang, ten_hang, trang_thai) VALUES (1, N'Chuẩn', 'MO_BAN');
    SET IDENTITY_INSERT dbo.HANG_PHONG OFF;

    SET IDENTITY_INSERT dbo.PHONG ON;
    INSERT dbo.PHONG (ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh)
    VALUES (1, N'A101', 1, 'DANG_KINH_DOANH'), (2, N'A102', 1, 'DANG_KINH_DOANH'),
           (3, N'A103', 1, 'DANG_KINH_DOANH'), (4, N'A104', 1, 'DANG_KINH_DOANH'),
           (5, N'A105', 1, 'DANG_KINH_DOANH'), (6, N'A106', 1, 'DANG_KINH_DOANH');
    SET IDENTITY_INSERT dbo.PHONG OFF;

    SET IDENTITY_INSERT dbo.NHAN_VIEN ON;
    INSERT dbo.NHAN_VIEN (ma_nhan_vien, ho_ten, trang_thai)
    VALUES (1, N'Lễ tân Mẫu', 'HOAT_DONG'),
           (2, N'Thu ngân Mẫu', 'HOAT_DONG'),
           (3, N'Quản lý Mẫu', 'HOAT_DONG'),
           (4, N'Thu ngân Nghỉ Việc', 'VO_HIEU');
    SET IDENTITY_INSERT dbo.NHAN_VIEN OFF;

    SET IDENTITY_INSERT dbo.KHACH_HANG ON;
    INSERT dbo.KHACH_HANG (ma_khach, ho_ten, so_dien_thoai, email, so_giay_to, trang_thai)
    VALUES (1, N'Nguyễn Hà Mẫu', '0900000401', N'ha.mau@example.invalid', N'GT-MAU-401', 'HOAT_DONG'),
           (2, N'Trần Minh Mẫu', '0900000402', NULL, NULL, 'HOAT_DONG'),
           (3, N'Lê An Mẫu', '0900000403', NULL, N'GT-MAU-403', 'HOAT_DONG'),
           (4, N'Phạm Bình Mẫu', '0900000404', N'binh.mau@example.invalid', NULL, 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.KHACH_HANG OFF;

    SET IDENTITY_INSERT dbo.DICH_VU ON;
    INSERT dbo.DICH_VU (ma_dich_vu, ten_dich_vu, don_vi_tinh, co_tinh_phi, gia_hien_hanh, trang_thai)
    VALUES (1, N'Nước suối', N'chai', 1, 20000, 'DANG_BAN'),
           (2, N'Đưa đón sân bay', N'lượt', 1, 150000, 'DANG_BAN');
    SET IDENTITY_INSERT dbo.DICH_VU OFF;

    -- Lượt 1: AC19. Lượt 2: AC20. Lượt 3: AC06. Lượt 4: lịch sử đã quyết toán. Lượt 5: còn nợ và ca phí phát sinh.
    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU ON;
    INSERT dbo.LUOT_LUU_TRU (ma_luot, ma_khach) VALUES (1, 1), (2, 2), (3, 3), (4, 4), (5, 1);
    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU OFF;

    DECLARE @Don TABLE
    (
        ma_don int PRIMARY KEY, ma_luot int, ma_phong int, ngay_den date, ngay_di date,
        trang_thai varchar(24), don_gia decimal(19,0), muc_coc decimal(19,0),
        thoi_diem_dong datetime2(0) NULL, ly_do_dong varchar(50) NULL
    );
    INSERT @Don VALUES
    ( 1, 1, 1, '2026-12-01', '2026-12-03', 'DANG_O', 600000, 300000, NULL, NULL),
    ( 2, 1, 2, '2026-12-01', '2026-12-04', 'DANG_O', 300000, 200000, NULL, NULL),
    ( 3, 2, 3, '2026-12-05', '2026-12-07', 'DANG_O', 600000,      0, NULL, NULL),
    ( 4, 2, 4, '2026-12-05', '2026-12-08', 'DANG_O', 300000,      0, NULL, NULL),
    ( 5, 3, 5, '2026-12-02', '2026-12-04', 'DANG_O', 600000,      0, NULL, NULL),
    ( 6, 3, 6, '2026-12-02', '2026-12-05', 'DANG_O', 300000,      0, NULL, NULL),
    ( 7, 4, 1, '2026-11-20', '2026-11-23', 'DA_TRA', 500000, 450000, '2026-11-23T11:20:00', 'TRA_PHONG'),
    ( 8, 4, 2, '2026-11-20', '2026-11-24', 'DA_TRA', 300000, 800000, '2026-11-22T11:10:00', 'TRA_SOM'),
    ( 9, 4, 3, '2026-11-28', '2026-11-30', 'DA_HUY', 450000, 900000, '2026-11-26T20:00:00', 'KHACH_HUY_DAT_PHONG'),
    (10, 5, 3, '2026-12-01', '2026-12-03', 'DANG_O', 600000, 360000, NULL, NULL),
    (11, 5, 4, '2026-11-25', '2026-11-27', 'DANG_O', 400000,      0, NULL, NULL);

    SET IDENTITY_INSERT dbo.DON_DAT_PHONG ON;
    INSERT dbo.DON_DAT_PHONG
        (ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien,
         thoi_diem_dong, ly_do_dong, ma_nv_dong, hinh_thuc_tinh_gia, loai_ky_ap_dung, mien_coc_ap_dung)
    SELECT ma_don, ma_luot, 1, ngay_den, ngay_di, trang_thai, ma_phong,
           thoi_diem_dong, ly_do_dong, CASE WHEN thoi_diem_dong IS NULL THEN NULL ELSE 1 END,
           'THEO_DEM', 'THUONG', CASE WHEN muc_coc = 0 THEN 1 ELSE 0 END
    FROM @Don;
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;

    -- Mỗi đơn có một lượt giữ đã chuyển thành xác nhận và bản xác nhận lần 1 (mã giữ = mã xác nhận = mã đơn).
    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG ON;
    INSERT dbo.LUOT_GIU_PHONG
        (ma_giu, ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu,
         don_gia_dem_da_bao, muc_coc_da_bao, luc_khach_dong_y, luc_ket_thuc, ly_do_ket_thuc)
    SELECT ma_don, ma_don, ma_phong, ngay_den, ngay_di, 1,
           DATEADD(hour, 9, CONVERT(datetime2(0), DATEADD(day, -7, ngay_den))),
           don_gia, muc_coc,
           DATEADD(minute, 5, DATEADD(hour, 9, CONVERT(datetime2(0), DATEADD(day, -7, ngay_den)))),
           DATEADD(minute, 10, DATEADD(hour, 9, CONVERT(datetime2(0), DATEADD(day, -7, ngay_den)))),
           'XAC_NHAN_DAT'
    FROM @Don;
    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG OFF;

    SET IDENTITY_INSERT dbo.XAC_NHAN_DON ON;
    INSERT dbo.XAC_NHAN_DON
        (ma_xac_nhan, ma_don, lan_xac_nhan, ma_giu, luc_xac_nhan, ma_nv_xac_nhan,
         gio_check_in_thong_bao, don_gia_dem_chot, tong_gia_chot, muc_coc_chot)
    SELECT ma_don, ma_don, 1, ma_don,
           DATEADD(minute, 10, DATEADD(hour, 9, CONVERT(datetime2(0), DATEADD(day, -7, ngay_den)))),
           1, DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)),
           don_gia, DATEDIFF(day, ngay_den, ngay_di) * don_gia, muc_coc
    FROM @Don;
    SET IDENTITY_INSERT dbo.XAC_NHAN_DON OFF;

    -- Chặng: mã chặng = mã đơn. Đơn 8 trả sớm nên chặng chỉ có hai đêm. Đơn 9 bị hủy nên không có chặng.
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU ON;
    INSERT dbo.CHANG_LUU_TRU
        (ma_chang, ma_don, ma_phong, tu_dem, den_dem, don_gia_ap_dung, trang_thai,
         gio_vao_thuc_te, gio_ra_thuc_te, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong)
    SELECT d.ma_don, d.ma_don, d.ma_phong, d.ngay_den,
           CASE WHEN d.ma_don = 8 THEN '2026-11-22' ELSE d.ngay_di END,
           d.don_gia,
           CASE WHEN d.trang_thai = 'DA_TRA' THEN 'DA_KET_THUC' ELSE 'DANG_SU_DUNG' END,
           DATEADD(minute, 870, CONVERT(datetime2(0), d.ngay_den)),
           CASE WHEN d.trang_thai = 'DA_TRA' THEN d.thoi_diem_dong END,
           'TRUC_TIEP', 1,
           CASE WHEN d.trang_thai = 'DA_TRA' THEN 1 END
    FROM @Don AS d
    WHERE d.trang_thai <> 'DA_HUY';
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU OFF;

    -- Phí phát sinh: 1 đã vào hóa đơn 7; 2 tính phí đã xác nhận; 3 miễn phí; 4 tính phí nhưng chưa xác nhận (BR13).
    SET IDENTITY_INSERT dbo.PHAT_SINH_CHANG ON;
    INSERT dbo.PHAT_SINH_CHANG
        (ma_phat_sinh, ma_chang, ma_dich_vu, so_luong, don_gia_ap_dung, thuoc_goi, tinh_phi,
         thoi_diem_su_dung, ma_nv_ghi_nhan, trang_thai, luc_xac_nhan)
    VALUES (1,  7, 1, 2,  20000, 0, 1, '2026-11-21T20:00:00', 1, 'DA_XAC_NHAN', '2026-11-21T20:05:00'),
           (2, 11, 2, 1, 150000, 0, 1, '2026-11-26T08:00:00', 1, 'DA_XAC_NHAN', '2026-11-26T08:05:00'),
           (3, 11, 1, 2,  20000, 0, 0, '2026-11-26T21:00:00', 1, 'DA_XAC_NHAN', '2026-11-26T21:05:00'),
           (4, 11, 1, 3,  20000, 0, 1, '2026-11-26T22:00:00', 1, 'CHO_XAC_NHAN', NULL);
    SET IDENTITY_INSERT dbo.PHAT_SINH_CHANG OFF;

    -- Lịch sử thu ngân của lượt 4 và hóa đơn còn nợ của lượt 5.
    SET IDENTITY_INSERT dbo.HOA_DON_PHONG ON;
    -- Lập nháp, ghi dòng rồi mới chốt, giống luồng thật, để fixture vẫn đúng khi trigger TV4 đã được cài.
    INSERT dbo.HOA_DON_PHONG (ma_hoa_don_phong, ma_chang, luc_lap)
    VALUES ( 7,  7, '2026-11-20T14:30:00'),
           ( 8,  8, '2026-11-20T14:30:00'),
           (10, 10, '2026-12-01T14:30:00');
    SET IDENTITY_INSERT dbo.HOA_DON_PHONG OFF;

    INSERT dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong, dien_giai, so_luong, don_gia, ma_phat_sinh)
    VALUES ( 7, N'Tiền phòng 3 đêm (20/11–23/11)', 3, 500000, NULL),
           ( 7, N'Nước suối', 2, 20000, 1),
           ( 8, N'Tiền phòng 2 đêm (20/11–22/11)', 2, 300000, NULL),
           (10, N'Tiền phòng 2 đêm (01/12–03/12)', 2, 600000, NULL);

    UPDATE dbo.HOA_DON_PHONG
    SET ma_nv_chot = 2,
        luc_chot = CASE ma_hoa_don_phong WHEN 7 THEN '2026-11-23T10:50:00'
                                         WHEN 8 THEN '2026-11-22T10:50:00'
                                         ELSE '2026-12-03T10:50:00' END
    WHERE ma_hoa_don_phong IN (7, 8, 10);

    SET IDENTITY_INSERT dbo.DIEU_CHINH_HOA_DON ON;
    INSERT dbo.DIEU_CHINH_HOA_DON
        (ma_dieu_chinh, ma_hoa_don_phong, so_tien_dieu_chinh, ly_do, ma_nv_ghi_nhan,
         thoi_diem_ghi_nhan, trang_thai, ma_nv_duyet, thoi_diem_duyet)
    VALUES (1, 7, -40000, N'Ghi trùng hai chai nước', 2, '2026-11-23T11:00:00', 'DA_DUYET', 3, '2026-11-23T11:10:00'),
           (2, 7, 100000, N'Đề xuất phụ thu dọn phòng, chưa duyệt', 2, '2026-11-23T11:05:00', 'CHO_DUYET', NULL, NULL);
    SET IDENTITY_INSERT dbo.DIEU_CHINH_HOA_DON OFF;

    SET IDENTITY_INSERT dbo.KHOAN_COC ON;
    INSERT dbo.KHOAN_COC (ma_coc, ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan)
    VALUES (1,  1, 'COC-D1',  300000, 'CHUYEN_KHOAN', '2026-11-24T09:20:00', 2),
           (2,  2, 'COC-D2',  200000, 'CHUYEN_KHOAN', '2026-11-24T09:25:00', 2),
           (3,  7, 'COC-D7',  450000, 'TIEN_MAT',     '2026-11-13T09:20:00', 2),
           (4,  8, 'COC-D8',  800000, 'CHUYEN_KHOAN', '2026-11-13T09:25:00', 2),
           (5,  9, 'COC-D9',  900000, 'CHUYEN_KHOAN', '2026-11-21T09:20:00', 2),
           (6, 10, 'COC-D10', 360000, 'THE',          '2026-11-24T09:30:00', 2);
    SET IDENTITY_INSERT dbo.KHOAN_COC OFF;

    SET IDENTITY_INSERT dbo.KHOAN_THU ON;
    INSERT dbo.KHOAN_THU (ma_khoan_thu, ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu, ten_ben_tra)
    VALUES (1, 2, 'TT-L2-CONGTY', 'TRA_TRUOC', 2100000, 'CHUYEN_KHOAN', '2026-11-28T10:00:00', 2, N'Công ty TNHH Mẫu'),
           (2, 4, 'THU-L4-QT02',  'THU_KHI_THANH_TOAN', 1050000, 'TIEN_MAT', '2026-11-23T11:20:00', 2, NULL);
    SET IDENTITY_INSERT dbo.KHOAN_THU OFF;

    SET IDENTITY_INSERT dbo.HOA_DON_TONG ON;
    INSERT dbo.HOA_DON_TONG (ma_hoa_don_tong, ma_luot, ma_giao_dich_thanh_toan, luc_thanh_toan, ma_nv_lap)
    VALUES (1, 4, 'QT-L4-01', '2026-11-22T11:10:00', 2),
           (2, 4, 'QT-L4-02', '2026-11-23T11:20:00', 2);
    SET IDENTITY_INSERT dbo.HOA_DON_TONG OFF;

    INSERT dbo.CHI_TIET_HOA_DON_TONG (ma_hoa_don_tong, ma_hoa_don_phong) VALUES (1, 8), (2, 7);

    -- AC14: cấn 600.000 và giữ 200.000 của cọc 800.000. Đơn 7: cấn 450.000. AC10: hủy 24–48 giờ, đã hoàn 450.000;
    -- phần giữ lại 450.000 của đơn 9 để bộ kiểm thử ghi qua thủ tục.
    SET IDENTITY_INSERT dbo.XU_LY_COC ON;
    INSERT dbo.XU_LY_COC
        (ma_xu_ly_coc, ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly,
         ma_xac_nhan, ma_hoa_don_tong, ma_hoa_don_phong)
    VALUES (1, 4, 'QT-L4-01:C4:H8',  'CAN_TRU', 600000, N'Cấn cọc kỳ đã ở khi trả sớm', '2026-11-22T11:10:00', 2, 8, 1, 8),
           (2, 4, 'XL-C4-GIU',       'GIU_LAI', 200000, N'Giữ phần cọc dư khi trả sớm (BR31)', '2026-11-22T11:10:00', 2, 8, NULL, NULL),
           (3, 3, 'QT-L4-02:C3:H7',  'CAN_TRU', 450000, N'Cấn cọc khi quyết toán', '2026-11-23T11:20:00', 2, 7, 2, 7),
           (4, 5, 'XL-C5-HOAN',      'HOAN',    450000, N'Khách hủy trước 24–48 giờ, hoàn 50% (BR24)', '2026-11-26T20:05:00', 2, 9, NULL, NULL);
    SET IDENTITY_INSERT dbo.XU_LY_COC OFF;

    INSERT dbo.PHAN_BO_THU (ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong, so_tien_phan_bo)
    VALUES (2, 2, 7, 1050000);

    COMMIT TRANSACTION;

    SELECT N'Đã nạp fixture TV4' AS ket_qua,
           (SELECT COUNT(*) FROM dbo.DON_DAT_PHONG) AS so_don,
           (SELECT COUNT(*) FROM dbo.HOA_DON_PHONG) AS so_hoa_don_phong,
           (SELECT COUNT(*) FROM dbo.KHOAN_COC) AS so_khoan_coc,
           (SELECT COUNT(*) FROM dbo.KHOAN_THU) AS so_khoan_thu;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
