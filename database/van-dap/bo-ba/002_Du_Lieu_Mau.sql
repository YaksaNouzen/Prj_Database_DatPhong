-- 002 | HotelBooking 25-v3. DEMO Dream Hotel giả lập hoặc BENCHMARK lịch sử tổng hợp.
-- Sau 001, trước 003. Chọn @Nap=1 và F5 trên đúng DB QA trống.
-- Có thể đặt @NgayMoc cố định. Các câu đọc dùng 12:00 ngày demo theo giờ Việt Nam.
-- Giả định 65 phòng (30/22/13), dựa trên mô hình demo bản 30. Không phải số liệu khách sạn đã xác minh.
-- Tên khách, giao dịch, lịch lễ, giá và công suất dưới đây là dữ liệu giả.
-- Cọc kỳ lễ là số được duyệt giả cho từng fixture. Chưa quyết định cơ sở tính cọc BR22.
-- Mức nhận phòng muộn là giá thử riêng, không dùng để minh họa phí trả phòng muộn.
-- Ca ghi quyết toán CHUNG lẫn nhóm cọc, trả sớm và rollback chạy bằng 007 trên DB QA khác.
-- BENCHMARK dùng DB mới riêng. Dữ liệu lịch sử 10.400 kỳ đặt và 104.000 sự kiện audit, không dùng để suy công suất khách sạn.
DECLARE @Nap bit=0;
DECLARE @CheDo varchar(12)='DEMO';
DECLARE @NgayMoc date=CONVERT(date,SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
IF @Nap=0
BEGIN
    PRINT N'002: đặt @Nap=1 trên DB QA trống đã chạy 001 bản 25-v3.';
    RETURN;
END;
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
IF @CheDo IS NULL OR @CheDo NOT IN ('DEMO','BENCHMARK') OR @NgayMoc IS NULL OR @NgayMoc NOT BETWEEN '19900101' AND '20990101'
 THROW 56300,N'Chọn mốc ngày trong khoảng 1990–2099.',1;
IF DB_ID()<=4 OR DB_NAME()=N'App_test' OR @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2
 OR (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('dbo'))<>25
 OR NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'HotelBooking.VanDap.Schema' AND CONVERT(nvarchar(40),value)=N'25-v3')
 THROW 56301,N'Cần DB QA riêng có đúng lược đồ 001 bản 25-v3, chạy ngoài giao dịch.',1;
