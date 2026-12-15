-- QA BR chương 4. Chạy trên fixture mới sau 001, 002, 003 và 000.
-- Script ghi dữ liệu thử và dùng mã cố định của fixture. Dùng DB mới cho mỗi lần.
SET NOCOUNT ON; SET XACT_ABORT ON; SET ARITHABORT ON; SET QUOTED_IDENTIFIER ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' OR OBJECT_ID('dbo.usp_BR_ChuyenPhong') IS NULL THROW 55990,N'Sai DB QA hoặc thiếu 000.',1;
IF EXISTS(SELECT 1 FROM dbo.PHONG WHERE so_phong LIKE 'QA-CH4-%') THROW 55990,N'Fixture đã dùng. Dựng DB QA mới.',1;
DECLARE @m datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),@d date,@den date,@id int,@n int,@i int=1,@ph int,@hang int,@don int,@cu int,@hdt int,@pa int,@prev int,@bg int,@moi int,@mahd int;
SET @d=CONVERT(date,@m); SET @den=DATEADD(day,1,@d);
-- Dùng bản sao QA chỉ thay đúng biểu thức đọc giờ. Không cấp quyền cho role ứng dụng.
SET @d=DATEADD(day,-1,@d); SET @den=DATEADD(day,1,@d); SET @m=DATEADD(minute,470,CONVERT(datetime2(0),@d));
DECLARE @clock datetime2(7)=DATEADD(minute,10,@m),@up bit=CASE WHEN DB_NAME() LIKE '%Up' THEN 1 ELSE 0 END;
IF EXISTS(SELECT 1 FROM (VALUES('07:59:59',0),('08:00:00',1),('13:59:59',1),('14:00:00',0)) b(h,k) WHERE dbo.ufn_BR_GioChuyenPhong(CONVERT(datetime2(7),CONCAT('2026-12-14T',b.h)))<>b.k) THROW 55999,'time boundary',1;
DECLARE @def nvarchar(max)=OBJECT_DEFINITION(OBJECT_ID('dbo.usp_BR_ChuyenPhong')),@expr nvarchar(150)=N'CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'')';
IF (LEN(@def)-LEN(REPLACE(@def,@expr,'')))/LEN(@expr)<>1 THROW 55990,'clock reads changed',1;
SET @def=REPLACE(REPLACE(@def,'dbo.usp_BR_ChuyenPhong @MaPhuongAn','dbo.qa_BR_ChuyenPhong @ClockQA datetime2(7),@MaPhuongAn'),@expr,'@ClockQA'); EXEC(@def);
SET @don=2; SET @hang=CASE WHEN @up=1 THEN 3 ELSE 1 END;
DECLARE @source int=(SELECT ma_phong_du_kien FROM dbo.DON_DAT_PHONG WHERE ma_don=2);
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
VALUES(2,@source,DATEADD(day,-1,@d),@den,NULL,DATEADD(day,-1,@m),'TRUC_TIEP',1);
SET @cu=SCOPE_IDENTITY(); UPDATE dbo.DON_DAT_PHONG SET trang_thai='DANG_O' WHERE ma_don=2;
INSERT dbo.HOA_DON_PHONG(ma_chang,luc_lap) VALUES(@cu,@m); SET @mahd=SCOPE_IDENTITY();
 INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES('QA-CH4-DICH',@hang,'DANG_KINH_DOANH');
 SET @ph=SCOPE_IDENTITY();
 INSERT dbo.PHUONG_AN_DOI_PHONG(ma_don_truc_tiep,ma_phong_de_xuat,tu_ngay_de_xuat,den_ngay_de_xuat,ma_goi_de_xuat,gia_goi_de_xuat,ma_nv_de_xuat,luc_de_xuat)
 VALUES(@don,@ph,@d,@den,1,1800000,1,@m);
 SET @pa=SCOPE_IDENTITY();
 BEGIN TRY EXEC dbo.qa_BR_ChuyenPhong @clock,@pa,1; THROW 55999,'missing consent',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55303 THROW; END CATCH;
 UPDATE dbo.PHUONG_AN_DOI_PHONG SET ket_qua_phan_hoi='DONG_Y',luc_phan_hoi=@m WHERE ma_phuong_an=@pa;
 DECLARE @before datetime2(7)=DATEADD(second,-1,@clock),@end datetime2(7)=DATEADD(hour,6,@clock);
 BEGIN TRY EXEC dbo.qa_BR_ChuyenPhong @before,@pa,1; THROW 55999,'before 08',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55304 THROW; END CATCH;
 BEGIN TRY EXEC dbo.qa_BR_ChuyenPhong @end,@pa,1; THROW 55999,'at 14',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55304 THROW; END CATCH;
 IF @up=1 BEGIN
  BEGIN TRY EXEC dbo.qa_BR_ChuyenPhong @clock,@pa,1; THROW 55999,'guest upgrade',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55305 THROW; END CATCH;
  INSERT dbo.SU_CO_PHONG(ma_phong,ma_nv_ghi_nhan,thoi_diem_ghi_nhan,mo_ta,trang_thai) VALUES(@source,2,@m,N'QA sự cố phòng nguồn','MOI');
  DECLARE @sc int=SCOPE_IDENTITY(); UPDATE dbo.PHUONG_AN_DOI_PHONG SET ma_su_co=@sc WHERE ma_phuong_an=@pa;
 END;
 BEGIN TRY EXEC dbo.qa_BR_ChuyenPhong @clock,@pa,1; THROW 55999,'dirty accepted',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55307 THROW; END CATCH;
 IF NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_chang=@cu AND gio_ra_thuc_te IS NULL) OR EXISTS(SELECT 1 FROM dbo.VAN_HANH_PHONG WHERE ma_chang=@cu AND ma_phong_dich=@ph) THROW 55999,'partial move',1;
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
 VALUES(6,@ph,DATEADD(day,-2,@d),DATEADD(day,-1,@d),1350000,DATEADD(day,-2,@m),DATEADD(day,-1,@m),'TRUC_TIEP',1,1);
 SET @prev=SCOPE_IDENTITY();
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao) VALUES(@ph,@prev,1,DATEADD(day,-1,@m),1,DATEADD(day,-1,@m));
 SET @bg=SCOPE_IDENTITY();
 INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,luc_hoan_tat,ma_nv_hoan_tat) VALUES(@bg,1,DATEADD(day,-1,@m),'DA_DON',DATEADD(hour,-1,@m),2);

 IF @up=1 BEGIN
  DECLARE @alt int,@altChang int,@altBg int;
  INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES('QA-CH4-ALT',2,'DANG_KINH_DOANH'); SET @alt=SCOPE_IDENTITY();
  INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
  VALUES(6,@alt,DATEADD(day,-2,@d),DATEADD(day,-1,@d),1650000,DATEADD(day,-2,@m),DATEADD(day,-1,@m),'TRUC_TIEP',1,1); SET @altChang=SCOPE_IDENTITY();
  INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao) VALUES(@alt,@altChang,1,DATEADD(day,-1,@m),1,DATEADD(day,-1,@m)); SET @altBg=SCOPE_IDENTITY();
  INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,luc_hoan_tat,ma_nv_hoan_tat) VALUES(@altBg,1,DATEADD(day,-1,@m),'DA_DON',DATEADD(hour,-1,@m),2);
  BEGIN TRY EXEC dbo.qa_BR_ChuyenPhong @clock,@pa,1; THROW 55999,'same grade available',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55305 THROW; END CATCH;
  UPDATE dbo.PHONG SET trang_thai_kinh_doanh='NGUNG_KINH_DOANH' WHERE ma_phong=@alt;
  SET @clock=DATEADD(second,-1,@end);
 END;
 EXEC dbo.qa_BR_ChuyenPhong @clock,@pa,1;
 IF NOT EXISTS(SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_don=2 AND ma_phong=@ph AND ma_chang=@cu)
 OR (SELECT COUNT(*) FROM dbo.CHANG_LUU_TRU WHERE ma_don=2)<>1
 OR NOT EXISTS(SELECT 1 FROM dbo.HOA_DON_PHONG WHERE ma_hoa_don_phong=@mahd AND ma_chang=@cu)
 OR NOT EXISTS(SELECT 1 FROM dbo.VAN_HANH_PHONG b JOIN dbo.VAN_HANH_PHONG d ON d.ma_phieu_ban_giao=b.ma_phieu_vh WHERE b.ma_chang=@cu AND b.ma_chang_dich=@cu AND b.ma_phong_dich=@ph AND d.trang_thai='CHO_DON') THROW 55999,'package move state',1;
 DROP PROCEDURE dbo.qa_BR_ChuyenPhong; SELECT @up AS upgrade,@clock AS accepted_at,1800000 AS unchanged_package_price; PRINT 'PASS rank, consent, time, handover and invoice';