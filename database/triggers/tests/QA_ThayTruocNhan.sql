-- Fixture mới. Kiểm luồng trước giao phòng và giữ lịch sử xác nhận.
SET NOCOUNT ON; SET QUOTED_IDENTIFIER ON; SET ARITHABORT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' OR OBJECT_ID('dbo.usp_BR_ThayPhongTruocNhan') IS NULL THROW 55990,'QA only',1;
DECLARE @m datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),@sc int,@pa int,@ph int,@tu date,@den date;
SELECT @tu=ngay_den,@den=ngay_di FROM dbo.DON_DAT_PHONG WHERE ma_don=2;
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES('QA-TRUOCNHAN',3,'DANG_KINH_DOANH'); SET @ph=SCOPE_IDENTITY();
INSERT dbo.SU_CO_PHONG(ma_phong,ma_nv_ghi_nhan,thoi_diem_ghi_nhan,mo_ta,trang_thai) VALUES(3,2,@m,N'QA sự cố trước giao','MOI'); SET @sc=SCOPE_IDENTITY();
INSERT dbo.PHUONG_AN_DOI_PHONG(ma_don_truc_tiep,ma_su_co,ma_phong_de_xuat,tu_ngay_de_xuat,den_ngay_de_xuat,ma_goi_de_xuat,gia_goi_de_xuat,ma_nv_de_xuat,luc_de_xuat,ket_qua_phan_hoi,luc_phan_hoi) VALUES(2,@sc,@ph,@tu,@den,1,1800001,1,@m,'DONG_Y',@m); SET @pa=SCOPE_IDENTITY();
BEGIN TRY EXEC dbo.usp_BR_ThayPhongTruocNhan @pa,1; THROW 55999,'bypassed same grade',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55422 THROW; END CATCH;
EXEC dbo.usp_BR_ChanBaoTri @tu,@den,N'QA bảo trì phòng Deluxe cuối',2,4,NULL;
BEGIN TRY EXEC dbo.usp_BR_ThayPhongTruocNhan @pa,1; THROW 55999,'repriced room',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55423 THROW; END CATCH;
UPDATE dbo.PHUONG_AN_DOI_PHONG SET gia_goi_de_xuat=1800000 WHERE ma_phuong_an=@pa;
EXEC dbo.usp_BR_ThayPhongTruocNhan @pa,1;
IF NOT EXISTS(SELECT 1 FROM dbo.v_BR_ThayTheDaChot WHERE ma_don=2 AND ma_phong=@ph) OR (SELECT COUNT(*) FROM dbo.XAC_NHAN_DON WHERE ma_don=2)<>3 OR NOT EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=2 AND ma_phong_du_kien=@ph AND trang_thai='DA_XAC_NHAN') THROW 55999,'replacement history',1;
PRINT 'PASS pre-arrival upgrade respects same-grade priority, old price, original order and confirmation history';
DECLARE @code nvarchar(max)=OBJECT_DEFINITION(OBJECT_ID('dbo.usp_TV2_CheckInTrucTiep')),@expr nvarchar(160)=N'CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7))';
IF (LEN(@code)-LEN(REPLACE(@code,@expr,'')))/LEN(@expr)<>2 THROW 55990,'clock changed',1;
SET @code=REPLACE(REPLACE(REPLACE(@code,'dbo.usp_TV2_CheckInTrucTiep','dbo.qa_BR_NhanPhongThayThe'),'@MaDon int, @MaLeTan int,','@GioQA datetime2(7), @MaDon int, @MaLeTan int,'),@expr,'@GioQA'); EXEC(@code);
BEGIN TRY
 DECLARE @prev int,@bg int,@gio datetime2(0)=DATEADD(hour,14,CONVERT(datetime2(0),@tu));
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,gio_ra_thuc_te,don_gia_ap_dung,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong) VALUES(6,@ph,DATEADD(day,-2,@tu),DATEADD(day,-1,@tu),DATEADD(day,-2,@gio),DATEADD(day,-1,@gio),2450000,'TRUC_TIEP',1,1); SET @prev=SCOPE_IDENTITY();
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao) VALUES(@ph,@prev,1,DATEADD(day,-1,@gio),1,DATEADD(day,-1,@gio)); SET @bg=SCOPE_IDENTITY();
 INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,luc_hoan_tat,ma_nv_hoan_tat) VALUES(@bg,1,DATEADD(day,-1,@gio),'DA_DON',DATEADD(hour,-1,@gio),2);
 EXEC dbo.qa_BR_NhanPhongThayThe @gio,2,1;
 IF NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=2 AND ma_phong=@ph AND gio_ra_thuc_te IS NULL) THROW 55999,'upgrade check-in missing',1;
 PRINT 'PASS check-in uses new confirmed room and original package';
END TRY BEGIN CATCH DROP PROCEDURE dbo.qa_BR_NhanPhongThayThe; THROW; END CATCH;
DROP PROCEDURE dbo.qa_BR_NhanPhongThayThe;