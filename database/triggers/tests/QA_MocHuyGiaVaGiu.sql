SET NOCOUNT ON; SET QUOTED_IDENTIFIER ON; SET ARITHABORT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' OR OBJECT_ID('dbo.ufn_BR_TyLeHoanKhiKhachHuy') IS NULL THROW 55990,'QA only',1;
DECLARE @gio datetime2(0)='20261220 14:00',@d int,@ph int,@m datetime2(0);
IF EXISTS(SELECT 1 FROM (VALUES('THUONG',-172800,1.0),('THUONG',-172799,0.5),('THUONG',-86400,0.5),('THUONG',-86399,0.0),('LE',-180000,0.0)) b(ky,giay,tyle) WHERE ISNULL(dbo.ufn_BR_TyLeHoanKhiKhachHuy(b.ky,@gio,DATEADD(second,b.giay,@gio)),-1)<>b.tyle) THROW 55999,'refund boundaries',1;
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(1,1,'20261231','20270102'); SET @d=SCOPE_IDENTITY();
EXEC dbo.usp_TV2_GiuPhong @d,1,1;
IF NOT EXISTS(SELECT 1 FROM dbo.v3_LUOT_GIU_PHONG WHERE ma_don=@d AND tong_gia_da_bao=1600000 AND muc_coc_da_bao=1600000) THROW 55999,'holiday tie',1;
SELECT @m=luc_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@d;
IF EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,'20261231','20270102',DATEADD(second,1799,@m),NULL) WHERE ma_phong=1)
 OR NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,'20261231','20270102',DATEADD(second,1800,@m),NULL) WHERE ma_phong=1) THROW 55999,'hold expiry',1;
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES('QA-DOIHANG',1,'DANG_KINH_DOANH'); SET @ph=SCOPE_IDENTITY();
EXEC dbo.usp_TV5_DoiHangPhong @ph,2,4;
IF NOT EXISTS(SELECT 1 FROM dbo.PHONG WHERE ma_phong=@ph AND ma_hang=2) OR (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE hanh_dong='DOI_HANG_PHONG' AND khoa_ban_ghi=CONVERT(nvarchar(15),@ph))<>1 THROW 55999,'audit missing/duplicated',1;
PRINT 'PASS 48/24 hour refund boundaries, holiday tie with gift and full deposit, 29:59 blocked/30:00 free, one grade-change audit';