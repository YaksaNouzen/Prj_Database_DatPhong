-- SSMS: sau 001_fixture_tv2.sql. Chạy nguyên file trên CSDL thử.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV2_Proc_')) <> N'HotelBooking_TV2_Proc_'
    THROW 53900, N'Sai tên CSDL thử TV2.', 1;

DECLARE @Ngay date = (SELECT ngay_den FROM dbo.DON_DAT_PHONG WHERE ma_don=1), @Giu int, @Gio datetime2(0),
        @Luc datetime2(0) = CONVERT(datetime2(0),CONVERT(char(19),
            CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time' AS datetime2(7)),126),126),
        @ThucTe nvarchar(1000);
DECLARE @TrongGio bit = CASE WHEN @Luc >= DATEADD(hour,14,CONVERT(datetime2(0),@Ngay))
                             AND @Luc < DATEADD(hour,25,CONVERT(datetime2(0),@Ngay)) THEN 1 ELSE 0 END;
DECLARE @KQ TABLE (id varchar(8), dau_vao nvarchar(180), mong_doi nvarchar(180), thuc_te nvarchar(1000), ket_qua nvarchar(12));

-- F01
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        IF NOT (dbo.ufn_TV2_TinhMucCocBao(1800000,'THUONG',1)=0
            AND dbo.ufn_TV2_TinhMucCocBao(1800000,'THUONG',0)=540000
            AND dbo.ufn_TV2_TinhMucCocBao(100,'LE',0)=100
            AND dbo.ufn_TV2_TinhMucCocBao(5,'THUONG',0)=2
            AND dbo.ufn_TV2_TinhMucCocBao(4,'THUONG',0)=1
            AND dbo.ufn_TV2_TinhMucCocBao(9999999999999999999,'THUONG',0)=3000000000000000000) THROW 53901, N'Kết quả cọc hoặc làm tròn sai', 1;
        SET @ThucTe=N'0, 540.000, 100; 1,5 → 2; 1,2 → 1; kiểm tra cả giá cực đại';
        INSERT @KQ VALUES ('F01',N'Tổng 1.800.000; 5; 100',N'Cọc 0/30/100%; 1,5đ làm tròn thành 2đ',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('F01',N'Tổng 1.800.000; 5; 100',N'Cọc 0/30/100%; 1,5đ làm tròn thành 2đ',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- F02
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        IF NOT (dbo.ufn_TV2_TinhMucCocBao(NULL,'THUONG',1) IS NULL
            AND dbo.ufn_TV2_TinhMucCocBao(100,'LE',1) IS NULL
            AND dbo.ufn_TV2_TinhMucCocBao(100,'SAI',0) IS NULL
            AND dbo.ufn_TV2_TinhMucCocBao(100,NULL,0) IS NULL
            AND dbo.ufn_TV2_TinhMucCocBao(100,'LE',NULL) IS NULL
            AND dbo.ufn_TV2_TinhMucCocBao(-1,'THUONG',0) IS NULL
            AND NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(NULL,@Ngay,DATEADD(day,1,@Ngay),@Luc,NULL))
            AND NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,@Ngay,@Ngay,@Luc,NULL))
            AND NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,NULL,@Ngay,@Luc,NULL))
            AND NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,@Ngay,DATEADD(day,1,@Ngay),NULL,NULL))) THROW 53901, N'Hàm chấp nhận tham số sai', 1;
        SET @ThucTe=N'NULL và tập rỗng đúng các trường hợp';
        INSERT @KQ VALUES ('F02',N'Thiếu/sai loại kỳ, tiền, ngày hoặc hạng',N'Scalar NULL, TVF rỗng',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('F02',N'Thiếu/sai loại kỳ, tiền, ngày hoặc hạng',N'Scalar NULL, TVF rỗng',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P01
IF @TrongGio = 0
    INSERT @KQ VALUES ('P01',N'Đơn 1, phòng 1, 2 đêm thường',N'Chờ xếp → chờ khách → xác nhận → đang ở; cọc 0',N'Chạy fixture và test sau 14:00, trước 01:00 hôm sau.',N'CHƯA CHẠY');
ELSE
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 1, 1, 1;
        IF NOT (EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG AS d JOIN dbo.LUOT_GIU_PHONG AS g ON g.ma_don=d.ma_don WHERE d.ma_don=1 AND d.trang_thai='CHO_KHACH_XAC_NHAN' AND g.muc_coc_da_bao=0 AND g.tong_gia_da_bao=1200000 AND g.luc_het_han=DATEADD(minute,30,g.luc_giu))) THROW 53901, N'Giữ phòng hoặc báo giá sai', 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 1;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 1;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 1;
        EXEC dbo.usp_TV2_XacNhanDonLanDau 1, @Giu, 1, @Gio;
        IF NOT (EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG AS d JOIN dbo.XAC_NHAN_DON AS x ON x.ma_don=d.ma_don JOIN dbo.LUOT_GIU_PHONG AS g ON g.ma_giu=x.ma_giu WHERE d.ma_don=1 AND d.trang_thai='DA_XAC_NHAN' AND d.ty_le_coc_ap_dung=0 AND x.lan_xac_nhan=1 AND x.gio_check_in_thong_bao=@Gio AND x.muc_coc_chot=0 AND g.ly_do_ket_thuc='XAC_NHAN_DAT' AND g.luc_ket_thuc=x.luc_xac_nhan)) THROW 53901, N'Không chuyển đúng lượt giữ thành lịch đặt', 1;
        EXEC dbo.usp_TV2_CheckInTrucTiep 1, 1;
        IF NOT (EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG AS d JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don=d.ma_don WHERE d.ma_don=1 AND d.trang_thai='DANG_O' AND c.ma_phong=1 AND c.trang_thai='DANG_SU_DUNG' AND c.don_gia_ap_dung=600000 AND c.hinh_thuc_bat_dau='TRUC_TIEP' AND c.tu_dem=d.ngay_den AND c.den_dem=d.ngay_di) AND (SELECT COUNT(*) FROM dbo.XAC_NHAN_DON WHERE ma_don=1)=1) THROW 53901, N'Check-in ghi sai trạng thái, giá, kỳ hoặc lịch sử', 1;
        SET @ThucTe=N'Cọc 0; chặng mở TRUC_TIEP giá 600.000đ; một bản xác nhận';
        INSERT @KQ VALUES ('P01',N'Đơn 1, phòng 1, 2 đêm thường',N'Chờ xếp → chờ khách → xác nhận → đang ở; cọc 0',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P01',N'Đơn 1, phòng 1, 2 đêm thường',N'Chờ xếp → chờ khách → xác nhận → đang ở; cọc 0',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P02
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 5, 5, 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 5;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 5;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 5;
        BEGIN TRY
            EXEC dbo.usp_TV2_XacNhanDonLanDau 5, @Giu, 1, @Gio;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53027 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        INSERT dbo.KHOAN_COC (ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
        VALUES (15,'TV2-COC-15',540000,'TIEN_MAT',@Luc,1);
        BEGIN TRY
            EXEC dbo.usp_TV2_XacNhanDonLanDau 5, @Giu, 1, @Gio;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53027 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=5)
            AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=5 AND hinh_thuc_tinh_gia IS NULL
                        AND trang_thai='CHO_LE_TAN_XAC_NHAN')) THROW 53901, N'Có dấu vết xác nhận dù ca bị từ chối', 1;
        INSERT @KQ VALUES ('P02',N'Đơn 5, 3 đêm, phòng 5; 540.000đ của đơn 15',N'Thiếu cọc và cọc sai đơn cùng bị chặn 53027',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P02',N'Đơn 5, 3 đêm, phòng 5; 540.000đ của đơn 15',N'Thiếu cọc và cọc sai đơn cùng bị chặn 53027',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P03
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        INSERT dbo.KHOAN_COC (ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
        VALUES (5,'TV2-COC-5',540000,'TIEN_MAT',@Luc,1);
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 5;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 5;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 5;
        EXEC dbo.usp_TV2_XacNhanDonLanDau 5, @Giu, 1, @Gio;
        IF NOT (EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON AS x JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don=x.ma_don WHERE x.ma_don=5 AND x.muc_coc_chot=540000 AND x.don_gia_dem_chot=600000 AND x.tong_gia_chot=1800000 AND d.ty_le_coc_ap_dung=30 AND d.trang_thai='DA_XAC_NHAN')) THROW 53901, N'Đủ ngưỡng nhưng kết quả không đúng', 1;
        SET @ThucTe=N'Chốt 540.000đ, giá đêm 600.000đ';
        INSERT @KQ VALUES ('P03',N'Thêm đúng 540.000đ vào đơn 5',N'Xác nhận thành công đúng ngưỡng và giữ giá báo',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P03',N'Thêm đúng 540.000đ vào đơn 5',N'Xác nhận thành công đúng ngưỡng và giữ giá báo',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P04
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 6, 12, 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 6;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 6;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 6;
        IF NOT (EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_giu=@Giu AND tong_gia_da_bao=1800000 AND muc_coc_da_bao=1800000 AND don_gia_dem_da_bao=600000)) THROW 53901, N'BR22 và BR40 bị trộn', 1;
        INSERT dbo.KHOAN_COC (ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
        VALUES (6,'TV2-COC-6',1800000,'TIEN_MAT',@Luc,1);
        INSERT dbo.XU_LY_COC (ma_coc,ma_giao_dich_xu_ly,loai_xu_ly,so_tien,ly_do,luc_xu_ly,ma_nv_xu_ly)
        SELECT ma_coc,'TV2-HOAN-6','HOAN',1,N'Hoàn thử',@Luc,1 FROM dbo.KHOAN_COC WHERE ma_don=6;
        BEGIN TRY
            EXEC dbo.usp_TV2_XacNhanDonLanDau 6, @Giu, 1, @Gio;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53027 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=6)
            AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=6 AND hinh_thuc_tinh_gia IS NULL
                        AND trang_thai='CHO_LE_TAN_XAC_NHAN')) THROW 53901, N'Có dấu vết xác nhận dù ca bị từ chối', 1;
        INSERT @KQ VALUES ('P04',N'Đơn 6 gồm một đêm lễ, hai đêm thường',N'Giá đêm thường 600.000đ, cọc 100%; đã hoàn 1đ thì bị chặn',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P04',N'Đơn 6 gồm một đêm lễ, hai đêm thường',N'Giá đêm thường 600.000đ, cọc 100%; đã hoàn 1đ thì bị chặn',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P05
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 7, 12, 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 7;
        SET @Gio=DATEADD(day,8,CONVERT(datetime2(0),@Ngay));
        BEGIN TRY
            EXEC dbo.usp_TV2_XacNhanDonLanDau 7, @Giu, 1, @Gio;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53024 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        BEGIN TRY
            EXEC dbo.usp_TV2_XacNhanDonLanDau 8, @Giu, 1, @Gio;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53020 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don IN (7,8))) THROW 53901, N'Có xác nhận sai lượt', 1;
        SET @ThucTe=N'53024 và 53020; không tạo bản xác nhận';
        INSERT @KQ VALUES ('P05',N'Đơn 7 chưa đồng ý, thử dùng lượt đó cho đơn 8',N'53024 và 53020',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P05',N'Đơn 7 chưa đồng ý, thử dùng lượt đó cho đơn 8',N'53024 và 53020',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P06
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 9, 5, 1;
        EXEC dbo.usp_TV2_GiuPhong 10, 5, 1;
        BEGIN TRY
            EXEC dbo.usp_TV2_GiuPhong 8, 12, 1;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53006 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT ((SELECT COUNT(*) FROM dbo.LUOT_GIU_PHONG WHERE ma_phong=5 AND ma_don IN (9,10))=2 AND NOT EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=8)) THROW 53901, N'Kết quả dữ liệu chạm/chồng không đúng', 1;
        SET @ThucTe=N'Cả 9 và 10 có lượt giữ; 8 bị chặn 53006';
        INSERT @KQ VALUES ('P06',N'Đơn 9/10 chạm ngày, đơn 8 thử chồng phòng 12 đã giữ bởi 7',N'Hai kỳ chạm được giữ; kỳ chồng bị chặn 53006',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P06',N'Đơn 9/10 chạm ngày, đơn 8 thử chồng phòng 12 đã giữ bởi 7',N'Hai kỳ chạm được giữ; kỳ chồng bị chặn 53006',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P07
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        DECLARE @Giu11 datetime2(0) = DATEADD(minute,-30,CONVERT(datetime2(0),CONVERT(char(19),
            CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time' AS datetime2(7)),126),126));
        DECLARE @Han11 datetime2(0) = DATEADD(minute,30,@Giu11);
        INSERT dbo.LUOT_GIU_PHONG
            (ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,don_gia_dem_da_bao,muc_coc_da_bao,luc_khach_dong_y)
        SELECT ma_don,5,ngay_den,ngay_di,1,@Giu11,600000,0,@Giu11 FROM dbo.DON_DAT_PHONG WHERE ma_don=11;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 11;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 11;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 11;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,DATEADD(day,16,@Ngay),DATEADD(day,18,@Ngay),DATEADD(second,-1,@Han11),NULL) WHERE ma_phong=5) AND EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,DATEADD(day,16,@Ngay),DATEADD(day,18,@Ngay),@Han11,NULL) WHERE ma_phong=5)) THROW 53901, N'Biên hiệu lực của lượt giữ sai', 1;
        BEGIN TRY
            EXEC dbo.usp_TV2_XacNhanDonLanDau 11, @Giu, 1, @Gio;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53022 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=11)
            AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=11 AND hinh_thuc_tinh_gia IS NULL
                        AND trang_thai='CHO_LE_TAN_XAC_NHAN')) THROW 53901, N'Có dấu vết xác nhận dù ca bị từ chối', 1;
        SET @ThucTe=CONCAT(N'TVF so đúng hai mốc; 53022; hạn ', CONVERT(char(19),@Han11,126));
        INSERT @KQ VALUES ('P07',N'Đơn 11, lượt có hạn bằng giây hiện tại',N'TVF chặn trước hạn và mở đúng hạn; xác nhận từ chối 53022',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P07',N'Đơn 11, lượt có hạn bằng giây hiện tại',N'TVF chặn trước hạn và mở đúng hạn; xác nhận từ chối 53022',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P08
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 21, 12, 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 21;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 21;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 21;
        INSERT dbo.VAN_HANH_PHONG (ma_phong,ma_nv_lap,luc_lap,loai_chan,tu_ngay,den_ngay,trang_thai,ghi_chu)
        VALUES (12,1,@Luc,'THONG_THUONG',DATEADD(day,42,@Ngay),DATEADD(day,44,@Ngay),'CHAN_LICH',N'Chặn thử');
        BEGIN TRY
            EXEC dbo.usp_TV2_XacNhanDonLanDau 21, @Giu, 1, @Gio;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53025 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=21)
            AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=21 AND hinh_thuc_tinh_gia IS NULL
                        AND trang_thai='CHO_LE_TAN_XAC_NHAN')) THROW 53901, N'Có dấu vết xác nhận dù ca bị từ chối', 1;
        INSERT @KQ VALUES ('P08',N'Đơn 21, chặn phòng 12 sau báo giá',N'53025 khi xác nhận lại lịch',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P08',N'Đơn 21, chặn phòng 12 sau báo giá',N'53025 khi xác nhận lại lịch',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P09
IF @TrongGio = 0
    INSERT @KQ VALUES ('P09',N'Đơn 2, phòng 2 có phiếu CHO_DON',N'53039, đơn giữ nguyên đã xác nhận',N'Chạy fixture và test sau 14:00, trước 01:00 hôm sau.',N'CHƯA CHẠY');
ELSE
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 2, 2, 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 2;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 2;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 2;
        EXEC dbo.usp_TV2_XacNhanDonLanDau 2, @Giu, 1, @Gio;
        BEGIN TRY
            EXEC dbo.usp_TV2_CheckInTrucTiep 2, 1;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53039 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=2)
            AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=2 AND trang_thai='DA_XAC_NHAN')) THROW 53901, N'Ca chặn check-in làm thay đổi dữ liệu', 1;
        INSERT @KQ VALUES ('P09',N'Đơn 2, phòng 2 có phiếu CHO_DON',N'53039, đơn giữ nguyên đã xác nhận',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P09',N'Đơn 2, phòng 2 có phiếu CHO_DON',N'53039, đơn giữ nguyên đã xác nhận',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P10
IF @TrongGio = 0
    INSERT @KQ VALUES ('P10',N'Đơn 3 confirm phòng 3, sau đó chặn bảo trì',N'53038, đơn giữ nguyên đã xác nhận',N'Chạy fixture và test sau 14:00, trước 01:00 hôm sau.',N'CHƯA CHẠY');
ELSE
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 3, 3, 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 3;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 3;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 3;
        EXEC dbo.usp_TV2_XacNhanDonLanDau 3, @Giu, 1, @Gio;
        INSERT dbo.VAN_HANH_PHONG (ma_phong,ma_nv_lap,luc_lap,loai_chan,tu_ngay,den_ngay,trang_thai,ghi_chu)
        VALUES (3,1,@Luc,'THONG_THUONG',DATEADD(day,0,@Ngay),DATEADD(day,2,@Ngay),'CHAN_LICH',N'Chặn thử');
        BEGIN TRY
            EXEC dbo.usp_TV2_CheckInTrucTiep 3, 1;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53038 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=3)
            AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=3 AND trang_thai='DA_XAC_NHAN')) THROW 53901, N'Ca chặn check-in làm thay đổi dữ liệu', 1;
        INSERT @KQ VALUES ('P10',N'Đơn 3 confirm phòng 3, sau đó chặn bảo trì',N'53038, đơn giữ nguyên đã xác nhận',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P10',N'Đơn 3 confirm phòng 3, sau đó chặn bảo trì',N'53038, đơn giữ nguyên đã xác nhận',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P11
IF @TrongGio = 0
    INSERT @KQ VALUES ('P11',N'Đơn 4 có lịch xác nhận, phòng 4 đang có khách',N'53037, đơn giữ nguyên đã xác nhận',N'Chạy fixture và test sau 14:00, trước 01:00 hôm sau.',N'CHƯA CHẠY');
ELSE
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        -- Dựng trạng thái xung đột giả qua DDL để thử check-in.
        INSERT dbo.LUOT_GIU_PHONG
            (ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,don_gia_dem_da_bao,
             muc_coc_da_bao,luc_khach_dong_y,luc_ket_thuc,ly_do_ket_thuc)
        SELECT ma_don,4,ngay_den,ngay_di,1,@Luc,600000,0,@Luc,@Luc,'XAC_NHAN_DAT' FROM dbo.DON_DAT_PHONG WHERE ma_don=4;
        SET @Giu=CONVERT(int,SCOPE_IDENTITY());
        UPDATE dbo.DON_DAT_PHONG SET hinh_thuc_tinh_gia='THEO_DEM',loai_ky_ap_dung='THUONG',mien_coc_ap_dung=1 WHERE ma_don=4;
        INSERT dbo.XAC_NHAN_DON
            (ma_don,lan_xac_nhan,ma_giu,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
        VALUES (4,1,@Giu,@Luc,1,DATEADD(hour,14,CONVERT(datetime2(0),@Ngay)),600000,1200000,0);
        UPDATE dbo.DON_DAT_PHONG SET trang_thai='DA_XAC_NHAN',ma_phong_du_kien=4 WHERE ma_don=4;
        BEGIN TRY
            EXEC dbo.usp_TV2_CheckInTrucTiep 4, 1;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53037 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=4)
            AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=4 AND trang_thai='DA_XAC_NHAN')) THROW 53901, N'Ca chặn check-in làm thay đổi dữ liệu', 1;
        INSERT @KQ VALUES ('P11',N'Đơn 4 có lịch xác nhận, phòng 4 đang có khách',N'53037, đơn giữ nguyên đã xác nhận',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P11',N'Đơn 4 có lịch xác nhận, phòng 4 đang có khách',N'53037, đơn giữ nguyên đã xác nhận',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P12
IF @TrongGio = 0
    INSERT @KQ VALUES ('P12',N'Gọi check-in lại đơn 1 đang có chặng mở; gọi confirm lần 2 đơn 5',N'53031 và 53021, vẫn chỉ có một chặng/xác nhận',N'Chạy fixture và test sau 14:00, trước 01:00 hôm sau.',N'CHƯA CHẠY');
ELSE
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        BEGIN TRY
            EXEC dbo.usp_TV2_CheckInTrucTiep 1, 1;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53031 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 5;
        SET @Gio=DATEADD(day,5,CONVERT(datetime2(0),@Ngay));
        BEGIN TRY
            EXEC dbo.usp_TV2_XacNhanDonLanDau 5, @Giu, 1, @Gio;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53021 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT ((SELECT COUNT(*) FROM dbo.CHANG_LUU_TRU WHERE ma_don=1 AND trang_thai='DANG_SU_DUNG')=1 AND (SELECT COUNT(*) FROM dbo.XAC_NHAN_DON WHERE ma_don=5 AND lan_xac_nhan=1)=1) THROW 53901, N'Sinh dữ liệu trùng', 1;
        SET @ThucTe=N'53031 và 53021; một chặng, một xác nhận';
        INSERT @KQ VALUES ('P12',N'Gọi check-in lại đơn 1 đang có chặng mở; gọi confirm lần 2 đơn 5',N'53031 và 53021, vẫn chỉ có một chặng/xác nhận',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P12',N'Gọi check-in lại đơn 1 đang có chặng mở; gọi confirm lần 2 đơn 5',N'53031 và 53021, vẫn chỉ có một chặng/xác nhận',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P13
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        BEGIN TRY
            EXEC dbo.usp_TV2_GiuPhong 19, 13, 1;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53007 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=19)) THROW 53901, N'Đã tạo lượt dù chưa xác minh miễn cọc', 1;
        INSERT @KQ VALUES ('P13',N'Đơn 19, 3 đêm thường, ngày đến mai, đơn không có ngày gửi',N'53007 và không ghi lượt giữ',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P13',N'Đơn 19, 3 đêm thường, ngày đến mai, đơn không có ngày gửi',N'53007 và không ghi lượt giữ',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P14
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 20, 12, 1;
        IF NOT (EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=20 AND don_gia_dem_da_bao=800000 AND muc_coc_da_bao=1600000 AND tong_gia_da_bao=1600000)) THROW 53901, N'Sai giá lễ khi bằng số đêm', 1;
        SET @ThucTe=N'800.000đ/đêm, cọc 1.600.000đ';
        INSERT @KQ VALUES ('P14',N'Đơn 20, một đêm lễ và một đêm thường',N'Giá lễ 800.000đ, cọc 1.600.000đ, trả cờ quà BR40',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P14',N'Đơn 20, một đêm lễ và một đêm thường',N'Giá lễ 800.000đ, cọc 1.600.000đ, trả cờ quà BR40',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P15
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC(N'CREATE TRIGGER dbo.TR_TV2_Test_Rollback ON dbo.DON_DAT_PHONG AFTER UPDATE AS
            IF EXISTS (SELECT 1 FROM inserted WHERE ma_don=22 AND trang_thai=''CHO_KHACH_XAC_NHAN'')
               AND EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=22)
                THROW 53902, N''Lỗi thử sau INSERT lượt giữ.'', 1;');
        BEGIN TRY
            BEGIN TRY
            EXEC dbo.usp_TV2_GiuPhong 22, 11, 1;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53902 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        END TRY
        BEGIN CATCH
            DROP TRIGGER dbo.TR_TV2_Test_Rollback;
            THROW;
        END CATCH;
        DROP TRIGGER dbo.TR_TV2_Test_Rollback;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=22) AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=22 AND trang_thai='CHO_XEP' AND ma_phong_du_kien IS NULL)) THROW 53901, N'Rollback để lại dữ liệu nửa chừng', 1;
        SET @ThucTe=N'53902 xuất hiện sau INSERT; rollback về CHO_XEP và không còn lượt';
        INSERT @KQ VALUES ('P15',N'Đơn 22 bị lỗi ở UPDATE đơn sau khi INSERT lượt giữ',N'53902; không còn lượt, trạng thái và giao dịch giữ nguyên',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P15',N'Đơn 22 bị lỗi ở UPDATE đơn sau khi INSERT lượt giữ',N'53902; không còn lượt, trạng thái và giao dịch giữ nguyên',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P16
IF @TrongGio = 0
    INSERT @KQ VALUES ('P16',N'Đơn 23 dùng gói hai đêm, phòng 6',N'Đọc giá gói 1.000.000đ; chặng trực tiếp không lưu giá đêm',N'Chạy fixture và test sau 14:00, trước 01:00 hôm sau.',N'CHƯA CHẠY');
ELSE
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 23, 6, 1, 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 23;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 23;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 23;
        EXEC dbo.usp_TV2_XacNhanDonLanDau 23, @Giu, 1, @Gio;
        EXEC dbo.usp_TV2_CheckInTrucTiep 23, 1;
        IF NOT (EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG AS d JOIN dbo.XAC_NHAN_DON AS x ON x.ma_don=d.ma_don JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don=d.ma_don WHERE d.ma_don=23 AND d.hinh_thuc_tinh_gia='THEO_GOI' AND x.ma_goi=1 AND x.tong_gia_chot=1000000 AND c.don_gia_ap_dung IS NULL AND d.trang_thai='DANG_O')) THROW 53901, N'Gói mở chặng với giá đêm hoặc sai trạng thái', 1;
        SET @ThucTe=N'1.000.000đ trọn gói; giá đêm NULL';
        INSERT @KQ VALUES ('P16',N'Đơn 23 dùng gói hai đêm, phòng 6',N'Đọc giá gói 1.000.000đ; chặng trực tiếp không lưu giá đêm',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P16',N'Đơn 23 dùng gói hai đêm, phòng 6',N'Đọc giá gói 1.000.000đ; chặng trực tiếp không lưu giá đêm',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P17
IF @TrongGio = 0
    INSERT @KQ VALUES ('P17',N'Đơn 24, phòng 13 không có dấu vết dọn',N'53039, chưa xác minh sẵn sàng',N'Chạy fixture và test sau 14:00, trước 01:00 hôm sau.',N'CHƯA CHẠY');
ELSE
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        EXEC dbo.usp_TV2_GiuPhong 24, 13, 1;
        SELECT @Giu = ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don = 24;
        UPDATE dbo.LUOT_GIU_PHONG SET luc_khach_dong_y = luc_giu WHERE ma_giu = @Giu;
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_LE_TAN_XAC_NHAN' WHERE ma_don = 24;
        SELECT @Gio = DATEADD(hour, 14, CONVERT(datetime2(0), ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don = 24;
        EXEC dbo.usp_TV2_XacNhanDonLanDau 24, @Giu, 1, @Gio;
        BEGIN TRY
            EXEC dbo.usp_TV2_CheckInTrucTiep 24, 1;
            THROW 53901, N'Lệnh đáng lẽ phải bị từ chối.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <> 53039 THROW;
            IF @@TRANCOUNT <> 0 OR XACT_STATE() <> 0 THROW 53901, N'Giao dịch chưa đóng.', 1;
            SET @ThucTe = CONCAT(N'Mã ', ERROR_NUMBER(), N', giao dịch đã đóng');
        END CATCH;
        IF NOT (NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=24)
            AND EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=24 AND trang_thai='DA_XAC_NHAN')) THROW 53901, N'Ca chặn check-in làm thay đổi dữ liệu', 1;
        INSERT @KQ VALUES ('P17',N'Đơn 24, phòng 13 không có dấu vết dọn',N'53039, chưa xác minh sẵn sàng',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P17',N'Đơn 24, phòng 13 không có dấu vết dọn',N'53039, chưa xác minh sẵn sàng',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- F03
IF @TrongGio = 0
    INSERT @KQ VALUES ('F03',N'Đơn gói 204, đã chuyển 14 → 15 giữ nguyên chặng',N'Phòng 14 khả dụng, 15 chặn theo kỳ còn lại',N'Chạy fixture và test sau 14:00, trước 01:00 hôm sau.',N'CHƯA CHẠY');
ELSE
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        IF NOT (EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,@Ngay,DATEADD(day,1,@Ngay),@Luc,NULL) WHERE ma_phong=14) AND NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(1,@Ngay,DATEADD(day,1,@Ngay),@Luc,NULL) WHERE ma_phong=15) AND (SELECT COUNT(*) FROM dbo.CHANG_LUU_TRU WHERE ma_don=204)=1) THROW 53901, N'TVF lấy sai phòng sau bàn giao', 1;
        SET @ThucTe=N'14 khả dụng; 15 bị chặn; đúng một chặng';
        INSERT @KQ VALUES ('F03',N'Đơn gói 204, đã chuyển 14 → 15 giữ nguyên chặng',N'Phòng 14 khả dụng, 15 chặn theo kỳ còn lại',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('F03',N'Đơn gói 204, đã chuyển 14 → 15 giữ nguyên chặng',N'Phòng 14 khả dụng, 15 chặn theo kỳ còn lại',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P18
BEGIN
    SET @ThucTe = NULL;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @Rc18 int;
        EXEC @Rc18 = dbo.usp_TV2_GiuPhong 16, 13, 1;
        IF @Rc18 <> 53000 OR @@TRANCOUNT <> 1 OR XACT_STATE() <> 1
            THROW 53901, N'Giao dịch caller hoặc mã từ chối không đúng.', 1;
        ROLLBACK TRANSACTION;
        SET @ThucTe=N'53000; giao dịch caller vẫn có thể commit trước khi test tự rollback';
        INSERT @KQ VALUES ('P18',N'Gọi khi caller có giao dịch và XACT_ABORT ON',N'Từ chối mà giao dịch caller vẫn committable',@ThucTe,N'PASS');
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        INSERT @KQ VALUES ('P18',N'Gọi khi caller có giao dịch và XACT_ABORT ON',N'Từ chối mà giao dịch caller vẫn committable',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
    END CATCH;
END;

-- P19
BEGIN TRY
    INSERT dbo.KHOAN_COC (ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan)
    VALUES (6,'TV2-COC-6-BS',1,'TIEN_MAT',@Luc,1);
    SELECT @Giu=ma_giu FROM dbo.LUOT_GIU_PHONG WHERE ma_don=6;
    SELECT @Gio=DATEADD(hour,14,CONVERT(datetime2(0),ngay_den)) FROM dbo.DON_DAT_PHONG WHERE ma_don=6;
    EXEC dbo.usp_TV2_XacNhanDonLanDau 6,@Giu,1,@Gio;
    IF NOT EXISTS
    (
        SELECT 1 FROM dbo.XAC_NHAN_DON AS x JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don=x.ma_don
        WHERE x.ma_don=6 AND x.muc_coc_chot=1800000 AND d.loai_ky_ap_dung='LE'
          AND d.ty_le_coc_ap_dung=100 AND d.trang_thai='DA_XAC_NHAN'
    ) THROW 53901, N'Kết quả chốt cọc lễ sai.', 1;
    INSERT @KQ VALUES ('P19',N'Đơn 6 nộp bù 1đ đã hoàn',N'Đủ đúng ngưỡng 100% sau đối soát',
                       N'Chốt 1.800.000đ sau khi trừ 1đ hoàn và cộng 1đ nộp bù',N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('P19',N'Đơn 6 nộp bù 1đ đã hoàn',N'Đủ đúng ngưỡng 100% sau đối soát',
                       CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

SELECT id, dau_vao, mong_doi, thuc_te, ket_qua FROM @KQ ORDER BY id;
IF EXISTS (SELECT 1 FROM @KQ WHERE ket_qua='FAIL') THROW 53999, N'Có ca kiểm thử FAIL.', 1;
