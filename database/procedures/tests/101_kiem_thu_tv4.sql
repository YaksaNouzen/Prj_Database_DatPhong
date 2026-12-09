-- TV4 · Kiểm thử hàm, thủ tục, trigger, view và quyền thu ngân
-- Chạy một lần trên CSDL thử HotelBooking_TV4_* theo thứ tự:
--   schema/theo-tv/001 → 002 → queries/fixtures/tv4_thu_ngan_fixture.sql
--   → functions/002_function_tv4.sql → views/004_view_tv4.sql → procedures/002_procedure_tv4.sql
--   → triggers/002_trigger_tv4.sql → views/005_quyen_tv4.sql → file này.
-- Mỗi ca ghi một dòng vào #KQ. Cuối file in bảng kết quả và báo lỗi nếu có ca FAIL.
SET NOCOUNT ON;
SET XACT_ABORT OFF;
GO

IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV4_')) <> N'HotelBooking_TV4_'
    THROW 54950, N'Chỉ chạy kiểm thử trên CSDL thử HotelBooking_TV4_.', 1;
IF OBJECT_ID(N'dbo.usp_TV4_QuyetToan', N'P') IS NULL
   OR OBJECT_ID(N'dbo.TR_TV4_XU_LY_COC_doi_soat', N'TR') IS NULL
   OR DATABASE_PRINCIPAL_ID(N'rl_TV4_ThuNgan') IS NULL
    THROW 54951, N'Cài đủ hàm, view, thủ tục, trigger và quyền TV4 trước khi kiểm thử.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.KHOAN_COC WHERE ma_giao_dich_coc = 'COC-D1')
   OR EXISTS (SELECT 1 FROM dbo.HOA_DON_TONG WHERE ma_luot IN (1, 2, 3))
    THROW 54952, N'Cần CSDL vừa nạp fixture TV4 và chưa chạy kiểm thử. Tạo CSDL thử mới để chạy lại.', 1;

IF OBJECT_ID(N'tempdb..#KQ') IS NOT NULL DROP TABLE #KQ;
CREATE TABLE #KQ
(
    stt int IDENTITY(1,1) PRIMARY KEY,
    ca varchar(10) NOT NULL,
    mo_ta nvarchar(200) NOT NULL,
    mong_doi nvarchar(300) NOT NULL,
    thuc_te nvarchar(300) NOT NULL,
    ket_qua AS (CONVERT(varchar(4), CASE WHEN mong_doi = thuc_te THEN 'PASS' ELSE 'FAIL' END))
);
GO

---------------------------------------------------------------------------------------------------
-- F · Hàm
---------------------------------------------------------------------------------------------------
-- F01 · Hóa đơn 7: 1.500.000 + 40.000 phí − 40.000 điều chỉnh đã duyệt; điều chỉnh CHO_DUYET +100.000 không tính.
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
SELECT 'F01', N'Tổng hợp hóa đơn 7 (điều chỉnh, cấn, phân bổ)',
       N'dong=1540000 dc=-40000 tong=1500000 can=450000 pb=1050000 con=0',
       CONCAT(N'dong=', tien_dong, N' dc=', dieu_chinh_duyet, N' tong=', tong_phai_thu,
              N' can=', da_can_coc, N' pb=', da_phan_bo, N' con=', con_phai_thu)
FROM dbo.ufn_TV4_TongHopHoaDon(7);

INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('F02', N'Cọc còn lại: cọc 4 (AC14), cọc 5 (AC10), cọc 6, mã không tồn tại',
        N'0|450000|360000|NULL',
        CONCAT(dbo.ufn_TV4_CocConLai(4), N'|', dbo.ufn_TV4_CocConLai(5), N'|', dbo.ufn_TV4_CocConLai(6),
               N'|', COALESCE(CONVERT(nvarchar(30), dbo.ufn_TV4_CocConLai(999)), N'NULL')));

INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('F03', N'Công nợ đơn 10, đơn 7, đơn 9 (không hóa đơn), đơn không tồn tại',
        N'1200000|0|0|NULL',
        CONCAT(dbo.ufn_TV4_CongNoDon(10), N'|', dbo.ufn_TV4_CongNoDon(7), N'|', dbo.ufn_TV4_CongNoDon(9),
               N'|', COALESCE(CONVERT(nvarchar(30), dbo.ufn_TV4_CongNoDon(999)), N'NULL')));
GO