DECLARE @Goc date=DATEADD(day,CASE WHEN @CheDo='DEMO' THEN -90 ELSE -805 END,@NgayMoc);
DECLARE @SoDonMongDoi int=CASE WHEN @CheDo='DEMO' THEN 1100 ELSE 10400 END;
DECLARE @Trua datetime2(0)=DATEADD(hour,12,CONVERT(datetime2(0),@NgayMoc));
DECLARE @HomNay datetime2(0)=CONVERT(datetime2(0),@NgayMoc),@Lock int;
DECLARE @QL int,@LT int,@TN int,@VH int;
DECLARE @Cafe int,@DonPhong int,@DonSanBay int,@PhiMuon int,@PhiLe int;
BEGIN TRY
 BEGIN TRAN;
 EXEC @Lock=sys.sp_getapplock @Resource=N'HotelBooking:VD25:002', @LockMode='Exclusive', @LockOwner='Transaction', @LockTimeout=10000;
 IF @Lock<0 THROW 56302,N'Đang có phiên nạp dữ liệu khác.',1;
 IF EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name IN(N'HotelBooking.VanDap.002',N'HotelBooking.VanDap.003'))
 OR EXISTS(SELECT 1 FROM sys.dm_db_partition_stats s JOIN sys.tables t ON t.object_id=s.object_id WHERE s.index_id IN(0,1) AND s.row_count>0)
 THROW 56303,N'Nạp một lần, trên DB chưa có dữ liệu và chưa cài 003.',1;

 -- Dùng chung | Danh mục và mã giả. Thứ tự hạng do map seed, độc lập với giá.
 INSERT dbo.NHAN_VIEN(ho_ten,trang_thai,ma_vai_tro,sql_login)
 VALUES(N'Đỗ An · quản lý','HOAT_DONG','QUAN_LY',N'demo_ql'),
       (N'Trần Minh · lễ tân','HOAT_DONG','LE_TAN',N'demo_lt'),
       (N'Nguyễn Vy · thu ngân','HOAT_DONG','THU_NGAN',N'demo_tn'),
       (N'Lê Linh · vận hành','HOAT_DONG','VAN_HANH',N'demo_vh');
 SELECT @QL=MAX(CASE WHEN ma_vai_tro='QUAN_LY' THEN ma_nhan_vien END),
        @LT=MAX(CASE WHEN ma_vai_tro='LE_TAN' THEN ma_nhan_vien END),
        @TN=MAX(CASE WHEN ma_vai_tro='THU_NGAN' THEN ma_nhan_vien END),
        @VH=MAX(CASE WHEN ma_vai_tro='VAN_HANH' THEN ma_nhan_vien END)
 FROM dbo.NHAN_VIEN;

 INSERT dbo.HANG_PHONG(ten_hang,trang_thai,gia_co_so_dem)
 VALUES(N'Deluxe Studio','MO_BAN',1350000),
       (N'Deluxe Studio Cityview','MO_BAN',1650000),
       (N'Executive Balcony Studio','MO_BAN',2450000);
 DECLARE @Hang TABLE(bac int PRIMARY KEY,ma_hang int NOT NULL,don_gia int NOT NULL);
 INSERT @Hang
 SELECT CASE ten_hang WHEN N'Deluxe Studio' THEN 1 WHEN N'Deluxe Studio Cityview' THEN 2 ELSE 3 END,
        ma_hang,gia_co_so_dem
 FROM dbo.HANG_PHONG;

 INSERT dbo.DICH_VU(ten_dich_vu,don_vi_tinh,co_tinh_phi,gia_hien_hanh,trang_thai,ma_nghiep_vu)
 VALUES(N'Bữa sáng','suat',1,150000,'HOAT_DONG',NULL),(N'Dọn căn hộ','lan',0,NULL,'HOAT_DONG',NULL),
       (N'Đưa đón sân bay','chuyen',1,400000,'HOAT_DONG',NULL),
       (N'Phí nhận phòng muộn (mức thử)','lan',1,200000,'HOAT_DONG','NHAN_PHONG_MUON'),
       (N'Phụ thu đêm lễ','dem',1,200000,'HOAT_DONG','PHU_THU_NGAY_LE');
 SELECT @Cafe=MAX(CASE WHEN ten_dich_vu=N'Bữa sáng' THEN ma_dich_vu END),
        @DonPhong=MAX(CASE WHEN ten_dich_vu=N'Dọn căn hộ' THEN ma_dich_vu END),
        @DonSanBay=MAX(CASE WHEN ten_dich_vu=N'Đưa đón sân bay' THEN ma_dich_vu END),
        @PhiMuon=MAX(CASE WHEN ma_nghiep_vu='NHAN_PHONG_MUON' THEN ma_dich_vu END),
        @PhiLe=MAX(CASE WHEN ma_nghiep_vu='PHU_THU_NGAY_LE' THEN ma_dich_vu END)
 FROM dbo.DICH_VU;
 INSERT dbo.GOI_LUU_TRU(ma_hang,ten_goi,phien_ban,so_dem_co_dinh,gia_goi,trang_thai_mo_ban)
 SELECT ma_hang,N'Gói studio 2 đêm',1,2,don_gia*2-100000,'MO_BAN' FROM @Hang;
 INSERT dbo.CHI_TIET_GOI(ma_goi,ma_dich_vu,so_luong_kem)
 SELECT ma_goi,s.ma_dich_vu,s.sl FROM dbo.GOI_LUU_TRU CROSS JOIN (VALUES(@Cafe,2),(@DonPhong,1)) s(ma_dich_vu,sl);

 -- TV2 | 65 phòng chia 3 hạng. Dùng khóa tự sinh, không gán ID cố định.
 WITH ChuSo(n) AS (SELECT n FROM(VALUES(0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) d(n))
 SELECT a.n*10+b.n+1 AS stt INTO #DanhPhong FROM ChuSo a CROSS JOIN ChuSo b WHERE a.n*10+b.n<65;
 INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh)
 SELECT CONCAT(N'DR-',RIGHT(CONCAT('00',p.stt),2)),h.ma_hang,'DANG_KINH_DOANH'
 FROM #DanhPhong p JOIN @Hang h ON h.bac=CASE WHEN p.stt<=30 THEN 1 WHEN p.stt<=52 THEN 2 ELSE 3 END;
 CREATE TABLE #Lich(
  id int NOT NULL PRIMARY KEY,stt_phong int NOT NULL,vi_tri int NOT NULL,
  ma_phong int NOT NULL,ma_hang int NOT NULL,den date NOT NULL,di date NOT NULL,
  gia_dem int NOT NULL,ma_nhom int NOT NULL,che_do varchar(5) NOT NULL,trang_thai varchar(24) NOT NULL,
  ma_goi int NULL,gia_goi int NULL,loai_ky varchar(12) NOT NULL DEFAULT('THUONG'),so_dem_le int NOT NULL DEFAULT(0),
  mien bit NOT NULL DEFAULT(0),ma_don int NULL,ma_chang int NULL,ma_tong int NULL);
 IF @CheDo='DEMO'
 BEGIN
  WITH Mau AS(
   SELECT vi_tri,so_dem,SUM(so_dem+1+vi_tri%2) OVER(ORDER BY vi_tri ROWS UNBOUNDED PRECEDING)-so_dem-1-vi_tri%2 khoang
   FROM (VALUES(1,1),(2,2),(3,3),(4,4),(5,5),(6,9),(7,1),(8,2),(9,3),(10,4),(11,5),(12,9),(13,2),(14,3),(15,8),(16,1)) t(vi_tri,so_dem)
  )
  INSERT #Lich(id,stt_phong,vi_tri,ma_phong,ma_hang,den,di,gia_dem,ma_nhom,che_do,trang_thai)
  SELECT k.id,d.stt,m.vi_tri,p.ma_phong,p.ma_hang,DATEADD(day,m.khoang+(d.stt-1)%4,@Goc),
         DATEADD(day,m.khoang+(d.stt-1)%4+m.so_dem,@Goc),h.don_gia,
         CASE WHEN d.stt=2 AND m.vi_tri=4 THEN 103 WHEN d.stt=5 AND m.vi_tri=1 THEN 401 ELSE k.id END,
         CASE WHEN (d.stt=1 AND m.vi_tri=3) OR (d.stt=2 AND m.vi_tri=4) THEN 'CHUNG' ELSE 'RIENG' END,'DA_TRA'
  FROM #DanhPhong d JOIN dbo.PHONG p ON p.so_phong=CONCAT(N'DR-',RIGHT(CONCAT('00',d.stt),2))
  JOIN @Hang h ON p.ma_hang=h.ma_hang CROSS JOIN Mau m
  CROSS APPLY(VALUES(d.stt*100+m.vi_tri)) k(id) WHERE m.vi_tri<16 OR d.stt<=20;

  -- Nhãn fixture: đơn còn ở, đơn đặt mới, no-show đúng mốc 02:00 và giữ gần hết.
  INSERT #Lich(id,stt_phong,vi_tri,ma_phong,ma_hang,den,di,gia_dem,ma_nhom,che_do,trang_thai)
  SELECT 30001+v.n,d.stt,0,p.ma_phong,p.ma_hang,DATEADD(day,v.lech,@NgayMoc),
         DATEADD(day,v.lech+v.dem,@NgayMoc),h.don_gia,30001+v.n,'RIENG',v.trang_thai
  FROM (VALUES(0,1,-1,4,'DANG_O'),(1,53,-2,5,'DANG_O'),(2,44,3,4,'DA_XAC_NHAN')) v(n,phong,lech,dem,trang_thai)
  JOIN #DanhPhong d ON d.stt=v.phong JOIN dbo.PHONG p ON p.so_phong=CONCAT(N'DR-',RIGHT(CONCAT('00',d.stt),2))
  JOIN @Hang h ON p.ma_hang=h.ma_hang;
  WITH So AS (SELECT a.stt+65*b.n AS n FROM #DanhPhong a CROSS JOIN (VALUES(0),(1)) b(n) WHERE a.stt+65*b.n<=102)
  INSERT #Lich(id,stt_phong,vi_tri,ma_phong,ma_hang,den,di,gia_dem,ma_nhom,che_do,trang_thai)
  SELECT 30100+s.n,d.stt,0,p.ma_phong,p.ma_hang,DATEADD(day,v.lech,@NgayMoc),DATEADD(day,v.lech+CASE WHEN s.n<=55 THEN 4 ELSE 2 END,@NgayMoc),h.don_gia,
         30100+s.n,'RIENG',CASE WHEN s.n<=30 THEN 'DA_HUY' WHEN s.n<=55 THEN 'NO_SHOW'
              WHEN s.n=56 THEN 'DA_XAC_NHAN' WHEN s.n IN(58,59) THEN 'CHO_LE_TAN_XAC_NHAN' WHEN s.n<=92 THEN 'CHO_XEP' ELSE 'CHO_KHACH_XAC_NHAN' END
  FROM So s JOIN #DanhPhong d ON d.stt=1+(s.n*9)%65
  JOIN dbo.PHONG p ON p.so_phong=CONCAT(N'DR-',RIGHT(CONCAT('00',d.stt),2)) JOIN @Hang h ON p.ma_hang=h.ma_hang
  CROSS APPLY(VALUES(CASE WHEN s.n<=30 THEN -8-s.n%70 WHEN s.n<=55 THEN -3-s.n%3 WHEN s.n=56 THEN 0 ELSE 8+s.n%10 END)) v(lech);

  -- Các ngày trong lịch thử thuộc demo. Nếu kỳ chạm lễ thì cả kỳ lấy biểu lễ.
  -- Ngày lễ giả. Báo tiền cơ sở và phụ thu riêng. Số đêm lễ được chụp tại lượt giữ.
  INSERT dbo.LICH_NGAY_LE(ngay_le,ten_dip_le,nguon_lich,ma_nv_xac_nhan,luc_xac_nhan)
  SELECT DATEADD(day,v.lech,@Goc),v.ten,N'Lịch giả của đồ án',@QL,@Goc
  FROM (VALUES(0,N'Lễ thử kỳ một đêm'),(5,N'Lễ thử kỳ hai đêm cân bằng'),
              (30,N'Lễ thử ngày 1'),(31,N'Lễ thử ngày 2'),(65,N'Lễ thử ngày lẻ')) v(lech,ten);
  UPDATE l SET loai_ky='LE',so_dem_le=dem.le
  FROM #Lich l
  CROSS APPLY(
    SELECT COUNT(*) le
    FROM dbo.LICH_NGAY_LE n
    WHERE n.ngay_le>=l.den AND n.ngay_le<l.di) dem
  WHERE dem.le>0;

  UPDATE l SET ma_goi=g.ma_goi,gia_goi=g.gia_goi FROM #Lich l JOIN dbo.GOI_LUU_TRU g ON g.ma_hang=l.ma_hang AND g.so_dem_co_dinh=2
   WHERE l.trang_thai='DA_TRA' AND l.vi_tri IN(2,8,13) AND l.stt_phong%5=0 AND l.loai_ky='THUONG';
  INSERT dbo.GOI_LUU_TRU(ma_hang,ten_goi,phien_ban,so_dem_co_dinh,gia_goi,trang_thai_mo_ban)
  SELECT ma_hang,N'Gói studio 5 đêm',1,5,don_gia*5-200000,'MO_BAN' FROM @Hang WHERE bac=3;
  INSERT dbo.CHI_TIET_GOI(ma_goi,ma_dich_vu,so_luong_kem)
  SELECT ma_goi,@Cafe,5 FROM dbo.GOI_LUU_TRU WHERE ten_goi=N'Gói studio 5 đêm';
  UPDATE l SET ma_goi=g.ma_goi,gia_goi=g.gia_goi FROM #Lich l
  JOIN dbo.GOI_LUU_TRU g ON g.ma_hang=l.ma_hang AND g.so_dem_co_dinh=5 WHERE l.id=30002;
 END
 ELSE
 BEGIN
    -- Mỗi phòng có 160 kỳ. Mỗi kỳ 4 đêm và một đêm trống; lệch 0–2 ngày giữa các phòng.
    WITH ChuSo(n) AS (
        SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) v(n)
    ), Ky(n) AS (
        SELECT a.n+10*b.n+100*c.n
        FROM ChuSo a CROSS JOIN ChuSo b CROSS JOIN ChuSo c
        WHERE a.n+10*b.n+100*c.n<160
    )
    INSERT #Lich(id,stt_phong,vi_tri,ma_phong,ma_hang,den,di,gia_dem,ma_nhom,che_do,trang_thai)
    SELECT k.id,d.stt,q.n,p.ma_phong,p.ma_hang,k.den,DATEADD(day,4,k.den),
           h.don_gia,k.id,'RIENG','DA_TRA'
    FROM #DanhPhong d
    JOIN dbo.PHONG p ON p.so_phong=CONCAT(N'DR-',RIGHT(CONCAT('00',d.stt),2))
    JOIN @Hang h ON h.ma_hang=p.ma_hang
    CROSS JOIN Ky q
    CROSS APPLY(VALUES(100000+d.stt+65*q.n,DATEADD(day,5*q.n+(d.stt-1)%3,@Goc))) k(id,den);
 END;

 UPDATE #Lich SET mien=CASE WHEN loai_ky='THUONG' AND (DATEDIFF(day,den,di)<=2 OR stt_phong%3=0) THEN 1 ELSE 0 END;

 -- TV1/TV2 | Khách giả, lượt, đơn, giữ, xác nhận và cọc. Cụm CHUNG có hai phòng khác ngày trả.
 CREATE TABLE #Nhom(ma_nhom int PRIMARY KEY,che_do varchar(5) NOT NULL,ma_khach int NULL,ma_luot int NULL);
 INSERT #Nhom(ma_nhom,che_do) SELECT ma_nhom,MIN(che_do) FROM #Lich GROUP BY ma_nhom;
 INSERT dbo.KHACH_HANG(ho_ten,so_dien_thoai,email,trang_thai)
 SELECT CONCAT(t.ho,N' ',t.ten,N' (giả ',n.ma_nhom,N')'),
        CONCAT('0000',RIGHT(CONCAT('00000000',n.ma_nhom),8)),CONCAT('dream-demo-',n.ma_nhom,'@example.invalid'),'HOAT_DONG'
 FROM #Nhom n CROSS APPLY(SELECT ho,ten FROM(VALUES(0,N'Nguyễn',N'An'),(1,N'Trần',N'Minh'),
  (2,N'Lê',N'Linh'),(3,N'Phạm',N'Vy'),(4,N'Bùi',N'Hà'),(5,N'Đỗ',N'Thảo')) k(i,ho,ten) WHERE k.i=n.ma_nhom%6) t;
 UPDATE n SET ma_khach=k.ma_khach FROM #Nhom n JOIN dbo.KHACH_HANG k ON k.email=CONCAT('dream-demo-',n.ma_nhom,'@example.invalid');
 INSERT dbo.LUOT_LUU_TRU(ma_khach,che_do_thanh_toan) SELECT ma_khach,che_do FROM #Nhom;
 UPDATE n SET ma_luot=l.ma_luot FROM #Nhom n JOIN dbo.LUOT_LUU_TRU l ON l.ma_khach=n.ma_khach;
 DECLARE @DonMap TABLE(id int PRIMARY KEY,ma_don int NOT NULL);
 MERGE dbo.DON_DAT_PHONG AS d USING (SELECT l.*,n.ma_luot FROM #Lich l JOIN #Nhom n ON n.ma_nhom=l.ma_nhom) AS l ON 1=0
 WHEN NOT MATCHED THEN INSERT (ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,ma_phong_du_kien,thoi_diem_dong,ly_do_dong,ma_nv_dong,
                               hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
 VALUES (l.ma_luot,l.ma_hang,l.den,l.di,l.trang_thai,
         CASE WHEN l.trang_thai NOT IN('CHO_XEP','CHO_LE_TAN_XAC_NHAN') THEN l.ma_phong END,
         CASE l.trang_thai WHEN 'DA_TRA' THEN DATEADD(hour,12,CONVERT(datetime2(0),l.di))
              WHEN 'DA_HUY' THEN DATEADD(hour,-50,CONVERT(datetime2(0),l.den))
              WHEN 'NO_SHOW' THEN DATEADD(hour,26,CONVERT(datetime2(0),l.den)) END,
         CASE l.trang_thai WHEN 'DA_TRA' THEN 'DA_BAN_GIAO' WHEN 'DA_HUY' THEN 'KHACH_HUY' WHEN 'NO_SHOW' THEN 'NO_SHOW_02H' END,
         CASE WHEN l.trang_thai IN('DA_TRA','DA_HUY','NO_SHOW') THEN @LT END,
         CASE WHEN l.trang_thai IN('CHO_XEP','CHO_LE_TAN_XAC_NHAN','CHO_KHACH_XAC_NHAN') THEN NULL
              WHEN l.ma_goi IS NULL THEN 'THEO_DEM' ELSE 'THEO_GOI' END,
         CASE WHEN l.trang_thai NOT IN('CHO_XEP','CHO_LE_TAN_XAC_NHAN','CHO_KHACH_XAC_NHAN') THEN l.loai_ky END,
         CASE WHEN l.trang_thai NOT IN('CHO_XEP','CHO_LE_TAN_XAC_NHAN','CHO_KHACH_XAC_NHAN') THEN l.mien END)
 OUTPUT l.id,inserted.ma_don INTO @DonMap;
 UPDATE l SET ma_don=m.ma_don FROM #Lich l JOIN @DonMap m ON m.id=l.id;
 CREATE INDEX IX_Seed_Lich_Don ON #Lich(ma_don);
 INSERT dbo.LUOT_GIU_PHONG(ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,ma_goi,don_gia_dem_da_bao,
                         muc_coc_da_bao,luc_khach_dong_y,gio_dong_som,ly_do_ket_thuc,gia_goi_da_bao,so_dem_le_da_bao)
 SELECT l.ma_don,l.ma_phong,l.den,l.di,@LT,t.luc,l.ma_goi,CASE WHEN l.ma_goi IS NULL THEN l.gia_dem END,
        cv.coc,CASE WHEN l.trang_thai<>'CHO_KHACH_XAC_NHAN' THEN DATEADD(minute,5,t.luc) END,
        CASE WHEN l.trang_thai<>'CHO_KHACH_XAC_NHAN' THEN DATEADD(minute,10,t.luc) END,
        CASE WHEN l.trang_thai<>'CHO_KHACH_XAC_NHAN' THEN 'XAC_NHAN_DAT' END,l.gia_goi,l.so_dem_le
 FROM #Lich l
 CROSS APPLY(VALUES(CASE WHEN trang_thai='CHO_KHACH_XAC_NHAN' THEN DATEADD(minute,CASE WHEN l.id%2=0 THEN -35 ELSE -25 END,@Trua)
                        ELSE DATEADD(day,CASE WHEN trang_thai<>'DA_HUY' AND mien=1 AND DATEDIFF(day,den,di)>2 THEN -2 ELSE -4 END,CONVERT(datetime2(0),l.den)) END)) t(luc)
 CROSS APPLY(VALUES(COALESCE(l.gia_goi,l.gia_dem*DATEDIFF(day,l.den,l.di)))) a(tong)
 CROSS APPLY(VALUES(CASE WHEN l.loai_ky='LE' THEN a.tong+200000*l.so_dem_le WHEN l.mien=1 THEN 0 ELSE a.tong*30/100 END)) cv(coc)
 WHERE l.trang_thai NOT IN('CHO_XEP','CHO_LE_TAN_XAC_NHAN');
 INSERT dbo.XAC_NHAN_DON(lan_xac_nhan,ma_giu,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,ma_goi,
                         don_gia_dem_chot,tong_gia_chot,muc_coc_chot,tang_dich_vu)
 SELECT 1,g.ma_giu,g.gio_dong_som,@LT,DATEADD(hour,14,CONVERT(datetime2(0),l.den)),l.ma_goi,g.don_gia_dem_da_bao,
        COALESCE(l.gia_goi,l.gia_dem*DATEDIFF(day,l.den,l.di))+200000*l.so_dem_le,g.muc_coc_da_bao,
        CASE WHEN l.ma_goi IS NULL AND l.so_dem_le*2=DATEDIFF(day,l.den,l.di) THEN 1 ELSE 0 END
 FROM #Lich l JOIN dbo.LUOT_GIU_PHONG g ON g.ma_don=l.ma_don WHERE g.ly_do_ket_thuc='XAC_NHAN_DAT';
 INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
 SELECT l.ma_don,CONCAT('DEMO-COC-',l.id),g.muc_coc_da_bao,'CHUYEN_KHOAN',DATEADD(minute,7,g.luc_giu),@TN
 FROM #Lich l JOIN dbo.LUOT_GIU_PHONG g ON g.ma_don=l.ma_don WHERE g.ly_do_ket_thuc='XAC_NHAN_DAT' AND g.muc_coc_da_bao>0;

 -- TV2/TV4 | Chặng và quyết toán. ID 30001/30002 là hai ca đang ở để diễn giải mốc phí.
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
 SELECT ma_don,ma_phong,den,di,CASE WHEN ma_goi IS NULL THEN gia_dem END,
        DATEADD(hour,CASE id WHEN 30001 THEN 18 WHEN 30002 THEN 25 ELSE 14 END,CONVERT(datetime2(0),den)),
        CASE WHEN trang_thai='DA_TRA' THEN DATEADD(hour,12,CONVERT(datetime2(0),di)) END,'TRUC_TIEP',@LT,
        CASE WHEN trang_thai='DA_TRA' THEN @LT END
 FROM #Lich WHERE trang_thai IN('DA_TRA','DANG_O');
 UPDATE l SET ma_chang=c.ma_chang FROM #Lich l JOIN dbo.CHANG_LUU_TRU c ON c.ma_don=l.ma_don;
 INSERT dbo.HOA_DON_TONG(ma_luot_chung,ma_don_rieng,luc_lap,ma_nv_lap)
 SELECT CASE WHEN l.che_do='CHUNG' THEN n.ma_luot END,
        CASE WHEN l.che_do='RIENG' THEN MIN(l.ma_don) END,
        DATEADD(hour,CASE WHEN MIN(l.id)=401 THEN -18 ELSE 12 END,CONVERT(datetime2(0),MIN(l.di))),@TN
 FROM #Lich l JOIN #Nhom n ON n.ma_nhom=l.ma_nhom WHERE l.trang_thai='DA_TRA' GROUP BY n.ma_luot,l.che_do,CASE WHEN l.che_do='RIENG' THEN l.ma_don END;
 UPDATE l SET ma_tong=t.ma_hoa_don_tong
 FROM #Lich l JOIN dbo.HOA_DON_TONG t ON t.ma_don_rieng=l.ma_don
 WHERE l.che_do='RIENG';
 UPDATE l SET ma_tong=t.ma_hoa_don_tong
 FROM #Lich l JOIN #Nhom n ON n.ma_nhom=l.ma_nhom
 JOIN dbo.HOA_DON_TONG t ON t.ma_luot_chung=n.ma_luot
 WHERE l.che_do='CHUNG';
 CREATE INDEX IX_Seed_Lich_Chang ON #Lich(ma_chang);
 -- TV4 | Lập chứng từ trên chặng trước khi nạp chi tiết, điều chỉnh và gắn tổng.
 UPDATE c SET luc_lap_hd=DATEADD(hour,12,CONVERT(datetime2(0),l.di)),
              ma_chung_tu_phong=CONCAT(N'DEMO-HD-P-',l.id)
 FROM dbo.CHANG_LUU_TRU c
 JOIN #Lich l ON l.ma_chang=c.ma_chang
 WHERE l.trang_thai='DA_TRA';

 INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_chang,dien_giai,so_luong,don_gia,ma_xac_nhan_goi)
 SELECT l.ma_chang,CASE WHEN l.ma_goi IS NULL THEN N'Tiền phòng theo đêm' ELSE N'Tiền gói đã chốt' END,
        CASE WHEN l.ma_goi IS NULL THEN DATEDIFF(day,l.den,l.di) ELSE 1 END,COALESCE(l.gia_goi,l.gia_dem),
        CASE WHEN l.ma_goi IS NOT NULL THEN x.ma_xac_nhan END
 FROM #Lich l
 JOIN dbo.v_XacNhanTheoDon x ON x.ma_don=l.ma_don AND x.lan_xac_nhan=1
 WHERE l.trang_thai='DA_TRA';

 -- Một phát sinh mỗi lần xác nhận có phụ thu, số lượng = số đêm lễ đã báo.
 INSERT dbo.PHAT_SINH_CHANG(ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,thuoc_goi,tinh_phi,
                           thoi_diem_su_dung,ma_nv_ghi_nhan,trang_thai,luc_xac_nhan,ma_xac_nhan_phu_thu)
 SELECT l.ma_chang,@PhiLe,g.so_dem_le_da_bao,200000,0,1,
        c.gio_vao_thuc_te,@LT,'DA_XAC_NHAN',c.gio_vao_thuc_te,x.ma_xac_nhan
 FROM #Lich l
 JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=l.ma_chang
 JOIN dbo.v_XacNhanTheoDon x ON x.ma_don=l.ma_don AND x.lan_xac_nhan=1
 JOIN dbo.LUOT_GIU_PHONG g ON g.ma_giu=x.ma_giu
 WHERE g.so_dem_le_da_bao>0;

 INSERT dbo.PHAT_SINH_CHANG(ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,thuoc_goi,tinh_phi,
                           thoi_diem_su_dung,ma_nv_ghi_nhan,trang_thai,luc_xac_nhan)
 SELECT c.ma_chang,@DonSanBay,1,400000,0,1,
        DATEADD(hour,1,c.gio_vao_thuc_te),@VH,'DA_XAC_NHAN',DATEADD(hour,1,c.gio_vao_thuc_te)
 FROM #Lich l
 JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=l.ma_chang
 WHERE l.id=301;

 INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_chang,dien_giai,so_luong,don_gia,ma_phat_sinh)
 SELECT f.ma_chang,d.ten_dich_vu,f.so_luong,f.don_gia_ap_dung,f.ma_phat_sinh
 FROM dbo.PHAT_SINH_CHANG f
 JOIN dbo.DICH_VU d ON d.ma_dich_vu=f.ma_dich_vu
 JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=f.ma_chang
 WHERE c.luc_lap_hd IS NOT NULL AND f.tinh_phi=1;

 INSERT dbo.DIEU_CHINH_HOA_DON(ma_chang,so_tien_dieu_chinh,ly_do,ma_nv_ghi_nhan,thoi_diem_ghi_nhan,
                               trang_thai,ma_nv_duyet,thoi_diem_duyet)
 SELECT ma_chang,-50000,N'Ưu đãi dịch vụ trên chứng từ demo',@TN,DATEADD(hour,10,CONVERT(datetime2(0),di)),
        'DA_DUYET',@QL,DATEADD(hour,11,CONVERT(datetime2(0),di))
 FROM #Lich WHERE id=301;

 UPDATE c SET luc_chot=c.luc_lap_hd,ma_nv_chot=@TN,luc_gan_tong=c.luc_lap_hd
 FROM dbo.CHANG_LUU_TRU c
 WHERE c.luc_lap_hd IS NOT NULL;

 -- TV4 | Chứng từ lịch sử: hủy thường trước 48h, hủy lễ và no-show theo chính sách cũ.
 -- Để một cọc no-show chờ đối soát cho Q16; 007 kiểm ca thủ tục trên DB riêng.
 UPDATE k SET ma_qt_dong_don=CONCAT('DEMO-DONG-COC-',l.id),
              luc_qt_dong_don=DATEADD(hour,1,d.thoi_diem_dong),ma_nv_qt_dong_don=@TN,
              tien_hoan_dong_don=CASE WHEN l.trang_thai='DA_HUY' AND l.loai_ky='THUONG' THEN k.so_tien_nhan ELSE 0 END,
              ma_chung_tu_hoan_dong_don=CASE WHEN l.trang_thai='DA_HUY' AND l.loai_ky='THUONG' THEN CONCAT('DEMO-HOAN-COC-',l.id) END
 FROM dbo.KHOAN_COC k
 JOIN #Lich l ON l.ma_don=k.ma_don
 JOIN dbo.DON_DAT_PHONG d ON d.ma_don=l.ma_don
 WHERE l.trang_thai IN('DA_HUY','NO_SHOW') AND l.id<>30131;

 SELECT l.ma_tong,DATEADD(hour,CASE WHEN MIN(l.che_do)='CHUNG' THEN 13 ELSE 12 END,
                         CONVERT(datetime2(0),MAX(l.di))) luc_thanh_toan,
        SUM(s.tien_dong+COALESCE(a.tien_dieu_chinh,0)) chi_phi,
        SUM(COALESCE(k.so_tien_nhan,0)) coc
 INTO #TatToan
 FROM #Lich l
 CROSS APPLY(SELECT SUM(CONVERT(decimal(19,0),h.so_luong*h.don_gia)) tien_dong
             FROM dbo.CHI_TIET_HOA_DON_PHONG h WHERE h.ma_chang=l.ma_chang) s
 OUTER APPLY(SELECT SUM(d.so_tien_dieu_chinh) tien_dieu_chinh
             FROM dbo.DIEU_CHINH_HOA_DON d WHERE d.ma_chang=l.ma_chang AND d.trang_thai='DA_DUYET') a
 LEFT JOIN dbo.KHOAN_COC k ON k.ma_don=l.ma_don
 WHERE l.ma_tong IS NOT NULL
 GROUP BY l.ma_tong;
 IF EXISTS(SELECT 1 FROM #TatToan WHERE coc>chi_phi OR chi_phi IS NULL)
     THROW 56309,N'Lịch sử demo có số cọc lớn hơn hóa đơn hoặc thiếu chi tiết.',1;

 UPDATE k SET da_dung_vao_tong=1
 FROM dbo.KHOAN_COC k
 JOIN #Lich l ON l.ma_don=k.ma_don
 WHERE l.ma_tong IS NOT NULL;

 UPDATE h SET ma_qt_coc=CONCAT('DEMO-QT-COC-',t.ma_tong),
              luc_qt_coc=t.luc_thanh_toan,ma_nv_qt_coc=@TN,
              tien_hoan_coc=0,phi_tra_som_le=0
 FROM dbo.HOA_DON_TONG h
 JOIN #TatToan t ON h.ma_hoa_don_tong=t.ma_tong
 WHERE t.coc>0;

 DECLARE @TongTraTruoc int=(SELECT ma_tong FROM #Lich WHERE id=401);
 INSERT dbo.KHOAN_THU(ma_hoa_don_tong,ma_giao_dich_thu,loai_thu,so_tien_thu,phuong_thuc,luc_thu,ma_nv_thu,ten_ben_tra)
 SELECT ma_tong,CONCAT('DEMO-THU-',ma_tong),'THU_KHI_THANH_TOAN',chi_phi-coc,
        'CHUYEN_KHOAN',luc_thanh_toan,@TN,N'Khách giả'
 FROM #TatToan
 WHERE chi_phi>coc AND (@TongTraTruoc IS NULL OR ma_tong<>@TongTraTruoc);

 INSERT dbo.KHOAN_THU(ma_hoa_don_tong,ma_giao_dich_thu,loai_thu,so_tien_thu,phuong_thuc,luc_thu,ma_nv_thu,ten_ben_tra)
 SELECT ma_tong,'DEMO-RIENG-TRA-TRUOC','TRA_TRUOC',chi_phi-coc+80000,
        'THE',DATEADD(hour,-30,luc_thanh_toan),@TN,N'Người nộp giả A'
 FROM #TatToan WHERE ma_tong=@TongTraTruoc;

 INSERT dbo.KHOAN_THU(ma_thu_goc,ma_giao_dich_thu,loai_thu,so_tien_thu,luc_thu,ma_nv_thu)
 SELECT k.ma_khoan_thu,'DEMO-RIENG-HOAN-DU','HOAN_THU_TRUOC',80000,t.luc_thanh_toan,@TN
 FROM dbo.KHOAN_THU k
 JOIN #TatToan t ON t.ma_tong=k.ma_hoa_don_tong
 WHERE k.ma_giao_dich_thu='DEMO-RIENG-TRA-TRUOC';

 UPDATE h SET luc_thanh_toan=t.luc_thanh_toan,ma_giao_dich_thanh_toan=CONCAT('DEMO-TONG-',t.ma_tong)
 FROM dbo.HOA_DON_TONG h
 JOIN #TatToan t ON h.ma_hoa_don_tong=t.ma_tong;

 -- TV3/TV5 | Sự cố, lịch sử và nhật ký giả.
 INSERT dbo.SU_CO_PHONG(ma_phong,ma_nv_ghi_nhan,thoi_diem_ghi_nhan,mo_ta,trang_thai,ma_nv_quyet_dinh,luc_quyet_dinh,noi_dung_quyet_dinh)
 SELECT ma_phong,@VH,DATEADD(hour,16,CONVERT(datetime2(0),den)),N'QA tiếng ồn hoặc thoát nước','DA_XU_LY',
        @QL,DATEADD(hour,17,CONVERT(datetime2(0),den)),N'Điều phối kiểm tra và báo khách'
 FROM #Lich WHERE ma_chang IS NOT NULL AND (CASE WHEN @CheDo='DEMO' AND (stt_phong%7=0 OR id=101) THEN 1 WHEN @CheDo='BENCHMARK' AND id%17=0 THEN 1 ELSE 0 END)=1;
 INSERT dbo.NHAT_KY_KIEM_TOAN(thoi_diem,ma_nhan_vien,tai_khoan_thuc_hien,hanh_dong,doi_tuong,khoa_ban_ghi,truoc_thay_doi,sau_thay_doi)
 -- DEMO | Giờ gửi mẫu cho Q05B/Q05C, giữ nguyên số bản ghi audit.
 SELECT CASE WHEN @CheDo='DEMO' AND l.id=30156 THEN DATEADD(day,-5,@Trua)
             WHEN @CheDo='DEMO' AND l.id=30157 THEN DATEADD(minute,485,@HomNay)
             WHEN @CheDo='DEMO' AND l.id=30158 THEN DATEADD(hour,-16,@HomNay)
             WHEN @CheDo='DEMO' AND l.id=30194 THEN DATEADD(hour,9,@HomNay)
             ELSE COALESCE(d.thoi_diem_dong,c.gio_vao_thuc_te,x.luc_xac_nhan,g.luc_giu,DATEADD(day,-1,@Trua)) END,
        @LT,N'demo_lt',
        CASE WHEN @CheDo='DEMO' AND l.id IN(30156,30157,30158,30194) THEN 'TAO_DON' ELSE 'DOI_TRANG_THAI' END,
        N'dbo.DON_DAT_PHONG',
        CONVERT(nvarchar(20),l.ma_don),CASE WHEN @CheDo<>'DEMO' OR l.id NOT IN(30156,30157,30158,30194) THEN N'{"fixture":true}' END,CONCAT(N'{"trang_thai":"',l.trang_thai,N'"}')
 FROM #Lich l
 JOIN dbo.DON_DAT_PHONG d ON d.ma_don=l.ma_don
 LEFT JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=l.ma_chang
 LEFT JOIN dbo.v_XacNhanTheoDon x ON x.ma_don=l.ma_don AND x.lan_xac_nhan=1
 LEFT JOIN dbo.LUOT_GIU_PHONG g ON g.ma_don=l.ma_don;

 IF @CheDo='BENCHMARK'
 BEGIN
    -- Chín sự kiện tổng hợp bổ sung cho mỗi đơn đã có sự kiện đóng ở trên.
    INSERT dbo.NHAT_KY_KIEM_TOAN(thoi_diem,ma_nhan_vien,tai_khoan_thuc_hien,hanh_dong,
                                 doi_tuong,khoa_ban_ghi,sau_thay_doi,ma_lien_ket_giao_dich)
    SELECT e.luc,e.ma_nv,e.tai_khoan,e.hanh_dong,e.bang,CONVERT(nvarchar(20),e.ma),
           N'{"fixture":true}',CONCAT('BENCH-DON-',l.id)
    FROM #Lich l
    JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=l.ma_chang
    JOIN dbo.LUOT_GIU_PHONG g ON g.ma_don=l.ma_don
    JOIN dbo.v_XacNhanTheoDon x ON x.ma_don=l.ma_don AND x.lan_xac_nhan=1
    JOIN dbo.HOA_DON_TONG t ON t.ma_hoa_don_tong=l.ma_tong
    CROSS APPLY (VALUES
       (DATEADD(minute,-5,g.luc_giu),@LT,N'demo_lt','TAO_DON',N'dbo.DON_DAT_PHONG',l.ma_don),
       (g.luc_giu,@LT,N'demo_lt','GIU_PHONG',N'dbo.LUOT_GIU_PHONG',g.ma_giu),
       (DATEADD(minute,-3,x.luc_xac_nhan),@TN,N'demo_tn','DOI_SOAT_MUC_COC',N'dbo.DON_DAT_PHONG',l.ma_don),
       (x.luc_xac_nhan,@LT,N'demo_lt','XAC_NHAN_DON',N'dbo.XAC_NHAN_DON',x.ma_xac_nhan),
       (c.gio_vao_thuc_te,@LT,N'demo_lt','NHAN_PHONG',N'dbo.CHANG_LUU_TRU',c.ma_chang),
       (c.luc_lap_hd,@TN,N'demo_tn','LAP_HOA_DON',N'dbo.CHANG_LUU_TRU',c.ma_chang),
       (c.luc_chot,@TN,N'demo_tn','CHOT_HOA_DON',N'dbo.CHANG_LUU_TRU',c.ma_chang),
       (c.luc_gan_tong,@TN,N'demo_tn','GAN_TONG',N'dbo.CHANG_LUU_TRU',c.ma_chang),
       (t.luc_thanh_toan,@TN,N'demo_tn','DOI_SOAT_TONG',N'dbo.HOA_DON_TONG',t.ma_hoa_don_tong)
    ) e(luc,ma_nv,tai_khoan,hanh_dong,bang,ma);
    IF (SELECT COUNT_BIG(*) FROM dbo.NHAT_KY_KIEM_TOAN)<>104000
        THROW 56310,N'Số sự kiện audit BENCHMARK lệch kịch bản.',1;
 END;

 -- [CA-DEMO-PHU] Nạp tình huống đọc; các lệnh ghi/ca âm đi qua 004–007 riêng.
 IF @CheDo='DEMO'
 BEGIN
  DECLARE @CaDon int=(SELECT ma_don FROM #Lich WHERE id=30001);
  DECLARE @CaDaTra int=(SELECT ma_don FROM #Lich WHERE id=301);
  DECLARE @PhongChan int=(SELECT ma_phong FROM #Lich WHERE id=601);
  DECLARE @CaSuCo int=(SELECT TOP(1) ma_su_co FROM dbo.SU_CO_PHONG ORDER BY ma_phong,thoi_diem_ghi_nhan);
  DECLARE @Phieu int;
  INSERT dbo.DOI_PHONG(ma_don,loai_yeu_cau,mo_ta_nhu_cau,luc_tao)
  VALUES(@CaDon,'DOI_PHONG',N'Khách muốn yên tĩnh hơn, chưa chọn đích',@HomNay);
  INSERT dbo.DOI_PHONG(ma_don,loai_yeu_cau,mo_ta_nhu_cau,luc_tao,ket_qua,ma_nv_xu_ly,luc_xu_ly,ly_do_that_bai)
  VALUES(@CaDon,'DOI_HANG',N'QA khách giữ phòng và cọc ban đầu',@HomNay,'KHONG_AP_DUNG',@LT,@Trua,N'Không còn đích phù hợp');
  -- Ca GOI-CHUYEN: chuyển cùng hạng, cùng chặng, cùng giá; có đồng ý và xác nhận lần 2.
  DECLARE @GoiDon int,@GoiChang int,@GoiPhong int,@GoiId int,@GiaGoi int,@MaDich int,@MaDoi int,@GoiCoc decimal(19,0),@Cuoi date;
  SELECT @GoiDon=l.ma_don,@GoiChang=l.ma_chang,@GoiPhong=l.ma_phong,@GoiId=l.ma_goi,@GiaGoi=l.gia_goi,@Cuoi=l.di,@GoiCoc=x.muc_coc_chot
  FROM #Lich l JOIN dbo.v_XacNhanTheoDon x ON x.ma_don=l.ma_don WHERE l.id=30002;
  SELECT @MaDich=ma_phong FROM dbo.PHONG WHERE so_phong=N'DR-54';
  INSERT dbo.DOI_PHONG(ma_don,loai_yeu_cau,mo_ta_nhu_cau,luc_tao,ma_phong_dich,tu_ngay,den_ngay,ma_goi,gia_goi_bao,
        ma_nv_bao,luc_bao,phan_hoi,luc_phan_hoi,ket_qua,ma_nv_xu_ly,luc_xu_ly)
  VALUES(@GoiDon,'DOI_PHONG',N'QA chuyển studio cùng hạng',DATEADD(hour,8,@HomNay),@MaDich,@NgayMoc,@Cuoi,@GoiId,@GiaGoi,
      @LT,DATEADD(minute,490,@HomNay),'DONG_Y',DATEADD(minute,500,@HomNay),'DA_AP_DUNG',@LT,DATEADD(hour,9,@HomNay));
  SET @MaDoi=SCOPE_IDENTITY();
  INSERT dbo.XAC_NHAN_DON(lan_xac_nhan,ma_doi_phong,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,ma_goi,tong_gia_chot,muc_coc_chot)
  SELECT 2,@MaDoi,DATEADD(hour,9,@HomNay),@LT,x.gio_check_in_thong_bao,@GoiId,@GiaGoi,@GoiCoc
  FROM dbo.v_XacNhanTheoDon x WHERE x.ma_don=@GoiDon AND x.lan_xac_nhan=1;
  INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_phong_dich,ma_chang,ma_chang_dich,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao,ngay_doi_lich)
  VALUES(@GoiPhong,@MaDich,@GoiChang,@GoiChang,@LT,DATEADD(hour,9,@HomNay),1,DATEADD(hour,9,@HomNay),@NgayMoc);
  IF EXISTS(SELECT 1 FROM #Lich WHERE ma_phong=@MaDich AND den<@Cuoi AND @NgayMoc<di AND trang_thai IN('DA_TRA','DANG_O','DA_XAC_NHAN','CHO_KHACH_XAC_NHAN'))
  THROW 56308,N'Phòng đích gói có lịch khác giao nhau.',1;

  INSERT dbo.PHAN_HOI(ma_don,noi_dung,luc_gui)
  SELECT @CaDaTra,N'Căn sạch, cần giảm tiếng ồn',DATEADD(hour,24,CONVERT(datetime2(0),di)) FROM #Lich WHERE id=301;
  INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_nv_lap,luc_lap,loai_chan,tu_ngay,den_ngay,trang_thai,ghi_chu)
  VALUES(@PhongChan,@VH,@HomNay,'THONG_THUONG',@NgayMoc,DATEADD(day,3,@NgayMoc),'CHAN_LICH',N'QA chặn bảo trì theo lịch');
  INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao)
  SELECT ma_phong,ma_chang,@LT,DATEADD(hour,12,CONVERT(datetime2(0),di)),1,DATEADD(hour,12,CONVERT(datetime2(0),di)) FROM #Lich WHERE id=301;
  SET @Phieu=SCOPE_IDENTITY();
  INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,ma_nv_phu_trach)
  VALUES(@Phieu,@LT,@Trua,'CHO_DON',@VH);
  INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao)
  SELECT ma_phong,ma_chang,@LT,DATEADD(hour,12,CONVERT(datetime2(0),di)),1,DATEADD(hour,12,CONVERT(datetime2(0),di)) FROM #Lich WHERE id=401;
  SET @Phieu=SCOPE_IDENTITY();
  INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai,ma_nv_phu_trach)
  VALUES(@Phieu,@LT,@Trua,'DANG_DON',@VH);

  INSERT dbo.PHAT_SINH_CHANG(ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,thuoc_goi,tinh_phi,
       thoi_diem_su_dung,ma_nv_ghi_nhan,trang_thai,luc_xac_nhan)
  SELECT ma_chang,@PhiMuon,1,(SELECT gia_hien_hanh FROM dbo.DICH_VU WHERE ma_dich_vu=@PhiMuon),0,1,
        gio_vao_thuc_te,@LT,'DA_XAC_NHAN',gio_vao_thuc_te
  FROM dbo.CHANG_LUU_TRU WHERE ma_don IN(SELECT ma_don FROM #Lich WHERE id IN(30001,30002));
  INSERT dbo.PHAT_SINH_CHANG(ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,thuoc_goi,tinh_phi,
       thoi_diem_su_dung,ma_nv_ghi_nhan,trang_thai,luc_xac_nhan)
  SELECT c.ma_chang,@Cafe,1,0,1,0,DATEADD(hour,17,c.gio_vao_thuc_te),@VH,'DA_XAC_NHAN',DATEADD(hour,17,c.gio_vao_thuc_te)
  FROM #Lich l JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=l.ma_chang WHERE l.ma_goi IS NOT NULL;

  INSERT dbo.PHAT_SINH_CHANG(ma_chang,ma_dich_vu,so_luong,don_gia_ap_dung,thuoc_goi,tinh_phi,
       thoi_diem_su_dung,ma_nv_ghi_nhan,trang_thai,luc_xac_nhan)
  SELECT c.ma_chang,@Cafe,1,0,0,0,DATEADD(hour,17,c.gio_vao_thuc_te),@VH,'DA_XAC_NHAN',DATEADD(hour,17,c.gio_vao_thuc_te)
  FROM #Lich l JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=l.ma_chang
  JOIN dbo.v_XacNhanTheoDon x ON x.ma_don=l.ma_don AND x.tang_dich_vu=1;

  INSERT dbo.BOI_THUONG_SU_CO(ma_don_truc_tiep,loai_ho_tro,gia_tri,ly_do,trang_thai,ma_nv_duyet,luc_duyet,ma_su_co)
  SELECT l.ma_don,'BOI_THUONG',50000,N'QA căn cứ từ quyết định sự cố','DA_DUYET',@QL,DATEADD(minute,10,s.luc_quyet_dinh),s.ma_su_co
  FROM dbo.SU_CO_PHONG s JOIN #Lich l ON l.ma_phong=s.ma_phong AND l.den=CONVERT(date,s.thoi_diem_ghi_nhan) WHERE s.ma_su_co=@CaSuCo;
 END;

 -- Kiểm số lượng, không xếp chồng phòng ở và không xếp chồng bảo trì.
 IF (SELECT COUNT(*) FROM #Lich)<>@SoDonMongDoi
  OR (SELECT COUNT(*) FROM dbo.PHONG)<>65 THROW 56304,N'Số phòng hoặc số đơn lệch kịch bản.',1;
 IF EXISTS(
  SELECT 1 FROM (SELECT ma_phong,den,LAG(di) OVER(PARTITION BY ma_phong ORDER BY den,di,id) di_truoc
    FROM #Lich WHERE trang_thai IN('DA_TRA','DANG_O','DA_XAC_NHAN','CHO_KHACH_XAC_NHAN')) w WHERE den<di_truoc)
  THROW 56305,N'Có khung giờ cùng phòng giao nhau.',1;
 IF EXISTS(SELECT 1 FROM #Lich l JOIN dbo.VAN_HANH_PHONG v ON v.ma_phong=l.ma_phong AND v.trang_thai='CHAN_LICH'
           WHERE l.trang_thai IN('DA_TRA','DANG_O','DA_XAC_NHAN','CHO_KHACH_XAC_NHAN') AND l.den<v.den_ngay AND v.tu_ngay<l.di)
  THROW 56306,N'Lịch ở chồng lịch bảo trì.',1;
 IF @CheDo='DEMO' AND ((SELECT COUNT(*) FROM dbo.PHAT_SINH_CHANG WHERE ma_dich_vu=@PhiMuon)<>2
 OR EXISTS(SELECT 1 FROM dbo.PHAT_SINH_CHANG f JOIN #Lich l ON l.ma_chang=f.ma_chang
           WHERE f.ma_dich_vu=@PhiMuon AND (f.thoi_diem_su_dung<DATEADD(hour,18,CONVERT(datetime2(0),l.den))
             OR f.thoi_diem_su_dung>=DATEADD(hour,26,CONVERT(datetime2(0),l.den)))))
  THROW 56307,N'Ca nhận muộn phải trong [18:00,02:00) và có chặng.',1;
 EXEC sys.sp_addextendedproperty @name=N'HotelBooking.VanDap.002',@value=@CheDo;
 IF @CheDo='DEMO' EXEC sys.sp_addextendedproperty @name=N'HotelBooking.VanDap.MocDemo',@value=@Trua;
 COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;
SELECT @CheDo AS che_do,@Goc AS bat_dau,@NgayMoc AS ngay_moc,
       (SELECT COUNT(*) FROM dbo.PHONG) so_phong,(SELECT COUNT(*) FROM dbo.DON_DAT_PHONG) so_don,
       (SELECT COUNT(*) FROM dbo.CHANG_LUU_TRU) so_chang,(SELECT COUNT(*) FROM dbo.LUOT_GIU_PHONG) so_luot_giu,
       (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN) so_audit;
SELECT trang_thai,COUNT(*) so_don FROM #Lich GROUP BY trang_thai ORDER BY trang_thai;
IF @CheDo='DEMO'
SELECT COALESCE(h.ten_hang,N'Tổng cộng') ten_hang,COUNT(DISTINCT l.ma_phong) so_phong,COUNT(*) don_da_o,
        SUM(DATEDIFF(day,l.den,CASE WHEN l.di>@NgayMoc THEN @NgayMoc ELSE l.di END)) dem_trong_90_ngay,
        CONVERT(decimal(6,2),100.0*SUM(DATEDIFF(day,l.den,CASE WHEN l.di>@NgayMoc THEN @NgayMoc ELSE l.di END))/(90*COUNT(DISTINCT l.ma_phong))) cong_suat_pct
 FROM #Lich l JOIN dbo.HANG_PHONG h ON h.ma_hang=l.ma_hang WHERE l.trang_thai IN('DA_TRA','DANG_O') GROUP BY GROUPING SETS ((h.ten_hang),()) ORDER BY GROUPING(h.ten_hang),h.ten_hang;
DROP TABLE #TatToan,#Nhom,#Lich,#DanhPhong;
