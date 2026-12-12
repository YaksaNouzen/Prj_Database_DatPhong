-- TV5 · Quản lý · 4 stored procedure
-- Chạy sau: DDL theo TV → database/functions/002_function_tv5.sql → database/triggers/002_trigger_tv5.sql
--
--   1. usp_TV5_ThemBangGia     : thêm mức giá mới, tự đóng mức giá cũ (UC17, BR09, BR38)
--   2. usp_TV5_DoiHangPhong    : đổi hạng của một phòng khi phòng "sạch lịch" (UC17, BR41)
--   3. usp_TV5_DuyetBoiThuong  : quản lý duyệt hoặc từ chối hồ sơ bồi thường/voucher (UC26, BR29, BR36)
--   4. usp_TV5_PhanCongVaiTro  : giao vai trò cho nhân viên, chặn trùng hiệu lực (UC18, BR19, BR33)
--
-- Khung chung của MỌI procedure dưới đây (đây là thứ hay bị hỏi khi vấn đáp):
--
--   SET XACT_ABORT ON;      -- có lỗi runtime là SQL Server tự đánh dấu giao dịch phải rollback
--   kiểm tra tham số        -- sai thì THROW ngay, chưa mở giao dịch
--   BEGIN TRY
--       BEGIN TRANSACTION;
--         lấy khóa (sp_getapplock) -- xếp hàng các phiên cùng sửa một đối tượng
--         kiểm tra nghiệp vụ       -- sai thì THROW → nhảy xuống CATCH
--         ghi dữ liệu              -- trigger tự chạy ở bước này
--       COMMIT TRANSACTION;        -- tất cả thành công mới lưu
--   END TRY
--   BEGIN CATCH
--       IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;  -- hủy MỌI thay đổi đã làm trong giao dịch
--       THROW;                                      -- ném lại lỗi gốc cho người gọi
--   END CATCH
--
-- Mã lỗi TV5: 550xx (procedure), 551xx (trigger), 559xx (fixture/kiểm thử). TV2 dùng 51xxx–53xxx.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =====================================================================================
   1. usp_TV5_ThemBangGia
   Ví dụ: hạng 1, giá thường đang là 550.000 từ 01/12 (den_ngay NULL).
          Gọi thêm giá 600.000 từ 20/12 → dòng cũ thành [01/12, 20/12), dòng mới [20/12, NULL).
   Vì sao không UPDATE thẳng don_gia của dòng cũ? Vì như vậy mất lịch sử giá, và báo cáo/đối soát
   các đơn đã báo giá trước đó không tra lại được (BR09, BR38). Ta "đóng" dòng cũ, "mở" dòng mới.
   ===================================================================================== */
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

