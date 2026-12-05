-- Sau fixture 001 của PR #18. Dùng đơn 18 riêng để diễn lại luồng và đối chiếu audit.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE N'HotelBooking[_]TV2[_]Proc[_]%'
    THROW 53980,N'Chọn CSDL thử trước khi chạy.',1;
IF NOT EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=18 AND trang_thai='CHO_XEP')
    THROW 53980,N'Cần đơn 18 chưa xử lý từ fixture.',1;

DECLARE @Giu int, @Gio datetime2(0), @Moc datetime2(0),
        @DinhNghia nvarchar(max)=OBJECT_DEFINITION(OBJECT_ID(N'dbo.usp_TV2_CheckInTrucTiep'));

BEGIN TRY
    EXEC dbo.usp_TV2_GiuPhong 18,10,1;
    SELECT @Giu=ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=18 AND ma_phong=10 AND muc_coc_da_bao=0;
    IF @Giu IS NULL THROW 53981,N'Không có lượt giữ hợp lệ.',1;
    UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y=luc_giu WHERE ma_giu=@Giu;
    UPDATE dbo.DON_DAT_PHONG SET trang_thai='CHO_LE_TAN_XAC_NHAN' WHERE ma_don=18;
    SELECT @Gio=DATEADD(hour,14,CONVERT(datetime2(0),ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don=18;
    EXEC dbo.usp_TV2_XacNhanDonLanDau 18,@Giu,1,@Gio;

    -- Giữ nguyên thân PR #18 và chỉ thay nguồn thời gian trong bản sao thử.
    SET @Moc=DATEADD(minute,5,@Gio);
    IF EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=18 AND luc_xac_nhan>@Moc)
        SELECT @Moc=DATEADD(second,1,luc_xac_nhan) FROM dbo.XAC_NHAN_DON WHERE ma_don=18;
    SET @DinhNghia=REPLACE(@DinhNghia,N'PROCEDURE dbo.usp_TV2_CheckInTrucTiep',
        N'PROCEDURE dbo.usp_TV2_CheckInTrucTiep_TriggerTestClock');
    SET @DinhNghia=REPLACE(@DinhNghia,
        N'CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7))',
        N'CONVERT(datetime2(7),SESSION_CONTEXT(N''tv2_trigger_test_clock''))');
    IF @DinhNghia IS NULL OR CHARINDEX(N'PROCEDURE dbo.usp_TV2_CheckInTrucTiep_TriggerTestClock',@DinhNghia)=0
        OR CHARINDEX(N'SYSDATETIMEOFFSET()',@DinhNghia)>0
        THROW 53981,N'Không tạo được bản sao đồng hồ thử.',1;
    EXEC sys.sp_executesql @DinhNghia;
    EXEC sys.sp_set_session_context @key=N'tv2_trigger_test_clock',@value=@Moc;
    EXEC dbo.usp_TV2_CheckInTrucTiep_TriggerTestClock 18,1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.DON_DAT_PHONG AS d
        JOIN dbo.XAC_NHAN_DON AS x ON x.ma_don=d.ma_don
        JOIN dbo.LUOT_GIU_PHONG AS g ON g.ma_don=x.ma_don AND g.ma_giu=x.ma_giu
        JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don=d.ma_don
        WHERE d.ma_don=18 AND d.trang_thai='DANG_O' AND d.ty_le_coc_ap_dung=0
          AND x.lan_xac_nhan=1 AND g.ma_giu=@Giu AND g.ly_do_ket_thuc='XAC_NHAN_DAT'
          AND x.tong_gia_chot=g.tong_gia_da_bao AND x.muc_coc_chot=g.muc_coc_da_bao
          AND c.hinh_thuc_bat_dau='TRUC_TIEP' AND c.gio_vao_thuc_te=@Moc AND c.ma_phong=10
    ) OR (SELECT COUNT(*) FROM dbo.XAC_NHAN_DON WHERE ma_don=18)<>1
        THROW 53981,N'Luồng tích hợp không giữ đúng dữ liệu xác nhận và chặng.',1;

    IF (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND khoa_ban_ghi=N'18')<>4
       OR EXISTS
       (
           SELECT cu,moi FROM (VALUES ('CHO_XEP','CHO_KHACH_XAC_NHAN'),
               ('CHO_KHACH_XAC_NHAN','CHO_LE_TAN_XAC_NHAN'),('CHO_LE_TAN_XAC_NHAN','DA_XAC_NHAN'),
               ('DA_XAC_NHAN','DANG_O')) AS t(cu,moi)
           EXCEPT
           SELECT JSON_VALUE(truoc_thay_doi,'$.trang_thai'),JSON_VALUE(sau_thay_doi,'$.trang_thai')
           FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND khoa_ban_ghi=N'18'
       ) THROW 53981,N'Luồng tích hợp thiếu hoặc sai log trạng thái.',1;

    DROP PROCEDURE dbo.usp_TV2_CheckInTrucTiep_TriggerTestClock;
    EXEC sys.sp_set_session_context @key=N'tv2_trigger_test_clock', @value=NULL;
    SELECT 'I01' AS ca, N'Đơn 18, giữ + xác nhận giờ thật, check-in đồng hồ thử' AS dau_vao,
           N'Đang ở, một xác nhận khớp lượt, bốn log đúng cặp trạng thái' AS mong_doi,
           CONCAT(N'DANG_O; 1 xác nhận; 4 log; check-in tại ',CONVERT(char(19),@Moc,126)) AS thuc_te,
           'PASS' AS ket_qua;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    DROP PROCEDURE IF EXISTS dbo.usp_TV2_CheckInTrucTiep_TriggerTestClock;
    EXEC sys.sp_set_session_context @key=N'tv2_trigger_test_clock', @value=NULL;
    SELECT 'I01' AS ca, CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()) AS thuc_te, 'FAIL' AS ket_qua;
    THROW;
END CATCH;
