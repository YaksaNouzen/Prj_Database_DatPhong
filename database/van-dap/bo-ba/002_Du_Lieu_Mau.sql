-- 002 | Nạp dữ liệu mẫu sau 001 trên cùng DB. Bấm F5 toàn tệp. Mặc định nạp fixture.
-- Để đo, dùng DB VanDap_Bench_<mã> mới và đặt @Benchmark=1. Sau đó mở 003 ở tab riêng.
-- Mục lục theo TV và loại. Ctrl+F dấu [mã] để tới mục.
-- Dùng chung | Chỉ mục tạm | TMP-IX_Khach_stt | IX_Khach_stt — Tra khóa stt của bảng tạm #Khach khi sinh dữ liệu đo.
-- Dùng chung | Chỉ mục tạm | TMP-IX_Luot_n | IX_Luot_n — Tra khóa n của bảng tạm #Luot khi sinh dữ liệu đo.
-- Dùng chung | Chỉ mục tạm | TMP-IX_Mau_luot | IX_Mau_luot — Tra khóa ma_luot của bảng tạm #Mau khi sinh dữ liệu đo.
-- Dùng chung | Chỉ mục tạm | TMP-IX_Phong_stt | IX_Phong_stt — Tra khóa stt của bảng tạm #Phong khi sinh dữ liệu đo.
-- Dùng chung | Dữ liệu | SEED-1047 | Seed 1047 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1249 | Seed 1249 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1415 | Seed 1415 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1568 | Seed 1568 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1715 | Seed 1715 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1745 | Seed 1745 — Sinh dữ liệu lớn trên DB benchmark.
SET NOEXEC OFF;
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
DECLARE @Benchmark bit=0;
IF NOT ((DB_NAME() LIKE 'VanDap[_]Fixture[_]_%' AND @Benchmark=0)
 OR (DB_NAME() LIKE 'VanDap[_]Bench[_]_%' AND @Benchmark=1))
 OR NOT EXISTS(SELECT 1 FROM sys.extended_properties
   WHERE class=0 AND name=N'VanDap.Schema' AND CONVERT(nvarchar(100),value)=N'VD-3NF-2')
 OR (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0)<>39
 OR EXISTS(SELECT 1 FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1)
 OR EXISTS(SELECT 1 FROM sys.check_constraints WHERE is_disabled=1 OR is_not_trusted=1)
BEGIN
 RAISERROR(N'002 cần đúng chế độ, đúng DB và lược đồ do 001 tạo.',16,1);
 SET NOEXEC ON;
END;
DECLARE @lock int, @rows bit=0, @query nvarchar(max);
BEGIN TRY
 BEGIN TRAN;
 EXEC @lock=sys.sp_getapplock @Resource=N'VanDap.002',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000;
 IF @lock<0 THROW 53921,N'Một phiên khác đang khởi tạo 002.',1;
 IF EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'VanDap.002')
    THROW 53922,N'002 đã bắt đầu trước đó. Dùng DB mới để dựng lại.',1;
 SELECT @query=STRING_AGG(CONVERT(nvarchar(max),N'IF EXISTS(SELECT 1 FROM '+QUOTENAME(SCHEMA_NAME(schema_id))+N'.'+QUOTENAME(name)+N') SET @rows=1;'),NCHAR(10))
 FROM sys.tables WHERE is_ms_shipped=0;
 EXEC sys.sp_executesql @query,N'@rows bit OUTPUT',@rows OUTPUT;
 IF @rows=1 THROW 53923,N'DB đã có dữ liệu. Dùng DB mới để dựng lại.',1;
 EXEC sys.sp_addextendedproperty @name=N'VanDap.002',@value=N'Da bat dau';
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 DECLARE @loi nvarchar(2048)=ERROR_MESSAGE();
 RAISERROR(N'%s',16,1,@loi);
 SET NOEXEC ON;
