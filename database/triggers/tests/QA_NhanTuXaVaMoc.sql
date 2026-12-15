-- Chỉ trên fixture mới. Bản sao QA thay hai lần đọc đồng hồ bằng tham số để thử đúng biên; không cấp EXECUTE cho ứng dụng.
SET NOCOUNT ON; SET XACT_ABORT ON; SET ARITHABORT ON; SET QUOTED_IDENTIFIER ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' OR OBJECT_ID('dbo.usp_BR_DongNoShow') IS NULL THROW 55990,'QA only',1;
IF OBJECT_ID('dbo.qa_BR_CheckInTaiMoc') IS NOT NULL OR EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=2) THROW 55990,'use fresh QA',1;
DECLARE @body nvarchar(max)=OBJECT_DEFINITION(OBJECT_ID('dbo.usp_TV2_CheckInTrucTiep'));
DECLARE @expr nvarchar(120)=N'CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7))';
IF (LEN(@body)-LEN(REPLACE(@body,@expr,'')))/LEN(@expr)<>2 THROW 55990,'clock expression changed',1;
SET @body=REPLACE(REPLACE(REPLACE(@body,'dbo.usp_TV2_CheckInTrucTiep','dbo.qa_BR_CheckInTaiMoc'),'@MaDon int, @MaLeTan int,','@MocQA datetime2(7), @MaDon int, @MaLeTan int,'),@expr,'@MocQA'); EXEC(@body);
BEGIN TRY
 DECLARE @bg int,@lh int,@gio datetime2(0)=(SELECT MAX(gio_check_in_thong_bao) FROM dbo.XAC_NHAN_DON WHERE ma_don=2),@late datetime2(7),@boundary datetime2(7);
 SET @late=DATEADD(hour,7,@gio); SET @boundary=DATEADD(hour,12,@gio);
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao) VALUES(3,2,1,'20261203 11:35',1,'20261203 11:35');
 SET @bg=SCOPE_IDENTITY();
 INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,luc_hoan_tat,ma_nv_hoan_tat) VALUES(@bg,1,'20261203 11:35','DA_DON','20261203 12:00',2);
 BEGIN TRY EXEC dbo.qa_BR_CheckInTaiMoc @late,2,1,-1; THROW 55999,'no consent',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55330 THROW; END CATCH;
 BEGIN TRY EXEC dbo.qa_BR_CheckInTaiMoc @boundary,2,1; THROW 55999,'12h accepted',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>53035 THROW; END CATCH;
 EXEC dbo.usp_BR_GhiLienHeNhanPhong 2,1,'DIEN_THOAI','DONG_Y_NHAN_TU_XA';
 SELECT @lh=MAX(ma_lien_he) FROM dbo.LICH_SU_LIEN_HE WHERE ma_don=2 AND ket_qua='DONG_Y_NHAN_TU_XA';
 EXEC dbo.qa_BR_CheckInTaiMoc @late,2,1,@lh;
 IF NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=2 AND hinh_thuc_bat_dau='TU_XA' AND gio_vao_thuc_te=@late AND gio_ra_thuc_te IS NULL) THROW 55999,'remote segment missing',1;
 BEGIN TRY EXEC dbo.usp_BR_DongNoShow 2,1; THROW 55999,'no show after checkin',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55334 THROW; END CATCH;
 IF EXISTS(SELECT 1 FROM (VALUES('THUONG',0,300),('THUONG',1,0),('LE',0,1000)) x(ky,mien,expected) WHERE ISNULL(dbo.ufn_TV2_TinhMucCocBao(1000,x.ky,x.mien),-1)<>x.expected) THROW 55999,'deposit rate',1;
 PRINT 'PASS R1 remote consent required; +7h open, +12h refused; no-show refuses checked-in order. PASS rates 0/30/100';
END TRY BEGIN CATCH DROP PROCEDURE dbo.qa_BR_CheckInTaiMoc; THROW; END CATCH;
DROP PROCEDURE dbo.qa_BR_CheckInTaiMoc;