-- Phụ thuộc: 001_bang_nen.sql đến 003_yeu_cau_su_co_va_goi.sql.
-- UC05, UC06, UC21, UC24; BR02–04, BR21–22, BR28–29, BR37–40.
-- Khả dụng, một lượt giữ còn hạn trên mỗi đơn và dữ liệu cùng đơn
-- cần được kiểm tra dưới khóa đơn và phòng trong giao dịch nghiệp vụ.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50004, N'Migration 004 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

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

    CREATE TABLE dbo.LUOT_GIU_PHONG
    (
        ma_giu int IDENTITY(1, 1) NOT NULL,
        ma_don int NOT NULL,
        ma_phong int NOT NULL,
        ngay_den_giu date NOT NULL,
        ngay_di_giu date NOT NULL,
        ma_le_tan int NOT NULL,
        luc_giu datetime2(0) NOT NULL,
        luc_het_han datetime2(0) NOT NULL,
        hinh_thuc_tinh_gia varchar(12) NOT NULL,
        ma_goi int NULL,
        don_gia_dem_da_bao decimal(19, 0) NULL,
        tong_gia_da_bao decimal(19, 0) NOT NULL,
        muc_coc_da_bao decimal(19, 0) NOT NULL,
        luc_khach_dong_y datetime2(0) NULL,
        luc_ket_thuc datetime2(0) NULL,
        ly_do_ket_thuc varchar(50) NULL,
        CONSTRAINT PK_LUOT_GIU_PHONG PRIMARY KEY (ma_giu),
        CONSTRAINT FK_LUOT_GIU_PHONG_DON_DAT_PHONG FOREIGN KEY (ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_LUOT_GIU_PHONG_PHONG FOREIGN KEY (ma_phong)
            REFERENCES dbo.PHONG (ma_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_LUOT_GIU_PHONG_NHAN_VIEN FOREIGN KEY (ma_le_tan)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_LUOT_GIU_PHONG_GOI FOREIGN KEY (ma_goi)
            REFERENCES dbo.GOI_LUU_TRU (ma_goi) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_LUOT_GIU_PHONG_ky_o CHECK (ngay_den_giu < ngay_di_giu),
        CONSTRAINT CK_LUOT_GIU_PHONG_han_giu CHECK (DATEDIFF_BIG(second, luc_giu, luc_het_han) = 1800),
        CONSTRAINT CK_LUOT_GIU_PHONG_bao_gia CHECK
        (
            (hinh_thuc_tinh_gia = 'THEO_DEM' AND ma_goi IS NULL
                AND don_gia_dem_da_bao IS NOT NULL AND don_gia_dem_da_bao >= 0
                AND tong_gia_da_bao = DATEDIFF(day, ngay_den_giu, ngay_di_giu) * don_gia_dem_da_bao)
            OR
            (hinh_thuc_tinh_gia = 'THEO_GOI' AND ma_goi IS NOT NULL AND don_gia_dem_da_bao IS NULL)
        ),
        CONSTRAINT CK_LUOT_GIU_PHONG_tien_coc CHECK
            (muc_coc_da_bao >= 0 AND muc_coc_da_bao <= tong_gia_da_bao),
        CONSTRAINT CK_LUOT_GIU_PHONG_khach_dong_y CHECK
        (
            luc_khach_dong_y IS NULL
            OR (luc_khach_dong_y >= luc_giu AND luc_khach_dong_y < luc_het_han
                AND (luc_ket_thuc IS NULL OR luc_khach_dong_y <= luc_ket_thuc))
        ),
        CONSTRAINT CK_LUOT_GIU_PHONG_ket_thuc CHECK
        (
            (luc_ket_thuc IS NULL AND ly_do_ket_thuc IS NULL)
            OR
            (luc_ket_thuc IS NOT NULL AND ly_do_ket_thuc IS NOT NULL
                AND ((ly_do_ket_thuc = 'HET_HAN_GIU' AND luc_ket_thuc = luc_het_han)
                    OR (ly_do_ket_thuc <> 'HET_HAN_GIU' AND luc_ket_thuc >= luc_giu AND luc_ket_thuc < luc_het_han)))
        ),
        CONSTRAINT CK_LUOT_GIU_PHONG_xac_nhan_dat CHECK
            (ly_do_ket_thuc IS NULL OR ly_do_ket_thuc <> 'XAC_NHAN_DAT' OR luc_khach_dong_y IS NOT NULL)
    );

    CREATE UNIQUE INDEX UX_LUOT_GIU_PHONG_don_xac_nhan
        ON dbo.LUOT_GIU_PHONG (ma_don) WHERE ly_do_ket_thuc = 'XAC_NHAN_DAT';

    CREATE TABLE dbo.PHUONG_AN_DOI_PHONG
    (
        ma_phuong_an int IDENTITY(1, 1) NOT NULL,
        ma_don int NOT NULL,
        ma_yeu_cau_doi int NULL,
        ma_su_co int NULL,
        ma_phong_de_xuat int NOT NULL,
        tu_ngay_de_xuat date NOT NULL,
        den_ngay_de_xuat date NOT NULL,
        hinh_thuc_tinh_gia varchar(12) NOT NULL,
        ma_goi_de_xuat int NULL,
        don_gia_dem_de_xuat decimal(19, 0) NULL,
        tong_gia_de_xuat decimal(19, 0) NOT NULL,
        ma_nv_de_xuat int NOT NULL,
        luc_de_xuat datetime2(0) NOT NULL,
        ket_qua_phan_hoi varchar(24) NULL,
        luc_phan_hoi datetime2(0) NULL,
        ket_qua_ap_dung varchar(24) NULL,
        luc_xu_ly datetime2(0) NULL,
        ma_nv_xu_ly int NULL,
        ly_do_khong_ap_dung nvarchar(1000) NULL,
        CONSTRAINT PK_PHUONG_AN_DOI_PHONG PRIMARY KEY (ma_phuong_an),
        CONSTRAINT FK_PHUONG_AN_DOI_PHONG_DON FOREIGN KEY (ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHUONG_AN_DOI_PHONG_YEU_CAU FOREIGN KEY (ma_yeu_cau_doi)
            REFERENCES dbo.YEU_CAU_THAY_DOI (ma_yeu_cau_doi) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHUONG_AN_DOI_PHONG_SU_CO FOREIGN KEY (ma_su_co)
            REFERENCES dbo.SU_CO_PHONG (ma_su_co) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHUONG_AN_DOI_PHONG_PHONG FOREIGN KEY (ma_phong_de_xuat)
            REFERENCES dbo.PHONG (ma_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHUONG_AN_DOI_PHONG_GOI FOREIGN KEY (ma_goi_de_xuat)
            REFERENCES dbo.GOI_LUU_TRU (ma_goi) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHUONG_AN_DOI_PHONG_NV_DE_XUAT FOREIGN KEY (ma_nv_de_xuat)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_PHUONG_AN_DOI_PHONG_NV_XU_LY FOREIGN KEY (ma_nv_xu_ly)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_PHUONG_AN_DOI_PHONG_ky_o CHECK (tu_ngay_de_xuat < den_ngay_de_xuat),
        CONSTRAINT CK_PHUONG_AN_DOI_PHONG_bao_gia CHECK
        (
            tong_gia_de_xuat >= 0 AND
            ((hinh_thuc_tinh_gia = 'THEO_DEM' AND ma_goi_de_xuat IS NULL
                AND don_gia_dem_de_xuat IS NOT NULL AND don_gia_dem_de_xuat >= 0
                AND tong_gia_de_xuat = DATEDIFF(day, tu_ngay_de_xuat, den_ngay_de_xuat) * don_gia_dem_de_xuat)
            OR
            (hinh_thuc_tinh_gia = 'THEO_GOI' AND ma_goi_de_xuat IS NOT NULL AND don_gia_dem_de_xuat IS NULL))
        ),
        CONSTRAINT CK_PHUONG_AN_DOI_PHONG_phan_hoi CHECK
        (
            (ket_qua_phan_hoi IS NULL AND luc_phan_hoi IS NULL)
            OR
            (ket_qua_phan_hoi IS NOT NULL AND ket_qua_phan_hoi IN ('DONG_Y', 'TU_CHOI')
                AND luc_phan_hoi IS NOT NULL AND luc_phan_hoi >= luc_de_xuat)
        ),
        CONSTRAINT CK_PHUONG_AN_DOI_PHONG_ap_dung CHECK
        (
            (ket_qua_ap_dung IS NULL AND luc_xu_ly IS NULL AND ma_nv_xu_ly IS NULL AND ly_do_khong_ap_dung IS NULL)
            OR
            (ket_qua_ap_dung IS NOT NULL AND luc_xu_ly IS NOT NULL AND ma_nv_xu_ly IS NOT NULL
                AND luc_xu_ly >= luc_de_xuat AND (luc_phan_hoi IS NULL OR luc_xu_ly >= luc_phan_hoi)
                AND ((ket_qua_ap_dung = 'DA_AP_DUNG' AND ket_qua_phan_hoi IS NOT NULL
                        AND ket_qua_phan_hoi = 'DONG_Y' AND ly_do_khong_ap_dung IS NULL)
                    OR (ket_qua_ap_dung = 'KHONG_AP_DUNG' AND ly_do_khong_ap_dung IS NOT NULL)))
        )
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
