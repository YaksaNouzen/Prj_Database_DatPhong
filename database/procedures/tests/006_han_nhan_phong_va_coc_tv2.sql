-- Chay sau fixture 001 tren CSDL thu moi; khong chay sau 002.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE N'HotelBooking[_]TV2[_]Proc[_]%' OR EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON)
    THROW 53900, N'Cần CSDL thử mới đã nạp fixture 001.', 1;

DECLARE @Den date = (SELECT ngay_den FROM dbo.DON_DAT_PHONG WHERE ma_don=19),
        @Giu int, @Gio datetime2(0), @Luc datetime2(0),
        @Truoc1 date, @Truoc2 date, @Truoc3 date;
SET @Truoc1=DATEADD(day,-1,@Den);
SET @Truoc2=DATEADD(day,-2,@Den);
SET @Truoc3=DATEADD(day,-3,@Den);
SET @Gio=DATEADD(hour,14,CONVERT(datetime2(0),@Den));

-- Thiếu căn cứ, hoặc ngày sau lúc giữ, không tự miễn.
BEGIN TRY
    EXEC dbo.usp_TV2_GiuPhong 19,13,1;
    THROW 53901, N'Phải yêu cầu đối chiếu ngày gửi.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER()<>53007 OR @@TRANCOUNT<>0 THROW;
END CATCH;
BEGIN TRY
    EXEC dbo.usp_TV2_GiuPhong 19,13,1,@NgayGuiYeuCauDaXacMinh=@Den;
    THROW 53901, N'Phải từ chối ngày gửi tương lai.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER()<>53007 OR @@TRANCOUNT<>0 THROW;
END CATCH;
IF EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=19)
    THROW 53901, N'Không được ghi lượt giữ khi ngày gửi sai hoặc thiếu.', 1;
PRINT 'COC-01 PASS: missing and future date';

INSERT dbo.DON_DAT_PHONG (ma_luot,ma_hang,ngay_den,ngay_di,trang_thai)
SELECT ma_luot,ma_hang,ngay_den,ngay_di,'CHO_XEP' FROM dbo.DON_DAT_PHONG WHERE ma_don=19;
DECLARE @Don30 int=CONVERT(int,SCOPE_IDENTITY());
EXEC dbo.usp_TV2_GiuPhong @Don30,11,1,@NgayGuiYeuCauDaXacMinh=@Truoc3;
IF NOT EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@Don30 AND muc_coc_da_bao=540000)
    THROW 53901, N'Gửi trước ba ngày phải báo 30%.', 1;
PRINT 'COC-02 PASS: three days before, 30%';

EXEC dbo.usp_TV2_GiuPhong 19,13,1,@NgayGuiYeuCauDaXacMinh=@Truoc2;
SELECT @Giu=ma_giu,@Luc=luc_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=19 AND muc_coc_da_bao=0;
IF @Giu IS NULL THROW 53901, N'Gửi trước hai ngày, đơn thường phải báo 0%.', 1;
UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y=@Luc WHERE ma_giu=@Giu;
UPDATE dbo.DON_DAT_PHONG SET trang_thai='CHO_LE_TAN_XAC_NHAN' WHERE ma_don=19;
BEGIN TRY
    EXEC dbo.usp_TV2_XacNhanDonLanDau 19,@Giu,1,@Gio,@Truoc3;
    THROW 53901, N'Không được xác nhận khác mức đã báo.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER()<>53023 OR @@TRANCOUNT<>0 THROW;
END CATCH;
EXEC dbo.usp_TV2_XacNhanDonLanDau 19,@Giu,1,@Gio,@Truoc2;
IF NOT EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON x JOIN dbo.DON_DAT_PHONG d ON d.ma_don=x.ma_don
               WHERE d.ma_don=19 AND d.mien_coc_ap_dung=1 AND d.ty_le_coc_ap_dung=0 AND x.muc_coc_chot=0)
    THROW 53901, N'Bản xác nhận không chốt đúng mức 0%.', 1;
PRINT 'COC-03 PASS: two days before, 0%; mismatch refused';

-- Cho du lieu check-in doc lap voi gio chay. Chi ban sao thu thay dong ho;
-- thu tuc that khong co tham so gio hay SESSION_CONTEXT.
SET @Den=(SELECT ngay_den FROM dbo.DON_DAT_PHONG WHERE ma_don=1);
SET @Gio=DATEADD(hour,14,CONVERT(datetime2(0),@Den));
EXEC dbo.usp_TV2_GiuPhong 1,1,1;
SELECT @Giu=ma_giu,@Luc=luc_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=1;
UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y=@Luc WHERE ma_giu=@Giu;
UPDATE dbo.DON_DAT_PHONG SET trang_thai='CHO_LE_TAN_XAC_NHAN' WHERE ma_don=1;
EXEC dbo.usp_TV2_XacNhanDonLanDau 1,@Giu,1,@Gio;
-- Đưa mốc xác nhận fixture về 13:00 nếu test được khởi động sau 14:00.
SET @Luc=DATEADD(hour,-1,@Gio);
UPDATE dbo.LUOT_GIU_PHONG SET luc_giu=@Luc,luc_khach_dong_y=@Luc,luc_ket_thuc=@Luc WHERE ma_giu=@Giu;
UPDATE dbo.XAC_NHAN_DON SET luc_xac_nhan=@Luc WHERE ma_don=1;
DELETE dbo.LICH_SU_LIEN_HE WHERE ma_don=1;
DECLARE @DinhNghia nvarchar(max)=OBJECT_DEFINITION(OBJECT_ID(N'dbo.usp_TV2_CheckInTrucTiep'));
SET @DinhNghia=REPLACE(@DinhNghia,N'PROCEDURE dbo.usp_TV2_CheckInTrucTiep',N'PROCEDURE dbo.usp_TV2_CheckInTrucTiep_TestClock');
SET @DinhNghia=REPLACE(@DinhNghia,N'CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7))',
                     N'CONVERT(datetime2(7),SESSION_CONTEXT(N''tv2_test_clock''))');
