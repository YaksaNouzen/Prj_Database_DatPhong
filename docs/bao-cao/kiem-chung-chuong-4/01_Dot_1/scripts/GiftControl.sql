SET NOCOUNT ON;
SET IMPLICIT_TRANSACTIONS OFF;
SET ARITHABORT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' THROW 55990,'QA only',1;
IF EXISTS(SELECT 1 FROM dbo.LICH_NGAY_LE WHERE ngay_le='20261230') THROW 55990,'Ordinary night needed',1;
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(1,1,'20261230','20261231');
DECLARE @don int=CONVERT(int,SCOPE_IDENTITY());
EXEC dbo.usp_TV2_GiuPhong @don,1,1;
SELECT g.ma_don,g.ma_giu,g.tong_gia_da_bao,g.muc_coc_da_bao
FROM dbo.v3_LUOT_GIU_PHONG g WHERE g.ma_don=@don;
