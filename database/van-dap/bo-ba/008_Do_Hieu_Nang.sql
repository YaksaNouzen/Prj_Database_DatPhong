
-- 008 | Đo chỉ mục bản 25 trên DB QA nạp BENCHMARK và đã chạy 003.
-- Chạy TRUOC rồi SAU trong cùng tab, giữ tham số và dữ liệu. TRUOC hoàn tác DISABLE sau khi đo.
-- SSMS: Ctrl+M để lấy Actual Plan. Với sqlcmd có thể đặt @XmlPlan=1 để lấy XML actual.
DECLARE @Pha varchar(12)='HUONG_DAN';
DECLARE @XmlPlan bit=0;
DECLARE @MaPhong int=1, @MaTong int=5000;

SET NOCOUNT ON;
IF @Pha='HUONG_DAN'
BEGIN
    PRINT N'008: dùng DB QA BENCHMARK. Chọn TRUOC rồi SAU để đo Q10, Q13, Q19.';
    RETURN;
END;

IF @Pha IS NULL OR @Pha NOT IN ('TRUOC','SAU')
    THROW 56850,N'Chọn pha TRUOC hoặc SAU.',1;
IF DB_ID()<=4 OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2
   OR NOT EXISTS (
      SELECT 1 FROM sys.extended_properties
      WHERE class=0 AND name=N'HotelBooking.VanDap.002' AND CONVERT(nvarchar(20),value)=N'BENCHMARK')
   OR NOT EXISTS (
      SELECT 1 FROM sys.extended_properties
      WHERE class=0 AND name=N'HotelBooking.VanDap.003' AND CONVERT(nvarchar(20),value)=N'25-v3')
    THROW 56851,N'Cần DB QA riêng có BENCHMARK 25-v3 và 003, chạy ngoài giao dịch.',1;
IF (
    SELECT COUNT(*) FROM sys.indexes
    WHERE is_disabled=0 AND (
           (object_id=OBJECT_ID('dbo.SU_CO_PHONG') AND name='IX_VD3_SuCo')
        OR (object_id=OBJECT_ID('dbo.KHOAN_THU') AND name='IX_VD4_ThuTong')
        OR (object_id=OBJECT_ID('dbo.NHAT_KY_KIEM_TOAN') AND name='IX_VD5_NhatKy'))
)<>3
    THROW 56852,N'Cần đủ ba chỉ mục đo đang bật trước khi chạy.',1;

-- Các tùy chọn cần cho chỉ mục lọc, cả trong SSMS và sqlcmd.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
BEGIN TRY
    IF @Pha='TRUOC'
    BEGIN
        BEGIN TRAN;
        ALTER INDEX IX_VD3_SuCo ON dbo.SU_CO_PHONG DISABLE;
        ALTER INDEX IX_VD4_ThuTong ON dbo.KHOAN_THU DISABLE;
        ALTER INDEX IX_VD5_NhatKy ON dbo.NHAT_KY_KIEM_TOAN DISABLE;
    END;

    RAISERROR('=== Q10 ===',0,1) WITH NOWAIT;
    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    IF @XmlPlan=1 SET STATISTICS XML ON;

    -- TV3 | Lịch sử sự cố của một phòng. Cùng nguồn Q10, khóa phụ để đối chiếu thứ tự.
    SELECT s.*,n.ho_ten AS nguoi_quyet_dinh
    FROM dbo.fn_TV3_SuCoPhong(@MaPhong) s
    LEFT JOIN dbo.NHAN_VIEN n ON n.ma_nhan_vien=s.ma_nv_quyet_dinh
    ORDER BY s.thoi_diem_ghi_nhan DESC,s.ma_su_co DESC
    OPTION(RECOMPILE);

    IF @XmlPlan=1 SET STATISTICS XML OFF;
    SET STATISTICS TIME OFF;
    SET STATISTICS IO OFF;

    RAISERROR('=== Q13 ===',0,1) WITH NOWAIT;
    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    IF @XmlPlan=1 SET STATISTICS XML ON;

    -- TV4 | Số dư của một hóa đơn tổng. Cùng Q13, truyền một mã xác định.
    SELECT *
    FROM dbo.ufn_TV4_TongHopHoaDon(@MaTong)
    OPTION(RECOMPILE);

    IF @XmlPlan=1 SET STATISTICS XML OFF;
    SET STATISTICS TIME OFF;
    SET STATISTICS IO OFF;

    RAISERROR('=== Q19 ===',0,1) WITH NOWAIT;
    SET STATISTICS IO ON;
    SET STATISTICS TIME ON;
    IF @XmlPlan=1 SET STATISTICS XML ON;

    -- TV5 | 30 sự kiện gần nhất, cùng Q19.
    SELECT TOP(30) a.ma_nhat_ky,a.thoi_diem,a.hanh_dong,a.doi_tuong,a.khoa_ban_ghi,n.ho_ten,n.ma_vai_tro
    FROM dbo.NHAT_KY_KIEM_TOAN a
    LEFT JOIN dbo.NHAN_VIEN n ON n.ma_nhan_vien=a.ma_nhan_vien
    ORDER BY a.thoi_diem DESC,a.ma_nhat_ky DESC
    OPTION(RECOMPILE);

    IF @XmlPlan=1 SET STATISTICS XML OFF;
    SET STATISTICS TIME OFF;
    SET STATISTICS IO OFF;

    IF @Pha='TRUOC' ROLLBACK;
END TRY
BEGIN CATCH
    SET STATISTICS XML OFF;
    SET STATISTICS TIME OFF;
    SET STATISTICS IO OFF;
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