---------------------------------------------------------------------------------------------------
-- P · Thủ tục nhận cọc
---------------------------------------------------------------------------------------------------
DECLARE @rc int, @Coc1 int, @Coc2 int;
EXEC @rc = dbo.usp_TV4_NhanCoc @MaDon = 10, @MaGiaoDichCoc = 'COC-D10-B', @SoTien = 40000,
                               @PhuongThuc = 'TIEN_MAT', @MaNv = 2, @MaCoc = @Coc1 OUTPUT, @InKetQua = 0;
EXEC @rc = dbo.usp_TV4_NhanCoc @MaDon = 10, @MaGiaoDichCoc = 'COC-D10-B', @SoTien = 40000,
                               @PhuongThuc = 'TIEN_MAT', @MaNv = 2, @MaCoc = @Coc2 OUTPUT, @InKetQua = 0;
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('P01', N'Nhận cọc 40.000 cho đơn 10, gửi lại cùng mã',
        N'cùng mã cọc, RETURN 1, đơn 10 có 2 khoản cọc',
        CONCAT(CASE WHEN @Coc1 = @Coc2 THEN N'cùng mã cọc' ELSE N'khác mã cọc' END,
               N', RETURN ', @rc, N', đơn 10 có ',
               (SELECT COUNT(*) FROM dbo.KHOAN_COC WHERE ma_don = 10), N' khoản cọc'));
GO

BEGIN TRY
    EXEC dbo.usp_TV4_NhanCoc @MaDon = 10, @MaGiaoDichCoc = 'COC-D10-B', @SoTien = 50000,
                             @PhuongThuc = 'TIEN_MAT', @MaNv = 2, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P02', N'Gửi lại mã cọc với số tiền khác', N'54011', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P02', N'Gửi lại mã cọc với số tiền khác', N'54011', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

BEGIN TRY
    EXEC dbo.usp_TV4_NhanCoc @MaDon = 9, @MaGiaoDichCoc = 'COC-D9-B', @SoTien = 10000,
                             @PhuongThuc = 'TIEN_MAT', @MaNv = 2, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P03', N'Nhận cọc cho đơn đã hủy', N'54013', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P03', N'Nhận cọc cho đơn đã hủy', N'54013', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

BEGIN TRY
    EXEC dbo.usp_TV4_NhanCoc @MaDon = 10, @MaGiaoDichCoc = 'COC-D10-C', @SoTien = 10000,
                             @PhuongThuc = 'TIEN_MAT', @MaNv = 4, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P04', N'Nhân viên đã vô hiệu nhận cọc', N'54001', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P04', N'Nhân viên đã vô hiệu nhận cọc', N'54001', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;
GO

---------------------------------------------------------------------------------------------------
-- P · Chốt hóa đơn phòng
---------------------------------------------------------------------------------------------------
BEGIN TRY
    EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 11, @MaNv = 2, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P05', N'Chốt chặng 11 khi còn phí chờ xác nhận', N'54024', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
    VALUES ('P05', N'Chốt chặng 11 khi còn phí chờ xác nhận', N'54024',
            CONCAT(ERROR_NUMBER(), CASE WHEN EXISTS (SELECT 1 FROM dbo.HOA_DON_PHONG WHERE ma_chang = 11)
                                        THEN N' (còn hóa đơn)' ELSE N'' END));
END CATCH;
GO

-- TV3 hủy phí chờ xác nhận (giả lập), rồi chốt lại: 2 đêm × 400.000 + đưa đón 150.000; phí miễn phí không vào.
UPDATE dbo.PHAT_SINH_CHANG SET trang_thai = 'DA_HUY' WHERE ma_phat_sinh = 4;

DECLARE @Hd int;
EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 11, @MaNv = 2, @MaHoaDonPhong = @Hd OUTPUT, @InKetQua = 0;
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
SELECT 'P06', N'Chốt chặng 11: tiền phòng + phí đã xác nhận, bỏ phí miễn phí và phí đã hủy',
       N'DA_CHOT, 2 dòng, tong=950000, có ma_phat_sinh 2, không có 3 và 4',
       CONCAT(b.trang_thai_hoa_don, N', ',
              (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_hoa_don_phong = @Hd), N' dòng, tong=',
              b.tong_phai_thu,
              CASE WHEN EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_hoa_don_phong = @Hd AND ma_phat_sinh = 2)
                   THEN N', có ma_phat_sinh 2' ELSE N', thiếu ma_phat_sinh 2' END,
              CASE WHEN EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_phat_sinh IN (3, 4))
                   THEN N', có 3 hoặc 4' ELSE N', không có 3 và 4' END)