IF @DinhNghia IS NULL OR CHARINDEX(N'PROCEDURE dbo.usp_TV2_CheckInTrucTiep_TestClock',@DinhNghia)=0
   OR CHARINDEX(N'SYSDATETIMEOFFSET()',@DinhNghia)>0
    THROW 53901, N'Không xác minh được bản sao đồng hồ thử.', 1;
EXEC sys.sp_executesql @DinhNghia;

BEGIN TRY
    DECLARE @Moc datetime2(0)=DATEADD(hour,6,@Gio);
    EXEC sys.sp_set_session_context @key=N'tv2_test_clock',@value=@Moc;
    EXEC dbo.usp_TV2_CheckInTrucTiep_TestClock 1,1;
    IF NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=1 AND gio_vao_thuc_te=@Moc)
        THROW 53901, N'Đúng sáu giờ phải nhận dù chưa có liên lạc.', 1;
    DELETE dbo.CHANG_LUU_TRU WHERE ma_don=1;
    UPDATE dbo.DON_DAT_PHONG SET trang_thai='DA_XAC_NHAN' WHERE ma_don=1;
    PRINT 'CI-01 PASS: exactly +6h, no contact';

    DECLARE @LienHe datetime2(0)=DATEADD(hour,4,@Gio);
    INSERT dbo.LICH_SU_LIEN_HE (ma_don,ma_le_tan,thoi_diem_lien_he,kenh_lien_he,ket_qua)
    VALUES (1,1,@LienHe,'DIEN_THOAI','BAO_GIA');
    SET @Moc=DATEADD(second,-1,DATEADD(hour,12,@Gio));
    EXEC sys.sp_set_session_context @key=N'tv2_test_clock',@value=@Moc;
    EXEC dbo.usp_TV2_CheckInTrucTiep_TestClock 1,1;
    IF NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=1 AND gio_vao_thuc_te=@Moc)
        THROW 53901, N'Còn một giây và không hẹn vẫn được nhận.', 1;
    DELETE dbo.CHANG_LUU_TRU WHERE ma_don=1;
    UPDATE dbo.DON_DAT_PHONG SET trang_thai='DA_XAC_NHAN' WHERE ma_don=1;
    PRINT 'CI-02 PASS: +11:59:59, quote only';

    SET @Moc=DATEADD(hour,12,@Gio);
    EXEC sys.sp_set_session_context @key=N'tv2_test_clock',@value=@Moc;
    BEGIN TRY
        EXEC dbo.usp_TV2_CheckInTrucTiep_TestClock 1,1;
        THROW 53901, N'Đúng 12 giờ phải chặn.', 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>53035 OR @@TRANCOUNT<>0 THROW;
    END CATCH;
    PRINT 'CI-03 PASS: exactly +12h, refused';

    SET @Moc=DATEADD(hour,7,@Gio);
    EXEC sys.sp_set_session_context @key=N'tv2_test_clock',@value=@Moc;
    UPDATE dbo.DON_DAT_PHONG SET trang_thai='NO_SHOW',thoi_diem_dong=@Moc,ly_do_dong='NO_SHOW',ma_nv_dong=1 WHERE ma_don=1;
    BEGIN TRY
        EXEC dbo.usp_TV2_CheckInTrucTiep_TestClock 1,1;
        THROW 53901, N'Không được nhận đơn no-show đã đóng.', 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>53030 OR @@TRANCOUNT<>0 THROW;
    END CATCH;
    IF EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=1)
       OR (SELECT COUNT(*) FROM dbo.XAC_NHAN_DON WHERE ma_don=1)<>1
        THROW 53901, N'Không được ghi chặng hoặc xác nhận mới khi từ chối.', 1;
    PRINT 'CI-04 PASS: NO_SHOW before deadline, refused';
END TRY
BEGIN CATCH
    DROP PROCEDURE IF EXISTS dbo.usp_TV2_CheckInTrucTiep_TestClock;
    THROW;
END CATCH;
DROP PROCEDURE dbo.usp_TV2_CheckInTrucTiep_TestClock;
EXEC sys.sp_set_session_context @key=N'tv2_test_clock',@value=NULL;
