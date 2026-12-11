-- Danh mục, nhân sự và giá bán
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
    IF EXISTS (
        SELECT 1
        FROM sys.tables AS t
        JOIN sys.partitions AS p ON p.object_id = t.object_id
        WHERE t.is_ms_shipped = 0 AND p.index_id IN (0, 1) AND p.rows > 0
    )
        THROW 51002, N'DB đã có dữ liệu. Dùng bản schema rỗng dành riêng để nạp mẫu.', 1;

    -- TV5 · BO_PHAN
    SET IDENTITY_INSERT dbo.BO_PHAN ON;
    SET @BangIdentity = N'BO_PHAN';
    INSERT dbo.BO_PHAN
        (ma_bo_phan, ten_bo_phan, trang_thai)
    VALUES
        (1, N'Lễ tân', 'HOAT_DONG'),
        (2, N'Vận hành', 'HOAT_DONG'),
        (3, N'Thu ngân', 'HOAT_DONG'),
        (4, N'Quản lý', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.BO_PHAN OFF;
    SET @BangIdentity = NULL;

    -- TV5 · VAI_TRO
    SET IDENTITY_INSERT dbo.VAI_TRO ON;
    SET @BangIdentity = N'VAI_TRO';
    INSERT dbo.VAI_TRO
        (ma_vai_tro, ten_vai_tro, mo_ta)
    VALUES
        (1, N'LE_TAN', N'Lễ tân'),
        (2, N'VAN_HANH', N'Vận hành'),
        (3, N'THU_NGAN', N'Thu ngân'),
        (4, N'QUAN_LY', N'Quản lý');
    SET IDENTITY_INSERT dbo.VAI_TRO OFF;
    SET @BangIdentity = NULL;

    -- TV5 · NHAN_VIEN
    SET IDENTITY_INSERT dbo.NHAN_VIEN ON;
    SET @BangIdentity = N'NHAN_VIEN';
    INSERT dbo.NHAN_VIEN
        (ma_nhan_vien, ho_ten, trang_thai)
    VALUES
        (1, N'Mai An', 'HOAT_DONG'),
        (2, N'Đỗ Bình', 'HOAT_DONG'),
        (3, N'Lê Châu', 'HOAT_DONG'),
        (4, N'Vũ Dung', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.NHAN_VIEN OFF;
    SET @BangIdentity = NULL;

    -- TV5 · PHAN_CONG_VAI_TRO
    SET IDENTITY_INSERT dbo.PHAN_CONG_VAI_TRO ON;
    SET @BangIdentity = N'PHAN_CONG_VAI_TRO';
    INSERT dbo.PHAN_CONG_VAI_TRO
        (ma_phan_cong, ma_nhan_vien, ma_vai_tro, ma_bo_phan, tu_luc, ma_nv_phan_cong)
    VALUES
        (1, 1, 1, 1, '2026-10-01T08:00:00', 4),
        (2, 2, 2, 2, '2026-10-01T08:00:00', 4),
        (3, 3, 3, 3, '2026-10-01T08:00:00', 4),
        (4, 4, 4, 4, '2026-10-01T08:00:00', 4);
    SET IDENTITY_INSERT dbo.PHAN_CONG_VAI_TRO OFF;
    SET @BangIdentity = NULL;

    -- TV1 · KHACH_HANG
    SET IDENTITY_INSERT dbo.KHACH_HANG ON;
    SET @BangIdentity = N'KHACH_HANG';
    INSERT dbo.KHACH_HANG
        (ma_khach, ho_ten, so_dien_thoai, email, trang_thai)
    VALUES
        (1, N'Nguyễn Minh An', '0000039001', N'khach1@example.invalid', 'HOAT_DONG'),
        (2, N'Trần Bảo Linh', '0000039002', N'khach2@example.invalid', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.KHACH_HANG OFF;
    SET @BangIdentity = NULL;

    -- TV5 · HANG_PHONG
    SET IDENTITY_INSERT dbo.HANG_PHONG ON;
    SET @BangIdentity = N'HANG_PHONG';
    INSERT dbo.HANG_PHONG
        (ma_hang, ten_hang, trang_thai)
    VALUES
        (1, N'Tiêu chuẩn', 'MO_BAN'),
        (2, N'Cao cấp', 'MO_BAN');
    SET IDENTITY_INSERT dbo.HANG_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV5 · PHONG
    SET IDENTITY_INSERT dbo.PHONG ON;
    SET @BangIdentity = N'PHONG';
    INSERT dbo.PHONG
        (ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh)
    VALUES
        (1, N'101', 1, 'DANG_KINH_DOANH'),
        (2, N'201', 2, 'DANG_KINH_DOANH'),
        (3, N'202', 2, 'DANG_KINH_DOANH');
    SET IDENTITY_INSERT dbo.PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV3 · DICH_VU
    SET IDENTITY_INSERT dbo.DICH_VU ON;
    SET @BangIdentity = N'DICH_VU';
    INSERT dbo.DICH_VU
        (ma_dich_vu, ten_dich_vu, don_vi_tinh, co_tinh_phi, gia_hien_hanh, trang_thai)
    VALUES
        (1, N'Giặt ủi', N'lượt', 1, 100000, 'HOAT_DONG'),
        (2, N'Bữa sáng', N'suất', 1, 120000, 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.DICH_VU OFF;
    SET @BangIdentity = NULL;

    -- TV3 · VAT_TU
    SET IDENTITY_INSERT dbo.VAT_TU ON;
    SET @BangIdentity = N'VAT_TU';
    INSERT dbo.VAT_TU
        (ma_vat_tu, ten_vat_tu, don_vi_tinh, co_tinh_phi, so_luong_ton, trang_thai)
    VALUES
        (1, N'Nước suối', N'chai', 0, 23, 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.VAT_TU OFF;
    SET @BangIdentity = NULL;

    -- TV5 · BANG_GIA_PHONG
    SET IDENTITY_INSERT dbo.BANG_GIA_PHONG ON;
    SET @BangIdentity = N'BANG_GIA_PHONG';
    INSERT dbo.BANG_GIA_PHONG
        (ma_gia, ma_hang, loai_dem, tu_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
    VALUES
        (1, 1, 'THUONG', '20261101', 600000, 4, '2026-10-25T09:00:00'),
        (2, 1, 'LE', '20261101', 800000, 4, '2026-10-25T09:00:00'),
        (3, 2, 'THUONG', '20261101', 900000, 4, '2026-10-25T09:00:00'),
        (4, 2, 'LE', '20261101', 1100000, 4, '2026-10-25T09:00:00');
    SET IDENTITY_INSERT dbo.BANG_GIA_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV5 · LICH_NGAY_LE
    INSERT dbo.LICH_NGAY_LE
        (ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)
    VALUES
        ('20270101', N'Tết Dương lịch', N'Lịch giả lập của bộ mẫu', 4, '2026-10-25T09:15:00');

    -- TV5 · GOI_LUU_TRU
    SET IDENTITY_INSERT dbo.GOI_LUU_TRU ON;
    SET @BangIdentity = N'GOI_LUU_TRU';
    INSERT dbo.GOI_LUU_TRU
        (ma_goi, ma_hang, ten_goi, phien_ban, so_dem_co_dinh, gia_goi, trang_thai_mo_ban)
    VALUES
        (1, 2, N'Cao cấp hai đêm kèm bữa sáng', 1, 2, 1800000, 'MO_BAN');
    SET IDENTITY_INSERT dbo.GOI_LUU_TRU OFF;
    SET @BangIdentity = NULL;

    -- TV5 · CHI_TIET_GOI
    INSERT dbo.CHI_TIET_GOI
        (ma_goi, ma_dich_vu, so_luong_kem)
    VALUES
        (1, 2, 2);

    COMMIT TRANSACTION;
    PRINT N'File 01 đã commit thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @BangIdentity = N'BO_PHAN' SET IDENTITY_INSERT dbo.BO_PHAN OFF;
    IF @BangIdentity = N'VAI_TRO' SET IDENTITY_INSERT dbo.VAI_TRO OFF;
    IF @BangIdentity = N'NHAN_VIEN' SET IDENTITY_INSERT dbo.NHAN_VIEN OFF;
    IF @BangIdentity = N'PHAN_CONG_VAI_TRO' SET IDENTITY_INSERT dbo.PHAN_CONG_VAI_TRO OFF;
    IF @BangIdentity = N'KHACH_HANG' SET IDENTITY_INSERT dbo.KHACH_HANG OFF;
    IF @BangIdentity = N'HANG_PHONG' SET IDENTITY_INSERT dbo.HANG_PHONG OFF;
    IF @BangIdentity = N'PHONG' SET IDENTITY_INSERT dbo.PHONG OFF;
    IF @BangIdentity = N'DICH_VU' SET IDENTITY_INSERT dbo.DICH_VU OFF;
    IF @BangIdentity = N'VAT_TU' SET IDENTITY_INSERT dbo.VAT_TU OFF;
    IF @BangIdentity = N'BANG_GIA_PHONG' SET IDENTITY_INSERT dbo.BANG_GIA_PHONG OFF;
    IF @BangIdentity = N'GOI_LUU_TRU' SET IDENTITY_INSERT dbo.GOI_LUU_TRU OFF;
    THROW;
END CATCH;

