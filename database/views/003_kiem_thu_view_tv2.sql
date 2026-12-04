-- Chỉ chạy sau khi dựng DDL, nạp fixture TV2 và cài hai script view/quyền.
SET NOCOUNT ON;
IF DB_NAME() NOT LIKE N'HotelBooking[_]TV2[_]%'
    THROW 52510, N'Chỉ chạy kiểm thử trên DB HotelBooking_TV2_*. ', 1;
IF (SELECT COUNT(*) FROM dbo.DON_DAT_PHONG) <> 18
    THROW 52511, N'Cần bộ fixture TV2 gồm 18 đơn.', 1;
IF (SELECT COUNT(*) FROM dbo.v_TV2_DonVaXacNhan) <> 18
   OR NOT EXISTS (SELECT 1 FROM dbo.v_TV2_DonVaXacNhan WHERE ma_don = 5 AND lan_xac_nhan = 2 AND gio_check_in_thong_bao = '2026-12-04T15:00:00')
   OR NOT EXISTS (SELECT 1 FROM dbo.v_TV2_DonVaXacNhan WHERE ma_don = 1 AND ma_xac_nhan IS NULL)
    THROW 52512, N'View đơn không giữ đủ đơn hoặc lấy sai phiên bản xác nhận.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_don = 9 AND ma_chang = 5 AND so_phong = N'A108')
   OR EXISTS (SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_don = 9 AND so_phong = N'A107')
   OR EXISTS (SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_don = 14)
    THROW 52513, N'View phòng đang ở sai phòng sau chuyển gói hoặc vẫn hiện đơn đã trả.', 1;
IF (SELECT COUNT(*) FROM dbo.v_TV2_LienHeGanNhat) <> 18
   OR NOT EXISTS (SELECT 1 FROM dbo.v_TV2_LienHeGanNhat WHERE ma_don = 1 AND ma_lien_he IS NULL)
   OR NOT EXISTS (SELECT 1 FROM dbo.v_TV2_LienHeGanNhat WHERE ma_don = 4 AND ma_phuong_an = 2 AND ket_qua = 'BAO_GIA')
   OR NOT EXISTS (SELECT 1 FROM dbo.v_TV2_LienHeGanNhat WHERE ma_don = 6 AND ket_qua = 'BAO_GIA' AND thoi_diem_lien_he = '2026-12-04T20:01:00')
    THROW 52514, N'View liên hệ chọn sai nguồn, sai lần mới nhất hoặc mất đơn chưa liên hệ.', 1;
IF (SELECT COUNT(*) FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.v_TV2_BuongPhong_PhongDangO')) <> 2
   OR EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.v_TV2_BuongPhong_PhongDangO') AND name NOT IN (N'ma_phong', N'so_phong'))
    THROW 52515, N'View buồng phòng chỉ được có hai cột phòng.', 1;
IF DATABASE_PRINCIPAL_ID(N'ut_TV2_BuongPhong_ViewOnly') IS NOT NULL
    THROW 52516, N'Tên user thử đã tồn tại; dừng để không sửa user có sẵn.', 1;

DECLARE @DangGiaLap bit = 0;
DECLARE @DaChanKhach bit = 0, @DaChanViewNoiBo bit = 0;
BEGIN TRY
    BEGIN TRANSACTION;
    CREATE USER [ut_TV2_BuongPhong_ViewOnly] WITHOUT LOGIN;
    ALTER ROLE [rl_TV2_BuongPhong_XemPhongDangO] ADD MEMBER [ut_TV2_BuongPhong_ViewOnly];
    EXECUTE AS USER = 'ut_TV2_BuongPhong_ViewOnly';
    SET @DangGiaLap = 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.v_TV2_BuongPhong_PhongDangO WHERE so_phong = N'A108')
       OR EXISTS (SELECT 1 FROM dbo.v_TV2_BuongPhong_PhongDangO WHERE so_phong = N'A107')
        THROW 52517, N'User thử không đọc được phòng đúng hoặc thấy phòng cũ.', 1;

    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT TOP (1) so_dien_thoai FROM dbo.KHACH_HANG;';
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() <> 229 THROW;
        SET @DaChanKhach = 1;
    END CATCH;
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT TOP (1) ten_khach FROM dbo.v_TV2_PhongDangO;';
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() <> 229 THROW;
        SET @DaChanViewNoiBo = 1;
    END CATCH;
    IF @DaChanKhach <> 1 OR @DaChanViewNoiBo <> 1
        THROW 52519, N'User thử đọc được thông tin khách ở đối tượng nội bộ.', 1;
    IF HAS_PERMS_BY_NAME(N'dbo.v_TV2_BuongPhong_PhongDangO', N'OBJECT', N'UPDATE') <> 0
        THROW 52520, N'User thử không được có quyền ghi vào view.', 1;

    REVERT;
    SET @DangGiaLap = 0;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @DangGiaLap = 1 REVERT;
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
PRINT N'PASS: 4 view nghiệp vụ và quyền đọc giới hạn của buồng phòng.';
