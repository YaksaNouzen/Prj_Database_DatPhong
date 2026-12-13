-- SSMS: chọn DB đã chạy 001, F5 toàn file. Fixture mặc định hai cờ 0; test ghi dùng DB fixture riêng và @Test=1; đo dùng DB benchmark riêng và @Benchmark=1. Khi chạy dở, dựng lại 001/002 trên DB mới. Năm chỉ mục đo được tạo giữa hai lượt đo.
-- Mục lục theo TV và loại. Ctrl+F dấu [mã] để tới mục.
-- Dùng chung | Chỉ mục tạm | TMP-IX_Khach_stt | IX_Khach_stt — Tra khóa stt của bảng tạm #Khach khi sinh dữ liệu đo.
-- Dùng chung | Chỉ mục tạm | TMP-IX_Luot_n | IX_Luot_n — Tra khóa n của bảng tạm #Luot khi sinh dữ liệu đo.
-- Dùng chung | Chỉ mục tạm | TMP-IX_Mau_luot | IX_Mau_luot — Tra khóa ma_luot của bảng tạm #Mau khi sinh dữ liệu đo.
-- Dùng chung | Chỉ mục tạm | TMP-IX_Phong_stt | IX_Phong_stt — Tra khóa stt của bảng tạm #Phong khi sinh dữ liệu đo.
-- Dùng chung | Đo | P1 | Phép đo P1 — Lọc lượt giữ hết hạn trong mười phút kế tiếp.
-- Dùng chung | Đo | P2 | Phép đo P2 — Lọc đơn chờ xác nhận theo ngày đến.
-- Dùng chung | Đo | P3 | Phép đo P3 — Tra lịch sử hết hạn giữ của phòng trong hai tuần.
-- Dùng chung | Dữ liệu | SEED-1047 | Seed 1047 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1249 | Seed 1249 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1415 | Seed 1415 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1568 | Seed 1568 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1715 | Seed 1715 — Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK.
-- Dùng chung | Dữ liệu | SEED-1745 | Seed 1745 — Sinh dữ liệu lớn trên DB benchmark.
-- Dùng chung | Kiểm thử | KT-3437 | Ca 3437 — Dùng cùng dữ liệu và tham số cho ba phép đo.
-- Dùng chung | Kiểm thử | KT-3443 | Ca 3443 — Thu actual plan và IO/TIME trước khi tạo năm chỉ mục.
-- Dùng chung | Kiểm thử | KT-3457 | Ca 3457 — Thu actual plan và IO/TIME sau khi tạo năm chỉ mục.
-- TV1 | FUNCTION | FUNCTION-fn_TV1_TinhTienHoanThem | fn_TV1_TinhTienHoanThem — Tính phần cọc khách còn được hoàn.
-- TV1 | INDEX | INDEX-IX_VD1_Coc | IX_VD1_Coc — Tra chứng từ cọc theo đơn.
-- TV1 | Kiểm thử | KT-3375 | Ca 3375 — Chuyển qua ba trạng thái phản hồi và thử kết thúc thiếu kết quả.
-- TV1 | Kiểm thử | KT-3391 | Ca 3391 — Đối chiếu giới hạn hoàn cọc.
-- TV1 | Kiểm thử | KT-3392 | Ca 3392 — Chạy tra giá trên kỳ mẫu.
-- TV1 | Kiểm thử | KT-3393 | Ca 3393 — Gửi phản hồi cho đơn đã trả trong giao dịch thử.
-- TV1 | Kiểm thử | KT-3396 | Ca 3396 — Chặn phản hồi trước trả phòng.
-- TV1 | Kiểm thử Q | KT-Q01 | Đối chứng Q01 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV1 | Kiểm thử Q | KT-Q02 | Đối chứng Q02 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV1 | Kiểm thử Q | KT-Q03 | Đối chứng Q03 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV1 | Kiểm thử Q | KT-Q04 | Đối chứng Q04 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV1 | PROCEDURE | PROCEDURE-usp_TV1_TraGiaLuuTru | usp_TV1_TraGiaLuuTru — Tra phương án giá theo hạng và kỳ lưu trú.
-- TV1 | Q | Q01-TV1-Q01b | Q01 (gốc Q01b) — Tra giá tham khảo theo đêm hoặc gói.
-- TV1 | Q | Q02-TV1-Q02 | Q02 (gốc Q02) — Xem lịch sử đơn và cọc của khách.
-- TV1 | Q | Q03-TV1-Q03 | Q03 (gốc Q03) — Đối chiếu yêu cầu đổi và phương án.
-- TV1 | Q | Q04-TV1-Q04 | Q04 (gốc Q04) — Ước tính tiền hoàn khi hủy đơn.
-- TV1 | TRIGGER | TRIGGER-trg_TV1_PhanHoiSauTraPhong | trg_TV1_PhanHoiSauTraPhong — Chỉ cho phép phản hồi sau khi trả phòng.
-- TV1 | VIEW | VIEW-vw_TV1_LichSuDatPhong | vw_TV1_LichSuDatPhong — Tra lịch sử đặt phòng của khách.
-- TV2 | FUNCTION | FUNCTION-ufn_TV2_PhongTrongTheoKy | ufn_TV2_PhongTrongTheoKy — Tìm phòng trống suốt kỳ tại mốc giờ chỉ định.
-- TV2 | FUNCTION | FUNCTION-ufn_TV2_TinhMucCocBao | ufn_TV2_TinhMucCocBao — Tính cọc theo kỳ lễ, kỳ thường và điều kiện miễn.
-- TV2 | INDEX | INDEX-IX_VD2_Han | IX_VD2_Han — Tìm lượt giữ theo thời điểm hết hạn.
-- TV2 | Kiểm thử | KT-3310 | Ca 3310 — Tạo phương án trực tiếp để so với phương án theo yêu cầu.
-- TV2 | Kiểm thử | KT-3316 | Ca 3316 — Từ chối phương án có cả hai nguồn.
-- TV2 | Kiểm thử | KT-3320 | Ca 3320 — Từ chối phương án thiếu cả hai nguồn.
-- TV2 | Kiểm thử | KT-3324 | Ca 3324 — Từ chối xác nhận sai đơn.
-- TV2 | Kiểm thử | KT-3328 | Ca 3328 — Hoàn tác cả lệnh đổi nguồn nhiều phương án khi có dòng đã khóa.
-- TV2 | Kiểm thử | KT-3332 | Ca 3332 — Chặn chuyển đơn của yêu cầu đã có phương án.
-- TV2 | Kiểm thử | KT-3336 | Ca 3336 — Giữ chứng từ xác nhận làm căn cứ khóa nguồn.
-- TV2 | Kiểm thử | KT-3340 | Ca 3340 — Từ chối người đóng khi chặng vẫn mở.
-- TV2 | Kiểm thử | KT-3344 | Ca 3344 — Chặn chặng đang ở thứ hai của một đơn.
-- TV2 | Kiểm thử | KT-3348 | Ca 3348 — Kiểm tra tính nguyên tử của cập nhật nhiều dòng.
-- TV2 | Kiểm thử | KT-3349 | Ca 3349 — Đóng rồi hoàn tác để kiểm trạng thái tính của chặng.
-- TV2 | Kiểm thử | KT-3358 | Ca 3358 — Kiểm quyền đọc view và lỗi đọc bảng khách.
-- TV2 | Kiểm thử | KT-3401 | Ca 3401 — Đối chiếu tập phòng trống và ba mức cọc.
-- TV2 | Kiểm thử | KT-3404 | Ca 3404 — Từ chối giữ phòng cho đơn thiếu.
-- TV2 | Kiểm thử | KT-3423 | Ca 3423 — Ghi giữ phòng hợp lệ và kiểm số dòng audit.
-- TV2 | Kiểm thử Q | KT-Q05 | Đối chứng Q05 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV2 | Kiểm thử Q | KT-Q06 | Đối chứng Q06 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV2 | Kiểm thử Q | KT-Q07 | Đối chứng Q07 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV2 | Kiểm thử Q | KT-Q08 | Đối chứng Q08 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV2 | PROCEDURE | PROCEDURE-usp_TV2_GiuPhong | usp_TV2_GiuPhong — Giữ phòng có kiểm lịch, báo giá và mức cọc.
-- TV2 | Q | Q05-TV2-Q01 | Q05 (gốc Q01) — Liệt kê các đơn đến cần xếp phòng.
-- TV2 | Q | Q06-TV2-Q02 | Q06 (gốc Q02) — Tìm phòng đúng hạng còn trống suốt kỳ tại mốc xem.
-- TV2 | Q | Q07-TV2-Q03 | Q07 (gốc Q03) — Liệt kê lượt giữ sắp hết hạn.
-- TV2 | Q | Q08-TV2-Q04 | Q08 (gốc Q04) — Tìm đơn chờ xác nhận thiếu lượt giữ hiệu lực.
-- TV2 | TRIGGER | TRIGGER-TR_TV2_DON_DAT_PHONG_audit_trang_thai | TR_TV2_DON_DAT_PHONG_audit_trang_thai — Ghi nhật ký khi trạng thái đơn thực sự thay đổi.
-- TV2 | VIEW | VIEW-v_TV2_BuongPhong_PhongDangO | v_TV2_BuongPhong_PhongDangO — Cho bộ phận buồng phòng xem số phòng đang ở.
-- TV2 | VIEW | VIEW-v_TV2_PhongDangO | v_TV2_PhongDangO — Tra phòng khách đang ở sau lần bàn giao gần nhất.
-- TV2 dùng chung | TRIGGER | TRIGGER-tr_VD_KhoaDonYeuCau | tr_VD_KhoaDonYeuCau — Giữ đơn của yêu cầu khi yêu cầu đã có phương án.
-- TV2 dùng chung | TRIGGER | TRIGGER-tr_VD_KhoaNguonPhuongAn | tr_VD_KhoaNguonPhuongAn — Khóa nguồn phương án đã được xác nhận.
-- TV2 dùng chung | TRIGGER | TRIGGER-tr_VD_XacNhanCungDon | tr_VD_XacNhanCungDon — Giữ xác nhận cùng đơn với phương án và bảo vệ dấu vết nguồn.
-- TV2 dùng chung | VIEW | VIEW-v_VD_PhuongAnTheoDon | v_VD_PhuongAnTheoDon — Tra đơn của phương án từ yêu cầu hoặc đơn trực tiếp.
-- TV3 | FUNCTION | FUNCTION-fn_TV3_SuCoPhong | fn_TV3_SuCoPhong — Liệt kê các sự cố ghi nhận cho một phòng.
-- TV3 | INDEX | INDEX-IX_VD3_SuCo | IX_VD3_SuCo — Tra sự cố của phòng theo thời gian.
-- TV3 | Kiểm thử | KT-3406 | Ca 3406 — Tra sự cố của phòng tồn tại.
-- TV3 | Kiểm thử | KT-3407 | Ca 3407 — Từ chối phòng không tồn tại.
-- TV3 | Kiểm thử | KT-3408 | Ca 3408 — Cập nhật nhiều sự cố và đếm đúng dòng audit.
-- TV3 | Kiểm thử Q | KT-Q09 | Đối chứng Q09 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV3 | Kiểm thử Q | KT-Q10 | Đối chứng Q10 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV3 | Kiểm thử Q | KT-Q11 | Đối chứng Q11 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV3 | Kiểm thử Q | KT-Q12 | Đối chứng Q12 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV3 | PROCEDURE | PROCEDURE-usp_TV3_LichSuSuCo | usp_TV3_LichSuSuCo — Kiểm mã phòng rồi trả lịch sử sự cố.
-- TV3 | Q | Q09-TV3-Q03 | Q09 (gốc Q03) — Tra phiếu dọn theo phòng.
-- TV3 | Q | Q10-TV3-Q04 | Q10 (gốc Q04) — Tra lịch sử sự cố từng phòng.
-- TV3 | Q | Q11-TV3-Q09 | Q11 (gốc Q09) — Tìm phòng chưa từng có sự cố.
-- TV3 | Q | Q12-TV3-Q11 | Q12 (gốc Q11) — Đếm phiếu được giao cho từng nhân viên.
-- TV3 | TRIGGER | TRIGGER-tr_TV3_AuditSuCo | tr_TV3_AuditSuCo — Ghi một dòng audit cho mỗi sự cố thực sự đổi trạng thái.
-- TV3 | VIEW | VIEW-v_TV3_PhieuDon | v_TV3_PhieuDon — Tra phiếu dọn và phòng của phiếu bàn giao cha.
-- TV4 | FUNCTION | FUNCTION-ufn_TV4_TongHopHoaDon | ufn_TV4_TongHopHoaDon — Tính số phải thu của hóa đơn phòng sau điều chỉnh, cấn cọc và phân bổ.
-- TV4 | INDEX | INDEX-IX_VD4_PhanBo | IX_VD4_PhanBo — Tra phân bổ thu theo hóa đơn phòng.
-- TV4 | Kiểm thử | KT-3415 | Ca 3415 — Nhận diện biên lai đã ghi.
-- TV4 | Kiểm thử | KT-3417 | Ca 3417 — Hoàn tác khi biên lai cũ được gửi với số tiền khác.
-- TV4 | Kiểm thử | KT-3418 | Ca 3418 — Chặn sửa hóa đơn đã chốt.
-- TV4 | Kiểm thử | KT-3432 | Ca 3432 — Kiểm số dư hóa đơn đã thu đủ.
-- TV4 | Kiểm thử Q | KT-Q13 | Đối chứng Q13 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV4 | Kiểm thử Q | KT-Q14 | Đối chứng Q14 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV4 | Kiểm thử Q | KT-Q15 | Đối chứng Q15 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV4 | Kiểm thử Q | KT-Q16 | Đối chứng Q16 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV4 | PROCEDURE | PROCEDURE-usp_TV4_NhanCoc | usp_TV4_NhanCoc — Ghi nhận cọc và nhận diện biên lai gửi lại.
-- TV4 | Q | Q13-TV4-Q13 | Q13 (gốc Q13) — Đối chiếu hóa đơn và số phải thu của lượt.
-- TV4 | Q | Q14-TV4-Q14 | Q14 (gốc Q14) — Tìm hóa đơn cao hơn trung bình cùng lượt.
-- TV4 | Q | Q15-TV4-Q15 | Q15 (gốc Q15) — Tính tiền thực thu lũy kế theo ngày.
-- TV4 | Q | Q16-TV4-Q16 | Q16 (gốc Q16) — Tìm khoản cọc chưa xử lý hết trên đơn đã đóng.
-- TV4 | TRIGGER | TRIGGER-TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot | TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot — Chặn sửa dòng tiền của hóa đơn phòng đã chốt.
-- TV4 | VIEW | VIEW-v_TV4_BangKeHoaDonPhong | v_TV4_BangKeHoaDonPhong — Lập bảng kê tiền cho từng hóa đơn phòng.
-- TV4 | VIEW | VIEW-v_TV4_DoiSoatCoc | v_TV4_DoiSoatCoc — Đối chiếu tiền nhận và các khoản đã xử lý theo từng khoản cọc.
-- TV5 | FUNCTION | FUNCTION-ufn_TV5_CapQuyen | ufn_TV5_CapQuyen — Xác định cấp quyền của nhân viên tại một thời điểm.
-- TV5 | INDEX | INDEX-IX_VD5_DonCho | IX_VD5_DonCho — Lọc các đơn đang chờ khách xác nhận theo ngày đến.
-- TV5 | Kiểm thử | KT-3420 | Ca 3420 — Chặn hai khoảng giá chồng nhau.
-- TV5 | Kiểm thử | KT-3421 | Ca 3421 — Từ chối giá âm.
-- TV5 | Kiểm thử | KT-3429 | Ca 3429 — Thêm giá mới với quyền quản lý.
-- TV5 | Kiểm thử Q | KT-Q17 | Đối chứng Q17 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV5 | Kiểm thử Q | KT-Q18 | Đối chứng Q18 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV5 | Kiểm thử Q | KT-Q19 | Đối chứng Q19 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV5 | Kiểm thử Q | KT-Q20 | Đối chứng Q20 — Kiểm truy vấn trả dòng minh họa trên fixture thử.
-- TV5 | PROCEDURE | PROCEDURE-usp_TV5_ThemBangGia | usp_TV5_ThemBangGia — Đóng giá đang áp dụng và mở kỳ giá mới.
-- TV5 | Q | Q17-TV5-Q01 | Q17 (gốc Q01) — Đếm phòng đang kinh doanh và ngừng kinh doanh theo hạng.
-- TV5 | Q | Q18-TV5-Q05 | Q18 (gốc Q05) — Gom ngày lễ liên tiếp bằng đệ quy.
-- TV5 | Q | Q19-TV5-Q12 | Q19 (gốc Q12) — Tìm bộ phận đạt ngưỡng nhân sự.
-- TV5 | Q | Q20-TV5-Q20 | Q20 (gốc Q20) — Tìm dịch vụ có trong mọi gói đang bán.
-- TV5 | TRIGGER | TRIGGER-TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc | TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc — Chặn khoảng giá trùng cho cùng hạng và loại đêm.
-- TV5 | VIEW | VIEW-v_TV5_SuDungVatTu | v_TV5_SuDungVatTu — Xem lượng vật tư đã sử dụng.
SET NOEXEC OFF;
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
DECLARE @Benchmark bit=0, @Test bit=0;
IF NOT ((DB_NAME() LIKE 'VanDap[_]Fixture[_]_%' AND @Benchmark=0)
 OR (DB_NAME() LIKE 'VanDap[_]Bench[_]_%' AND @Benchmark=1 AND @Test=0))
 OR NOT EXISTS(SELECT 1 FROM sys.extended_properties
   WHERE class=0 AND name=N'VanDap.Schema' AND CONVERT(nvarchar(100),value)=N'RC13-split-1')
 OR (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0)<>39
 OR EXISTS(SELECT 1 FROM sys.foreign_keys WHERE is_disabled=1 OR is_not_trusted=1)
 OR EXISTS(SELECT 1 FROM sys.check_constraints WHERE is_disabled=1 OR is_not_trusted=1)
BEGIN
 RAISERROR(N'002 cần đúng chế độ, đúng DB và lược đồ do 001 tạo.',16,1);
 SET NOEXEC ON;
END;
DECLARE @lock int, @rows bit=0, @query nvarchar(max);
BEGIN TRY
 BEGIN TRAN;
 EXEC @lock=sys.sp_getapplock @Resource=N'VanDap.002',@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000;
 IF @lock<0 THROW 53921,N'Một phiên khác đang khởi tạo 002.',1;
 IF EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'VanDap.002')
    THROW 53922,N'002 đã bắt đầu trước đó. Dùng DB mới để dựng lại.',1;
 SELECT @query=STRING_AGG(CONVERT(nvarchar(max),N'IF EXISTS(SELECT 1 FROM '+QUOTENAME(SCHEMA_NAME(schema_id))+N'.'+QUOTENAME(name)+N') SET @rows=1;'),NCHAR(10))
 FROM sys.tables WHERE is_ms_shipped=0;
 EXEC sys.sp_executesql @query,N'@rows bit OUTPUT',@rows OUTPUT;
 IF @rows=1 THROW 53923,N'DB đã có dữ liệu. Dùng DB mới để dựng lại.',1;
 EXEC sys.sp_addextendedproperty @name=N'VanDap.002',@value=N'Da bat dau';
 COMMIT;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 DECLARE @loi nvarchar(2048)=ERROR_MESSAGE();
 RAISERROR(N'%s',16,1,@loi);
 SET NOEXEC ON;
END CATCH;
DROP TABLE IF EXISTS #VanDap;
CREATE TABLE #VanDap(benchmark bit,kiem_thu bit);
INSERT #VanDap VALUES(@Benchmark,@Test);
GO
-- Hạ tầng toàn vẹn nguồn (ngoài 5 trigger nghiệp vụ của các TV).
-- TV2 dùng chung | v_VD_PhuongAnTheoDon | Tra đơn của phương án từ yêu cầu hoặc đơn trực tiếp. [VIEW-v_VD_PhuongAnTheoDon]
CREATE VIEW dbo.v_VD_PhuongAnTheoDon AS
SELECT p.*, COALESCE(p.ma_don_truc_tiep,y.ma_don) AS ma_don
FROM dbo.PHUONG_AN_DOI_PHONG p
LEFT JOIN dbo.YEU_CAU_THAY_DOI y ON y.ma_yeu_cau_doi=p.ma_yeu_cau_doi;
GO
-- TV2 dùng chung | tr_VD_XacNhanCungDon | Giữ xác nhận cùng đơn với phương án và bảo vệ dấu vết nguồn. [TRIGGER-tr_VD_XacNhanCungDon]
CREATE TRIGGER dbo.tr_VD_XacNhanCungDon ON dbo.XAC_NHAN_DON AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 -- Giữ chứng từ làm căn cứ khóa nguồn sau xác nhận.
 IF EXISTS(SELECT 1 FROM deleted d LEFT JOIN inserted i ON i.ma_xac_nhan=d.ma_xac_nhan
   WHERE d.ma_phuong_an IS NOT NULL AND (i.ma_phuong_an IS NULL OR i.ma_phuong_an<>d.ma_phuong_an))
   THROW 53801,N'Giữ lịch sử xác nhận; lập phương án mới khi cần sửa nguồn.',1;
 IF EXISTS(SELECT 1 FROM inserted i
   JOIN dbo.PHUONG_AN_DOI_PHONG p WITH(UPDLOCK,HOLDLOCK) ON p.ma_phuong_an=i.ma_phuong_an
   LEFT JOIN dbo.YEU_CAU_THAY_DOI y WITH(UPDLOCK,HOLDLOCK) ON y.ma_yeu_cau_doi=p.ma_yeu_cau_doi
   WHERE i.ma_don<>COALESCE(p.ma_don_truc_tiep,y.ma_don))
   THROW 53802,N'Xác nhận và phương án phải thuộc cùng đơn.',1;
END;
GO
-- TV2 dùng chung | tr_VD_KhoaNguonPhuongAn | Khóa nguồn phương án đã được xác nhận. [TRIGGER-tr_VD_KhoaNguonPhuongAn]
CREATE TRIGGER dbo.tr_VD_KhoaNguonPhuongAn ON dbo.PHUONG_AN_DOI_PHONG AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_phuong_an=i.ma_phuong_an
   WHERE EXISTS(SELECT i.ma_yeu_cau_doi,i.ma_don_truc_tiep EXCEPT SELECT d.ma_yeu_cau_doi,d.ma_don_truc_tiep)
     AND EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON x WITH(UPDLOCK,HOLDLOCK) WHERE x.ma_phuong_an=i.ma_phuong_an))
   THROW 53803,N'Phương án đã xác nhận: giữ nguồn, lập phương án mới.',1;
END;
GO
-- TV2 dùng chung | tr_VD_KhoaDonYeuCau | Giữ đơn của yêu cầu khi yêu cầu đã có phương án. [TRIGGER-tr_VD_KhoaDonYeuCau]
CREATE TRIGGER dbo.tr_VD_KhoaDonYeuCau ON dbo.YEU_CAU_THAY_DOI AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_yeu_cau_doi=i.ma_yeu_cau_doi
   WHERE i.ma_don<>d.ma_don AND EXISTS(SELECT 1 FROM dbo.PHUONG_AN_DOI_PHONG p WITH(UPDLOCK,HOLDLOCK)
      WHERE p.ma_yeu_cau_doi=i.ma_yeu_cau_doi))
   THROW 53804,N'Yêu cầu đã có phương án: giữ nguyên đơn.',1;