END CATCH;
DROP TABLE IF EXISTS #VanDap;
CREATE TABLE #VanDap(benchmark bit,kiem_thu bit);
INSERT #VanDap VALUES(@Benchmark,0);
GO
CREATE TABLE #BuocNap (ma int PRIMARY KEY);
GO
-- Dùng chung | Seed 1047 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1047]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Danh mục, nhân sự và giá bán
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%'
    THROW 51000, N'Hãy chọn VanDap_Fixture_<ma> trong SSMS.', 1;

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
        (1, 1, 'THUONG', '20261101', 1350000, 4, '2026-10-25T09:00:00'),
        (2, 1, 'LE', '20261101', 800000, 4, '2026-10-25T09:00:00'),
        (3, 2, 'THUONG', '20261101', 1650000, 4, '2026-10-25T09:00:00'),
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
INSERT #BuocNap VALUES (210);
GO

-- Dùng chung | Seed 1249 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1249]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Lượt, đơn, cọc và xác nhận
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%'
    THROW 51000, N'Hãy chọn VanDap_Fixture_<ma> trong SSMS.', 1;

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
       OR EXISTS (SELECT 1 FROM dbo.v3_DON_DAT_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.v3_LUOT_GIU_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.KHOAN_COC)
       OR EXISTS (SELECT 1 FROM dbo.SU_CO_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.YEU_CAU_THAY_DOI)
       OR EXISTS (SELECT 1 FROM dbo.v3_PHUONG_AN_DOI_PHONG)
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
        (1, 1, 1, '20261201', '20261203', 'DA_TRA', 1, 'THEO_DEM', 'THUONG', 1, '2026-12-03T11:45:00', 'DA_TRA_PHONG', 1),
        (2, 2, 2, '20261220', '20261222', 'DA_XAC_NHAN', 3, 'THEO_GOI', 'THUONG', 1, NULL, NULL, NULL),
        (3, 2, 1, '20261222', '20261223', 'CHO_XEP', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV2 · LUOT_GIU_PHONG
    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG ON;
    SET @BangIdentity = N'LUOT_GIU_PHONG';
    INSERT dbo.LUOT_GIU_PHONG
        (ma_giu, ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, don_gia_dem_da_bao,
         muc_coc_da_bao, luc_khach_dong_y, gio_dong_som, ly_do_ket_thuc, ma_goi, gia_goi_da_bao)
    VALUES
        (1, 1, 1, '20261201', '20261203', 1, '2026-11-22T09:00:00', 1350000, 0, '2026-11-22T09:05:00', '2026-11-22T09:15:00', 'XAC_NHAN_DAT', NULL, NULL),
        (2, 2, 2, '20261220', '20261222', 1, '2026-12-05T09:00:00', NULL, 0, '2026-12-05T09:08:00', '2026-12-05T09:20:00', 'XAC_NHAN_DAT', 1, 1800000);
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
        (ma_phuong_an, ma_don_truc_tiep, ma_yeu_cau_doi, ma_su_co, ma_phong_de_xuat, tu_ngay_de_xuat,
         den_ngay_de_xuat, ma_goi_de_xuat, gia_goi_de_xuat, ma_nv_de_xuat, luc_de_xuat, ket_qua_phan_hoi,
         luc_phan_hoi, ket_qua_ap_dung, luc_xu_ly, ma_nv_xu_ly)
    VALUES
        (1, NULL, 1, 2, 3, '20261220', '20261222', 1, 1800000, 1, '2026-12-08T09:10:00', 'DONG_Y', '2026-12-08T09:20:00', 'DA_AP_DUNG', '2026-12-08T09:25:00', 1);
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
        (1, 1, 1, 1, '2026-11-22T09:15:00', 1, '2026-12-01T14:00:00', 1350000, 2700000, 0, NULL, NULL),
        (2, 2, 1, 2, '2026-12-05T09:20:00', 1, '2026-12-20T14:00:00', NULL, 1800000, 0, 1, NULL),
        (3, 2, 2, NULL, '2026-12-08T09:25:00', 1, '2026-12-20T14:00:00', NULL, 1800000, 0, 1, 1);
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
INSERT #BuocNap VALUES (412);
GO

-- Dùng chung | Seed 1415 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1415]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Chặng ở, kho, dịch vụ, sự cố và phản hồi
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%'
    THROW 51000, N'Hãy chọn VanDap_Fixture_<ma> trong SSMS.', 1;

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
    IF EXISTS (SELECT 1 FROM dbo.v3_CHANG_LUU_TRU)
       OR EXISTS (SELECT 1 FROM dbo.v3_VAN_HANH_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.CHUNG_TU_KHO)
       OR EXISTS (SELECT 1 FROM dbo.CHI_TIET_CHUNG_TU_KHO)
       OR EXISTS (SELECT 1 FROM dbo.PHAT_SINH_CHANG)
       OR EXISTS (SELECT 1 FROM dbo.XU_LY_SU_CO)
       OR EXISTS (SELECT 1 FROM dbo.v3_BOI_THUONG_SU_CO)
       OR EXISTS (SELECT 1 FROM dbo.v3_PHAN_HOI)
        THROW 51004, N'Nhóm này đã có dữ liệu. Dừng để tránh nạp chồng.', 1;

    -- TV2 · CHANG_LUU_TRU
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU ON;
    SET @BangIdentity = N'CHANG_LUU_TRU';
    INSERT dbo.CHANG_LUU_TRU
        (ma_chang, ma_don, ma_phong, tu_dem, den_dem, don_gia_ap_dung, gio_vao_thuc_te,
         gio_ra_thuc_te, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong)
    VALUES
        (1, 1, 1, '20261201', '20261203', 1350000, '2026-12-01T14:05:00', '2026-12-03T11:45:00', 'TRUC_TIEP', 1, 1);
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
        (ma_boi_thuong, ma_xu_ly_su_co, ma_don_truc_tiep, loai_ho_tro, gia_tri, ly_do, trang_thai, ma_nv_duyet,
         luc_duyet)
    VALUES
        (1, 1, 1, 'BOI_THUONG', 100000, N'Giảm tiền phòng do sự cố điều hòa.', 'DA_DUYET', 4, '2026-12-02T16:05:00');
    SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO OFF;
    SET @BangIdentity = NULL;

    -- TV1 · PHAN_HOI
    SET IDENTITY_INSERT dbo.PHAN_HOI ON;
    SET @BangIdentity = N'PHAN_HOI';
    INSERT dbo.PHAN_HOI
        (ma_phan_hoi, ma_don, ma_su_co, noi_dung, luc_gui, ma_nv_xu_ly, luc_tiep_nhan,
         ket_qua_xu_ly, luc_ket_thuc)
    VALUES
        (1, 1, 1, N'Khách góp ý về tiếng ồn của điều hòa và xác nhận đã được hỗ trợ.', '2026-12-03T13:00:00', 4, '2026-12-03T13:10:00', N'Đã xác nhận việc sửa điều hòa và mức giảm trên hóa đơn.', '2026-12-03T13:30:00');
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
INSERT #BuocNap VALUES (579);
GO

