/* TV3 triggers aligned to origin/main. Do not deploy before owner review. */
USE [HotelBooking];
GO

-- Chi tiet XUAT: cap nhat ton nguyen tu, theo tap hop, dung mot lan.
CREATE OR ALTER TRIGGER dbo.trg_TV3_KiemSoatXuatKho
ON dbo.CHI_TIET_CHUNG_TU_KHO
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Chung tu da ghi so la bat bien. Tu choi sua/xoa dong cu; INSERT XUAT
    -- da ghi so duoc phep qua procedure va trigger xu ly ton ben duoi.
    IF EXISTS
    (
        SELECT 1 FROM deleted d
        JOIN dbo.CHUNG_TU_KHO ct ON ct.ma_chung_tu=d.ma_chung_tu
        WHERE ct.loai_chung_tu='XUAT'
    )
        THROW 51301, N'Khong duoc sua/xoa chi tiet chung tu XUAT da ghi so.', 1;

    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    IF EXISTS
    (
        SELECT 1 FROM inserted i
        LEFT JOIN dbo.CHUNG_TU_KHO ct ON ct.ma_chung_tu=i.ma_chung_tu
        LEFT JOIN dbo.VAT_TU vt ON vt.ma_vat_tu=i.ma_vat_tu
        WHERE i.so_luong<=0 OR ct.ma_chung_tu IS NULL OR vt.ma_vat_tu IS NULL
           OR (ct.loai_chung_tu='XUAT' AND
               (ct.trang_thai<>'DA_GHI_SO' OR ct.luc_ghi_so IS NULL))
    )
        THROW 51302, N'Dong kho khong hop le; chung tu XUAT phai duoc ghi so.', 1;

    -- NHAP khong lam thay doi ton trong trigger nay; quy trinh ghi so NHAP
    -- thuoc quy tac kho chung, can chu so huu xac nhan.
    DECLARE @SoVatTuXuat int, @SoVatTuDaCapNhat int;
    SELECT @SoVatTuXuat=COUNT(*) FROM
    (
        SELECT i.ma_vat_tu
        FROM inserted i JOIN dbo.CHUNG_TU_KHO ct ON ct.ma_chung_tu=i.ma_chung_tu
        WHERE ct.loai_chung_tu='XUAT'
        GROUP BY i.ma_vat_tu
    ) AS xuat;

    ;WITH XuatTheoVatTu AS
    (
        SELECT i.ma_vat_tu, SUM(i.so_luong) AS tong_xuat
        FROM inserted i
        JOIN dbo.CHUNG_TU_KHO ct ON ct.ma_chung_tu=i.ma_chung_tu
        WHERE ct.loai_chung_tu='XUAT'
        GROUP BY i.ma_vat_tu
    )
    UPDATE vt WITH (UPDLOCK, ROWLOCK)
    SET vt.so_luong_ton=vt.so_luong_ton-x.tong_xuat
    FROM dbo.VAT_TU vt
    JOIN XuatTheoVatTu x ON x.ma_vat_tu=vt.ma_vat_tu
    WHERE vt.so_luong_ton>=x.tong_xuat;
    SET @SoVatTuDaCapNhat=@@ROWCOUNT;

    IF @SoVatTuXuat<>@SoVatTuDaCapNhat
        THROW 51303, N'Ton kho khong du cho chung tu XUAT; giao dich da bi huy.', 1;
END;
GO

-- Audit moi dong VAN_HANH_PHONG vao bang audit dung chung cua TV5.
-- Fail-closed: loi audit rollback cung statement nghiep vu trong transaction.
CREATE OR ALTER TRIGGER dbo.trg_TV3_AuditLog
ON dbo.VAN_HANH_PHONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ThoiDiem datetime2(0)=CONVERT(datetime2(0),SYSDATETIME());

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem,tai_khoan_thuc_hien,ma_nhan_vien,hanh_dong,doi_tuong,
         khoa_ban_ghi,truoc_thay_doi,sau_thay_doi)
    SELECT @ThoiDiem, ORIGINAL_LOGIN(),
           (SELECT TOP (1) nv.ma_nhan_vien FROM dbo.NHAN_VIEN nv
            WHERE nv.sql_login=ORIGINAL_LOGIN()),
           CASE WHEN d.ma_phieu_vh IS NULL THEN 'THEM_PHIEU_VAN_HANH'
                WHEN i.ma_phieu_vh IS NULL THEN 'XOA_PHIEU_VAN_HANH'
                ELSE 'SUA_PHIEU_VAN_HANH' END,
           N'dbo.VAN_HANH_PHONG', CONVERT(nvarchar(500),COALESCE(i.ma_phieu_vh,d.ma_phieu_vh)),
           CASE WHEN d.ma_phieu_vh IS NULL THEN NULL ELSE
                (SELECT d.ma_phieu_vh,d.ma_phong,d.ma_phong_dich,d.ma_chang,
                        d.ma_su_co,d.ma_phieu_ban_giao,d.ma_nv_lap,
                        d.ma_nv_phu_trach,d.ma_nv_hoan_tat,d.trang_thai,d.luc_hoan_tat
                 FOR JSON PATH,INCLUDE_NULL_VALUES,WITHOUT_ARRAY_WRAPPER) END,
           CASE WHEN i.ma_phieu_vh IS NULL THEN NULL ELSE
                (SELECT i.ma_phieu_vh,i.ma_phong,i.ma_phong_dich,i.ma_chang,
                        i.ma_su_co,i.ma_phieu_ban_giao,i.ma_nv_lap,
                        i.ma_nv_phu_trach,i.ma_nv_hoan_tat,i.trang_thai,i.luc_hoan_tat
                 FOR JSON PATH,INCLUDE_NULL_VALUES,WITHOUT_ARRAY_WRAPPER) END
    FROM inserted i
    FULL OUTER JOIN deleted d ON d.ma_phieu_vh=i.ma_phieu_vh;
END;
GO

/* Trigger 1 contract: only XUAT reduces VAT_TU.so_luong_ton, aggregated by
   material to handle multi-row statements. Atomic conditional UPDATE obtains
   update locks; a failed/insufficient update violates the stock CHECK and
   aborts the statement. Procedure must not decrement independently.
   Insert of NHAP deliberately does not increase stock here: the official
   schema does not specify the posting implementation/trigger for NHAP.
   Coordinate this common inventory lifecycle with TV2/TV5 before deployment.

   Trigger 2 uses existing NHAT_KY_KIEM_TOAN. Actor mapping is optional where
   sql_login has no matching NHAN_VIEN. Audit rows are per affected record;
   trigger writes only the audit table, so it does not recursively activate. */