END;
GO

-- Dùng chung | Seed 1047 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1047]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Danh mục, nhân sự và giá bán
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%'
    THROW 51000, N'Hãy chọn HotelBooking_tv1_testview trong SSMS.', 1;

IF @@TRANCOUNT <> 0
    THROW 51005, N'Phiên này còn giao dịch mở. Dừng trước khi nạp.', 1;
SET IMPLICIT_TRANSACTIONS OFF;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo') AND is_ms_shipped = 0) <> 39
   OR NOT EXISTS (
       SELECT 1 FROM sys.foreign_keys
       WHERE name = N'FK_XAC_NHAN_DON_GIU'
         AND parent_object_id = OBJECT_ID(N'dbo.XAC_NHAN_DON')
         AND is_disabled = 0 AND is_not_trusted = 0
   )
    THROW 51001, N'Cần schema theo thành viên: nạp sẵn hai file schema tại mốc 67e88ea.', 1;

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;

DECLARE @BangIdentity sysname;
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (
        SELECT 1
        FROM sys.tables AS t
        JOIN sys.partitions AS p ON p.object_id = t.object_id
        WHERE t.is_ms_shipped = 0 AND p.index_id IN (0, 1) AND p.rows > 0
    )
        THROW 51002, N'DB đã có dữ liệu. Dùng bản schema rỗng dành riêng để nạp mẫu.', 1;

    -- TV5 · BO_PHAN
    SET IDENTITY_INSERT dbo.BO_PHAN ON;
    SET @BangIdentity = N'BO_PHAN';
    INSERT dbo.BO_PHAN
        (ma_bo_phan, ten_bo_phan, trang_thai)
    VALUES
        (1, N'Lễ tân', 'HOAT_DONG'),
        (2, N'Vận hành', 'HOAT_DONG'),
        (3, N'Thu ngân', 'HOAT_DONG'),
        (4, N'Quản lý', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.BO_PHAN OFF;
    SET @BangIdentity = NULL;

    -- TV5 · VAI_TRO
    SET IDENTITY_INSERT dbo.VAI_TRO ON;
    SET @BangIdentity = N'VAI_TRO';
    INSERT dbo.VAI_TRO
        (ma_vai_tro, ten_vai_tro, mo_ta)
    VALUES
        (1, N'LE_TAN', N'Lễ tân'),
        (2, N'VAN_HANH', N'Vận hành'),
        (3, N'THU_NGAN', N'Thu ngân'),
        (4, N'QUAN_LY', N'Quản lý');
    SET IDENTITY_INSERT dbo.VAI_TRO OFF;
    SET @BangIdentity = NULL;

    -- TV5 · NHAN_VIEN
    SET IDENTITY_INSERT dbo.NHAN_VIEN ON;
    SET @BangIdentity = N'NHAN_VIEN';
    INSERT dbo.NHAN_VIEN
        (ma_nhan_vien, ho_ten, trang_thai)
    VALUES
        (1, N'Mai An', 'HOAT_DONG'),
        (2, N'Đỗ Bình', 'HOAT_DONG'),
        (3, N'Lê Châu', 'HOAT_DONG'),
        (4, N'Vũ Dung', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.NHAN_VIEN OFF;
    SET @BangIdentity = NULL;

    -- TV5 · PHAN_CONG_VAI_TRO
    SET IDENTITY_INSERT dbo.PHAN_CONG_VAI_TRO ON;
    SET @BangIdentity = N'PHAN_CONG_VAI_TRO';
    INSERT dbo.PHAN_CONG_VAI_TRO
        (ma_phan_cong, ma_nhan_vien, ma_vai_tro, ma_bo_phan, tu_luc, ma_nv_phan_cong)
    VALUES
        (1, 1, 1, 1, '2026-10-01T08:00:00', 4),
        (2, 2, 2, 2, '2026-10-01T08:00:00', 4),
        (3, 3, 3, 3, '2026-10-01T08:00:00', 4),
        (4, 4, 4, 4, '2026-10-01T08:00:00', 4);
    SET IDENTITY_INSERT dbo.PHAN_CONG_VAI_TRO OFF;
    SET @BangIdentity = NULL;

    -- TV1 · KHACH_HANG
    SET IDENTITY_INSERT dbo.KHACH_HANG ON;
    SET @BangIdentity = N'KHACH_HANG';
    INSERT dbo.KHACH_HANG
        (ma_khach, ho_ten, so_dien_thoai, email, trang_thai)
    VALUES
        (1, N'Nguyễn Minh An', '0000039001', N'khach1@example.invalid', 'HOAT_DONG'),
        (2, N'Trần Bảo Linh', '0000039002', N'khach2@example.invalid', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.KHACH_HANG OFF;
    SET @BangIdentity = NULL;

    -- TV5 · HANG_PHONG
    SET IDENTITY_INSERT dbo.HANG_PHONG ON;
    SET @BangIdentity = N'HANG_PHONG';
    INSERT dbo.HANG_PHONG
        (ma_hang, ten_hang, trang_thai)
    VALUES
        (1, N'Tiêu chuẩn', 'MO_BAN'),
        (2, N'Cao cấp', 'MO_BAN');
    SET IDENTITY_INSERT dbo.HANG_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV5 · PHONG
    SET IDENTITY_INSERT dbo.PHONG ON;
    SET @BangIdentity = N'PHONG';
    INSERT dbo.PHONG
        (ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh)
    VALUES
        (1, N'101', 1, 'DANG_KINH_DOANH'),
        (2, N'201', 2, 'DANG_KINH_DOANH'),
        (3, N'202', 2, 'DANG_KINH_DOANH');
    SET IDENTITY_INSERT dbo.PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV3 · DICH_VU
    SET IDENTITY_INSERT dbo.DICH_VU ON;
    SET @BangIdentity = N'DICH_VU';
    INSERT dbo.DICH_VU
        (ma_dich_vu, ten_dich_vu, don_vi_tinh, co_tinh_phi, gia_hien_hanh, trang_thai)
    VALUES
        (1, N'Giặt ủi', N'lượt', 1, 100000, 'HOAT_DONG'),
        (2, N'Bữa sáng', N'suất', 1, 120000, 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.DICH_VU OFF;
    SET @BangIdentity = NULL;

    -- TV3 · VAT_TU
    SET IDENTITY_INSERT dbo.VAT_TU ON;
    SET @BangIdentity = N'VAT_TU';
    INSERT dbo.VAT_TU
        (ma_vat_tu, ten_vat_tu, don_vi_tinh, co_tinh_phi, so_luong_ton, trang_thai)
    VALUES
        (1, N'Nước suối', N'chai', 0, 23, 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.VAT_TU OFF;
    SET @BangIdentity = NULL;

    -- TV5 · BANG_GIA_PHONG
    SET IDENTITY_INSERT dbo.BANG_GIA_PHONG ON;
    SET @BangIdentity = N'BANG_GIA_PHONG';
    INSERT dbo.BANG_GIA_PHONG
        (ma_gia, ma_hang, loai_dem, tu_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
    VALUES
        (1, 1, 'THUONG', '20261101', 1350000, 4, '2026-10-25T09:00:00'),
        (2, 1, 'LE', '20261101', 800000, 4, '2026-10-25T09:00:00'),
        (3, 2, 'THUONG', '20261101', 1650000, 4, '2026-10-25T09:00:00'),
        (4, 2, 'LE', '20261101', 1100000, 4, '2026-10-25T09:00:00');
    SET IDENTITY_INSERT dbo.BANG_GIA_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV5 · LICH_NGAY_LE
    INSERT dbo.LICH_NGAY_LE
        (ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)
    VALUES
        ('20270101', N'Tết Dương lịch', N'Lịch giả lập của bộ mẫu', 4, '2026-10-25T09:15:00');

    -- TV5 · GOI_LUU_TRU
    SET IDENTITY_INSERT dbo.GOI_LUU_TRU ON;
    SET @BangIdentity = N'GOI_LUU_TRU';
    INSERT dbo.GOI_LUU_TRU
        (ma_goi, ma_hang, ten_goi, phien_ban, so_dem_co_dinh, gia_goi, trang_thai_mo_ban)
    VALUES
        (1, 2, N'Cao cấp hai đêm kèm bữa sáng', 1, 2, 1800000, 'MO_BAN');
    SET IDENTITY_INSERT dbo.GOI_LUU_TRU OFF;
    SET @BangIdentity = NULL;

    -- TV5 · CHI_TIET_GOI
    INSERT dbo.CHI_TIET_GOI
        (ma_goi, ma_dich_vu, so_luong_kem)
    VALUES
        (1, 2, 2);

    COMMIT TRANSACTION;
    PRINT N'File 01 đã commit thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @BangIdentity = N'BO_PHAN' SET IDENTITY_INSERT dbo.BO_PHAN OFF;
    IF @BangIdentity = N'VAI_TRO' SET IDENTITY_INSERT dbo.VAI_TRO OFF;
    IF @BangIdentity = N'NHAN_VIEN' SET IDENTITY_INSERT dbo.NHAN_VIEN OFF;
    IF @BangIdentity = N'PHAN_CONG_VAI_TRO' SET IDENTITY_INSERT dbo.PHAN_CONG_VAI_TRO OFF;
    IF @BangIdentity = N'KHACH_HANG' SET IDENTITY_INSERT dbo.KHACH_HANG OFF;
    IF @BangIdentity = N'HANG_PHONG' SET IDENTITY_INSERT dbo.HANG_PHONG OFF;
    IF @BangIdentity = N'PHONG' SET IDENTITY_INSERT dbo.PHONG OFF;
    IF @BangIdentity = N'DICH_VU' SET IDENTITY_INSERT dbo.DICH_VU OFF;
    IF @BangIdentity = N'VAT_TU' SET IDENTITY_INSERT dbo.VAT_TU OFF;
    IF @BangIdentity = N'BANG_GIA_PHONG' SET IDENTITY_INSERT dbo.BANG_GIA_PHONG OFF;
    IF @BangIdentity = N'GOI_LUU_TRU' SET IDENTITY_INSERT dbo.GOI_LUU_TRU OFF;
    THROW;
END CATCH;
GO

-- Dùng chung | Seed 1249 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1249]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Lượt, đơn, cọc và xác nhận
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%'
    THROW 51000, N'Hãy chọn HotelBooking_tv1_testview trong SSMS.', 1;

IF @@TRANCOUNT <> 0
    THROW 51005, N'Phiên này còn giao dịch mở. Dừng trước khi nạp.', 1;
SET IMPLICIT_TRANSACTIONS OFF;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo') AND is_ms_shipped = 0) <> 39
   OR NOT EXISTS (
       SELECT 1 FROM sys.foreign_keys
       WHERE name = N'FK_XAC_NHAN_DON_GIU'
         AND parent_object_id = OBJECT_ID(N'dbo.XAC_NHAN_DON')
         AND is_disabled = 0 AND is_not_trusted = 0
   )
    THROW 51001, N'Cần schema theo thành viên: nạp sẵn hai file schema tại mốc 67e88ea.', 1;

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;

DECLARE @BangIdentity sysname;
BEGIN TRY
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.KHACH_HANG WHERE ma_khach=1 AND so_dien_thoai='0000039001')
        THROW 51003, N'Hãy chạy thành công file 01 trước.', 1;
    IF EXISTS (SELECT 1 FROM dbo.LUOT_LUU_TRU)
       OR EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.KHOAN_COC)
       OR EXISTS (SELECT 1 FROM dbo.SU_CO_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.YEU_CAU_THAY_DOI)
       OR EXISTS (SELECT 1 FROM dbo.PHUONG_AN_DOI_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.LICH_SU_LIEN_HE)
       OR EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON)
        THROW 51004, N'Nhóm này đã có dữ liệu. Dừng để tránh nạp chồng.', 1;

    -- TV2 · LUOT_LUU_TRU
    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU ON;
    SET @BangIdentity = N'LUOT_LUU_TRU';
    INSERT dbo.LUOT_LUU_TRU
        (ma_luot, ma_khach)
    VALUES
        (1, 1),
        (2, 2);
    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU OFF;
    SET @BangIdentity = NULL;

    -- TV2 · DON_DAT_PHONG
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG ON;
    SET @BangIdentity = N'DON_DAT_PHONG';
    INSERT dbo.DON_DAT_PHONG
        (ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien, hinh_thuc_tinh_gia,
         loai_ky_ap_dung, mien_coc_ap_dung, thoi_diem_dong, ly_do_dong, ma_nv_dong)
    VALUES
        (1, 1, 1, '20261201', '20261203', 'DA_TRA', 1, 'THEO_DEM', 'THUONG', 1, '2026-12-03T11:45:00', 'DA_TRA_PHONG', 1),
        (2, 2, 2, '20261220', '20261222', 'DA_XAC_NHAN', 3, 'THEO_GOI', 'THUONG', 1, NULL, NULL, NULL),
        (3, 2, 1, '20261222', '20261223', 'CHO_XEP', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV2 · LUOT_GIU_PHONG
    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG ON;
    SET @BangIdentity = N'LUOT_GIU_PHONG';
    INSERT dbo.LUOT_GIU_PHONG
        (ma_giu, ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, don_gia_dem_da_bao,
         muc_coc_da_bao, luc_khach_dong_y, luc_ket_thuc, ly_do_ket_thuc, ma_goi, gia_goi_da_bao)
    VALUES
        (1, 1, 1, '20261201', '20261203', 1, '2026-11-22T09:00:00', 1350000, 0, '2026-11-22T09:05:00', '2026-11-22T09:15:00', 'XAC_NHAN_DAT', NULL, NULL),
        (2, 2, 2, '20261220', '20261222', 1, '2026-12-05T09:00:00', NULL, 0, '2026-12-05T09:08:00', '2026-12-05T09:20:00', 'XAC_NHAN_DAT', 1, 1800000);
    SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV4 · KHOAN_COC
    SET IDENTITY_INSERT dbo.KHOAN_COC ON;
    SET @BangIdentity = N'KHOAN_COC';
    INSERT dbo.KHOAN_COC
        (ma_coc, ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan)
    VALUES
        (1, 1, 'MAU39-COC-01', 360000, 'CHUYEN_KHOAN', '2026-11-22T09:10:00', 3),
        (2, 2, 'MAU39-COC-02', 540000, 'CHUYEN_KHOAN', '2026-12-05T09:12:00', 3);
    SET IDENTITY_INSERT dbo.KHOAN_COC OFF;
    SET @BangIdentity = NULL;

    -- TV3 · SU_CO_PHONG
    SET IDENTITY_INSERT dbo.SU_CO_PHONG ON;
    SET @BangIdentity = N'SU_CO_PHONG';
    INSERT dbo.SU_CO_PHONG
        (ma_su_co, ma_phong, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, mo_ta, trang_thai)
    VALUES
        (1, 1, 2, '2026-12-02T15:05:00', N'Điều hòa phát tiếng ồn. Kỹ thuật đã khắc phục trong kỳ ở.', 'DA_XU_LY'),
        (2, 2, 2, '2026-12-08T08:55:00', N'Phòng 201 cần chặn để thay thiết bị cấp nước.', 'DANG_XU_LY');
    SET IDENTITY_INSERT dbo.SU_CO_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV1 · YEU_CAU_THAY_DOI
    SET IDENTITY_INSERT dbo.YEU_CAU_THAY_DOI ON;
    SET @BangIdentity = N'YEU_CAU_THAY_DOI';
    INSERT dbo.YEU_CAU_THAY_DOI
        (ma_yeu_cau_doi, ma_don, loai_yeu_cau, mo_ta_nhu_cau, trang_thai_yc, thoi_diem_tao)
    VALUES
        (1, 2, 'DOI_PHONG', N'Khách muốn giữ nguyên hạng và số đêm nếu phải đổi phòng.', 'DA_HOAN_TAT', '2026-12-08T09:05:00');
    SET IDENTITY_INSERT dbo.YEU_CAU_THAY_DOI OFF;
    SET @BangIdentity = NULL;

    -- TV2 · PHUONG_AN_DOI_PHONG
    SET IDENTITY_INSERT dbo.PHUONG_AN_DOI_PHONG ON;
    SET @BangIdentity = N'PHUONG_AN_DOI_PHONG';
    INSERT dbo.PHUONG_AN_DOI_PHONG
        (ma_phuong_an, ma_don_truc_tiep, ma_yeu_cau_doi, ma_su_co, ma_phong_de_xuat, tu_ngay_de_xuat,
         den_ngay_de_xuat, ma_goi_de_xuat, gia_goi_de_xuat, ma_nv_de_xuat, luc_de_xuat, ket_qua_phan_hoi,
         luc_phan_hoi, ket_qua_ap_dung, luc_xu_ly, ma_nv_xu_ly)
    VALUES
        (1, NULL, 1, 2, 3, '20261220', '20261222', 1, 1800000, 1, '2026-12-08T09:10:00', 'DONG_Y', '2026-12-08T09:20:00', 'DA_AP_DUNG', '2026-12-08T09:25:00', 1);
    SET IDENTITY_INSERT dbo.PHUONG_AN_DOI_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV2 · LICH_SU_LIEN_HE
    SET IDENTITY_INSERT dbo.LICH_SU_LIEN_HE ON;
    SET @BangIdentity = N'LICH_SU_LIEN_HE';
    INSERT dbo.LICH_SU_LIEN_HE
        (ma_lien_he, ma_phuong_an, ma_le_tan, thoi_diem_lien_he, kenh_lien_he, ket_qua, ghi_chu)
    VALUES
        (1, 1, 1, '2026-12-08T09:20:00', 'DIEN_THOAI', 'DONG_Y', N'Khách đồng ý phòng 202, giữ nguyên gói, giá và ngày ở.');
    SET IDENTITY_INSERT dbo.LICH_SU_LIEN_HE OFF;
    SET @BangIdentity = NULL;

    -- TV2 · XAC_NHAN_DON
    SET IDENTITY_INSERT dbo.XAC_NHAN_DON ON;
    SET @BangIdentity = N'XAC_NHAN_DON';
    INSERT dbo.XAC_NHAN_DON
        (ma_xac_nhan, ma_don, lan_xac_nhan, ma_giu, luc_xac_nhan, ma_nv_xac_nhan, gio_check_in_thong_bao,
         don_gia_dem_chot, tong_gia_chot, muc_coc_chot, ma_goi, ma_phuong_an)
    VALUES
        (1, 1, 1, 1, '2026-11-22T09:15:00', 1, '2026-12-01T14:00:00', 1350000, 2700000, 0, NULL, NULL),
        (2, 2, 1, 2, '2026-12-05T09:20:00', 1, '2026-12-20T14:00:00', NULL, 1800000, 0, 1, NULL),
        (3, 2, 2, NULL, '2026-12-08T09:25:00', 1, '2026-12-20T14:00:00', NULL, 1800000, 0, 1, 1);
    SET IDENTITY_INSERT dbo.XAC_NHAN_DON OFF;
    SET @BangIdentity = NULL;

    COMMIT TRANSACTION;
    PRINT N'File 02 đã commit thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @BangIdentity = N'LUOT_LUU_TRU' SET IDENTITY_INSERT dbo.LUOT_LUU_TRU OFF;
    IF @BangIdentity = N'LUOT_GIU_PHONG' SET IDENTITY_INSERT dbo.LUOT_GIU_PHONG OFF;
    IF @BangIdentity = N'KHOAN_COC' SET IDENTITY_INSERT dbo.KHOAN_COC OFF;
    IF @BangIdentity = N'SU_CO_PHONG' SET IDENTITY_INSERT dbo.SU_CO_PHONG OFF;
    IF @BangIdentity = N'YEU_CAU_THAY_DOI' SET IDENTITY_INSERT dbo.YEU_CAU_THAY_DOI OFF;
    IF @BangIdentity = N'PHUONG_AN_DOI_PHONG' SET IDENTITY_INSERT dbo.PHUONG_AN_DOI_PHONG OFF;
    IF @BangIdentity = N'LICH_SU_LIEN_HE' SET IDENTITY_INSERT dbo.LICH_SU_LIEN_HE OFF;
    IF @BangIdentity = N'XAC_NHAN_DON' SET IDENTITY_INSERT dbo.XAC_NHAN_DON OFF;
    IF @BangIdentity = N'DON_DAT_PHONG' SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;
    THROW;
END CATCH;
GO

-- Dùng chung | Seed 1415 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1415]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Chặng ở, kho, dịch vụ, sự cố và phản hồi
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%'
    THROW 51000, N'Hãy chọn HotelBooking_tv1_testview trong SSMS.', 1;

IF @@TRANCOUNT <> 0
    THROW 51005, N'Phiên này còn giao dịch mở. Dừng trước khi nạp.', 1;
SET IMPLICIT_TRANSACTIONS OFF;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo') AND is_ms_shipped = 0) <> 39
   OR NOT EXISTS (
       SELECT 1 FROM sys.foreign_keys
       WHERE name = N'FK_XAC_NHAN_DON_GIU'
         AND parent_object_id = OBJECT_ID(N'dbo.XAC_NHAN_DON')
         AND is_disabled = 0 AND is_not_trusted = 0
   )
    THROW 51001, N'Cần schema theo thành viên: nạp sẵn hai file schema tại mốc 67e88ea.', 1;

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;

DECLARE @BangIdentity sysname;
BEGIN TRY
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.KHOAN_COC WHERE ma_coc=1 AND ma_don=1 AND ma_giao_dich_coc='MAU39-COC-01')
        THROW 51003, N'Hãy chạy thành công file 02 trước.', 1;
    IF EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU)
       OR EXISTS (SELECT 1 FROM dbo.VAN_HANH_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.CHUNG_TU_KHO)
       OR EXISTS (SELECT 1 FROM dbo.CHI_TIET_CHUNG_TU_KHO)
       OR EXISTS (SELECT 1 FROM dbo.PHAT_SINH_CHANG)
       OR EXISTS (SELECT 1 FROM dbo.XU_LY_SU_CO)
       OR EXISTS (SELECT 1 FROM dbo.BOI_THUONG_SU_CO)
       OR EXISTS (SELECT 1 FROM dbo.PHAN_HOI)
        THROW 51004, N'Nhóm này đã có dữ liệu. Dừng để tránh nạp chồng.', 1;

    -- TV2 · CHANG_LUU_TRU
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU ON;
    SET @BangIdentity = N'CHANG_LUU_TRU';
    INSERT dbo.CHANG_LUU_TRU
        (ma_chang, ma_don, ma_phong, tu_dem, den_dem, don_gia_ap_dung, gio_vao_thuc_te,
         gio_ra_thuc_te, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong)
    VALUES
        (1, 1, 1, '20261201', '20261203', 1350000, '2026-12-01T14:05:00', '2026-12-03T11:45:00', 'TRUC_TIEP', 1, 1);
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU OFF;
    SET @BangIdentity = NULL;

    -- TV3 · VAN_HANH_PHONG
    SET IDENTITY_INSERT dbo.VAN_HANH_PHONG ON;
    SET @BangIdentity = N'VAN_HANH_PHONG';
    INSERT dbo.VAN_HANH_PHONG
        (ma_phieu_vh, ma_phong, ma_chang, ma_nv_lap, luc_lap, lan_ban_giao, luc_ban_giao, ghi_chu,
         ma_phieu_ban_giao, trang_thai, ma_nv_phu_trach, ma_nv_hoan_tat, luc_hoan_tat, ma_su_co, loai_chan,
         tu_ngay, den_ngay)
    VALUES
        (1, 1, 1, 1, '2026-12-03T11:45:00', 1, '2026-12-03T11:45:00', N'Bàn giao trả phòng 101.', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
        (2, NULL, NULL, 1, '2026-12-03T11:46:00', NULL, NULL, N'Đã dọn phòng sau khi trả.', 1, 'DA_DON', 2, 2, '2026-12-03T12:30:00', NULL, NULL, NULL, NULL),
        (3, NULL, NULL, 2, '2026-12-08T09:00:00', NULL, NULL, N'Chặn phòng 201 để thay thiết bị cấp nước.', NULL, 'CHAN_LICH', NULL, NULL, NULL, 2, 'KHAN_CAP', '20261208', '20261222');
    SET IDENTITY_INSERT dbo.VAN_HANH_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV3 · CHUNG_TU_KHO
    SET IDENTITY_INSERT dbo.CHUNG_TU_KHO ON;
    SET @BangIdentity = N'CHUNG_TU_KHO';
    INSERT dbo.CHUNG_TU_KHO
        (ma_chung_tu, loai_chung_tu, ly_do, ma_nv_lap, luc_lap, trang_thai, luc_ghi_so)
    VALUES
        (1, 'NHAP', N'Nhập 24 chai nước suối.', 2, '2026-11-30T09:00:00', 'DA_GHI_SO', '2026-11-30T09:05:00'),
        (2, 'XUAT', N'Xuất một chai nước miễn phí cho phòng 101.', 2, '2026-12-01T14:10:00', 'DA_GHI_SO', '2026-12-01T14:11:00');
    SET IDENTITY_INSERT dbo.CHUNG_TU_KHO OFF;
    SET @BangIdentity = NULL;

    -- TV3 · CHI_TIET_CHUNG_TU_KHO
    SET IDENTITY_INSERT dbo.CHI_TIET_CHUNG_TU_KHO ON;
    SET @BangIdentity = N'CHI_TIET_CHUNG_TU_KHO';
    INSERT dbo.CHI_TIET_CHUNG_TU_KHO
        (ma_dong_kho, ma_chung_tu, ma_vat_tu, so_luong)
    VALUES
        (1, 1, 1, 24),
        (2, 2, 1, 1);
    SET IDENTITY_INSERT dbo.CHI_TIET_CHUNG_TU_KHO OFF;
    SET @BangIdentity = NULL;

    -- TV3 · PHAT_SINH_CHANG
    SET IDENTITY_INSERT dbo.PHAT_SINH_CHANG ON;
    SET @BangIdentity = N'PHAT_SINH_CHANG';
    INSERT dbo.PHAT_SINH_CHANG
        (ma_phat_sinh, ma_chang, ma_dich_vu, so_luong, don_gia_ap_dung, thuoc_goi, tinh_phi,
         thoi_diem_su_dung, ma_nv_ghi_nhan, trang_thai, luc_xac_nhan, ma_dong_kho)
    VALUES
        (1, 1, 1, 1, 100000, 0, 1, '2026-12-02T10:00:00', 2, 'DA_XAC_NHAN', '2026-12-02T10:05:00', NULL),
        (2, 1, NULL, 1, 0, 0, 0, '2026-12-01T14:12:00', 2, 'DA_XAC_NHAN', '2026-12-01T14:13:00', 2);
    SET IDENTITY_INSERT dbo.PHAT_SINH_CHANG OFF;
    SET @BangIdentity = NULL;

    -- TV5 · XU_LY_SU_CO
    SET IDENTITY_INSERT dbo.XU_LY_SU_CO ON;
    SET @BangIdentity = N'XU_LY_SU_CO';
    INSERT dbo.XU_LY_SU_CO
        (ma_xu_ly_su_co, ma_su_co, ma_nv_quyet_dinh, luc_quyet_dinh, noi_dung_xu_ly, ma_phuong_an)
    VALUES
        (1, 1, 4, '2026-12-02T16:00:00', N'Đã sửa điều hòa phòng 101. Giảm 100.000 đồng trên hóa đơn phòng do ảnh hưởng lúc lưu trú.', NULL),
        (2, NULL, 4, '2026-12-08T09:30:00', N'Giữ giá gói và chuyển đặt phòng 201 sang 202 theo phương án khách đã đồng ý.', 1);
    SET IDENTITY_INSERT dbo.XU_LY_SU_CO OFF;
    SET @BangIdentity = NULL;

    -- TV5 · BOI_THUONG_SU_CO
    SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO ON;
    SET @BangIdentity = N'BOI_THUONG_SU_CO';
    INSERT dbo.BOI_THUONG_SU_CO
        (ma_boi_thuong, ma_xu_ly_su_co, ma_don, loai_ho_tro, gia_tri, ly_do, trang_thai, ma_nv_duyet,
         luc_duyet)
    VALUES
        (1, 1, 1, 'BOI_THUONG', 100000, N'Giảm tiền phòng do sự cố điều hòa.', 'DA_DUYET', 4, '2026-12-02T16:05:00');
    SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO OFF;
    SET @BangIdentity = NULL;

    -- TV1 · PHAN_HOI
    SET IDENTITY_INSERT dbo.PHAN_HOI ON;
    SET @BangIdentity = N'PHAN_HOI';
    INSERT dbo.PHAN_HOI
        (ma_phan_hoi, ma_don, ma_su_co, noi_dung, luc_gui, ma_nv_xu_ly, luc_tiep_nhan,
         ket_qua_xu_ly, luc_ket_thuc)
    VALUES
        (1, 1, 1, N'Khách góp ý về tiếng ồn của điều hòa và xác nhận đã được hỗ trợ.', '2026-12-03T13:00:00', 4, '2026-12-03T13:10:00', N'Đã xác nhận việc sửa điều hòa và mức giảm trên hóa đơn.', '2026-12-03T13:30:00');
    SET IDENTITY_INSERT dbo.PHAN_HOI OFF;
    SET @BangIdentity = NULL;

    COMMIT TRANSACTION;
    PRINT N'File 03 đã commit thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @BangIdentity = N'CHANG_LUU_TRU' SET IDENTITY_INSERT dbo.CHANG_LUU_TRU OFF;
    IF @BangIdentity = N'VAN_HANH_PHONG' SET IDENTITY_INSERT dbo.VAN_HANH_PHONG OFF;
    IF @BangIdentity = N'CHUNG_TU_KHO' SET IDENTITY_INSERT dbo.CHUNG_TU_KHO OFF;
    IF @BangIdentity = N'CHI_TIET_CHUNG_TU_KHO' SET IDENTITY_INSERT dbo.CHI_TIET_CHUNG_TU_KHO OFF;
    IF @BangIdentity = N'PHAT_SINH_CHANG' SET IDENTITY_INSERT dbo.PHAT_SINH_CHANG OFF;
    IF @BangIdentity = N'XU_LY_SU_CO' SET IDENTITY_INSERT dbo.XU_LY_SU_CO OFF;
    IF @BangIdentity = N'BOI_THUONG_SU_CO' SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO OFF;
    IF @BangIdentity = N'PHAN_HOI' SET IDENTITY_INSERT dbo.PHAN_HOI OFF;
    THROW;
END CATCH;
GO

-- Dùng chung | Seed 1568 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1568]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Hóa đơn, thanh toán và kiểm toán
-- Dữ liệu mẫu cho schema theo thành viên, mốc 67e88ea.
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%'
    THROW 51000, N'Hãy chọn HotelBooking_tv1_testview trong SSMS.', 1;

