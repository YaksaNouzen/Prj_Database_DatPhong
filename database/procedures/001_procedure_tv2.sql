-- Dùng hai file DDL mốc 021 theo TV, sau đó cài 001_function_tv2.sql.
-- Các thao tác sửa lịch phối hợp bằng khóa TV2:DON:<id> rồi TV2:PHONG:<id>.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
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

CREATE OR ALTER PROCEDURE dbo.usp_TV2_XacNhanDonLanDau
    @MaDon int, @MaGiu int, @MaLeTan int, @GioCheckInThongBao datetime2(0),
    @NgayGuiYeuCauDaXacMinh date = NULL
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

    IF @MaDon IS NULL OR @MaGiu IS NULL OR @MaLeTan IS NULL OR @GioCheckInThongBao IS NULL
        THROW 53002, N'Thiếu đơn, lượt giữ, lễ tân hoặc giờ nhận đã báo.', 1;

    DECLARE @TaiNguyen nvarchar(255), @Khoa int, @LoiKhoa nvarchar(2048),
            @Moc datetime2(7), @LucGhi datetime2(0), @Den date, @Di date, @DenGiu date, @DiGiu date,
            @Hang int, @MaPhong int, @TrangThai varchar(24), @CocBao decimal(19,0), @TongGia decimal(19,0),
            @GiaDem decimal(19,0), @GiaGoi decimal(19,0), @Goi int, @HinhThuc varchar(12),
            @LucGiu datetime2(0), @HetHan datetime2(0), @KetThuc datetime2(0), @DongY datetime2(0),
            @MaXacNhan int, @CocCon decimal(38,0), @SoKhoanLech int;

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
        SELECT @MaPhong = g.ma_phong FROM dbo.LUOT_GIU_PHONG AS g
        WHERE g.ma_giu = @MaGiu AND g.ma_don = @MaDon;
        IF @MaPhong IS NULL THROW 53020, N'Lượt giữ không thuộc đơn này.', 1;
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
        SELECT @Hang = ma_hang, @Den = ngay_den, @Di = ngay_di, @TrangThai = trang_thai
        FROM dbo.DON_DAT_PHONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_don = @MaDon AND loai_ky_ap_dung IS NULL AND hinh_thuc_tinh_gia IS NULL;
        IF @TrangThai IS NULL OR @TrangThai NOT IN ('CHO_KHACH_XAC_NHAN','CHO_LE_TAN_XAC_NHAN')
           OR EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don = @MaDon)
            THROW 53021, N'Đơn đã xác nhận hoặc không ở trạng thái chờ xác nhận lần đầu.', 1;

        SELECT @LucGiu = luc_giu, @HetHan = luc_het_han, @KetThuc = luc_ket_thuc, @DongY = luc_khach_dong_y,
               @DenGiu = ngay_den_giu, @DiGiu = ngay_di_giu, @CocBao = muc_coc_da_bao,
               @Goi = ma_goi, @GiaDem = don_gia_dem_da_bao, @GiaGoi = gia_goi_da_bao,
               @TongGia = tong_gia_da_bao, @HinhThuc = hinh_thuc_tinh_gia
        FROM dbo.LUOT_GIU_PHONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_giu = @MaGiu AND ma_don = @MaDon AND ma_phong = @MaPhong;
        IF @LucGiu IS NULL OR @LucGiu > @Moc OR @Moc >= @HetHan OR @KetThuc IS NOT NULL
            THROW 53022, N'Lượt giữ hết hiệu lực. Cần kiểm tra lịch để giữ mới hoặc đề xuất phòng khác.', 1;
        IF @DongY IS NULL OR @DongY > @Moc OR @TrangThai <> 'CHO_LE_TAN_XAC_NHAN'
            THROW 53024, N'Chưa có đồng ý hợp lệ của khách cho chính lượt giữ này.', 1;
        IF @Den <> @DenGiu OR @Di <> @DiGiu OR @Den < CONVERT(date, @Moc)
           OR CONVERT(date, @GioCheckInThongBao) <> @Den
           OR NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang, @Den, @Di, @Moc, @MaGiu)
                          WHERE ma_phong = @MaPhong)
            THROW 53025, N'Kỳ ở, giờ nhận đã báo hoặc lịch phòng hiện không phù hợp lượt giữ.', 1;

        DECLARE @SoDem int = DATEDIFF(day, @Den, @Di), @SoDemLe int,
                @LoaiKy varchar(12), @Mien bit;
        SELECT @SoDemLe = COUNT(*) FROM dbo.LICH_NGAY_LE WITH (HOLDLOCK)
        WHERE ngay_le >= @Den AND ngay_le < @Di AND luc_xac_nhan <= @Moc;
        IF EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE WITH (HOLDLOCK)
                   WHERE ngay_le >= @Den AND ngay_le < @Di AND luc_xac_nhan > @LucGiu)
            THROW 53023, N'Lịch lễ có thay đổi kể từ lúc giữ. Kiểm tra và báo lại cho khách.', 1;
        SET @LoaiKy = CASE WHEN @SoDemLe > 0 THEN 'LE' ELSE 'THUONG' END;
        -- Ngày khách gửi theo lịch khách sạn, do lễ tân đối chiếu từ yêu cầu gốc.
        -- Không dùng giờ giữ/xác nhận thay ngày khách gửi.
        IF @NgayGuiYeuCauDaXacMinh > CONVERT(date, @LucGiu)
            THROW 53007, N'Ngày khách gửi đã xác minh không thể sau ngày giữ phòng.', 1;
        IF @LoaiKy = 'THUONG' AND @SoDem > 2 AND @NgayGuiYeuCauDaXacMinh IS NULL
           AND DATEDIFF(day, CONVERT(date, @LucGiu), @Den) <= 2
            THROW 53007, N'Cần lễ tân đối chiếu và nhập ngày khách gửi yêu cầu gốc.', 1;
        SET @Mien = CASE WHEN @LoaiKy = 'THUONG' AND
                            (@SoDem <= 2 OR DATEDIFF(day, @NgayGuiYeuCauDaXacMinh, @Den) BETWEEN 1 AND 2)
                         THEN 1 ELSE 0 END;
        -- Đối chiếu thay đổi của danh mục. Chỉ dùng giá đã lưu trên lượt giữ để lập xác nhận.
        IF @Goi IS NULL AND EXISTS
        (
            SELECT 1 FROM dbo.BANG_GIA_PHONG WITH (HOLDLOCK)
            WHERE ma_hang = @Hang AND loai_dem = CASE WHEN @SoDemLe >= @SoDem - @SoDemLe THEN 'LE' ELSE 'THUONG' END
              AND tu_ngay <= CONVERT(date, @Moc) AND (den_ngay IS NULL OR CONVERT(date, @LucGiu) < den_ngay)
              AND luc_cap_nhat > @LucGiu
        ) THROW 53023, N'Bảng giá có thay đổi kể từ lúc giữ. Kiểm tra và báo lại cho khách.', 1;
        IF @Goi IS NOT NULL AND NOT EXISTS
        (
            SELECT 1 FROM dbo.GOI_LUU_TRU WITH (HOLDLOCK)
            WHERE ma_goi = @Goi AND ma_hang = @Hang AND trang_thai_mo_ban = 'MO_BAN'
              AND gia_goi = @GiaGoi AND (so_dem_co_dinh IS NULL OR so_dem_co_dinh = @SoDem)
        ) THROW 53023, N'Điều kiện gói đã thay đổi. Kiểm tra và báo lại cho khách.', 1;
        IF @CocBao <> dbo.ufn_TV2_TinhMucCocBao(@TongGia, @LoaiKy, @Mien)
            THROW 53023, N'Mức cọc đã báo không khớp chính sách. Cần báo lại cho khách.', 1;

        -- BR24–25. Mỗi xử lý HOAN, CAN_TRU hoặc GIU_LAI làm giảm chính khoản cọc nguồn.
        SELECT @CocCon = COALESCE(SUM(so_tien_nhan - da_xu_ly), 0),
               @SoKhoanLech = COALESCE(SUM(CASE WHEN da_xu_ly > so_tien_nhan OR sai_don > 0 THEN 1 ELSE 0 END), 0)
        FROM
        (
            SELECT k.ma_coc, CONVERT(decimal(38,0), k.so_tien_nhan) AS so_tien_nhan,
                   SUM(CONVERT(decimal(38,0), COALESCE(u.so_tien, 0))) AS da_xu_ly,
                   SUM(CASE WHEN x.ma_don <> k.ma_don THEN 1 ELSE 0 END) AS sai_don
            FROM dbo.KHOAN_COC AS k WITH (HOLDLOCK)
            LEFT JOIN dbo.XU_LY_COC AS u WITH (HOLDLOCK) ON u.ma_coc = k.ma_coc AND u.luc_xu_ly <= @Moc
            LEFT JOIN dbo.XAC_NHAN_DON AS x ON x.ma_xac_nhan = u.ma_xac_nhan
            WHERE k.ma_don = @MaDon AND k.luc_nhan <= @Moc
            GROUP BY k.ma_coc, k.so_tien_nhan
        ) AS CacKhoan;
        IF @SoKhoanLech > 0
            THROW 53026, N'Dữ liệu xử lý cọc bị lệch đơn hoặc vượt khoản gốc. Cần TV4 đối soát.', 1;
        IF @CocCon < @CocBao
            THROW 53027, N'Cọc thực nhận còn sử dụng được của đơn chưa đủ.', 1;

        -- Đọc lại đồng hồ sau khi đối soát để không chuyển lượt đã hết hạn trong lúc kiểm tra.
        SET @Moc = CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time' AS datetime2(7));
        SET @LucGhi = CONVERT(datetime2(0), CONVERT(char(19), @Moc, 126), 126);
        IF @Moc >= @HetHan
            THROW 53022, N'Lượt giữ hết hiệu lực. Cần kiểm tra lịch để giữ mới hoặc đề xuất phòng khác.', 1;

        -- Thứ tự này tương thích kiểm tra cũ của 015 và 017.
        UPDATE dbo.DON_DAT_PHONG
        SET hinh_thuc_tinh_gia = @HinhThuc, loai_ky_ap_dung = @LoaiKy, mien_coc_ap_dung = @Mien
        WHERE ma_don = @MaDon;
        INSERT dbo.XAC_NHAN_DON
            (ma_don, lan_xac_nhan, ma_giu, luc_xac_nhan, ma_nv_xac_nhan, gio_check_in_thong_bao,
             ma_goi, don_gia_dem_chot, tong_gia_chot, muc_coc_chot)
        VALUES (@MaDon, 1, @MaGiu, @LucGhi, @MaLeTan, @GioCheckInThongBao,
                @Goi, @GiaDem, @TongGia, @CocBao);
        SET @MaXacNhan = CONVERT(int, SCOPE_IDENTITY());
        UPDATE dbo.LUOT_GIU_PHONG
        SET luc_ket_thuc = @LucGhi, ly_do_ket_thuc = 'XAC_NHAN_DAT'
        WHERE ma_giu = @MaGiu;
        UPDATE dbo.DON_DAT_PHONG
        SET trang_thai = 'DA_XAC_NHAN', ma_phong_du_kien = @MaPhong
        WHERE ma_don = @MaDon;
        COMMIT TRANSACTION;

        SELECT @MaXacNhan AS ma_xac_nhan, @MaGiu AS ma_giu, @CocBao AS muc_coc_chot, @CocCon AS coc_con_su_dung;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_TV2_CheckInTrucTiep
    @MaDon int, @MaLeTan int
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

    IF @MaDon IS NULL OR @MaLeTan IS NULL THROW 53002, N'Thiếu mã đơn hoặc lễ tân.', 1;

    DECLARE @TaiNguyen nvarchar(255), @Khoa int, @LoiKhoa nvarchar(2048),
            @MaPhong int, @Hang int, @Den date, @Di date, @Moc datetime2(7), @LucGhi datetime2(0),
            @HinhThuc varchar(12), @MaXacNhan int, @DaBao datetime2(0), @GiaDem decimal(19,0),
            @Goi int, @PhieuBanGiao int, @MaChang int, @GioChuan datetime2(0);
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
        SELECT @MaPhong = ma_phong_du_kien FROM dbo.DON_DAT_PHONG WHERE ma_don = @MaDon;
        IF @MaPhong IS NULL THROW 53030, N'Đơn chưa có phòng đã giao.', 1;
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
        IF EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don = @MaDon AND trang_thai = 'DANG_SU_DUNG')
            THROW 53031, N'Đơn đã có chặng mở.', 1;
        SELECT @Hang = ma_hang, @Den = ngay_den, @Di = ngay_di, @HinhThuc = hinh_thuc_tinh_gia
        FROM dbo.DON_DAT_PHONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_don = @MaDon AND trang_thai = 'DA_XAC_NHAN' AND ma_phong_du_kien = @MaPhong
          AND loai_ky_ap_dung IS NOT NULL AND mien_coc_ap_dung IS NOT NULL;
        IF @Hang IS NULL OR EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don = @MaDon)
            THROW 53030, N'Đơn không đủ điều kiện mở chặng nhận phòng đầu tiên.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.PHONG
                       WHERE ma_phong = @MaPhong AND ma_hang = @Hang AND trang_thai_kinh_doanh = 'DANG_KINH_DOANH')
            THROW 53032, N'Phòng đã giao sai hạng hoặc ngừng kinh doanh.', 1;

        SELECT TOP (1) @MaXacNhan = x.ma_xac_nhan, @DaBao = x.gio_check_in_thong_bao,
                       @GiaDem = x.don_gia_dem_chot, @Goi = x.ma_goi
        FROM dbo.XAC_NHAN_DON AS x WITH (HOLDLOCK)
        WHERE x.ma_don = @MaDon AND x.luc_xac_nhan <= @Moc
        ORDER BY x.lan_xac_nhan DESC, x.luc_xac_nhan DESC, x.ma_xac_nhan DESC;
        IF @MaXacNhan IS NULL OR @HinhThuc IS NULL
           OR (@HinhThuc = 'THEO_DEM' AND (@GiaDem IS NULL OR @Goi IS NOT NULL))
           OR (@HinhThuc = 'THEO_GOI' AND (@GiaDem IS NOT NULL OR @Goi IS NULL))
           OR NOT EXISTS
           (
               SELECT 1 FROM dbo.XAC_NHAN_DON AS x
               LEFT JOIN dbo.LUOT_GIU_PHONG AS g ON g.ma_giu = x.ma_giu AND g.ma_don = x.ma_don
               LEFT JOIN dbo.PHUONG_AN_DOI_PHONG AS pa ON pa.ma_phuong_an = x.ma_phuong_an AND pa.ma_don = x.ma_don
               WHERE x.ma_xac_nhan = @MaXacNhan
                 AND (g.ma_phong = @MaPhong AND g.ngay_den_giu = @Den AND g.ngay_di_giu = @Di
                      AND g.ly_do_ket_thuc = 'XAC_NHAN_DAT' AND g.luc_khach_dong_y <= x.luc_xac_nhan
                      AND g.luc_ket_thuc = x.luc_xac_nhan AND g.tong_gia_da_bao = x.tong_gia_chot
                      AND g.muc_coc_da_bao = x.muc_coc_chot
                      AND (g.ma_goi = x.ma_goi OR g.ma_goi IS NULL AND x.ma_goi IS NULL)
                      OR pa.ma_phong_de_xuat = @MaPhong AND pa.tu_ngay_de_xuat = @Den AND pa.den_ngay_de_xuat = @Di
                      AND pa.ket_qua_phan_hoi = 'DONG_Y' AND pa.ket_qua_ap_dung = 'DA_AP_DUNG'
                      AND pa.luc_phan_hoi <= x.luc_xac_nhan AND pa.luc_xu_ly <= @Moc
                      AND pa.tong_gia_de_xuat = x.tong_gia_chot
                      AND (pa.ma_goi_de_xuat = x.ma_goi OR pa.ma_goi_de_xuat IS NULL AND x.ma_goi IS NULL))
           ) THROW 53033, N'Không xác minh được bản xác nhận đang áp dụng cho phòng và kỳ của đơn.', 1;

        SET @GioChuan = DATEADD(hour, 14, CONVERT(datetime2(0), @Den));
        IF @Moc < @GioChuan OR @Moc < @DaBao OR CONVERT(date, @Moc) >= @Di
            THROW 53034, N'Ngoài giờ nhận đã xác minh hoặc kỳ đã hết. Cần xử lý riêng.', 1;
        IF @Moc >= DATEADD(hour, 12, @GioChuan)
            THROW 53035, N'Đã hết hạn nhận phòng theo mốc 12 giờ của BR26.', 1;
        -- Giờ hẹn phục vụ liên lạc/no-show, không chặn khách có mặt khi đơn còn hiệu lực.

        IF EXISTS
        (
            SELECT 1
            FROM dbo.CHANG_LUU_TRU AS c
            JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
            OUTER APPLY
            (
                SELECT TOP (1) v.ma_phong_dich
                FROM dbo.VAN_HANH_PHONG AS v
                WHERE d.hinh_thuc_tinh_gia = 'THEO_GOI' AND v.loai_ban_giao = 'CHUYEN_PHONG'
                  AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
                  AND v.luc_ban_giao <= @Moc
                ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
            ) AS bg
            WHERE c.gio_vao_thuc_te <= @Moc AND (c.gio_ra_thuc_te IS NULL OR @Moc < c.gio_ra_thuc_te)
              AND COALESCE(bg.ma_phong_dich, c.ma_phong) = @MaPhong
        ) THROW 53037, N'Phòng thực tế đang có khách.', 1;

        IF EXISTS
        (
            SELECT 1 FROM dbo.VAN_HANH_PHONG AS v
            LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
            WHERE v.loai_phieu = 'BT' AND v.trang_thai = 'CHAN_LICH' AND v.luc_lap <= @Moc
              AND COALESCE(v.ma_phong, s.ma_phong) = @MaPhong
              AND v.tu_ngay < @Di AND CONVERT(date, @Moc) < v.den_ngay
        ) THROW 53038, N'Phòng bị chặn bảo trì trong kỳ còn lại.', 1;

        SELECT TOP (1) @PhieuBanGiao = v.ma_phieu_vh
        FROM dbo.VAN_HANH_PHONG AS v
        LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
        WHERE v.loai_phieu = 'BAN_GIAO' AND COALESCE(v.ma_phong, s.ma_phong) = @MaPhong
          AND v.luc_ban_giao <= @Moc
        ORDER BY v.luc_ban_giao DESC, v.ma_phieu_vh DESC;
        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.VAN_HANH_PHONG AS don
            JOIN dbo.VAN_HANH_PHONG AS bg ON bg.ma_phieu_vh = don.ma_phieu_ban_giao
            WHERE bg.ma_phieu_vh = @PhieuBanGiao
              AND don.loai_phieu = 'DON' AND don.trang_thai = 'DA_DON'
              AND don.luc_hoan_tat >= bg.luc_ban_giao AND don.luc_hoan_tat <= @Moc
              AND NOT EXISTS
              (
                  SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                  WHERE c.ma_phong = @MaPhong AND c.gio_vao_thuc_te > bg.luc_ban_giao
                    AND c.gio_vao_thuc_te <= @Moc
              )
              AND NOT EXISTS
              (
                  SELECT 1 FROM dbo.VAN_HANH_PHONG AS v
                  WHERE v.loai_ban_giao = 'CHUYEN_PHONG' AND v.ma_phong_dich = @MaPhong
                    AND v.luc_ban_giao > bg.luc_ban_giao AND v.luc_ban_giao <= @Moc
              )
        ) THROW 53039, N'Chưa có chứng cứ phòng đã dọn sau lần sử dụng gần nhất.', 1;

        -- Có thể đã chờ khóa trong lúc kiểm tra phòng; xét hạn lại ngay trước khi mở chặng.
        SET @Moc = CAST(SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time' AS datetime2(7));
        IF @Moc >= DATEADD(hour, 12, @GioChuan)
            THROW 53035, N'Đã hết hạn nhận phòng theo mốc 12 giờ của BR26.', 1;
        IF CONVERT(date, @Moc) >= @Di
            THROW 53034, N'Kỳ ở đã hết. Cần xử lý riêng.', 1;
        SET @LucGhi = CONVERT(datetime2(0), CONVERT(char(19), @Moc, 126), 126);

        INSERT dbo.CHANG_LUU_TRU
            (ma_don, ma_phong, tu_dem, den_dem, don_gia_ap_dung, trang_thai,
             gio_vao_thuc_te, hinh_thuc_bat_dau, ma_nv_mo)
        VALUES (@MaDon, @MaPhong, @Den, @Di, @GiaDem, 'DANG_SU_DUNG', @LucGhi, 'TRUC_TIEP', @MaLeTan);
        SET @MaChang = CONVERT(int, SCOPE_IDENTITY());
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = 'DANG_O' WHERE ma_don = @MaDon;
        COMMIT TRANSACTION;

        SELECT @MaChang AS ma_chang, @MaXacNhan AS ma_xac_nhan, @MaPhong AS ma_phong, @LucGhi AS gio_vao_thuc_te;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
