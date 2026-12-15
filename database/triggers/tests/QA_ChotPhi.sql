-- Fixture mới. Ghi phí trên chặng theo đêm, chốt và chạy lại bằng cùng mã chặng.
SET NOCOUNT ON; SET ARITHABORT ON; SET QUOTED_IDENTIFIER ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%' OR OBJECT_ID('dbo.tr_BR_DongPhiDungNguon') IS NULL THROW 55990,'QA only',1;
IF EXISTS(SELECT 1 FROM dbo.HOA_DON_PHONG WHERE ma_chang=3) THROW 55990,'fresh fixture required',1;
DECLARE @sv int,@phi int,@h int,@r int,@price decimal(19,0)=27000;
INSERT dbo.DICH_VU(ten_dich_vu,don_vi_tinh,co_tinh_phi,gia_hien_hanh,trang_thai) VALUES(N'QA dịch vụ',N'lần',1,@price,'HOAT_DONG'); SET @sv=SCOPE_IDENTITY();
INSERT dbo.PHAT_SINH_CHANG(ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,thuoc_goi,tinh_phi,thoi_diem_su_dung,ma_nv_ghi_nhan,trang_thai)
VALUES(3,@sv,2,@price,0,1,'20261212 10:00',2,'CHO_XAC_NHAN'); SET @phi=SCOPE_IDENTITY();
EXEC dbo.usp_TV4_ChotHoaDonPhong 3,3,1,@h OUTPUT,0;
BEGIN TRY INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_hoa_don_phong,dien_giai,so_luong,don_gia,ma_phat_sinh) VALUES(@h,N'QA',2,@price,@phi); THROW 55999,'unconfirmed charge',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55366 THROW; END CATCH;
BEGIN TRY EXEC dbo.usp_TV4_ChotHoaDonPhong 3,3,0,@h OUTPUT,0; THROW 55999,'pending fee accepted',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>54024 THROW; END CATCH;
UPDATE dbo.PHAT_SINH_CHANG SET trang_thai='DA_XAC_NHAN',luc_xac_nhan='20261212 10:01' WHERE ma_phat_sinh=@phi;
UPDATE dbo.DICH_VU SET gia_hien_hanh=45000 WHERE ma_dich_vu=@sv;
EXEC dbo.usp_TV4_ChotHoaDonPhong 3,3,0,@h OUTPUT,1;
EXEC @r=dbo.usp_TV4_ChotHoaDonPhong 3,3,0,@h OUTPUT,0;
IF @r<>1 OR (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_phat_sinh=@phi AND don_gia=@price AND so_luong=2)<>1 THROW 55999,'snapshot or duplicate',1;
PRINT 'PASS F1 pending refused 55366/54024, historical fee 2 x 27000 kept after catalog update to 45000, repeat does not duplicate';