IF @@TRANCOUNT <> 0
    THROW 51005, N'Phiên này còn giao dịch mở. Dừng trước khi nạp.', 1;
SET IMPLICIT_TRANSACTIONS OFF;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo') AND is_ms_shipped = 0) <> 39
   OR NOT EXISTS (
       SELECT 1 FROM sys.foreign_keys
       WHERE name = N'FK_XAC_NHAN_DON_GIU'
         AND parent_object_id = OBJECT_ID(N'dbo.XAC_NHAN_DON')
         AND is_disabled = 0 AND is_not_trusted = 0
   )
    THROW 51001, N'Cần schema theo thành viên: nạp sẵn hai file schema tại mốc 67e88ea.', 1;

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;

DECLARE @BangIdentity sysname;
BEGIN TRY
    BEGIN TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.BOI_THUONG_SU_CO WHERE ma_boi_thuong=1 AND ma_don=1 AND gia_tri=100000)
        THROW 51003, N'Hãy chạy thành công file 03 trước.', 1;
    IF EXISTS (SELECT 1 FROM dbo.HOA_DON_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG)
       OR EXISTS (SELECT 1 FROM dbo.DIEU_CHINH_HOA_DON)
       OR EXISTS (SELECT 1 FROM dbo.HOA_DON_TONG)
       OR EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_TONG)
       OR EXISTS (SELECT 1 FROM dbo.XU_LY_COC)
       OR EXISTS (SELECT 1 FROM dbo.KHOAN_THU)
       OR EXISTS (SELECT 1 FROM dbo.PHAN_BO_THU)
       OR EXISTS (SELECT 1 FROM dbo.NHAT_KY_KIEM_TOAN)
        THROW 51004, N'Nhóm này đã có dữ liệu. Dừng để tránh nạp chồng.', 1;

    -- TV4 · HOA_DON_PHONG
    SET IDENTITY_INSERT dbo.HOA_DON_PHONG ON;
    SET @BangIdentity = N'HOA_DON_PHONG';
    INSERT dbo.HOA_DON_PHONG
        (ma_hoa_don_phong, ma_chang, luc_lap, ma_nv_chot, luc_chot)
    VALUES
        (1, 1, '2026-12-01T14:05:00', 3, '2026-12-03T11:47:00');
    SET IDENTITY_INSERT dbo.HOA_DON_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV4 · CHI_TIET_HOA_DON_PHONG
    SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON_PHONG ON;
    SET @BangIdentity = N'CHI_TIET_HOA_DON_PHONG';
    INSERT dbo.CHI_TIET_HOA_DON_PHONG
        (ma_dong_hd, ma_hoa_don_phong, dien_giai, so_luong, don_gia, ma_phat_sinh)
    VALUES
        (1, 1, N'Hai đêm phòng 101', 2, 1350000, NULL),
        (2, 1, N'Một lượt giặt ủi', 1, 100000, 1);
    SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON_PHONG OFF;
    SET @BangIdentity = NULL;

    -- TV4 · DIEU_CHINH_HOA_DON
    SET IDENTITY_INSERT dbo.DIEU_CHINH_HOA_DON ON;
    SET @BangIdentity = N'DIEU_CHINH_HOA_DON';
    INSERT dbo.DIEU_CHINH_HOA_DON
        (ma_dieu_chinh, ma_hoa_don_phong, so_tien_dieu_chinh, ly_do, ma_nv_ghi_nhan, thoi_diem_ghi_nhan,
         trang_thai, ma_nv_duyet, thoi_diem_duyet, ma_boi_thuong)
    VALUES
        (1, 1, -100000, N'Giảm tiền do sự cố điều hòa', 3, '2026-12-03T11:46:00', 'DA_DUYET', 4, '2026-12-03T11:46:30', 1);
    SET IDENTITY_INSERT dbo.DIEU_CHINH_HOA_DON OFF;
    SET @BangIdentity = NULL;

    -- TV4 · HOA_DON_TONG
    SET IDENTITY_INSERT dbo.HOA_DON_TONG ON;
    SET @BangIdentity = N'HOA_DON_TONG';
    INSERT dbo.HOA_DON_TONG
        (ma_hoa_don_tong, ma_luot, ma_giao_dich_thanh_toan, luc_thanh_toan, ma_nv_lap)
    VALUES
        (1, 1, 'MAU39-HD-01', '2026-12-03T11:50:00', 3);
    SET IDENTITY_INSERT dbo.HOA_DON_TONG OFF;
    SET @BangIdentity = NULL;

    -- TV4 · CHI_TIET_HOA_DON_TONG
    INSERT dbo.CHI_TIET_HOA_DON_TONG
        (ma_hoa_don_tong, ma_hoa_don_phong)
    VALUES
        (1, 1);

    -- TV4 · XU_LY_COC
    SET IDENTITY_INSERT dbo.XU_LY_COC ON;
    SET @BangIdentity = N'XU_LY_COC';
    INSERT dbo.XU_LY_COC
        (ma_xu_ly_coc, ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly,
         ma_xac_nhan, ma_hoa_don_tong, ma_hoa_don_phong)
    VALUES
        (1, 1, 'MAU39-CT-01', 'CAN_TRU', 360000, N'Cấn cọc của đơn 1 vào hóa đơn phòng của chính đơn.', '2026-12-03T11:50:00', 3, 1, 1, 1);
    SET IDENTITY_INSERT dbo.XU_LY_COC OFF;
    SET @BangIdentity = NULL;

    -- TV4 · KHOAN_THU
    SET IDENTITY_INSERT dbo.KHOAN_THU ON;
    SET @BangIdentity = N'KHOAN_THU';
    INSERT dbo.KHOAN_THU
        (ma_khoan_thu, ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu)
    VALUES
        (1, 1, 'MAU39-THU-01', 'THU_KHI_THANH_TOAN', 2340000, 'CHUYEN_KHOAN', '2026-12-03T11:50:00', 3);
    SET IDENTITY_INSERT dbo.KHOAN_THU OFF;
    SET @BangIdentity = NULL;

    -- TV4 · PHAN_BO_THU
    INSERT dbo.PHAN_BO_THU
        (ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong, so_tien_phan_bo)
    VALUES
        (1, 1, 1, 2340000);

    -- TV5 · NHAT_KY_KIEM_TOAN
    SET IDENTITY_INSERT dbo.NHAT_KY_KIEM_TOAN ON;
    SET @BangIdentity = N'NHAT_KY_KIEM_TOAN';
    INSERT dbo.NHAT_KY_KIEM_TOAN
        (ma_nhat_ky, thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         sau_thay_doi, ma_lien_ket_giao_dich)
    VALUES
        (1, '2026-12-03T11:50:00', N'NHAN_VIEN_MAU_03', 3, 'THANH_TOAN', N'HOA_DON_TONG', N'1', N'{"ma_hoa_don_tong":1,"tien_thu":2340000}', 'MAU39-HD-01');
    SET IDENTITY_INSERT dbo.NHAT_KY_KIEM_TOAN OFF;
    SET @BangIdentity = NULL;

    COMMIT TRANSACTION;
    PRINT N'File 04 đã commit thành công.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @BangIdentity = N'HOA_DON_PHONG' SET IDENTITY_INSERT dbo.HOA_DON_PHONG OFF;
    IF @BangIdentity = N'CHI_TIET_HOA_DON_PHONG' SET IDENTITY_INSERT dbo.CHI_TIET_HOA_DON_PHONG OFF;
    IF @BangIdentity = N'DIEU_CHINH_HOA_DON' SET IDENTITY_INSERT dbo.DIEU_CHINH_HOA_DON OFF;
    IF @BangIdentity = N'HOA_DON_TONG' SET IDENTITY_INSERT dbo.HOA_DON_TONG OFF;
    IF @BangIdentity = N'XU_LY_COC' SET IDENTITY_INSERT dbo.XU_LY_COC OFF;
    IF @BangIdentity = N'KHOAN_THU' SET IDENTITY_INSERT dbo.KHOAN_THU OFF;
    IF @BangIdentity = N'NHAT_KY_KIEM_TOAN' SET IDENTITY_INSERT dbo.NHAT_KY_KIEM_TOAN OFF;
    THROW;
END CATCH;
GO

-- Dùng chung | Seed 1715 | Nạp một phần dữ liệu nghiệp vụ theo thứ tự FK. [SEED-1715]
IF (SELECT benchmark FROM #VanDap)=1 RETURN;
-- Một phòng trống cùng hạng với hai phòng bị chặn ở Q06.
INSERT dbo.PHONG(so_phong,ma_hang,trang_thai_kinh_doanh) VALUES(N'203',2,'DANG_KINH_DOANH');
-- Giá đã chốt trong lịch sử là ảnh chụp giao dịch. Bảng giá HotelApp áp dụng từ 2027.
BEGIN TRAN;
UPDATE dbo.VAI_TRO SET ten_vai_tro=N'Quản lý' WHERE ma_vai_tro=4;
UPDATE dbo.HANG_PHONG SET ten_hang=CASE ma_hang WHEN 1 THEN N'Standard Bay View' ELSE N'Deluxe Bay View' END;
INSERT dbo.HANG_PHONG(ten_hang,trang_thai) VALUES(N'Luxury Corner Suite','MO_BAN');
UPDATE dbo.BANG_GIA_PHONG SET den_ngay='20270101' WHERE loai_dem='THUONG';
INSERT dbo.BANG_GIA_PHONG(ma_hang,loai_dem,tu_ngay,don_gia,ma_nv_cap_nhat,luc_cap_nhat)
VALUES(1,'THUONG','20270101',1350000,4,'20261220'),(2,'THUONG','20270101',1650000,4,'20261220'),(3,'THUONG','20270101',2450000,4,'20261220');
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai) VALUES(2,1,'20261225','20261228','CHO_KHACH_XAC_NHAN'),(2,2,'20261226','20261229','CHO_KHACH_XAC_NHAN');
INSERT dbo.LUOT_GIU_PHONG(ma_don,ma_phong,ngay_den_giu,ngay_di_giu,ma_le_tan,luc_giu,don_gia_dem_da_bao,muc_coc_da_bao) VALUES(4,1,'20261225','20261228',1,'20261204 19:35',1350000,1215000);
-- Đơn thứ hai cùng lượt có hóa đơn nhỏ hơn để đối chiếu trung bình (Q14 gốc).
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,ma_phong_du_kien,hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung,thoi_diem_dong,ly_do_dong,ma_nv_dong)
VALUES(1,2,'20261202','20261203','DA_TRA',3,'THEO_DEM','THUONG',1,'20261203 11:35', 'DA_TRA_PHONG',1);
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,gio_ra_thuc_te,hinh_thuc_bat_dau,ma_nv_mo,ma_nv_dong)
VALUES(6,3,'20261202','20261203',1650000,'20261202 14:00','20261203 11:35','TRUC_TIEP',1,1);
INSERT dbo.HOA_DON_PHONG(ma_chang,luc_lap,ma_nv_chot,luc_chot) VALUES(2,'20261202 14:00',3,'20261203 11:37');
INSERT dbo.CHI_TIET_HOA_DON_PHONG(ma_hoa_don_phong,dien_giai,so_luong,don_gia) VALUES(2,N'Một đêm phòng 202',1,1650000);
INSERT dbo.KHOAN_COC(ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan) VALUES(6,'VD-COC-06',100000,'TIEN_MAT','20261201',3);
INSERT dbo.LICH_NGAY_LE(ngay_le,ten_dip_le,nguon_lich,ma_nv_xac_nhan,luc_xac_nhan) VALUES('20270102',N'Ngày nghỉ giả lập',N'Fixture đệ quy',4,'20261201');
-- Chặng đang ở trong ngày 12/12; trả trước kỳ Q06.
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai,ma_phong_du_kien,hinh_thuc_tinh_gia,loai_ky_ap_dung,mien_coc_ap_dung)
VALUES(2,1,'20261211','20261214','DANG_O',1,'THEO_DEM','THUONG',0);
INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
VALUES(7,1,'20261211','20261214',1350000,'20261211 14:00','TRUC_TIEP',1);
COMMIT;
GO

-- Dùng chung | Seed 1745 | Sinh dữ liệu lớn trên DB benchmark. [SEED-1745]
IF (SELECT benchmark FROM #VanDap)=0 RETURN;
-- HotelBooking | Dữ liệu giả phục vụ demo và đo hiệu năng, mốc 021.
-- Chọn DB rỗng tên HotelBooking_Seed_<mã> đã chạy đủ lược đồ trước.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;

IF DB_NAME() NOT LIKE 'VanDap[_]Bench[_]_%'
    THROW 52400, N'Chỉ chạy trong DB thử riêng có tên HotelBooking_Seed_<mã>.', 1;
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
   OR OBJECT_ID(N'dbo.LUOT_GIU_PHONG', 'U') IS NULL
   OR COL_LENGTH(N'dbo.DON_DAT_PHONG', N'mien_coc_ap_dung') IS NULL
   OR NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_XU_LY_SU_CO_PHUONG_AN'
       AND is_disabled = 0 AND is_not_trusted = 0)
   OR NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LUOT_GIU_PHONG')
       AND name = N'UX_LUOT_GIU_PHONG_don_giu' AND is_disabled = 0)
    THROW 52401, N'Cần dựng đủ DDL mốc 021 (bản gộp hoặc cả hai file theo TV).', 1;
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1)
   OR EXISTS (SELECT 1 FROM sys.check_constraints WHERE is_disabled = 1 OR is_not_trusted = 1)
   OR EXISTS (SELECT 1 FROM sys.indexes WHERE is_unique = 1 AND is_disabled = 1)
    THROW 52402, N'Không sinh dữ liệu khi khóa, chỉ mục duy nhất hoặc CHECK đang tắt/chưa được xác thực.', 1;

DECLARE @SoDon int = 100000, @SoKhach int = 20000, @SoPhong int = 200, @SoGiuDangMo int = 100;
-- Thay bằng mốc cố định (ví dụ '2026-12-04T10:00:00') nếu cần tái lập đúng ngày giờ.
DECLARE @Moc datetime2(0) = CONVERT(datetime2(0),'2026-12-04T20:00:00');
DECLARE @Ngay date = CONVERT(date, @Moc);
DECLARE @NhanVien int;
IF @SoDon < 100000 OR @SoDon > 1000000
    THROW 52403, N'Số đơn phải từ 100.000 đến 1.000.000; mỗi đơn có một lượt giữ.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @LockResult int;
    EXEC @LockResult = sys.sp_getapplock @Resource = N'HotelBooking_Seed', @LockMode = 'Exclusive',
        @LockOwner = 'Transaction', @LockTimeout = 0;
    IF @LockResult < 0 THROW 52404, N'Một phiên khác đang chạy script dữ liệu mẫu.', 1;
    IF EXISTS (
        SELECT 1 FROM sys.partitions AS p JOIN sys.tables AS t ON t.object_id = p.object_id
        WHERE t.schema_id = SCHEMA_ID(N'dbo') AND p.index_id IN (0,1) AND p.rows > 0
    )
        THROW 52405, N'DB đã có dữ liệu. Dùng một DB thử rỗng khác, không chạy chồng.', 1;

    CREATE TABLE #So (n int NOT NULL PRIMARY KEY);
    ;WITH ChuSo(n) AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS D(n))
    INSERT #So(n)
    SELECT TOP (@SoDon) 1 + a.n + b.n*10 + c.n*100 + d.n*1000 + e.n*10000 + f.n*100000
    FROM ChuSo a CROSS JOIN ChuSo b CROSS JOIN ChuSo c
    CROSS JOIN ChuSo d CROSS JOIN ChuSo e CROSS JOIN ChuSo f
    ORDER BY 1;

    INSERT dbo.NHAN_VIEN(ho_ten, trang_thai) VALUES (N'Lễ tân Kiểm thử', 'HOAT_DONG');
    SET @NhanVien = CONVERT(int, SCOPE_IDENTITY());

    INSERT dbo.HANG_PHONG(ten_hang, mo_ta, trang_thai) VALUES
        (N'Standard Bay View', N'Phòng đôi tiêu chuẩn', 'MO_BAN'),
        (N'Deluxe Bay View', N'Phòng nhìn ra thành phố', 'MO_BAN'),
        (N'Luxury Corner Suite', N'Phòng có thêm giường phụ', 'MO_BAN');

    SELECT ma_hang, ROW_NUMBER() OVER (ORDER BY ma_hang) AS stt
    INTO #Hang FROM dbo.HANG_PHONG;
    INSERT dbo.PHONG(so_phong, ma_hang, trang_thai_kinh_doanh)
    SELECT CONCAT(N'Mẫu-', RIGHT(CONCAT('000', s.n), 3)), h.ma_hang, 'DANG_KINH_DOANH'
    FROM #So AS s JOIN #Hang AS h ON h.stt = CASE WHEN s.n <= 120 THEN 1 WHEN s.n <= 180 THEN 2 ELSE 3 END
    WHERE s.n <= @SoPhong;

    SELECT ma_phong, ma_hang, CONVERT(int, RIGHT(so_phong, 3)) AS stt
    INTO #Phong FROM dbo.PHONG;