/* =====================================================================================
   2. usp_TV5_DoiHangPhong (BR41)
   Chỉ đổi hạng khi phòng KHÔNG dính bất cứ lịch nào, vì mọi lịch đó được lập theo hạng cũ:
     - đang có khách (chặng DANG_SU_DUNG),
     - đang có lượt giữ 30 phút còn hiệu lực,
     - đã được xếp cho một đơn chưa nhận phòng,
     - đang/sắp bảo trì (phiếu CHAN_LICH chưa qua).
   Khóa: dùng ĐÚNG tên khóa mà lễ tân TV2 dùng khi giữ phòng ('TV2:PHONG:<mã>'). Nhờ vậy nếu
   lễ tân đang giữ phòng 103 thì quản lý phải chờ, và ngược lại → không thể xảy ra cảnh vừa
   kiểm tra "phòng trống" xong thì phiên khác chen vào giữ phòng (race condition).
   ===================================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_TV5_DoiHangPhong
    @MaPhong    int,
    @MaHangMoi  int,
    @MaNhanVien int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaPhong IS NULL OR @MaHangMoi IS NULL OR @MaNhanVien IS NULL
        THROW 55001, N'Thiếu tham số bắt buộc.', 1;

    DECLARE @Bay datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @HomNay date = CONVERT(date, @Bay);
    DECLARE @KhoaTen nvarchar(255) = CONCAT(N'TV2:PHONG:', @MaPhong);
    DECLARE @KetQuaKhoa int, @HangCu int;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @KetQuaKhoa = sys.sp_getapplock @Resource = @KhoaTen, @LockMode = 'Exclusive',
                                             @LockOwner = 'Transaction', @LockTimeout = 5000,
                                             @DbPrincipal = 'public';
        IF @KetQuaKhoa < 0
            THROW 55000, N'Phòng đang được lễ tân/vận hành thao tác, thử lại sau.', 1;

        IF dbo.ufn_TV5_CapQuyen(@MaNhanVien, @Bay) < 2
            THROW 55003, N'Chỉ quản lý đang có hiệu lực mới được đổi hạng phòng.', 1;

        -- UPDLOCK: đọc và giữ khóa sửa trên dòng phòng tới cuối giao dịch.
        SELECT @HangCu = ma_hang FROM dbo.PHONG WITH (UPDLOCK, HOLDLOCK) WHERE ma_phong = @MaPhong;
        IF @HangCu IS NULL
            THROW 55011, N'Phòng không tồn tại.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.HANG_PHONG WHERE ma_hang = @MaHangMoi)
            THROW 55004, N'Hạng phòng mới không tồn tại.', 1;
        IF @HangCu = @MaHangMoi
            THROW 55012, N'Phòng đã thuộc hạng này.', 1;

        IF EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU
                   WHERE ma_phong = @MaPhong AND trang_thai = 'DANG_SU_DUNG')
            THROW 55013, N'Phòng đang có khách ở.', 1;

        IF EXISTS (SELECT 1 FROM dbo.LUOT_GIU_PHONG
                   WHERE ma_phong = @MaPhong AND luc_ket_thuc IS NULL
                     AND luc_giu <= @Bay AND @Bay < luc_het_han)
            THROW 55014, N'Phòng đang có lượt giữ 30 phút còn hiệu lực.', 1;

        IF EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG
                   WHERE ma_phong_du_kien = @MaPhong
                     AND trang_thai IN ('CHO_KHACH_XAC_NHAN', 'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN'))
            THROW 55015, N'Phòng đã được xếp cho đơn chưa nhận phòng.', 1;

        IF EXISTS (SELECT 1 FROM dbo.VAN_HANH_PHONG AS v
                   LEFT JOIN dbo.SU_CO_PHONG AS sc ON sc.ma_su_co = v.ma_su_co
                   WHERE COALESCE(v.ma_phong, sc.ma_phong) = @MaPhong
                     AND v.tu_ngay IS NOT NULL AND v.trang_thai = 'CHAN_LICH'
                     AND v.den_ngay > @HomNay)
            THROW 55016, N'Phòng đang hoặc sắp bảo trì.', 1;

        -- Báo cho trigger audit biết ai thực hiện (bảng PHONG không có cột người sửa).
        EXEC sys.sp_set_session_context @key = N'ma_nhan_vien', @value = @MaNhanVien;

        UPDATE dbo.PHONG SET ma_hang = @MaHangMoi WHERE ma_phong = @MaPhong;   -- TR_TV5_PHONG_audit chạy ở đây

        EXEC sys.sp_set_session_context @key = N'ma_nhan_vien', @value = NULL;
        COMMIT TRANSACTION;
        SELECT @MaPhong AS ma_phong, @HangCu AS hang_cu, @MaHangMoi AS hang_moi;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC sys.sp_set_session_context @key = N'ma_nhan_vien', @value = NULL;
        THROW;
    END CATCH;
END;
GO

/* =====================================================================================
   3. usp_TV5_DuyetBoiThuong (BR29, BR36, BR39)
   @KetQua: 'DA_DUYET' hoặc 'TU_CHOI'. Voucher đã duyệt bắt buộc có mã voucher (không trùng).
   CHECK của bảng đã chặn một phần (ví dụ DA_DUYET phải có người duyệt), nhưng các điều kiện sau
   cần đọc bảng khác hoặc trạng thái cũ nên phải làm trong procedure:
     - hồ sơ phải đang CHO_DUYET (không duyệt lại hồ sơ đã chốt),
     - người duyệt phải là quản lý đang có hiệu lực,
     - nếu hồ sơ đến từ phản hồi, đơn được hỗ trợ phải thuộc đúng phản hồi đó.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_TV5_DuyetBoiThuong
    @MaBoiThuong int,
    @MaNhanVien  int,
    @KetQua      varchar(20),
    @MaVoucher   varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaBoiThuong IS NULL OR @MaNhanVien IS NULL OR @KetQua IS NULL
        THROW 55001, N'Thiếu tham số bắt buộc.', 1;
    IF @KetQua NOT IN ('DA_DUYET', 'TU_CHOI')
        THROW 55002, N'Kết quả chỉ nhận DA_DUYET hoặc TU_CHOI.', 1;

    DECLARE @Bay datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @TrangThai varchar(20), @Loai varchar(12), @MaDon int, @MaPhanHoi int;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF dbo.ufn_TV5_CapQuyen(@MaNhanVien, @Bay) < 2
            THROW 55003, N'Chỉ quản lý đang có hiệu lực mới được duyệt bồi thường (BR36).', 1;

        -- Đọc hồ sơ và khóa dòng: hai quản lý bấm duyệt cùng lúc thì người sau thấy trạng thái đã đổi.
        SELECT @TrangThai = trang_thai, @Loai = loai_ho_tro, @MaDon = ma_don, @MaPhanHoi = ma_phan_hoi
        FROM dbo.BOI_THUONG_SU_CO WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_boi_thuong = @MaBoiThuong;

        IF @TrangThai IS NULL
            THROW 55021, N'Hồ sơ bồi thường không tồn tại.', 1;
        IF @TrangThai <> 'CHO_DUYET'
            THROW 55022, N'Hồ sơ đã được xử lý, không duyệt lại.', 1;

        IF @Loai = 'VOUCHER' AND @KetQua = 'DA_DUYET' AND (@MaVoucher IS NULL OR LEN(@MaVoucher) = 0)
            THROW 55023, N'Duyệt voucher phải có mã voucher.', 1;
        IF @Loai = 'BOI_THUONG' AND @MaVoucher IS NOT NULL
            THROW 55024, N'Hồ sơ bồi thường tiền không có mã voucher.', 1;
        IF @MaVoucher IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.BOI_THUONG_SU_CO WHERE ma_voucher = @MaVoucher)
            THROW 55025, N'Mã voucher đã được dùng.', 1;

        -- BR39: hỗ trợ theo phản hồi phải đúng đơn/lượt của phản hồi.
        IF @MaPhanHoi IS NOT NULL AND NOT EXISTS
        (
            SELECT 1
            FROM dbo.PHAN_HOI AS ph
            JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = @MaDon
            WHERE ph.ma_phan_hoi = @MaPhanHoi
              AND (ph.ma_don = d.ma_don OR ph.ma_luot = d.ma_luot)
        )
            THROW 55026, N'Đơn được hỗ trợ không thuộc phản hồi của khách.', 1;

        UPDATE dbo.BOI_THUONG_SU_CO
        SET trang_thai  = @KetQua,
            ma_nv_duyet = @MaNhanVien,
            luc_duyet   = @Bay,
            ma_voucher  = CASE WHEN @KetQua = 'DA_DUYET' THEN @MaVoucher END
        WHERE ma_boi_thuong = @MaBoiThuong;          -- TR_TV5_BOI_THUONG_audit chạy ở đây

        COMMIT TRANSACTION;
        SELECT @MaBoiThuong AS ma_boi_thuong, @KetQua AS trang_thai_moi;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

/* =====================================================================================
   4. usp_TV5_PhanCongVaiTro (UC18, BR19)
   Giao vai trò từ @TuLuc, chưa có ngày kết thúc. Không cho trùng hiệu lực: cùng nhân viên,
   cùng vai trò, cùng bộ phận mà còn một phân công đang/chưa hết hạn sau @TuLuc → từ chối.
   (Muốn đổi bộ phận thì kết thúc phân công cũ trước, rồi phân công mới.)
   ===================================================================================== */