-- Dùng chung | Seed 1568 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1568]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Hóa đơn, thanh toán và kiểm toán
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%'
    THROW 51000, N'Hãy chọn VanDap_Fixture_<ma> trong SSMS.', 1;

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
    IF NOT EXISTS (SELECT 1 FROM dbo.v3_BOI_THUONG_SU_CO WHERE ma_boi_thuong=1 AND ma_don=1 AND gia_tri=100000)
        THROW 51003, N'Hãy chạy thành công file 03 trước.', 1;
    IF EXISTS (SELECT 1 FROM dbo.v3_HOA_DON_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.v3_CHI_TIET_HOA_DON_PHONG)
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
        (1, 1, N'Hai đêm phòng 101', 2, 1350000, NULL),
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
         ma_xac_nhan, ma_hoa_don_phong)
    VALUES
        (1, 1, 'MAU39-CT-01', 'CAN_TRU', 360000, N'Cấn cọc của đơn 1 vào hóa đơn phòng của chính đơn.', '2026-12-03T11:50:00', 3, 1, 1);
    SET IDENTITY_INSERT dbo.XU_LY_COC OFF;
    SET @BangIdentity = NULL;

    -- TV4 · KHOAN_THU
    SET IDENTITY_INSERT dbo.KHOAN_THU ON;
    SET @BangIdentity = N'KHOAN_THU';
    INSERT dbo.KHOAN_THU
        (ma_khoan_thu, ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu)
    VALUES
        (1, 1, 'MAU39-THU-01', 'THU_KHI_THANH_TOAN', 2340000, 'CHUYEN_KHOAN', '2026-12-03T11:50:00', 3);
    SET IDENTITY_INSERT dbo.KHOAN_THU OFF;
    SET @BangIdentity = NULL;

    -- TV4 · PHAN_BO_THU
    INSERT dbo.PHAN_BO_THU
        (ma_khoan_thu, ma_hoa_don_phong, so_tien_phan_bo)
    VALUES
        (1, 1, 2340000);

    -- TV5 · NHAT_KY_KIEM_TOAN
    SET IDENTITY_INSERT dbo.NHAT_KY_KIEM_TOAN ON;
    SET @BangIdentity = N'NHAT_KY_KIEM_TOAN';
    INSERT dbo.NHAT_KY_KIEM_TOAN
        (ma_nhat_ky, thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         sau_thay_doi, ma_lien_ket_giao_dich)
    VALUES
        (1, '2026-12-03T11:50:00', N'NHAN_VIEN_MAU_03', 3, 'THANH_TOAN', N'HOA_DON_TONG', N'1', N'{"ma_hoa_don_tong":1,"tien_thu":2340000}', 'MAU39-HD-01');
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
INSERT #BuocNap VALUES (733);
GO

