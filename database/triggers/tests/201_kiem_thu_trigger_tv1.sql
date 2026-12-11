-- Chạy TỪNG khối T01..T06 trong cửa sổ riêng; INSERT thử và rollback.
-- Identity có thể nhảy số. Cần fixture74 dòng đã nạp, không chạy lại seed.
-- T01 theo đơn hợp lệ: 1 dòng đơn1 trước, 0 còn lưu.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Sai DB lab.', 1;
IF @@TRANCOUNT <> 0
    THROW 51010, N'Dùng cửa sổ riêng không có giao dịch mở.', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id=OBJECT_ID(N'dbo.PHAN_HOI') AND name=N'ma_phan_hoi'
      AND (is_identity=1 OR default_object_id<>0)
)
    THROW 51011, N'Cần kiểm cách sinh ma_phan_hoi trước khi thử.', 1;
DECLARE @NoiDung nvarchar(100)=N'TEST_BR39_'+CONVERT(nvarchar(36),NEWID());
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.PHAN_HOI (ma_luot,ma_don,noi_dung,luc_gui,trang_thai)
    VALUES (NULL,1,@NoiDung,SYSDATETIME(),'MOI_GUI');
    SELECT ma_luot,ma_don,noi_dung,trang_thai
    FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung;
    ROLLBACK TRANSACTION;
    SELECT COUNT(*) AS so_dong_con_luu FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
-- T02 đơn2 chưa trả: phải đúng51001 và0 còn lưu; NULL/lỗi khác chưa đạt.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Sai DB lab.', 1;
IF @@TRANCOUNT <> 0
    THROW 51010, N'Dùng cửa sổ riêng không có giao dịch mở.', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id=OBJECT_ID(N'dbo.PHAN_HOI') AND name=N'ma_phan_hoi'
      AND (is_identity=1 OR default_object_id<>0)
)
    THROW 51011, N'Cần kiểm cách sinh ma_phan_hoi trước khi thử.', 1;
DECLARE @NoiDung nvarchar(100)=N'TEST_BR39_'+CONVERT(nvarchar(36),NEWID()),
        @MaLoi int=NULL,@ThongBao nvarchar(4000)=NULL;
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.PHAN_HOI (ma_luot,ma_don,noi_dung,luc_gui,trang_thai)
    VALUES (NULL,2,@NoiDung,SYSDATETIME(),'MOI_GUI');
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    SELECT @MaLoi=ERROR_NUMBER(),@ThongBao=ERROR_MESSAGE();
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
END CATCH;
SELECT @MaLoi AS ma_loi,@ThongBao AS thong_bao,
       (SELECT COUNT(*) FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung) AS so_dong_con_luu;
GO
-- T03 lượt1 hợp lệ: 1 dòng lượt1 trước, 0 còn lưu.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Sai DB lab.', 1;
IF @@TRANCOUNT <> 0
    THROW 51010, N'Dùng cửa sổ riêng không có giao dịch mở.', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id=OBJECT_ID(N'dbo.PHAN_HOI') AND name=N'ma_phan_hoi'
      AND (is_identity=1 OR default_object_id<>0)
)
    THROW 51011, N'Cần kiểm cách sinh ma_phan_hoi trước khi thử.', 1;
DECLARE @NoiDung nvarchar(100)=N'TEST_BR39_'+CONVERT(nvarchar(36),NEWID());
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.PHAN_HOI (ma_luot,ma_don,noi_dung,luc_gui,trang_thai)
    VALUES (1,NULL,@NoiDung,SYSDATETIME(),'MOI_GUI');
    SELECT ma_luot,ma_don,noi_dung,trang_thai
    FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung;
    ROLLBACK TRANSACTION;
    SELECT COUNT(*) AS so_dong_con_luu FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
-- T04 lượt2 chưa hoàn tất: phải đúng51002 và0 còn lưu.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Sai DB lab.', 1;
IF @@TRANCOUNT <> 0
    THROW 51010, N'Dùng cửa sổ riêng không có giao dịch mở.', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id=OBJECT_ID(N'dbo.PHAN_HOI') AND name=N'ma_phan_hoi'
      AND (is_identity=1 OR default_object_id<>0)
)
    THROW 51011, N'Cần kiểm cách sinh ma_phan_hoi trước khi thử.', 1;
DECLARE @NoiDung nvarchar(100)=N'TEST_BR39_'+CONVERT(nvarchar(36),NEWID()),
        @MaLoi int=NULL,@ThongBao nvarchar(4000)=NULL;
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.PHAN_HOI (ma_luot,ma_don,noi_dung,luc_gui,trang_thai)
    VALUES (2,NULL,@NoiDung,SYSDATETIME(),'MOI_GUI');
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    SELECT @MaLoi=ERROR_NUMBER(),@ThongBao=ERROR_MESSAGE();
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
END CATCH;
SELECT @MaLoi AS ma_loi,@ThongBao AS thong_bao,
       (SELECT COUNT(*) FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung) AS so_dong_con_luu;
