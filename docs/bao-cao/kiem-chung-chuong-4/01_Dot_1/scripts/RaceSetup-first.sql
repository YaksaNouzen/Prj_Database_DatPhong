SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%Race' THROW 55990,'QA only',1;
DECLARE @now datetime2(7)=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
IF dbo.ufn_BR_GioChuyenPhong(@now)=0 THROW 55990,'Outside business window',1;
DECLARE @d date=CONVERT(date,@now), @den date, @p1 int, @p2 int, @pd int, @don1 int, @don2 int, @prev int, @bg int;
SET @den=DATEADD(day,1,@d);
BEGIN TRAN;
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES('QA-RACE-A',1,'DANG_KINH_DOANH'); SET @p1=SCOPE_IDENTITY();
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES('QA-RACE-B',1,'DANG_KINH_DOANH'); SET @p2=SCOPE_IDENTITY();
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES('QA-RACE-D',1,'DANG_KINH_DOANH'); SET @pd=SCOPE_IDENTITY();
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(1,1,DATEADD(day,-1,@d),@den); SET @don1=SCOPE_IDENTITY();
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(2,1,DATEADD(day,-1,@d),@den); SET @don2=SCOPE_IDENTITY();
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
VALUES(@don1,@p1,DATEADD(day,-1,@d),@den,800000,DATEADD(day,-1,@now),'TRUC_TIEP',1),
      (@don2,@p2,DATEADD(day,-1,@d),@den,800000,DATEADD(day,-1,@now),'TRUC_TIEP',1);
UPDATE dbo.DON_DAT_PHONG SET trang_thai='DANG_O' WHERE ma_don IN (@don1,@don2);
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
VALUES(6,@pd,DATEADD(day,-2,@d),DATEADD(day,-1,@d),1350000,DATEADD(day,-2,@now),DATEADD(day,-1,@now),'TRUC_TIEP',1,1);
SET @prev=SCOPE_IDENTITY();
INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao)
VALUES(@pd,@prev,1,DATEADD(day,-1,@now),1,DATEADD(day,-1,@now));
SET @bg=SCOPE_IDENTITY();
INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,luc_hoan_tat,ma_nv_hoan_tat)
VALUES(@bg,1,DATEADD(day,-1,@now),'DA_DON',DATEADD(hour,-1,@now),2);
INSERT dbo.PHUONG_AN_DOI_PHONG(ma_don_truc_tiep,ma_phong_de_xuat,tu_ngay_de_xuat,den_ngay_de_xuat,don_gia_dem_de_xuat,ma_nv_de_xuat,luc_de_xuat,ket_qua_phan_hoi,luc_phan_hoi)
VALUES(@don1,@pd,@d,@den,800000,1,DATEADD(second,-2,@now),'DONG_Y',DATEADD(second,-1,@now)),
      (@don2,@pd,@d,@den,800000,1,DATEADD(second,-2,@now),'DONG_Y',DATEADD(second,-1,@now));
COMMIT;
SELECT @@SPID AS setup_spid, @don1 AS order_a, @don2 AS order_b, @p1 AS source_a, @p2 AS source_b,@pd AS destination;
SELECT ma_phuong_an,ma_don_truc_tiep FROM dbo.PHUONG_AN_DOI_PHONG WHERE ma_phong_de_xuat=@pd;
SELECT ma_don,ma_chang,ma_phong FROM dbo.v_TV2_PhongDangO WHERE ma_don IN (@don1,@don2);
