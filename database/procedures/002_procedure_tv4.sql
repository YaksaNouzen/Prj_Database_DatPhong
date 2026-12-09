-- TV4 · Thủ tục thu ngân (UC14–16, UC22, BR13–17, BR22–24, BR28, BR31, BR38)
-- Thứ tự cài: functions/002_function_tv4.sql → views/004_view_tv4.sql → file này → triggers/002_trigger_tv4.sql.
-- Quy ước chung:
--   * Gọi ngoài giao dịch của bên gọi. Nếu @@TRANCOUNT > 0, thủ tục in thông báo và RETURN 54000,
--     không đụng tới giao dịch bên gọi.
--   * Lỗi tham số trả THROW 5401x–5404x trước khi mở giao dịch. Lỗi nghiệp vụ trong giao dịch dùng THROW,
--     CATCH hoàn tác toàn bộ rồi ném lại đúng mã lỗi.
--   * Khóa ứng dụng thuộc giao dịch, chờ tối đa 5 giây: 'TV4:LUOT:<mã>' trước, rồi 'TV2:DON:<mã>' theo mã tăng dần.
--     Khóa đơn dùng chung tên với thủ tục lễ tân TV2 để ghi cọc không chạy song song với xác nhận đơn.
--   * Gửi lại cùng mã giao dịch và cùng dữ liệu trả kết quả đã ghi (RETURN 1). Cùng mã, khác dữ liệu thì báo lỗi.
--   * Giờ khách sạn: SE Asia Standard Time (GMT+7).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- UC22 · Ghi một lần nhận cọc theo đơn (BR22, BR23, BR28).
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

