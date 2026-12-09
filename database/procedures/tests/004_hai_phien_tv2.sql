-- Mở hai kết nối SSMS và bật SQLCMD Mode. Đặt Ca và Phien qua -v khi dùng sqlcmd.
-- Trong SSMS có thể thêm hai dòng ở đầu tab, ví dụ:
-- :setvar Ca C01
-- :setvar Phien A
-- :setvar GiuC03 16
-- Dùng số GiuC03 in ra từ 003 khi chạy C03. Ca khác không đọc biến này.
SET NOCOUNT ON;
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV2_Proc_')) <> N'HotelBooking_TV2_Proc_'
    THROW 53900, N'Sai tên CSDL thử TV2.', 1;

DECLARE @Ca varchar(3) = '$(Ca)', @Phien char(1) = '$(Phien)';
IF @Ca NOT IN ('C01','C02','C03','C04') OR @Phien NOT IN ('A','B')
    THROW 53903, N'Chọn ca C01–C04 và phiên A hoặc B.', 1;

DECLARE @Don int = CASE @Ca WHEN 'C01' THEN CASE WHEN @Phien='A' THEN 12 ELSE 13 END
                            WHEN 'C02' THEN 15 WHEN 'C03' THEN 14 WHEN 'C04' THEN 18 END;
DECLARE @Phong int = CASE @Ca WHEN 'C01' THEN 7 WHEN 'C02' THEN CASE WHEN @Phien='A' THEN 7 ELSE 8 END END;
DECLARE @BatDau datetime2(7), @KetThuc datetime2(7), @Loi int = 0, @Giu int, @Gio datetime2(0),
        @SoGiaoDich int, @TrangThaiGiaoDich int,
        @TamDung int = CASE WHEN @Phien='A' THEN 1 ELSE 0 END,
        @Doi int = CASE @Ca WHEN 'C01' THEN 53006 WHEN 'C02' THEN 53005 WHEN 'C03' THEN 53021 WHEN 'C04' THEN 53031 END,
        @NoiDung nvarchar(1000) = N'Đã ghi và commit';
IF @Ca = 'C03'
BEGIN
    SET @Giu = TRY_CONVERT(int, '$(GiuC03)');
    IF @Giu IS NULL OR @Giu <= 0 THROW 53903, N'Thiếu mã lượt giữ đã chuẩn bị cho C03.', 1;
    -- Đọc ngày gốc fixture, không đọc đơn 14 hay mã lượt đang bị phiên A khóa trước khi gọi thủ tục.
    SELECT @Gio = DATEADD(hour,14,DATEADD(day,34,CONVERT(datetime2(0),ngay_den)))
    FROM dbo.DON_DAT_PHONG WHERE ma_don=1;
END;
EXEC sys.sp_set_session_context @key=N'TV2_TEST_PAUSE', @value=@TamDung;
SET @BatDau=SYSUTCDATETIME();
BEGIN TRY
    IF @Ca IN ('C01','C02') EXEC dbo.usp_TV2_GiuPhong @Don,@Phong,1;
    IF @Ca='C03' EXEC dbo.usp_TV2_XacNhanDonLanDau @Don,@Giu,1,@Gio;
    IF @Ca='C04' EXEC dbo.usp_TV2_CheckInTrucTiep @Don,1;
END TRY
BEGIN CATCH
    SET @Loi = ERROR_NUMBER();
    SET @NoiDung = ERROR_MESSAGE();
END CATCH;
SET @SoGiaoDich = @@TRANCOUNT;
SET @TrangThaiGiaoDich = XACT_STATE();
SET @KetThuc = SYSUTCDATETIME();
SELECT @Ca AS ca, @Phien AS phien, @@SPID AS spid, @Don AS ma_don, @Phong AS ma_phong,
       @BatDau AS bat_dau_utc, @KetThuc AS ket_thuc_utc, @Loi AS ket_qua,
       @NoiDung AS noi_dung, @SoGiaoDich AS so_giao_dich, @TrangThaiGiaoDich AS trang_thai_giao_dich,
       CASE WHEN @SoGiaoDich=0 AND @TrangThaiGiaoDich=0
                 AND (@Phien='A' AND @Loi=0 OR @Phien='B' AND @Loi=@Doi)
            THEN 'PASS' ELSE 'FAIL' END AS doi_chieu;
IF @SoGiaoDich<>0 OR @TrangThaiGiaoDich<>0 OR (@Phien='A' AND @Loi<>0) OR (@Phien='B' AND @Loi<>@Doi)
    THROW 53904, N'Phiên cho kết quả khác kỳ vọng.', 1;