-- Dùng chung | Seed 1715 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1715]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Một phòng trống cùng hạng với hai phòng bị chặn ở Q06.
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'203',2,'DANG_KINH_DOANH');
-- Giá đã chốt trong lịch sử là ảnh chụp giao dịch. Bảng giá HotelApp áp dụng từ 2027.
BEGIN TRAN;
UPDATE dbo.VAI_TRO SET ten_vai_tro=N'Quản lý' WHERE ma_vai_tro=4;
UPDATE dbo.HANG_PHONG SET ten_hang=CASE ma_hang WHEN 1 THEN N'Standard Bay View' ELSE N'Deluxe Bay View' END;
INSERT dbo.HANG_PHONG(ten_hang,trang_thai) VALUES(N'Luxury Corner Suite','MO_BAN');
UPDATE dbo.BANG_GIA_PHONG SET den_ngay='20270101' WHERE loai_dem='THUONG';
INSERT dbo.BANG_GIA_PHONG(ma_hang,loai_dem,tu_ngay,don_gia,ma_nv_cap_nhat,luc_cap_nhat)
VALUES(1,'THUONG','20270101',1350000,4,'20261220'),(2,'THUONG','20270101',1650000,4,'20261220'),(3,'THUONG','20270101',2450000,4,'20261220');
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai) VALUES(2,1,'20261225','20261228','CHO_KHACH_XAC_NHAN'),(2,2,'20261226','20261229','CHO_KHACH_XAC_NHAN');
INSERT dbo.LUOT_GIU_PHONG(ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,don_gia_dem_da_bao,muc_coc_da_bao) VALUES(4,1,'20261225','20261228',1,'20261204 19:35',1350000,1215000);
-- Đơn thứ hai cùng lượt có hóa đơn nhỏ hơn để đối chiếu trung bình (Q14 gốc).
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,ma_phong_du_kien,hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung,thoi_diem_dong,ly_do_dong,ma_nv_dong)
VALUES(1,2,'20261202','20261203','DA_TRA',3,'THEO_DEM','THUONG',1,'20261203 11:35', 'DA_TRA_PHONG',1);
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
VALUES(6,3,'20261202','20261203',1650000,'20261202 14:00','20261203 11:35','TRUC_TIEP',1,1);
INSERT dbo.HOA_DON_PHONG(ma_chang,luc_lap,ma_nv_chot,luc_chot) VALUES(2,'20261202 14:00',3,'20261203 11:37');
INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_hoa_don_phong,dien_giai,so_luong,don_gia) VALUES(2,N'Một đêm phòng 202',1,1650000);
INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan) VALUES(6,'VD-COC-06',100000,'TIEN_MAT','20261201',3);
INSERT dbo.LICH_NGAY_LE(ngay_le,ten_dip_le,nguon_lich,ma_nv_xac_nhan,luc_xac_nhan) VALUES('20270102',N'Ngày nghỉ giả lập',N'Fixture đệ quy',4,'20261201');
-- Chặng đang ở trong ngày 12/12; trả trước kỳ Q06.
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,ma_phong_du_kien,hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
VALUES(2,1,'20261211','20261214','DANG_O',1,'THEO_DEM','THUONG',0);
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
VALUES(7,1,'20261211','20261214',1350000,'20261211 14:00','TRUC_TIEP',1);
COMMIT;
INSERT #BuocNap VALUES (881);
GO