-- Dùng chung | IX_Phong_stt | Tra khóa stt của bảng tạm #Phong khi sinh dữ liệu đo. [TMP-IX_Phong_stt]
    CREATE UNIQUE CLUSTERED INDEX IX_Phong_stt ON #Phong(stt);

    INSERT dbo.LICH_NGAY_LE(ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)
    SELECT DATEADD(day, x.so_ngay, @Ngay), x.ten, N'Lịch giả lập phục vụ demo', @NhanVien,
           DATEADD(minute, -7 * (@SoDon + 11), @Moc)
    FROM (VALUES (-90,N'Lễ mẫu tháng trước'), (-30,N'Lễ mẫu gần đây'), (3,N'Dịp lễ mẫu sắp tới'),
                 (60,N'Lễ mẫu cuối kỳ')) AS x(so_ngay, ten);

    INSERT dbo.BANG_GIA_PHONG(ma_hang, loai_dem, tu_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
    SELECT h.ma_hang, x.loai, CONVERT(date, DATEADD(minute,-7 * (@SoDon + 11), @Moc)),
           CHOOSE(h.stt,1350000,1650000,2450000), @NhanVien, DATEADD(minute,-7 * (@SoDon + 11), @Moc)
    FROM #Hang AS h CROSS JOIN (VALUES ('THUONG'),('LE')) AS x(loai);

    INSERT dbo.KHACH_HANG(ho_ten, so_dien_thoai, email, trang_thai)
    SELECT CONCAT(CHOOSE(1+s.n%6,N'Nguyễn',N'Trần',N'Lê',N'Phạm',N'Vũ',N'Đỗ'), N' ',
                  CHOOSE(1+(s.n/6)%6,N'An',N'Bảo',N'Chi',N'Duy',N'Hà',N'Lan'), N' (mẫu ',s.n,N')'),
           CONCAT('000',RIGHT(CONCAT('0000000',s.n),7)),
           CONCAT(N'khach',s.n,N'@example.invalid'), 'HOAT_DONG'
    FROM #So AS s WHERE s.n <= @SoKhach;

    SELECT ma_khach, CONVERT(int, RIGHT(so_dien_thoai,7)) AS stt INTO #Khach FROM dbo.KHACH_HANG;
-- Dùng chung | IX_Khach_stt | Tra khóa stt của bảng tạm #Khach khi sinh dữ liệu đo. [TMP-IX_Khach_stt]
    CREATE UNIQUE CLUSTERED INDEX IX_Khach_stt ON #Khach(stt);
    INSERT dbo.LUOT_LUU_TRU(ma_khach)
    SELECT k.ma_khach FROM #So AS s JOIN #Khach AS k ON k.stt = 1 + (s.n-1)%@SoKhach;

    SELECT ma_luot, CONVERT(int, ROW_NUMBER() OVER(ORDER BY ma_luot)) AS n INTO #Luot FROM dbo.LUOT_LUU_TRU;
-- Dùng chung | IX_Luot_n | Tra khóa n của bảng tạm #Luot khi sinh dữ liệu đo. [TMP-IX_Luot_n]
    CREATE UNIQUE CLUSTERED INDEX IX_Luot_n ON #Luot(n);

    -- Hạn giữ 30 phút. Mỗi phòng có ít nhất 1400 phút giữa các lần giữ lịch sử.
    -- 100 lượt đang mở thuộc 100 phòng khác nhau. Lượt còn lại đã hết hạn.
    SELECT l.ma_luot, p.ma_phong, p.ma_hang, l.n, m.luc_giu, ky.den, ky.di, bg.don_gia,
           CONVERT(decimal(19,0), bg.don_gia * a.so_dem * cs.phan_tram / 100) AS muc_coc
    INTO #Mau
    FROM #Luot AS l
    JOIN #Phong AS p ON p.stt = 1 + (l.n - 1) % @SoPhong
    CROSS APPLY (SELECT DATEADD(minute, CASE WHEN l.n <= @SoGiuDangMo THEN -(l.n % 15) ELSE -7*(l.n+10) END, @Moc) AS luc_giu) AS m
    CROSS APPLY (SELECT 1 + l.n % 14 AS dat_truoc, 1 + (l.n / 7) % 4 AS so_dem) AS a
    CROSS APPLY (SELECT DATEADD(day, a.dat_truoc, CONVERT(date,m.luc_giu)) AS den,
                        DATEADD(day, a.dat_truoc + a.so_dem, CONVERT(date,m.luc_giu)) AS di) AS ky
    CROSS APPLY (SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE AS ld WHERE ld.ngay_le >= ky.den AND ld.ngay_le < ky.di)
                             THEN 'LE' ELSE 'THUONG' END AS loai) AS k
    CROSS APPLY (SELECT CASE WHEN k.loai = 'LE' THEN 100 WHEN a.so_dem <= 2 OR a.dat_truoc <= 2 THEN 0 ELSE 30 END AS phan_tram) AS cs
    JOIN dbo.BANG_GIA_PHONG AS bg ON bg.ma_hang = p.ma_hang AND bg.loai_dem = k.loai;
-- Dùng chung | IX_Mau_luot | Tra khóa ma_luot của bảng tạm #Mau khi sinh dữ liệu đo. [TMP-IX_Mau_luot]
    CREATE UNIQUE CLUSTERED INDEX IX_Mau_luot ON #Mau(ma_luot);

    INSERT dbo.DON_DAT_PHONG(ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, thoi_diem_dong, ly_do_dong)
    SELECT ma_luot, ma_hang, den, di,
           CASE WHEN n <= @SoGiuDangMo THEN 'CHO_KHACH_XAC_NHAN' ELSE 'DA_HUY' END,
           CASE WHEN n > @SoGiuDangMo THEN DATEADD(minute,30,luc_giu) END,
           CASE WHEN n > @SoGiuDangMo THEN 'HET_HAN_GIU' END
    FROM #Mau;

    INSERT dbo.LUOT_GIU_PHONG(ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, don_gia_dem_da_bao,
        muc_coc_da_bao, luc_ket_thuc, ly_do_ket_thuc)
    SELECT d.ma_don, m.ma_phong, m.den, m.di, @NhanVien, m.luc_giu, m.don_gia, m.muc_coc,
           CASE WHEN m.n > @SoGiuDangMo THEN DATEADD(minute,30,m.luc_giu) END,
           CASE WHEN m.n > @SoGiuDangMo THEN 'HET_HAN_GIU' END
    FROM #Mau AS m JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = m.ma_luot;

    IF (SELECT COUNT_BIG(*) FROM dbo.DON_DAT_PHONG) <> @SoDon
       OR (SELECT COUNT_BIG(*) FROM dbo.LUOT_GIU_PHONG) <> @SoDon
       OR (SELECT COUNT_BIG(*) FROM dbo.LUOT_GIU_PHONG WHERE luc_ket_thuc IS NULL AND luc_giu <= @Moc AND luc_het_han > @Moc) <> @SoGiuDangMo
       OR EXISTS (
          SELECT 1 FROM dbo.LUOT_GIU_PHONG AS g JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = g.ma_don
          JOIN dbo.PHONG AS p ON p.ma_phong = g.ma_phong
          WHERE p.ma_hang <> d.ma_hang OR g.ngay_den_giu <> d.ngay_den OR g.ngay_di_giu <> d.ngay_di
             OR g.muc_coc_da_bao <> CASE
                 WHEN EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE AS l WHERE l.ngay_le >= d.ngay_den AND l.ngay_le < d.ngay_di)
                      THEN g.tong_gia_da_bao
                 WHEN DATEDIFF(day,d.ngay_den,d.ngay_di) <= 2 OR DATEDIFF(day,CONVERT(date,g.luc_giu),d.ngay_den) <= 2 THEN 0
                 ELSE g.tong_gia_da_bao * 0.30 END
       )
        THROW 52406, N'Sai số dòng, dữ liệu liên kết hoặc mức cọc. Hủy toàn bộ lần sinh.', 1;

    COMMIT TRANSACTION;
    SELECT @Moc AS moc_gio_khach_san, @SoDon AS don_dat_phong, @SoDon AS luot_giu_phong,
           @SoKhach AS khach_hang, @SoPhong AS phong, @SoGiuDangMo AS luot_giu_con_hieu_luc_tai_moc;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- TV1 | fn_TV1_TinhTienHoanThem | Tính phần cọc khách còn được hoàn. [FUNCTION-fn_TV1_TinhTienHoanThem]
CREATE OR ALTER FUNCTION dbo.fn_TV1_TinhTienHoanThem
(
    @TongCocDaNhan decimal(38,0),
    @TienDaHoan decimal(38,0),
    @TongCocDaXuLy decimal(38,0),
    @TyLeHoan decimal(5,2)
)
RETURNS decimal(38,0)
AS
BEGIN
    IF @TongCocDaNhan IS NULL OR @TienDaHoan IS NULL
       OR @TongCocDaXuLy IS NULL OR @TyLeHoan IS NULL
        RETURN NULL;

    RETURN CONVERT(decimal(38,0),
        GREATEST(0, LEAST(
            ROUND(CONVERT(decimal(28,0), @TongCocDaNhan)
                  * CONVERT(decimal(5,4), @TyLeHoan / 100.0), 0) - @TienDaHoan,
            @TongCocDaNhan - @TongCocDaXuLy
        ))
    );
END;
GO

-- TV2 | ufn_TV2_PhongTrongTheoKy | Tìm phòng trống suốt kỳ tại mốc giờ chỉ định. [FUNCTION-ufn_TV2_PhongTrongTheoKy]
CREATE OR ALTER FUNCTION dbo.ufn_TV2_PhongTrongTheoKy
(
    @MaHang int, @NgayDen date, @NgayDi date, @MocLuc datetime2(7), @BoQuaMaGiu int
)
RETURNS TABLE
AS RETURN
(
    WITH LichChan AS
    (
        SELECT d.ma_phong_du_kien AS ma_phong, d.ngay_den AS tu_ngay, d.ngay_di AS den_ngay
        FROM dbo.DON_DAT_PHONG AS d
        WHERE d.trang_thai = 'DA_XAC_NHAN' AND d.ma_phong_du_kien IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                          WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @MocLuc)
    
        UNION ALL
        SELECT g.ma_phong, g.ngay_den_giu, g.ngay_di_giu
        FROM dbo.LUOT_GIU_PHONG AS g
        WHERE (@BoQuaMaGiu IS NULL OR g.ma_giu <> @BoQuaMaGiu)
          AND g.luc_giu <= @MocLuc AND @MocLuc < g.luc_het_han
          AND (g.luc_ket_thuc IS NULL OR @MocLuc < g.luc_ket_thuc)
    
        UNION ALL
        SELECT COALESCE(bg.ma_phong_dich, c.ma_phong), COALESCE(bg.ngay_doi_lich, c.tu_dem), c.den_dem
        FROM dbo.CHANG_LUU_TRU AS c
        JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
        OUTER APPLY
        (
            SELECT TOP (1) v.ma_phong_dich, v.ngay_doi_lich
            FROM dbo.VAN_HANH_PHONG AS v
            WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI' AND v.loai_ban_giao = 'CHUYEN_PHONG'
              AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
              AND v.luc_ban_giao <= @MocLuc
            ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
        ) AS bg
        WHERE c.trang_thai = 'DANG_SU_DUNG' AND c.gio_vao_thuc_te <= @MocLuc
          AND COALESCE(bg.ngay_doi_lich, c.tu_dem) < c.den_dem
    
        UNION ALL
        SELECT COALESCE(v.ma_phong, s.ma_phong), v.tu_ngay, v.den_ngay
        FROM dbo.VAN_HANH_PHONG AS v
        LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
        WHERE v.loai_phieu = 'BT' AND v.trang_thai = 'CHAN_LICH' AND v.luc_lap <= @MocLuc
    )
    SELECT p.ma_phong, p.so_phong, h.ten_hang
    FROM dbo.PHONG AS p
    JOIN dbo.HANG_PHONG AS h ON h.ma_hang = p.ma_hang
    WHERE @MocLuc IS NOT NULL AND @NgayDen < @NgayDi
      AND p.ma_hang = @MaHang AND p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
      AND NOT EXISTS
      (
          SELECT 1 FROM LichChan AS l
          WHERE l.ma_phong = p.ma_phong AND l.tu_ngay < @NgayDi AND @NgayDen < l.den_ngay
      )
);
GO

-- TV2 | ufn_TV2_TinhMucCocBao | Tính cọc theo kỳ lễ, kỳ thường và điều kiện miễn. [FUNCTION-ufn_TV2_TinhMucCocBao]
CREATE OR ALTER FUNCTION dbo.ufn_TV2_TinhMucCocBao
(
    @TongGia decimal(19,0), @LoaiKy varchar(12), @MienCoc bit
)
RETURNS decimal(19,0)
AS
BEGIN
    RETURN CONVERT(decimal(19,0),
        CASE
            WHEN @TongGia IS NULL OR @TongGia < 0 OR @MienCoc IS NULL THEN NULL
            WHEN @LoaiKy = 'LE' AND @MienCoc = 0 THEN @TongGia
            WHEN @LoaiKy = 'THUONG' AND @MienCoc = 1 THEN 0
            WHEN @LoaiKy = 'THUONG' AND @MienCoc = 0
                THEN ROUND(@TongGia * CONVERT(decimal(3,2), 0.30), 0)
        END);
END;
GO

-- TV4 | ufn_TV4_TongHopHoaDon | Tính số phải thu của hóa đơn phòng sau điều chỉnh, cấn cọc và phân bổ. [FUNCTION-ufn_TV4_TongHopHoaDon]
CREATE OR ALTER FUNCTION dbo.ufn_TV4_TongHopHoaDon (@MaHoaDonPhong int)
RETURNS TABLE
AS
RETURN
(
    SELECT h.ma_hoa_don_phong,
           tien.tien_dong,
           dc.dieu_chinh_duyet,
           CONVERT(decimal(19,0), tien.tien_dong + dc.dieu_chinh_duyet) AS tong_phai_thu,
           cc.da_can_coc,
           pb.da_phan_bo,
           CONVERT(decimal(19,0), tien.tien_dong + dc.dieu_chinh_duyet - cc.da_can_coc - pb.da_phan_bo) AS con_phai_thu
    FROM dbo.HOA_DON_PHONG AS h
    CROSS APPLY
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(ROUND(ct.so_luong * ct.don_gia, 0)), 0)) AS tien_dong
        FROM dbo.CHI_TIET_HOA_DON_PHONG AS ct
        WHERE ct.ma_hoa_don_phong = h.ma_hoa_don_phong
    ) AS tien
    CROSS APPLY
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(d.so_tien_dieu_chinh), 0)) AS dieu_chinh_duyet
        FROM dbo.DIEU_CHINH_HOA_DON AS d
        WHERE d.ma_hoa_don_phong = h.ma_hoa_don_phong AND d.trang_thai = 'DA_DUYET'
    ) AS dc
    CROSS APPLY
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(x.so_tien), 0)) AS da_can_coc
        FROM dbo.XU_LY_COC AS x
        WHERE x.ma_hoa_don_phong = h.ma_hoa_don_phong AND x.loai_xu_ly = 'CAN_TRU'
    ) AS cc
    CROSS APPLY
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(p.so_tien_phan_bo), 0)) AS da_phan_bo
        FROM dbo.PHAN_BO_THU AS p
        WHERE p.ma_hoa_don_phong = h.ma_hoa_don_phong
    ) AS pb
    WHERE h.ma_hoa_don_phong = @MaHoaDonPhong
);
GO

-- TV5 | ufn_TV5_CapQuyen | Xác định cấp quyền của nhân viên tại một thời điểm. [FUNCTION-ufn_TV5_CapQuyen]
CREATE OR ALTER FUNCTION dbo.ufn_TV5_CapQuyen
(
    @MaNhanVien int,
    @ThoiDiem   datetime2(0)
)
RETURNS tinyint
AS
BEGIN
    IF @MaNhanVien IS NULL OR @ThoiDiem IS NULL
        RETURN 0;

    DECLARE @Cap tinyint;

    SELECT @Cap = MAX(CASE vt.ten_vai_tro
                          WHEN N'Quản lý'        THEN 2
                          WHEN N'Trưởng bộ phận' THEN 1
                          ELSE 0
                      END)
    FROM dbo.NHAN_VIEN         AS nv
    JOIN dbo.PHAN_CONG_VAI_TRO AS pc ON pc.ma_nhan_vien = nv.ma_nhan_vien
    JOIN dbo.VAI_TRO           AS vt ON vt.ma_vai_tro   = pc.ma_vai_tro
    WHERE nv.ma_nhan_vien = @MaNhanVien
      AND nv.trang_thai   = 'HOAT_DONG'                      -- nghỉ việc thì mất quyền
      AND pc.tu_luc      <= @ThoiDiem
      AND (pc.den_luc IS NULL OR @ThoiDiem < pc.den_luc);    -- phân công còn hiệu lực

    RETURN ISNULL(@Cap, 0);                                  -- không có dòng nào → 0
END;
GO

-- TV1 | vw_TV1_LichSuDatPhong | Tra lịch sử đặt phòng của khách. [VIEW-vw_TV1_LichSuDatPhong]
CREATE OR ALTER VIEW dbo.vw_TV1_LichSuDatPhong
AS
WITH CocTheoDon AS (
    SELECT c.ma_don, COUNT(*) AS so_khoan_coc, SUM(c.so_tien_nhan) AS tong_coc_da_nhan
    FROM dbo.KHOAN_COC AS c
    GROUP BY c.ma_don
)
SELECT k.ma_khach, l.ma_luot, d.ma_don, h.ten_hang, d.ngay_den, d.ngay_di,
       d.trang_thai AS trang_thai_don,
       COALESCE(c.so_khoan_coc, 0) AS so_khoan_coc,
       COALESCE(c.tong_coc_da_nhan, 0) AS tong_coc_da_nhan
FROM dbo.KHACH_HANG AS k
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
LEFT JOIN CocTheoDon AS c ON c.ma_don = d.ma_don
WHERE k.trang_thai = 'HOAT_DONG';
GO

-- TV2 | v_TV2_PhongDangO | Tra phòng khách đang ở sau lần bàn giao gần nhất. [VIEW-v_TV2_PhongDangO]
CREATE OR ALTER VIEW dbo.v_TV2_PhongDangO
AS
SELECT d.ma_don, d.ma_luot, c.ma_chang, k.ho_ten AS ten_khach,
       p.ma_phong, p.so_phong, c.gio_vao_thuc_te, c.den_dem AS ngay_ket_thuc_chang,
       d.ngay_di AS ngay_di_tren_don, bg.ma_phieu_vh AS ma_phieu_chuyen_gan_nhat
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
OUTER APPLY (
    SELECT TOP (1) v.ma_phieu_vh, v.ma_phong_dich
    FROM dbo.VAN_HANH_PHONG AS v
    WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI'
      AND v.loai_ban_giao = 'CHUYEN_PHONG'
      AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
      AND v.luc_ban_giao IS NOT NULL
    ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
) AS bg
JOIN dbo.PHONG AS p ON p.ma_phong = COALESCE(bg.ma_phong_dich, c.ma_phong)
WHERE d.trang_thai = 'DANG_O' AND c.trang_thai = 'DANG_SU_DUNG';
GO

-- TV2 | v_TV2_BuongPhong_PhongDangO | Cho bộ phận buồng phòng xem số phòng đang ở. [VIEW-v_TV2_BuongPhong_PhongDangO]
CREATE OR ALTER VIEW dbo.v_TV2_BuongPhong_PhongDangO
AS
SELECT ma_phong, so_phong
FROM dbo.v_TV2_PhongDangO
GROUP BY ma_phong, so_phong;
GO

-- TV4 | v_TV4_BangKeHoaDonPhong | Lập bảng kê tiền cho từng hóa đơn phòng. [VIEW-v_TV4_BangKeHoaDonPhong]
CREATE OR ALTER VIEW dbo.v_TV4_BangKeHoaDonPhong
AS
SELECT h.ma_hoa_don_phong,
       h.trang_thai AS trang_thai_hoa_don,
       h.luc_lap,
       h.luc_chot,
       c.ma_chang,
       c.ma_don,
       d.ma_luot,
       p.so_phong,
       c.tu_dem,
       c.den_dem,
       s.tien_dong,
       s.dieu_chinh_duyet,
       s.tong_phai_thu,
       s.da_can_coc,
       s.da_phan_bo,
       s.con_phai_thu
FROM dbo.HOA_DON_PHONG AS h
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
JOIN dbo.PHONG AS p ON p.ma_phong = c.ma_phong
CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) AS s;
GO

-- TV4 | v_TV4_DoiSoatCoc | Đối chiếu tiền nhận và các khoản đã xử lý theo từng khoản cọc. [VIEW-v_TV4_DoiSoatCoc]
CREATE OR ALTER VIEW dbo.v_TV4_DoiSoatCoc
AS
SELECT k.ma_coc,
       k.ma_don,
       d.ma_luot,
       d.trang_thai AS trang_thai_don,
       k.ma_giao_dich_coc,
       k.luc_nhan,
       k.so_tien_nhan,
       CONVERT(decimal(19,0), COALESCE(x.da_can_tru, 0)) AS da_can_tru,
       CONVERT(decimal(19,0), COALESCE(x.da_hoan, 0))    AS da_hoan,
       CONVERT(decimal(19,0), COALESCE(x.da_giu_lai, 0)) AS da_giu_lai,
       CONVERT(decimal(19,0), k.so_tien_nhan - COALESCE(x.tong_xu_ly, 0)) AS con_chua_xu_ly
FROM dbo.KHOAN_COC AS k
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = k.ma_don
LEFT JOIN
(
    SELECT ma_coc,
           SUM(CASE WHEN loai_xu_ly = 'CAN_TRU' THEN so_tien ELSE 0 END) AS da_can_tru,
           SUM(CASE WHEN loai_xu_ly = 'HOAN'    THEN so_tien ELSE 0 END) AS da_hoan,
           SUM(CASE WHEN loai_xu_ly = 'GIU_LAI' THEN so_tien ELSE 0 END) AS da_giu_lai,
           SUM(so_tien) AS tong_xu_ly
    FROM dbo.XU_LY_COC
    GROUP BY ma_coc
) AS x ON x.ma_coc = k.ma_coc;
GO

