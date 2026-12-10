/*
    Ung vien 5 index phuc vu TV3.
    CHI DANH CHO DATABASE TEST/ban sao doc lap da duoc phe duyet.

    DDL chinh thuc chua co trong repository. Cac bang/cot la ten theo ERD va
    cac truy van TV3; script kiem tra su ton tai cua bang/cot va index co cung
    tien to khoa truoc khi tao. Khong co INCLUDE/filtered index de han che
    chi phi ghi va tranh dua ra gia dinh chua duoc xac minh.

    Bao ve bat buoc: mac dinh script dung lai. Chi doi @DaXacNhanTestDocLap
    thanh 1 sau khi ket noi dung database test/ban sao doc lap. Khong chay tren
    database dung chung/production. Script khong tao database, khong xoa index.
*/

USE [HotelBooking];
GO

SET NOCOUNT ON;

DECLARE @DaXacNhanTestDocLap bit = 0; -- CHI doi thanh 1 trong phien ket noi DB test doc lap.
IF @DaXacNhanTestDocLap <> 1
    THROW 51400, N'Dung an toan: hay chuyen ket noi sang DB test/ban sao doc lap va xac nhan trong script truoc khi tao index.', 1;

/* 1. Cong viec van hanh: loc loai phieu va sap theo moc bat dau (Q03). */
IF OBJECT_ID(N'dbo.VAN_HANH_PHONG', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.VAN_HANH_PHONG', N'loai_phieu') IS NOT NULL
   AND COL_LENGTH(N'dbo.VAN_HANH_PHONG', N'tu_ngay') IS NOT NULL
   AND COL_LENGTH(N'dbo.VAN_HANH_PHONG', N'ma_phieu_vh') IS NOT NULL
BEGIN
    DECLARE @ObjVh int = OBJECT_ID(N'dbo.VAN_HANH_PHONG');
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = @ObjVh AND name = N'IX_TV3_VAN_HANH_PHONG_Loai_TuNgay')
       AND NOT EXISTS
    (
        SELECT 1 FROM sys.indexes AS ix
        WHERE ix.object_id = @ObjVh AND ix.is_hypothetical = 0
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'loai_phieu')
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'tu_ngay')
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=3 AND c.name=N'ma_phieu_vh')
    )
        EXEC sys.sp_executesql N'CREATE INDEX IX_TV3_VAN_HANH_PHONG_Loai_TuNgay ON dbo.VAN_HANH_PHONG (loai_phieu, tu_ngay, ma_phieu_vh);';
END
ELSE PRINT N'Bo qua IX_TV3_VAN_HANH_PHONG_Loai_TuNgay: thieu bang/cot theo ERD.';

/* 2. Lich su su co theo phong: ho tro NOT EXISTS va thong ke theo phong (Q09, Q13). */
IF OBJECT_ID(N'dbo.SU_CO', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.SU_CO', N'ma_phong') IS NOT NULL
   AND COL_LENGTH(N'dbo.SU_CO', N'thoi_diem_ghi_nhan') IS NOT NULL
BEGIN
    DECLARE @ObjSc int = OBJECT_ID(N'dbo.SU_CO');
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = @ObjSc AND name = N'IX_TV3_SU_CO_MaPhong_ThoiDiem')
       AND NOT EXISTS
    (
        SELECT 1 FROM sys.indexes AS ix
        WHERE ix.object_id = @ObjSc AND ix.is_hypothetical = 0
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'ma_phong')
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'thoi_diem_ghi_nhan')
    )
        EXEC sys.sp_executesql N'CREATE INDEX IX_TV3_SU_CO_MaPhong_ThoiDiem ON dbo.SU_CO (ma_phong, thoi_diem_ghi_nhan);';
END
ELSE PRINT N'Bo qua IX_TV3_SU_CO_MaPhong_ThoiDiem: thieu bang/cot theo ERD.';

