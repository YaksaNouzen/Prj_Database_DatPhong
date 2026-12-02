-- Phụ thuộc: 001_bang_nen.sql đến 004_giu_phong_va_phuong_an.sql.
-- UC06–09, UC23–25; BR05–08, BR21–22, BR27, BR29–31, BR37–38, BR40.
-- Đối chiếu nguồn cùng đơn, giá/cọc đã báo, thứ tự phiên bản và lịch phòng
-- được thực hiện trong giao dịch xác nhận đặt, mở chặng hoặc bàn giao.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50005, N'Migration 005 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.XAC_NHAN_DON
    (
        ma_xac_nhan int IDENTITY(1, 1) NOT NULL,
        ma_don int NOT NULL,
        lan_xac_nhan int NOT NULL,
        ma_giu int NULL,
        ma_phuong_an int NULL,
        luc_xac_nhan datetime2(0) NOT NULL,
        ma_nv_xac_nhan int NOT NULL,
        gio_check_in_thong_bao datetime2(0) NOT NULL,
        hinh_thuc_tinh_gia varchar(12) NOT NULL,
        ma_goi int NULL,
        don_gia_dem_chot decimal(19, 0) NULL,
        tong_gia_chot decimal(19, 0) NOT NULL,
        muc_coc_chot decimal(19, 0) NOT NULL,
        loai_ky_ap_dung varchar(12) NOT NULL,
        ty_le_coc_ap_dung decimal(5, 2) NOT NULL,
        moc_hoan_du_gio int NOT NULL,
        moc_hoan_mot_phan_gio int NOT NULL,
        ty_le_hoan_tu_moc_du decimal(5, 2) NOT NULL,
        ty_le_hoan_tu_moc_mot_phan decimal(5, 2) NOT NULL,
        ty_le_hoan_duoi_moc decimal(5, 2) NOT NULL,
        ty_le_hoan_loi_khach_san decimal(5, 2) NOT NULL,
        CONSTRAINT PK_XAC_NHAN_DON PRIMARY KEY (ma_xac_nhan),
        CONSTRAINT UQ_XAC_NHAN_DON_don_lan UNIQUE (ma_don, lan_xac_nhan),
        CONSTRAINT FK_XAC_NHAN_DON_DON FOREIGN KEY (ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XAC_NHAN_DON_GIU FOREIGN KEY (ma_giu)
            REFERENCES dbo.LUOT_GIU_PHONG (ma_giu) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XAC_NHAN_DON_PHUONG_AN FOREIGN KEY (ma_phuong_an)
            REFERENCES dbo.PHUONG_AN_DOI_PHONG (ma_phuong_an) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XAC_NHAN_DON_GOI FOREIGN KEY (ma_goi)
            REFERENCES dbo.GOI_LUU_TRU (ma_goi) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XAC_NHAN_DON_NHAN_VIEN FOREIGN KEY (ma_nv_xac_nhan)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_XAC_NHAN_DON_nguon CHECK
        (
            (lan_xac_nhan = 1 AND ma_giu IS NOT NULL AND ma_phuong_an IS NULL)
            OR (lan_xac_nhan > 1 AND ma_giu IS NULL AND ma_phuong_an IS NOT NULL)
        ),
        CONSTRAINT CK_XAC_NHAN_DON_hinh_thuc_gia CHECK
        (
            (hinh_thuc_tinh_gia = 'THEO_DEM' AND ma_goi IS NULL
                AND don_gia_dem_chot IS NOT NULL AND don_gia_dem_chot >= 0)
            OR (hinh_thuc_tinh_gia = 'THEO_GOI' AND ma_goi IS NOT NULL AND don_gia_dem_chot IS NULL)
        ),
        CONSTRAINT CK_XAC_NHAN_DON_tien_coc CHECK (muc_coc_chot >= 0 AND muc_coc_chot <= tong_gia_chot),
        CONSTRAINT CK_XAC_NHAN_DON_loai_ky CHECK (loai_ky_ap_dung IN ('THUONG', 'LE')),
        CONSTRAINT CK_XAC_NHAN_DON_moc_hoan CHECK
            (moc_hoan_du_gio >= moc_hoan_mot_phan_gio AND moc_hoan_mot_phan_gio >= 0),
        CONSTRAINT CK_XAC_NHAN_DON_ty_le CHECK
        (
            ty_le_coc_ap_dung BETWEEN 0 AND 100
            AND ty_le_hoan_tu_moc_du BETWEEN 0 AND 100
            AND ty_le_hoan_tu_moc_mot_phan BETWEEN 0 AND 100
            AND ty_le_hoan_duoi_moc BETWEEN 0 AND 100
            AND ty_le_hoan_loi_khach_san BETWEEN 0 AND 100
        )
    );

    CREATE UNIQUE INDEX UX_XAC_NHAN_DON_ma_giu
        ON dbo.XAC_NHAN_DON (ma_giu) WHERE ma_giu IS NOT NULL;
    CREATE UNIQUE INDEX UX_XAC_NHAN_DON_ma_phuong_an
        ON dbo.XAC_NHAN_DON (ma_phuong_an) WHERE ma_phuong_an IS NOT NULL;

    CREATE TABLE dbo.CHANG_LUU_TRU
    (
        ma_chang int IDENTITY(1, 1) NOT NULL,
        ma_don int NOT NULL,
        ma_phong int NOT NULL,
        tu_dem date NOT NULL,
        den_dem date NOT NULL,
        hinh_thuc_tinh_gia varchar(12) NOT NULL,
        don_gia_ap_dung decimal(19, 0) NULL,
        trang_thai varchar(20) NOT NULL,
        gio_vao_thuc_te datetime2(0) NOT NULL,
        gio_ra_thuc_te datetime2(0) NULL,
        hinh_thuc_bat_dau varchar(16) NOT NULL,
        ma_nv_mo int NOT NULL,
        ma_nv_dong int NULL,
        CONSTRAINT PK_CHANG_LUU_TRU PRIMARY KEY (ma_chang),
        CONSTRAINT FK_CHANG_LUU_TRU_DON FOREIGN KEY (ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_CHANG_LUU_TRU_PHONG FOREIGN KEY (ma_phong)
            REFERENCES dbo.PHONG (ma_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_CHANG_LUU_TRU_NV_MO FOREIGN KEY (ma_nv_mo)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_CHANG_LUU_TRU_NV_DONG FOREIGN KEY (ma_nv_dong)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_CHANG_LUU_TRU_ky_o CHECK (tu_dem <= den_dem),
        CONSTRAINT CK_CHANG_LUU_TRU_don_gia CHECK
        (
            (hinh_thuc_tinh_gia = 'THEO_DEM' AND don_gia_ap_dung IS NOT NULL AND don_gia_ap_dung >= 0)
            OR (hinh_thuc_tinh_gia = 'THEO_GOI' AND don_gia_ap_dung IS NULL)
        ),
        CONSTRAINT CK_CHANG_LUU_TRU_trang_thai CHECK
        (
            (trang_thai = 'DANG_SU_DUNG' AND gio_ra_thuc_te IS NULL AND ma_nv_dong IS NULL)
            OR (trang_thai = 'DA_KET_THUC' AND gio_ra_thuc_te IS NOT NULL
                AND gio_ra_thuc_te >= gio_vao_thuc_te AND ma_nv_dong IS NOT NULL)
        ),
        CONSTRAINT CK_CHANG_LUU_TRU_bat_dau CHECK
        (
            hinh_thuc_bat_dau IN ('TRUC_TIEP', 'TU_XA')
            OR (hinh_thuc_bat_dau = 'CHUYEN_PHONG' AND hinh_thuc_tinh_gia = 'THEO_DEM')
            OR (hinh_thuc_bat_dau = 'GIA_HAN' AND hinh_thuc_tinh_gia = 'THEO_DEM'
                AND (trang_thai = 'DA_KET_THUC' OR tu_dem < den_dem))
        )
    );

    CREATE UNIQUE INDEX UX_CHANG_LUU_TRU_don_dang_su_dung
        ON dbo.CHANG_LUU_TRU (ma_don) WHERE trang_thai = 'DANG_SU_DUNG';

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
