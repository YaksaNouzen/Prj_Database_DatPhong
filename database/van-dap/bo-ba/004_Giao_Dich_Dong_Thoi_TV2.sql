-- TV2 | Demo hai phiên giữ cùng phòng. Chạy nguyên file một lần SAU 001 → 002 → 003.
-- Chỉ dành cho bản vấn đáp chạy riêng có tên VanDap_Fixture_DongThoi hoặc ..._QA / ..._<tên>.
-- Bốn lệnh chạy demo nằm trong chú thích ở cuối file, không tự chạy khi bấm F5.
SET NOEXEC OFF;
GO
IF NOT (DB_NAME() = N'VanDap_Fixture_DongThoi' OR DB_NAME() LIKE N'VanDap[_]Fixture[_]DongThoi[_]%')
   OR OBJECT_ID(N'dbo.usp_TV2_GiuPhong', N'P') IS NULL
   OR OBJECT_ID(N'dbo.ufn_TV2_PhongTrongTheoKy', N'IF') IS NULL
   OR NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'VanDap.003' AND CONVERT(nvarchar(100),value)=N'Hoan tat')
BEGIN
    RAISERROR(N'Chọn database VanDap_Fixture_DongThoi đã chạy 001 → 002 → 003 (mặc định).',16,1);
    SET NOEXEC ON;
END;
GO
SET XACT_ABORT ON;
SET IMPLICIT_TRANSACTIONS OFF;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;

-- [CHUAN-BI] Thêm phòng và 4 đơn chỉ dành cho lab; không đổi bảng, FK hay procedure thật.
IF NOT EXISTS (SELECT 1 FROM dbo.PHONG WHERE so_phong=N'VD-ĐỒNG-THỜI')
BEGIN
    BEGIN TRY
        BEGIN TRAN;
        DECLARE @Hang int = (SELECT ma_hang FROM dbo.HANG_PHONG WHERE ten_hang=N'Standard Bay View');
        IF @Hang IS NULL OR (SELECT COUNT(*) FROM dbo.LUOT_LUU_TRU WHERE ma_luot IN(1,2))<>2
            THROW 53700,N'Không tìm thấy dữ liệu fixture mặc định của 002.',1;

        INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh)
        VALUES(N'VD-ĐỒNG-THỜI',@Hang,'DANG_KINH_DOANH');

        SET IDENTITY_INSERT dbo.DON_DAT_PHONG ON;
        INSERT dbo.DON_DAT_PHONG(ma_don,ma_luot,ma_hang,ngay_den,ngay_di,trang_thai)
        VALUES (91001,1,@Hang,'20990610','20990612','CHO_XEP'),
               (91002,2,@Hang,'20990610','20990612','CHO_XEP'),
               (91003,1,@Hang,'20990620','20990622','CHO_XEP'),
               (91004,2,@Hang,'20990620','20990622','CHO_XEP');
        SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;
        THROW;
    END CATCH;
END;
GO

-- [TRUOC] Mô phỏng phiên bản chưa dùng khóa phòng. Dùng hàm tra lịch và bảng thật của bộ vấn đáp.
-- Không thay thế dbo.usp_TV2_GiuPhong.
CREATE OR ALTER PROCEDURE dbo.usp_VD_GiuPhong_TruocKhoa
    @MaDon int, @TamDung bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    IF NOT (DB_NAME()=N'VanDap_Fixture_DongThoi' OR DB_NAME() LIKE N'VanDap[_]Fixture[_]DongThoi[_]%')
       OR @MaDon IS NULL OR @MaDon NOT IN (91001,91002) OR @@TRANCOUNT<>0
        THROW 53701,N'Lệnh minh họa chỉ dùng cho hai đơn thử trên DB Đồng Thời.',1;

    BEGIN TRY
        BEGIN TRAN;
        DECLARE @Phong int, @Hang int, @Den date, @Di date;
        DECLARE @Moc datetime2(7) =
            CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');

        SELECT @Phong=ma_phong FROM dbo.PHONG WHERE so_phong=N'VD-ĐỒNG-THỜI';
        SELECT @Hang=ma_hang,@Den=ngay_den,@Di=ngay_di
        FROM dbo.v3_DON_DAT_PHONG WHERE ma_don=@MaDon AND trang_thai='CHO_XEP';

        IF NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@Den,@Di,@Moc,NULL) WHERE ma_phong=@Phong)
            THROW 53702,N'Phòng không trống hoặc đơn thử này đã chạy.',1;

        -- A tạm dừng sau khi đã thấy phòng trống nhưng CHƯA ghi lượt giữ.
        DECLARE @Phien int = @@SPID;
        RAISERROR(N'Phiên %d: đơn %d đã thấy phòng trống.',10,1,@Phien,@MaDon) WITH NOWAIT;
        IF @TamDung=1 WAITFOR DELAY '00:00:25';

        DECLARE @LucGiu datetime2(0) = CONVERT(datetime2(0),CONVERT(char(19),
            CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),126),126);

        INSERT dbo.LUOT_GIU_PHONG(ma_don,ma_phong,ngay_den_giu,ngay_di_giu,
                                 ma_le_tan,luc_giu,don_gia_dem_da_bao,muc_coc_da_bao)
        VALUES(@MaDon,@Phong,@Den,@Di,1,@LucGiu,1350000,0);

        UPDATE dbo.DON_DAT_PHONG SET trang_thai='CHO_KHACH_XAC_NHAN',ma_phong_du_kien=@Phong
        WHERE ma_don=@MaDon;

        COMMIT;
        SELECT @@SPID AS phien,@MaDon AS ma_don,N'Đã ghi lượt giữ' AS ket_qua;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        THROW;
    END CATCH;