-- Dùng chung | Seed 1745 | Sinh dữ liệu lớn trên DB benchmark. [SEED-1745]
IF (SELECT benchmark FROM #VanDap)=0 RETURN;
-- HotelBooking | Dữ liệu giả phục vụ demo và đo hiệu năng, mốc 021.
-- Chọn DB rỗng tên VanDap_Bench_<mã> đã chạy đủ lược đồ trước.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;

IF DB_NAME() NOT LIKE 'VanDap[_]Bench[_]_%'
    THROW 52400, N'Chỉ chạy trong DB thử riêng có tên VanDap_Bench_<mã>.', 1;
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
   OR OBJECT_ID(N'dbo.LUOT_GIU_PHONG', 'U') IS NULL
   OR COL_LENGTH(N'dbo.DON_DAT_PHONG', N'mien_coc_ap_dung') IS NULL
   OR NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_XU_LY_SU_CO_PHUONG_AN'
       AND is_disabled = 0 AND is_not_trusted = 0)
   OR NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LUOT_GIU_PHONG')
       AND name = N'UX_LUOT_GIU_PHONG_don_giu' AND is_disabled = 0)
    THROW 52401, N'Cần dựng đủ DDL mốc 021 (bản gộp hoặc cả hai file theo TV).', 1;
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1)
   OR EXISTS (SELECT 1 FROM sys.check_constraints WHERE is_disabled = 1 OR is_not_trusted = 1)
   OR EXISTS (SELECT 1 FROM sys.indexes WHERE is_unique = 1 AND is_disabled = 1)
    THROW 52402, N'Không sinh dữ liệu khi khóa, chỉ mục duy nhất hoặc CHECK đang tắt/chưa được xác thực.', 1;