-- UC14 · Lập hóa đơn phòng cho chặng, đồng bộ dòng tiền rồi chốt (BR09, BR13–15).
--   * THEO_DEM: một dòng tiền phòng = số đêm [tu_dem, den_dem) × đơn giá đã chốt của chặng.
--   * THEO_GOI: một dòng tiền gói theo bản xác nhận có hiệu lực lúc mở chặng (chỉ ghi một lần cho mỗi bản).
--   * Phí phát sinh: chỉ dòng có tinh_phi = 1 và DA_XAC_NHAN, mỗi phát sinh một lần.
--   * Còn phí tính phí đang CHO_XAC_NHAN thì không chốt (54024) để không bỏ sót phí.
--   * @ChiLapNhap = 1: chỉ lập và đồng bộ dòng, để hóa đơn ở trạng thái NHAP.
--   * Gọi lại với hóa đơn đã chốt trả hóa đơn đó (RETURN 1), không sửa gì.
CREATE OR ALTER PROCEDURE dbo.usp_TV4_ChotHoaDonPhong
    @MaChang        int,
    @MaNv           int,
    @ChiLapNhap     bit = 0,
    @MaHoaDonPhong  int = NULL OUTPUT,
    @InKetQua       bit = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaHoaDonPhong = NULL;

    IF @@TRANCOUNT > 0
    BEGIN
        RAISERROR(N'54000: Gọi usp_TV4_ChotHoaDonPhong ngoài giao dịch của bên gọi.', 10, 1) WITH NOWAIT;
        RETURN 54000;
    END;

    IF @MaChang IS NULL OR @MaNv IS NULL OR @ChiLapNhap IS NULL
        THROW 54020, N'Thiếu mã chặng, mã nhân viên hoặc cờ chỉ lập nháp.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaNv AND trang_thai = 'HOAT_DONG')
        THROW 54001, N'Nhân viên không tồn tại hoặc đã vô hiệu.', 1;

    DECLARE @MaDon int = (SELECT ma_don FROM dbo.CHANG_LUU_TRU WHERE ma_chang = @MaChang);
    IF @MaDon IS NULL THROW 54021, N'Chặng không tồn tại.', 1;

    DECLARE @Now datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @Res nvarchar(255) = CONCAT(N'TV2:DON:', @MaDon), @rc int, @KetQua int = 0;
    DECLARE @TuDem date, @DenDem date, @DonGia decimal(19,0), @GioVao datetime2(0), @HinhThuc varchar(12),
            @LucChot datetime2(0), @SoDem int, @MaXacNhanGoi int, @GiaGoi decimal(19,0);

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @rc = sys.sp_getapplock @Resource = @Res, @LockMode = 'Exclusive',
                                     @LockOwner = 'Transaction', @LockTimeout = 5000;
        IF @rc < 0 THROW 54090, N'Không lấy được khóa đơn trong 5 giây. Thử lại sau.', 1;

        SELECT @TuDem = c.tu_dem, @DenDem = c.den_dem, @DonGia = c.don_gia_ap_dung,
               @GioVao = c.gio_vao_thuc_te, @HinhThuc = d.hinh_thuc_tinh_gia
        FROM dbo.CHANG_LUU_TRU AS c
        JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
        WHERE c.ma_chang = @MaChang;

        SELECT @MaHoaDonPhong = ma_hoa_don_phong, @LucChot = luc_chot
        FROM dbo.HOA_DON_PHONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_chang = @MaChang;

        IF @LucChot IS NOT NULL
            SET @KetQua = 1;
        ELSE
        BEGIN
            IF @HinhThuc IS NULL OR @HinhThuc NOT IN ('THEO_DEM', 'THEO_GOI')
                THROW 54022, N'Đơn chưa có hình thức tính giá đã chốt.', 1;

            IF @MaHoaDonPhong IS NULL
            BEGIN
                INSERT dbo.HOA_DON_PHONG (ma_chang, luc_lap) VALUES (@MaChang, @Now);
                SET @MaHoaDonPhong = SCOPE_IDENTITY();
            END;

            IF @HinhThuc = 'THEO_DEM'
            BEGIN
                IF @DonGia IS NULL THROW 54023, N'Chặng theo đêm chưa có đơn giá đã chốt.', 1;
                SET @SoDem = DATEDIFF(day, @TuDem, @DenDem);
                IF @SoDem > 0
                   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG
                                   WHERE ma_hoa_don_phong = @MaHoaDonPhong
                                     AND ma_phat_sinh IS NULL AND ma_xac_nhan_goi IS NULL)
                    INSERT dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong, dien_giai, so_luong, don_gia)
                    VALUES (@MaHoaDonPhong,
                            CONCAT(N'Tiền phòng ', @SoDem, N' đêm (', CONVERT(char(5), @TuDem, 103),
                                   N'–', CONVERT(char(5), @DenDem, 103), N')'),
                            @SoDem, @DonGia);
            END
            ELSE
            BEGIN
                SELECT TOP (1) @MaXacNhanGoi = x.ma_xac_nhan, @GiaGoi = x.tong_gia_chot
                FROM dbo.XAC_NHAN_DON AS x
                WHERE x.ma_don = @MaDon AND x.luc_xac_nhan <= @GioVao
                ORDER BY x.lan_xac_nhan DESC;

                IF @MaXacNhanGoi IS NULL
                    THROW 54025, N'Không tìm thấy bản xác nhận có hiệu lực lúc mở chặng gói.', 1;

                IF NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_xac_nhan_goi = @MaXacNhanGoi)
                    INSERT dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong, dien_giai, so_luong, don_gia, ma_xac_nhan_goi)
                    VALUES (@MaHoaDonPhong, N'Tiền gói lưu trú', 1, @GiaGoi, @MaXacNhanGoi);
            END;

            INSERT dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong, dien_giai, so_luong, don_gia, ma_phat_sinh)
            SELECT @MaHoaDonPhong,
                   COALESCE(dv.ten_dich_vu, vt.ten_vat_tu, N'Phí phát sinh'),
                   ps.so_luong, ps.don_gia_ap_dung, ps.ma_phat_sinh
            FROM dbo.PHAT_SINH_CHANG AS ps
            LEFT JOIN dbo.DICH_VU AS dv ON dv.ma_dich_vu = ps.ma_dich_vu
            LEFT JOIN dbo.CHI_TIET_CHUNG_TU_KHO AS kho ON kho.ma_dong_kho = ps.ma_dong_kho
            LEFT JOIN dbo.VAT_TU AS vt ON vt.ma_vat_tu = kho.ma_vat_tu
            WHERE ps.ma_chang = @MaChang AND ps.tinh_phi = 1 AND ps.trang_thai = 'DA_XAC_NHAN'
              AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG AS ct WHERE ct.ma_phat_sinh = ps.ma_phat_sinh);

            IF @ChiLapNhap = 0
            BEGIN
                IF EXISTS (SELECT 1 FROM dbo.PHAT_SINH_CHANG
                           WHERE ma_chang = @MaChang AND tinh_phi = 1 AND trang_thai = 'CHO_XAC_NHAN')
                    THROW 54024, N'Chặng còn phí tính phí đang chờ xác nhận. Xác nhận hoặc hủy phí trước khi chốt.', 1;

                UPDATE dbo.HOA_DON_PHONG
                SET ma_nv_chot = @MaNv, luc_chot = @Now
                WHERE ma_hoa_don_phong = @MaHoaDonPhong;
            END;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    IF @InKetQua = 1
        SELECT b.ma_hoa_don_phong, b.ma_chang, b.ma_don, b.so_phong, b.trang_thai_hoa_don,
               b.tien_dong, b.tong_phai_thu, b.con_phai_thu,
               CASE WHEN @KetQua = 1 THEN N'Đã chốt trước đó' ELSE N'Đã cập nhật' END AS ket_qua
        FROM dbo.v_TV4_BangKeHoaDonPhong AS b
        WHERE b.ma_hoa_don_phong = @MaHoaDonPhong;

    RETURN @KetQua;