END;
GO

-- [SAU] Chạy chính procedure gốc của 003. Lớp bọc chỉ chọn ID thử và hiện kết quả dễ đọc.
CREATE OR ALTER PROCEDURE dbo.usp_VD_GiuPhong_SauKhoa
    @MaDon int
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    IF NOT (DB_NAME()=N'VanDap_Fixture_DongThoi' OR DB_NAME() LIKE N'VanDap[_]Fixture[_]DongThoi[_]%')
       OR @MaDon IS NULL OR @MaDon NOT IN(91003,91004) OR @@TRANCOUNT<>0
        THROW 53703,N'Chỉ dùng đơn thử ở DB Đồng Thời.',1;

    DECLARE @Phong int = (SELECT ma_phong FROM dbo.PHONG WHERE so_phong=N'VD-ĐỒNG-THỜI');
    IF @Phong IS NULL THROW 53704,N'Chưa nạp dữ liệu 004.',1;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong @MaDon=@MaDon,@MaPhong=@Phong,@MaLeTan=1;
        SELECT @@SPID AS phien,@MaDon AS ma_don,N'Đã ghi lượt giữ' AS ket_qua;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER()<>53006 THROW;
        SELECT @@SPID AS phien,@MaDon AS ma_don,ERROR_NUMBER() AS ma_loi,
               N'Từ chối: phòng đã bị giữ cho kỳ này.' AS ket_qua;
    END CATCH;
END;
GO

-- [KET-QUA] Chỉ xem hai cặp đơn thử, không xem lẫn dữ liệu ứng dụng.
SELECT CASE WHEN d.ma_don<91003 THEN N'Trước khóa' ELSE N'Sau khóa' END AS ca,
       d.ma_don,d.trang_thai,p.so_phong,g.ma_giu,g.ngay_den_giu,g.ngay_di_giu
FROM dbo.v3_DON_DAT_PHONG AS d
LEFT JOIN dbo.v3_LUOT_GIU_PHONG AS g ON g.ma_don=d.ma_don
LEFT JOIN dbo.PHONG AS p ON p.ma_phong=g.ma_phong
WHERE d.ma_don BETWEEN 91001 AND 91004
ORDER BY d.ma_don;

SELECT COUNT(CASE WHEN ma_don IN(91001,91002) THEN 1 END) AS so_luot_truoc,
       COUNT(CASE WHEN ma_don IN(91003,91004) THEN 1 END) AS so_luot_sau
FROM dbo.v3_LUOT_GIU_PHONG WHERE ma_don BETWEEN 91001 AND 91004;
GO
SET NOEXEC OFF;
GO
/*
-- Các lệnh này chỉ là mẫu để COPY sang hai cửa sổ New Query (cùng DB).

-- TRƯỚC A: chạy trước, chờ Messages hiện "đã thấy phòng trống".
EXEC dbo.usp_VD_GiuPhong_TruocKhoa @MaDon=91001,@TamDung=1;

-- TRƯỚC B: bấm F5 trong 25 giây lúc A còn chờ.
EXEC dbo.usp_VD_GiuPhong_TruocKhoa @MaDon=91002,@TamDung=0;

-- SAU A và SAU B: chọn cùng một giờ sắp tới, sửa hai lệnh WAITFOR giống nhau.
-- Ví dụ đồng hồ SQL Server 18:56:20 thì đặt 18:57:00. SELECT SYSDATETIME(); để xem giờ.
-- SAU A:
WAITFOR TIME '18:57:00';
EXEC dbo.usp_VD_GiuPhong_SauKhoa @MaDon=91003;

-- SAU B:
WAITFOR TIME '18:57:00';
EXEC dbo.usp_VD_GiuPhong_SauKhoa @MaDon=91004;

-- Đợi cả hai xong, bôi đen hai SELECT tại [KET-QUA] để xem 2 → 1.
*/
