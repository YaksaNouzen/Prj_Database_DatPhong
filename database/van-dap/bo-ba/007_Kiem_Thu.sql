-- 007 | QA chức năng theo TV. Bật @Chay=1 trên DB QA trống riêng đã chạy 001 → 003.
-- Fixture được giữ trong QA để chạy lại Q01–Q20 và mở view. Mỗi lệnh từ chối phải báo đúng lỗi.
-- Đây là dữ liệu tối thiểu cho ca thử; không dùng làm seed chính thức.
DECLARE @Chay bit=0;
IF @Chay=0 BEGIN PRINT N'007: đặt @Chay=1 trên DB QA trống.'; RETURN; END;
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ARITHABORT ON;
IF DB_ID()<=4 OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 OR NOT EXISTS(
 SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'HotelBooking.VanDap.003' AND CONVERT(nvarchar(40),value)=N'25-v3')
 THROW 56100,N'Chọn DB QA riêng đã cài 001 và 003 bản 25.',1;

IF EXISTS(SELECT 1 FROM sys.dm_db_partition_stats s JOIN sys.tables t ON t.object_id=s.object_id WHERE s.index_id IN(0,1) AND s.row_count>0)
 THROW 56200,N'Cần DB QA trống để chạy lại bộ test.',1;
DECLARE @Moc datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
DECLARE @HomNay date=CONVERT(date,@Moc),@Den date,@Di date,@Cu date,@Xong date,@SauGia date;
SELECT @Den=DATEADD(day,1,@HomNay),@Di=DATEADD(day,3,@HomNay),@Cu=DATEADD(day,-3,@HomNay),@Xong=DATEADD(day,-1,@HomNay),@SauGia=DATEADD(day,5,@HomNay);
DECLARE @Vai int,@VaiLeTan int,@QuanLy int,@LeTan int,@Khach int,@Luot int,@Hang int,@Phong int,@DonCho int,@DonXong int,@Tong int,@Chang int,@Hd int,@SuCo int,@Goc int;

-- Dùng chung | Chuẩn bị trong một giao dịch. Thu/hoàn/giữ thử qua các thủ tục bên dưới.
BEGIN TRY
 BEGIN TRAN;


 INSERT dbo.NHAN_VIEN(ho_ten,trang_thai,ma_vai_tro) VALUES(N'QA quản lý','HOAT_DONG','QUAN_LY'); SET @QuanLy=SCOPE_IDENTITY();
 INSERT dbo.NHAN_VIEN(ho_ten,trang_thai,ma_vai_tro) VALUES(N'QA lễ tân','HOAT_DONG','LE_TAN'); SET @LeTan=SCOPE_IDENTITY();
 INSERT dbo.KHACH_HANG(ho_ten,so_dien_thoai,trang_thai) VALUES(N'QA khách','0000000307','HOAT_DONG'); SET @Khach=SCOPE_IDENTITY();
 INSERT dbo.LUOT_LUU_TRU(ma_khach,che_do_thanh_toan) VALUES(@Khach,'RIENG'); SET @Luot=SCOPE_IDENTITY();
 INSERT dbo.HANG_PHONG(ten_hang,trang_thai,gia_co_so_dem) VALUES(N'QA Standard','MO_BAN',1350000); SET @Hang=SCOPE_IDENTITY();
 INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA30-TEST',@Hang,'DANG_KINH_DOANH'); SET @Phong=SCOPE_IDENTITY();
 INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(@Luot,@Hang,@Den,@Di); SET @DonCho=SCOPE_IDENTITY();
 INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,thoi_diem_dong,ly_do_dong,ma_nv_dong,hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
 VALUES(@Luot,@Hang,@Cu,@Xong,'DA_TRA',@Xong,'QA',@LeTan,'THEO_DEM','THUONG',1); SET @DonXong=SCOPE_IDENTITY();
 INSERT dbo.HOA_DON_TONG(ma_don_rieng,luc_lap,ma_nv_lap) VALUES(@DonXong,@Moc,@QuanLy); SET @Tong=SCOPE_IDENTITY();
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
 VALUES(@DonXong,@Phong,@Cu,@Xong,50,@Cu,@Xong,'TRUC_TIEP',@LeTan,@LeTan); SET @Chang=SCOPE_IDENTITY();
 UPDATE dbo.CHANG_LUU_TRU SET luc_lap_hd=@Moc,luc_gan_tong=@Moc WHERE ma_chang=@Chang; SET @Hd=@Chang;
 INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_chang,dien_giai,so_luong,don_gia) VALUES(@Hd,N'QA hai đêm',2,50);
 COMMIT;
END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;

-- TV5 | Quyền và kiểm toán giá cơ sở.
BEGIN TRY
 EXEC dbo.usp_TV5_CapNhatGiaCoSo @Hang,1500000,@LeTan;
 THROW 56202,N'Nhân viên không quản lý sửa được giá.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>55003 THROW; END CATCH;
EXEC dbo.usp_TV5_CapNhatGiaCoSo @Hang,1500000,@QuanLy;
IF NOT EXISTS(SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.HANG_PHONG' AND hanh_dong='DOI_GIA')
 THROW 56204,N'Thiếu audit giá cơ sở.',1;
PRINT N'PASS TV5: quyền và audit giá cơ sở';

-- TV1 | Hàm hoàn cọc, tra giá và phản hồi.
IF dbo.fn_TV1_TinhTienHoanThem(100,0,0,50)<>50 OR dbo.fn_TV1_TinhTienHoanThem(100,80,80,50)<>0 THROW 56205,N'Sai tiền hoàn thêm.',1;
EXEC dbo.usp_TV1_TraGiaLuuTru @Hang,@Den,@Di,@Moc;
BEGIN TRY
 EXEC dbo.usp_TV1_TraGiaLuuTru @Hang,@Di,@Den,@Moc;
 THROW 56206,N'Đã nhận kỳ đảo.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56010 THROW; END CATCH;
INSERT dbo.PHAN_HOI(ma_don,noi_dung,luc_gui) VALUES(@DonXong,N'QA sau trả',@Moc);
BEGIN TRY
 INSERT dbo.PHAN_HOI(ma_don,noi_dung,luc_gui) VALUES(@DonCho,N'QA chưa trả',@Moc);
 THROW 56207,N'Đã nhận phản hồi trước trả.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>51001 THROW; END CATCH;
IF (SELECT COUNT(*) FROM dbo.PHAN_HOI)<>1 THROW 56208,N'Phản hồi bị từ chối vẫn tồn tại.',1;
PRINT N'PASS TV1: hoàn thêm, tra giá, phản hồi trước trả 51001';

-- TV2 | Cọc 0/30/100, phòng trống trước giữ, đúng biên 30 phút và audit.
IF dbo.ufn_TV2_TinhMucCocBao(100,'LE',0)<>100 OR dbo.ufn_TV2_TinhMucCocBao(100,'THUONG',0)<>30
 OR dbo.ufn_TV2_TinhMucCocBao(100,'THUONG',1)<>0 OR dbo.ufn_TV2_TinhMucCocBao(100,'LE',1) IS NOT NULL
 THROW 56209,N'Sai biểu cọc.',1;
IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@Den,@Di,@Moc,NULL) WHERE ma_phong=@Phong)
 THROW 56210,N'Phòng phải trống trước giữ.',1;
