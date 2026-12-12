-- TV1: chỉ hai index lab đã đề xuất/đối chiếu, không DROP index.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME() <> N'HotelBooking_tv1_testview'
    THROW 51000, N'Chỉ tạo index thử trong HotelBooking_tv1_testview.', 1;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'dbo.KHOAN_COC')
      AND name = N'IX_TV1_KHOAN_COC_Don_LucNhan'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_TV1_KHOAN_COC_Don_LucNhan
    ON dbo.KHOAN_COC (ma_don, luc_nhan)
    INCLUDE (so_tien_nhan);
END;
GO

-- Bản sửa Msg 10609: loai_phieu là computed, không dùng trong WHERE.
-- Đặt loai_phieu ở INCLUDE; điều kiện BT trong procedure giữ nguyên.
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'dbo.VAN_HANH_PHONG')
      AND name = N'IX_TV1_VAN_HANH_PHONG_BaoTriChanLich'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_TV1_VAN_HANH_PHONG_BaoTriChanLich
    ON dbo.VAN_HANH_PHONG (luc_lap)
    INCLUDE (ma_phong, ma_su_co, tu_ngay, den_ngay, loai_phieu)
    WHERE trang_thai = 'CHAN_LICH';
END;
GO
