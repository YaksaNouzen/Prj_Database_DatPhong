/*
    TV3 - 3 stored procedure va 2 function (ban du thao theo ERD)
    Database muc tieu: HotelBooking

    CAN DOI CHIEU DDL TRUOC KHI CHAY:
    - Nhanh feature/employees chua co DDL chinh thuc. Ten cot lay tu
      ERD_NhanVien_TV3.png, truy van QTV3_20_TruyVanNghiepVu.sql va view TV3.
    - Cac kieu du lieu INT, DECIMAL(19,3), DECIMAL(19,4), NVARCHAR va
      DATETIME2(0), cung gia dinh ma_* la INT IDENTITY, chi la de xuat.
    - Ma loai/trang thai 'XUAT', 'DA_GHI_SO', 'DA_XAC_NHAN' chua duoc xac nhan.
    - SP xuat kho gia dinh VAT_TU.so_luong_ton la so ton chuan va cap nhat
      truong nay cung giao dich. Chua co xac nhan tu chu so huu mo hinh.
    - SP tiep nhan chi phan cong nhan vien cho phieu da ton tai. ERD chua co
      bang phan cong rieng, tap trang thai hop le hay quy tac xung dot lich.
    - Khong co script nao duoc chay; can review TV2 (phieu/phong/chang), TV4
      (phat sinh/hoa don) va TV5 (ho so nhan vien/danh muc) truoc khi ap dung.

    Luu y: ten SP giu dung theo yeu cau TV3; SQL Server khuyen tranh tien to
    'sp_' cho thu tuc tu dinh nghia do tien to nay duoc dung cho system proc.
*/

USE [HotelBooking];
GO

/* ================================================================
   PROCEDURE 1 - Tiep nhan/phân cong mot phieu van hanh da co
   ================================================================ */
CREATE OR ALTER PROCEDURE dbo.sp_TV3_TiepNhanCongViec
    @MaPhieuVH int,
    @MaPhong int,
    @MaNhanVien int,
    @LoaiPhieu nvarchar(30)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaPhieuVH IS NULL OR @MaPhieuVH <= 0
       OR @MaPhong IS NULL OR @MaPhong <= 0
       OR @MaNhanVien IS NULL OR @MaNhanVien <= 0
       OR NULLIF(LTRIM(RTRIM(@LoaiPhieu)), N'') IS NULL
    BEGIN
        THROW 51001, N'Tham so ma phieu, ma phong, ma nhan vien va loai phieu phai hop le.', 1;
    END;

    DECLARE @TuMoGiaoDich bit = 0;
    DECLARE @SavepointName varchar(32) = 'TV3_TiepNhanCongViec';

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @TuMoGiaoDich = 1;
        END
        ELSE
            SAVE TRANSACTION @SavepointName;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.NHAN_VIEN AS nv WITH (UPDLOCK, HOLDLOCK)
            WHERE nv.ma_nhan_vien = @MaNhanVien
        )
        BEGIN
            THROW 51002, N'Khong tim thay nhan vien.', 1;
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.PHONG AS p WITH (UPDLOCK, HOLDLOCK)
            WHERE p.ma_phong = @MaPhong
        )
        BEGIN
            THROW 51003, N'Khong tim thay phong.', 1;
        END;

        /*
            Chua co can cu de tao phieu moi hay chuyen trang thai.
            Thu tuc chi nhan phieu co san va gan nguoi phu trach neu chua
            hoan tat; khong ghi gia tri trang_thai do ma trang thai chua chot.
        */
        UPDATE vp WITH (UPDLOCK, ROWLOCK)
        SET vp.ma_nhan_vien = @MaNhanVien
        FROM dbo.VAN_HANH_PHONG AS vp
        WHERE vp.ma_phieu_vh = @MaPhieuVH
          AND vp.ma_phong = @MaPhong
          AND vp.loai_phieu = @LoaiPhieu
          AND vp.thoi_diem_hoan_thanh IS NULL
          AND (vp.ma_nhan_vien IS NULL OR vp.ma_nhan_vien = @MaNhanVien);

        IF @@ROWCOUNT <> 1
        BEGIN
            THROW 51004, N'Phieu khong ton tai, khong khop phong/loai, da hoan tat hoac da giao cho nhan vien khac.', 1;
        END;

        IF @TuMoGiaoDich = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @TuMoGiaoDich = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        ELSE IF @TuMoGiaoDich = 0 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION @SavepointName;
        THROW;
    END CATCH;