EXEC dbo.usp_TV2_GiuPhong @DonCho,@Phong,@LeTan;
DECLARE @LucGiu datetime2(7)=(SELECT luc_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@DonCho);
IF @LucGiu IS NULL OR EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@Den,@Di,@LucGiu,NULL) WHERE ma_phong=@Phong)
 OR NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@Den,@Di,DATEADD(minute,30,@LucGiu),NULL) WHERE ma_phong=@Phong)
 THROW 56211,N'Sai hiệu lực ở biên đúng 30 phút.',1;
BEGIN TRY
 EXEC dbo.usp_TV2_GiuPhong @DonCho,@Phong,@LeTan;
 THROW 56212,N'Giữ trùng cùng đơn.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>53005 THROW; END CATCH;
IF (SELECT COUNT(*) FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@DonCho)<>1
 OR NOT EXISTS(SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND khoa_ban_ghi=CONVERT(nvarchar(11),@DonCho))
 THROW 56213,N'Thiếu lượt giữ hoặc nhật ký.',1;
PRINT N'PASS TV2: cọc, phòng, biên hết giữ, audit và giữ trùng 53005';

-- TV2 | Lịch xác nhận, bảo trì và chuyển phòng theo gói. Toàn bộ fixture phụ rollback.
DECLARE @PhongChan int,@PhongGoi int,@PhongDich int,@DonGoi int,@ChangGoi int,@DemSau date=DATEADD(day,1,@Den);
BEGIN TRY
 BEGIN TRAN;
 INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA30-CHAN',@Hang,'DANG_KINH_DOANH'); SET @PhongChan=SCOPE_IDENTITY();
 INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA30-GOI',@Hang,'DANG_KINH_DOANH'); SET @PhongGoi=SCOPE_IDENTITY();
 INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA30-DICH',@Hang,'DANG_KINH_DOANH'); SET @PhongDich=SCOPE_IDENTITY();
 INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,ma_phong_du_kien,hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
 VALUES(@Luot,@Hang,@Den,@Di,'DA_XAC_NHAN',@PhongChan,'THEO_DEM','THUONG',1);
 IF EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@Den,@Di,@Moc,NULL) WHERE ma_phong=@PhongChan)
   THROW 56223,N'Phòng xác nhận bị trả về là trống.',1;
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_nv_lap,luc_lap,loai_chan,tu_ngay,den_ngay,trang_thai,ghi_chu)
 VALUES(@PhongChan,@LeTan,@Moc,'THONG_THUONG',@Di,@SauGia,'CHAN_LICH',N'QA bảo trì');
 IF EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@Di,@SauGia,@Moc,NULL) WHERE ma_phong=@PhongChan)
   THROW 56224,N'Phòng bảo trì bị trả về là trống.',1;
 INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
 VALUES(@Luot,@Hang,@HomNay,@Di,'DANG_O','THEO_GOI','THUONG',1); SET @DonGoi=SCOPE_IDENTITY();
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
 VALUES(@DonGoi,@PhongGoi,@HomNay,@Di,@Moc,'TRUC_TIEP',@LeTan); SET @ChangGoi=SCOPE_IDENTITY();
 IF EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@Den,@DemSau,@Moc,NULL) WHERE ma_phong=@PhongGoi)
   THROW 56225,N'Phòng đang ở bị trả về là trống.',1;
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_phong_dich,ma_chang,ma_chang_dich,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao,ngay_doi_lich)
 VALUES(@PhongGoi,@PhongDich,@ChangGoi,@ChangGoi,@LeTan,@Moc,1,@Moc,@Den);
 IF EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@Den,@Di,@Moc,NULL) WHERE ma_phong=@PhongDich)
   OR NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang,@DemSau,@Di,@Moc,NULL) WHERE ma_phong=@PhongGoi)
   THROW 56226,N'Lịch gói chưa chuyển sang phòng đích theo bàn giao.',1;
 ROLLBACK;
END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
PRINT N'PASS TV2: lịch xác nhận, bảo trì, chặng và phòng đích sau bàn giao gói (rollback)';


-- TV3 | Hàm và proc tra sự cố, audit khi ghi quyết định.
INSERT dbo.SU_CO_PHONG(ma_phong,ma_nv_ghi_nhan,thoi_diem_ghi_nhan,mo_ta,trang_thai)
 VALUES(@Phong,@LeTan,@Moc,N'QA sự cố','MOI'); SET @SuCo=SCOPE_IDENTITY();
UPDATE dbo.SU_CO_PHONG SET trang_thai='DA_XU_LY',ma_nv_quyet_dinh=@QuanLy,luc_quyet_dinh=@Moc,noi_dung_quyet_dinh=N'QA đã duyệt' WHERE ma_su_co=@SuCo;
EXEC dbo.usp_TV3_LichSuSuCo @Phong;
BEGIN TRY
 EXEC dbo.usp_TV3_LichSuSuCo -1;
 THROW 56214,N'Tra phòng không tồn tại phải báo lỗi.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>53030 THROW; END CATCH;
IF NOT EXISTS(SELECT 1 FROM dbo.fn_TV3_SuCoPhong(@Phong) WHERE ma_su_co=@SuCo AND ma_nv_quyet_dinh=@QuanLy)
 OR EXISTS(SELECT 1 FROM dbo.fn_TV3_SuCoPhong(-1))
 OR (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.SU_CO_PHONG' AND khoa_ban_ghi=CONVERT(nvarchar(11),@SuCo))<>1
 THROW 56215,N'Sai sự cố hoặc nhật ký.',1;
PRINT N'PASS TV3: sự cố, quyết định, audit và mã phòng sai 53030';

-- TV4 | Thu trước riêng, thử lại cùng mã, hoàn dư đúng người; không ghi hoàn cọc.
EXEC dbo.usp_TV4_GhiThuTong @Tong,'TRA_TRUOC','QA30-PRE',200,'THE',@QuanLy,N'Người nộp';
EXEC dbo.usp_TV4_GhiThuTong @Tong,'TRA_TRUOC','QA30-PRE',200,'THE',@QuanLy,N'Người nộp';
SELECT @Goc=ma_khoan_thu FROM dbo.KHOAN_THU WHERE ma_giao_dich_thu='QA30-PRE';
UPDATE dbo.CHANG_LUU_TRU SET luc_chot=@Moc,ma_nv_chot=@QuanLy WHERE ma_chang=@Hd;
IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(@Tong) WHERE chi_phi=100 AND da_thu=200 AND so_con_phai_thu=-100)
 OR EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(-1)) THROW 56216,N'Sai dự thu hoặc số dư.',1;
BEGIN TRY
 EXEC dbo.usp_TV4_GhiThuTong NULL,'HOAN_THU_TRUOC','QA30-FAIL',100,'THE',@QuanLy,N'Người khác',@Goc;
 THROW 56217,N'Đã hoàn cho người không phải người nộp.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56043 THROW; END CATCH;
EXEC dbo.usp_TV4_GhiThuTong NULL,'HOAN_THU_TRUOC','QA30-REF',100,'THE',@QuanLy,N'Người nộp',@Goc;
BEGIN TRY
 EXEC dbo.usp_TV4_GhiThuTong NULL,'HOAN_THU_TRUOC','QA30-EXTRA',1,'THE',@QuanLy,N'Người nộp',@Goc;
 THROW 56218,N'Đã hoàn quá số dư.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56047 THROW; END CATCH;
