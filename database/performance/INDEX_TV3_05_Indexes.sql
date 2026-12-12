/* Candidate indexes based on origin/main schema and TV3 query patterns.
   DDL only. Use only on an approved isolated test clone after preflight.
   This guard is intentionally closed by default. */
USE [HotelBooking];
GO
SET NOCOUNT ON;
DECLARE @DaXacNhanTestDocLap bit=0;
IF @DaXacNhanTestDocLap<>1
    THROW 51400,N'Dung an toan: chi mo chot tren database test doc lap da duoc phe duyet.',1;

-- loai_phieu la computed column trong schema. SQL Server indexed computed
-- columns can cac SET option duoi day khi tao va khi DML vao bang.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;

IF OBJECT_ID(N'dbo.VAN_HANH_PHONG',N'U') IS NULL
 OR COL_LENGTH(N'dbo.VAN_HANH_PHONG',N'loai_phieu') IS NULL
 OR COL_LENGTH(N'dbo.VAN_HANH_PHONG',N'tu_ngay') IS NULL
 THROW 51401,N'Thieu bang/cot VAN_HANH_PHONG theo schema chinh thuc.',1;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.VAN_HANH_PHONG') AND name=N'IX_TV3_VH_Loai_TuNgay')
 AND NOT EXISTS (SELECT 1 FROM sys.indexes ix WHERE ix.object_id=OBJECT_ID(N'dbo.VAN_HANH_PHONG') AND ix.is_hypothetical=0
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'loai_phieu')
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'tu_ngay')
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=3 AND c.name=N'ma_phieu_vh'))
 CREATE INDEX IX_TV3_VH_Loai_TuNgay ON dbo.VAN_HANH_PHONG(loai_phieu,tu_ngay,ma_phieu_vh);
-- Q03; computed-column index prerequisites/version must be verified.

IF OBJECT_ID(N'dbo.SU_CO_PHONG',N'U') IS NULL OR COL_LENGTH(N'dbo.SU_CO_PHONG',N'ma_phong') IS NULL OR COL_LENGTH(N'dbo.SU_CO_PHONG',N'thoi_diem_ghi_nhan') IS NULL
 THROW 51402,N'Thieu bang/cot SU_CO_PHONG.',1;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.SU_CO_PHONG') AND name=N'IX_TV3_SU_CO_PHONG_Phong_ThoiDiem')
 AND NOT EXISTS (SELECT 1 FROM sys.indexes ix WHERE ix.object_id=OBJECT_ID(N'dbo.SU_CO_PHONG') AND ix.is_hypothetical=0
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'ma_phong')
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'thoi_diem_ghi_nhan'))
 CREATE INDEX IX_TV3_SU_CO_PHONG_Phong_ThoiDiem ON dbo.SU_CO_PHONG(ma_phong,thoi_diem_ghi_nhan);
-- Q09, Q13; also history lookups by room.

IF OBJECT_ID(N'dbo.CHUNG_TU_KHO',N'U') IS NULL OR COL_LENGTH(N'dbo.CHUNG_TU_KHO',N'loai_chung_tu') IS NULL OR COL_LENGTH(N'dbo.CHUNG_TU_KHO',N'luc_lap') IS NULL
 THROW 51403,N'Thieu bang/cot CHUNG_TU_KHO.',1;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.CHUNG_TU_KHO') AND name=N'IX_TV3_CTK_Loai_LucLap')
 AND NOT EXISTS (SELECT 1 FROM sys.indexes ix WHERE ix.object_id=OBJECT_ID(N'dbo.CHUNG_TU_KHO') AND ix.is_hypothetical=0
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'loai_chung_tu')
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'luc_lap'))
 CREATE INDEX IX_TV3_CTK_Loai_LucLap ON dbo.CHUNG_TU_KHO(loai_chung_tu,luc_lap);
-- Q07/Q14; Q07 has no type filter so benefit is workload dependent.

IF OBJECT_ID(N'dbo.CHI_TIET_CHUNG_TU_KHO',N'U') IS NULL OR COL_LENGTH(N'dbo.CHI_TIET_CHUNG_TU_KHO',N'ma_vat_tu') IS NULL OR COL_LENGTH(N'dbo.CHI_TIET_CHUNG_TU_KHO',N'ma_chung_tu') IS NULL
 THROW 51404,N'Thieu bang/cot CHI_TIET_CHUNG_TU_KHO.',1;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.CHI_TIET_CHUNG_TU_KHO') AND name=N'IX_TV3_CTKHO_VatTu_ChungTu')
 AND NOT EXISTS (SELECT 1 FROM sys.indexes ix WHERE ix.object_id=OBJECT_ID(N'dbo.CHI_TIET_CHUNG_TU_KHO') AND ix.is_hypothetical=0
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'ma_vat_tu')
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'ma_chung_tu'))
 CREATE INDEX IX_TV3_CTKHO_VatTu_ChungTu ON dbo.CHI_TIET_CHUNG_TU_KHO(ma_vat_tu,ma_chung_tu);
-- Q14; existing PK/FK indexes must be checked for overlap before deployment.

IF OBJECT_ID(N'dbo.PHAT_SINH_CHANG',N'U') IS NULL OR COL_LENGTH(N'dbo.PHAT_SINH_CHANG',N'ma_chang') IS NULL OR COL_LENGTH(N'dbo.PHAT_SINH_CHANG',N'trang_thai') IS NULL
 THROW 51405,N'Thieu bang/cot PHAT_SINH_CHANG.',1;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.PHAT_SINH_CHANG') AND name=N'IX_TV3_PS_Chang_TrangThai')
 AND NOT EXISTS (SELECT 1 FROM sys.indexes ix WHERE ix.object_id=OBJECT_ID(N'dbo.PHAT_SINH_CHANG') AND ix.is_hypothetical=0
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=1 AND c.name=N'ma_chang')
   AND EXISTS(SELECT 1 FROM sys.index_columns ic JOIN sys.columns c ON c.object_id=ic.object_id AND c.column_id=ic.column_id WHERE ic.object_id=ix.object_id AND ic.index_id=ix.index_id AND ic.key_ordinal=2 AND c.name=N'trang_thai'))
 CREATE INDEX IX_TV3_PS_Chang_TrangThai ON dbo.PHAT_SINH_CHANG(ma_chang,trang_thai);
-- Q15 and fn_TV3_TinhChiPhiPhatSinh. Avoid wider covering keys pending measurement.
GO