FROM dbo.v_TV4_BangKeHoaDonPhong AS b
WHERE b.ma_hoa_don_phong = @Hd;
GO

-- Trigger khóa hóa đơn đã chốt: sửa dòng, thêm dòng, mở lại hóa đơn.
DECLARE @Hd int = (SELECT ma_hoa_don_phong FROM dbo.HOA_DON_PHONG WHERE ma_chang = 11);
BEGIN TRY
    UPDATE dbo.CHI_TIET_HOA_DON_PHONG SET don_gia = 1 WHERE ma_hoa_don_phong = @Hd;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T01', N'Sửa dòng của hóa đơn đã chốt', N'54121', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T01', N'Sửa dòng của hóa đơn đã chốt', N'54121', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

BEGIN TRY
    INSERT dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong, dien_giai, so_luong, don_gia) VALUES (@Hd, N'Thêm sau chốt', 1, 1);
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T02', N'Thêm dòng vào hóa đơn đã chốt', N'54121', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T02', N'Thêm dòng vào hóa đơn đã chốt', N'54121', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

BEGIN TRY
    UPDATE dbo.HOA_DON_PHONG SET ma_nv_chot = NULL, luc_chot = NULL WHERE ma_hoa_don_phong = @Hd;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T03', N'Mở lại hóa đơn đã chốt', N'54124', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T03', N'Mở lại hóa đơn đã chốt', N'54124', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
SELECT 'T04', N'Sau ba lần bị chặn, hóa đơn chặng 11 giữ nguyên', N'DA_CHOT, tong=950000',
       CONCAT(trang_thai_hoa_don, N', tong=', tong_phai_thu)
FROM dbo.v_TV4_BangKeHoaDonPhong WHERE ma_hoa_don_phong = @Hd;
GO

---------------------------------------------------------------------------------------------------
-- P · Quyết toán. AC19 lượt 1, AC20 lượt 2, AC06 lượt 3.
---------------------------------------------------------------------------------------------------
-- P07 · Hóa đơn còn nháp không được quyết toán.
DECLARE @HdA int, @List varchar(100);
EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 1, @MaNv = 2, @ChiLapNhap = 1, @MaHoaDonPhong = @HdA OUTPUT, @InKetQua = 0;
SET @List = CONVERT(varchar(11), @HdA);
BEGIN TRY
    EXEC dbo.usp_TV4_QuyetToan @MaLuot = 1, @DanhSachHoaDon = @List, @MaGiaoDichThanhToan = 'QT-L1-NHAP',
                               @MaNv = 2, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P07', N'Quyết toán hóa đơn còn NHAP', N'54034', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P07', N'Quyết toán hóa đơn còn NHAP', N'54034', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;
GO

-- P08 · AC19: A 1.200.000 cấn 300.000, B 900.000 cấn 200.000, thu thêm 1.600.000 → phân bổ 900.000 và 700.000.
DECLARE @HdA int, @HdB int, @Hdt int, @List varchar(100), @rc int;
EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 1, @MaNv = 2, @MaHoaDonPhong = @HdA OUTPUT, @InKetQua = 0;
EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 2, @MaNv = 2, @MaHoaDonPhong = @HdB OUTPUT, @InKetQua = 0;
SET @List = CONCAT(@HdA, ',', @HdB);
EXEC @rc = dbo.usp_TV4_QuyetToan @MaLuot = 1, @DanhSachHoaDon = @List, @MaGiaoDichThanhToan = 'QT-L1-01',
                                 @MaNv = 2, @SoTienThuThem = 1600000, @MaGiaoDichThu = 'THU-L1-01',
                                 @PhuongThuc = 'CHUYEN_KHOAN', @MaHoaDonTong = @Hdt OUTPUT, @InKetQua = 0;

INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
SELECT 'P08', N'AC19 · chứng từ tổng gộp hai phòng',
       N'chi_phi=2100000 coc_can=500000 thu_them=1600000 con=0',
       CONCAT(N'chi_phi=', SUM(tong_phai_thu), N' coc_can=', SUM(coc_can_lan_nay),
              N' thu_them=', SUM(thu_them_lan_nay), N' con=', SUM(con_phai_thu_hien_tai))
FROM dbo.v_TV4_ChungTuHoaDonTong WHERE ma_hoa_don_tong = @Hdt;

INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('P09', N'AC19 · cấn và phân bổ theo từng hóa đơn, công nợ hai đơn',
        N'A: cấn 300000 thu 900000 | B: cấn 200000 thu 700000 | nợ đơn 1=0, đơn 2=0',
        CONCAT(N'A: cấn ', (SELECT coc_can_lan_nay FROM dbo.v_TV4_ChungTuHoaDonTong WHERE ma_hoa_don_tong = @Hdt AND ma_hoa_don_phong = @HdA),
               N' thu ', (SELECT thu_them_lan_nay FROM dbo.v_TV4_ChungTuHoaDonTong WHERE ma_hoa_don_tong = @Hdt AND ma_hoa_don_phong = @HdA),
               N' | B: cấn ', (SELECT coc_can_lan_nay FROM dbo.v_TV4_ChungTuHoaDonTong WHERE ma_hoa_don_tong = @Hdt AND ma_hoa_don_phong = @HdB),
               N' thu ', (SELECT thu_them_lan_nay FROM dbo.v_TV4_ChungTuHoaDonTong WHERE ma_hoa_don_tong = @Hdt AND ma_hoa_don_phong = @HdB),
               N' | nợ đơn 1=', dbo.ufn_TV4_CongNoDon(1), N', đơn 2=', dbo.ufn_TV4_CongNoDon(2)));

-- Gửi lại đúng lần quyết toán: trả kết quả cũ, không tạo thêm chứng từ hay khoản thu.
DECLARE @Hdt2 int;
EXEC @rc = dbo.usp_TV4_QuyetToan @MaLuot = 1, @DanhSachHoaDon = @List, @MaGiaoDichThanhToan = 'QT-L1-01',
                                 @MaNv = 2, @SoTienThuThem = 1600000, @MaGiaoDichThu = 'THU-L1-01',
                                 @PhuongThuc = 'CHUYEN_KHOAN', @MaHoaDonTong = @Hdt2 OUTPUT, @InKetQua = 0;
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('P10', N'Gửi lại mã QT-L1-01 cùng dữ liệu',
        N'RETURN 1, cùng hóa đơn tổng, lượt 1 có 1 hóa đơn tổng và 1 khoản thu',
        CONCAT(N'RETURN ', @rc, CASE WHEN @Hdt2 = @Hdt THEN N', cùng hóa đơn tổng' ELSE N', khác hóa đơn tổng' END,
               N', lượt 1 có ', (SELECT COUNT(*) FROM dbo.HOA_DON_TONG WHERE ma_luot = 1), N' hóa đơn tổng và ',
               (SELECT COUNT(*) FROM dbo.KHOAN_THU WHERE ma_luot = 1), N' khoản thu'));

BEGIN TRY
    EXEC dbo.usp_TV4_QuyetToan @MaLuot = 1, @DanhSachHoaDon = @List, @MaGiaoDichThanhToan = 'QT-L1-01',
                               @MaNv = 2, @SoTienThuThem = 1500000, @MaGiaoDichThu = 'THU-L1-01',
                               @PhuongThuc = 'CHUYEN_KHOAN', @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P11', N'Gửi lại mã QT-L1-01 với số thu khác', N'54031', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P11', N'Gửi lại mã QT-L1-01 với số thu khác', N'54031', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;
GO

-- P12 · AC20: công ty trả trước 2.100.000 (fixture). Quyết toán thu thêm 0 → phân bổ 1.200.000 và 900.000 từ khoản trả trước.
DECLARE @H3 int, @H4 int, @Hdt int, @List varchar(100);
EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 3, @MaNv = 2, @MaHoaDonPhong = @H3 OUTPUT, @InKetQua = 0;
EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 4, @MaNv = 2, @MaHoaDonPhong = @H4 OUTPUT, @InKetQua = 0;
SET @List = CONCAT(@H3, ',', @H4);
EXEC dbo.usp_TV4_QuyetToan @MaLuot = 2, @DanhSachHoaDon = @List, @MaGiaoDichThanhToan = 'QT-L2-01',
                           @MaNv = 2, @MaHoaDonTong = @Hdt OUTPUT, @InKetQua = 0;
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
SELECT 'P12', N'AC20 · trả trước 2.100.000, thu thêm 0, không phát sinh khoản thu mới',
       N'chi_phi=2100000 tra_truoc=2100000 thu_them=0 con=0 khoan_thu_luot2=1',
       CONCAT(N'chi_phi=', SUM(tong_phai_thu), N' tra_truoc=', SUM(tra_truoc_phan_bo_lan_nay),
              N' thu_them=', SUM(thu_them_lan_nay), N' con=', SUM(con_phai_thu_hien_tai),
              N' khoan_thu_luot2=', (SELECT COUNT(*) FROM dbo.KHOAN_THU WHERE ma_luot = 2))