BEGIN TRY
 UPDATE dbo.CHI_TIET_HOA_DON_PHONG SET don_gia=99 WHERE ma_chang=@Hd;
 THROW 56219,N'Đã sửa dòng hóa đơn đã chốt.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>54121 THROW; END CATCH;
IF @@TRANCOUNT<>0 OR (SELECT COUNT(*) FROM dbo.KHOAN_THU)<>2 OR EXISTS(SELECT 1 FROM dbo.KHOAN_COC WHERE da_dung_vao_tong=1 OR ma_qt_dong_don IS NOT NULL)
 OR NOT EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(@Tong) WHERE da_hoan=100 AND so_con_phai_thu=0)
 OR NOT EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_chang=@Hd AND don_gia=50)
 THROW 56220,N'Ca sai để lại giao dịch hoặc đổi dữ liệu.',1;
PRINT N'PASS TV4: thu lại cùng mã, hoàn dư, rollback 56043/56047 và khóa 54121';

-- Dùng chung | CHECK nguồn XOR và UNIQUE một hóa đơn phòng mỗi chặng.
BEGIN TRY
 INSERT dbo.HOA_DON_TONG(ma_luot_chung,ma_don_rieng,luc_lap,ma_nv_lap) VALUES(@Luot,@DonCho,@Moc,@QuanLy);
 THROW 56221,N'Đã nhận hai nguồn của tổng.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 OR ERROR_MESSAGE() NOT LIKE '%CK_HDT_nguon%' THROW; END CATCH;
PRINT N'PASS CHECK XOR 547';
SELECT @Phong AS phong, @DonCho AS don_cho, @DonXong AS don_da_tra, @Tong AS hoa_don_tong, @Moc AS moc_thu;

-- TV2/TV4 | Ca phụ thu lễ: báo giá, chốt, chuyển chặng, chạy lại, CHUNG/RIENG.
DECLARE @LeNgay date=DATEADD(day,8,CONVERT(date,SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'));
DECLARE @LeSo int=1,@LeDon int,@LeGiu int,@LeXn int,@LeChang int,@LeHd int,@LeTong int,@LeLuong int,@LeCong bigint,
        @LePhongMoi int,@LeHdMoi int,@LeCoc int,@LeThuTruoc int=(SELECT COUNT(*) FROM dbo.KHOAN_THU);
DECLARE @LeMoc datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
INSERT dbo.DICH_VU(ten_dich_vu,don_vi_tinh,co_tinh_phi,gia_hien_hanh,trang_thai,ma_nghiep_vu)
VALUES(N'Phụ thu ngày lễ',N'đêm',1,200000,'HOAT_DONG','PHU_THU_NGAY_LE');
INSERT dbo.LICH_NGAY_LE(ngay_le,ten_dip_le,nguon_lich,ma_nv_xac_nhan,luc_xac_nhan)
VALUES(@LeNgay,N'Lễ QA 1',N'Giả',@QuanLy,DATEADD(minute,-1,@LeMoc)),(DATEADD(day,1,@LeNgay),N'Lễ QA 2',N'Giả',@QuanLy,DATEADD(minute,-1,@LeMoc));
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA25-DOI',@Hang,'DANG_KINH_DOANH'); SET @LePhongMoi=SCOPE_IDENTITY();
CREATE TABLE #QA25Bao(ma_phong int,so_phong nvarchar(20),ten_hang nvarchar(150),don_gia decimal(38,0),
 tien_phong decimal(38,0),so_dem_le int,phu_thu_ngay_le int,gia_tham_khao decimal(38,0),tang_dich_vu bit);
WHILE @LeSo<=2
BEGIN
 DECLARE @LeDen date=DATEADD(day,CASE WHEN @LeSo=1 THEN 0 ELSE -1 END,@LeNgay),
         @LeDi date=DATEADD(day,@LeSo,@LeNgay),@LeLuot int,@LeMode varchar(5),@LeThu datetime2(0);
 SET @LeMode=CASE WHEN @LeSo=1 THEN 'RIENG' ELSE 'CHUNG' END;
 INSERT dbo.LUOT_LUU_TRU(ma_khach,che_do_thanh_toan) VALUES(@Khach,@LeMode); SET @LeLuot=SCOPE_IDENTITY();
 TRUNCATE TABLE #QA25Bao;
 INSERT #QA25Bao EXEC dbo.usp_TV1_TraGiaLuuTru @Hang,@LeDen,@LeDi,@LeMoc;
 IF NOT EXISTS(SELECT 1 FROM #QA25Bao WHERE so_dem_le=@LeSo AND phu_thu_ngay_le=@LeSo*200000)
  THROW 56510,N'Báo trước phụ thu sai.',1;
 INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(@LeLuot,@Hang,@LeDen,@LeDi); SET @LeDon=SCOPE_IDENTITY();
 IF @LeSo=1
 BEGIN TRY
    EXEC dbo.usp_TV2_GiuPhong @LeDon,@Phong,@LeTan;
    THROW 56511,N'Đã tự chọn cơ sở cọc lễ.',1;
 END TRY BEGIN CATCH IF ERROR_NUMBER()<>53010 THROW; END CATCH;
 -- Khoản 100.000 là dữ liệu QA do người gọi nhập để thử luồng, không phải chính sách.
 EXEC dbo.usp_TV2_GiuPhong @LeDon,@Phong,@LeTan,@MucCocKyLeDaDuyet=100000;
 SELECT @LeGiu=ma_giu,@LeCong=don_gia_dem_da_bao*DATEDIFF(day,ngay_den_giu,ngay_di_giu)+200000*so_dem_le_da_bao,
        @LeThu=luc_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@LeDon;
 UPDATE dbo.LUOT_GIU_PHONG
 SET luc_khach_dong_y=@LeThu,gio_dong_som=@LeThu,ly_do_ket_thuc='XAC_NHAN_DAT'
 WHERE ma_giu=@LeGiu;
 INSERT dbo.XAC_NHAN_DON(lan_xac_nhan,ma_giu,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,
                         don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
 SELECT 1,@LeGiu,@LeThu,@LeTan,@LeDen,don_gia_dem_da_bao,@LeCong,100000 FROM dbo.LUOT_GIU_PHONG WHERE ma_giu=@LeGiu;
 SET @LeXn=SCOPE_IDENTITY();
 BEGIN TRY
    UPDATE dbo.LUOT_GIU_PHONG SET so_dem_le_da_bao=0 WHERE ma_giu=@LeGiu;
    THROW 56512,N'Đã thay báo giá chốt.',1;
 END TRY BEGIN CATCH IF ERROR_NUMBER()<>56500 THROW; END CATCH;
 INSERT dbo.HOA_DON_TONG(ma_luot_chung,ma_don_rieng,luc_lap,ma_nv_lap)
 VALUES(CASE WHEN @LeMode='CHUNG' THEN @LeLuot END,CASE WHEN @LeMode='RIENG' THEN @LeDon END,@LeThu,@QuanLy);
 SET @LeTong=SCOPE_IDENTITY();
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
 VALUES(@LeDon,@Phong,@LeDen,@LeNgay,@LeDen,@LeNgay,'TRUC_TIEP',@LeTan,@LeTan); SET @LeChang=SCOPE_IDENTITY();
 UPDATE dbo.CHANG_LUU_TRU SET luc_lap_hd=@LeThu,luc_gan_tong=@LeThu WHERE ma_chang=@LeChang; SET @LeHd=@LeChang;
 EXEC dbo.usp_VD25_GhiPhuThuNgayLe @LeXn,@LeHd,@LeTan;
 EXEC dbo.usp_VD25_GhiPhuThuNgayLe @LeXn,@LeHd,@LeTan;
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
 VALUES(@LeDon,@LePhongMoi,@LeNgay,@LeDi,@LeNgay,'CHUYEN_PHONG',@LeTan); SET @LeChang=SCOPE_IDENTITY();
 UPDATE dbo.CHANG_LUU_TRU SET luc_lap_hd=@LeThu,luc_gan_tong=@LeThu WHERE ma_chang=@LeChang; SET @LeHdMoi=@LeChang;
 EXEC dbo.usp_VD25_GhiPhuThuNgayLe @LeXn,@LeHdMoi,@LeTan;
 IF (SELECT COUNT(*) FROM dbo.PHAT_SINH_CHANG WHERE ma_xac_nhan_phu_thu=@LeXn)<>1
 OR NOT EXISTS(SELECT 1 FROM dbo.PHAT_SINH_CHANG f JOIN dbo.CHI_TIET_HOA_DON_PHONG l ON l.ma_phat_sinh=f.ma_phat_sinh
               WHERE f.ma_xac_nhan_phu_thu=@LeXn AND l.ma_chang=@LeHd AND l.so_luong=@LeSo AND l.don_gia=200000)
 THROW 56513,N'Phụ thu bị lặp, sai chặng hoặc sai giá.',1;
 INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
 VALUES(@LeDon,CONCAT('QA25-COC-',@LeSo),100000,'THE',@LeThu,@QuanLy); SET @LeCoc=SCOPE_IDENTITY();
 UPDATE dbo.CHANG_LUU_TRU SET luc_chot=@LeThu,ma_nv_chot=@QuanLy WHERE ma_chang IN(@LeHd,@LeHdMoi);
 IF @LeSo=1
 BEGIN
    UPDATE dbo.CHANG_LUU_TRU SET gio_ra_thuc_te=@LeDi,ma_nv_dong=@LeTan WHERE ma_chang=@LeHdMoi;
    UPDATE dbo.DON_DAT_PHONG SET trang_thai='DA_TRA',thoi_diem_dong=@LeDi,ly_do_dong='QA',ma_nv_dong=@LeTan,
        loai_ky_ap_dung='LE',mien_coc_ap_dung=0,hinh_thuc_tinh_gia='THEO_DEM' WHERE ma_don=@LeDon;
    EXEC dbo.usp_VD25_QuyetToanCoc @LeTong,'QA25-CAN-1',@QuanLy;
    EXEC dbo.usp_VD25_QuyetToanCoc @LeTong,'QA25-CAN-1',@QuanLy;
    IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(@LeTong) WHERE da_can=100000 AND chi_phi=200000)
      THROW 56515,N'Cấn RIENG sai tổng.',1;
 END;
 IF (SELECT COUNT(*) FROM dbo.KHOAN_THU)<>@LeThuTruoc THROW 56515,N'Cấn cọc sinh thu mới.',1;
 PRINT CONCAT(N'PASS QA25 ',@LeMode,N': ',@LeSo,N' đêm lễ, báo/chốt, thử lại, đổi chặng, cấn tổng');
 SET @LeSo+=1;
END;
DROP TABLE #QA25Bao;

-- TV4 | CHUNG nhiều đơn, một đơn nhiều chặng, mã chứng từ ngoài và chặng chưa lập.
DECLARE @ChungLuot int=(SELECT ma_luot_chung FROM dbo.HOA_DON_TONG WHERE ma_hoa_don_tong=@LeTong);
DECLARE @D2 int,@C2 int,@C3 int,@RiengKhac int;
DECLARE @GioD1 date=DATEADD(day,3,@LeNgay),@GioD2 date=DATEADD(day,5,@LeNgay);
UPDATE dbo.CHANG_LUU_TRU SET gio_ra_thuc_te=@GioD1,ma_nv_dong=@LeTan WHERE ma_chang=@LeHdMoi;
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di)
VALUES(@ChungLuot,@Hang,@GioD1,@GioD2); SET @D2=SCOPE_IDENTITY();
UPDATE dbo.DON_DAT_PHONG SET trang_thai='DA_TRA',thoi_diem_dong=CASE WHEN ma_don=@LeDon THEN @GioD1 ELSE @GioD2 END,ly_do_dong='QA',ma_nv_dong=@LeTan WHERE ma_don IN(@LeDon,@D2);
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
VALUES(@D2,@Phong,@GioD1,@GioD2,@GioD1,@GioD2,'TRUC_TIEP',@LeTan,@LeTan); SET @C2=SCOPE_IDENTITY();
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
VALUES(@D2,@Phong,@GioD2,DATEADD(day,1,@GioD2),@GioD2,@GioD2,'GIA_HAN',@LeTan,@LeTan); SET @C3=SCOPE_IDENTITY();
BEGIN TRY
 INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_chang,dien_giai,so_luong,don_gia) VALUES(@C2,N'Chưa có đầu',1,700000);
 THROW 56620,N'Đã nhận chi tiết trước khi lập hóa đơn.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56600 THROW; END CATCH;
