-- Dùng fixture QA mới sau 001 → 002 → 003 → 000. Chạy đúng thủ tục công khai.
SET NOCOUNT ON; SET ARITHABORT ON; SET QUOTED_IDENTIFIER ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' OR OBJECT_ID('dbo.usp_BR_TraSom') IS NULL THROW 55990,'QA only',1;
DECLARE @m datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),@d date,@gia decimal(19,0),@coc decimal(19,0),@h int,@chang int,@id int,@ph int;
SET @d=CONVERT(date,@m);
UPDATE dbo.CHANG_LUU_TRU SET tu_dem=DATEADD(day,-2,@d),gio_vao_thuc_te=DATEADD(day,-2,@m),den_dem=DATEADD(day,3,@d) WHERE ma_chang=3;
SELECT @gia=don_gia_ap_dung FROM dbo.CHANG_LUU_TRU WHERE ma_chang=3;
BEGIN TRY EXEC dbo.usp_BR_TraSom 7,1,3,'QA-EARLY-FAIL'; THROW 55999,'underpayment accepted',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55250 THROW; END CATCH;
IF NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_chang=3 AND den_dem=DATEADD(day,3,@d) AND gio_ra_thuc_te IS NULL) OR EXISTS(SELECT 1 FROM dbo.HOA_DON_PHONG WHERE ma_chang=3) THROW 55999,'partial early checkout',1;
SET @coc=@gia*2+99;
INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan) VALUES(7,'QA-EARLY-C',@coc,'THE',DATEADD(day,-2,@m),3); SET @id=SCOPE_IDENTITY();
EXEC dbo.usp_BR_TraSom 7,1,3,'QA-EARLY-N';
IF NOT EXISTS(SELECT 1 FROM dbo.XU_LY_COC WHERE ma_coc=@id AND loai_xu_ly='GIU_LAI' AND so_tien=99)
 OR NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c JOIN dbo.HOA_DON_PHONG h ON h.ma_chang=c.ma_chang JOIN dbo.CHI_TIET_HOA_DON_PHONG l ON l.ma_hoa_don_phong=h.ma_hoa_don_phong WHERE c.ma_chang=3 AND c.gio_ra_thuc_te IS NOT NULL AND c.den_dem=@d AND l.so_luong=2 AND l.don_gia=@gia)
 OR NOT EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=7 AND trang_thai='DA_TRA') THROW 55999,'incorrect early nights/deposit',1;
PRINT 'PASS E1 failed settlement rolls back; two used nights; residual 99 retained';
SELECT @ph=ma_phong_du_kien FROM dbo.DON_DAT_PHONG WHERE ma_don=2;
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo) VALUES(2,@ph,DATEADD(day,-1,@d),DATEADD(day,1,@d),DATEADD(day,-1,@m),'TRUC_TIEP',1);
SET @chang=SCOPE_IDENTITY(); UPDATE dbo.DON_DAT_PHONG SET trang_thai='DANG_O' WHERE ma_don=2;
INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan) VALUES(2,'QA-EARLY-P',1800000,'THE',DATEADD(day,-2,@m),3);
EXEC dbo.usp_BR_TraSom 2,1,3,'QA-EARLY-G';
IF NOT EXISTS(SELECT 1 FROM dbo.HOA_DON_PHONG h JOIN dbo.CHI_TIET_HOA_DON_PHONG l ON l.ma_hoa_don_phong=h.ma_hoa_don_phong WHERE h.ma_chang=@chang AND l.ma_xac_nhan_goi IS NOT NULL AND l.so_luong=1 AND l.don_gia=1800000) OR NOT EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=2 AND trang_thai='DA_TRA') THROW 55999,'package repriced',1;
PRINT 'PASS E2 package checkout preserves 1800000';