FROM dbo.v_TV4_ChungTuHoaDonTong WHERE ma_hoa_don_tong = @Hdt;
GO

-- P13 · AC06: hai hóa đơn 1.200.000 và 900.000. Thu 1.500.000 rồi 600.000; mỗi lần một chứng từ tổng.
DECLARE @H5 int, @H6 int, @T1 int, @T2 int, @T1b int, @List varchar(100), @List2 varchar(20), @rc int;
EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 5, @MaNv = 2, @MaHoaDonPhong = @H5 OUTPUT, @InKetQua = 0;
EXEC dbo.usp_TV4_ChotHoaDonPhong @MaChang = 6, @MaNv = 2, @MaHoaDonPhong = @H6 OUTPUT, @InKetQua = 0;
SET @List = CONCAT(@H5, ',', @H6);
SET @List2 = CONVERT(varchar(11), @H6);
EXEC dbo.usp_TV4_QuyetToan @MaLuot = 3, @DanhSachHoaDon = @List, @MaGiaoDichThanhToan = 'QT-L3-01', @MaNv = 2,
                           @SoTienThuThem = 1500000, @MaGiaoDichThu = 'THU-L3-01', @PhuongThuc = 'TIEN_MAT',
                           @MaHoaDonTong = @T1 OUTPUT, @InKetQua = 0;
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('P13', N'AC06 · lần thu 1: 1.500.000', N'A còn 0, B còn 600000',
        CONCAT(N'A còn ', (SELECT con_phai_thu FROM dbo.ufn_TV4_TongHopHoaDon(@H5)),
               N', B còn ', (SELECT con_phai_thu FROM dbo.ufn_TV4_TongHopHoaDon(@H6))));

EXEC dbo.usp_TV4_QuyetToan @MaLuot = 3, @DanhSachHoaDon = @List2, @MaGiaoDichThanhToan = 'QT-L3-02', @MaNv = 2,
                           @SoTienThuThem = 600000, @MaGiaoDichThu = 'THU-L3-02', @PhuongThuc = 'TIEN_MAT',
                           @MaHoaDonTong = @T2 OUTPUT, @InKetQua = 0;
EXEC @rc = dbo.usp_TV4_QuyetToan @MaLuot = 3, @DanhSachHoaDon = @List, @MaGiaoDichThanhToan = 'QT-L3-01', @MaNv = 2,
                                 @SoTienThuThem = 1500000, @MaGiaoDichThu = 'THU-L3-01', @PhuongThuc = 'TIEN_MAT',
                                 @MaHoaDonTong = @T1b OUTPUT, @InKetQua = 0;
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('P14', N'AC06 · lần thu 2: 600.000, rồi gửi lại mã lần 1',
        N'nợ 0, tổng thu 2100000, 2 chứng từ, 2 khoản thu, B trên 2 chứng từ, gửi lại RETURN 1',
        CONCAT(N'nợ ', dbo.ufn_TV4_CongNoDon(5) + dbo.ufn_TV4_CongNoDon(6),
               N', tổng thu ', (SELECT SUM(so_tien_thu) FROM dbo.KHOAN_THU WHERE ma_luot = 3),
               N', ', (SELECT COUNT(*) FROM dbo.HOA_DON_TONG WHERE ma_luot = 3), N' chứng từ, ',
               (SELECT COUNT(*) FROM dbo.KHOAN_THU WHERE ma_luot = 3), N' khoản thu, B trên ',
               (SELECT COUNT(*) FROM dbo.CHI_TIET_HOA_DON_TONG WHERE ma_hoa_don_phong = @H6), N' chứng từ, gửi lại RETURN ',
               @rc));
GO

-- P15 · Thu thêm vượt số còn nợ sau cấn cọc: lượt 5 có hóa đơn 10 (1.200.000), cọc đơn 10 là 360.000 + 40.000.
-- Còn 800.000 sau cấn nhưng thu 900.000 → bị từ chối và hoàn tác cả phần cấn cọc.
BEGIN TRY
    EXEC dbo.usp_TV4_QuyetToan @MaLuot = 5, @DanhSachHoaDon = '10', @MaGiaoDichThanhToan = 'QT-L5-VUOT', @MaNv = 2,
                               @SoTienThuThem = 900000, @MaGiaoDichThu = 'THU-L5-VUOT', @PhuongThuc = 'TIEN_MAT', @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P15', N'Thu thêm vượt nợ sau cấn cọc', N'54037', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P15', N'Thu thêm vượt nợ sau cấn cọc', N'54037', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('P16', N'Sau P15 không còn dữ liệu dở dang',
        N'hdt=0 thu=0 coc6=360000 nợ10=1200000',
        CONCAT(N'hdt=', (SELECT COUNT(*) FROM dbo.HOA_DON_TONG WHERE ma_luot = 5),
               N' thu=', (SELECT COUNT(*) FROM dbo.KHOAN_THU WHERE ma_luot = 5),
               N' coc6=', dbo.ufn_TV4_CocConLai(6), N' nợ10=', dbo.ufn_TV4_CongNoDon(10)));

