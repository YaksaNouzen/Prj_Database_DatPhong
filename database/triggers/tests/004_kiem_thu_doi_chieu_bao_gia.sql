-- Sau fixture 001 của PR #18 trên DB thử mới, chưa chạy ca 002/003.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE N'HotelBooking[_]TV2[_]Proc[_]%'
    THROW 53980,N'Chọn CSDL thử trước khi chạy.',1;
IF EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON) OR NOT EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=10)
    THROW 53980,N'Cần CSDL thử mới đã nạp fixture PR #18.',1;

DECLARE @Den date='2026-12-15', @Luc datetime2(0)='2026-12-01T08:00:00',
        @Gio datetime2(0)='2026-12-15T14:00:00', @Goi int, @GoiKhac int;
SELECT @Goi=ma_goi FROM dbo.GOI_LUU_TRU WHERE ten_goi=N'Gói thử hai đêm' AND gia_goi=1000000;
IF @Goi IS NULL THROW 53981,N'Thiếu gói mẫu.',1;
INSERT dbo.GOI_LUU_TRU (ma_hang,ten_goi,phien_ban,so_dem_co_dinh,gia_goi,trang_thai_mo_ban)
VALUES (1,N'Gói kiểm thử khác cùng giá',1,2,1000000,'MO_BAN');
SET @GoiKhac=CONVERT(int,SCOPE_IDENTITY());

UPDATE dbo.DON_DAT_PHONG
SET ngay_den=@Den,ngay_di=DATEADD(day,CASE WHEN ma_don<=6 THEN 3 ELSE 2 END,@Den),
    hinh_thuc_tinh_gia=CASE WHEN ma_don<=6 THEN 'THEO_DEM' ELSE 'THEO_GOI' END,
    loai_ky_ap_dung='THUONG',mien_coc_ap_dung=CASE WHEN ma_don<=6 THEN 0 ELSE 1 END
WHERE ma_don BETWEEN 5 AND 10;

INSERT dbo.LUOT_GIU_PHONG
    (ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,ma_goi,don_gia_dem_da_bao,gia_goi_da_bao,muc_coc_da_bao)
SELECT ma_don,ma_don,ngay_den,ngay_di,1,@Luc,
       CASE WHEN ma_don>6 THEN @Goi END,CASE WHEN ma_don<=6 THEN 600000 END,
       CASE WHEN ma_don>6 THEN 1000000 END,CASE WHEN ma_don<=6 THEN 540000 ELSE 0 END
FROM dbo.DON_DAT_PHONG WHERE ma_don BETWEEN 5 AND 10;

DECLARE @Ca TABLE (id int PRIMARY KEY, ten nvarchar(150), ma_goi int NULL, gia_dem decimal(19,0) NULL,
                   mong_loi bit, co_the_trigger_cu_chan bit);
INSERT @Ca VALUES
    (5,N'Giá đêm 700.000 thay vì 600.000, tổng/cọc giữ đúng',NULL,700000,1,0),
    (6,N'Thiếu giá đêm, tổng/cọc giữ đúng',NULL,NULL,1,1),
    (7,N'Mã gói khác nhưng cùng giá',@GoiKhac,NULL,1,0),
    (8,N'Thiếu mã gói, tổng/cọc giữ đúng',NULL,NULL,1,1),
    (9,N'Đúng gói nhưng có đơn giá đêm không áp dụng',@Goi,600000,1,1),
    (10,N'Đúng gói và đơn giá đêm NULL',@Goi,NULL,0,0);

DECLARE @Id int=5,@Ten nvarchar(150),@GoiChot int,@GiaDem decimal(19,0),@MongLoi bit,@CuCoTheChan bit,@Loi int;
DECLARE @KQ TABLE (ca int,dau_vao nvarchar(150),ma_loi int NULL,ket_qua varchar(4));
WHILE @Id<=10
BEGIN
    SELECT @Ten=ten,@GoiChot=ma_goi,@GiaDem=gia_dem,@MongLoi=mong_loi,@CuCoTheChan=co_the_trigger_cu_chan
    FROM @Ca WHERE id=@Id;
    SET @Loi=NULL;

    BEGIN TRY
        INSERT dbo.XAC_NHAN_DON
            (ma_don,lan_xac_nhan,ma_giu,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,
             ma_goi,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
        SELECT ma_don,1,ma_giu,@Luc,1,@Gio,@GoiChot,@GiaDem,tong_gia_da_bao,muc_coc_da_bao
        FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@Id;
    END TRY
    BEGIN CATCH
        SET @Loi=ERROR_NUMBER();
        IF XACT_STATE()<>0 ROLLBACK;
    END CATCH;

    IF @MongLoi=1 AND (@Loi=53101 OR
           (@CuCoTheChan=1 AND @Loi=51504 AND OBJECT_ID(N'dbo.TR_XAC_NHAN_DON_dieu_khoan_don',N'TR') IS NOT NULL))
       AND NOT EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=@Id)
        INSERT @KQ VALUES (@Id,@Ten,@Loi,'PASS');
    ELSE IF @MongLoi=0 AND @Loi IS NULL
       AND EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=@Id AND ma_goi=@Goi AND don_gia_dem_chot IS NULL)
        INSERT @KQ VALUES (@Id,@Ten,@Loi,'PASS');
    ELSE
        INSERT @KQ VALUES (@Id,@Ten,@Loi,'FAIL');
    SET @Id+=1;
END;

SELECT * FROM @KQ ORDER BY ca;
IF EXISTS (SELECT 1 FROM @KQ WHERE ket_qua='FAIL')
    THROW 53989,N'Có ca đối chiếu báo giá không đạt.',1;
