-- Chạy sau 001, 002, 003, 000 trên fixture chương 4 mới. Không chạy lại trên dữ liệu đã dùng.
SET NOCOUNT ON; SET XACT_ABORT ON; SET ARITHABORT ON; SET QUOTED_IDENTIFIER ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' OR OBJECT_ID('dbo.usp_BR_HoanCocDenTre') IS NULL THROW 55990,'QA only',1;
IF EXISTS(SELECT 1 FROM dbo.KHOAN_COC WHERE ma_giao_dich_coc='QA-CH4-LATE') THROW 55990,'use fresh QA',1;
DECLARE @m datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),@tu date,@den date,@other int,@coc int,@hold int,@gio datetime2(0);
SET @tu=DATEADD(day,3,CONVERT(date,@m)); SET @den=DATEADD(day,2,@tu); SET @gio=DATEADD(hour,14,CONVERT(datetime2(0),@tu));
UPDATE dbo.DON_DAT_PHONG SET ngay_den=@tu,ngay_di=@den,trang_thai='CHO_LE_TAN_XAC_NHAN' WHERE ma_don=4;
UPDATE dbo.LUOT_GIU_PHONG SET luc_giu=DATEADD(minute,-31,@m),luc_khach_dong_y=DATEADD(minute,-30,@m),ngay_den_giu=@tu,ngay_di_giu=@den WHERE ma_giu=3;
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(1,1,@tu,@den);
SET @other=SCOPE_IDENTITY();
EXEC dbo.usp_TV2_GiuPhong @other,1,1;
SELECT @hold=ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@other;
EXEC dbo.usp_TV4_NhanCoc 4,'QA-CH4-LATE',100,'CHUYEN_KHOAN',3,@coc OUTPUT,0;
BEGIN TRY EXEC dbo.usp_TV2_XacNhanDonLanDau 4,3,1,@gio; THROW 55999,'late revived hold',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>53022 THROW; END CATCH;
EXEC dbo.usp_BR_HoanCocDenTre 3,@coc,3;
BEGIN TRY EXEC dbo.usp_BR_HoanCocDenTre 3,@coc,3; THROW 55999,'duplicate refund',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55353 THROW; END CATCH;
IF NOT EXISTS(SELECT 1 FROM dbo.XU_LY_COC WHERE ma_coc=@coc AND loai_xu_ly='HOAN' AND so_tien=100)
OR EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=4)
OR NOT EXISTS(SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_giu=@hold AND ly_do_ket_thuc IS NULL)
THROW 55999,'late refund changed other order',1;
PRINT 'PASS L1 expired hold refuses confirmation, 100 refunded once, competing hold still open';