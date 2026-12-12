-- Chặng ở, kho, dịch vụ, sự cố và phản hồi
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
    IF NOT EXISTS (SELECT 1 FROM dbo.KHOAN_COC WHERE ma_coc=1 AND ma_don=1 AND ma_giao_dich_coc='MAU39-COC-01')
        THROW 51003, N'Hãy chạy thành công file 02 trước.', 1;
    IF EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU)
       OR EXISTS (SELECT 1 FROM dbo.VAN_HANH_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.CHUNG_TU_KHO)
       OR EXISTS (SELECT 1 FROM dbo.CHI_TIET_CHUNG_TU_KHO)
       OR EXISTS (SELECT 1 FROM dbo.PHAT_SINH_CHANG)
       OR EXISTS (SELECT 1 FROM dbo.XU_LY_SU_CO)
       OR EXISTS (SELECT 1 FROM dbo.BOI_THUONG_SU_CO)
       OR EXISTS (SELECT 1 FROM dbo.PHAN_HOI)
        THROW 51004, N'Nhóm này đã có dữ liệu. Dừng để tránh nạp chồng.', 1;

    -- TV2 · CHANG_LUU_TRU
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU ON;
    SET @BangIdentity = N'CHANG_LUU_TRU';
    INSERT dbo.CHANG_LUU_TRU
        (ma_chang, ma_don, ma_phong, tu_dem, den_dem, don_gia_ap_dung, trang_thai, gio_vao_thuc_te,
         gio_ra_thuc_te, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong)
    VALUES
        (1, 1, 1, '20261201', '20261203', 600000, 'DA_KET_THUC', '2026-12-01T14:05:00', '2026-12-03T11:45:00', 'TRUC_TIEP', 1, 1);
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU OFF;
    SET @BangIdentity = NULL;

    -- TV3 · VAN_HANH_PHONG
    SET IDENTITY_INSERT dbo.VAN_HANH_PHONG ON;
    SET @BangIdentity = N'VAN_HANH_PHONG';
    INSERT dbo.VAN_HANH_PHONG
        (ma_phieu_vh, ma_phong, ma_chang, ma_nv_lap, luc_lap, lan_ban_giao, luc_ban_giao, ghi_chu,
         ma_phieu_ban_giao, trang_thai, ma_nv_phu_trach, ma_nv_hoan_tat, luc_hoan_tat, ma_su_co, loai_chan,
         tu_ngay, den_ngay)
    VALUES
        (1, 1, 1, 1, '2026-12-03T11:45:00', 1, '2026-12-03T11:45:00', N'Bàn giao trả phòng 101.', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
        (2, NULL, NULL, 1, '2026-12-03T11:46:00', NULL, NULL, N'Đã dọn phòng sau khi trả.', 1, 'DA_DON', 2, 2, '2026-12-03T12:30:00', NULL, NULL, NULL, NULL),
        (3, NULL, NULL, 2, '2026-12-08T09:00:00', NULL, NULL, N'Chặn phòng 201 để thay thiết bị cấp nước.', NULL, 'CHAN_LICH', NULL, NULL, NULL, 2, 'KHAN_CAP', '20261208', '20261222');
    SET IDENTITY_INSERT dbo.VAN_HANH_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV3 · CHUNG_TU_KHO
    SET IDENTITY_INSERT dbo.CHUNG_TU_KHO ON;
    SET @BangIdentity = N'CHUNG_TU_KHO';
    INSERT dbo.CHUNG_TU_KHO
        (ma_chung_tu, loai_chung_tu, ly_do, ma_nv_lap, luc_lap, trang_thai, luc_ghi_so)
    VALUES
        (1, 'NHAP', N'Nhập 24 chai nước suối.', 2, '2026-11-30T09:00:00', 'DA_GHI_SO', '2026-11-30T09:05:00'),
        (2, 'XUAT', N'Xuất một chai nước miễn phí cho phòng 101.', 2, '2026-12-01T14:10:00', 'DA_GHI_SO', '2026-12-01T14:11:00');
    SET IDENTITY_INSERT dbo.CHUNG_TU_KHO OFF;
    SET @BangIdentity = NULL;

    -- TV3 · CHI_TIET_CHUNG_TU_KHO
    SET IDENTITY_INSERT dbo.CHI_TIET_CHUNG_TU_KHO ON;
    SET @BangIdentity = N'CHI_TIET_CHUNG_TU_KHO';
    INSERT dbo.CHI_TIET_CHUNG_TU_KHO
        (ma_dong_kho, ma_chung_tu, ma_vat_tu, so_luong)
    VALUES
        (1, 1, 1, 24),
        (2, 2, 1, 1);
    SET IDENTITY_INSERT dbo.CHI_TIET_CHUNG_TU_KHO OFF;
    SET @BangIdentity = NULL;

    -- TV3 · PHAT_SINH_CHANG
    SET IDENTITY_INSERT dbo.PHAT_SINH_CHANG ON;
    SET @BangIdentity = N'PHAT_SINH_CHANG';
    INSERT dbo.PHAT_SINH_CHANG
        (ma_phat_sinh, ma_chang, ma_dich_vu, so_luong, don_gia_ap_dung, thuoc_goi, tinh_phi,
         thoi_diem_su_dung, ma_nv_ghi_nhan, trang_thai, luc_xac_nhan, ma_dong_kho)
    VALUES
        (1, 1, 1, 1, 100000, 0, 1, '2026-12-02T10:00:00', 2, 'DA_XAC_NHAN', '2026-12-02T10:05:00', NULL),
        (2, 1, NULL, 1, 0, 0, 0, '2026-12-01T14:12:00', 2, 'DA_XAC_NHAN', '2026-12-01T14:13:00', 2);
    SET IDENTITY_INSERT dbo.PHAT_SINH_CHANG OFF;
    SET @BangIdentity = NULL;

    -- TV5 · XU_LY_SU_CO
    SET IDENTITY_INSERT dbo.XU_LY_SU_CO ON;
    SET @BangIdentity = N'XU_LY_SU_CO';
    INSERT dbo.XU_LY_SU_CO
        (ma_xu_ly_su_co, ma_su_co, ma_nv_quyet_dinh, luc_quyet_dinh, noi_dung_xu_ly, ma_phuong_an)
    VALUES
        (1, 1, 4, '2026-12-02T16:00:00', N'Đã sửa điều hòa phòng 101. Giảm 100.000 đồng trên hóa đơn phòng do ảnh hưởng lúc lưu trú.', NULL),
        (2, NULL, 4, '2026-12-08T09:30:00', N'Giữ giá gói và chuyển đặt phòng 201 sang 202 theo phương án khách đã đồng ý.', 1);
    SET IDENTITY_INSERT dbo.XU_LY_SU_CO OFF;
    SET @BangIdentity = NULL;

    -- TV5 · BOI_THUONG_SU_CO
    SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO ON;
    SET @BangIdentity = N'BOI_THUONG_SU_CO';
    INSERT dbo.BOI_THUONG_SU_CO
        (ma_boi_thuong, ma_xu_ly_su_co, ma_don, loai_ho_tro, gia_tri, ly_do, trang_thai, ma_nv_duyet,
         luc_duyet)
    VALUES
        (1, 1, 1, 'BOI_THUONG', 100000, N'Giảm tiền phòng do sự cố điều hòa.', 'DA_DUYET', 4, '2026-12-02T16:05:00');
    SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO OFF;
    SET @BangIdentity = NULL;

    -- TV1 · PHAN_HOI
    SET IDENTITY_INSERT dbo.PHAN_HOI ON;
    SET @BangIdentity = N'PHAN_HOI';
    INSERT dbo.PHAN_HOI
        (ma_phan_hoi, ma_don, ma_su_co, noi_dung, luc_gui, trang_thai, ma_nv_xu_ly, luc_tiep_nhan,
         ket_qua_xu_ly, luc_ket_thuc)
    VALUES
        (1, 1, 1, N'Khách góp ý về tiếng ồn của điều hòa và xác nhận đã được hỗ trợ.', '2026-12-03T13:00:00', 'DA_XU_LY', 4, '2026-12-03T13:10:00', N'Đã xác nhận việc sửa điều hòa và mức giảm trên hóa đơn.', '2026-12-03T13:30:00');
    SET IDENTITY_INSERT dbo.PHAN_HOI OFF;
    SET @BangIdentity = NULL;

    COMMIT TRANSACTION;
    PRINT N'File 03 đã commit thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @BangIdentity = N'CHANG_LUU_TRU' SET IDENTITY_INSERT dbo.CHANG_LUU_TRU OFF;
    IF @BangIdentity = N'VAN_HANH_PHONG' SET IDENTITY_INSERT dbo.VAN_HANH_PHONG OFF;
    IF @BangIdentity = N'CHUNG_TU_KHO' SET IDENTITY_INSERT dbo.CHUNG_TU_KHO OFF;
    IF @BangIdentity = N'CHI_TIET_CHUNG_TU_KHO' SET IDENTITY_INSERT dbo.CHI_TIET_CHUNG_TU_KHO OFF;
    IF @BangIdentity = N'PHAT_SINH_CHANG' SET IDENTITY_INSERT dbo.PHAT_SINH_CHANG OFF;
    IF @BangIdentity = N'XU_LY_SU_CO' SET IDENTITY_INSERT dbo.XU_LY_SU_CO OFF;
    IF @BangIdentity = N'BOI_THUONG_SU_CO' SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO OFF;
    IF @BangIdentity = N'PHAN_HOI' SET IDENTITY_INSERT dbo.PHAN_HOI OFF;
    THROW;
END CATCH;

