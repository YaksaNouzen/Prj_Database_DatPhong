-- Lượt, đơn, cọc và xác nhận
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Hãy chọn HotelBooking_tv1_testview trong SSMS.', 1;

IF @@TRANCOUNT <> 0
    THROW 51005, N'Phiên này còn giao dịch mở. Dừng trước khi nạp.', 1;
SET IMPLICIT_TRANSACTIONS OFF;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo') AND is_ms_shipped = 0) <> 39
   OR NOT EXISTS (
       SELECT 1 FROM sys.foreign_keys
       WHERE name = N'FK_XAC_NHAN_DON_GIU'
         AND parent_object_id = OBJECT_ID(N'dbo.XAC_NHAN_DON')
         AND is_disabled = 0 AND is_not_trusted = 0
   )
    THROW 51001, N'Cần schema theo thành viên: nạp sẵn hai file schema tại mốc 67e88ea.', 1;

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;

DECLARE @BangIdentity sysname;
BEGIN TRY
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.KHACH_HANG WHERE ma_khach=1 AND so_dien_thoai='0000039001')
        THROW 51003, N'Hãy chạy thành công file 01 trước.', 1;
    IF EXISTS (SELECT 1 FROM dbo.LUOT_LUU_TRU)
       OR EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.KHOAN_COC)
       OR EXISTS (SELECT 1 FROM dbo.SU_CO_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.YEU_CAU_THAY_DOI)
       OR EXISTS (SELECT 1 FROM dbo.PHUONG_AN_DOI_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.LICH_SU_LIEN_HE)
       OR EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON)
        THROW 51004, N'Nhóm này đã có dữ liệu. Dừng để tránh nạp chồng.', 1;

    -- TV2 · LUOT_LUU_TRU
    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU ON;
    SET @BangIdentity = N'LUOT_LUU_TRU';
    INSERT dbo.LUOT_LUU_TRU
        (ma_luot, ma_khach)
    VALUES
        (1, 1),
        (2, 2);
    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU OFF;
    SET @BangIdentity = NULL;

    -- TV2 · DON_DAT_PHONG
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG ON;
    SET @BangIdentity = N'DON_DAT_PHONG';
    INSERT dbo.DON_DAT_PHONG
        (ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien, hinh_thuc_tinh_gia,
         loai_ky_ap_dung, mien_coc_ap_dung, thoi_diem_dong, ly_do_dong, ma_nv_dong)
    VALUES
        (1, 1, 1, '20261201', '20261203', 'DA_TRA', 1, 'THEO_DEM', 'THUONG', 0, '2026-12-03T11:45:00', 'DA_TRA_PHONG', 1),
        (2, 2, 2, '20261220', '20261222', 'DA_XAC_NHAN', 3, 'THEO_GOI', 'THUONG', 0, NULL, NULL, NULL),
        (3, 2, 1, '20261222', '20261223', 'CHO_XEP', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV2 · LUOT_GIU_PHONG
    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG ON;
    SET @BangIdentity = N'LUOT_GIU_PHONG';
    INSERT dbo.LUOT_GIU_PHONG
        (ma_giu, ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, don_gia_dem_da_bao,
         muc_coc_da_bao, luc_khach_dong_y, luc_ket_thuc, ly_do_ket_thuc, ma_goi, gia_goi_da_bao)
    VALUES
        (1, 1, 1, '20261201', '20261203', 1, '2026-11-22T09:00:00', 600000, 360000, '2026-11-22T09:05:00', '2026-11-22T09:15:00', 'XAC_NHAN_DAT', NULL, NULL),
        (2, 2, 2, '20261220', '20261222', 1, '2026-12-05T09:00:00', NULL, 540000, '2026-12-05T09:08:00', '2026-12-05T09:20:00', 'XAC_NHAN_DAT', 1, 1800000);
    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV4 · KHOAN_COC
    SET IDENTITY_INSERT dbo.KHOAN_COC ON;
    SET @BangIdentity = N'KHOAN_COC';
    INSERT dbo.KHOAN_COC
        (ma_coc, ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan)
    VALUES
        (1, 1, 'MAU39-COC-01', 360000, 'CHUYEN_KHOAN', '2026-11-22T09:10:00', 3),
        (2, 2, 'MAU39-COC-02', 540000, 'CHUYEN_KHOAN', '2026-12-05T09:12:00', 3);
    SET IDENTITY_INSERT dbo.KHOAN_COC OFF;
    SET @BangIdentity = NULL;

    -- TV3 · SU_CO_PHONG
    SET IDENTITY_INSERT dbo.SU_CO_PHONG ON;
    SET @BangIdentity = N'SU_CO_PHONG';
    INSERT dbo.SU_CO_PHONG
        (ma_su_co, ma_phong, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, mo_ta, trang_thai)
    VALUES
        (1, 1, 2, '2026-12-02T15:05:00', N'Điều hòa phát tiếng ồn. Kỹ thuật đã khắc phục trong kỳ ở.', 'DA_XU_LY'),
        (2, 2, 2, '2026-12-08T08:55:00', N'Phòng 201 cần chặn để thay thiết bị cấp nước.', 'DANG_XU_LY');
    SET IDENTITY_INSERT dbo.SU_CO_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV1 · YEU_CAU_THAY_DOI
    SET IDENTITY_INSERT dbo.YEU_CAU_THAY_DOI ON;
    SET @BangIdentity = N'YEU_CAU_THAY_DOI';
    INSERT dbo.YEU_CAU_THAY_DOI
        (ma_yeu_cau_doi, ma_don, loai_yeu_cau, mo_ta_nhu_cau, trang_thai_yc, thoi_diem_tao)
    VALUES
        (1, 2, 'DOI_PHONG', N'Khách muốn giữ nguyên hạng và số đêm nếu phải đổi phòng.', 'DA_HOAN_TAT', '2026-12-08T09:05:00');
    SET IDENTITY_INSERT dbo.YEU_CAU_THAY_DOI OFF;
    SET @BangIdentity = NULL;

    -- TV2 · PHUONG_AN_DOI_PHONG
    SET IDENTITY_INSERT dbo.PHUONG_AN_DOI_PHONG ON;
    SET @BangIdentity = N'PHUONG_AN_DOI_PHONG';
    INSERT dbo.PHUONG_AN_DOI_PHONG
        (ma_phuong_an, ma_don, ma_yeu_cau_doi, ma_su_co, ma_phong_de_xuat, tu_ngay_de_xuat,
         den_ngay_de_xuat, ma_goi_de_xuat, gia_goi_de_xuat, ma_nv_de_xuat, luc_de_xuat, ket_qua_phan_hoi,
         luc_phan_hoi, ket_qua_ap_dung, luc_xu_ly, ma_nv_xu_ly)
    VALUES
        (1, 2, 1, 2, 3, '20261220', '20261222', 1, 1800000, 1, '2026-12-08T09:10:00', 'DONG_Y', '2026-12-08T09:20:00', 'DA_AP_DUNG', '2026-12-08T09:25:00', 1);
    SET IDENTITY_INSERT dbo.PHUONG_AN_DOI_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV2 · LICH_SU_LIEN_HE
    SET IDENTITY_INSERT dbo.LICH_SU_LIEN_HE ON;
    SET @BangIdentity = N'LICH_SU_LIEN_HE';
    INSERT dbo.LICH_SU_LIEN_HE
        (ma_lien_he, ma_phuong_an, ma_le_tan, thoi_diem_lien_he, kenh_lien_he, ket_qua, ghi_chu)
    VALUES
        (1, 1, 1, '2026-12-08T09:20:00', 'DIEN_THOAI', 'DONG_Y', N'Khách đồng ý phòng 202, giữ nguyên gói, giá và ngày ở.');
    SET IDENTITY_INSERT dbo.LICH_SU_LIEN_HE OFF;
    SET @BangIdentity = NULL;

    -- TV2 · XAC_NHAN_DON
    SET IDENTITY_INSERT dbo.XAC_NHAN_DON ON;
    SET @BangIdentity = N'XAC_NHAN_DON';
    INSERT dbo.XAC_NHAN_DON
        (ma_xac_nhan, ma_don, lan_xac_nhan, ma_giu, luc_xac_nhan, ma_nv_xac_nhan, gio_check_in_thong_bao,
         don_gia_dem_chot, tong_gia_chot, muc_coc_chot, ma_goi, ma_phuong_an)
    VALUES
        (1, 1, 1, 1, '2026-11-22T09:15:00', 1, '2026-12-01T14:00:00', 600000, 1200000, 360000, NULL, NULL),
        (2, 2, 1, 2, '2026-12-05T09:20:00', 1, '2026-12-20T14:00:00', NULL, 1800000, 540000, 1, NULL),
        (3, 2, 2, NULL, '2026-12-08T09:25:00', 1, '2026-12-20T14:00:00', NULL, 1800000, 540000, 1, 1);
    SET IDENTITY_INSERT dbo.XAC_NHAN_DON OFF;
    SET @BangIdentity = NULL;

    COMMIT TRANSACTION;
    PRINT N'File 02 đã commit thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @BangIdentity = N'LUOT_LUU_TRU' SET IDENTITY_INSERT dbo.LUOT_LUU_TRU OFF;
    IF @BangIdentity = N'LUOT_GIU_PHONG' SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG OFF;
    IF @BangIdentity = N'KHOAN_COC' SET IDENTITY_INSERT dbo.KHOAN_COC OFF;
    IF @BangIdentity = N'SU_CO_PHONG' SET IDENTITY_INSERT dbo.SU_CO_PHONG OFF;
    IF @BangIdentity = N'YEU_CAU_THAY_DOI' SET IDENTITY_INSERT dbo.YEU_CAU_THAY_DOI OFF;
    IF @BangIdentity = N'PHUONG_AN_DOI_PHONG' SET IDENTITY_INSERT dbo.PHUONG_AN_DOI_PHONG OFF;
    IF @BangIdentity = N'LICH_SU_LIEN_HE' SET IDENTITY_INSERT dbo.LICH_SU_LIEN_HE OFF;
    IF @BangIdentity = N'XAC_NHAN_DON' SET IDENTITY_INSERT dbo.XAC_NHAN_DON OFF;
    IF @BangIdentity = N'DON_DAT_PHONG' SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;
    THROW;
END CATCH;