-- TV5 | v_TV5_SuDungVatTu | Xem lượng vật tư đã sử dụng. [VIEW-v_TV5_SuDungVatTu]
CREATE OR ALTER VIEW dbo.v_TV5_SuDungVatTu
AS
SELECT vt.ma_vat_tu,
       vt.ten_vat_tu,
       vt.don_vi_tinh,
       DATEFROMPARTS(YEAR(ct.luc_ghi_so), MONTH(ct.luc_ghi_so), 1) AS thang,
       SUM(CASE WHEN ct.loai_chung_tu = 'NHAP' THEN dk.so_luong ELSE 0 END) AS so_luong_nhap,
       SUM(CASE WHEN ct.loai_chung_tu = 'XUAT' THEN ISNULL(ban.so_luong_ban, 0) ELSE 0 END) AS so_luong_xuat_ban,
       SUM(CASE WHEN ct.loai_chung_tu = 'XUAT' THEN dk.so_luong - ISNULL(ban.so_luong_ban, 0) ELSE 0 END) AS so_luong_xuat_noi_bo
FROM dbo.CHI_TIET_CHUNG_TU_KHO AS dk
JOIN dbo.CHUNG_TU_KHO AS ct ON ct.ma_chung_tu = dk.ma_chung_tu
JOIN dbo.VAT_TU       AS vt ON vt.ma_vat_tu   = dk.ma_vat_tu
OUTER APPLY (SELECT SUM(ps.so_luong) AS so_luong_ban
             FROM dbo.PHAT_SINH_CHANG AS ps
             WHERE ps.ma_dong_kho = dk.ma_dong_kho AND ps.tinh_phi = 1 AND ps.trang_thai = 'DA_XAC_NHAN') AS ban
WHERE ct.trang_thai = 'DA_GHI_SO'
GROUP BY vt.ma_vat_tu, vt.ten_vat_tu, vt.don_vi_tinh,
         DATEFROMPARTS(YEAR(ct.luc_ghi_so), MONTH(ct.luc_ghi_so), 1);
GO

-- TV1 | usp_TV1_TraGiaLuuTru | Tra phương án giá theo hạng và kỳ lưu trú. [PROCEDURE-usp_TV1_TraGiaLuuTru]
CREATE OR ALTER PROCEDURE dbo.usp_TV1_TraGiaLuuTru
    @MaHang int, @NgayDen date, @NgayDi date, @MocLuc datetime2(7)
AS
BEGIN
    SET NOCOUNT ON;
;WITH Moc AS (
    SELECT @MocLuc AS luc
), LichChan(ma_phong,tu_ngay,den_ngay) AS (
    SELECT d.ma_phong_du_kien,d.ngay_den,d.ngay_di
    FROM dbo.DON_DAT_PHONG d CROSS JOIN Moc m
    WHERE d.trang_thai='DA_XAC_NHAN'
      AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU c
                      WHERE c.ma_don=d.ma_don AND c.gio_vao_thuc_te<=m.luc)
    UNION ALL
    SELECT g.ma_phong,g.ngay_den_giu,g.ngay_di_giu
    FROM dbo.LUOT_GIU_PHONG g CROSS JOIN Moc m
    WHERE g.luc_giu<=m.luc AND m.luc<g.luc_het_han
      AND (g.luc_ket_thuc IS NULL OR m.luc<g.luc_ket_thuc)
    UNION ALL
    SELECT COALESCE(bg.ma_phong_dich,c.ma_phong),COALESCE(bg.ngay_doi_lich,c.tu_dem),c.den_dem
    FROM dbo.CHANG_LUU_TRU c JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don
    CROSS JOIN Moc m
    OUTER APPLY (
        SELECT TOP (1) v.ma_phong_dich,v.ngay_doi_lich
        FROM dbo.VAN_HANH_PHONG v
        WHERE d.hinh_thuc_tinh_gia='THEO_GOI' AND v.loai_ban_giao='CHUYEN_PHONG'
          AND v.ma_chang=c.ma_chang AND v.ma_chang_dich=c.ma_chang AND v.luc_ban_giao<=m.luc
        ORDER BY v.lan_ban_giao DESC,v.luc_ban_giao DESC,v.ma_phieu_vh DESC
    ) bg
    WHERE c.trang_thai='DANG_SU_DUNG' AND c.gio_vao_thuc_te<=m.luc
      AND COALESCE(bg.ngay_doi_lich,c.tu_dem)<c.den_dem
    UNION ALL
    SELECT COALESCE(v.ma_phong,s.ma_phong),v.tu_ngay,v.den_ngay
    FROM dbo.VAN_HANH_PHONG v LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=v.ma_su_co
    CROSS JOIN Moc m
    WHERE v.loai_phieu='BT' AND v.trang_thai='CHAN_LICH' AND v.luc_lap<=m.luc
), HangTrong AS (
    SELECT h.ma_hang,h.ten_hang,COUNT(*) AS so_phong_trong
    FROM dbo.HANG_PHONG h JOIN dbo.PHONG p ON p.ma_hang=h.ma_hang
    WHERE @NgayDen<@NgayDi AND h.ma_hang=@MaHang AND h.trang_thai='MO_BAN'
      AND p.trang_thai_kinh_doanh='DANG_KINH_DOANH'
      AND NOT EXISTS (SELECT 1 FROM LichChan l WHERE l.ma_phong=p.ma_phong
                      AND l.tu_ngay<@NgayDi AND @NgayDen<l.den_ngay)
    GROUP BY h.ma_hang,h.ten_hang
), Ky AS (
    SELECT DATEDIFF(day,@NgayDen,@NgayDi) AS so_dem,COUNT(*) AS so_dem_le
    FROM dbo.LICH_NGAY_LE WHERE ngay_le>=@NgayDen AND ngay_le<@NgayDi
), LoaiGia AS (
    SELECT so_dem,so_dem_le,so_dem-so_dem_le AS so_dem_thuong,
           CASE WHEN so_dem_le>=so_dem-so_dem_le THEN 'LE' ELSE 'THUONG' END AS loai_gia,
           CONVERT(bit,CASE WHEN so_dem_le=so_dem-so_dem_le THEN 1 ELSE 0 END) AS tang_dich_vu_br40
    FROM Ky
)
SELECT h.ten_hang,h.so_phong_trong,'THEO_DEM' AS hinh_thuc,
       k.so_dem,k.so_dem_le,k.so_dem_thuong,k.loai_gia,
       bg.don_gia AS don_gia_dem_tham_khao,k.so_dem*bg.don_gia AS tong_gia_tham_khao,
       k.tang_dich_vu_br40,CAST(NULL AS int) AS ma_goi,
       CAST(NULL AS nvarchar(150)) AS ten_goi,CAST(NULL AS nvarchar(max)) AS dich_vu_kem
FROM HangTrong h CROSS JOIN LoaiGia k
OUTER APPLY (
    SELECT TOP (1) g.don_gia FROM dbo.BANG_GIA_PHONG g
    WHERE g.ma_hang=h.ma_hang AND g.loai_dem=k.loai_gia
      AND g.tu_ngay<=@NgayDen AND (g.den_ngay IS NULL OR @NgayDen<g.den_ngay)
    ORDER BY g.tu_ngay DESC
) bg
UNION ALL
SELECT h.ten_hang,h.so_phong_trong,'THEO_GOI',
       k.so_dem,k.so_dem_le,k.so_dem_thuong,NULL,
       NULL,g.gia_goi,NULL,g.ma_goi,g.ten_goi,dv.dich_vu_kem
FROM HangTrong h CROSS JOIN LoaiGia k
JOIN dbo.GOI_LUU_TRU g ON g.ma_hang=h.ma_hang AND g.trang_thai_mo_ban='MO_BAN'
    AND (g.so_dem_co_dinh IS NULL OR g.so_dem_co_dinh=k.so_dem)
OUTER APPLY (
    SELECT STRING_AGG(CONVERT(nvarchar(max),CONCAT(d.ten_dich_vu,
               CASE WHEN c.so_luong_kem IS NOT NULL THEN CONCAT(N' × ',c.so_luong_kem) END)),N', ')
           WITHIN GROUP (ORDER BY d.ma_dich_vu) AS dich_vu_kem
    FROM dbo.CHI_TIET_GOI c JOIN dbo.DICH_VU d ON d.ma_dich_vu=c.ma_dich_vu
    WHERE c.ma_goi=g.ma_goi
) dv
ORDER BY hinh_thuc,ma_goi;
END;
GO

-- TV2 | usp_TV2_GiuPhong | Giữ phòng có kiểm lịch, báo giá và mức cọc. [PROCEDURE-usp_TV2_GiuPhong]
CREATE OR ALTER PROCEDURE dbo.usp_TV2_GiuPhong
    @MaDon int, @MaPhong int, @MaLeTan int, @MaGoi int = NULL, @NgayGuiYeuCauDaXacMinh date = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0 OR (2 & @@OPTIONS) = 2
    BEGIN
        -- Trả lỗi qua mã RETURN để tránh làm hỏng giao dịch caller bật XACT_ABORT.
        SELECT 53000 AS ma_loi, N'TV2 cần chạy ngoài giao dịch và với IMPLICIT_TRANSACTIONS OFF.' AS thong_bao;
        RETURN 53000;
    END;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaDon IS NULL OR @MaPhong IS NULL OR @MaLeTan IS NULL
        THROW 53002, N'Thiếu mã đơn, phòng hoặc lễ tân.', 1;

    DECLARE @TaiNguyen nvarchar(255), @Khoa int, @LoiKhoa nvarchar(2048),
            @Moc datetime2(7), @LucGhi datetime2(0), @Den date, @Di date,
            @Hang int, @TrangThai varchar(24), @MaGiu int, @HetHan datetime2(0),
            @GiaDem decimal(19,0), @GiaGoi decimal(19,0), @TongGia decimal(19,0), @Coc decimal(19,0);
    BEGIN TRY
        BEGIN TRANSACTION;
        SET @TaiNguyen = CONCAT(N'TV2:DON:', @MaDon);
        EXEC @Khoa = sys.sp_getapplock
            @Resource = @TaiNguyen, @LockMode = 'Exclusive', @LockOwner = 'Transaction',
            @LockTimeout = 5000, @DbPrincipal = 'public';
        IF @Khoa < 0
        BEGIN
            SET @LoiKhoa = CONCAT(N'Không lấy được khóa DON TV2. Mã sp_getapplock: ', @Khoa, N'.');
            THROW 53001, @LoiKhoa, 1;
        END;
        SET @TaiNguyen = CONCAT(N'TV2:PHONG:', @MaPhong);
        EXEC @Khoa = sys.sp_getapplock
            @Resource = @TaiNguyen, @LockMode = 'Exclusive', @LockOwner = 'Transaction',
            @LockTimeout = 5000, @DbPrincipal = 'public';
        IF @Khoa < 0
        BEGIN
            SET @LoiKhoa = CONCAT(N'Không lấy được khóa PHONG TV2. Mã sp_getapplock: ', @Khoa, N'.');
            THROW 53001, @LoiKhoa, 1;
        END;
        SET @Moc = CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time' AS datetime2(7));
        SET @LucGhi = CONVERT(datetime2(0), CONVERT(char(19), @Moc, 126), 126);
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaLeTan AND trang_thai = 'HOAT_DONG')
            THROW 53003, N'Không tìm thấy nhân viên lễ tân đang hoạt động.', 1;
        SELECT @Hang = d.ma_hang, @Den = d.ngay_den, @Di = d.ngay_di, @TrangThai = d.trang_thai
        FROM dbo.DON_DAT_PHONG AS d WITH (UPDLOCK, HOLDLOCK)
        WHERE d.ma_don = @MaDon AND d.loai_ky_ap_dung IS NULL AND d.hinh_thuc_tinh_gia IS NULL;

        IF @TrangThai IS NULL OR @TrangThai NOT IN ('CHO_XEP','CHO_KHACH_XAC_NHAN','CHO_LE_TAN_XAC_NHAN')
           OR @Den < CONVERT(date, @Moc)
           OR EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don = @MaDon)
            THROW 53004, N'Đơn không ở trạng thái cho phép giữ lần đầu hoặc kỳ đã qua.', 1;
        IF EXISTS
        (
            SELECT 1 FROM dbo.LUOT_GIU_PHONG
            WHERE ma_don = @MaDon AND luc_giu <= @Moc AND @Moc < luc_het_han
              AND (luc_ket_thuc IS NULL OR @Moc < luc_ket_thuc)
        ) THROW 53005, N'Đơn đã có lượt giữ còn hiệu lực.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang, @Den, @Di, @Moc, NULL) WHERE ma_phong = @MaPhong)
            THROW 53006, N'Phòng sai hạng, ngừng kinh doanh hoặc bị chặn trong kỳ.', 1;

        DECLARE @SoDem int = DATEDIFF(day, @Den, @Di), @SoDemLe int,
                @LoaiKy varchar(12), @Mien bit;
        SELECT @SoDemLe = COUNT(*) FROM dbo.LICH_NGAY_LE WITH (HOLDLOCK)
        WHERE ngay_le >= @Den AND ngay_le < @Di AND luc_xac_nhan <= @Moc;

        SET @LoaiKy = CASE WHEN @SoDemLe > 0 THEN 'LE' ELSE 'THUONG' END;
        -- Ngày khách gửi theo lịch khách sạn, do lễ tân đối chiếu từ yêu cầu gốc.
        -- Không dùng giờ giữ/xác nhận thay ngày khách gửi.
        IF @NgayGuiYeuCauDaXacMinh > CONVERT(date, @LucGhi)
            THROW 53007, N'Ngày khách gửi đã xác minh không thể sau ngày giữ phòng.', 1;
        IF @LoaiKy = 'THUONG' AND @SoDem > 2 AND @NgayGuiYeuCauDaXacMinh IS NULL
           AND DATEDIFF(day, CONVERT(date, @LucGhi), @Den) <= 2
            THROW 53007, N'Cần lễ tân đối chiếu và nhập ngày khách gửi yêu cầu gốc.', 1;
        SET @Mien = CASE WHEN @LoaiKy = 'THUONG' AND
                            (@SoDem <= 2 OR DATEDIFF(day, @NgayGuiYeuCauDaXacMinh, @Den) BETWEEN 1 AND 2)
                         THEN 1 ELSE 0 END;
        IF @MaGoi IS NULL
        BEGIN
            DECLARE @LoaiDem varchar(12) = CASE WHEN @SoDemLe >= @SoDem - @SoDemLe THEN 'LE' ELSE 'THUONG' END,
                    @SoGia int, @NgayBao date = CONVERT(date, @Moc);
            SELECT @SoGia = COUNT(*), @GiaDem = MAX(don_gia)
            FROM dbo.BANG_GIA_PHONG WITH (HOLDLOCK)
            WHERE ma_hang = @Hang AND loai_dem = @LoaiDem AND tu_ngay <= @NgayBao
              AND (den_ngay IS NULL OR @NgayBao < den_ngay) AND luc_cap_nhat <= @Moc;
            IF @SoGia <> 1
                THROW 53008, N'Cần đúng một bảng giá TV5 có hiệu lực cho hạng và loại đêm đã chọn.', 1;
            SET @TongGia = TRY_CONVERT(decimal(19,0), @GiaDem * CONVERT(decimal(10,0), @SoDem));
        END
        ELSE
        BEGIN
            SELECT @GiaGoi = gia_goi FROM dbo.GOI_LUU_TRU WITH (HOLDLOCK)
            WHERE ma_goi = @MaGoi AND ma_hang = @Hang AND trang_thai_mo_ban = 'MO_BAN'
              AND (so_dem_co_dinh IS NULL OR so_dem_co_dinh = @SoDem);
            IF @GiaGoi IS NULL
                THROW 53008, N'Gói không mở bán hoặc không khớp hạng và số đêm.', 1;
            SET @TongGia = @GiaGoi;
        END;

        SET @Coc = dbo.ufn_TV2_TinhMucCocBao(@TongGia, @LoaiKy, @Mien);
        IF @Coc IS NULL THROW 53009, N'Giá hoặc mức cọc đã tính vượt phạm vi hay không hợp lệ.', 1;

        INSERT dbo.LUOT_GIU_PHONG
            (ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu,
             ma_goi, don_gia_dem_da_bao, gia_goi_da_bao, muc_coc_da_bao)
        VALUES (@MaDon, @MaPhong, @Den, @Di, @MaLeTan, @LucGhi, @MaGoi, @GiaDem, @GiaGoi, @Coc);
        SET @MaGiu = CONVERT(int, SCOPE_IDENTITY());
        SELECT @HetHan = luc_het_han FROM dbo.LUOT_GIU_PHONG WHERE ma_giu = @MaGiu;

        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'CHO_KHACH_XAC_NHAN', ma_phong_du_kien = @MaPhong
        WHERE ma_don = @MaDon;
        COMMIT TRANSACTION;

        SELECT @MaGiu AS ma_giu, @HetHan AS luc_het_han, @TongGia AS tong_gia_da_bao, @Coc AS muc_coc_da_bao,
               @LoaiKy AS loai_ky_coc,
               CONVERT(bit, CASE WHEN @MaGoi IS NULL AND @SoDemLe = @SoDem - @SoDemLe THEN 1 ELSE 0 END) AS tang_dich_vu_br40;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- TV4 | usp_TV4_NhanCoc | Ghi nhận cọc và nhận diện biên lai gửi lại. [PROCEDURE-usp_TV4_NhanCoc]
CREATE OR ALTER PROCEDURE dbo.usp_TV4_NhanCoc
    @MaDon         int,
    @MaGiaoDichCoc varchar(100),
    @SoTien        decimal(19,0),
    @PhuongThuc    varchar(24),
    @MaNv          int,
    @MaCoc         int = NULL OUTPUT,
    @InKetQua      bit = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaCoc = NULL;

    IF @@TRANCOUNT > 0
    BEGIN
        RAISERROR(N'54000: Gọi usp_TV4_NhanCoc ngoài giao dịch của bên gọi.', 10, 1) WITH NOWAIT;
        RETURN 54000;
    END;

    SET @MaGiaoDichCoc = LTRIM(RTRIM(@MaGiaoDichCoc));
    IF @MaDon IS NULL OR @MaNv IS NULL OR @SoTien IS NULL OR @SoTien <= 0
       OR NULLIF(@MaGiaoDichCoc, '') IS NULL
       OR @PhuongThuc IS NULL OR @PhuongThuc NOT IN ('TIEN_MAT', 'CHUYEN_KHOAN', 'THE')
        THROW 54010, N'Thiếu tham số, số tiền không dương hoặc phương thức không thuộc TIEN_MAT, CHUYEN_KHOAN, THE.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaNv AND trang_thai = 'HOAT_DONG')
        THROW 54001, N'Nhân viên không tồn tại hoặc đã vô hiệu.', 1;

    DECLARE @Now datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @Res nvarchar(255) = CONCAT(N'TV2:DON:', @MaDon), @rc int, @TrangThai varchar(24), @KetQua int = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @rc = sys.sp_getapplock @Resource = @Res, @LockMode = 'Exclusive',
                                     @LockOwner = 'Transaction', @LockTimeout = 5000;
        IF @rc < 0 THROW 54090, N'Không lấy được khóa đơn trong 5 giây. Thử lại sau.', 1;

        SELECT @MaCoc = ma_coc
        FROM dbo.KHOAN_COC WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_giao_dich_coc = @MaGiaoDichCoc;

        IF @MaCoc IS NOT NULL
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.KHOAN_COC
                           WHERE ma_coc = @MaCoc AND ma_don = @MaDon
                             AND so_tien_nhan = @SoTien AND phuong_thuc = @PhuongThuc)
                THROW 54011, N'Mã giao dịch cọc đã được ghi với đơn, số tiền hoặc phương thức khác.', 1;
            SET @KetQua = 1;
        END
        ELSE
        BEGIN
            SELECT @TrangThai = trang_thai FROM dbo.DON_DAT_PHONG WHERE ma_don = @MaDon;
            IF @TrangThai IS NULL THROW 54012, N'Đơn không tồn tại.', 1;
            IF @TrangThai IN ('DA_HUY', 'NO_SHOW', 'DA_TRA')
                THROW 54013, N'Đơn đã đóng, không nhận thêm cọc. Đối soát khoản đã nhận bằng usp_TV4_XuLyCocKhiDongDon.', 1;

            INSERT dbo.KHOAN_COC (ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan)
            VALUES (@MaDon, @MaGiaoDichCoc, @SoTien, @PhuongThuc, @Now, @MaNv);
            SET @MaCoc = SCOPE_IDENTITY();
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    IF @InKetQua = 1
        SELECT v.ma_coc, v.ma_don, v.ma_giao_dich_coc, v.so_tien_nhan, v.con_chua_xu_ly,
               CASE WHEN @KetQua = 1 THEN N'Đã ghi trước đó' ELSE N'Ghi mới' END AS ket_qua
        FROM dbo.v_TV4_DoiSoatCoc AS v
        WHERE v.ma_coc = @MaCoc;

    RETURN @KetQua;
END;
GO

