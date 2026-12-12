-- TV5 · Kiểm thử function và procedure (F01–F03, P01–P19)
-- Chạy trên CSDL thử HotelBooking_TV5_* ngay sau fixture (thứ tự ở database/README_tv5.md).
-- Kiểm thử SỬA dữ liệu (gọi procedure thật), nên muốn chạy lại thì dựng lại CSDL thử từ đầu.
--
-- Cách đọc: mỗi ca ghi vào bảng @KQ: mã ca, đầu vào, mong đợi, thực tế, PASS/FAIL.
-- Ca "mong đợi lỗi": gọi procedure trong TRY; nếu KHÔNG lỗi là FAIL; nếu lỗi đúng mã là PASS.
SET NOCOUNT ON;
SET XACT_ABORT OFF;   -- để lỗi của từng ca bị bắt trong CATCH, file vẫn chạy tiếp các ca sau
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV5_')) <> N'HotelBooking_TV5_'
    THROW 55910, N'Chỉ chạy kiểm thử trên CSDL thử HotelBooking_TV5_.', 1;
DECLARE @KQ TABLE (stt int IDENTITY, ma_ca varchar(6), dau_vao nvarchar(200), mong_doi nvarchar(200),
                   thuc_te nvarchar(400), ket_qua varchar(4));