END;
GO

/* ================================================================
   PROCEDURE 2 - Lap chung tu xuat kho va tru ton nguyen tu
   ================================================================ */
CREATE OR ALTER PROCEDURE dbo.sp_TV3_TaoPhieuXuatKho
    @MaNhanVien int,
    @MaVatTu int,
    @SoLuong decimal(19,3),
    @LyDo nvarchar(500),
    @CanCu nvarchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaNhanVien IS NULL OR @MaNhanVien <= 0
       OR @MaVatTu IS NULL OR @MaVatTu <= 0
       OR @SoLuong IS NULL OR @SoLuong <= 0
       OR NULLIF(LTRIM(RTRIM(@LyDo)), N'') IS NULL
       OR NULLIF(LTRIM(RTRIM(@CanCu)), N'') IS NULL
    BEGIN
        THROW 51101, N'Ma nhan vien, ma vat tu, so luong duong, ly do va can cu la bat buoc.', 1;
    END;

    DECLARE @TonHienTai decimal(19,3);
    DECLARE @MaChungTuMoi int;
    DECLARE @TuMoGiaoDich bit = 0;
    DECLARE @SavepointName varchar(32) = 'TV3_TaoPhieuXuatKho';

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @TuMoGiaoDich = 1;
        END
        ELSE
            SAVE TRANSACTION @SavepointName;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.NHAN_VIEN AS nv WITH (UPDLOCK, HOLDLOCK)
            WHERE nv.ma_nhan_vien = @MaNhanVien
        )
        BEGIN
            THROW 51102, N'Khong tim thay nhan vien lap chung tu.', 1;
        END;

        /* Khoa dong vat tu de cac luot xuat cung ma vat tu duoc tuan tu hoa. */
        SELECT @TonHienTai = CONVERT(decimal(19,3), vt.so_luong_ton)
        FROM dbo.VAT_TU AS vt WITH (UPDLOCK, HOLDLOCK)
        WHERE vt.ma_vat_tu = @MaVatTu;

        IF @@ROWCOUNT <> 1
        BEGIN
            THROW 51103, N'Khong tim thay vat tu.', 1;
        END;

        IF @TonHienTai IS NULL OR @TonHienTai < @SoLuong
        BEGIN
            THROW 51104, N'Ton kho khong du de xuat so luong yeu cau.', 1;
        END;

        /* Cap nhat ton va ghi chung tu/dong kho trong cung transaction. */
        UPDATE dbo.VAT_TU
        SET so_luong_ton = so_luong_ton - @SoLuong
        WHERE ma_vat_tu = @MaVatTu
          AND so_luong_ton >= @SoLuong;

        IF @@ROWCOUNT <> 1
        BEGIN
            THROW 51105, N'Ton kho da thay doi hoac khong du; giao dich xuat bi huy.', 1;
        END;

        /*
            GIA DINH DDL: ma_chung_tu la IDENTITY; ma_dong_kho tu sinh.
            GIA DINH MA: loai_chung_tu='XUAT', trang_thai='DA_GHI_SO'.
        */
        INSERT INTO dbo.CHUNG_TU_KHO
        (
            ma_nhan_vien,
            loai_chung_tu,
            thoi_diem_lap,
            ly_do,
            can_cu,
            trang_thai
        )
        VALUES
        (
            @MaNhanVien,
            N'XUAT',
            SYSDATETIME(),
            @LyDo,
            @CanCu,
            N'DA_GHI_SO'
        );

        SET @MaChungTuMoi = CONVERT(int, SCOPE_IDENTITY());

        INSERT INTO dbo.CT_CHUNG_TU_KHO
        (
            ma_chung_tu,
            ma_vat_tu,
            so_luong
        )
        VALUES
        (
            @MaChungTuMoi,
            @MaVatTu,
            @SoLuong
        );

        IF @TuMoGiaoDich = 1
            COMMIT TRANSACTION;

        SELECT @MaChungTuMoi AS ma_chung_tu;
    END TRY
    BEGIN CATCH
        IF @TuMoGiaoDich = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        ELSE IF @TuMoGiaoDich = 0 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION @SavepointName;
        THROW;
    END CATCH;
END;
GO

/* ================================================================
   PROCEDURE 3 - Ghi nhan va xac nhan phat sinh tinh phi
   ================================================================ */