BEGIN TRY
 INSERT dbo.DIEU_CHINH_HOA_DON(ma_chang,so_tien_dieu_chinh,ly_do,ma_nv_ghi_nhan,thoi_diem_ghi_nhan)
 VALUES(@C2,-10000,N'Chưa có đầu',@QuanLy,@Moc);
 THROW 56621,N'Đã nhận điều chỉnh trước khi lập hóa đơn.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56601 THROW; END CATCH;
BEGIN TRY
 UPDATE dbo.CHANG_LUU_TRU SET luc_gan_tong=@Moc WHERE ma_chang=@C2;
 THROW 56622,N'Đã gắn chặng chưa lập vào tổng.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 OR ERROR_MESSAGE() NOT LIKE '%CK_CHANG_HD_ton_tai%' THROW; END CATCH;
IF EXISTS(SELECT 1 FROM dbo.v_TV4_BangKeHoaDonPhong WHERE ma_chang IN(@C2,@C3))
 THROW 56623,N'Bảng kê nhận chặng chưa lập.',1;
SELECT @RiengKhac=ma_hoa_don_tong FROM dbo.HOA_DON_TONG WHERE ma_don_rieng=@DonXong;
BEGIN TRY
 EXEC dbo.usp_VD25_GanChangVaoTong @C2,@RiengKhac;
 THROW 56624,N'Gắn nhầm tổng RIENG của đơn khác.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56604 THROW; END CATCH;
UPDATE dbo.CHANG_LUU_TRU SET luc_lap_hd=@Moc,luc_gan_tong=CASE WHEN @LeThu>@Moc THEN @LeThu ELSE @Moc END WHERE ma_chang IN(@C2,@C3);
INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_chang,dien_giai,so_luong,don_gia) VALUES(@C2,N'Chi phí D2',1,600000);
INSERT dbo.DIEU_CHINH_HOA_DON(ma_chang,so_tien_dieu_chinh,ly_do,ma_nv_ghi_nhan,thoi_diem_ghi_nhan)
VALUES(@C3,-1000,N'Điều chỉnh nháp QA',@QuanLy,@Moc);
BEGIN TRY
 UPDATE dbo.CHANG_LUU_TRU SET luc_lap_hd=NULL,luc_gan_tong=NULL WHERE ma_chang=@C2;
 THROW 56625,N'Đã bỏ đầu khi còn chi tiết.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56602 THROW; END CATCH;