GO
-- T05 audit dương: trước1/1, sau0/0.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Sai DB lab.', 1;
IF @@TRANCOUNT <> 0
    THROW 51010, N'Dùng cửa sổ riêng không có giao dịch mở.', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id=OBJECT_ID(N'dbo.PHAN_HOI') AND name=N'ma_phan_hoi'
      AND (is_identity=1 OR default_object_id<>0)
)
    THROW 51011, N'Cần kiểm cách sinh ma_phan_hoi trước khi thử.', 1;
IF (
 SELECT COUNT(*) FROM sys.triggers
 WHERE parent_id=OBJECT_ID(N'dbo.PHAN_HOI') AND is_disabled=0 AND is_instead_of_trigger=0
 AND name IN (N'trg_TV1_PhanHoiSauTraPhong',N'trg_TV1_NhatKyThemPhanHoi')
)<>2
 THROW 51012,N'Cần đủ hai trigger đang bật trên PHAN_HOI.',1;
DECLARE @NoiDung nvarchar(100)=N'TEST_AUDIT_'+CONVERT(nvarchar(36),NEWID()),
        @KhoaPhanHoi nvarchar(500);
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.PHAN_HOI (ma_luot,ma_don,noi_dung,luc_gui,trang_thai)
    VALUES (NULL,1,@NoiDung,SYSDATETIME(),'MOI_GUI');
    SELECT @KhoaPhanHoi=CONVERT(nvarchar(500),ma_phan_hoi)
    FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung;
    SELECT (SELECT COUNT(*) FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung) AS so_phan_hoi,
           (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN
            WHERE doi_tuong=N'dbo.PHAN_HOI' AND hanh_dong='INSERT'
              AND khoa_ban_ghi=@KhoaPhanHoi) AS so_audit;
    ROLLBACK TRANSACTION;
    SELECT (SELECT COUNT(*) FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung) AS so_phan_hoi_con_luu,
           (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN
            WHERE doi_tuong=N'dbo.PHAN_HOI' AND hanh_dong='INSERT'
              AND khoa_ban_ghi=@KhoaPhanHoi) AS so_audit_con_luu;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
-- T06 audit âm: đúng51001/0/0. Không chạy đồng thời phiên khác thêm phản hồi.
-- Chỉ chứng minh hậu trạng thái; không chứng minh audit chạy trước BR39.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Sai DB lab.', 1;
IF @@TRANCOUNT <> 0
    THROW 51010, N'Dùng cửa sổ riêng không có giao dịch mở.', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id=OBJECT_ID(N'dbo.PHAN_HOI') AND name=N'ma_phan_hoi'
      AND (is_identity=1 OR default_object_id<>0)
)
    THROW 51011, N'Cần kiểm cách sinh ma_phan_hoi trước khi thử.', 1;
IF (
 SELECT COUNT(*) FROM sys.triggers
 WHERE parent_id=OBJECT_ID(N'dbo.PHAN_HOI') AND is_disabled=0 AND is_instead_of_trigger=0
 AND name IN (N'trg_TV1_PhanHoiSauTraPhong',N'trg_TV1_NhatKyThemPhanHoi')
)<>2
 THROW 51012,N'Cần đủ hai trigger đang bật trên PHAN_HOI.',1;
DECLARE @NoiDung nvarchar(100)=N'TEST_AUDIT_'+CONVERT(nvarchar(36),NEWID()),
        @AuditMoc decimal(38,0),@MaLoi int=NULL,@ThongBao nvarchar(4000)=NULL;
SELECT @AuditMoc=COALESCE(MAX(ma_nhat_ky),0)
FROM dbo.NHAT_KY_KIEM_TOAN
WHERE doi_tuong=N'dbo.PHAN_HOI' AND hanh_dong='INSERT'
  AND tai_khoan_thuc_hien=ORIGINAL_LOGIN();
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.PHAN_HOI (ma_luot,ma_don,noi_dung,luc_gui,trang_thai)
    VALUES (NULL,2,@NoiDung,SYSDATETIME(),'MOI_GUI');
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    SELECT @MaLoi=ERROR_NUMBER(),@ThongBao=ERROR_MESSAGE();
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
END CATCH;
SELECT @MaLoi AS ma_loi,@ThongBao AS thong_bao,
       (SELECT COUNT(*) FROM dbo.PHAN_HOI WHERE noi_dung=@NoiDung) AS so_phan_hoi_con_luu,
       (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN
        WHERE ma_nhat_ky>@AuditMoc AND doi_tuong=N'dbo.PHAN_HOI' AND hanh_dong='INSERT'
          AND tai_khoan_thuc_hien=ORIGINAL_LOGIN()) AS so_audit_moi_con_luu;
GO
