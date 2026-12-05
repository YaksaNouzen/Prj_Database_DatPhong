-- BR03, BR21, BR38. Đối chiếu điều khoản từ chính lượt giữ khi ghi xác nhận đầu.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER TRIGGER dbo.TR_TV2_XAC_NHAN_DON_doi_chieu_bao_gia
ON dbo.XAC_NHAN_DON
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.LUOT_GIU_PHONG AS g WITH (HOLDLOCK)
          ON g.ma_don = i.ma_don AND g.ma_giu = i.ma_giu
        WHERE i.lan_xac_nhan = 1
          -- EXCEPT coi NULL ở hai vế là bằng nhau, nhưng NULL và giá trị khác nhau.
          AND EXISTS
          (
              SELECT i.ma_goi, i.don_gia_dem_chot, i.tong_gia_chot, i.muc_coc_chot
              EXCEPT
              SELECT g.ma_goi, g.don_gia_dem_da_bao, g.tong_gia_da_bao, g.muc_coc_da_bao
          )
    )
        THROW 53101, N'Mã gói, đơn giá đêm, tổng giá hoặc mức cọc chốt không khớp báo giá của bản xác nhận đầu.', 1;
END;
GO

-- BR19. Log một dòng cho mỗi lần chuyển trạng thái thực tế.
CREATE OR ALTER TRIGGER dbo.TR_TV2_DON_DAT_PHONG_audit_trang_thai
ON dbo.DON_DAT_PHONG
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(trang_thai) RETURN;

    DECLARE @ThoiDiem datetime2(0) =
        CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @Login sysname = ORIGINAL_LOGIN();

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, hanh_dong, doi_tuong, khoa_ban_ghi,
         truoc_thay_doi, sau_thay_doi)
    SELECT @ThoiDiem, @Login, 'DOI_TRANG_THAI', N'dbo.DON_DAT_PHONG', CONVERT(nvarchar(11), i.ma_don),
           CONCAT(N'{"trang_thai":"', STRING_ESCAPE(d.trang_thai, 'json'), N'"}'),
           CONCAT(N'{"trang_thai":"', STRING_ESCAPE(i.trang_thai, 'json'), N'"}')
    FROM inserted AS i
    JOIN deleted AS d ON d.ma_don = i.ma_don
    WHERE i.trang_thai <> d.trang_thai;
END;
GO
