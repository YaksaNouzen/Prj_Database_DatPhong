-- TV5 · Kiểm thử hai phiên chạy đồng thời (khóa chống tranh chấp)
-- Chạy trên CSDL thử HotelBooking_TV5_* ngay sau fixture (thứ tự ở database/README_tv5.md).
--
-- Cách chạy trong SSMS: mở HAI tab, bật Query → SQLCMD Mode. Đầu mỗi tab thêm:
--     :setvar Ca C01
--     :setvar Phien A        (tab thứ hai: B)
-- Bấm Execute tab A trước, trong vòng 1 giây bấm tab B. Mỗi tab in một dòng kết quả.
--
-- Ba ca:
--   C01  A = lễ tân đang giữ phòng 105 (giữ khóa 'TV2:PHONG:8' 8 giây, giống usp_TV2_GiuPhong).
--        B = quản lý đổi hạng phòng 105. Mong đợi: B chờ khóa 5 giây rồi lỗi 55000, phòng giữ nguyên hạng.
--   C02  Như C01 nhưng A chỉ giữ khóa 2 giây.
--        Mong đợi: B chờ khoảng 2 giây rồi đổi hạng THÀNH CÔNG (không lỗi, chỉ phải xếp hàng).
--   C03  A = quản lý 1 duyệt hồ sơ bồi thường #1 nhưng chưa commit trong 3 giây.
--        B = cũng quản lý đó bấm "từ chối" hồ sơ #1 cùng lúc (hai tab, hai máy).
--        Mong đợi: B bị chặn ở SELECT ... WITH (UPDLOCK, HOLDLOCK), chờ A commit,
--        rồi thấy hồ sơ đã DA_DUYET → lỗi 55022. Không có chuyện hồ sơ vừa duyệt vừa từ chối.
--
-- Bản chất: không có khóa thì cả hai phiên cùng đọc "phòng trống"/"hồ sơ chờ duyệt" rồi cùng ghi.
-- Khóa bắt phiên sau xếp hàng; khi tới lượt nó kiểm tra lại trên dữ liệu MỚI NHẤT.
-- Mỗi ca cần dữ liệu fixture gốc; chạy ca khác thì dựng lại CSDL thử.
SET NOCOUNT ON;
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV5_')) <> N'HotelBooking_TV5_'
    THROW 55910, N'Chỉ chạy kiểm thử trên CSDL thử HotelBooking_TV5_.', 1;

DECLARE @Ca varchar(3) = '$(Ca)', @Phien char(1) = '$(Phien)';
IF @Ca NOT IN ('C01', 'C02', 'C03') OR @Phien NOT IN ('A', 'B')
    THROW 55911, N'Chọn ca C01–C03 và phiên A hoặc B.', 1;

DECLARE @BatDau datetime2(7) = SYSUTCDATETIME(), @Loi int = 0, @NoiDung nvarchar(400) = N'Thành công',
        @KetQuaKhoa int;
DECLARE @Hung2 TABLE (a int, b varchar(20));   -- hứng kết quả của phiên A. Phiên B gọi EXEC trực tiếp:
-- INSERT ... EXEC không cho procedure ROLLBACK, sẽ che mất mã lỗi thật.

BEGIN TRY
    IF @Phien = 'A' AND @Ca IN ('C01', 'C02')
    BEGIN
        -- Đóng vai lễ tân: lấy đúng khóa tên mà usp_TV2_GiuPhong lấy cho phòng 8 (số 105).
        BEGIN TRANSACTION;
        EXEC @KetQuaKhoa = sys.sp_getapplock @Resource = N'TV2:PHONG:8', @LockMode = 'Exclusive',
                                             @LockOwner = 'Transaction', @LockTimeout = 0;
        IF @Ca = 'C01' WAITFOR DELAY '00:00:08'; ELSE WAITFOR DELAY '00:00:02';
        COMMIT TRANSACTION;                                   -- nhả khóa
        SET @NoiDung = N'Lễ tân giữ khóa phòng 105 rồi nhả';
    END;

    IF @Phien = 'B' AND @Ca IN ('C01', 'C02')
    BEGIN
        WAITFOR DELAY '00:00:00.500';                         -- để A kịp lấy khóa trước
        SET @BatDau = SYSUTCDATETIME();
        EXEC dbo.usp_TV5_DoiHangPhong @MaPhong = 8, @MaHangMoi = 2, @MaNhanVien = 1;
    END;

    IF @Phien = 'A' AND @Ca = 'C03'
    BEGIN
        -- Giao dịch ngoài: procedure COMMIT bên trong chỉ giảm @@TRANCOUNT về 1,
        -- khóa UPDLOCK trên hồ sơ #1 vẫn bị giữ đến COMMIT ngoài cùng.
        BEGIN TRANSACTION;
        INSERT @Hung2 EXEC dbo.usp_TV5_DuyetBoiThuong @MaBoiThuong = 1, @MaNhanVien = 1, @KetQua = 'DA_DUYET';
        WAITFOR DELAY '00:00:03';
        COMMIT TRANSACTION;
        SET @NoiDung = N'Đã duyệt hồ sơ #1';
    END;

    IF @Phien = 'B' AND @Ca = 'C03'
    BEGIN
        WAITFOR DELAY '00:00:00.500';
        SET @BatDau = SYSUTCDATETIME();
        EXEC dbo.usp_TV5_DuyetBoiThuong @MaBoiThuong = 1, @MaNhanVien = 1, @KetQua = 'TU_CHOI';
    END;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    SELECT @Loi = ERROR_NUMBER(), @NoiDung = ERROR_MESSAGE();
END CATCH;

SELECT @Ca AS ca, @Phien AS phien, @Loi AS ma_loi, @NoiDung AS noi_dung,
       DATEDIFF(millisecond, @BatDau, SYSUTCDATETIME()) AS ms_tu_luc_goi,
       (SELECT ma_hang FROM dbo.PHONG WHERE ma_phong = 8) AS hang_phong_105,
       (SELECT trang_thai FROM dbo.BOI_THUONG_SU_CO WHERE ma_boi_thuong = 1) AS trang_thai_ho_so_1;