END;
GO

-- UC15, UC16 · Quyết toán một hoặc nhiều hóa đơn phòng đã chốt của cùng lượt (BR16, BR17, BR23).
-- Trong một giao dịch: lập hóa đơn tổng và chi tiết → cấn cọc của chính đơn → phân bổ tiền trả trước còn dư
-- của lượt → nếu @SoTienThuThem > 0 thì ghi khoản thu và phân bổ hết. Hóa đơn được xử lý theo mã tăng dần.
-- @DanhSachHoaDon: mã hóa đơn phòng, ngăn cách bằng dấu phẩy, ví dụ '11,12'.
-- @MaGiaoDichThanhToan tối đa 70 ký tự vì mã dòng cấn cọc được ghép thêm ':C<mã cọc>:H<mã hóa đơn>'.
CREATE OR ALTER PROCEDURE dbo.usp_TV4_QuyetToan
    @MaLuot              int,
    @DanhSachHoaDon      varchar(4000),
    @MaGiaoDichThanhToan varchar(100),
    @MaNv                int,
    @SoTienThuThem       decimal(19,0) = 0,
    @MaGiaoDichThu       varchar(100)  = NULL,
    @PhuongThuc          varchar(24)   = NULL,
    @TenBenTra           nvarchar(150) = NULL,
    @MaHoaDonTong        int = NULL OUTPUT,
    @InKetQua            bit = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaHoaDonTong = NULL;

    IF @@TRANCOUNT > 0
    BEGIN
        RAISERROR(N'54000: Gọi usp_TV4_QuyetToan ngoài giao dịch của bên gọi.', 10, 1) WITH NOWAIT;
        RETURN 54000;
    END;

    SET @SoTienThuThem = COALESCE(@SoTienThuThem, 0);
    SET @MaGiaoDichThanhToan = LTRIM(RTRIM(@MaGiaoDichThanhToan));
    SET @MaGiaoDichThu = NULLIF(LTRIM(RTRIM(@MaGiaoDichThu)), '');

    IF @MaLuot IS NULL OR @MaNv IS NULL OR NULLIF(@MaGiaoDichThanhToan, '') IS NULL
       OR LEN(@MaGiaoDichThanhToan) > 70 OR @SoTienThuThem < 0
        THROW 54030, N'Thiếu mã lượt, mã nhân viên, mã giao dịch thanh toán (tối đa 70 ký tự) hoặc số thu thêm âm.', 1;

    IF @SoTienThuThem > 0 AND (@MaGiaoDichThu IS NULL OR @PhuongThuc IS NULL
                               OR @PhuongThuc NOT IN ('TIEN_MAT', 'CHUYEN_KHOAN', 'THE'))
        THROW 54030, N'Thu thêm cần mã giao dịch thu và phương thức TIEN_MAT, CHUYEN_KHOAN hoặc THE.', 1;

    IF @SoTienThuThem = 0 AND (@MaGiaoDichThu IS NOT NULL OR @PhuongThuc IS NOT NULL)
        THROW 54030, N'Không thu thêm thì không truyền mã giao dịch thu hay phương thức.', 1;

    IF @DanhSachHoaDon IS NULL
       OR EXISTS (SELECT 1 FROM STRING_SPLIT(@DanhSachHoaDon, ',')
                  WHERE COALESCE(TRY_CONVERT(int, LTRIM(RTRIM(value))), 0) <= 0)
        THROW 54030, N'Danh sách hóa đơn phải là các mã số dương, ngăn cách bằng dấu phẩy.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaNv AND trang_thai = 'HOAT_DONG')
        THROW 54001, N'Nhân viên không tồn tại hoặc đã vô hiệu.', 1;

    DECLARE @Hd TABLE
    (
        ma_hoa_don_phong int PRIMARY KEY,
        ma_don int NULL,
        ma_luot int NULL,
        luc_chot datetime2(0) NULL,
        con_lai decimal(19,0) NULL
    );
    INSERT @Hd (ma_hoa_don_phong)
    SELECT DISTINCT TRY_CONVERT(int, LTRIM(RTRIM(value))) FROM STRING_SPLIT(@DanhSachHoaDon, ',');

    DECLARE @Now datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @Res nvarchar(255), @rc int, @Msg nvarchar(2048), @KetQua int = 0;
    DECLARE @MaHdtCu int, @LuotCu int, @MaDonKhoa int;
    DECLARE @H int, @DonH int, @ConLai decimal(19,0), @C int, @CocCon decimal(19,0), @Tien decimal(19,0), @Xn int;
    DECLARE @Kt int, @KtCon decimal(19,0), @ConThu decimal(19,0);

    BEGIN TRY
        BEGIN TRANSACTION;

        SET @Res = CONCAT(N'TV4:LUOT:', @MaLuot);
        EXEC @rc = sys.sp_getapplock @Resource = @Res, @LockMode = 'Exclusive',
                                     @LockOwner = 'Transaction', @LockTimeout = 5000;
        IF @rc < 0 THROW 54090, N'Không lấy được khóa lượt trong 5 giây. Thử lại sau.', 1;

        -- Gửi lại cùng mã thanh toán: chỉ trả kết quả cũ khi lượt, tập hóa đơn, số thu thêm và mã thu đều khớp.
        SELECT @MaHdtCu = ma_hoa_don_tong, @LuotCu = ma_luot
        FROM dbo.HOA_DON_TONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_giao_dich_thanh_toan = @MaGiaoDichThanhToan;

        IF @MaHdtCu IS NOT NULL
        BEGIN
            IF @LuotCu = @MaLuot
               AND NOT EXISTS (SELECT ma_hoa_don_phong FROM @Hd
                               EXCEPT SELECT ma_hoa_don_phong FROM dbo.CHI_TIET_HOA_DON_TONG WHERE ma_hoa_don_tong = @MaHdtCu)
               AND NOT EXISTS (SELECT ma_hoa_don_phong FROM dbo.CHI_TIET_HOA_DON_TONG WHERE ma_hoa_don_tong = @MaHdtCu
                               EXCEPT SELECT ma_hoa_don_phong FROM @Hd)
               AND @SoTienThuThem = (SELECT COALESCE(SUM(p.so_tien_phan_bo), 0)
                                     FROM dbo.PHAN_BO_THU AS p
                                     JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = p.ma_khoan_thu
                                     WHERE p.ma_hoa_don_tong = @MaHdtCu AND kt.loai_thu = 'THU_KHI_THANH_TOAN')
               AND (@MaGiaoDichThu IS NULL
                    OR EXISTS (SELECT 1 FROM dbo.PHAN_BO_THU AS p
                               JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = p.ma_khoan_thu
                               WHERE p.ma_hoa_don_tong = @MaHdtCu AND kt.ma_giao_dich_thu = @MaGiaoDichThu))
            BEGIN
                SET @MaHoaDonTong = @MaHdtCu;
                SET @KetQua = 1;
            END
            ELSE
                THROW 54031, N'Mã giao dịch thanh toán đã dùng cho lần quyết toán khác dữ liệu.', 1;
        END
        ELSE
        BEGIN
            IF @MaGiaoDichThu IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.KHOAN_THU WHERE ma_giao_dich_thu = @MaGiaoDichThu)
                THROW 54032, N'Mã giao dịch thu đã được ghi cho khoản thu khác.', 1;

            IF NOT EXISTS (SELECT 1 FROM dbo.LUOT_LUU_TRU WHERE ma_luot = @MaLuot)
                THROW 54033, N'Lượt lưu trú không tồn tại.', 1;

            UPDATE h
            SET ma_don = d.ma_don, ma_luot = d.ma_luot, luc_chot = hp.luc_chot
            FROM @Hd AS h
            JOIN dbo.HOA_DON_PHONG AS hp ON hp.ma_hoa_don_phong = h.ma_hoa_don_phong
            JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = hp.ma_chang
            JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don;

            IF EXISTS (SELECT 1 FROM @Hd WHERE ma_don IS NULL)
                THROW 54033, N'Danh sách có mã hóa đơn phòng không tồn tại.', 1;
            IF EXISTS (SELECT 1 FROM @Hd WHERE ma_luot <> @MaLuot)
                THROW 54035, N'Có hóa đơn phòng không thuộc lượt đang quyết toán (BR16).', 1;
            IF EXISTS (SELECT 1 FROM @Hd WHERE luc_chot IS NULL)
                THROW 54034, N'Có hóa đơn phòng chưa chốt. Chốt bằng usp_TV4_ChotHoaDonPhong trước khi quyết toán.', 1;

            -- Khóa từng đơn theo mã tăng dần sau khóa lượt để không chạy song song với nhận cọc của đơn đó.
            SET @MaDonKhoa = 0;
            WHILE 1 = 1
            BEGIN
                SELECT @MaDonKhoa = MIN(ma_don) FROM @Hd WHERE ma_don > @MaDonKhoa;
                IF @MaDonKhoa IS NULL BREAK;
                SET @Res = CONCAT(N'TV2:DON:', @MaDonKhoa);
                EXEC @rc = sys.sp_getapplock @Resource = @Res, @LockMode = 'Exclusive',
                                             @LockOwner = 'Transaction', @LockTimeout = 5000;
                IF @rc < 0 THROW 54090, N'Không lấy được khóa đơn trong 5 giây. Thử lại sau.', 1;
            END;

            UPDATE h SET con_lai = s.con_phai_thu
            FROM @Hd AS h
            CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) AS s;

            IF EXISTS (SELECT 1 FROM @Hd WHERE con_lai < 0)
                THROW 54036, N'Có hóa đơn đang âm công nợ, cần đối soát trước khi quyết toán.', 1;

            INSERT dbo.HOA_DON_TONG (ma_luot, ma_giao_dich_thanh_toan, luc_thanh_toan, ma_nv_lap)
            VALUES (@MaLuot, @MaGiaoDichThanhToan, @Now, @MaNv);
            SET @MaHoaDonTong = SCOPE_IDENTITY();

            INSERT dbo.CHI_TIET_HOA_DON_TONG (ma_hoa_don_tong, ma_hoa_don_phong)
            SELECT @MaHoaDonTong, ma_hoa_don_phong FROM @Hd;

            -- 1) Cấn cọc: chỉ dùng cọc của chính đơn sở hữu hóa đơn (BR23), khoản nhận sớm dùng trước.
            SET @H = 0;
            WHILE 1 = 1
            BEGIN
                SELECT @H = MIN(ma_hoa_don_phong) FROM @Hd WHERE ma_hoa_don_phong > @H AND con_lai > 0;
                IF @H IS NULL BREAK;

                SELECT @DonH = ma_don, @ConLai = con_lai FROM @Hd WHERE ma_hoa_don_phong = @H;
                SET @Xn = NULL;
                SELECT TOP (1) @Xn = ma_xac_nhan FROM dbo.XAC_NHAN_DON WHERE ma_don = @DonH ORDER BY lan_xac_nhan DESC;

                SET @C = 0;
                WHILE @ConLai > 0
                BEGIN
                    SET @C = (SELECT MIN(k.ma_coc) FROM dbo.KHOAN_COC AS k
                              WHERE k.ma_don = @DonH AND k.ma_coc > @C AND dbo.ufn_TV4_CocConLai(k.ma_coc) > 0);
                    IF @C IS NULL BREAK;

                    SET @CocCon = dbo.ufn_TV4_CocConLai(@C);
                    SET @Tien = CASE WHEN @CocCon < @ConLai THEN @CocCon ELSE @ConLai END;

                    INSERT dbo.XU_LY_COC
                        (ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly,
                         ma_xac_nhan, ma_hoa_don_tong, ma_hoa_don_phong)
                    VALUES (@C, CONCAT(@MaGiaoDichThanhToan, ':C', @C, ':H', @H), 'CAN_TRU', @Tien,
                            N'Cấn cọc khi quyết toán', @Now, @MaNv, @Xn, @MaHoaDonTong, @H);

                    SET @ConLai -= @Tien;
                END;

                UPDATE @Hd SET con_lai = @ConLai WHERE ma_hoa_don_phong = @H;
            END;

            -- 2) Tiền trả trước còn dư của lượt (BR16, AC20), khoản nhận sớm dùng trước.
            SET @H = 0;
            WHILE 1 = 1
            BEGIN
                SELECT @H = MIN(ma_hoa_don_phong) FROM @Hd WHERE ma_hoa_don_phong > @H AND con_lai > 0;
                IF @H IS NULL BREAK;

                SELECT @ConLai = con_lai FROM @Hd WHERE ma_hoa_don_phong = @H;
                WHILE @ConLai > 0
                BEGIN
                    SET @Kt = NULL;
                    SELECT TOP (1) @Kt = kt.ma_khoan_thu, @KtCon = kt.so_tien_thu - da.da_phan_bo
                    FROM dbo.KHOAN_THU AS kt
                    CROSS APPLY (SELECT COALESCE(SUM(p.so_tien_phan_bo), 0) AS da_phan_bo
                                 FROM dbo.PHAN_BO_THU AS p WHERE p.ma_khoan_thu = kt.ma_khoan_thu) AS da
                    WHERE kt.ma_luot = @MaLuot AND kt.loai_thu = 'TRA_TRUOC' AND kt.so_tien_thu > da.da_phan_bo
                    ORDER BY kt.luc_thu, kt.ma_khoan_thu;
                    IF @Kt IS NULL BREAK;

                    SET @Tien = CASE WHEN @KtCon < @ConLai THEN @KtCon ELSE @ConLai END;
                    INSERT dbo.PHAN_BO_THU (ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong, so_tien_phan_bo)
                    VALUES (@Kt, @MaHoaDonTong, @H, @Tien);
                    SET @ConLai -= @Tien;
                END;

                UPDATE @Hd SET con_lai = @ConLai WHERE ma_hoa_don_phong = @H;
            END;

            -- 3) Tiền thu thêm: không vượt phần còn nợ sau cấn cọc và trả trước, phân bổ hết trong giao dịch.
            IF @SoTienThuThem > 0
            BEGIN
                SET @ConLai = (SELECT COALESCE(SUM(con_lai), 0) FROM @Hd);
                IF @SoTienThuThem > @ConLai
                BEGIN
                    SET @Msg = CONCAT(N'Số thu thêm ', @SoTienThuThem, N'đ vượt số còn phải thu ', @ConLai,
                                      N'đ sau cấn cọc và trả trước (BR16).');
                    THROW 54037, @Msg, 1;
                END;

                INSERT dbo.KHOAN_THU
                    (ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu, ten_ben_tra)
                VALUES (@MaLuot, @MaGiaoDichThu, 'THU_KHI_THANH_TOAN', @SoTienThuThem, @PhuongThuc, @Now, @MaNv, @TenBenTra);
                SET @Kt = SCOPE_IDENTITY();

                SET @ConThu = @SoTienThuThem;
                SET @H = 0;
                WHILE @ConThu > 0
                BEGIN
                    SELECT @H = MIN(ma_hoa_don_phong) FROM @Hd WHERE ma_hoa_don_phong > @H AND con_lai > 0;
                    IF @H IS NULL BREAK;

                    SELECT @ConLai = con_lai FROM @Hd WHERE ma_hoa_don_phong = @H;
                    SET @Tien = CASE WHEN @ConThu < @ConLai THEN @ConThu ELSE @ConLai END;

                    INSERT dbo.PHAN_BO_THU (ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong, so_tien_phan_bo)
                    VALUES (@Kt, @MaHoaDonTong, @H, @Tien);

                    UPDATE @Hd SET con_lai = con_lai - @Tien WHERE ma_hoa_don_phong = @H;
                    SET @ConThu -= @Tien;
                END;

                IF @ConThu <> 0 THROW 54038, N'Khoản thu thêm chưa được phân bổ hết.', 1;
            END;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    IF @InKetQua = 1
    BEGIN
        SELECT v.ma_hoa_don_tong, v.ma_giao_dich_thanh_toan, v.ma_luot,
               SUM(v.tong_phai_thu) AS chi_phi,
               SUM(v.coc_can_lan_nay) AS coc_can,
               SUM(v.tra_truoc_phan_bo_lan_nay) AS tra_truoc_da_phan_bo,
               SUM(v.thu_them_lan_nay) AS thu_them,
               SUM(v.con_phai_thu_hien_tai) AS con_phai_thu,
               CASE WHEN @KetQua = 1 THEN N'Đã quyết toán trước đó' ELSE N'Quyết toán mới' END AS ket_qua
        FROM dbo.v_TV4_ChungTuHoaDonTong AS v
        WHERE v.ma_hoa_don_tong = @MaHoaDonTong
        GROUP BY v.ma_hoa_don_tong, v.ma_giao_dich_thanh_toan, v.ma_luot;

        SELECT v.ma_hoa_don_phong, v.ma_don, v.so_phong, v.tong_phai_thu, v.coc_can_lan_nay,
               v.tra_truoc_phan_bo_lan_nay, v.thu_them_lan_nay, v.con_phai_thu_hien_tai
        FROM dbo.v_TV4_ChungTuHoaDonTong AS v
        WHERE v.ma_hoa_don_tong = @MaHoaDonTong
        ORDER BY v.ma_hoa_don_phong;
    END;

    RETURN @KetQua;
