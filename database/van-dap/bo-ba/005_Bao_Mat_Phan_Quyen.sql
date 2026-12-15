-- 005 | Phân quyền: chạy sau 001/002/003, trên DB vấn đáp fixture.
-- Ba tài khoản dùng thử chỉ tồn tại trong transaction; cuối file ROLLBACK.
IF DB_NAME() NOT LIKE N'VanDap[_]Fixture[_]%' OR @@TRANCOUNT <> 0
    THROW 53800,N'Chọn DB fixture đã chạy 001/002/003, không mở sẵn giao dịch.',1;
IF DATABASE_PRINCIPAL_ID(N'vd_buong_phong') IS NULL
   OR DATABASE_PRINCIPAL_ID(N'vd_thu_ngan') IS NULL
   OR DATABASE_PRINCIPAL_ID(N'vd_van_hanh') IS NULL
    THROW 53801,N'Chưa có đủ 3 role của file 003.',1;
IF DATABASE_PRINCIPAL_ID(N'kt_buong_phong') IS NOT NULL
   OR DATABASE_PRINCIPAL_ID(N'kt_thu_ngan') IS NOT NULL
   OR DATABASE_PRINCIPAL_ID(N'kt_van_hanh') IS NOT NULL
    THROW 53802,N'Đã có tài khoản trùng tên; không thay đổi gì.',1;

SET XACT_ABORT OFF; -- Bắt lỗi quyền 229 có chủ đích rồi tiếp tục kiểm thử.
DECLARE @DangDongVai bit=0, @SoDong int, @BiChan bit=0;
BEGIN TRY
    BEGIN TRAN;
    CREATE USER kt_buong_phong WITHOUT LOGIN;
    CREATE USER kt_thu_ngan WITHOUT LOGIN;
    CREATE USER kt_van_hanh WITHOUT LOGIN;
    ALTER ROLE vd_buong_phong ADD MEMBER kt_buong_phong;
    ALTER ROLE vd_thu_ngan ADD MEMBER kt_thu_ngan;
    ALTER ROLE vd_van_hanh ADD MEMBER kt_van_hanh;

    -- BUỒNG PHÒNG: thấy mã/số phòng; không đọc bảng khách.
    EXECUTE AS USER='kt_buong_phong';
    SET @DangDongVai=1;
    SELECT @SoDong=COUNT(*) FROM dbo.v_TV2_BuongPhong_PhongDangO;
    BEGIN TRY
        -- Dynamic batch chỉ để bắt lỗi 229; không nối dữ liệu nhập.
        EXEC sys.sp_executesql N'SELECT TOP(0) * FROM dbo.KHACH_HANG;';
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>229 THROW;
        SET @BiChan=1;
    END CATCH;
    REVERT;
    SET @DangDongVai=0;
    IF @BiChan=0 THROW 53803,N'Buồng phòng đọc được bảng khách ngoài quyền.',1;
    SELECT N'Buồng phòng: đọc view được, đọc bảng khách bị chặn (229)' AS ket_qua,@SoDong AS so_dong_view;

    -- THU NGÂN: đọc bảng kê; không sửa trực tiếp hóa đơn.
    EXECUTE AS USER='kt_thu_ngan';
    SET @DangDongVai=1;
    SELECT @SoDong=COUNT(*) FROM dbo.v_TV4_BangKeHoaDonPhong;
    IF COALESCE(HAS_PERMS_BY_NAME(N'dbo.HOA_DON_PHONG',N'OBJECT',N'UPDATE'),0)=1
        THROW 53804,N'Thu ngân được sửa bảng hóa đơn trực tiếp.',1;
    REVERT;
    SET @DangDongVai=0;
    SELECT N'Thu ngân: đọc view bảng kê được, không có UPDATE bảng gốc' AS ket_qua,@SoDong AS so_dong_view;

    -- VẬN HÀNH: đọc phiếu dọn; không được đọc bảng kê tiền.
    EXECUTE AS USER='kt_van_hanh';
    SET @DangDongVai=1;
    SELECT @SoDong=COUNT(*) FROM dbo.v_TV3_PhieuDon;
    IF COALESCE(HAS_PERMS_BY_NAME(N'dbo.v_TV4_BangKeHoaDonPhong',N'OBJECT',N'SELECT'),0)=1
        THROW 53805,N'Vận hành xem được bảng kê ngoài quyền.',1;
    REVERT;
    SET @DangDongVai=0;
    SELECT N'Vận hành: đọc view phiếu dọn được, không xem được bảng kê' AS ket_qua,@SoDong AS so_dong_view;

    -- THU HỒI: tạm bỏ đúng một quyền trực tiếp, rồi cấp lại.
    REVOKE SELECT ON OBJECT::dbo.v_TV2_BuongPhong_PhongDangO FROM vd_buong_phong;
    SET @BiChan=0;
    EXECUTE AS USER='kt_buong_phong';
    SET @DangDongVai=1;
    BEGIN TRY
        EXEC sys.sp_executesql N'SELECT COUNT(*) FROM dbo.v_TV2_BuongPhong_PhongDangO;';
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>229 THROW;
        SET @BiChan=1;
    END CATCH;
    REVERT;
    SET @DangDongVai=0;
    IF @BiChan=0 THROW 53806,N'REVOKE chưa chặn quyền như mong đợi.',1;
    GRANT SELECT ON OBJECT::dbo.v_TV2_BuongPhong_PhongDangO TO vd_buong_phong;
    EXECUTE AS USER='kt_buong_phong';
    SET @DangDongVai=1;
    SELECT @SoDong=COUNT(*) FROM dbo.v_TV2_BuongPhong_PhongDangO;
    REVERT;
    SET @DangDongVai=0;
    SELECT N'REVOKE: bị chặn (229); GRANT lại: đọc được' AS ket_qua,@SoDong AS so_dong_view;
    ROLLBACK;
END TRY
BEGIN CATCH
    IF @DangDongVai=1 REVERT;
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