BEGIN TRY
    EXEC dbo.usp_TV4_QuyetToan @MaLuot = 1, @DanhSachHoaDon = '10', @MaGiaoDichThanhToan = 'QT-L1-SAI', @MaNv = 2, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P17', N'Quyết toán hóa đơn của lượt khác', N'54035', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P17', N'Quyết toán hóa đơn của lượt khác', N'54035', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

BEGIN TRY
    EXEC dbo.usp_TV4_QuyetToan @MaLuot = 5, @DanhSachHoaDon = '10,abc', @MaGiaoDichThanhToan = 'QT-L5-X', @MaNv = 2, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P18', N'Danh sách hóa đơn sai định dạng', N'54030', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P18', N'Danh sách hóa đơn sai định dạng', N'54030', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;
GO

-- P19 · Thủ tục được gọi trong giao dịch của bên gọi: trả 54000, giao dịch bên gọi vẫn commit được.
DECLARE @rc int, @State int;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
EXEC @rc = dbo.usp_TV4_QuyetToan @MaLuot = 5, @DanhSachHoaDon = '10', @MaGiaoDichThanhToan = 'QT-L5-TX', @MaNv = 2, @InKetQua = 0;
SET @State = XACT_STATE();
ROLLBACK TRANSACTION;
SET XACT_ABORT OFF;
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('P19', N'Gọi trong giao dịch của bên gọi, XACT_ABORT ON', N'RETURN 54000, XACT_STATE 1',
        CONCAT(N'RETURN ', @rc, N', XACT_STATE ', @State));
GO

---------------------------------------------------------------------------------------------------
-- P · Hoàn hoặc giữ cọc khi đơn đóng (AC10, BR38)
---------------------------------------------------------------------------------------------------
BEGIN TRY
    EXEC dbo.usp_TV4_XuLyCocKhiDongDon @MaCoc = 6, @LoaiXuLy = 'HOAN', @SoTien = 1000, @LyDo = N'Thử hoàn khi đang ở',
                                       @MaGiaoDichXuLy = 'XL-C6-HOAN', @MaNv = 2, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P20', N'Hoàn cọc khi đơn còn đang ở', N'54043', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P20', N'Hoàn cọc khi đơn còn đang ở', N'54043', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

DECLARE @Xl int;
EXEC dbo.usp_TV4_XuLyCocKhiDongDon @MaCoc = 5, @LoaiXuLy = 'GIU_LAI', @SoTien = 450000,
                                   @LyDo = N'Khách hủy trước 24–48 giờ, giữ 50% (BR24)',
                                   @MaGiaoDichXuLy = 'XL-C5-GIU', @MaNv = 2, @MaXuLyCoc = @Xl OUTPUT, @InKetQua = 0;
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
SELECT 'P21', N'AC10 · giữ 450.000 còn lại của đơn đã hủy, gắn bản xác nhận của đơn',
       N'hoàn=450000 giữ=450000 còn=0 xác nhận=9',
       CONCAT(N'hoàn=', v.da_hoan, N' giữ=', v.da_giu_lai, N' còn=', v.con_chua_xu_ly,
              N' xác nhận=', (SELECT ma_xac_nhan FROM dbo.XU_LY_COC WHERE ma_xu_ly_coc = @Xl))
FROM dbo.v_TV4_DoiSoatCoc AS v WHERE v.ma_coc = 5;

BEGIN TRY
    EXEC dbo.usp_TV4_XuLyCocKhiDongDon @MaCoc = 5, @LoaiXuLy = 'HOAN', @SoTien = 1, @LyDo = N'Hoàn thêm 1 đồng',
                                       @MaGiaoDichXuLy = 'XL-C5-HOAN-2', @MaNv = 2, @InKetQua = 0;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P22', N'Hoàn vượt số cọc còn lại', N'54041', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('P22', N'Hoàn vượt số cọc còn lại', N'54041', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;
