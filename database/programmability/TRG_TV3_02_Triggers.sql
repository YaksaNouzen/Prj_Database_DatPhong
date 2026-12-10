/*
    TV3 - Trigger kiem tra chi tiet xuat kho va audit VAN_HANH_PHONG.
    Trang thai: BAN DU THAO, CHUA DU DIEU KIEN DE DEPLOY.

    Can doi chieu DDL chinh thuc truoc khi chay:
    - Nhanh hien tai chi co database/00_create_database.sql, chua co DDL bang.
    - Ten cot va ma loai 'XUAT' duoi day lay theo ERD TV3 va procedure TV3 hien co.
    - sp_TV3_TaoPhieuXuatKho da khoa VAT_TU, kiem tra ton, tru
      VAT_TU.so_luong_ton trong transaction roi moi INSERT CT_CHUNG_TU_KHO.
    - Vi vay trigger KHONG tru ton va KHONG tu kiem tra so_luong_ton < so_luong:
      lam vay se tru hai lan hoac tu choi nham khi procedure vua tru ton.
    - Trigger nay chi bao ve cac dieu kien lien bang (phieu XUAT, ma vat tu,
      so luong duong). De bao dam ton kho, phai chi cho phep ghi kho qua procedure
      da duoc review; can chot quyen DML tren VAT_TU/CT_CHUNG_TU_KHO. Nguoi goi
      procedure phai dung duoc row lock/transaction nhu trong ban L4.
    - Chua co bang audit trong repository. TV5 duoc phan cong trigger audit.
      Trigger audit ben duoi chi duoc tao neu TV5 da cung cap dbo.AUDIT_LOG voi
      dung cac cot duoc kiem tra. Khong tao bang audit tai day.

    Khong co SQL nao trong file nay duoc chay trong qua trinh tao file.
*/

USE [HotelBooking];
GO

/*
    TRIGGER 1 - Kiem tra cac dong CT_CHUNG_TU_KHO thuoc phieu XUAT.
    Xu ly tap hop INSERT/UPDATE. Kiem tra ton vuot muc van do SP va quyen DML
    phai dam bao; trigger khong the tu xac dinh viec ton da duoc SP tru hay chua.
*/
CREATE OR ALTER TRIGGER dbo.trg_TV3_KiemSoatXuatKho
ON dbo.CT_CHUNG_TU_KHO
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted)
        RETURN;

    /* Khong chap nhan dong khong co phieu cha, vat tu, hoac so luong duong. */
    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        LEFT JOIN dbo.CHUNG_TU_KHO AS ct
            ON ct.ma_chung_tu = i.ma_chung_tu
        LEFT JOIN dbo.VAT_TU AS vt
            ON vt.ma_vat_tu = i.ma_vat_tu
        WHERE ct.ma_chung_tu IS NULL
           OR vt.ma_vat_tu IS NULL
           OR i.so_luong IS NULL
           OR i.so_luong <= 0
    )
    BEGIN
        THROW 51301, N'Dong kho phai tham chieu den phieu va vat tu ton tai, so luong phai lon hon 0.', 1;
    END;

    /* Chi tiet dang duoc ghi/sua tai bang nay phai thuoc chung tu XUAT. */
    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        INNER JOIN dbo.CHUNG_TU_KHO AS ct
            ON ct.ma_chung_tu = i.ma_chung_tu
        WHERE ct.loai_chung_tu <> N'XUAT'
           OR ct.loai_chung_tu IS NULL
    )
    BEGIN
        THROW 51302, N'Chi tiet xuat kho chi duoc gan vao chung tu loai XUAT.', 1;
    END;
END;
GO

/*
    TRIGGER 2 - Audit theo tung statement tren VAN_HANH_PHONG.
    Hop dong bang audit du kien (do TV5/nhom chot): dbo.AUDIT_LOG(
      ten_bang sysname, loai_thao_tac nvarchar(...), thoi_diem datetime2,
      du_lieu_truoc nvarchar(max), du_lieu_sau nvarchar(max)).
    Moi statement tao mot dong audit; hai cot du lieu chua JSON array de giu
    toan bo cac dong cu/moi va xu ly ca INSERT/UPDATE/DELETE nhieu dong.
    Loi ghi audit se lam rollback statement nghiep vu (fail-closed), cung
    transaction SQL Server; can chu so huu audit xac nhan chinh sach nay.

    Khoi dynamic giup script khong loi bien dich khi bang audit chua ton tai.
    Neu chua co bang/cot dung hop dong thi trigger KHONG duoc tao va in thong
    bao; khong tao bang va khong thay the co che audit cua TV5.
*/
IF OBJECT_ID(N'dbo.AUDIT_LOG', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.AUDIT_LOG', N'ten_bang') IS NOT NULL
   AND COL_LENGTH(N'dbo.AUDIT_LOG', N'loai_thao_tac') IS NOT NULL
   AND COL_LENGTH(N'dbo.AUDIT_LOG', N'thoi_diem') IS NOT NULL
   AND COL_LENGTH(N'dbo.AUDIT_LOG', N'du_lieu_truoc') IS NOT NULL
   AND COL_LENGTH(N'dbo.AUDIT_LOG', N'du_lieu_sau') IS NOT NULL
BEGIN
    EXEC sys.sp_executesql N'
CREATE OR ALTER TRIGGER dbo.trg_TV3_AuditLog
ON dbo.VAN_HANH_PHONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @LoaiThaoTac nvarchar(10);
    DECLARE @DuLieuTruoc nvarchar(max);
    DECLARE @DuLieuSau nvarchar(max);

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @LoaiThaoTac = N''UPDATE'';
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @LoaiThaoTac = N''INSERT'';
    ELSE IF EXISTS (SELECT 1 FROM deleted)
        SET @LoaiThaoTac = N''DELETE'';
    ELSE
        RETURN;

    SELECT @DuLieuTruoc =
    (
        SELECT d.*
        FROM deleted AS d
        ORDER BY d.ma_phieu_vh
        FOR JSON PATH, INCLUDE_NULL_VALUES
    );

    SELECT @DuLieuSau =
    (
        SELECT i.*
        FROM inserted AS i
        ORDER BY i.ma_phieu_vh
        FOR JSON PATH, INCLUDE_NULL_VALUES
    );

    INSERT INTO dbo.AUDIT_LOG
    (
        ten_bang,
        loai_thao_tac,
        thoi_diem,
        du_lieu_truoc,
        du_lieu_sau
    )
    VALUES
    (
        N''VAN_HANH_PHONG'',
        @LoaiThaoTac,
        SYSDATETIME(),
        @DuLieuTruoc,
        @DuLieuSau
    );
END;';
END
ELSE
BEGIN
    PRINT N'Bo qua trg_TV3_AuditLog: chua co dbo.AUDIT_LOG voi hop dong cot da thoa thuan. Can TV5/nhom chot bang audit truoc khi tao trigger.';
END;
GO