DECLARE @SoDon int = 100000, @SoKhach int = 20000, @SoPhong int = 200, @SoGiuDangMo int = 100;
-- Thay bằng mốc cố định (ví dụ '2026-12-04T10:00:00') nếu cần tái lập đúng ngày giờ.
DECLARE @Moc datetime2(0) = CONVERT(datetime2(0),'2026-12-04T20:00:00');
DECLARE @Ngay date = CONVERT(date, @Moc);
DECLARE @NhanVien int;
IF @SoDon < 100000 OR @SoDon > 1000000
    THROW 52403, N'Số đơn phải từ 100.000 đến 1.000.000; mỗi đơn có một lượt giữ.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @LockResult int;
    EXEC @LockResult = sys.sp_getapplock @Resource = N'HotelBooking_Seed', @LockMode = 'Exclusive',
        @LockOwner = 'Transaction', @LockTimeout = 0;
    IF @LockResult < 0 THROW 52404, N'Một phiên khác đang chạy script dữ liệu mẫu.', 1;
    IF EXISTS (
        SELECT 1 FROM sys.partitions AS p JOIN sys.tables AS t ON t.object_id = p.object_id
        WHERE t.schema_id = SCHEMA_ID(N'dbo') AND p.index_id IN (0,1) AND p.rows > 0
    )
        THROW 52405, N'DB đã có dữ liệu. Dùng một DB thử rỗng khác, không chạy chồng.', 1;

    CREATE TABLE #So (n int NOT NULL PRIMARY KEY);
    ;WITH ChuSo(n) AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS D(n))
    INSERT #So(n)
    SELECT TOP (@SoDon) 1 + a.n + b.n*10 + c.n*100 + d.n*1000 + e.n*10000 + f.n*100000
    FROM ChuSo a CROSS JOIN ChuSo b CROSS JOIN ChuSo c
    CROSS JOIN ChuSo d CROSS JOIN ChuSo e CROSS JOIN ChuSo f
    ORDER BY 1;

    INSERT dbo.NHAN_VIEN(ho_ten, trang_thai) VALUES (N'Lễ tân Kiểm thử', 'HOAT_DONG');
    SET @NhanVien = CONVERT(int, SCOPE_IDENTITY());

    INSERT dbo.HANG_PHONG(ten_hang, mo_ta, trang_thai) VALUES
        (N'Standard Bay View', N'Phòng đôi tiêu chuẩn', 'MO_BAN'),
        (N'Deluxe Bay View', N'Phòng nhìn ra thành phố', 'MO_BAN'),
        (N'Luxury Corner Suite', N'Phòng có thêm giường phụ', 'MO_BAN');

    SELECT ma_hang, ROW_NUMBER() OVER (ORDER BY ma_hang) AS stt
    INTO #Hang FROM dbo.HANG_PHONG;
    INSERT dbo.PHONG(so_phong, ma_hang, trang_thai_kinh_doanh)
    SELECT CONCAT(N'Mẫu-', RIGHT(CONCAT('000', s.n), 3)), h.ma_hang, 'DANG_KINH_DOANH'
    FROM #So AS s JOIN #Hang AS h ON h.stt = CASE WHEN s.n <= 120 THEN 1 WHEN s.n <= 180 THEN 2 ELSE 3 END
    WHERE s.n <= @SoPhong;

    SELECT ma_phong, ma_hang, CONVERT(int, RIGHT(so_phong, 3)) AS stt
    INTO #Phong FROM dbo.PHONG;