BEGIN TRY
 UPDATE dbo.CHANG_LUU_TRU SET luc_lap_hd=NULL,luc_gan_tong=NULL WHERE ma_chang=@C3;
 THROW 56626,N'Đã bỏ đầu khi còn điều chỉnh.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56602 THROW; END CATCH;
UPDATE dbo.CHANG_LUU_TRU SET ma_chung_tu_phong=N'QA-SO-CU-27',luc_chot=@Moc,ma_nv_chot=@QuanLy WHERE ma_chang=@C2;
BEGIN TRY
 UPDATE dbo.CHANG_LUU_TRU SET ma_chung_tu_phong=N'QA-SO-CU-27' WHERE ma_chang=@C3;
 THROW 56627,N'Đã tái dùng số chứng từ.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER() NOT IN(2601,2627) THROW; END CATCH;
BEGIN TRY
 UPDATE dbo.CHANG_LUU_TRU SET ma_chung_tu_phong=NULL WHERE ma_chang=@C2;
 THROW 56628,N'Đã bỏ số chứng từ đã ghi.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56603 THROW; END CATCH;
BEGIN TRY
 UPDATE dbo.HOA_DON_TONG SET ma_luot_chung=NULL,ma_don_rieng=@D2 WHERE ma_hoa_don_tong=@LeTong;
 THROW 56629,N'Đã đổi nguồn tổng làm lẫn hai đơn.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56604 THROW; END CATCH;
BEGIN TRY
 UPDATE dbo.DON_DAT_PHONG SET ma_luot=@Luot WHERE ma_don=@D2;
 THROW 56631,N'Đã chuyển lượt của đơn có hóa đơn CHUNG.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56604 THROW; END CATCH;
BEGIN TRY
 UPDATE dbo.CHI_TIET_HOA_DON_PHONG SET ma_chang=@C3 WHERE ma_chang=@C2;
 THROW 56632,N'Đã chuyển dòng tiền của hóa đơn chốt.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>54121 THROW; END CATCH;
UPDATE dbo.DON_DAT_PHONG SET loai_ky_ap_dung='LE',mien_coc_ap_dung=0,hinh_thuc_tinh_gia='THEO_DEM' WHERE ma_don=@LeDon;
UPDATE dbo.CHANG_LUU_TRU SET luc_chot=@Moc,ma_nv_chot=@QuanLy WHERE ma_chang=@C3;
EXEC dbo.usp_VD25_QuyetToanCoc @LeTong,'QA25-CAN-2',@QuanLy;
EXEC dbo.usp_VD25_QuyetToanCoc @LeTong,'QA25-CAN-2',@QuanLy;
IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(@LeTong) WHERE chi_phi=1000000 AND da_can=100000 AND so_con_phai_thu=900000)
 OR (SELECT COUNT(DISTINCT ma_don) FROM dbo.v_TV4_BangKeHoaDonPhong WHERE ma_hoa_don_tong=@LeTong)<>2
 OR (SELECT COUNT(*) FROM dbo.v_TV4_BangKeHoaDonPhong WHERE ma_hoa_don_tong=@LeTong AND ma_don=@LeDon)<>2
 OR (SELECT COUNT(*) FROM dbo.KHOAN_THU)<>@LeThuTruoc
 THROW 56630,N'Tổng CHUNG sai hoặc cấn phát sinh khoản thu.',1;
PRINT N'PASS QA25: CHUNG hai đơn trả khác ngày, một đơn nhiều chặng, 1.000.000 - 100.000 = 900.000';
PRINT N'PASS QA25: chặn chi tiết/điều chỉnh/chứng từ thiếu đầu, chặn gắn nhầm tổng và giữ số ngoài';

-- TV4 | 25 bảng: cọc dư thường/lễ, CHUNG ưu tiên cọc lễ trả sớm, hủy và no-show.
DECLARE @P25 int=1,@L25 int,@T25 int,@D25 int,@C25 int,@I25 int,@N25 date=DATEADD(day,-20,CONVERT(date,@Moc)),
        @Le25 varchar(12),@Rc25 varchar(100),@Ct25 varchar(100),@SoThu25 int=(SELECT COUNT(*) FROM dbo.KHOAN_THU);
