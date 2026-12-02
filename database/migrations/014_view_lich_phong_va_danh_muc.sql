-- Phụ thuộc: 001_bang_nen.sql đến 013_danh_muc_quan_ly_va_kiem_toan.sql.
-- UC01, UC05, UC11, UC17; BR01–04, BR11, BR20, BR35, BR37.
-- LICH_PHONG dùng khoảng nửa mở. Luồng giao phòng còn kiểm tra tình trạng
-- sử dụng thực tế và việc dọn trong cùng giao dịch với thao tác giao phòng.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50014, N'Migration 014 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

BEGIN TRY
    BEGIN TRANSACTION;

    EXEC(N'CREATE VIEW dbo.LICH_PHONG
    AS
    WITH GioKhachSan AS
    (
        SELECT CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7)) AS hien_tai
    )
    SELECT g.ma_phong,
           CAST(''GIU_TAM'' AS varchar(24)) AS nguon_chan,
           g.ngay_den_giu AS tu_ngay,
           g.ngay_di_giu AS den_ngay,
           g.luc_het_han,
           CAST(''DANG_GIU'' AS varchar(24)) AS trang_thai
    FROM dbo.LUOT_GIU_PHONG AS g
    CROSS JOIN GioKhachSan AS gio
    WHERE g.luc_ket_thuc IS NULL AND g.luc_giu <= gio.hien_tai AND gio.hien_tai < g.luc_het_han

    UNION ALL

    SELECT d.ma_phong_du_kien, ''DON_DAT_PHONG'', d.ngay_den, d.ngay_di,
           CAST(NULL AS datetime2(0)), d.trang_thai
    FROM dbo.DON_DAT_PHONG AS d
    WHERE d.trang_thai = ''DA_XAC_NHAN'' AND NOT EXISTS
    (
        SELECT 1 FROM dbo.CHANG_LUU_TRU AS c WHERE c.ma_don = d.ma_don
    )

    UNION ALL

    SELECT COALESCE(b.ma_phong_dich, c.ma_phong), ''CHANG_LUU_TRU'',
           COALESCE(b.ngay_doi_lich, c.tu_dem), c.den_dem, CAST(NULL AS datetime2(0)), c.trang_thai
    FROM dbo.CHANG_LUU_TRU AS c
    CROSS JOIN GioKhachSan AS gio
    OUTER APPLY
    (
        SELECT TOP (1) v.ma_phong_dich, v.ngay_doi_lich
        FROM dbo.VAN_HANH_PHONG AS v
        WHERE c.hinh_thuc_tinh_gia = ''THEO_GOI'' AND v.loai_phieu = ''BAN_GIAO''
            AND v.loai_ban_giao = ''CHUYEN_PHONG'' AND v.ma_chang = c.ma_chang
            AND v.ma_chang_dich = c.ma_chang AND v.luc_ban_giao <= gio.hien_tai
        ORDER BY v.lan_ban_giao DESC
    ) AS b
    WHERE c.trang_thai = ''DANG_SU_DUNG'' AND COALESCE(b.ngay_doi_lich, c.tu_dem) < c.den_dem

    UNION ALL

    SELECT v.ma_phong, ''BAO_TRI'', v.tu_ngay, v.den_ngay, CAST(NULL AS datetime2(0)), v.trang_thai
    FROM dbo.VAN_HANH_PHONG AS v
    WHERE v.loai_phieu = ''BT'' AND v.trang_thai = ''CHAN_LICH'';');

    EXEC(N'CREATE VIEW dbo.VAT_TU_DICH_VU
    AS
    SELECT CAST(''VAT_TU'' AS varchar(12)) AS loai_nguon,
           ma_vat_tu AS ma_mat_hang,
           ten_vat_tu AS ten_mat_hang,
           co_tinh_phi,
           gia_ban_hien_hanh AS gia_hien_hanh
    FROM dbo.VAT_TU

    UNION ALL

    SELECT ''DICH_VU'', ma_dich_vu, ten_dich_vu, co_tinh_phi, gia_hien_hanh
    FROM dbo.DICH_VU;');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