CREATE OR ALTER PROCEDURE dbo.usp_TV5_PhanCongVaiTro
    @MaNhanVien      int,
    @MaVaiTro        int,
    @MaBoPhan        int = NULL,      -- NULL = áp dụng toàn khách sạn
    @TuLuc           datetime2(0),
    @MaNguoiPhanCong int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaNhanVien IS NULL OR @MaVaiTro IS NULL OR @TuLuc IS NULL OR @MaNguoiPhanCong IS NULL
        THROW 55001, N'Thiếu tham số bắt buộc.', 1;

    DECLARE @Bay datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @KhoaTen nvarchar(255) = CONCAT(N'TV5:NV:', @MaNhanVien);
    DECLARE @KetQuaKhoa int, @MaPhanCong int;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @KetQuaKhoa = sys.sp_getapplock @Resource = @KhoaTen, @LockMode = 'Exclusive',
                                             @LockOwner = 'Transaction', @LockTimeout = 5000;
        IF @KetQuaKhoa < 0
            THROW 55000, N'Nhân viên đang được phân công ở phiên khác, thử lại sau.', 1;

        IF dbo.ufn_TV5_CapQuyen(@MaNguoiPhanCong, @Bay) < 2
            THROW 55003, N'Chỉ quản lý đang có hiệu lực mới được phân công vai trò.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaNhanVien AND trang_thai = 'HOAT_DONG')
            THROW 55031, N'Nhân viên không tồn tại hoặc đã ngừng hoạt động.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.VAI_TRO WHERE ma_vai_tro = @MaVaiTro)
            THROW 55032, N'Vai trò không tồn tại.', 1;
        IF @MaBoPhan IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.BO_PHAN WHERE ma_bo_phan = @MaBoPhan)
            THROW 55032, N'Bộ phận không tồn tại.', 1;

        -- Trùng hiệu lực: phân công cũ chưa kết thúc trước @TuLuc.
        -- "ISNULL(ma_bo_phan, -1) = ISNULL(@MaBoPhan, -1)" để so được cả trường hợp NULL = NULL.
        IF EXISTS (SELECT 1 FROM dbo.PHAN_CONG_VAI_TRO
                   WHERE ma_nhan_vien = @MaNhanVien AND ma_vai_tro = @MaVaiTro
                     AND ISNULL(ma_bo_phan, -1) = ISNULL(@MaBoPhan, -1)
                     AND (den_luc IS NULL OR den_luc > @TuLuc))
            THROW 55033, N'Nhân viên đã có phân công này còn hiệu lực.', 1;

        INSERT dbo.PHAN_CONG_VAI_TRO (ma_nhan_vien, ma_vai_tro, ma_bo_phan, tu_luc, den_luc, ma_nv_phan_cong)
        VALUES (@MaNhanVien, @MaVaiTro, @MaBoPhan, @TuLuc, NULL, @MaNguoiPhanCong);
        SET @MaPhanCong = CONVERT(int, SCOPE_IDENTITY());

        COMMIT TRANSACTION;
        SELECT @MaPhanCong AS ma_phan_cong;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