GO

---------------------------------------------------------------------------------------------------
-- T · Trigger nghiệp vụ khi ghi thẳng vào bảng, bỏ qua thủ tục
---------------------------------------------------------------------------------------------------
BEGIN TRY
    INSERT dbo.XU_LY_COC (ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly)
    VALUES (4, 'XL-THANG-1', 'HOAN', 1, N'Ghi thẳng vượt cọc', '2026-12-09T10:00:00', 2);
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T05', N'Ghi thẳng: xử lý vượt số cọc đã nhận', N'54102', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T05', N'Ghi thẳng: xử lý vượt số cọc đã nhận', N'54102', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

-- Cấn cọc của đơn 10 vào hóa đơn của đơn 1 (chi tiết hóa đơn tổng có thật nên FK hợp lệ).
DECLARE @Hdt int = (SELECT ma_hoa_don_tong FROM dbo.HOA_DON_TONG WHERE ma_giao_dich_thanh_toan = 'QT-L1-01');
DECLARE @HdA int = (SELECT ma_hoa_don_phong FROM dbo.HOA_DON_PHONG WHERE ma_chang = 1);
BEGIN TRY
    INSERT dbo.XU_LY_COC (ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly, ma_hoa_don_tong, ma_hoa_don_phong)
    VALUES (6, 'XL-THANG-2', 'CAN_TRU', 1, N'Ghi thẳng cấn chéo đơn', '2026-12-09T10:00:00', 2, @Hdt, @HdA);
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T06', N'Ghi thẳng: cấn cọc đơn 10 vào hóa đơn đơn 1', N'54103', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T06', N'Ghi thẳng: cấn cọc đơn 10 vào hóa đơn đơn 1', N'54103', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

DECLARE @Kt int = (SELECT ma_khoan_thu FROM dbo.KHOAN_THU WHERE ma_giao_dich_thu = 'THU-L1-01');
BEGIN TRY
    UPDATE dbo.PHAN_BO_THU SET so_tien_phan_bo = so_tien_phan_bo + 1 WHERE ma_khoan_thu = @Kt AND ma_hoa_don_phong = @HdA;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T07', N'Ghi thẳng: sửa số phân bổ', N'54111', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T07', N'Ghi thẳng: sửa số phân bổ', N'54111', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

DECLARE @Kt2 int = (SELECT ma_khoan_thu FROM dbo.KHOAN_THU WHERE ma_giao_dich_thu = 'THU-L3-02');
BEGIN TRY
    -- Khoản thu của lượt 3 phân bổ vào hóa đơn tổng của lượt 1.
    INSERT dbo.PHAN_BO_THU (ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong, so_tien_phan_bo) VALUES (@Kt2, @Hdt, @HdA, 1);
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T08', N'Ghi thẳng: phân bổ khoản thu đã dùng hết, sang lượt khác', N'54112', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T08', N'Ghi thẳng: phân bổ khoản thu đã dùng hết, sang lượt khác', N'54112', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

BEGIN TRY
    INSERT dbo.CHI_TIET_HOA_DON_TONG (ma_hoa_don_tong, ma_hoa_don_phong) VALUES (@Hdt, 10);
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T09', N'Ghi thẳng: đưa hóa đơn lượt 5 vào chứng từ lượt 1', N'54132', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T09', N'Ghi thẳng: đưa hóa đơn lượt 5 vào chứng từ lượt 1', N'54132', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;

BEGIN TRY
    UPDATE dbo.KHOAN_THU SET so_tien_thu = so_tien_thu + 1 WHERE ma_khoan_thu = 1;
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T10', N'Ghi thẳng: sửa số tiền khoản thu đã nhận', N'54142', N'không lỗi');
END TRY
BEGIN CATCH
    INSERT #KQ (ca, mo_ta, mong_doi, thuc_te) VALUES ('T10', N'Ghi thẳng: sửa số tiền khoản thu đã nhận', N'54142', CONVERT(nvarchar(10), ERROR_NUMBER()));
END CATCH;
GO