WHILE @P25<=6
BEGIN
 SET @Le25=CASE WHEN @P25=1 THEN 'THUONG' ELSE 'LE' END;
 SET @Rc25=CONCAT('QA25-DU-',@P25);
 INSERT dbo.LUOT_LUU_TRU(ma_khach,che_do_thanh_toan) VALUES(@Khach,CASE WHEN @P25>=3 THEN 'CHUNG' ELSE 'RIENG' END);
 SET @L25=SCOPE_IDENTITY();
 SET @I25=1;
 WHILE @I25<=CASE WHEN @P25>=3 THEN 2 ELSE 1 END
 BEGIN
  INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,thoi_diem_dong,ly_do_dong,ma_nv_dong,
                           hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
  VALUES(@L25,@Hang,@N25,DATEADD(day,3,@N25),'DA_TRA',DATEADD(day,CASE WHEN @P25=6 THEN 3 ELSE 1 END,@N25),'QA',@LeTan,
         'THEO_DEM',CASE WHEN @I25=2 THEN 'THUONG' ELSE @Le25 END,0);
  SET @D25=SCOPE_IDENTITY();
  IF @I25=1
  BEGIN
   INSERT dbo.HOA_DON_TONG(ma_luot_chung,ma_don_rieng,luc_lap,ma_nv_lap)
   VALUES(CASE WHEN @P25>=3 THEN @L25 END,CASE WHEN @P25<3 THEN @D25 END,@Moc,@QuanLy);
   SET @T25=SCOPE_IDENTITY();
  END;
  INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong,
                           luc_lap_hd,luc_gan_tong)
  VALUES(@D25,@Phong,@N25,DATEADD(day,CASE WHEN @P25=6 THEN 3 ELSE 1 END,@N25),@N25,DATEADD(day,CASE WHEN @P25=6 THEN 3 ELSE 1 END,@N25),'TRUC_TIEP',@LeTan,@LeTan,@Moc,@Moc);
  SET @C25=SCOPE_IDENTITY();
  INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_chang,dien_giai,so_luong,don_gia)
  VALUES(@C25,N'Ở thực tế',1,CASE @P25 WHEN 3 THEN 750000 WHEN 4 THEN 300000 WHEN 5 THEN 1200000 WHEN 6 THEN 300000 ELSE 500000 END);
  UPDATE dbo.CHANG_LUU_TRU SET luc_chot=@Moc,ma_nv_chot=@QuanLy WHERE ma_chang=@C25;
  INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
  VALUES(@D25,CONCAT('QA25-DU-COC-',@P25,'-',@I25),CASE WHEN @P25>=3 THEN 1000000 ELSE 800000 END,'THE',@Moc,@QuanLy);
  SET @N25=DATEADD(day,4,@N25); SET @I25+=1;
 END;
 IF @P25=1
 BEGIN
  SET @Ct25='QA25-CT-HOAN-1';
  EXEC dbo.usp_VD25_QuyetToanCoc @T25,@Rc25,@QuanLy,N'Người nhận QA',@Ct25;
  EXEC dbo.usp_VD25_QuyetToanCoc @T25,@Rc25,@QuanLy,N'Người nhận QA',@Ct25;
  IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(@T25)
                WHERE chi_phi=500000 AND da_can=500000 AND tien_hoan_coc=300000 AND so_con_phai_thu=0)
   THROW 56730,N'Sai hoàn dư thường.',1;
 END;
 IF @P25=2
 BEGIN
  EXEC dbo.usp_VD25_QuyetToanCoc @T25,@Rc25,@QuanLy;
  IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(@T25)
                WHERE chi_phi=800000 AND da_can=800000 AND phi_tra_som_le=300000 AND tien_hoan_coc=0 AND so_con_phai_thu=0)
   THROW 56731,N'Sai phí trả sớm lễ.',1;
 END;
 IF @P25>=3
 BEGIN
  DECLARE @PhiMongDoi25 decimal(19,0)=CASE WHEN @P25=4 THEN 400000 ELSE 0 END;
  DECLARE @HoanMongDoi25 decimal(19,0)=CASE @P25 WHEN 3 THEN 500000 WHEN 4 THEN 1000000 WHEN 6 THEN 1400000 ELSE 0 END;
  DECLARE @CanMongDoi25 decimal(19,0)=2000000-@HoanMongDoi25;
  DECLARE @ChiPhiGoc25 decimal(19,0)=CASE @P25 WHEN 3 THEN 1500000 WHEN 4 THEN 600000 WHEN 5 THEN 2400000 ELSE 600000 END;
  DECLARE @NguoiHoan25 nvarchar(150)=CASE WHEN @HoanMongDoi25>0 THEN N'Người nhận chung QA' END;
  SET @Ct25=CASE WHEN @HoanMongDoi25>0 THEN CONCAT('QA25-CHUNG-CT-',@P25) END;

  IF @P25=3
  BEGIN TRY
   EXEC dbo.usp_VD25_QuyetToanCoc @T25,@Rc25,@QuanLy;
   THROW 56732,N'Đã ghi hoàn thiếu người nhận/chứng từ.',1;
  END TRY BEGIN CATCH IF ERROR_NUMBER()<>56709 THROW; END CATCH;
  IF @P25=4
  BEGIN TRY
   -- Trùng mã với ca trước: lỗi xảy ra sau khi cọc đã được đánh dấu trong giao dịch.
   EXEC dbo.usp_VD25_QuyetToanCoc @T25,'QA25-DU-3',@QuanLy,@NguoiHoan25,@Ct25;
   THROW 56732,N'Đã nhận mã quyết toán của tổng khác.',1;
  END TRY BEGIN CATCH IF ERROR_NUMBER() NOT IN(2601,2627) THROW; END CATCH;
  IF EXISTS(SELECT 1 FROM dbo.v_CocThuocTong WHERE ma_tong_da_dung=@T25)
     OR EXISTS(SELECT 1 FROM dbo.HOA_DON_TONG WHERE ma_hoa_don_tong=@T25 AND ma_qt_coc IS NOT NULL)
   THROW 56733,N'Lỗi đã để lại cọc đánh dấu hoặc kết quả tổng.',1;

  EXEC dbo.usp_VD25_QuyetToanCoc @T25,@Rc25,@QuanLy,@NguoiHoan25,@Ct25;
  EXEC dbo.usp_VD25_QuyetToanCoc @T25,@Rc25,@QuanLy,@NguoiHoan25,@Ct25;
  IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(@T25)
      WHERE chi_phi=@ChiPhiGoc25+@PhiMongDoi25 AND da_can=@CanMongDoi25
        AND tien_hoan_coc=@HoanMongDoi25 AND phi_tra_som_le=@PhiMongDoi25
        AND so_con_phai_thu=@ChiPhiGoc25+@PhiMongDoi25-@CanMongDoi25)
     OR (SELECT COUNT(*) FROM dbo.v_CocThuocTong WHERE ma_tong_da_dung=@T25)<>2
   THROW 56733,N'Tổng CHUNG sai phí, cấn, hoàn hoặc trạng thái nguồn.',1;
  PRINT CONCAT(N'PASS QA25 CHUNG ',@P25,N': cấn ',@CanMongDoi25,N'; phí ',@PhiMongDoi25,N'; hoàn ',@HoanMongDoi25);
 END;
 SET @P25+=1;
END;
IF (SELECT COUNT(*) FROM dbo.KHOAN_THU)<>@SoThu25 THROW 56734,N'Cấn/hoàn cọc đã sinh khoản thu mới.',1;
PRINT N'PASS QA25: thường hoàn 300.000; lễ ghi phí 300.000; CHUNG ưu tiên cọc lễ trả sớm, kiểm rollback khi lỗi';

DECLARE @No25 int,@CocNo25 int;
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,thoi_diem_dong,ly_do_dong,ma_nv_dong)
VALUES(@Luot,@Hang,@Cu,@Xong,'NO_SHOW',@Cu,'NO_SHOW',@LeTan); SET @No25=SCOPE_IDENTITY();
INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
VALUES(@No25,'QA25-COC-NO-SHOW',100000,'THE',@Moc,@QuanLy); SET @CocNo25=SCOPE_IDENTITY();
EXEC dbo.usp_VD25_DongCocDonHuy @CocNo25,'QA25-NO-SHOW-1',@QuanLy;
EXEC dbo.usp_VD25_DongCocDonHuy @CocNo25,'QA25-NO-SHOW-1',@QuanLy;
IF NOT EXISTS(SELECT 1 FROM dbo.KHOAN_COC WHERE ma_coc=@CocNo25 AND tien_hoan_dong_don=0 AND da_dung_vao_tong=0)
 THROW 56735,N'Sai giữ cọc no-show.',1;
BEGIN TRY
 UPDATE dbo.KHOAN_COC SET tien_hoan_dong_don=1,ma_chung_tu_hoan_dong_don='QA-SUA' WHERE ma_coc=@CocNo25;
 THROW 56736,N'Cho phép sửa cọc đã xử lý.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56716 THROW; END CATCH;
PRINT N'PASS QA25: no-show giữ cọc gốc và thử lại không ghi lặp';

-- TV4 | Hủy thường trước 30 giờ: hoàn 50% của đúng cọc gốc.
DECLARE @Huy25 int,@GiuHuy25 int,@CocHuy25 int,@DenHuy25 date=DATEADD(day,-3,CONVERT(date,@Moc));
DECLARE @CheckHuy25 datetime2(0)=DATEADD(hour,14,CONVERT(datetime2(0),@DenHuy25));
DECLARE @BaoHuy25 datetime2(0)=DATEADD(day,-4,@CheckHuy25);
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,thoi_diem_dong,ly_do_dong,ma_nv_dong,
                          hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
VALUES(@Luot,@Hang,@DenHuy25,DATEADD(day,1,@DenHuy25),'DA_HUY',DATEADD(hour,-30,@CheckHuy25),'KHACH_HUY',@LeTan,
       'THEO_DEM','THUONG',0); SET @Huy25=SCOPE_IDENTITY();
INSERT dbo.LUOT_GIU_PHONG(ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,
                          don_gia_dem_da_bao,muc_coc_da_bao,luc_khach_dong_y,gio_dong_som,ly_do_ket_thuc)
VALUES(@Huy25,@Phong,@DenHuy25,DATEADD(day,1,@DenHuy25),@LeTan,@BaoHuy25,1000000,300000,
       @BaoHuy25,@BaoHuy25,'XAC_NHAN_DAT'); SET @GiuHuy25=SCOPE_IDENTITY();