-- Dùng chung | IX_Phong_stt | Tra khóa stt của bảng tạm #Phong khi sinh dữ liệu đo. [TMP-IX_Phong_stt]
    CREATE UNIQUE CLUSTERED INDEX IX_Phong_stt ON #Phong(stt);

    INSERT dbo.LICH_NGAY_LE(ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)
    SELECT DATEADD(day, x.so_ngay, @Ngay), x.ten, N'Lịch giả lập phục vụ demo', @NhanVien,
           DATEADD(minute, -7 * (@SoDon + 11), @Moc)
    FROM (VALUES (-90,N'Lễ mẫu tháng trước'), (-30,N'Lễ mẫu gần đây'), (3,N'Dịp lễ mẫu sắp tới'),
                 (60,N'Lễ mẫu cuối kỳ')) AS x(so_ngay, ten);

    INSERT dbo.BANG_GIA_PHONG(ma_hang, loai_dem, tu_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
    SELECT h.ma_hang, x.loai, CONVERT(date, DATEADD(minute,-7 * (@SoDon + 11), @Moc)),
           CHOOSE(h.stt,1350000,1650000,2450000), @NhanVien, DATEADD(minute,-7 * (@SoDon + 11), @Moc)
    FROM #Hang AS h CROSS JOIN (VALUES ('THUONG'),('LE')) AS x(loai);

    INSERT dbo.KHACH_HANG(ho_ten, so_dien_thoai, email, trang_thai)
    SELECT CONCAT(CHOOSE(1+s.n%6,N'Nguyễn',N'Trần',N'Lê',N'Phạm',N'Vũ',N'Đỗ'), N' ',
                  CHOOSE(1+(s.n/6)%6,N'An',N'Bảo',N'Chi',N'Duy',N'Hà',N'Lan'), N' (mẫu ',s.n,N')'),
           CONCAT('000',RIGHT(CONCAT('0000000',s.n),7)),
           CONCAT(N'khach',s.n,N'@example.invalid'), 'HOAT_DONG'
    FROM #So AS s WHERE s.n <= @SoKhach;

    SELECT ma_khach, CONVERT(int, RIGHT(so_dien_thoai,7)) AS stt INTO #Khach FROM dbo.KHACH_HANG;
-- Dùng chung | IX_Khach_stt | Tra khóa stt của bảng tạm #Khach khi sinh dữ liệu đo. [TMP-IX_Khach_stt]
    CREATE UNIQUE CLUSTERED INDEX IX_Khach_stt ON #Khach(stt);
    INSERT dbo.LUOT_LUU_TRU(ma_khach)
    SELECT k.ma_khach FROM #So AS s JOIN #Khach AS k ON k.stt = 1 + (s.n-1)%@SoKhach;

    SELECT ma_luot, CONVERT(int, ROW_NUMBER() OVER(ORDER BY ma_luot)) AS n INTO #Luot FROM dbo.LUOT_LUU_TRU;
-- Dùng chung | IX_Luot_n | Tra khóa n của bảng tạm #Luot khi sinh dữ liệu đo. [TMP-IX_Luot_n]
    CREATE UNIQUE CLUSTERED INDEX IX_Luot_n ON #Luot(n);

    -- Hạn giữ 30 phút. Mỗi phòng có ít nhất 1400 phút giữa các lần giữ lịch sử.
    -- 100 lượt đang mở thuộc 100 phòng khác nhau. Lượt còn lại đã hết hạn.
    SELECT l.ma_luot, p.ma_phong, p.ma_hang, l.n, m.luc_giu, ky.den, ky.di, bg.don_gia,
           CONVERT(decimal(19,0), bg.don_gia * a.so_dem * cs.phan_tram / 100) AS muc_coc
    INTO #Mau
    FROM #Luot AS l
    JOIN #Phong AS p ON p.stt = 1 + (l.n - 1) % @SoPhong
    CROSS APPLY (SELECT DATEADD(minute, CASE WHEN l.n <= @SoGiuDangMo THEN -(l.n % 15) ELSE -7*(l.n+10) END, @Moc) AS luc_giu) AS m
    CROSS APPLY (SELECT 1 + l.n % 14 AS dat_truoc, 1 + (l.n / 7) % 4 AS so_dem) AS a
    CROSS APPLY (SELECT DATEADD(day, a.dat_truoc, CONVERT(date,m.luc_giu)) AS den,
                        DATEADD(day, a.dat_truoc + a.so_dem, CONVERT(date,m.luc_giu)) AS di) AS ky
    CROSS APPLY (SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE AS ld WHERE ld.ngay_le >= ky.den AND ld.ngay_le < ky.di)
                             THEN 'LE' ELSE 'THUONG' END AS loai) AS k
    CROSS APPLY (SELECT CASE WHEN k.loai = 'LE' THEN 100 WHEN a.so_dem <= 2 OR a.dat_truoc <= 2 THEN 0 ELSE 30 END AS phan_tram) AS cs
    JOIN dbo.BANG_GIA_PHONG AS bg ON bg.ma_hang = p.ma_hang AND bg.loai_dem = k.loai;
