-- Chạy sau DDL, fixture 001 của PR #18 và script trigger. Chỉ dùng DB thử rỗng nghiệp vụ.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME() NOT LIKE N'HotelBooking[_]TV2[_]Proc[_]%'
    THROW 53980,N'Chọn CSDL thử trước khi chạy.',1;
IF NOT EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=1 AND trang_thai='CHO_XEP')
    OR EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON)
    OR EXISTS (SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN)
    THROW 53980,N'Cần CSDL thử mới đã nạp fixture PR #18.',1;

DECLARE @Den date='2026-12-15', @Luc datetime2(0)='2026-12-01T08:00:00',
        @Gio datetime2(0)='2026-12-15T14:00:00', @ThucTe nvarchar(1000), @Truoc int;
DECLARE @KQ TABLE (ca varchar(4), dau_vao nvarchar(180), mong_doi nvarchar(180),
                   thuc_te nvarchar(1000), ket_qua nvarchar(10));

UPDATE dbo.DON_DAT_PHONG
SET hinh_thuc_tinh_gia='THEO_DEM',loai_ky_ap_dung='THUONG',mien_coc_ap_dung=0
WHERE ma_don BETWEEN 5 AND 9;
INSERT dbo.LUOT_GIU_PHONG
    (ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,don_gia_dem_da_bao,muc_coc_da_bao)
SELECT ma_don,11,@Den,DATEADD(day,3,@Den),1,@Luc,600000,540000
FROM dbo.DON_DAT_PHONG WHERE ma_don BETWEEN 5 AND 9;

