/* TV3 programmable objects aligned to origin/main schema.
   Review compatibility with the deployed migration before execution. */
USE [HotelBooking];
GO

-- Gan nhan vien phu trach cho phieu VAN_HANH_PHONG da ton tai.
CREATE OR ALTER PROCEDURE dbo.sp_TV3_TiepNhanCongViec
    @MaPhieuVH int,
    @MaNhanVien int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @MaPhieuVH IS NULL OR @MaPhieuVH <= 0 OR @MaNhanVien IS NULL OR @MaNhanVien <= 0
        THROW 51001, N'Ma phieu va ma nhan vien phai la so duong.', 1;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WITH (UPDLOCK,HOLDLOCK)
                       WHERE ma_nhan_vien=@MaNhanVien AND trang_thai='HOAT_DONG')
            THROW 51002, N'Nhan vien khong ton tai hoac dang vo hieu.', 1;
        UPDATE dbo.VAN_HANH_PHONG WITH (UPDLOCK,ROWLOCK)
        SET ma_nv_phu_trach=@MaNhanVien
        WHERE ma_phieu_vh=@MaPhieuVH AND loai_phieu IN ('DON','BT')
          AND luc_hoan_tat IS NULL;
        IF @@ROWCOUNT <> 1
            THROW 51003, N'Phieu khong ton tai, khong thuoc loai DON/BT hoac da hoan tat.', 1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- Lap chung tu XUAT da ghi so. Trigger cap nhat ton nguyen tu mot lan.
CREATE OR ALTER PROCEDURE dbo.sp_TV3_TaoPhieuXuatKho
    @MaNhanVien int,
    @MaVatTu int,
    @SoLuong decimal(12,3),
    @LyDo nvarchar(1000)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @MaNhanVien IS NULL OR @MaVatTu IS NULL OR @SoLuong IS NULL OR @SoLuong <= 0
       OR NULLIF(LTRIM(RTRIM(@LyDo)),N'') IS NULL
        THROW 51101, N'Thong tin chung tu khong hop le.', 1;
    DECLARE @MaChungTu int, @LucLap datetime2(0)=CONVERT(datetime2(0),SYSDATETIME());
    BEGIN TRY
        BEGIN TRANSACTION;
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WITH (UPDLOCK,HOLDLOCK)
                       WHERE ma_nhan_vien=@MaNhanVien AND trang_thai='HOAT_DONG')
            THROW 51102, N'Nghi nhan vien lap khong ton tai hoac dang vo hieu.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.VAT_TU WITH (UPDLOCK,HOLDLOCK)
                       WHERE ma_vat_tu=@MaVatTu)
            THROW 51103, N'Khong tim thay vat tu.', 1;
        INSERT dbo.CHUNG_TU_KHO(loai_chung_tu,ly_do,ma_nv_lap,luc_lap,trang_thai,luc_ghi_so)
        VALUES('XUAT',@LyDo,@MaNhanVien,@LucLap,'DA_GHI_SO',@LucLap);
        SET @MaChungTu=CONVERT(int,SCOPE_IDENTITY());
        INSERT dbo.CHI_TIET_CHUNG_TU_KHO(ma_chung_tu,ma_vat_tu,so_luong)
        VALUES(@MaChungTu,@MaVatTu,@SoLuong);
        -- trg_TV3_KiemSoatXuatKho la noi duy nhat tru VAT_TU.so_luong_ton.
        COMMIT TRANSACTION;
        SELECT @MaChungTu AS ma_chung_tu;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- Xac nhan mot phat sinh dang cho; gia ap dung duoc chot o luc tao dong.
CREATE OR ALTER PROCEDURE dbo.sp_TV3_XacNhanPhatSinh
    @MaPhatSinh int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @MaPhatSinh IS NULL OR @MaPhatSinh <= 0
        THROW 51201, N'Ma phat sinh phai la so duong.', 1;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE ps WITH (UPDLOCK,ROWLOCK)
        SET trang_thai='DA_XAC_NHAN', luc_xac_nhan=CONVERT(datetime2(0),SYSDATETIME())
        FROM dbo.PHAT_SINH_CHANG AS ps
        WHERE ps.ma_phat_sinh=@MaPhatSinh AND ps.trang_thai='CHO_XAC_NHAN'
          AND ((ps.ma_dich_vu IS NOT NULL AND EXISTS
                (SELECT 1 FROM dbo.DICH_VU dv WHERE dv.ma_dich_vu=ps.ma_dich_vu
                  AND (ps.thuoc_goi=1 OR (dv.co_tinh_phi=1 AND ps.tinh_phi=1
                                         AND dv.gia_hien_hanh=ps.don_gia_ap_dung))))
            OR (ps.ma_dong_kho IS NOT NULL AND EXISTS
                (SELECT 1 FROM dbo.CHI_TIET_CHUNG_TU_KHO dk
                 JOIN dbo.CHUNG_TU_KHO ct ON ct.ma_chung_tu=dk.ma_chung_tu
                 JOIN dbo.VAT_TU vt ON vt.ma_vat_tu=dk.ma_vat_tu
                 WHERE dk.ma_dong_kho=ps.ma_dong_kho AND ct.loai_chung_tu='XUAT'
                   AND ct.trang_thai='DA_GHI_SO' AND ct.luc_ghi_so IS NOT NULL
                   AND ps.so_luong<=dk.so_luong
                   AND (ps.thuoc_goi=1 OR (vt.co_tinh_phi=1 AND ps.tinh_phi=1
                                           AND vt.gia_ban_hien_hanh=ps.don_gia_ap_dung)))));
        IF @@ROWCOUNT <> 1
            THROW 51202, N'Phat sinh khong ton tai, khong cho xac nhan hoac nguon khong hop le.', 1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

-- Nguon ton chuan theo schema la VAT_TU.so_luong_ton; NULL neu ma khong ton tai.
CREATE OR ALTER FUNCTION dbo.fn_TV3_TinhTonKho(@MaVatTu int)
RETURNS decimal(12,3)
AS
BEGIN
    DECLARE @Ton decimal(12,3);
    SELECT @Ton=so_luong_ton FROM dbo.VAT_TU WHERE ma_vat_tu=@MaVatTu;
    RETURN @Ton;
END;
GO

-- Chi tinh chi phi phat sinh da xac nhan, tinh phi va ngoai goi.
CREATE OR ALTER FUNCTION dbo.fn_TV3_TinhChiPhiPhatSinh(@MaChang int)
RETURNS decimal(38,3)
AS
BEGIN
    DECLARE @Tong decimal(38,3);
    SELECT @Tong=COALESCE(SUM(CONVERT(decimal(32,3),ps.so_luong*ps.don_gia_ap_dung)),0)
    FROM dbo.PHAT_SINH_CHANG AS ps
    WHERE ps.ma_chang=@MaChang AND ps.trang_thai='DA_XAC_NHAN'
      AND ps.tinh_phi=1 AND ps.thuoc_goi=0;
    RETURN @Tong;
END;
GO

/* Assumptions / limits:
   - Procedure 1 assigns an existing DON/BT ticket; conflict/overlap policy is
     not encoded because business rules do not define scheduling collisions.
   - Procedure 2 models one material line per call and writes a posted voucher.
     The set-based trigger is the sole stock decrement authority. Confirm this
     posting workflow with the schema owners before deployment.
   - Procedure 3 confirms an already-created pending row. Package quota and
     authorization to confirm need TV2/business policy; no invoice tables are
     changed. Types/statuses are from the official schema and TV4 workflow. */