CREATE OR ALTER PROCEDURE dbo.sp_TV3_XacNhanPhatSinh
    @MaChang int,
    @MaNhanVien int,
    @SoLuong decimal(19,3),
    @MaDichVu int = NULL,
    @MaDongKho int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaChang IS NULL OR @MaChang <= 0
       OR @MaNhanVien IS NULL OR @MaNhanVien <= 0
       OR @SoLuong IS NULL OR @SoLuong <= 0
       OR ((@MaDichVu IS NULL AND @MaDongKho IS NULL)
           OR (@MaDichVu IS NOT NULL AND @MaDongKho IS NOT NULL))
    BEGIN
        THROW 51201, N'Nhap chang, nhan vien, so luong duong va dung mot nguon dich vu/ dong kho.', 1;
    END;

    DECLARE @DonGia decimal(19,4);
    DECLARE @SoLuongNguon decimal(19,3);
    DECLARE @MaPhatSinhMoi int;
    DECLARE @TuMoGiaoDich bit = 0;
    DECLARE @SavepointName varchar(32) = 'TV3_XacNhanPhatSinh';

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @TuMoGiaoDich = 1;
        END
        ELSE
            SAVE TRANSACTION @SavepointName;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.CHANG_LUU_TRU AS cl WITH (UPDLOCK, HOLDLOCK)
            WHERE cl.ma_chang = @MaChang
        )
        BEGIN
            THROW 51202, N'Khong tim thay chang luu tru.', 1;
        END;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.NHAN_VIEN AS nv WITH (UPDLOCK, HOLDLOCK)
            WHERE nv.ma_nhan_vien = @MaNhanVien
        )
        BEGIN
            THROW 51203, N'Khong tim thay nhan vien ghi nhan.', 1;
        END;

        IF @MaDichVu IS NOT NULL
        BEGIN
            IF NOT EXISTS
            (
                SELECT 1
                FROM dbo.DICH_VU AS dv WITH (UPDLOCK, HOLDLOCK)
                WHERE dv.ma_dich_vu = @MaDichVu
            )
            BEGIN
                THROW 51204, N'Khong tim thay dich vu.', 1;
            END;

            SELECT @DonGia = CONVERT(decimal(19,4), dv.don_gia_hien_hanh)
            FROM dbo.DICH_VU AS dv WITH (UPDLOCK, HOLDLOCK)
            WHERE dv.ma_dich_vu = @MaDichVu
              AND dv.tinh_phi = 1
              AND dv.don_gia_hien_hanh IS NOT NULL;

            IF @DonGia IS NULL
            BEGIN
                THROW 51205, N'Dich vu khong tinh phi hoac chua co don gia.', 1;
            END;
        END;

        IF @MaDongKho IS NOT NULL
        BEGIN
            /*
                Nguon kho phai la dong xuat kho, vat tu tinh phi va du so luong.
                Ma 'XUAT' la gia dinh can doi chieu voi DDL/du lieu danh muc.
            */
            IF NOT EXISTS
            (
                SELECT 1
                FROM dbo.CT_CHUNG_TU_KHO AS dk WITH (UPDLOCK, HOLDLOCK)
                INNER JOIN dbo.CHUNG_TU_KHO AS ct WITH (UPDLOCK, HOLDLOCK)
                    ON ct.ma_chung_tu = dk.ma_chung_tu
                WHERE dk.ma_dong_kho = @MaDongKho
                  AND ct.loai_chung_tu = N'XUAT'
            )
            BEGIN
                THROW 51206, N'Khong tim thay dong chung tu xuat kho hop le.', 1;
            END;

            IF EXISTS
            (
                SELECT 1
                FROM dbo.PHAT_SINH_CHANG AS ps WITH (UPDLOCK, HOLDLOCK)
                WHERE ps.ma_dong_kho = @MaDongKho
            )
            BEGIN
                THROW 51207, N'Dong xuat kho nay da duoc gan vao phat sinh khac.', 1;
            END;

            SELECT
                @SoLuongNguon = CONVERT(decimal(19,3), dk.so_luong),
                @DonGia = CONVERT(decimal(19,4), vt.don_gia_hien_hanh)
            FROM dbo.CT_CHUNG_TU_KHO AS dk WITH (UPDLOCK, HOLDLOCK)
            INNER JOIN dbo.CHUNG_TU_KHO AS ct WITH (UPDLOCK, HOLDLOCK)
                ON ct.ma_chung_tu = dk.ma_chung_tu
            INNER JOIN dbo.VAT_TU AS vt WITH (UPDLOCK, HOLDLOCK)
                ON vt.ma_vat_tu = dk.ma_vat_tu
            WHERE dk.ma_dong_kho = @MaDongKho
              AND ct.loai_chung_tu = N'XUAT'
              AND vt.tinh_phi = 1;

            IF @SoLuongNguon IS NULL
            BEGIN
                THROW 51208, N'Vat tu cua dong xuat kho khong duoc danh dau tinh phi.', 1;
            END;

            IF @DonGia IS NULL
            BEGIN
                THROW 51209, N'Vat tu tinh phi chua co don gia hien hanh.', 1;
            END;

            IF @SoLuong > @SoLuongNguon
            BEGIN
                THROW 51210, N'So luong phat sinh vuot so luong tren dong xuat kho.', 1;
            END;
        END;

        /*
            GIA DINH DDL: ma_phat_sinh la IDENTITY.
            GIA DINH MA: trang_thai='DA_XAC_NHAN'. Gia duoc sao chep tai thoi diem ghi.
            Khong truy cap/cap nhat HOA_DON_PHONG hay CT_HOA_DON_PHONG cua TV4.
        */
        INSERT INTO dbo.PHAT_SINH_CHANG
        (
            ma_chang,
            ma_nhan_vien,
            ma_dich_vu,
            ma_dong_kho,
            so_luong,
            don_gia_chot,
            tinh_phi,
            trang_thai,
            thoi_diem_ghi_nhan
        )
        VALUES
        (
            @MaChang,
            @MaNhanVien,
            @MaDichVu,
            @MaDongKho,
            @SoLuong,
            @DonGia,
            1,
            N'DA_XAC_NHAN',
            SYSDATETIME()
        );

        SET @MaPhatSinhMoi = CONVERT(int, SCOPE_IDENTITY());

        IF @TuMoGiaoDich = 1
            COMMIT TRANSACTION;

        SELECT @MaPhatSinhMoi AS ma_phat_sinh;
    END TRY
    BEGIN CATCH
        IF @TuMoGiaoDich = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        ELSE IF @TuMoGiaoDich = 0 AND XACT_STATE() = 1
            ROLLBACK TRANSACTION @SavepointName;
        THROW;
    END CATCH;