-- TV5 | usp_TV5_ThemBangGia | Đóng giá đang áp dụng và mở kỳ giá mới. [PROCEDURE-usp_TV5_ThemBangGia]
CREATE OR ALTER PROCEDURE dbo.usp_TV5_ThemBangGia
    @MaHang     int,
    @LoaiDem    varchar(12),      -- 'THUONG' hoặc 'LE'
    @TuNgay     date,
    @DonGia     decimal(19,0),
    @MaNhanVien int               -- người thao tác (phải là quản lý)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- (a) Kiểm tra tham số: chưa mở giao dịch nên chỉ cần THROW.
    IF @MaHang IS NULL OR @LoaiDem IS NULL OR @TuNgay IS NULL OR @DonGia IS NULL OR @MaNhanVien IS NULL
        THROW 55001, N'Thiếu tham số bắt buộc.', 1;
    IF @LoaiDem NOT IN ('THUONG', 'LE')
        THROW 55002, N'Loại đêm chỉ nhận THUONG hoặc LE.', 1;
    IF @DonGia < 0
        THROW 55002, N'Đơn giá không được âm.', 1;

    DECLARE @Bay datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @HomNay date = CONVERT(date, @Bay);
    DECLARE @KhoaTen nvarchar(255) = CONCAT(N'TV5:GIA:', @MaHang, N':', @LoaiDem);
    DECLARE @KetQuaKhoa int, @MaGiaMoi int;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- (b) Khóa ứng dụng: hai quản lý cùng sửa giá của cùng hạng + loại đêm thì người sau phải chờ.
        --     LockOwner = 'Transaction' → khóa tự nhả khi COMMIT hoặc ROLLBACK.
        EXEC @KetQuaKhoa = sys.sp_getapplock @Resource = @KhoaTen, @LockMode = 'Exclusive',
                                             @LockOwner = 'Transaction', @LockTimeout = 5000;
        IF @KetQuaKhoa < 0
            THROW 55000, N'Đang có người khác sửa bảng giá này, thử lại sau.', 1;

        -- (c) Kiểm tra nghiệp vụ.
        IF dbo.ufn_TV5_CapQuyen(@MaNhanVien, @Bay) < 2
            THROW 55003, N'Chỉ quản lý đang có hiệu lực mới được sửa bảng giá.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.HANG_PHONG WHERE ma_hang = @MaHang)
            THROW 55004, N'Hạng phòng không tồn tại.', 1;
        IF @TuNgay < @HomNay
            THROW 55005, N'Không được đặt giá có hiệu lực lùi về quá khứ (BR38).', 1;
        IF EXISTS (SELECT 1 FROM dbo.BANG_GIA_PHONG
                   WHERE ma_hang = @MaHang AND loai_dem = @LoaiDem AND tu_ngay >= @TuNgay)
            THROW 55006, N'Đã có mức giá bắt đầu từ ngày này hoặc muộn hơn; không chèn vào giữa lịch sử giá.', 1;

        -- (d) Đóng mức giá đang phủ ngày @TuNgay (nếu có): kết thúc đúng tại @TuNgay.
        UPDATE dbo.BANG_GIA_PHONG
        SET den_ngay = @TuNgay, ma_nv_cap_nhat = @MaNhanVien, luc_cap_nhat = @Bay
        WHERE ma_hang = @MaHang AND loai_dem = @LoaiDem
          AND tu_ngay < @TuNgay
          AND (den_ngay IS NULL OR den_ngay > @TuNgay);

        -- (e) Mở mức giá mới, còn hiệu lực đến khi có mức sau thay thế.
        INSERT dbo.BANG_GIA_PHONG (ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
        VALUES (@MaHang, @LoaiDem, @TuNgay, NULL, @DonGia, @MaNhanVien, @Bay);
        SET @MaGiaMoi = CONVERT(int, SCOPE_IDENTITY());   -- mã IDENTITY vừa sinh trong phạm vi này

        COMMIT TRANSACTION;
        SELECT @MaGiaMoi AS ma_gia_moi;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- TV1 | trg_TV1_PhanHoiSauTraPhong | Chỉ cho phép phản hồi sau khi trả phòng. [TRIGGER-trg_TV1_PhanHoiSauTraPhong]
CREATE OR ALTER TRIGGER dbo.trg_TV1_PhanHoiSauTraPhong
ON dbo.PHAN_HOI
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1 FROM inserted AS i
        WHERE i.ma_don IS NOT NULL
          AND NOT EXISTS (
              SELECT 1 FROM dbo.DON_DAT_PHONG AS d
              WHERE d.ma_don = i.ma_don AND d.trang_thai = 'DA_TRA'
          )
    )
        THROW 51001, N'Chỉ được gửi phản hồi theo đơn đã trả phòng.', 1;

    IF EXISTS (
        SELECT 1 FROM inserted AS i
        WHERE i.ma_luot IS NOT NULL
          AND (
              NOT EXISTS (
                  SELECT 1 FROM dbo.DON_DAT_PHONG AS d
                  WHERE d.ma_luot = i.ma_luot AND d.trang_thai = 'DA_TRA'
              )
              OR EXISTS (
                  SELECT 1 FROM dbo.DON_DAT_PHONG AS d
                  WHERE d.ma_luot = i.ma_luot
                    AND (d.trang_thai IS NULL OR d.trang_thai NOT IN ('DA_TRA', 'DA_HUY', 'NO_SHOW'))
              )
          )
    )
        THROW 51002,
              N'Chỉ được gửi phản hồi theo lượt đã hoàn tất và có ít nhất một đơn đã trả phòng.', 1;
END;
GO

-- TV2 | TR_TV2_DON_DAT_PHONG_audit_trang_thai | Ghi nhật ký khi trạng thái đơn thực sự thay đổi. [TRIGGER-TR_TV2_DON_DAT_PHONG_audit_trang_thai]
CREATE OR ALTER TRIGGER dbo.TR_TV2_DON_DAT_PHONG_audit_trang_thai
ON dbo.DON_DAT_PHONG
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(trang_thai) RETURN;

    DECLARE @ThoiDiem datetime2(0) =
        CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @Login sysname = ORIGINAL_LOGIN();

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, hanh_dong, doi_tuong, khoa_ban_ghi,
         truoc_thay_doi, sau_thay_doi)
    SELECT @ThoiDiem, @Login, 'DOI_TRANG_THAI', N'dbo.DON_DAT_PHONG', CONVERT(nvarchar(11), i.ma_don),
           CONCAT(N'{"trang_thai":"', STRING_ESCAPE(d.trang_thai, 'json'), N'"}'),
           CONCAT(N'{"trang_thai":"', STRING_ESCAPE(i.trang_thai, 'json'), N'"}')
    FROM inserted AS i
    JOIN deleted AS d ON d.ma_don = i.ma_don
    WHERE i.trang_thai <> d.trang_thai;
END;
GO

-- TV4 | TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot | Chặn sửa dòng tiền của hóa đơn phòng đã chốt. [TRIGGER-TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot]
CREATE OR ALTER TRIGGER dbo.TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot
ON dbo.CHI_TIET_HOA_DON_PHONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT ma_hoa_don_phong FROM inserted UNION SELECT ma_hoa_don_phong FROM deleted) AS a
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = a.ma_hoa_don_phong
        WHERE h.luc_chot IS NOT NULL
    )
        THROW 54121, N'Hóa đơn phòng đã chốt: không thêm, sửa hoặc xóa dòng. Ghi điều chỉnh có duyệt (BR15, BR33).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.PHAT_SINH_CHANG AS ps ON ps.ma_phat_sinh = i.ma_phat_sinh
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        WHERE ps.ma_chang <> h.ma_chang OR ps.tinh_phi <> 1 OR ps.trang_thai <> 'DA_XAC_NHAN'
    )
        THROW 54122, N'Phí phát sinh phải đã xác nhận, có tính phí và thuộc đúng chặng của hóa đơn (BR13, BR14).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.XAC_NHAN_DON AS x ON x.ma_xac_nhan = i.ma_xac_nhan_goi
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
        WHERE x.ma_don <> c.ma_don
    )
        THROW 54123, N'Dòng tiền gói phải dùng bản xác nhận của chính đơn sở hữu chặng.', 1;
END;
GO

-- TV5 | TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc | Chặn khoảng giá trùng cho cùng hạng và loại đêm. [TRIGGER-TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc]
CREATE OR ALTER TRIGGER dbo.TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc
ON dbo.BANG_GIA_PHONG
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;   -- câu lệnh không đụng dòng nào

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS a                            -- dòng vừa thêm/sửa
        JOIN dbo.BANG_GIA_PHONG AS b                  -- so với mọi dòng trong bảng (đã gồm dòng mới)
          ON  b.ma_hang  = a.ma_hang
          AND b.loai_dem = a.loai_dem
          AND b.ma_gia  <> a.ma_gia                   -- không so dòng với chính nó
        WHERE a.tu_ngay < ISNULL(b.den_ngay, '9999-12-31')
          AND b.tu_ngay < ISNULL(a.den_ngay, '9999-12-31')
    )
        THROW 55101, N'Bảng giá bị chồng thời gian hiệu lực với một mức giá khác cùng hạng và loại đêm.', 1;
END;
GO

-- TV3 | v_TV3_PhieuDon | Tra phiếu dọn và phòng của phiếu bàn giao cha. [VIEW-v_TV3_PhieuDon]
CREATE OR ALTER VIEW dbo.v_TV3_PhieuDon AS
SELECT d.ma_phieu_vh,d.ma_nv_phu_trach,d.trang_thai,d.luc_lap,p.ma_phong,p.so_phong
FROM dbo.VAN_HANH_PHONG d JOIN dbo.VAN_HANH_PHONG bg ON bg.ma_phieu_vh=d.ma_phieu_ban_giao
JOIN dbo.PHONG p ON p.ma_phong=bg.ma_phong WHERE d.loai_phieu='DON';
GO

-- TV3 | fn_TV3_SuCoPhong | Liệt kê các sự cố ghi nhận cho một phòng. [FUNCTION-fn_TV3_SuCoPhong]
CREATE OR ALTER FUNCTION dbo.fn_TV3_SuCoPhong(@MaPhong int)
RETURNS TABLE AS RETURN
(SELECT ma_su_co,thoi_diem_ghi_nhan,mo_ta,trang_thai FROM dbo.SU_CO_PHONG WHERE ma_phong=@MaPhong);
GO

-- TV3 | usp_TV3_LichSuSuCo | Kiểm mã phòng rồi trả lịch sử sự cố. [PROCEDURE-usp_TV3_LichSuSuCo]
CREATE OR ALTER PROCEDURE dbo.usp_TV3_LichSuSuCo @MaPhong int AS
BEGIN
 IF NOT EXISTS(SELECT 1 FROM dbo.PHONG WHERE ma_phong=@MaPhong) THROW 53030,N'Phòng không tồn tại.',1;
 SELECT * FROM dbo.fn_TV3_SuCoPhong(@MaPhong) ORDER BY thoi_diem_ghi_nhan,ma_su_co;
END;
GO

-- TV3 | tr_TV3_AuditSuCo | Ghi một dòng audit cho mỗi sự cố thực sự đổi trạng thái. [TRIGGER-tr_TV3_AuditSuCo]
CREATE OR ALTER TRIGGER dbo.tr_TV3_AuditSuCo ON dbo.SU_CO_PHONG AFTER UPDATE AS
BEGIN
 SET NOCOUNT ON;
 INSERT dbo.NHAT_KY_KIEM_TOAN(thoi_diem,tai_khoan_thuc_hien,hanh_dong,doi_tuong,khoa_ban_ghi,truoc_thay_doi,sau_thay_doi)
 SELECT SYSDATETIME(),ORIGINAL_LOGIN(),'DOI_TRANG_THAI',N'dbo.SU_CO_PHONG',i.ma_su_co,d.trang_thai,i.trang_thai
 FROM inserted i JOIN deleted d ON d.ma_su_co=i.ma_su_co WHERE i.trang_thai<>d.trang_thai;
END;
GO

CREATE ROLE vd_buong_phong;
GRANT SELECT ON dbo.v_TV2_BuongPhong_PhongDangO TO vd_buong_phong;
DENY SELECT ON dbo.KHACH_HANG TO vd_buong_phong;
CREATE USER vd_kiem_tra WITHOUT LOGIN;
ALTER ROLE vd_buong_phong ADD MEMBER vd_kiem_tra;
CREATE ROLE vd_thu_ngan;
GRANT SELECT ON dbo.v_TV4_BangKeHoaDonPhong TO vd_thu_ngan;
CREATE ROLE vd_van_hanh;
GRANT SELECT ON dbo.v_TV3_PhieuDon TO vd_van_hanh;
GO

-- TV1 | Q01 (gốc Q01b) | Tra giá tham khảo theo đêm hoặc gói. [Q01-TV1-Q01b]
-- CHUNG Q01 | TV1 Q01b
GO

-- Q01b (UC01, BR40): Giá tham khảo theo đêm/gói? Một dòng mỗi phương án giá.
DECLARE @MaHang int = 2, @NgayDen date = '20261218', @NgayDi date = '20261220';
DECLARE @MocLuc datetime2(7) = '2026-12-08T10:00:00';
;WITH Moc AS (
    SELECT @MocLuc AS luc
), LichChan(ma_phong,tu_ngay,den_ngay) AS (
    SELECT d.ma_phong_du_kien,d.ngay_den,d.ngay_di
    FROM dbo.DON_DAT_PHONG d CROSS JOIN Moc m
    WHERE d.trang_thai='DA_XAC_NHAN'
      AND NOT EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU c
                      WHERE c.ma_don=d.ma_don AND c.gio_vao_thuc_te<=m.luc)
    UNION ALL
    SELECT g.ma_phong,g.ngay_den_giu,g.ngay_di_giu
    FROM dbo.LUOT_GIU_PHONG g CROSS JOIN Moc m
    WHERE g.luc_giu<=m.luc AND m.luc<g.luc_het_han
      AND (g.luc_ket_thuc IS NULL OR m.luc<g.luc_ket_thuc)
    UNION ALL
    SELECT COALESCE(bg.ma_phong_dich,c.ma_phong),COALESCE(bg.ngay_doi_lich,c.tu_dem),c.den_dem
    FROM dbo.CHANG_LUU_TRU c JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don
    CROSS JOIN Moc m
    OUTER APPLY (
        SELECT TOP (1) v.ma_phong_dich,v.ngay_doi_lich
        FROM dbo.VAN_HANH_PHONG v
        WHERE d.hinh_thuc_tinh_gia='THEO_GOI' AND v.loai_ban_giao='CHUYEN_PHONG'
          AND v.ma_chang=c.ma_chang AND v.ma_chang_dich=c.ma_chang AND v.luc_ban_giao<=m.luc
        ORDER BY v.lan_ban_giao DESC,v.luc_ban_giao DESC,v.ma_phieu_vh DESC
    ) bg
    WHERE c.trang_thai='DANG_SU_DUNG' AND c.gio_vao_thuc_te<=m.luc
      AND COALESCE(bg.ngay_doi_lich,c.tu_dem)<c.den_dem
    UNION ALL
    SELECT COALESCE(v.ma_phong,s.ma_phong),v.tu_ngay,v.den_ngay
    FROM dbo.VAN_HANH_PHONG v LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=v.ma_su_co
    CROSS JOIN Moc m
    WHERE v.loai_phieu='BT' AND v.trang_thai='CHAN_LICH' AND v.luc_lap<=m.luc
), HangTrong AS (
    SELECT h.ma_hang,h.ten_hang,COUNT(*) AS so_phong_trong
    FROM dbo.HANG_PHONG h JOIN dbo.PHONG p ON p.ma_hang=h.ma_hang
    WHERE @NgayDen<@NgayDi AND h.ma_hang=@MaHang AND h.trang_thai='MO_BAN'
      AND p.trang_thai_kinh_doanh='DANG_KINH_DOANH'
      AND NOT EXISTS (SELECT 1 FROM LichChan l WHERE l.ma_phong=p.ma_phong
                      AND l.tu_ngay<@NgayDi AND @NgayDen<l.den_ngay)
    GROUP BY h.ma_hang,h.ten_hang
), Ky AS (
    SELECT DATEDIFF(day,@NgayDen,@NgayDi) AS so_dem,COUNT(*) AS so_dem_le
    FROM dbo.LICH_NGAY_LE WHERE ngay_le>=@NgayDen AND ngay_le<@NgayDi
), LoaiGia AS (
    SELECT so_dem,so_dem_le,so_dem-so_dem_le AS so_dem_thuong,
           CASE WHEN so_dem_le>=so_dem-so_dem_le THEN 'LE' ELSE 'THUONG' END AS loai_gia,
           CONVERT(bit,CASE WHEN so_dem_le=so_dem-so_dem_le THEN 1 ELSE 0 END) AS tang_dich_vu_br40
    FROM Ky
)
SELECT h.ten_hang,h.so_phong_trong,'THEO_DEM' AS hinh_thuc,
       k.so_dem,k.so_dem_le,k.so_dem_thuong,k.loai_gia,
       bg.don_gia AS don_gia_dem_tham_khao,k.so_dem*bg.don_gia AS tong_gia_tham_khao,
       k.tang_dich_vu_br40,CAST(NULL AS int) AS ma_goi,
       CAST(NULL AS nvarchar(150)) AS ten_goi,CAST(NULL AS nvarchar(max)) AS dich_vu_kem
FROM HangTrong h CROSS JOIN LoaiGia k
OUTER APPLY (
    SELECT TOP (1) g.don_gia FROM dbo.BANG_GIA_PHONG g
    WHERE g.ma_hang=h.ma_hang AND g.loai_dem=k.loai_gia
      AND g.tu_ngay<=@NgayDen AND (g.den_ngay IS NULL OR @NgayDen<g.den_ngay)
    ORDER BY g.tu_ngay DESC
) bg
UNION ALL
SELECT h.ten_hang,h.so_phong_trong,'THEO_GOI',
       k.so_dem,k.so_dem_le,k.so_dem_thuong,NULL,
       NULL,g.gia_goi,NULL,g.ma_goi,g.ten_goi,dv.dich_vu_kem
FROM HangTrong h CROSS JOIN LoaiGia k
JOIN dbo.GOI_LUU_TRU g ON g.ma_hang=h.ma_hang AND g.trang_thai_mo_ban='MO_BAN'
    AND (g.so_dem_co_dinh IS NULL OR g.so_dem_co_dinh=k.so_dem)
OUTER APPLY (
    SELECT STRING_AGG(CONVERT(nvarchar(max),CONCAT(d.ten_dich_vu,
               CASE WHEN c.so_luong_kem IS NOT NULL THEN CONCAT(N' × ',c.so_luong_kem) END)),N', ')
           WITHIN GROUP (ORDER BY d.ma_dich_vu) AS dich_vu_kem
    FROM dbo.CHI_TIET_GOI c JOIN dbo.DICH_VU d ON d.ma_dich_vu=c.ma_dich_vu
    WHERE c.ma_goi=g.ma_goi
) dv
ORDER BY hinh_thuc,ma_goi;

-- TV1 | Đối chứng Q01 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q01]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q1',1;
GO

-- TV1 | Q02 (gốc Q02) | Xem lịch sử đơn và cọc của khách. [Q02-TV1-Q02]
-- CHUNG Q02 | TV1 Q02
GO

-- Q02 (UC03, BR18/34): Lịch sử đơn và cọc thực nhận? Một dòng mỗi đơn.
DECLARE @MaKhachDemo int = 2;
;WITH DonCuaKhach AS (
    SELECT l.ma_luot, d.ma_don, d.ma_hang, d.ngay_den, d.ngay_di,
           d.trang_thai AS trang_thai_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), CocTheoDon AS (
    SELECT c.ma_don, COUNT(*) AS so_khoan_coc,
           SUM(c.so_tien_nhan) AS tong_coc_da_nhan
    FROM dbo.KHOAN_COC AS c
    JOIN DonCuaKhach AS d ON d.ma_don = c.ma_don
    GROUP BY c.ma_don
)
SELECT d.ma_luot, d.ma_don, h.ten_hang, d.ngay_den, d.ngay_di, d.trang_thai_don,
       COALESCE(c.so_khoan_coc, 0) AS so_khoan_coc,
       COALESCE(c.tong_coc_da_nhan, 0) AS tong_coc_da_nhan
FROM DonCuaKhach AS d
JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
LEFT JOIN CocTheoDon AS c ON c.ma_don = d.ma_don
ORDER BY d.ngay_den DESC, d.ma_don DESC;

-- TV1 | Đối chứng Q02 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q02]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q2',1;
GO

-- TV1 | Q03 (gốc Q03) | Đối chiếu yêu cầu đổi và phương án. [Q03-TV1-Q03]
-- CHUNG Q03 | TV1 Q03
GO

-- Q03 (UC21/24): Yêu cầu đổi và phương án? Giữ yêu cầu chưa có phương án, phương án trực tiếp.
DECLARE @MaKhachDemo int = 2;
;WITH DonCuaKhach AS (
    SELECT d.ma_don
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo
), YeuCau AS (
    SELECT y.ma_don, y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao
    FROM dbo.YEU_CAU_THAY_DOI AS y
    JOIN DonCuaKhach AS d ON d.ma_don = y.ma_don
), PhuongAn AS (
    SELECT p.ma_don, p.ma_yeu_cau_doi, p.ma_phuong_an,
           p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
           p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
    FROM dbo.v_VD_PhuongAnTheoDon AS p
    JOIN DonCuaKhach AS d ON d.ma_don = p.ma_don
)
SELECT COALESCE(y.ma_don, p.ma_don) AS ma_don,
       y.ma_yeu_cau_doi, y.loai_yeu_cau, y.trang_thai_yc, y.thoi_diem_tao,
       p.ma_phuong_an, p.tu_ngay_de_xuat, p.den_ngay_de_xuat, p.tong_gia_de_xuat,
       p.ket_qua_phan_hoi, p.luc_phan_hoi, p.ket_qua_ap_dung, p.luc_xu_ly
FROM YeuCau AS y
FULL OUTER JOIN PhuongAn AS p
    ON p.ma_yeu_cau_doi = y.ma_yeu_cau_doi AND p.ma_don = y.ma_don
WHERE y.ma_yeu_cau_doi IS NOT NULL OR p.ma_yeu_cau_doi IS NULL
ORDER BY ma_don, y.ma_yeu_cau_doi, p.ma_phuong_an;

-- TV1 | Đối chứng Q03 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q03]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q3',1;
GO

-- TV1 | Q04 (gốc Q04) | Ước tính tiền hoàn khi hủy đơn. [Q04-TV1-Q04]
-- CHUNG Q04 | TV1 Q04
GO

-- Q04 (UC04, BR24/25/38): Xem trước hủy và hoàn cọc. Không thực hiện hủy/hoàn.
DECLARE @MaKhachDemo int = 2, @MaDon int = 2, @LucHuy datetime2(7) = '2026-12-19T14:00:00';
;WITH DonCuaKhach AS (
    SELECT d.ma_don, d.trang_thai, d.loai_ky_ap_dung,
           d.moc_hoan_du_gio, d.moc_hoan_mot_phan_gio,
           d.ty_le_hoan_tu_moc_du, d.ty_le_hoan_tu_moc_mot_phan, d.ty_le_hoan_duoi_moc
    FROM dbo.KHACH_HANG AS k
    JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_khach = k.ma_khach
    JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
    WHERE k.trang_thai = 'HOAT_DONG' AND k.ma_khach = @MaKhachDemo AND d.ma_don = @MaDon
), DoiChieu AS (
    SELECT d.*, x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao,
           CONVERT(bit, CASE
               WHEN @LucHuy IS NOT NULL
                AND d.trang_thai IN ('CHO_XEP', 'CHO_KHACH_XAC_NHAN',
                                     'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN')
                AND NOT EXISTS (
                    SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                    WHERE c.ma_don = d.ma_don AND c.gio_vao_thuc_te <= @LucHuy
                ) THEN 1 ELSE 0
           END) AS co_the_huy,
           cc.tong_coc_da_nhan, cc.tien_da_hoan, cc.tong_coc_da_xu_ly
    FROM DonCuaKhach AS d
    OUTER APPLY (
        SELECT TOP (1) x.ma_xac_nhan, x.lan_xac_nhan, x.gio_check_in_thong_bao
        FROM dbo.XAC_NHAN_DON AS x
        WHERE x.ma_don = d.ma_don AND x.luc_xac_nhan <= @LucHuy
        ORDER BY x.lan_xac_nhan DESC
    ) AS x
    CROSS APPLY (
        SELECT COALESCE(SUM(kc.so_tien_nhan), 0) AS tong_coc_da_nhan,
               COALESCE(SUM(xl.tien_da_hoan), 0) AS tien_da_hoan,
               COALESCE(SUM(xl.tong_da_xu_ly), 0) AS tong_coc_da_xu_ly
        FROM dbo.KHOAN_COC AS kc
        CROSS APPLY (
            SELECT SUM(CASE WHEN y.loai_xu_ly = 'HOAN' THEN y.so_tien ELSE 0 END) AS tien_da_hoan,
                   SUM(y.so_tien) AS tong_da_xu_ly
            FROM dbo.XU_LY_COC AS y
            WHERE y.ma_coc = kc.ma_coc AND y.luc_xu_ly <= @LucHuy
        ) AS xl
        WHERE kc.ma_don = d.ma_don AND kc.luc_nhan <= @LucHuy
    ) AS cc
), TyLe AS (
    SELECT d.*,
           CASE
               WHEN co_the_huy = 0 OR ma_xac_nhan IS NULL THEN NULL
               WHEN loai_ky_ap_dung = 'LE' THEN ty_le_hoan_duoi_moc
               WHEN loai_ky_ap_dung = 'THUONG'
                AND moc_hoan_du_gio IS NOT NULL AND moc_hoan_mot_phan_gio IS NOT NULL
               THEN CASE
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_du_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_du
                   WHEN @LucHuy <= DATEADD(hour, -moc_hoan_mot_phan_gio, gio_check_in_thong_bao)
                       THEN ty_le_hoan_tu_moc_mot_phan
                   ELSE ty_le_hoan_duoi_moc
               END
           END AS ty_le_hoan
    FROM DoiChieu AS d
)
SELECT t.ma_don, t.trang_thai, t.co_the_huy, t.loai_ky_ap_dung,
       t.ma_xac_nhan, t.lan_xac_nhan, t.gio_check_in_thong_bao,
       t.tong_coc_da_nhan, t.tien_da_hoan, t.tong_coc_da_xu_ly, t.ty_le_hoan,
       CASE
           WHEN t.co_the_huy = 0 THEN NULL
           WHEN t.trang_thai <> 'DA_XAC_NHAN' AND t.tong_coc_da_nhan = 0 THEN 0
           WHEN t.ty_le_hoan IS NULL THEN NULL
           ELSE dbo.fn_TV1_TinhTienHoanThem(t.tong_coc_da_nhan,t.tien_da_hoan,t.tong_coc_da_xu_ly,t.ty_le_hoan) END AS tien_hoan_them_du_kien
