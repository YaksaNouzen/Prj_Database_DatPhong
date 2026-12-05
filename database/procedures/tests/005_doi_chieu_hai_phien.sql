-- Chạy sau khi hai phiên đã xong bốn ca. Giữ cửa sổ ghi nhận trong 30 phút.
SET NOCOUNT ON;
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV2_Proc_')) <> N'HotelBooking_TV2_Proc_'
    THROW 53900, N'Sai tên CSDL thử TV2.', 1;

DECLARE @Moc datetime2(7) = CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time' AS datetime2(7));
DECLARE @KQ TABLE (ca char(3), doi_chieu nvarchar(125), so_dong int, ket_qua varchar(4));
INSERT @KQ
SELECT 'C01', N'Đơn 12/13 cùng phòng 7 và kỳ, một lượt hiệu lực', COUNT(*), CASE WHEN COUNT(*)=1 THEN 'PASS' ELSE 'FAIL' END
FROM dbo.LUOT_GIU_PHONG WHERE ma_don IN (12,13) AND ma_phong=7
    AND luc_giu<=@Moc AND @Moc<luc_het_han AND (luc_ket_thuc IS NULL OR @Moc<luc_ket_thuc)
UNION ALL
SELECT 'C02', N'Đơn 15 chọn phòng 7 và 8, một lượt hiệu lực', COUNT(*), CASE WHEN COUNT(*)=1 THEN 'PASS' ELSE 'FAIL' END
FROM dbo.LUOT_GIU_PHONG WHERE ma_don=15 AND ma_phong IN (7,8)
    AND luc_giu<=@Moc AND @Moc<luc_het_han AND (luc_ket_thuc IS NULL OR @Moc<luc_ket_thuc)
UNION ALL
SELECT 'C03', N'Đơn 14, một xác nhận lần đầu', COUNT(*), CASE WHEN COUNT(*)=1 THEN 'PASS' ELSE 'FAIL' END
FROM dbo.XAC_NHAN_DON WHERE ma_don=14 AND lan_xac_nhan=1
UNION ALL
SELECT 'C04', N'Đơn 18, một chặng đang mở', COUNT(*), CASE WHEN COUNT(*)=1 THEN 'PASS' ELSE 'FAIL' END
FROM dbo.CHANG_LUU_TRU WHERE ma_don=18 AND trang_thai='DANG_SU_DUNG';

SELECT ca, doi_chieu, so_dong, ket_qua FROM @KQ ORDER BY ca;
SELECT ma_don,trang_thai,ma_phong_du_kien FROM dbo.DON_DAT_PHONG WHERE ma_don IN (12,13,14,15,18) ORDER BY ma_don;
SELECT ma_don,ma_giu,ma_phong,luc_giu,luc_het_han,ly_do_ket_thuc
FROM dbo.LUOT_GIU_PHONG WHERE ma_don IN (12,13,14,15,18) ORDER BY ma_don,ma_giu;

DROP TRIGGER IF EXISTS dbo.TR_TV2_Test_Pause_Giu, dbo.TR_TV2_Test_Pause_XacNhan, dbo.TR_TV2_Test_Pause_CheckIn;
IF EXISTS (SELECT 1 FROM @KQ WHERE ket_qua='FAIL') THROW 53905, N'Đối chiếu đồng thời có ca không đạt.', 1;