DECLARE @HomNay date = CONVERT(date, SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
DECLARE @NgayMoi date = DATEADD(day, 10, @HomNay);
DECLARE @A int, @B int, @C int, @T nvarchar(400);
-- Bảng "hứng" kết quả SELECT cuối của procedure để màn hình chỉ còn bảng kết quả kiểm thử.
DECLARE @Hung3 TABLE (a int, b int, c int);
DECLARE @Hung2 TABLE (a int, b varchar(20));
DECLARE @Hung1 TABLE (a int);
/* ===================================================================== FUNCTION */
-- F01 Cấp quyền theo thời gian
SELECT @A = dbo.ufn_TV5_CapQuyen(1, '2026-12-05'), @B = dbo.ufn_TV5_CapQuyen(5, '2026-12-05'),
       @C = dbo.ufn_TV5_CapQuyen(5, '2026-05-01');
SET @T = CONCAT('An=', @A, ', Lan(12/2026)=', @B, ', Lan(05/2026)=', @C,
                N', Hà(nghỉ)=', dbo.ufn_TV5_CapQuyen(6, '2026-12-05'), ', Khoa=', dbo.ufn_TV5_CapQuyen(7, '2026-12-05'));
INSERT @KQ VALUES ('F01', N'Quản lý, trưởng BP trước/sau 01/06, NV nghỉ, NV chưa phân công',
                   N'2, 1, 0, 0, 0', @T,
                   CASE WHEN @A = 2 AND @B = 1 AND @C = 0 AND dbo.ufn_TV5_CapQuyen(6, '2026-12-05') = 0
                             AND dbo.ufn_TV5_CapQuyen(7, '2026-12-05') = 0 THEN 'PASS' ELSE 'FAIL' END);

-- F02 Công suất: 11 phòng-đêm có khách / (7 phòng × 7 đêm − 3 đêm bảo trì) = 11/46
SET @T = CONCAT(dbo.ufn_TV5_CongSuatPhong('2026-12-01', '2026-12-08'), N'; kỳ sai → ',
                ISNULL(CONVERT(varchar(10), dbo.ufn_TV5_CongSuatPhong('2026-12-08', '2026-12-01')), 'NULL'));
INSERT @KQ VALUES ('F02', N'Kỳ [01/12, 08/12); kỳ đảo ngược',
                   N'23.91; NULL', @T,
                   CASE WHEN dbo.ufn_TV5_CongSuatPhong('2026-12-01', '2026-12-08') = 23.91
                             AND dbo.ufn_TV5_CongSuatPhong('2026-12-08', '2026-12-01') IS NULL THEN 'PASS' ELSE 'FAIL' END);

-- F03 Tiền thực thu: vào 3.600.000 + 1.155.000 + 500.000; hoàn 330.000; KHÔNG tính giữ cọc 540.000
SELECT @T = CONCAT(tien_vao, ' / ', tien_hoan, ' / ', tien_rong) FROM dbo.ufn_TV5_TienThucThu('2026-12-01', '2026-12-08');
INSERT @KQ VALUES ('F03', N'Kỳ [01/12, 08/12)', N'5255000 / 330000 / 4925000', @T,
                   CASE WHEN @T = '5255000 / 330000 / 4925000' THEN 'PASS' ELSE 'FAIL' END);

/* ===================================================================== PROCEDURE: BẢNG GIÁ */
-- P01 Lễ tân (NV 2) sửa giá → 55003
BEGIN TRY
    EXEC dbo.usp_TV5_ThemBangGia @MaHang = 1, @LoaiDem = 'THUONG', @TuNgay = @NgayMoi, @DonGia = 600000, @MaNhanVien = 2;
    INSERT @KQ VALUES ('P01', N'NV 2 (lễ tân) thêm giá', N'Lỗi 55003', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P01', N'NV 2 (lễ tân) thêm giá', N'Lỗi 55003', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55003 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- P02 Giá lùi ngày → 55005
BEGIN TRY
    EXEC dbo.usp_TV5_ThemBangGia 1, 'THUONG', '2026-01-01', 600000, 1;
    INSERT @KQ VALUES ('P02', N'Quản lý thêm giá từ 01/01/2026 (quá khứ)', N'Lỗi 55005', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P02', N'Quản lý thêm giá từ 01/01/2026 (quá khứ)', N'Lỗi 55005', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55005 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- P03 Thêm giá hợp lệ: dòng 550.000 đóng tại @NgayMoi, dòng 600.000 mở; nhật ký có SUA_GIA và THEM_GIA
BEGIN TRY
    DECLARE @Ra TABLE (ma_gia_moi int);
    INSERT @Ra EXEC dbo.usp_TV5_ThemBangGia 1, 'THUONG', @NgayMoi, 600000, 1;
    SELECT @A = ma_gia_moi FROM @Ra;
    SET @T = CONCAT(N'Giá 2 đóng tại ', (SELECT den_ngay FROM dbo.BANG_GIA_PHONG WHERE ma_gia = 2),
                    N'; giá mới #', @A, N' = ', (SELECT don_gia FROM dbo.BANG_GIA_PHONG WHERE ma_gia = @A),
                    N'; nhật ký SUA_GIA ', (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE hanh_dong = 'SUA_GIA' AND khoa_ban_ghi = '2'));
    INSERT @KQ VALUES ('P03', N'Quản lý: hạng 1 THUONG 600.000 từ hôm nay+10', N'Đóng giá cũ tại ngày mới, mở giá mới, có audit', @T,
                       CASE WHEN (SELECT den_ngay FROM dbo.BANG_GIA_PHONG WHERE ma_gia = 2) = @NgayMoi
                                 AND EXISTS (SELECT 1 FROM dbo.BANG_GIA_PHONG WHERE ma_gia = @A AND den_ngay IS NULL AND don_gia = 600000)
                                 AND EXISTS (SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN WHERE hanh_dong = 'SUA_GIA' AND khoa_ban_ghi = '2')
                            THEN 'PASS' ELSE 'FAIL' END);
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P03', N'Quản lý thêm giá hợp lệ', N'Thành công', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()), 'FAIL');
END CATCH;

-- P04 Thêm lại đúng ngày đó → 55006
BEGIN TRY
    EXEC dbo.usp_TV5_ThemBangGia 1, 'THUONG', @NgayMoi, 650000, 1;
    INSERT @KQ VALUES ('P04', N'Thêm giá trùng ngày bắt đầu', N'Lỗi 55006', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P04', N'Thêm giá trùng ngày bắt đầu', N'Lỗi 55006', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55006 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

/* ===================================================================== PROCEDURE: ĐỔI HẠNG PHÒNG (BR41) */
-- P05..P08: 4 lý do từ chối. Kiểm tra thêm: phòng giữ nguyên hạng, không sinh nhật ký (giao dịch đã rollback).
DECLARE @Ca TABLE (ma varchar(6), phong int, loi int, mo_ta nvarchar(120));
INSERT @Ca VALUES ('P05', 4, 55013, N'Phòng 201 đang có khách'),
                  ('P06', 3, 55014, N'Phòng 103 có lượt giữ 30 phút'),
                  ('P07', 6, 55015, N'Phòng 301 đã xếp cho đơn 4 chưa nhận'),
                  ('P08', 5, 55016, N'Phòng 202 đang bảo trì');
DECLARE @Ma varchar(6), @Phong int, @Loi int, @MoTa nvarchar(120), @HangTruoc int, @NkTruoc int;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT ma, phong, loi, mo_ta FROM @Ca;
OPEN c; FETCH NEXT FROM c INTO @Ma, @Phong, @Loi, @MoTa;
WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT @HangTruoc = ma_hang FROM dbo.PHONG WHERE ma_phong = @Phong;
    SELECT @NkTruoc = COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN;
    BEGIN TRY
        EXEC dbo.usp_TV5_DoiHangPhong @MaPhong = @Phong, @MaHangMoi = 4, @MaNhanVien = 1;
        INSERT @KQ VALUES (@Ma, @MoTa, CONCAT(N'Lỗi ', @Loi), N'Không lỗi', 'FAIL');
    END TRY
    BEGIN CATCH
        INSERT @KQ VALUES (@Ma, @MoTa, CONCAT(N'Lỗi ', @Loi, N', hạng và nhật ký giữ nguyên'),
                           CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                           CASE WHEN ERROR_NUMBER() = @Loi
                                     AND (SELECT ma_hang FROM dbo.PHONG WHERE ma_phong = @Phong) = @HangTruoc
                                     AND (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN) = @NkTruoc
                                THEN 'PASS' ELSE 'FAIL' END);
    END CATCH;
    FETCH NEXT FROM c INTO @Ma, @Phong, @Loi, @MoTa;
END;
CLOSE c; DEALLOCATE c;

-- P09 Trưởng bộ phận đổi hạng → 55003
BEGIN TRY
    EXEC dbo.usp_TV5_DoiHangPhong 8, 2, 5;
    INSERT @KQ VALUES ('P09', N'NV 5 (trưởng BP) đổi hạng phòng 105', N'Lỗi 55003', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P09', N'NV 5 (trưởng BP) đổi hạng phòng 105', N'Lỗi 55003', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55003 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- P10 Quản lý đổi phòng 105 (trống) sang Deluxe → thành công, nhật ký DOI_HANG_PHONG ghi đúng NV 1
BEGIN TRY
    INSERT @Hung3 EXEC dbo.usp_TV5_DoiHangPhong 8, 2, 1;
    SELECT TOP (1) @T = CONCAT(N'Hạng mới ', (SELECT ma_hang FROM dbo.PHONG WHERE ma_phong = 8),
                               N'; nhật ký NV ', ma_nhan_vien, N': ', truoc_thay_doi, N' → ', sau_thay_doi)
    FROM dbo.NHAT_KY_KIEM_TOAN WHERE hanh_dong = 'DOI_HANG_PHONG' AND khoa_ban_ghi = '8' ORDER BY ma_nhat_ky DESC;
    INSERT @KQ VALUES ('P10', N'Quản lý đổi phòng 105 sang hạng 2', N'Hạng = 2, nhật ký có NV 1', @T,
                       CASE WHEN (SELECT ma_hang FROM dbo.PHONG WHERE ma_phong = 8) = 2
                                 AND EXISTS (SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN
                                             WHERE hanh_dong = 'DOI_HANG_PHONG' AND khoa_ban_ghi = '8' AND ma_nhan_vien = 1)
                            THEN 'PASS' ELSE 'FAIL' END);
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P10', N'Quản lý đổi phòng 105 sang hạng 2', N'Thành công', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()), 'FAIL');
END CATCH;

/* ===================================================================== PROCEDURE: DUYỆT BỒI THƯỜNG */
-- P11 Voucher thiếu mã → 55023
BEGIN TRY
    EXEC dbo.usp_TV5_DuyetBoiThuong 2, 1, 'DA_DUYET', NULL;
    INSERT @KQ VALUES ('P11', N'Duyệt voucher #2 không có mã', N'Lỗi 55023', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P11', N'Duyệt voucher #2 không có mã', N'Lỗi 55023', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55023 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- P12 Mã voucher trùng → 55025
BEGIN TRY
    EXEC dbo.usp_TV5_DuyetBoiThuong 2, 1, 'DA_DUYET', 'VC-2611-01';
    INSERT @KQ VALUES ('P12', N'Duyệt voucher #2 với mã đã dùng', N'Lỗi 55025', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P12', N'Duyệt voucher #2 với mã đã dùng', N'Lỗi 55025', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55025 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- P13 Trưởng bộ phận duyệt → 55003
BEGIN TRY
    EXEC dbo.usp_TV5_DuyetBoiThuong 1, 5, 'DA_DUYET', NULL;
    INSERT @KQ VALUES ('P13', N'NV 5 (trưởng BP) duyệt #1', N'Lỗi 55003', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P13', N'NV 5 (trưởng BP) duyệt #1', N'Lỗi 55003', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55003 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- P14 Duyệt voucher hợp lệ → DA_DUYET, có mã, nhật ký DUYET_BOI_THUONG
BEGIN TRY
    INSERT @Hung2 EXEC dbo.usp_TV5_DuyetBoiThuong 2, 1, 'DA_DUYET', 'VC-2612-01';
    SELECT @T = CONCAT(trang_thai, ' / ', ma_voucher, ' / NV ', ma_nv_duyet,
                       N' / nhật ký ', (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE hanh_dong = 'DUYET_BOI_THUONG' AND khoa_ban_ghi = '2'))
    FROM dbo.BOI_THUONG_SU_CO WHERE ma_boi_thuong = 2;
    INSERT @KQ VALUES ('P14', N'Quản lý duyệt voucher #2 mã VC-2612-01', N'DA_DUYET / VC-2612-01 / NV 1 / nhật ký 1', @T,
                       CASE WHEN @T = N'DA_DUYET / VC-2612-01 / NV 1 / nhật ký 1' THEN 'PASS' ELSE 'FAIL' END);
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P14', N'Quản lý duyệt voucher #2', N'Thành công', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()), 'FAIL');
END CATCH;

-- P15 Duyệt lại hồ sơ đã duyệt → 55022
BEGIN TRY
    EXEC dbo.usp_TV5_DuyetBoiThuong 2, 1, 'TU_CHOI', NULL;
    INSERT @KQ VALUES ('P15', N'Từ chối #2 sau khi đã duyệt', N'Lỗi 55022', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P15', N'Từ chối #2 sau khi đã duyệt', N'Lỗi 55022', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55022 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- P16 Từ chối bồi thường tiền #1 → TU_CHOI, nhật ký TU_CHOI_BOI_THUONG
BEGIN TRY
    INSERT @Hung2 EXEC dbo.usp_TV5_DuyetBoiThuong 1, 1, 'TU_CHOI', NULL;
    SELECT @T = CONCAT(trang_thai, N' / nhật ký ', (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN WHERE hanh_dong = 'TU_CHOI_BOI_THUONG' AND khoa_ban_ghi = '1'))
    FROM dbo.BOI_THUONG_SU_CO WHERE ma_boi_thuong = 1;
    INSERT @KQ VALUES ('P16', N'Quản lý từ chối #1', N'TU_CHOI / nhật ký 1', @T,
                       CASE WHEN @T = N'TU_CHOI / nhật ký 1' THEN 'PASS' ELSE 'FAIL' END);
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P16', N'Quản lý từ chối #1', N'Thành công', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()), 'FAIL');
END CATCH;

/* ===================================================================== PROCEDURE: PHÂN CÔNG */
-- P17 Phân công NV 7 làm lễ tân → thành công, Q11 hết người chưa có vai trò
BEGIN TRY
    DECLARE @Luc datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    INSERT @Hung1 EXEC dbo.usp_TV5_PhanCongVaiTro 7, 2, 2, @Luc, 1;
    INSERT @KQ VALUES ('P17', N'Phân công NV 7 làm lễ tân bộ phận 2', N'Có 1 phân công hiệu lực',
                       CONCAT(N'Số phân công NV 7: ', (SELECT COUNT(*) FROM dbo.PHAN_CONG_VAI_TRO WHERE ma_nhan_vien = 7)),
                       CASE WHEN (SELECT COUNT(*) FROM dbo.PHAN_CONG_VAI_TRO WHERE ma_nhan_vien = 7 AND den_luc IS NULL) = 1 THEN 'PASS' ELSE 'FAIL' END);
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P17', N'Phân công NV 7', N'Thành công', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()), 'FAIL');
END CATCH;

-- P18 Phân công trùng → 55033
BEGIN TRY
    EXEC dbo.usp_TV5_PhanCongVaiTro 7, 2, 2, @Luc, 1;
    INSERT @KQ VALUES ('P18', N'Phân công lại đúng vai trò đó', N'Lỗi 55033', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P18', N'Phân công lại đúng vai trò đó', N'Lỗi 55033', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55033 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

-- P19 Phân công người đã nghỉ → 55031
BEGIN TRY
    EXEC dbo.usp_TV5_PhanCongVaiTro 6, 2, 2, @Luc, 1;
    INSERT @KQ VALUES ('P19', N'Phân công NV 6 (đã nghỉ)', N'Lỗi 55031', N'Không lỗi', 'FAIL');
END TRY
BEGIN CATCH
    INSERT @KQ VALUES ('P19', N'Phân công NV 6 (đã nghỉ)', N'Lỗi 55031', CONCAT(ERROR_NUMBER(), ' ', ERROR_MESSAGE()),
                       CASE WHEN ERROR_NUMBER() = 55031 THEN 'PASS' ELSE 'FAIL' END);
END CATCH;

/* ===================================================================== KẾT QUẢ */
SELECT ma_ca, dau_vao, mong_doi, thuc_te, ket_qua FROM @KQ ORDER BY stt;
SELECT COUNT(*) AS tong_ca, SUM(CASE WHEN ket_qua = 'PASS' THEN 1 ELSE 0 END) AS so_pass FROM @KQ;