FROM TyLe AS t;

-- TV1 | Đối chứng Q04 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q04]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q4',1;
GO

-- TV2 | Q05 (gốc Q01) | Liệt kê các đơn đến cần xếp phòng. [Q05-TV2-Q01]
-- CHUNG Q05 | TV2 Q01
GO

-- Q01 · Hôm nay cần xếp những đơn nào, của khách nào, cần hạng gì và ở mấy đêm?
-- Tham số thử @Ngay = 2026-12-22
-- Mỗi dòng: Một đơn chờ xếp có ngày đến trong ngày xem.
-- Kỹ thuật: INNER JOIN đơn, lượt, khách và hạng. Không dùng ngày tạo vì bảng đơn không có cột đó.
DECLARE @Ngay date = '2026-12-22';

SELECT d.ma_don, k.ho_ten, h.ten_hang, d.ngay_den, d.ngay_di,
       DATEDIFF(day, d.ngay_den, d.ngay_di) AS so_dem
FROM dbo.DON_DAT_PHONG AS d
INNER JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
INNER JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
INNER JOIN dbo.HANG_PHONG AS h ON h.ma_hang = d.ma_hang
WHERE d.trang_thai = 'CHO_XEP' AND d.ngay_den = @Ngay
ORDER BY d.ngay_den, d.ma_don;

-- TV2 | Đối chứng Q05 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q05]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q5',1;
GO

-- TV2 | Q06 (gốc Q02) | Tìm phòng đúng hạng còn trống suốt kỳ tại mốc xem. [Q06-TV2-Q02]
-- CHUNG Q06 | TV2 Q02
GO

DECLARE @Moc datetime2(0)='2026-12-08T10:00:00'; SELECT * FROM dbo.ufn_TV2_PhongTrongTheoKy(2,'20261220','20261222',@Moc,NULL) ORDER BY so_phong,ma_phong;
-- TV2 | Đối chứng Q06 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q06]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q6',1;
GO

-- TV2 | Q07 (gốc Q03) | Liệt kê lượt giữ sắp hết hạn. [Q07-TV2-Q03]
-- CHUNG Q07 | TV2 Q03
GO

-- Q03 · Lượt giữ nào hết hạn trong 10 phút tới và ai phụ trách?
-- Tham số thử @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một lượt giữ còn hiệu lực, hết hạn trong (mốc, mốc + 10 phút].
-- Kỹ thuật: Lọc hạn giữ tính sẵn và INNER JOIN lễ tân.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';

SELECT g.ma_giu, g.ma_don, p.so_phong, g.luc_het_han, g.ma_le_tan,
       n.ho_ten AS ten_le_tan, DATEDIFF(second, @Moc, g.luc_het_han) AS giay_con_lai
FROM dbo.LUOT_GIU_PHONG AS g
JOIN dbo.NHAN_VIEN AS n ON n.ma_nhan_vien = g.ma_le_tan
JOIN dbo.PHONG AS p ON p.ma_phong = g.ma_phong
WHERE g.luc_giu <= @Moc AND @Moc < g.luc_het_han
  AND (g.luc_ket_thuc IS NULL OR @Moc < g.luc_ket_thuc)
  AND g.luc_het_han <= DATEADD(minute, 10, @Moc)
ORDER BY g.luc_het_han, g.ma_giu;

-- TV2 | Đối chứng Q07 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q07]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q7',1;
GO

-- TV2 | Q08 (gốc Q04) | Tìm đơn chờ xác nhận thiếu lượt giữ hiệu lực. [Q08-TV2-Q04]
-- CHUNG Q08 | TV2 Q04
GO

-- Q04 · Đơn chờ khách xác nhận nào không còn lượt giữ hiệu lực?
-- Tham số thử @Moc = 2026-12-04 20:00
-- Mỗi dòng: Một đơn chờ khách, kể cả đơn chưa có lượt giữ nào.
-- Kỹ thuật: NOT EXISTS cho lượt giữ hiệu lực; EXISTS riêng để phân biệt từng có giữ.
DECLARE @Moc datetime2(0) = '2026-12-04T20:00:00';

SELECT d.ma_don, k.ho_ten, d.ngay_den,
       CASE WHEN EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG AS g WHERE g.ma_don = d.ma_don AND g.luc_giu <= @Moc)
            THEN N'Đã có lượt giữ, hiện hết hiệu lực' ELSE N'Chưa từng giữ tại mốc xem' END AS ghi_nhan
FROM dbo.DON_DAT_PHONG AS d
JOIN dbo.LUOT_LUU_TRU AS l ON l.ma_luot = d.ma_luot
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
WHERE d.trang_thai = 'CHO_KHACH_XAC_NHAN'
  AND NOT EXISTS
  (
      SELECT 1 FROM dbo.LUOT_GIU_PHONG AS g
      WHERE g.ma_don = d.ma_don AND g.luc_giu <= @Moc AND @Moc < g.luc_het_han
        AND (g.luc_ket_thuc IS NULL OR @Moc < g.luc_ket_thuc)
  )
ORDER BY d.ngay_den, d.ma_don;

-- TV2 | Đối chứng Q08 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q08]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q8',1;
GO

-- TV3 | Q09 (gốc Q03) | Tra phiếu dọn theo phòng. [Q09-TV3-Q03]
-- CHUNG Q09 | TV3 Q03
GO

SELECT * FROM dbo.v_TV3_PhieuDon ORDER BY so_phong,luc_lap,ma_phieu_vh;
-- TV3 | Đối chứng Q09 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q09]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q9',1;
GO

-- TV3 | Q10 (gốc Q04) | Tra lịch sử sự cố từng phòng. [Q10-TV3-Q04]
-- CHUNG Q10 | TV3 Q04
GO

SELECT p.so_phong,s.* FROM dbo.PHONG p CROSS APPLY dbo.fn_TV3_SuCoPhong(p.ma_phong) s ORDER BY s.thoi_diem_ghi_nhan,s.ma_su_co;
-- TV3 | Đối chứng Q10 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q10]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q10',1;
GO

-- TV3 | Q11 (gốc Q09) | Tìm phòng chưa từng có sự cố. [Q11-TV3-Q09]
-- CHUNG Q11 | TV3 Q09
GO

SELECT so_phong FROM dbo.PHONG p WHERE NOT EXISTS(SELECT 1 FROM dbo.SU_CO_PHONG s WHERE s.ma_phong=p.ma_phong) ORDER BY so_phong;
-- TV3 | Đối chứng Q11 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q11]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q11',1;
GO

-- TV3 | Q12 (gốc Q11) | Đếm phiếu được giao cho từng nhân viên. [Q12-TV3-Q11]
-- CHUNG Q12 | TV3 Q11
GO

SELECT n.ma_nhan_vien,n.ho_ten,COUNT(v.ma_phieu_vh) AS so_phieu FROM dbo.NHAN_VIEN n LEFT JOIN dbo.VAN_HANH_PHONG v ON v.ma_nv_phu_trach=n.ma_nhan_vien GROUP BY n.ma_nhan_vien,n.ho_ten ORDER BY so_phieu DESC,n.ma_nhan_vien;
-- TV3 | Đối chứng Q12 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q12]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q12',1;
GO

-- TV4 | Q13 (gốc Q13) | Đối chiếu hóa đơn và số phải thu của lượt. [Q13-TV4-Q13]
-- CHUNG Q13 | TV4 Q13
GO

-- Q13 · Lượt này có những hóa đơn phòng nào, mỗi hóa đơn đã cấn bao nhiêu cọc, đã thu bao nhiêu và còn phải thu bao nhiêu?
-- Tham số thử @MaLuot = 4 (lượt đã quyết toán có điều chỉnh, cấn cọc và thu thêm).
-- Mỗi dòng: Một hóa đơn phòng của lượt. UC14.
-- Kỹ thuật: INNER JOIN 6 bảng; CTE tổng hợp từng nguồn tiền theo hóa đơn rồi LEFT JOIN để không nhân dòng;
-- điều chỉnh chỉ cộng DA_DUYET (BR33).
DECLARE @MaLuot int = 1;

WITH TienDong AS
(
    SELECT ma_hoa_don_phong, SUM(ROUND(so_luong * don_gia, 0)) AS tien_dong
    FROM dbo.CHI_TIET_HOA_DON_PHONG
    GROUP BY ma_hoa_don_phong
),
DieuChinh AS
(
    SELECT ma_hoa_don_phong, SUM(so_tien_dieu_chinh) AS dieu_chinh_duyet
    FROM dbo.DIEU_CHINH_HOA_DON
    WHERE trang_thai = 'DA_DUYET'
    GROUP BY ma_hoa_don_phong
),
CanCoc AS
(
    SELECT ma_hoa_don_phong, SUM(so_tien) AS da_can_coc
    FROM dbo.XU_LY_COC
    WHERE loai_xu_ly = 'CAN_TRU'
    GROUP BY ma_hoa_don_phong
),
PhanBo AS
(
    SELECT ma_hoa_don_phong, SUM(so_tien_phan_bo) AS da_phan_bo
    FROM dbo.PHAN_BO_THU
    GROUP BY ma_hoa_don_phong
)
SELECT k.ho_ten, d.ma_don, p.so_phong, h.ma_hoa_don_phong, h.trang_thai AS trang_thai_hoa_don,
       CONVERT(decimal(19,0), COALESCE(td.tien_dong, 0)) AS tien_dong,
       CONVERT(decimal(19,0), COALESCE(dc.dieu_chinh_duyet, 0)) AS dieu_chinh_duyet,
       CONVERT(decimal(19,0), COALESCE(cc.da_can_coc, 0)) AS da_can_coc,
       CONVERT(decimal(19,0), COALESCE(pb.da_phan_bo, 0)) AS da_thu,
       CONVERT(decimal(19,0), COALESCE(td.tien_dong, 0) + COALESCE(dc.dieu_chinh_duyet, 0)
                            - COALESCE(cc.da_can_coc, 0) - COALESCE(pb.da_phan_bo, 0)) AS con_phai_thu
FROM dbo.LUOT_LUU_TRU AS l
INNER JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
INNER JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
INNER JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
INNER JOIN dbo.PHONG AS p ON p.ma_phong = c.ma_phong
INNER JOIN dbo.HOA_DON_PHONG AS h ON h.ma_chang = c.ma_chang
LEFT JOIN TienDong AS td ON td.ma_hoa_don_phong = h.ma_hoa_don_phong
LEFT JOIN DieuChinh AS dc ON dc.ma_hoa_don_phong = h.ma_hoa_don_phong
LEFT JOIN CanCoc AS cc ON cc.ma_hoa_don_phong = h.ma_hoa_don_phong
LEFT JOIN PhanBo AS pb ON pb.ma_hoa_don_phong = h.ma_hoa_don_phong
WHERE l.ma_luot = @MaLuot
ORDER BY d.ma_don, h.ma_hoa_don_phong;

-- TV4 | Đối chứng Q13 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q13]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q13',1;
GO

-- TV4 | Q14 (gốc Q14) | Tìm hóa đơn cao hơn trung bình cùng lượt. [Q14-TV4-Q14]
-- CHUNG Q14 | TV4 Q14
GO

-- Q14 · Hóa đơn phòng đã chốt nào có tiền dòng cao hơn mức trung bình của các hóa đơn đã chốt trong cùng lượt?
-- Không cần tham số.
-- Mỗi dòng: Một hóa đơn vượt trung bình của lượt mình, kèm mức trung bình để so sánh.
-- Kỹ thuật: GROUP BY + HAVING so với truy vấn con TƯƠNG QUAN theo d.ma_luot của nhóm ngoài.
SELECT d.ma_luot, d.ma_don, h.ma_hoa_don_phong,
       CONVERT(decimal(19,0), SUM(ROUND(ct.so_luong * ct.don_gia, 0))) AS tien_dong,
       (
           SELECT CONVERT(decimal(19,0), AVG(t.tien))
           FROM
           (
               SELECT SUM(ROUND(ct2.so_luong * ct2.don_gia, 0)) AS tien
               FROM dbo.CHI_TIET_HOA_DON_PHONG AS ct2
               JOIN dbo.HOA_DON_PHONG AS h2 ON h2.ma_hoa_don_phong = ct2.ma_hoa_don_phong
               JOIN dbo.CHANG_LUU_TRU AS c2 ON c2.ma_chang = h2.ma_chang
               JOIN dbo.DON_DAT_PHONG AS d2 ON d2.ma_don = c2.ma_don
               WHERE d2.ma_luot = d.ma_luot AND h2.luc_chot IS NOT NULL
               GROUP BY h2.ma_hoa_don_phong
           ) AS t
       ) AS trung_binh_luot
FROM dbo.HOA_DON_PHONG AS h
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
JOIN dbo.CHI_TIET_HOA_DON_PHONG AS ct ON ct.ma_hoa_don_phong = h.ma_hoa_don_phong
WHERE h.luc_chot IS NOT NULL
GROUP BY d.ma_luot, d.ma_don, h.ma_hoa_don_phong
HAVING SUM(ROUND(ct.so_luong * ct.don_gia, 0)) >
(
    SELECT AVG(t.tien)
    FROM
    (
        SELECT SUM(ROUND(ct2.so_luong * ct2.don_gia, 0)) AS tien
        FROM dbo.CHI_TIET_HOA_DON_PHONG AS ct2
        JOIN dbo.HOA_DON_PHONG AS h2 ON h2.ma_hoa_don_phong = ct2.ma_hoa_don_phong
        JOIN dbo.CHANG_LUU_TRU AS c2 ON c2.ma_chang = h2.ma_chang
        JOIN dbo.DON_DAT_PHONG AS d2 ON d2.ma_don = c2.ma_don
        WHERE d2.ma_luot = d.ma_luot AND h2.luc_chot IS NOT NULL
        GROUP BY h2.ma_hoa_don_phong
    ) AS t
)
ORDER BY d.ma_luot, tien_dong DESC;

-- TV4 | Đối chứng Q14 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q14]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q14',1;
GO

-- TV4 | Q15 (gốc Q15) | Tính tiền thực thu lũy kế theo ngày. [Q15-TV4-Q15]
-- CHUNG Q15 | TV4 Q15
GO

-- Q15 · Mỗi ngày khách sạn thực nhận bao nhiêu tiền, hoàn bao nhiêu, và lũy kế thực thu đến ngày đó là bao nhiêu?
-- Tham số thử @TuNgay = 2026-11-01, @DenNgay = 2027-01-01 (khoảng nửa mở).
-- Mỗi dòng: Một ngày có dòng tiền. Cọc, trả trước và thu thêm tính đúng một lần theo lúc nhận (BR17);
-- cấn cọc, phân bổ và giữ cọc không phải tiền vào. Hoàn cọc là tiền ra.
-- Kỹ thuật: CTE + UNION ALL ba nguồn; window function SUM() OVER lũy kế và RANK() OVER theo tiền vào.
DECLARE @TuNgay date = '2026-11-01', @DenNgay date = '2027-01-01';

WITH DongTien AS
(
    SELECT CONVERT(date, luc_nhan) AS ngay, so_tien_nhan AS tien_vao, CONVERT(decimal(19,0), 0) AS tien_ra
    FROM dbo.KHOAN_COC
    WHERE luc_nhan >= @TuNgay AND luc_nhan < @DenNgay
    UNION ALL
    SELECT CONVERT(date, luc_thu), so_tien_thu, 0
    FROM dbo.KHOAN_THU
    WHERE luc_thu >= @TuNgay AND luc_thu < @DenNgay
    UNION ALL
    SELECT CONVERT(date, luc_xu_ly), 0, so_tien
    FROM dbo.XU_LY_COC
    WHERE loai_xu_ly = 'HOAN' AND luc_xu_ly >= @TuNgay AND luc_xu_ly < @DenNgay
),
TheoNgay AS
(
    SELECT ngay, SUM(tien_vao) AS tien_vao, SUM(tien_ra) AS tien_hoan
    FROM DongTien
    GROUP BY ngay
)
SELECT ngay,
       CONVERT(decimal(19,0), tien_vao) AS tien_vao,
       CONVERT(decimal(19,0), tien_hoan) AS tien_hoan,
       CONVERT(decimal(19,0), tien_vao - tien_hoan) AS thuc_thu_ngay,
       CONVERT(decimal(19,0), SUM(tien_vao - tien_hoan) OVER (ORDER BY ngay ROWS UNBOUNDED PRECEDING)) AS luy_ke_thuc_thu,
       RANK() OVER (ORDER BY tien_vao DESC) AS hang_theo_tien_vao
FROM TheoNgay
ORDER BY ngay;

-- TV4 | Đối chứng Q15 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q15]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q15',1;
GO

-- TV4 | Q16 (gốc Q16) | Tìm khoản cọc chưa xử lý hết trên đơn đã đóng. [Q16-TV4-Q16]
-- CHUNG Q16 | TV4 Q16
GO

-- Q16 · Đơn đã đóng nào còn tiền cọc chưa được hoàn, giữ lại hay cấn, và đơn nào chưa từng được xử lý cọc?
-- Không cần tham số.
-- Mỗi dòng: Một khoản cọc của đơn đã hủy, no-show hoặc trả phòng còn số dư lớn hơn 0. UC22, BR23.
-- Kỹ thuật: LEFT OUTER JOIN tổng hợp xử lý cọc; NOT EXISTS để đánh dấu khoản chưa có dòng xử lý nào.
SELECT d.ma_luot, d.ma_don, d.trang_thai AS trang_thai_don, d.thoi_diem_dong, d.ly_do_dong,
       k.ma_coc, k.so_tien_nhan,
       CONVERT(decimal(19,0), COALESCE(x.da_xu_ly, 0)) AS da_xu_ly,
       CONVERT(decimal(19,0), k.so_tien_nhan - COALESCE(x.da_xu_ly, 0)) AS con_chua_xu_ly,
       CASE WHEN NOT EXISTS (SELECT 1 FROM dbo.XU_LY_COC AS x2 WHERE x2.ma_coc = k.ma_coc)
            THEN N'Chưa xử lý lần nào' ELSE N'Đã xử lý một phần' END AS tinh_trang
FROM dbo.KHOAN_COC AS k
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = k.ma_don
LEFT OUTER JOIN
(
    SELECT ma_coc, SUM(so_tien) AS da_xu_ly
    FROM dbo.XU_LY_COC
    GROUP BY ma_coc
) AS x ON x.ma_coc = k.ma_coc
WHERE d.trang_thai IN ('DA_HUY', 'NO_SHOW', 'DA_TRA')
  AND k.so_tien_nhan > COALESCE(x.da_xu_ly, 0)
ORDER BY d.thoi_diem_dong, k.ma_coc;

-- TV4 | Đối chứng Q16 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q16]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q16',1;
GO

-- TV5 | Q17 (gốc Q01) | Đếm phòng đang kinh doanh và ngừng kinh doanh theo hạng. [Q17-TV5-Q01]
-- CHUNG Q17 | TV5 Q01
GO

/* Q01 · Mỗi hạng phòng đang có bao nhiêu phòng kinh doanh và bao nhiêu phòng ngừng?
   Kỹ thuật: LEFT JOIN (hạng chưa có phòng vẫn hiện với số 0), đếm có điều kiện bằng SUM(CASE).
   Vì sao COUNT(p.ma_phong) chứ không COUNT(*)? Với LEFT JOIN, hạng không có phòng vẫn sinh
   1 dòng với p.* = NULL; COUNT(*) sẽ đếm thành 1, còn COUNT(cột) bỏ qua NULL → 0.            */
SELECT h.ma_hang, h.ten_hang, h.trang_thai AS trang_thai_ban,
       COUNT(p.ma_phong) AS tong_phong,
       SUM(CASE WHEN p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'  THEN 1 ELSE 0 END) AS dang_kinh_doanh,
       SUM(CASE WHEN p.trang_thai_kinh_doanh = 'NGUNG_KINH_DOANH' THEN 1 ELSE 0 END) AS ngung_kinh_doanh
FROM dbo.HANG_PHONG AS h
LEFT JOIN dbo.PHONG AS p ON p.ma_hang = h.ma_hang
GROUP BY h.ma_hang, h.ten_hang, h.trang_thai
ORDER BY h.ma_hang;

-- TV5 | Đối chứng Q17 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q17]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q17',1;
GO

-- TV5 | Q18 (gốc Q05) | Gom ngày lễ liên tiếp bằng đệ quy. [Q18-TV5-Q05]
-- CHUNG Q18 | TV5 Q05
GO

/* Q05 · Gom các ngày lễ LIÊN TIẾP thành từng dịp: dịp bắt đầu ngày nào, kết thúc ngày nào, dài mấy ngày?
   (Quản lý cần biết để đặt mức cọc 100% cho cả dịp — BR22.)
   Kỹ thuật: CTE ĐỆ QUY.
     - Phần neo (anchor): ngày lễ là NGÀY ĐẦU dịp = hôm trước nó không phải ngày lễ.
     - Phần đệ quy: từ ngày hiện tại, nối sang ngày hôm sau NẾU hôm sau cũng là ngày lễ.
     - Lặp đến khi không nối được nữa. Mỗi dòng mang theo ngay_bat_dau của dịp.              */
WITH Dip AS
(
    SELECT l.ngay_le AS ngay_bat_dau, l.ngay_le AS ngay_hien_tai, 1 AS so_ngay
    FROM dbo.LICH_NGAY_LE AS l
    WHERE NOT EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE AS t WHERE t.ngay_le = DATEADD(day, -1, l.ngay_le))
    UNION ALL
    SELECT d.ngay_bat_dau, n.ngay_le, d.so_ngay + 1
    FROM Dip AS d
    JOIN dbo.LICH_NGAY_LE AS n ON n.ngay_le = DATEADD(day, 1, d.ngay_hien_tai)
)
SELECT ngay_bat_dau,
       MAX(ngay_hien_tai) AS ngay_ket_thuc,
       MAX(so_ngay)       AS so_ngay_le