-- N01
BEGIN TRY
    INSERT dbo.XAC_NHAN_DON (ma_don,lan_xac_nhan,ma_giu,ma_phuong_an,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
    SELECT ma_don,1,ma_giu,NULL,@Luc,1,@Gio,600000,1800000,540000
    FROM dbo.LUOT_GIU_PHONG WHERE ma_don=5;
    IF @@ROWCOUNT<>1 OR NOT EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON AS x JOIN dbo.LUOT_GIU_PHONG AS g ON g.ma_giu=x.ma_giu
                                  WHERE x.ma_don=5 AND x.tong_gia_chot=1800000 AND x.muc_coc_chot=540000 AND g.luc_ket_thuc IS NULL)
        THROW 53981,N'Thiếu bản xác nhận hoặc dữ kiện nhận sai.',1;
    SET @ThucTe=N'Lưu 1 bản, giá 1.800.000đ, cọc 540.000đ, lượt vẫn chưa kết thúc';
    INSERT @KQ VALUES ('N01',N'Đơn 5, tổng 1.800.000 và cọc 540.000, lượt chưa kết thúc',N'Chấp nhận xác nhận trực tiếp lần 1',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('N01',N'Đơn 5, tổng 1.800.000 và cọc 540.000, lượt chưa kết thúc',N'Chấp nhận xác nhận trực tiếp lần 1',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- N02
BEGIN TRY
    BEGIN TRY
        INSERT dbo.XAC_NHAN_DON (ma_don,lan_xac_nhan,ma_giu,ma_phuong_an,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
    SELECT ma_don,1,ma_giu,NULL,@Luc,1,@Gio,600000,1800001,540000
    FROM dbo.LUOT_GIU_PHONG WHERE ma_don=6;
        THROW 53981, N'Lệnh đáng lẽ phải bị từ chối.', 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() <> 53101 OR @@TRANCOUNT<>0 OR XACT_STATE()<>0 THROW;
        SET @ThucTe=CONCAT(N'Nhận mã ',ERROR_NUMBER(),N', giao dịch đã đóng');
    END CATCH;
    IF EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=6) THROW 53981,N'Còn dòng ghi sai.',1;
    INSERT @KQ VALUES ('N02',N'Đơn 6, tổng chốt 1.800.001, cọc vẫn 540.000',N'53101 và không ghi xác nhận',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('N02',N'Đơn 6, tổng chốt 1.800.001, cọc vẫn 540.000',N'53101 và không ghi xác nhận',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- N03
BEGIN TRY
    BEGIN TRY
        INSERT dbo.XAC_NHAN_DON (ma_don,lan_xac_nhan,ma_giu,ma_phuong_an,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
    SELECT ma_don,1,ma_giu,NULL,@Luc,1,@Gio,600000,1800000,540001
    FROM dbo.LUOT_GIU_PHONG WHERE ma_don=7;
        THROW 53981, N'Lệnh đáng lẽ phải bị từ chối.', 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() <> 53101 OR @@TRANCOUNT<>0 OR XACT_STATE()<>0 THROW;
        SET @ThucTe=CONCAT(N'Nhận mã ',ERROR_NUMBER(),N', giao dịch đã đóng');
    END CATCH;
    IF EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=7) THROW 53981,N'Còn dòng ghi sai.',1;
    INSERT @KQ VALUES ('N03',N'Đơn 7, tổng đúng 1.800.000, cọc sai 540.001',N'53101 và không ghi xác nhận',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('N03',N'Đơn 7, tổng đúng 1.800.000, cọc sai 540.001',N'53101 và không ghi xác nhận',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- N04
BEGIN TRY
    BEGIN TRY
        INSERT dbo.XAC_NHAN_DON (ma_don,lan_xac_nhan,ma_giu,ma_phuong_an,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
        SELECT ma_don,1,ma_giu,NULL,@Luc,1,@Gio,600000,
               CASE WHEN ma_don=9 THEN 1800001 ELSE 1800000 END,540000
        FROM dbo.LUOT_GIU_PHONG WHERE ma_don IN (8,9);
        THROW 53981, N'Lệnh đáng lẽ phải bị từ chối.', 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() <> 53101 OR @@TRANCOUNT<>0 OR XACT_STATE()<>0 THROW;
        SET @ThucTe=CONCAT(N'Nhận mã ',ERROR_NUMBER(),N', giao dịch đã đóng');
    END CATCH;
    IF EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don IN (8,9)) THROW 53981,N'INSERT nhiều dòng chỉ rollback một phần.',1;
    INSERT @KQ VALUES ('N04',N'Một INSERT ghi đơn 8 đúng và đơn 9 sai tổng',N'53101 và không ghi cả hai',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('N04',N'Một INSERT ghi đơn 8 đúng và đơn 9 sai tổng',N'53101 và không ghi cả hai',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- N05
BEGIN TRY
    INSERT dbo.PHUONG_AN_DOI_PHONG
        (ma_don,ma_phong_de_xuat,tu_ngay_de_xuat,den_ngay_de_xuat,don_gia_dem_de_xuat,
         ma_nv_de_xuat,luc_de_xuat,ket_qua_phan_hoi,luc_phan_hoi,ket_qua_ap_dung,luc_xu_ly,ma_nv_xu_ly)
    SELECT ma_don,11,@Den,DATEADD(day,3,@Den),700000,1,@Luc,'DONG_Y',@Luc,'DA_AP_DUNG',@Luc,1
    FROM dbo.DON_DAT_PHONG WHERE ma_don=5;
    DECLARE @PhuongAn int=CONVERT(int,SCOPE_IDENTITY());
    INSERT dbo.XAC_NHAN_DON (ma_don,lan_xac_nhan,ma_giu,ma_phuong_an,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
    VALUES (5,2,NULL,@PhuongAn,@Luc,1,@Gio,700000,2100000,630000);
    IF NOT EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=5 AND lan_xac_nhan=2 AND ma_phuong_an=@PhuongAn
                  AND tong_gia_chot=2100000 AND muc_coc_chot=630000)
        THROW 53981,N'Không lưu đúng bản từ phương án.',1;
    SET @ThucTe=N'Lưu bản 2, giá 2.100.000đ, cọc 630.000đ';
    INSERT @KQ VALUES ('N05',N'Phương án đổi phòng của đơn 5 đã đồng ý, bản 2 giá 2.100.000',N'Chấp nhận giá/cọc bản 2 khác báo giá lần đầu',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('N05',N'Phương án đổi phòng của đơn 5 đã đồng ý, bản 2 giá 2.100.000',N'Chấp nhận giá/cọc bản 2 khác báo giá lần đầu',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- N06
BEGIN TRY
    IF OBJECT_ID(N'dbo.TR_XAC_NHAN_DON_giu_ban_xac_nhan',N'TR') IS NULL
    BEGIN
        BEGIN TRY
        UPDATE dbo.XAC_NHAN_DON SET tong_gia_chot=1800001 WHERE ma_don=5 AND lan_xac_nhan=1;
        THROW 53981, N'Lệnh đáng lẽ phải bị từ chối.', 1;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() <> 53101 OR @@TRANCOUNT<>0 OR XACT_STATE()<>0 THROW;
        SET @ThucTe=CONCAT(N'Nhận mã ',ERROR_NUMBER(),N', giao dịch đã đóng');
    END CATCH;
    END
    ELSE
    BEGIN
        -- Trên nhánh migration, SQL Server có thể chạy một trong hai trigger UPDATE trước.
        BEGIN TRY
            UPDATE dbo.XAC_NHAN_DON SET tong_gia_chot=1800001 WHERE ma_don=5 AND lan_xac_nhan=1;
            THROW 53981,N'Lệnh đáng lẽ bị từ chối.',1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() NOT IN (51801,53101) OR @@TRANCOUNT<>0 OR XACT_STATE()<>0 THROW;
            SET @ThucTe=CONCAT(N'Nhận mã ',ERROR_NUMBER(),N', giao dịch đã đóng');
        END CATCH;
    END;
    IF NOT EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=5 AND lan_xac_nhan=1 AND tong_gia_chot=1800000 AND muc_coc_chot=540000)
        THROW 53981,N'Bản ghi gốc đã bị đổi.',1;
    INSERT @KQ VALUES ('N06',N'UPDATE trực tiếp giá bản 1 đã ghi ở snapshot',N'53101, giá và cọc cũ nguyên vẹn',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('N06',N'UPDATE trực tiếp giá bản 1 đã ghi ở snapshot',N'53101, giá và cọc cũ nguyên vẹn',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- A01
BEGIN TRY
    DECLARE @Dau datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    UPDATE dbo.DON_DAT_PHONG SET trang_thai='CHO_KHACH_XAC_NHAN' WHERE ma_don=1;
    IF (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND hanh_dong='DOI_TRANG_THAI')<>1
       OR NOT EXISTS
       (
           SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND hanh_dong='DOI_TRANG_THAI' AND khoa_ban_ghi=N'1'
             AND truoc_thay_doi=N'{"trang_thai":"CHO_XEP"}'
             AND sau_thay_doi=N'{"trang_thai":"CHO_KHACH_XAC_NHAN"}'
             AND tai_khoan_thuc_hien=ORIGINAL_LOGIN() AND ma_nhan_vien IS NULL AND ma_khach IS NULL
             AND ma_lien_ket_giao_dich IS NULL
             AND thoi_diem BETWEEN @Dau AND CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time')
       ) THROW 53981,N'Log đơn lẻ sai nội dung.',1;
    SET @ThucTe=N'1 log, đúng JSON, thời điểm và login SQL, không gán mã tác nhân';
    INSERT @KQ VALUES ('A01',N'Đơn 1 chuyển CHO_XEP → CHO_KHACH_XAC_NHAN',N'1 log đúng khóa, cũ/mới, thời điểm và login SQL',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('A01',N'Đơn 1 chuyển CHO_XEP → CHO_KHACH_XAC_NHAN',N'1 log đúng khóa, cũ/mới, thời điểm và login SQL',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- A02
BEGIN TRY
    SET @Truoc=ISNULL((SELECT MAX(ma_nhat_ky) FROM dbo.NHAT_KY_KIEM_TOAN),0);
    UPDATE dbo.DON_DAT_PHONG SET trang_thai=CASE ma_don WHEN 1 THEN 'CHO_LE_TAN_XAC_NHAN'
                  WHEN 2 THEN 'CHO_KHACH_XAC_NHAN' ELSE trang_thai END WHERE ma_don IN (1,2,3);
    IF (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND hanh_dong='DOI_TRANG_THAI' AND ma_nhat_ky>@Truoc)<>2
       OR EXISTS
       (
           SELECT k,cu,moi FROM (VALUES (N'1','CHO_KHACH_XAC_NHAN','CHO_LE_TAN_XAC_NHAN'),(N'2','CHO_XEP','CHO_KHACH_XAC_NHAN')) AS t(k,cu,moi)
           EXCEPT
           SELECT khoa_ban_ghi,JSON_VALUE(truoc_thay_doi,'$.trang_thai'),JSON_VALUE(sau_thay_doi,'$.trang_thai')
           FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND hanh_dong='DOI_TRANG_THAI' AND ma_nhat_ky>@Truoc
       ) THROW 53981,N'Log nhiều dòng sai số lượng hoặc ghép sai đơn.',1;
    SET @ThucTe=N'2 log đúng khóa 1 và 2, đơn 3 không sinh log';
    INSERT @KQ VALUES ('A02',N'Một UPDATE chạm 3 đơn, chỉ đơn 1 và 2 đổi trạng thái',N'2 log mới, mỗi đơn giữ cặp trạng thái riêng',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('A02',N'Một UPDATE chạm 3 đơn, chỉ đơn 1 và 2 đổi trạng thái',N'2 log mới, mỗi đơn giữ cặp trạng thái riêng',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- A03
BEGIN TRY
    SET @Truoc=ISNULL((SELECT MAX(ma_nhat_ky) FROM dbo.NHAT_KY_KIEM_TOAN),0);
    UPDATE dbo.DON_DAT_PHONG SET trang_thai=trang_thai WHERE ma_don IN (1,2,3);
    UPDATE dbo.DON_DAT_PHONG SET ma_phong_du_kien=1 WHERE ma_don=3;
    IF EXISTS(SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND hanh_dong='DOI_TRANG_THAI' AND ma_nhat_ky>@Truoc)
        THROW 53981,N'Có log từ cập nhật không đổi trạng thái.',1;
    SET @ThucTe=N'0 log mới';
    INSERT @KQ VALUES ('A03',N'SET trang_thai = trang_thai; cập nhật riêng phòng',N'0 log mới',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('A03',N'SET trang_thai = trang_thai; cập nhật riêng phòng',N'0 log mới',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

-- A04
BEGIN TRY
    SET @Truoc=ISNULL((SELECT MAX(ma_nhat_ky) FROM dbo.NHAT_KY_KIEM_TOAN),0);
    BEGIN TRANSACTION;
    UPDATE dbo.DON_DAT_PHONG SET trang_thai='CHO_KHACH_XAC_NHAN' WHERE ma_don=3;
    IF NOT EXISTS(SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN WHERE doi_tuong=N'dbo.DON_DAT_PHONG' AND hanh_dong='DOI_TRANG_THAI' AND khoa_ban_ghi=N'3' AND ma_nhat_ky>@Truoc
                  AND JSON_VALUE(truoc_thay_doi,'$.trang_thai')='CHO_XEP'
                  AND JSON_VALUE(sau_thay_doi,'$.trang_thai')='CHO_KHACH_XAC_NHAN')
        THROW 53981,N'Không thấy log hợp lệ trong giao dịch.',1;
    ROLLBACK TRANSACTION;
    IF EXISTS(SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN WHERE ma_nhat_ky>@Truoc)
       OR NOT EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don=3 AND trang_thai='CHO_XEP')
        THROW 53981,N'Đơn hoặc log không hoàn tác.',1;
    SET @ThucTe=N'1 log trước rollback, 0 log mới sau rollback, đơn về CHO_XEP';
    INSERT @KQ VALUES ('A04',N'Đơn 3 đổi trạng thái trong BEGIN TRAN rồi ROLLBACK',N'Thấy 1 log trong giao dịch, sau rollback log và trạng thái quay lại',@ThucTe,N'PASS');
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    INSERT @KQ VALUES ('A04',N'Đơn 3 đổi trạng thái trong BEGIN TRAN rồi ROLLBACK',N'Thấy 1 log trong giao dịch, sau rollback log và trạng thái quay lại',CONCAT(ERROR_NUMBER(),N' ',ERROR_MESSAGE()),N'FAIL');
END CATCH;

SELECT * FROM @KQ ORDER BY ca;
IF EXISTS(SELECT 1 FROM @KQ WHERE ket_qua=N'FAIL') THROW 53989,N'Có ca trigger không đạt.',1;