/* 3. Chung tu kho: loc theo loai va khoang thoi gian (Q07, Q14). */
IF OBJECT_ID(N'dbo.CHUNG_TU_KHO', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.CHUNG_TU_KHO', N'loai_chung_tu') IS NOT NULL
   AND COL_LENGTH(N'dbo.CHUNG_TU_KHO', N'thoi_diem_lap') IS NOT NULL
BEGIN
    DECLARE @ObjCt int = OBJECT_ID(N'dbo.CHUNG_TU_KHO');
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = @ObjCt AND name = N'IX_TV3_CHUNG_TU_KHO_Loai_ThoiDiem')
       AND NOT EXISTS
    (
        SELECT 1 FROM sys.indexes AS ix
        WHERE ix.object_id = @ObjCt AND ix.is_hypothetical = 0
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'loai_chung_tu')
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'thoi_diem_lap')
    )
        EXEC sys.sp_executesql N'CREATE INDEX IX_TV3_CHUNG_TU_KHO_Loai_ThoiDiem ON dbo.CHUNG_TU_KHO (loai_chung_tu, thoi_diem_lap);';
END
ELSE PRINT N'Bo qua IX_TV3_CHUNG_TU_KHO_Loai_ThoiDiem: thieu bang/cot theo ERD.';

/* 4. Dong chung tu: tim chi tiet theo vat tu va ghep ma chung tu (Q14). */
IF OBJECT_ID(N'dbo.CT_CHUNG_TU_KHO', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.CT_CHUNG_TU_KHO', N'ma_vat_tu') IS NOT NULL
   AND COL_LENGTH(N'dbo.CT_CHUNG_TU_KHO', N'ma_chung_tu') IS NOT NULL
BEGIN
    DECLARE @ObjCtk int = OBJECT_ID(N'dbo.CT_CHUNG_TU_KHO');
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = @ObjCtk AND name = N'IX_TV3_CT_CHUNG_TU_KHO_MaVatTu_MaChungTu')
       AND NOT EXISTS
    (
        SELECT 1 FROM sys.indexes AS ix
        WHERE ix.object_id = @ObjCtk AND ix.is_hypothetical = 0
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'ma_vat_tu')
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'ma_chung_tu')
    )
        EXEC sys.sp_executesql N'CREATE INDEX IX_TV3_CT_CHUNG_TU_KHO_MaVatTu_MaChungTu ON dbo.CT_CHUNG_TU_KHO (ma_vat_tu, ma_chung_tu);';
END
ELSE PRINT N'Bo qua IX_TV3_CT_CHUNG_TU_KHO_MaVatTu_MaChungTu: thieu bang/cot theo ERD.';

/* 5. Phat sinh theo chang/trang thai: phuc vu tong hop va tinh phi (Q15, fn L4). */
IF OBJECT_ID(N'dbo.PHAT_SINH_CHANG', N'U') IS NOT NULL
   AND COL_LENGTH(N'dbo.PHAT_SINH_CHANG', N'ma_chang') IS NOT NULL
   AND COL_LENGTH(N'dbo.PHAT_SINH_CHANG', N'trang_thai') IS NOT NULL
BEGIN
    DECLARE @ObjPs int = OBJECT_ID(N'dbo.PHAT_SINH_CHANG');
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = @ObjPs AND name = N'IX_TV3_PHAT_SINH_CHANG_MaChang_TrangThai')
       AND NOT EXISTS
    (
        SELECT 1 FROM sys.indexes AS ix
        WHERE ix.object_id = @ObjPs AND ix.is_hypothetical = 0
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'ma_chang')
          AND EXISTS (SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'trang_thai')
    )
        EXEC sys.sp_executesql N'CREATE INDEX IX_TV3_PHAT_SINH_CHANG_MaChang_TrangThai ON dbo.PHAT_SINH_CHANG (ma_chang, trang_thai);';
END
ELSE PRINT N'Bo qua IX_TV3_PHAT_SINH_CHANG_MaChang_TrangThai: thieu bang/cot theo ERD.';
GO

/*
    Cac lenh CREATE INDEX tren chi la ung vien. Metadata guard tranh tao lai
    index co cung thu tu khoa, ke ca khi index do co ten khac. Neu index ton
    tai chi co mot phan tien to, can DBA review kha nang trung lap truoc khi chay.
    Script khong tu dong xac minh kich thuoc/loai du lieu khoa, collation, tai
    trong ghi, selectivity hay ke hoach thuc thi; doi chieu DDL va benchmark truoc.
*/