FROM Dip
GROUP BY ngay_bat_dau
ORDER BY ngay_bat_dau
OPTION (MAXRECURSION 366);

-- TV5 | Đối chứng Q18 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q18]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q18',1;
GO

-- TV5 | Q19 (gốc Q12) | Tìm bộ phận đạt ngưỡng nhân sự. [Q19-TV5-Q12]
-- CHUNG Q19 | TV5 Q12
GO

/* Q12 · Bộ phận nào có từ @N nhân viên trở lên đang được phân công?
   Kỹ thuật: GROUP BY + HAVING. WHERE lọc TỪNG DÒNG trước khi nhóm; HAVING lọc NHÓM sau khi đếm.
   COUNT(DISTINCT) vì một người có thể có 2 vai trò trong cùng bộ phận.                          */
DECLARE @Luc datetime2(0) = '2026-12-05T10:00:00', @N int = 1;
SELECT bp.ma_bo_phan, bp.ten_bo_phan, COUNT(DISTINCT pc.ma_nhan_vien) AS so_nhan_vien
FROM dbo.BO_PHAN AS bp
JOIN dbo.PHAN_CONG_VAI_TRO AS pc ON pc.ma_bo_phan = bp.ma_bo_phan
JOIN dbo.NHAN_VIEN AS nv ON nv.ma_nhan_vien = pc.ma_nhan_vien AND nv.trang_thai = 'HOAT_DONG'
WHERE pc.tu_luc <= @Luc AND (pc.den_luc IS NULL OR @Luc < pc.den_luc)
GROUP BY bp.ma_bo_phan, bp.ten_bo_phan
HAVING COUNT(DISTINCT pc.ma_nhan_vien) >= @N;

-- TV5 | Đối chứng Q19 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q19]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q19',1;
GO

-- TV5 | Q20 (gốc Q20) | Tìm dịch vụ có trong mọi gói đang bán. [Q20-TV5-Q20]
-- CHUNG Q20 | TV5 Q20
GO

/* Q20 · Dịch vụ nào có mặt trong TẤT CẢ các gói lưu trú đang mở bán?
   (Dịch vụ "lõi" — ngừng cung cấp sẽ ảnh hưởng mọi gói.)
   Kỹ thuật: PHÉP CHIA quan hệ bằng 2 lớp NOT EXISTS. Đọc là:
     "chọn dịch vụ dv sao cho KHÔNG có gói mở bán g nào mà KHÔNG chứa dv".                     */
SELECT dv.ma_dich_vu, dv.ten_dich_vu
FROM dbo.DICH_VU AS dv
WHERE EXISTS (SELECT 1 FROM dbo.GOI_LUU_TRU WHERE trang_thai_mo_ban = 'MO_BAN')   -- tránh "đúng hiển nhiên" khi không có gói
  AND NOT EXISTS
  (
      SELECT 1 FROM dbo.GOI_LUU_TRU AS g
      WHERE g.trang_thai_mo_ban = 'MO_BAN'
        AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_GOI AS ct
                        WHERE ct.ma_goi = g.ma_goi AND ct.ma_dich_vu = dv.ma_dich_vu)
  )
ORDER BY dv.ma_dich_vu;

-- TV5 | Đối chứng Q20 | Kiểm truy vấn trả dòng minh họa trên fixture thử. [KT-Q20]
IF @@ROWCOUNT=0 AND EXISTS(SELECT 1 FROM #VanDap WHERE kiem_thu=1) THROW 53700,N'Fixture thiếu dòng minh họa cho Q20',1;
GO

IF (SELECT kiem_thu FROM #VanDap)=0 RETURN;
-- TV2 | Ca 3310 | Tạo phương án trực tiếp để so với phương án theo yêu cầu. [KT-3310]
DECLARE @p int;
INSERT dbo.PHUONG_AN_DOI_PHONG(ma_don_truc_tiep,ma_phong_de_xuat,tu_ngay_de_xuat,den_ngay_de_xuat,don_gia_dem_de_xuat,ma_nv_de_xuat,luc_de_xuat)
VALUES(3,1,'20261222','20261223',1350000,1,'20261208');
SET @p=SCOPE_IDENTITY();
IF NOT EXISTS(SELECT 1 FROM dbo.v_VD_PhuongAnTheoDon WHERE ma_phuong_an=@p AND ma_don=3)
 OR NOT EXISTS(SELECT 1 FROM dbo.v_VD_PhuongAnTheoDon WHERE ma_phuong_an=1 AND ma_don=2) THROW 53890,N'Sai đơn suy ra.',1;
-- TV2 | Ca 3316 | Từ chối phương án có cả hai nguồn. [KT-3316]
BEGIN TRY
 UPDATE dbo.PHUONG_AN_DOI_PHONG SET ma_don_truc_tiep=2 WHERE ma_phuong_an=1;
 THROW 53891,N'Lọt ca âm 547.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
-- TV2 | Ca 3320 | Từ chối phương án thiếu cả hai nguồn. [KT-3320]
BEGIN TRY
 UPDATE dbo.PHUONG_AN_DOI_PHONG SET ma_don_truc_tiep=NULL WHERE ma_phuong_an=@p;
 THROW 53891,N'Lọt ca âm 547.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
-- TV2 | Ca 3324 | Từ chối xác nhận sai đơn. [KT-3324]
BEGIN TRY
 UPDATE dbo.XAC_NHAN_DON SET ma_don=3 WHERE ma_xac_nhan=3;
 THROW 53891,N'Lọt ca âm 53802.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>53802 THROW; END CATCH;
-- TV2 | Ca 3328 | Hoàn tác cả lệnh đổi nguồn nhiều phương án khi có dòng đã khóa. [KT-3328]
BEGIN TRY
 UPDATE dbo.PHUONG_AN_DOI_PHONG SET ma_don_truc_tiep=4,ma_yeu_cau_doi=NULL WHERE ma_phuong_an IN(1,@p);
 THROW 53891,N'Lọt ca âm 53803.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>53803 THROW; END CATCH;
-- TV2 | Ca 3332 | Chặn chuyển đơn của yêu cầu đã có phương án. [KT-3332]
BEGIN TRY
 UPDATE dbo.YEU_CAU_THAY_DOI SET ma_don=3 WHERE ma_yeu_cau_doi=1;
 THROW 53891,N'Lọt ca âm 53804.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>53804 THROW; END CATCH;
-- TV2 | Ca 3336 | Giữ chứng từ xác nhận làm căn cứ khóa nguồn. [KT-3336]
BEGIN TRY
 DELETE dbo.XAC_NHAN_DON WHERE ma_xac_nhan=3;
 THROW 53891,N'Lọt ca âm 53801.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>53801 THROW; END CATCH;
-- TV2 | Ca 3340 | Từ chối người đóng khi chặng vẫn mở. [KT-3340]
BEGIN TRY
 UPDATE dbo.CHANG_LUU_TRU SET ma_nv_dong=1 WHERE ma_chang=3;
 THROW 53891,N'Lọt ca âm 547.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>547 THROW; END CATCH;
-- TV2 | Ca 3344 | Chặn chặng đang ở thứ hai của một đơn. [KT-3344]
BEGIN TRY
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo) SELECT ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo FROM dbo.CHANG_LUU_TRU WHERE ma_chang=3;
 THROW 53891,N'Lọt ca âm 2601.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>2601 THROW; END CATCH;
-- TV2 | Ca 3348 | Kiểm tra tính nguyên tử của cập nhật nhiều dòng. [KT-3348]
IF (SELECT ma_don_truc_tiep FROM dbo.PHUONG_AN_DOI_PHONG WHERE ma_phuong_an=@p)<>3 THROW 53892,N'Rollback nhiều dòng sai.',1;
-- TV2 | Ca 3349 | Đóng rồi hoàn tác để kiểm trạng thái tính của chặng. [KT-3349]
BEGIN TRAN;
UPDATE dbo.CHANG_LUU_TRU SET gio_ra_thuc_te='20261214 11:00',ma_nv_dong=1 WHERE ma_chang=3;
IF NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_chang=3 AND trang_thai='DA_KET_THUC') THROW 53893,N'Sai trạng thái đóng.',1;
ROLLBACK;
IF NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_chang=3 AND trang_thai='DANG_SU_DUNG') THROW 53894,N'Sai trạng thái mở.',1;
PRINT N'PASS XOR, cùng đơn, khóa cha/con, rollback bulk, chặng tính và UNIQUE.';
GO

IF (SELECT kiem_thu FROM #VanDap)=0 RETURN;
-- TV2 | Ca 3358 | Kiểm quyền đọc view và lỗi đọc bảng khách. [KT-3358]
EXECUTE AS USER='vd_kiem_tra';
BEGIN TRY
 SELECT * FROM dbo.v_TV2_BuongPhong_PhongDangO;
 IF @@ROWCOUNT<>1 THROW 53509,N'Buồng phòng phải thấy duy nhất phòng đang ở.',1;
 BEGIN TRY
   EXEC(N'SELECT TOP(0) * FROM dbo.KHACH_HANG');
   THROW 53500,N'Không chặn đọc bảng gốc.',1;
 END TRY
 BEGIN CATCH
   IF ERROR_NUMBER()<>229 THROW;
 END CATCH;
END TRY
BEGIN CATCH
 REVERT;
 THROW;
END CATCH;
REVERT;
-- TV1 | Ca 3375 | Chuyển qua ba trạng thái phản hồi và thử kết thúc thiếu kết quả. [KT-3375]
BEGIN TRY
 BEGIN TRAN;
 UPDATE dbo.PHAN_HOI SET luc_tiep_nhan=NULL,luc_ket_thuc=NULL,ma_nv_xu_ly=NULL,ket_qua_xu_ly=NULL WHERE ma_phan_hoi=1;
 IF NOT EXISTS(SELECT 1 FROM dbo.PHAN_HOI WHERE trang_thai='MOI_GUI' AND ma_phan_hoi=1) THROW 53501,N'Sai trạng thái mới.',1;
 UPDATE dbo.PHAN_HOI SET luc_tiep_nhan=luc_gui,ma_nv_xu_ly=4 WHERE ma_phan_hoi=1;
 IF NOT EXISTS(SELECT 1 FROM dbo.PHAN_HOI WHERE trang_thai='DANG_XU_LY' AND ma_phan_hoi=1) THROW 53502,N'Sai trạng thái tiếp nhận.',1;
 UPDATE dbo.PHAN_HOI SET luc_ket_thuc=luc_gui,ket_qua_xu_ly=N'Đã xác minh' WHERE ma_phan_hoi=1;
 IF NOT EXISTS(SELECT 1 FROM dbo.PHAN_HOI WHERE trang_thai='DA_XU_LY' AND ma_phan_hoi=1) THROW 53503,N'Sai trạng thái kết thúc.',1;
 UPDATE dbo.PHAN_HOI SET ket_qua_xu_ly=NULL WHERE ma_phan_hoi=1;
 THROW 53504,N'Lọt phản hồi kết thúc thiếu kết quả.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 IF ERROR_NUMBER()<>547 OR ERROR_MESSAGE() NOT LIKE '%CK_PHAN_HOI_trang_thai_xu_ly%' THROW;
END CATCH;
-- TV1: kiểm giới hạn hoàn và quy tắc sau trả phòng (hai nhánh bằng một fixture).
-- TV1 | Ca 3391 | Đối chiếu giới hạn hoàn cọc. [KT-3391]
IF dbo.fn_TV1_TinhTienHoanThem(100,20,90,100)<>10 OR dbo.fn_TV1_TinhTienHoanThem(100,70,70,50)<>0 THROW 53600,N'Sai mức hoàn.',1;
-- TV1 | Ca 3392 | Chạy tra giá trên kỳ mẫu. [KT-3392]
EXEC dbo.usp_TV1_TraGiaLuuTru 2,'20261218','20261220','20261208 10:00';
-- TV1 | Ca 3393 | Gửi phản hồi cho đơn đã trả trong giao dịch thử. [KT-3393]
BEGIN TRAN;
INSERT dbo.PHAN_HOI(ma_don,noi_dung,luc_gui) VALUES(1,N'Phản hồi thử','20261204');
ROLLBACK;
-- TV1 | Ca 3396 | Chặn phản hồi trước trả phòng. [KT-3396]
BEGIN TRY
 INSERT dbo.PHAN_HOI(ma_don,noi_dung,luc_gui) VALUES(2,N'Chưa trả phòng','20261204');
 THROW 53601,N'Lọt phản hồi sớm.',1;
END TRY BEGIN CATCH IF ERROR_NUMBER()<>51001 THROW; END CATCH;
-- TV2: tập phòng trống, đúng biên của lượt giữ, ba mức cọc.
-- TV2 | Ca 3401 | Đối chiếu tập phòng trống và ba mức cọc. [KT-3401]
IF (SELECT COUNT(*) FROM dbo.ufn_TV2_PhongTrongTheoKy(2,'20261220','20261222','20261208 10:00',NULL))<>1
 OR NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(2,'20261220','20261222','20261208 10:00',NULL) WHERE so_phong=N'203')
 OR dbo.ufn_TV2_TinhMucCocBao(100,'LE',0)<>100 OR dbo.ufn_TV2_TinhMucCocBao(100,'THUONG',0)<>30 OR dbo.ufn_TV2_TinhMucCocBao(100,'THUONG',1)<>0 THROW 53602,N'Sai lịch phòng hoặc cọc.',1;
-- TV2 | Ca 3404 | Từ chối giữ phòng cho đơn thiếu. [KT-3404]
BEGIN TRY EXEC dbo.usp_TV2_GiuPhong -1,1,1; THROW 53603,N'Lọt đơn không tồn tại.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>53004 THROW; END CATCH;
-- TV3: tra phòng có sự cố và phòng không tồn tại, kiểm một cập nhật thật và một cập nhật giữ nguyên.
-- TV3 | Ca 3406 | Tra sự cố của phòng tồn tại. [KT-3406]
EXEC dbo.usp_TV3_LichSuSuCo 1;
-- TV3 | Ca 3407 | Từ chối phòng không tồn tại. [KT-3407]
BEGIN TRY EXEC dbo.usp_TV3_LichSuSuCo -1; THROW 53604,N'Lọt phòng ảo.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>53030 THROW; END CATCH;
-- TV3 | Ca 3408 | Cập nhật nhiều sự cố và đếm đúng dòng audit. [KT-3408]
BEGIN TRAN;
DECLARE @log int=(SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN);
UPDATE dbo.SU_CO_PHONG SET trang_thai='DA_XU_LY' WHERE ma_su_co IN(1,2);
IF (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN)<>@log+1 THROW 53605,N'Sai số dòng audit.',1;
ROLLBACK;
-- TV4: cùng mã biên lai trả kết quả cũ, khác số tiền phải rollback.
DECLARE @rc int;
-- TV4 | Ca 3415 | Nhận diện biên lai đã ghi. [KT-3415]
EXEC @rc=dbo.usp_TV4_NhanCoc 1,'MAU39-COC-01',360000,'CHUYEN_KHOAN',3;
IF @rc<>1 THROW 53606,N'Không nhận diện biên lai cũ.',1;
-- TV4 | Ca 3417 | Hoàn tác khi biên lai cũ được gửi với số tiền khác. [KT-3417]
BEGIN TRY EXEC dbo.usp_TV4_NhanCoc 1,'MAU39-COC-01',350000,'CHUYEN_KHOAN',3; THROW 53607,N'Lọt trùng biên lai.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>54011 OR @@TRANCOUNT<>0 THROW; END CATCH;
-- TV4 | Ca 3418 | Chặn sửa hóa đơn đã chốt. [KT-3418]
BEGIN TRY UPDATE dbo.CHI_TIET_HOA_DON_PHONG SET don_gia=1 WHERE ma_hoa_don_phong=1; THROW 53608,N'Lọt sửa hóa đơn chốt.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>54121 THROW; END CATCH;
-- TV5: giá chồng trên cùng hạng và loại đêm.
-- TV5 | Ca 3420 | Chặn hai khoảng giá chồng nhau. [KT-3420]
BEGIN TRY INSERT dbo.BANG_GIA_PHONG(ma_hang,loai_dem,tu_ngay,don_gia,ma_nv_cap_nhat,luc_cap_nhat) VALUES(1,'THUONG','20270102',1350000,4,'20261220'); THROW 53609,N'Lọt giá chồng.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55101 THROW; END CATCH;
-- TV5 | Ca 3421 | Từ chối giá âm. [KT-3421]
BEGIN TRY EXEC dbo.usp_TV5_ThemBangGia 1,'THUONG','20280101',-1,4; THROW 53610,N'Lọt giá âm.',1; END TRY BEGIN CATCH IF ERROR_NUMBER()<>55002 THROW; END CATCH;
-- Các phép ghi thành công dưới đây chỉ chạy trên DB test chuyên dụng.
-- TV2 | Ca 3423 | Ghi giữ phòng hợp lệ và kiểm số dòng audit. [KT-3423]
DECLARE @now date=CONVERT(date,SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
DECLARE @den date=DATEADD(day,400,@now),@di date=DATEADD(day,402,@now);
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di,trang_thai) VALUES(2,1,@den,@di,'CHO_XEP');
DECLARE @don int=SCOPE_IDENTITY(),@nlog int=(SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN);
EXEC dbo.usp_TV2_GiuPhong @don,1,1;
IF NOT EXISTS(SELECT 1 FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@don AND ma_phong=1) OR (SELECT COUNT(*) FROM dbo.NHAT_KY_KIEM_TOAN)<>@nlog+1 THROW 53611,N'Sai ghi giữ/audit.',1;
-- TV5 | Ca 3429 | Thêm giá mới với quyền quản lý. [KT-3429]
DECLARE @gia date=DATEADD(year,5,@now);
EXEC dbo.usp_TV5_ThemBangGia 3,'THUONG',@gia,2450000,4;
IF NOT EXISTS(SELECT 1 FROM dbo.BANG_GIA_PHONG WHERE ma_hang=3 AND tu_ngay=@gia) THROW 53612,N'Thiếu giá mới.',1;
-- TV4 | Ca 3432 | Kiểm số dư hóa đơn đã thu đủ. [KT-3432]
IF EXISTS(SELECT 1 FROM dbo.ufn_TV4_TongHopHoaDon(1) WHERE con_phai_thu<>0) THROW 53613,N'Hóa đơn đã thanh toán phải hết dư.',1;
PRINT N'PASS TV1–TV5: hàm, thủ tục, trigger nghiệp vụ, audit và rollback.';
PRINT N'PASS quyền buồng phòng, ba trạng thái phản hồi và CHECK.';
GO

-- Dùng chung | Ca 3437 | Dùng cùng dữ liệu và tham số cho ba phép đo. [KT-3437]
-- Cùng batch, tham số, dữ liệu và cách trả kết quả ở hai lượt. XML chứa runtime counters.
DECLARE @do bit=(SELECT benchmark FROM #VanDap);
DECLARE @q nvarchar(max)=N'
-- Dùng chung | Phép đo P1 | Lọc lượt giữ hết hạn trong mười phút kế tiếp. [P1]
SELECT g.ma_giu,g.ma_phong,g.luc_het_han FROM dbo.LUOT_GIU_PHONG g WHERE g.luc_het_han>@Moc AND g.luc_het_han<=DATEADD(minute,10,@Moc) ORDER BY g.luc_het_han,g.ma_giu OPTION(RECOMPILE);
-- Dùng chung | Phép đo P2 | Lọc đơn chờ xác nhận theo ngày đến. [P2]
SELECT d.ma_don,d.ngay_den FROM dbo.DON_DAT_PHONG d WHERE d.trang_thai=''CHO_KHACH_XAC_NHAN'' AND d.ngay_den=@Ngay ORDER BY d.ma_don OPTION(RECOMPILE);
-- Dùng chung | Phép đo P3 | Tra lịch sử hết hạn giữ của phòng trong hai tuần. [P3]
SELECT g.ma_giu,g.ma_phong FROM dbo.LUOT_GIU_PHONG g WHERE g.luc_het_han BETWEEN DATEADD(day,-14,@Moc) AND @Moc AND g.ma_phong=1 ORDER BY g.ma_giu OPTION(RECOMPILE);';
-- Dùng chung | Ca 3443 | Thu actual plan và IO/TIME trước khi tạo năm chỉ mục. [KT-3443]
IF @do=1
BEGIN
 PRINT 'BEFORE';
 SET STATISTICS IO ON; SET STATISTICS TIME ON; SET STATISTICS XML ON;
 EXEC sp_executesql @q,N'@Moc datetime2(0),@Ngay date','20261204 20:18','20261207';
 SET STATISTICS XML OFF; SET STATISTICS TIME OFF; SET STATISTICS IO OFF;
END;
-- TV1: lịch sử cọc theo đơn; TV2: ca lễ tân lọc hạn giữ.
-- TV1 | IX_VD1_Coc | Tra chứng từ cọc theo đơn. [INDEX-IX_VD1_Coc]
CREATE INDEX IX_VD1_Coc ON dbo.KHOAN_COC(ma_don,ma_coc) INCLUDE(so_tien_nhan);
-- TV2 | IX_VD2_Han | Tìm lượt giữ theo thời điểm hết hạn. [INDEX-IX_VD2_Han]
CREATE INDEX IX_VD2_Han ON dbo.LUOT_GIU_PHONG(luc_het_han,ma_giu) INCLUDE(ma_phong);
-- TV3: tra sự cố từng phòng theo ngày; TV4: phân bổ theo hóa đơn; TV5: tổng hợp đơn chờ theo ngày đến.
-- TV3 | IX_VD3_SuCo | Tra sự cố của phòng theo thời gian. [INDEX-IX_VD3_SuCo]
CREATE INDEX IX_VD3_SuCo ON dbo.SU_CO_PHONG(ma_phong,thoi_diem_ghi_nhan);
-- TV4 | IX_VD4_PhanBo | Tra phân bổ thu theo hóa đơn phòng. [INDEX-IX_VD4_PhanBo]
CREATE INDEX IX_VD4_PhanBo ON dbo.PHAN_BO_THU(ma_hoa_don_phong);
-- TV5 | IX_VD5_DonCho | Lọc các đơn đang chờ khách xác nhận theo ngày đến. [INDEX-IX_VD5_DonCho]
CREATE INDEX IX_VD5_DonCho ON dbo.DON_DAT_PHONG(ngay_den,ma_don) WHERE trang_thai='CHO_KHACH_XAC_NHAN';
-- Dùng chung | Ca 3457 | Thu actual plan và IO/TIME sau khi tạo năm chỉ mục. [KT-3457]
IF @do=1
BEGIN
 PRINT 'AFTER';
 SET STATISTICS IO ON; SET STATISTICS TIME ON; SET STATISTICS XML ON;
 EXEC sp_executesql @q,N'@Moc datetime2(0),@Ngay date','20261204 20:18','20261207';
 SET STATISTICS XML OFF; SET STATISTICS TIME OFF; SET STATISTICS IO OFF;
END;
GO

SELECT OBJECT_NAME(object_id) AS ten_bang,SUM(rows) AS so_dong FROM sys.partitions WHERE index_id IN (0,1) AND OBJECTPROPERTY(object_id,'IsUserTable')=1 GROUP BY object_id ORDER BY ten_bang;
GO

