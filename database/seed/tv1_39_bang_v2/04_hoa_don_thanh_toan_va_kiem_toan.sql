-- Hóa đơn, thanh toán và kiểm toán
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
    IF NOT EXISTS (SELECT 1 FROM dbo.BOI_THUONG_SU_CO WHERE ma_boi_thuong=1 AND ma_don=1 AND gia_tri=100000)
        THROW 51003, N'Hãy chạy thành công file 03 trước.', 1;
    IF EXISTS (SELECT 1 FROM dbo.HOA_DON_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.DIEU_CHINH_HOA_DON)
       OR EXISTS (SELECT 1 FROM dbo.HOA_DON_TONG)
       OR EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_TONG)
       OR EXISTS (SELECT 1 FROM dbo.XU_LY_COC)
       OR EXISTS (SELECT 1 FROM dbo.KHOAN_THU)
       OR EXISTS (SELECT 1 FROM dbo.PHAN_BO_THU)
       OR EXISTS (SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN)
        THROW 51004, N'Nhóm này đã có dữ liệu. Dừng để tránh nạp chồng.', 1;

    -- TV4 · HOA_DON_PHONG
    SET IDENTITY_INSERT dbo.HOA_DON_PHONG ON;
    SET @BangIdentity = N'HOA_DON_PHONG';
    INSERT dbo.HOA_DON_PHONG
        (ma_hoa_don_phong, ma_chang, luc_lap, ma_nv_chot, luc_chot)
    VALUES
        (1, 1, '2026-12-01T14:05:00', 3, '2026-12-03T11:47:00');
    SET IDENTITY_INSERT dbo.HOA_DON_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV4 · CHI_TIET_HOA_DON_PHONG
    SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON_PHONG ON;
    SET @BangIdentity = N'CHI_TIET_HOA_DON_PHONG';
    INSERT dbo.CHI_TIET_HOA_DON_PHONG
        (ma_dong_hd, ma_hoa_don_phong, dien_giai, so_luong, don_gia, ma_phat_sinh)
    VALUES
        (1, 1, N'Hai đêm phòng 101', 2, 600000, NULL),
        (2, 1, N'Một lượt giặt ủi', 1, 100000, 1);
    SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV4 · DIEU_CHINH_HOA_DON
    SET IDENTITY_INSERT dbo.DIEU_CHINH_HOA_DON ON;
    SET @BangIdentity = N'DIEU_CHINH_HOA_DON';
    INSERT dbo.DIEU_CHINH_HOA_DON
        (ma_dieu_chinh, ma_hoa_don_phong, so_tien_dieu_chinh, ly_do, ma_nv_ghi_nhan, thoi_diem_ghi_nhan,
         trang_thai, ma_nv_duyet, thoi_diem_duyet, ma_boi_thuong)
    VALUES
        (1, 1, -100000, N'Giảm tiền do sự cố điều hòa', 3, '2026-12-03T11:46:00', 'DA_DUYET', 4, '2026-12-03T11:46:30', 1);
    SET IDENTITY_INSERT dbo.DIEU_CHINH_HOA_DON OFF;
    SET @BangIdentity = NULL;

    -- TV4 · HOA_DON_TONG
    SET IDENTITY_INSERT dbo.HOA_DON_TONG ON;
    SET @BangIdentity = N'HOA_DON_TONG';
    INSERT dbo.HOA_DON_TONG
        (ma_hoa_don_tong, ma_luot, ma_giao_dich_thanh_toan, luc_thanh_toan, ma_nv_lap)
    VALUES
        (1, 1, 'MAU39-HD-01', '2026-12-03T11:50:00', 3);
    SET IDENTITY_INSERT dbo.HOA_DON_TONG OFF;
    SET @BangIdentity = NULL;

    -- TV4 · CHI_TIET_HOA_DON_TONG
    INSERT dbo.CHI_TIET_HOA_DON_TONG
        (ma_hoa_don_tong, ma_hoa_don_phong)
    VALUES
        (1, 1);

    -- TV4 · XU_LY_COC
    SET IDENTITY_INSERT dbo.XU_LY_COC ON;
    SET @BangIdentity = N'XU_LY_COC';
    INSERT dbo.XU_LY_COC
        (ma_xu_ly_coc, ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly,
         ma_xac_nhan, ma_hoa_don_tong, ma_hoa_don_phong)
    VALUES
        (1, 1, 'MAU39-CT-01', 'CAN_TRU', 360000, N'Cấn cọc của đơn 1 vào hóa đơn phòng của chính đơn.', '2026-12-03T11:50:00', 3, 1, 1, 1);
    SET IDENTITY_INSERT dbo.XU_LY_COC OFF;
    SET @BangIdentity = NULL;

    -- TV4 · KHOAN_THU
    SET IDENTITY_INSERT dbo.KHOAN_THU ON;
    SET @BangIdentity = N'KHOAN_THU';
    INSERT dbo.KHOAN_THU
        (ma_khoan_thu, ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu)
    VALUES
        (1, 1, 'MAU39-THU-01', 'THU_KHI_THANH_TOAN', 840000, 'CHUYEN_KHOAN', '2026-12-03T11:50:00', 3);
    SET IDENTITY_INSERT dbo.KHOAN_THU OFF;
    SET @BangIdentity = NULL;

    -- TV4 · PHAN_BO_THU
    INSERT dbo.PHAN_BO_THU
        (ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong, so_tien_phan_bo)
    VALUES
        (1, 1, 1, 840000);

    -- TV5 · NHAT_KY_KIEM_TOAN
    SET IDENTITY_INSERT dbo.NHAT_KY_KIEM_TOAN ON;
    SET @BangIdentity = N'NHAT_KY_KIEM_TOAN';
    INSERT dbo.NHAT_KY_KIEM_TOAN
        (ma_nhat_ky, thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         sau_thay_doi, ma_lien_ket_giao_dich)
    VALUES
        (1, '2026-12-03T11:50:00', N'NHAN_VIEN_MAU_03', 3, 'THANH_TOAN', N'HOA_DON_TONG', N'1', N'{"ma_hoa_don_tong":1,"tien_thu":840000}', 'MAU39-HD-01');
    SET IDENTITY_INSERT dbo.NHAT_KY_KIEM_TOAN OFF;
    SET @BangIdentity = NULL;

    COMMIT TRANSACTION;
    PRINT N'File 04 đã commit thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @BangIdentity = N'HOA_DON_PHONG' SET IDENTITY_INSERT dbo.HOA_DON_PHONG OFF;
    IF @BangIdentity = N'CHI_TIET_HOA_DON_PHONG' SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON_PHONG OFF;
    IF @BangIdentity = N'DIEU_CHINH_HOA_DON' SET IDENTITY_INSERT dbo.DIEU_CHINH_HOA_DON OFF;
    IF @BangIdentity = N'HOA_DON_TONG' SET IDENTITY_INSERT dbo.HOA_DON_TONG OFF;
    IF @BangIdentity = N'XU_LY_COC' SET IDENTITY_INSERT dbo.XU_LY_COC OFF;
    IF @BangIdentity = N'KHOAN_THU' SET IDENTITY_INSERT dbo.KHOAN_THU OFF;
    IF @BangIdentity = N'NHAT_KY_KIEM_TOAN' SET IDENTITY_INSERT dbo.NHAT_KY_KIEM_TOAN OFF;
    THROW;
END CATCH;

