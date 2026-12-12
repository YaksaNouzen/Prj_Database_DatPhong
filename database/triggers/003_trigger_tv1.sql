-- BR39/AC25 - Bản lab đã kiểm, chưa phải phân quyền.
-- DDL thật: PHAN_HOI chọn đúng một ma_luot hoặc ma_don (CHECK XOR).
-- Diễn giải lượt hoàn tất trên lab: >=1 DA_TRA và không còn đơn ngoài
-- DA_TRA/DA_HUY/NO_SHOW. Cần TV1/TV2/TV5 review trước tích hợp nhóm.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER dbo.trg_TV1_PhanHoiSauTraPhong
ON dbo.PHAN_HOI
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM inserted AS i
        WHERE i.ma_don IS NOT NULL
          AND NOT EXISTS (
              SELECT 1 FROM dbo.DON_DAT_PHONG AS d
              WHERE d.ma_don = i.ma_don AND d.trang_thai = 'DA_TRA'
          )
    )
        THROW 51001, N'Chỉ được gửi phản hồi theo đơn đã trả phòng.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted AS i
        WHERE i.ma_luot IS NOT NULL
          AND (
              NOT EXISTS (
                  SELECT 1 FROM dbo.DON_DAT_PHONG AS d
                  WHERE d.ma_luot = i.ma_luot AND d.trang_thai = 'DA_TRA'
              )
              OR EXISTS (
                  SELECT 1 FROM dbo.DON_DAT_PHONG AS d
                  WHERE d.ma_luot = i.ma_luot
                    AND (d.trang_thai IS NULL OR d.trang_thai NOT IN ('DA_TRA', 'DA_HUY', 'NO_SHOW'))
              )
          )
    )
        THROW 51002,
              N'Chỉ được gửi phản hồi theo lượt đã hoàn tất và có ít nhất một đơn đã trả phòng.', 1;
END;
GO