END;
GO

-- UC22 · Hoàn hoặc giữ lại cọc khi đơn đã đóng: hủy, no-show hoặc trả phòng/trả sớm (BR23–26, BR29, BR31, BR38).
-- Thủ tục không tự tính tỷ lệ hoàn: thu ngân nhập số tiền theo chính sách đã chốt trên đơn và ghi lý do.
-- Dòng xử lý gắn bản xác nhận có hiệu lực tại thời điểm đóng đơn (BR38).
-- Đơn còn đang ở thì dùng cấn cọc trong usp_TV4_QuyetToan.
CREATE OR ALTER PROCEDURE dbo.usp_TV4_XuLyCocKhiDongDon
    @MaCoc          int,
    @LoaiXuLy       varchar(12),
    @SoTien         decimal(19,0),
    @LyDo           nvarchar(1000),
    @MaGiaoDichXuLy varchar(100),
    @MaNv           int,
    @MaXuLyCoc      int = NULL OUTPUT,
    @InKetQua       bit = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaXuLyCoc = NULL;

    IF @@TRANCOUNT > 0
    BEGIN
        RAISERROR(N'54000: Gọi usp_TV4_XuLyCocKhiDongDon ngoài giao dịch của bên gọi.', 10, 1) WITH NOWAIT;
        RETURN 54000;
    END;

    SET @MaGiaoDichXuLy = LTRIM(RTRIM(@MaGiaoDichXuLy));
    IF @MaCoc IS NULL OR @MaNv IS NULL OR @SoTien IS NULL OR @SoTien <= 0
       OR @LoaiXuLy IS NULL OR @LoaiXuLy NOT IN ('HOAN', 'GIU_LAI')
       OR NULLIF(LTRIM(RTRIM(@LyDo)), N'') IS NULL OR NULLIF(@MaGiaoDichXuLy, '') IS NULL
        THROW 54040, N'Thiếu tham số, số tiền không dương, lý do trống hoặc loại xử lý không phải HOAN, GIU_LAI.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaNv AND trang_thai = 'HOAT_DONG')
        THROW 54001, N'Nhân viên không tồn tại hoặc đã vô hiệu.', 1;

    DECLARE @MaDon int = (SELECT ma_don FROM dbo.KHOAN_COC WHERE ma_coc = @MaCoc);
    IF @MaDon IS NULL THROW 54044, N'Khoản cọc không tồn tại.', 1;

    DECLARE @Now datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @Res nvarchar(255) = CONCAT(N'TV2:DON:', @MaDon), @rc int, @KetQua int = 0,
            @TrangThai varchar(24), @ThoiDiemDong datetime2(0), @Xn int, @Msg nvarchar(2048), @CocCon decimal(19,0);

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @rc = sys.sp_getapplock @Resource = @Res, @LockMode = 'Exclusive',
                                     @LockOwner = 'Transaction', @LockTimeout = 5000;
        IF @rc < 0 THROW 54090, N'Không lấy được khóa đơn trong 5 giây. Thử lại sau.', 1;

        SELECT @MaXuLyCoc = ma_xu_ly_coc
        FROM dbo.XU_LY_COC WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_giao_dich_xu_ly = @MaGiaoDichXuLy;

        IF @MaXuLyCoc IS NOT NULL
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.XU_LY_COC
                           WHERE ma_xu_ly_coc = @MaXuLyCoc AND ma_coc = @MaCoc
                             AND loai_xu_ly = @LoaiXuLy AND so_tien = @SoTien)
                THROW 54042, N'Mã giao dịch xử lý cọc đã được ghi với dữ liệu khác.', 1;
            SET @KetQua = 1;
        END
        ELSE
        BEGIN
            SELECT @TrangThai = trang_thai, @ThoiDiemDong = thoi_diem_dong
            FROM dbo.DON_DAT_PHONG WHERE ma_don = @MaDon;

            IF @TrangThai NOT IN ('DA_HUY', 'NO_SHOW', 'DA_TRA')
                THROW 54043, N'Chỉ hoàn hoặc giữ cọc khi đơn đã đóng. Đơn còn hiệu lực thì cấn cọc khi quyết toán.', 1;

            SET @CocCon = dbo.ufn_TV4_CocConLai(@MaCoc);
            IF @SoTien > @CocCon
            BEGIN
                SET @Msg = CONCAT(N'Số xử lý ', @SoTien, N'đ vượt số cọc còn lại ', @CocCon, N'đ (BR23).');
                THROW 54041, @Msg, 1;
            END;

            SELECT TOP (1) @Xn = ma_xac_nhan
            FROM dbo.XAC_NHAN_DON
            WHERE ma_don = @MaDon AND luc_xac_nhan <= @ThoiDiemDong
            ORDER BY lan_xac_nhan DESC;

            INSERT dbo.XU_LY_COC
                (ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly, ma_xac_nhan)
            VALUES (@MaCoc, @MaGiaoDichXuLy, @LoaiXuLy, @SoTien, LTRIM(RTRIM(@LyDo)), @Now, @MaNv, @Xn);
            SET @MaXuLyCoc = SCOPE_IDENTITY();
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    IF @InKetQua = 1
        SELECT v.ma_coc, v.ma_don, v.trang_thai_don, v.so_tien_nhan, v.da_can_tru, v.da_hoan, v.da_giu_lai,
               v.con_chua_xu_ly,
               CASE WHEN @KetQua = 1 THEN N'Đã ghi trước đó' ELSE N'Ghi mới' END AS ket_qua
        FROM dbo.v_TV4_DoiSoatCoc AS v
        WHERE v.ma_coc = @MaCoc;

    RETURN @KetQua;
END;
GO