INSERT dbo.XAC_NHAN_DON(lan_xac_nhan,ma_giu,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
VALUES(1,@GiuHuy25,@BaoHuy25,@LeTan,@CheckHuy25,1000000,1000000,300000);
INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
VALUES(@Huy25,'QA25-HUY-COC',300000,'THE',@BaoHuy25,@QuanLy); SET @CocHuy25=SCOPE_IDENTITY();
EXEC dbo.usp_VD25_DongCocDonHuy @CocHuy25,'QA25-HUY-1',@QuanLy,'QA25-HUY-REF';
IF NOT EXISTS(SELECT 1 FROM dbo.KHOAN_COC WHERE ma_coc=@CocHuy25 AND tien_hoan_dong_don=150000 AND da_dung_vao_tong=0)
 THROW 56737,N'Sai tỷ lệ hoàn hủy thường trước 30 giờ.',1;
PRINT N'PASS QA25: hủy thường 30 giờ hoàn 150.000 trên cọc 300.000';

-- TV5 | CHECK miền vai trò và audit đổi mã.
BEGIN TRY
 UPDATE dbo.NHAN_VIEN SET ma_vai_tro='TACH_NHOM' WHERE ma_nhan_vien=@LeTan;
 THROW 56738,N'Nhận mã vai trò ngoài miền.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 OR ERROR_MESSAGE() NOT LIKE '%CK_NV_VAI_TRO%' THROW; END CATCH;
UPDATE dbo.NHAN_VIEN SET ma_vai_tro='THU_NGAN' WHERE ma_nhan_vien=@LeTan;
IF NOT EXISTS(SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.NHAN_VIEN' AND hanh_dong='DOI_VAI_TRO'
              AND truoc_thay_doi=N'LE_TAN' AND sau_thay_doi=N'THU_NGAN') THROW 56739,N'Thiếu audit đổi vai trò.',1;
PRINT N'PASS QA25: miền mã vai trò và audit đổi mã';

DECLARE @CocThem25 int;
INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
VALUES(@LeDon,'QA25-CAM-GAN-THEM',1000,'THE',@Moc,@QuanLy); SET @CocThem25=SCOPE_IDENTITY();
BEGIN TRY
 UPDATE dbo.KHOAN_COC SET da_dung_vao_tong=1 WHERE ma_coc=@CocThem25;
 THROW 56740,N'Cho phép thêm cọc sau khi chốt tổng.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56717 THROW; END CATCH;
PRINT N'PASS QA25: chặn gắn cọc mới vào tổng đã quyết toán';

-- TV4 | Giữ nguồn dẫn xuất, kể cả tổng nháp và sau khi chốt cọc.
IF (SELECT COUNT(*) FROM dbo.v_ChangThuocTong WHERE ma_hoa_don_tong=@LeTong AND ma_don=@LeDon)<>2
 THROW 56640,N'Mất quan hệ nhiều chặng trong view nguồn.',1;
BEGIN TRY
 DELETE dbo.HOA_DON_TONG WHERE ma_hoa_don_tong=@LeTong;
 THROW 56641,N'Đã cho xóa tổng có lịch sử gắn/cọc.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56604 THROW; END CATCH;
DECLARE @LuotNhap int,@TongNhap int,@DonNhap int,@ChangNhap int;
INSERT dbo.LUOT_LUU_TRU(ma_khach,che_do_thanh_toan) VALUES(@Khach,'RIENG'); SET @LuotNhap=SCOPE_IDENTITY();
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di) VALUES(@LuotNhap,@Hang,@Den,@Di); SET @DonNhap=SCOPE_IDENTITY();
INSERT dbo.HOA_DON_TONG(ma_don_rieng,luc_lap,ma_nv_lap) VALUES(@DonNhap,@Moc,@QuanLy); SET @TongNhap=SCOPE_IDENTITY();
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,luc_lap_hd)
VALUES(@DonNhap,@Phong,@Den,@Di,@Moc,'TRUC_TIEP',@LeTan,@Moc); SET @ChangNhap=SCOPE_IDENTITY();
IF EXISTS(SELECT 1 FROM dbo.v_ChangThuocTong WHERE ma_chang=@ChangNhap AND ma_hoa_don_tong IS NOT NULL)
 THROW 56642,N'Đã suy tổng cho chặng chưa đánh dấu.',1;
DELETE dbo.HOA_DON_TONG WHERE ma_hoa_don_tong=@TongNhap;
BEGIN TRY
 EXEC dbo.usp_VD25_GanChangVaoTong @ChangNhap,@TongNhap;
 THROW 56643,N'Đã cho gắn vào tổng nháp vừa xóa.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56604 THROW; END CATCH;
PRINT N'PASS VD25-v3: chưa đánh dấu thì chưa là thành viên; tổng nháp trống xóa được; lịch sử giữ nguyên';

IF NOT EXISTS(
 SELECT 1 FROM dbo.KHOAN_THU k JOIN dbo.v_KhoanThuChungTu v ON v.ma_khoan_thu=k.ma_khoan_thu
 WHERE k.loai_thu='HOAN_THU_TRUOC' AND k.phuong_thuc IS NULL AND v.phuong_thuc='THE'
) THROW 56812,N'Chứng từ hoàn phải suy phương thức từ giao dịch gốc.',1;
BEGIN TRY
 UPDATE dbo.KHOAN_THU SET phuong_thuc='TIEN_MAT'
 WHERE ma_khoan_thu IN(SELECT ma_thu_goc FROM dbo.KHOAN_THU WHERE loai_thu='HOAN_THU_TRUOC');
 THROW 56813,N'Đã đổi phương thức gốc làm đổi lịch sử hoàn.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56811 THROW; END CATCH;
PRINT N'PASS VD25-v3: suy phương thức hoàn và khóa chứng từ gốc';


-- TV2 | KT-TV2-CHIEM-PHONG | tr_TV2_ChangKiemChiemPhong + tr_TV2_BanGiaoKiemChiemPhong.
-- Chạy 007 trên DB QA trống. Đọc trạng thái từ v_TV2_TrangThaiPhong trước/sau mỗi sự kiện.
DECLARE @OccA int,@OccB int,@OccC int,@OccGoi int,@OccKhac int,@OccDem int,
        @OccChangGoi int,@OccChangKhac int,@OccChangDem int,@OccPhieu int,@OccLan datetime2(0)=DATEADD(minute,1,@Moc),
        @OccTra datetime2(0)=DATEADD(minute,2,@Moc);
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA-OCC-A',@Hang,'DANG_KINH_DOANH'); SET @OccA=SCOPE_IDENTITY();
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA-OCC-B',@Hang,'DANG_KINH_DOANH'); SET @OccB=SCOPE_IDENTITY();
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'QA-OCC-C',@Hang,'DANG_KINH_DOANH'); SET @OccC=SCOPE_IDENTITY();
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,ma_phong_du_kien,hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
VALUES(@Luot,@Hang,@HomNay,@Di,'DA_XAC_NHAN',@OccA,'THEO_GOI','THUONG',1); SET @OccGoi=SCOPE_IDENTITY();
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di)
VALUES(@Luot,@Hang,@HomNay,@Di); SET @OccKhac=SCOPE_IDENTITY();
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di)
VALUES(@Luot,@Hang,@HomNay,@Di); SET @OccDem=SCOPE_IDENTITY();