END;
GO

/* ================================================================
   FUNCTION 1 - Ton hien tai cua vat tu
   ================================================================ */
CREATE OR ALTER FUNCTION dbo.fn_TV3_TinhTonKho
(
    @MaVatTu int
)
RETURNS decimal(19,3)
AS
BEGIN
    /*
        Gia dinh ton chuan: VAT_TU.so_luong_ton.
        Tra NULL neu khong tim thay ma vat tu (hoac cot ton dang NULL).
        Kieu tra ve de xuat, can doi chieu kieu DDL truoc khi ap dung.
    */
    DECLARE @Ton decimal(19,3);

    SELECT @Ton = CONVERT(decimal(19,3), vt.so_luong_ton)
    FROM dbo.VAT_TU AS vt
    WHERE vt.ma_vat_tu = @MaVatTu;

    RETURN @Ton;
END;
GO

/* ================================================================
   FUNCTION 2 - Tong chi phi da xac nhan cua mot chang
   ================================================================ */
CREATE OR ALTER FUNCTION dbo.fn_TV3_TinhChiPhiPhatSinh
(
    @MaChang int
)
RETURNS decimal(38,4)
AS
BEGIN
    /*
        Chi tinh phat sinh co tinh_phi=1 va trang_thai='DA_XAC_NHAN'.
        Ma trang thai va kieu tra ve la gia dinh; can doi chieu voi TV4.
        Khong JOIN sang hoa don, tranh nhan dong chi tiet hoa don.
        Chang chua co phat sinh du dieu kien tra ve 0; chang khong ton tai
        hien cung tra ve 0 vi function scalar khong co thong tin DDL de phan biet.
    */
    DECLARE @TongChiPhi decimal(38,4);

    SELECT @TongChiPhi = COALESCE
    (
        SUM
        (
            CONVERT(decimal(19,4), ps.so_luong)
            * CONVERT(decimal(19,4), ps.don_gia_chot)
        ),
        CONVERT(decimal(38,4), 0)
    )
    FROM dbo.PHAT_SINH_CHANG AS ps
    WHERE ps.ma_chang = @MaChang
      AND ps.tinh_phi = 1
      AND ps.trang_thai = N'DA_XAC_NHAN';

    RETURN @TongChiPhi;
END;
GO