---------------------------------------------------------------------------------------------------
-- A · Trigger kiểm toán: đếm dòng do bộ kiểm thử sinh ra
---------------------------------------------------------------------------------------------------
INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('A01', N'Nhật ký chốt hóa đơn (chặng 1–6 và 11), nhận tiền, nhận cọc, giữ cọc',
        N'chot=7 thu=3 coc=1 giu=1 thieu_nv=0',
        CONCAT(N'chot=', (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN AS n
                          JOIN dbo.HOA_DON_PHONG AS h ON CONVERT(nvarchar(11), h.ma_hoa_don_phong) = n.khoa_ban_ghi
                          WHERE n.hanh_dong = 'CHOT_HOA_DON' AND h.ma_chang IN (1, 2, 3, 4, 5, 6, 11)),
               N' thu=', (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN
                          WHERE hanh_dong = 'NHAN_TIEN_THU' AND ma_lien_ket_giao_dich IN ('THU-L1-01', 'THU-L3-01', 'THU-L3-02')),
               N' coc=', (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN
                          WHERE hanh_dong = 'NHAN_COC' AND ma_lien_ket_giao_dich = 'COC-D10-B'),
               N' giu=', (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN
                          WHERE hanh_dong = 'XU_LY_COC_GIU_LAI' AND ma_lien_ket_giao_dich = 'XL-C5-GIU'),
               N' thieu_nv=', (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN
                               WHERE hanh_dong IN ('CHOT_HOA_DON', 'NHAN_TIEN_THU', 'NHAN_COC') AND ma_nhan_vien IS NULL)));
GO

---------------------------------------------------------------------------------------------------
-- V · View phân quyền: thu ngân đọc được công nợ khách nhưng không đọc được KHACH_HANG
---------------------------------------------------------------------------------------------------
IF DATABASE_PRINCIPAL_ID(N'u_tv4_kiem_thu') IS NULL
    CREATE USER [u_tv4_kiem_thu] WITHOUT LOGIN;
ALTER ROLE [rl_TV4_ThuNgan] ADD MEMBER [u_tv4_kiem_thu];
GO

DECLARE @SoDong int, @Phone varchar(20), @Tong decimal(19,0), @LoiBang int = 0, @CotNhayCam int;
EXECUTE AS USER = N'u_tv4_kiem_thu';
SELECT @SoDong = COUNT(*), @Phone = MAX(so_dien_thoai_an), @Tong = MAX(tong_con_phai_thu)
FROM dbo.v_TV4_ThuNgan_CongNoKhach;
BEGIN TRY
    SELECT @CotNhayCam = COUNT(so_giay_to) FROM dbo.KHACH_HANG;
END TRY
BEGIN CATCH
    SET @LoiBang = ERROR_NUMBER();
END CATCH;
REVERT;

SELECT @CotNhayCam = COUNT(*)
FROM sys.columns
WHERE object_id = OBJECT_ID(N'dbo.v_TV4_ThuNgan_CongNoKhach')
  AND name IN (N'so_giay_to', N'email', N'sql_login', N'so_dien_thoai');

INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
VALUES ('V01', N'Vai trò thu ngân đọc view công nợ, bị chặn đọc KHACH_HANG',
        N'1 lượt, sđt *******401, nợ 2150000, lỗi bảng 229, cột nhạy cảm 0',
        CONCAT(@SoDong, N' lượt, sđt ', @Phone, N', nợ ', @Tong, N', lỗi bảng ', @LoiBang,
               N', cột nhạy cảm ', @CotNhayCam));
GO

ALTER ROLE [rl_TV4_ThuNgan] DROP MEMBER [u_tv4_kiem_thu];
DROP USER [u_tv4_kiem_thu];
GO

INSERT #KQ (ca, mo_ta, mong_doi, thuc_te)
SELECT 'V02', N'Đối soát cọc AC14 (cọc 4): cấn 600.000, giữ 200.000',
       N'nhận=800000 cấn=600000 hoàn=0 giữ=200000 còn=0',
       CONCAT(N'nhận=', so_tien_nhan, N' cấn=', da_can_tru, N' hoàn=', da_hoan, N' giữ=', da_giu_lai, N' còn=', con_chua_xu_ly)
FROM dbo.v_TV4_DoiSoatCoc WHERE ma_coc = 4;
GO

---------------------------------------------------------------------------------------------------
-- Kết quả
---------------------------------------------------------------------------------------------------
SELECT ca, ket_qua, mo_ta, mong_doi, thuc_te FROM #KQ ORDER BY stt;

DECLARE @Pass int = (SELECT COUNT(*) FROM #KQ WHERE ket_qua = 'PASS'),
        @Tong int = (SELECT COUNT(*) FROM #KQ);
SELECT CONCAT(@Pass, N'/', @Tong, N' ca PASS') AS tong_ket;
IF @Pass <> @Tong
    RAISERROR(N'Có ca kiểm thử TV4 FAIL. Xem cột thuc_te.', 16, 1);
GO