IF (SELECT COUNT(*) FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong IN(@OccA,@OccB,@OccC) AND trang_thai_chiem='TRONG')<>3
   THROW 56930,N'Ba phòng mới phải hiển thị trống.',1;
SELECT N'Trước nhận phòng' AS buoc,so_phong,trang_thai_chiem
FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong IN(@OccA,@OccB,@OccC) ORDER BY so_phong;

BEGIN TRY
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
 VALUES(@OccGoi,@OccA,@HomNay,@Di,@Moc,'TRUC_TIEP',@LeTan),
       (@OccKhac,@OccA,@HomNay,@Di,@Moc,'TRUC_TIEP',@LeTan);
 THROW 56930,N'Không được mở hai chặng cho một phòng trong cùng lệnh.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56921 THROW; END CATCH;
IF EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don IN(@OccGoi,@OccKhac))
   THROW 56930,N'Lệnh nhiều hàng bị từ chối phải hoàn tác cả hai chặng.',1;

-- Hai check-in khác phòng trong cùng lệnh.
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
VALUES(@OccGoi,@OccA,@HomNay,@Di,@Moc,'TRUC_TIEP',@LeTan),
      (@OccKhac,@OccB,@HomNay,@Di,@Moc,'TRUC_TIEP',@LeTan);
SELECT @OccChangGoi=ma_chang FROM dbo.CHANG_LUU_TRU WHERE ma_don=@OccGoi;
SELECT @OccChangKhac=ma_chang FROM dbo.CHANG_LUU_TRU WHERE ma_don=@OccKhac;
IF (SELECT COUNT(*) FROM dbo.v_TV2_TrangThaiPhong
    WHERE ma_phong IN(@OccA,@OccB) AND trang_thai_chiem='DANG_O')<>2
   OR NOT EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=@OccGoi AND trang_thai='DA_XAC_NHAN')
   THROW 56931,N'Check-in sai trạng thái vật lý hoặc tác động đến trạng thái đơn.',1;
SELECT N'Sau nhận phòng' AS buoc,so_phong,trang_thai_chiem
FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong IN(@OccA,@OccB) ORDER BY so_phong;

BEGIN TRY
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_phong_dich,ma_chang,ma_chang_dich,ma_nv_lap,luc_lap,
                          lan_ban_giao,luc_ban_giao,ngay_doi_lich)
 VALUES(@OccA,@OccB,@OccChangGoi,@OccChangGoi,@LeTan,@OccLan,1,@OccLan,@HomNay);
 THROW 56930,N'Không được chuyển khách đến phòng B đang có khách.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56922 THROW; END CATCH;

UPDATE dbo.CHANG_LUU_TRU SET gio_ra_thuc_te=@OccLan,ma_nv_dong=@LeTan WHERE ma_chang=@OccChangKhac;
INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_phong_dich,ma_chang,ma_chang_dich,ma_nv_lap,luc_lap,
                         lan_ban_giao,luc_ban_giao,ngay_doi_lich)
VALUES(@OccA,@OccB,@OccChangGoi,@OccChangGoi,@LeTan,@OccLan,1,@OccLan,@HomNay);
SET @OccPhieu=SCOPE_IDENTITY();
IF NOT EXISTS(SELECT 1 FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong=@OccA AND trang_thai_chiem='TRONG')
   OR NOT EXISTS(SELECT 1 FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong=@OccB AND trang_thai_chiem='DANG_O')
   THROW 56932,N'Chuyển gói phải giải phóng A và chuyển nguồn chiếm sang B.',1;
SELECT N'Sau chuyển gói A sang B' AS buoc,so_phong,trang_thai_chiem
FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong IN(@OccA,@OccB) ORDER BY so_phong;

INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
VALUES(@OccDem,@OccA,@HomNay,@Di,@OccLan,'TRUC_TIEP',@LeTan);
SET @OccChangDem=SCOPE_IDENTITY();
BEGIN TRY
 DELETE dbo.VAN_HANH_PHONG WHERE ma_phieu_vh=@OccPhieu;
 THROW 56930,N'Xóa phiếu không được làm chặng gói chiếm lại phòng A đang có khách.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>56922 THROW; END CATCH;

BEGIN TRAN;
UPDATE dbo.VAN_HANH_PHONG SET ma_phong_dich=@OccC WHERE ma_phieu_vh=@OccPhieu;
IF NOT EXISTS(SELECT 1 FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong=@OccB AND trang_thai_chiem='TRONG')
   OR NOT EXISTS(SELECT 1 FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong=@OccC AND trang_thai_chiem='DANG_O')
BEGIN
    ROLLBACK;
    THROW 56933,N'Trạng thái không theo đích hiệu lực sau sửa phiếu.',1;
END;
ROLLBACK;
IF NOT EXISTS(SELECT 1 FROM dbo.v_TV2_NguonPhongDangO WHERE ma_chang=@OccChangGoi AND ma_phong=@OccB)
   THROW 56933,N'Rollback phải khôi phục phòng đích B.',1;

-- Gia hạn cùng phòng trong một giao dịch, giữ nguyên nguồn của các phòng khác.
BEGIN TRAN;
UPDATE dbo.CHANG_LUU_TRU SET gio_ra_thuc_te=@OccTra,ma_nv_dong=@LeTan WHERE ma_chang=@OccChangDem;
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
VALUES(@OccDem,@OccA,@Di,@SauGia,@OccTra,'GIA_HAN',@LeTan);
COMMIT;
IF (SELECT COUNT(*) FROM dbo.v_TV2_TrangThaiPhong
    WHERE ma_phong IN(@OccA,@OccB) AND trang_thai_chiem='DANG_O')<>2
    THROW 56934,N'Gia hạn cùng phòng hoặc nguồn chiếm phòng khác bị lệch.',1;

-- Trả chặng gói. Dọn là dữ kiện riêng, không ghi hai phiếu.
UPDATE dbo.CHANG_LUU_TRU SET gio_ra_thuc_te=@OccTra,ma_nv_dong=@LeTan WHERE ma_chang=@OccChangGoi;
INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao)
VALUES(@OccB,@OccChangGoi,@LeTan,@OccTra,2,@OccTra);
DECLARE @OccTraPhieu int=SCOPE_IDENTITY();
INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,ma_nv_phu_trach)
VALUES(@OccTraPhieu,@LeTan,@OccTra,'CHO_DON',@LeTan);
IF NOT EXISTS(SELECT 1 FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong=@OccB AND trang_thai_chiem='TRONG'
              AND trang_thai_kinh_doanh='DANG_KINH_DOANH')
   OR NOT EXISTS(SELECT 1 FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong=@OccA AND trang_thai_chiem='DANG_O')
   OR (SELECT COUNT(*) FROM dbo.VAN_HANH_PHONG WHERE ma_phieu_ban_giao=@OccTraPhieu AND trang_thai='CHO_DON')<>1
    THROW 56935,N'Trả đúng B, giữ A đang ở và chỉ một công việc dọn.',1;
SELECT N'Sau trả B, còn chờ dọn' AS buoc,so_phong,trang_thai_chiem
FROM dbo.v_TV2_TrangThaiPhong WHERE ma_phong IN(@OccA,@OccB) ORDER BY so_phong;
PRINT N'PASS KT-TV2-CHIEM-PHONG: nhận/trả, chuyển gói, gia hạn, trùng phòng, multirow và rollback';