-- Dùng chung | IX_Mau_luot | Tra khóa ma_luot của bảng tạm #Mau khi sinh dữ liệu đo. [TMP-IX_Mau_luot]
    CREATE UNIQUE CLUSTERED INDEX IX_Mau_luot ON #Mau(ma_luot);

    INSERT dbo.DON_DAT_PHONG(ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, thoi_diem_dong, ly_do_dong)
    SELECT ma_luot, ma_hang, den, di,
           CASE WHEN n <= @SoGiuDangMo THEN 'CHO_KHACH_XAC_NHAN' ELSE 'DA_HUY' END,
           CASE WHEN n > @SoGiuDangMo THEN DATEADD(minute,30,luc_giu) END,
           CASE WHEN n > @SoGiuDangMo THEN 'HET_HAN_GIU' END
    FROM #Mau;

    INSERT dbo.LUOT_GIU_PHONG(ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, don_gia_dem_da_bao,
        muc_coc_da_bao, gio_dong_som, ly_do_ket_thuc)
    SELECT d.ma_don, m.ma_phong, m.den, m.di, @NhanVien, m.luc_giu, m.don_gia, m.muc_coc,
           NULL,
           CASE WHEN m.n > @SoGiuDangMo THEN 'HET_HAN_GIU' END
    FROM #Mau AS m JOIN dbo.v3_DON_DAT_PHONG AS d ON d.ma_luot = m.ma_luot;

    IF (SELECT COUNT_BIG(*) FROM dbo.v3_DON_DAT_PHONG) <> @SoDon
       OR (SELECT COUNT_BIG(*) FROM dbo.v3_LUOT_GIU_PHONG) <> @SoDon
       OR (SELECT COUNT_BIG(*) FROM dbo.v3_LUOT_GIU_PHONG WHERE luc_ket_thuc IS NULL AND luc_giu <= @Moc AND luc_het_han > @Moc) <> @SoGiuDangMo
       OR EXISTS (
          SELECT 1 FROM dbo.v3_LUOT_GIU_PHONG AS g JOIN dbo.v3_DON_DAT_PHONG AS d ON d.ma_don = g.ma_don
          JOIN dbo.PHONG AS p ON p.ma_phong = g.ma_phong
          WHERE p.ma_hang <> d.ma_hang OR g.ngay_den_giu <> d.ngay_den OR g.ngay_di_giu <> d.ngay_di
             OR g.muc_coc_da_bao <> CASE
                 WHEN EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE AS l WHERE l.ngay_le >= d.ngay_den AND l.ngay_le < d.ngay_di)
                      THEN g.tong_gia_da_bao
                 WHEN DATEDIFF(day,d.ngay_den,d.ngay_di) <= 2 OR DATEDIFF(day,CONVERT(date,g.luc_giu),d.ngay_den) <= 2 THEN 0
                 ELSE g.tong_gia_da_bao * 0.30 END
       )
        THROW 52406, N'Sai số dòng, dữ liệu liên kết hoặc mức cọc. Hủy toàn bộ lần sinh.', 1;

    COMMIT TRANSACTION;
    SELECT @Moc AS moc_gio_khach_san, @SoDon AS don_dat_phong, @SoDon AS luot_giu_phong,
           @SoKhach AS khach_hang, @SoPhong AS phong, @SoGiuDangMo AS luot_giu_con_hieu_luc_tai_moc;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
INSERT #BuocNap VALUES (912);
GO
-- TV2 | Kiểm tra cùng đơn | Xác nhận phải thuộc đơn của nguồn phương án trước khi bàn giao sang 003.
IF EXISTS (
    SELECT 1 FROM dbo.XAC_NHAN_DON AS x
    JOIN dbo.v3_PHUONG_AN_DOI_PHONG AS p ON p.ma_phuong_an=x.ma_phuong_an
    LEFT JOIN dbo.YEU_CAU_THAY_DOI AS y ON y.ma_yeu_cau_doi=p.ma_yeu_cau_doi
    WHERE x.ma_don<>COALESCE(p.ma_don_truc_tiep,y.ma_don)
)
    THROW 53925,N'Xác nhận và phương án khác đơn. Dừng nạp.',1;
IF (SELECT COUNT(*) FROM #BuocNap) <> CASE WHEN (SELECT benchmark FROM #VanDap)=1 THEN 1 ELSE 5 END
    THROW 53924,N'Nạp chưa đủ các phần dữ liệu. Dựng lại trên DB QA mới.',1;
EXEC sys.sp_updateextendedproperty @name=N'VanDap.002', @value=N'Da nap';
GO