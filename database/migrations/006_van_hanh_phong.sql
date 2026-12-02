-- Phụ thuộc: 001_bang_nen.sql đến 005_xac_nhan_va_chang_luu_tru.sql.
-- UC08, UC10, UC11; BR07, BR10–11, BR32, BR35–37, BR41.
-- Giao dịch vận hành kiểm tra loại phiếu đích của DON, phòng của sự cố,
-- chặng cùng đơn, lịch khả dụng và tạo bàn giao kèm việc dọn.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50006, N'Migration 006 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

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

    CREATE TABLE dbo.VAN_HANH_PHONG
    (
        ma_phieu_vh int IDENTITY(1, 1) NOT NULL,
        loai_phieu varchar(12) NOT NULL,
        ma_phong int NULL,
        ma_phong_dich int NULL,
        ma_chang int NULL,
        ma_chang_dich int NULL,
        ma_su_co int NULL,
        ma_phieu_ban_giao int NULL,
        ma_nv_lap int NOT NULL,
        luc_lap datetime2(0) NOT NULL,
        loai_ban_giao varchar(16) NULL,
        lan_ban_giao int NULL,
        luc_ban_giao datetime2(0) NULL,
        ngay_doi_lich date NULL,
        loai_chan varchar(16) NULL,
        tu_ngay date NULL,
        den_ngay date NULL,
        trang_thai varchar(20) NULL,
        ma_nv_phu_trach int NULL,
        ma_nv_hoan_tat int NULL,
        luc_hoan_tat datetime2(0) NULL,
        ghi_chu nvarchar(1000) NULL,
        CONSTRAINT PK_VAN_HANH_PHONG PRIMARY KEY (ma_phieu_vh),
        CONSTRAINT FK_VAN_HANH_PHONG_PHONG FOREIGN KEY (ma_phong)
            REFERENCES dbo.PHONG (ma_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_VAN_HANH_PHONG_PHONG_DICH FOREIGN KEY (ma_phong_dich)
            REFERENCES dbo.PHONG (ma_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_VAN_HANH_PHONG_CHANG FOREIGN KEY (ma_chang)
            REFERENCES dbo.CHANG_LUU_TRU (ma_chang) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_VAN_HANH_PHONG_CHANG_DICH FOREIGN KEY (ma_chang_dich)
            REFERENCES dbo.CHANG_LUU_TRU (ma_chang) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_VAN_HANH_PHONG_SU_CO FOREIGN KEY (ma_su_co)
            REFERENCES dbo.SU_CO_PHONG (ma_su_co) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_VAN_HANH_PHONG_BAN_GIAO FOREIGN KEY (ma_phieu_ban_giao)
            REFERENCES dbo.VAN_HANH_PHONG (ma_phieu_vh) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_VAN_HANH_PHONG_NV_LAP FOREIGN KEY (ma_nv_lap)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_VAN_HANH_PHONG_NV_PHU_TRACH FOREIGN KEY (ma_nv_phu_trach)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_VAN_HANH_PHONG_NV_HOAN_TAT FOREIGN KEY (ma_nv_hoan_tat)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_VAN_HANH_PHONG_loai CHECK (loai_phieu IN ('BAN_GIAO', 'DON', 'BT')),
        CONSTRAINT CK_VAN_HANH_PHONG_hoan_tat CHECK
        (
            (ma_nv_hoan_tat IS NULL AND luc_hoan_tat IS NULL)
            OR (ma_nv_hoan_tat IS NOT NULL AND luc_hoan_tat IS NOT NULL AND luc_hoan_tat >= luc_lap)
        ),
        CONSTRAINT CK_VAN_HANH_PHONG_du_lieu_ban_giao CHECK
        (
            (loai_phieu = 'BAN_GIAO' AND ma_phong IS NOT NULL AND ma_chang IS NOT NULL
                AND loai_ban_giao IS NOT NULL AND lan_ban_giao IS NOT NULL AND lan_ban_giao > 0
                AND luc_ban_giao IS NOT NULL
                AND ((loai_ban_giao = 'CHUYEN_PHONG' AND ma_phong_dich IS NOT NULL AND ma_phong_dich <> ma_phong
                        AND ma_chang_dich IS NOT NULL AND ngay_doi_lich IS NOT NULL)
                    OR (loai_ban_giao = 'TRA_PHONG' AND ma_phong_dich IS NULL
                        AND ma_chang_dich IS NULL AND ngay_doi_lich IS NULL)))
            OR (loai_phieu <> 'BAN_GIAO' AND ma_chang IS NULL AND ma_chang_dich IS NULL AND ma_phong_dich IS NULL
                AND loai_ban_giao IS NULL AND lan_ban_giao IS NULL AND luc_ban_giao IS NULL AND ngay_doi_lich IS NULL)
        ),
        CONSTRAINT CK_VAN_HANH_PHONG_du_lieu_don CHECK
        (
            (loai_phieu = 'DON' AND ma_phieu_ban_giao IS NOT NULL AND ma_phieu_ban_giao <> ma_phieu_vh
                AND ma_phong IS NULL AND ma_su_co IS NULL AND trang_thai IS NOT NULL
                AND ((trang_thai = 'DA_DON' AND luc_hoan_tat IS NOT NULL)
                    OR (trang_thai IN ('CHO_DON', 'DANG_DON') AND luc_hoan_tat IS NULL)))
            OR (loai_phieu <> 'DON' AND ma_phieu_ban_giao IS NULL AND ma_nv_phu_trach IS NULL)
        ),
        CONSTRAINT CK_VAN_HANH_PHONG_du_lieu_bao_tri CHECK
        (
            (loai_phieu = 'BT' AND ma_phong IS NOT NULL
                AND tu_ngay IS NOT NULL AND den_ngay IS NOT NULL AND tu_ngay < den_ngay
                AND ghi_chu IS NOT NULL AND LEN(ghi_chu) > 0 AND loai_chan IS NOT NULL AND trang_thai IS NOT NULL
                AND (loai_chan = 'THONG_THUONG' OR (loai_chan = 'KHAN_CAP' AND ma_su_co IS NOT NULL))
                AND ((trang_thai = 'CHAN_LICH' AND luc_hoan_tat IS NULL)
                    OR (trang_thai IN ('DA_KET_THUC', 'DA_HUY') AND luc_hoan_tat IS NOT NULL)))
            OR (loai_phieu <> 'BT' AND tu_ngay IS NULL AND den_ngay IS NULL AND loai_chan IS NULL)
        ),
        CONSTRAINT CK_VAN_HANH_PHONG_trang_thai_ban_giao CHECK
            (loai_phieu <> 'BAN_GIAO' OR (trang_thai IS NULL AND luc_hoan_tat IS NULL))
    );

    CREATE UNIQUE INDEX UX_VAN_HANH_PHONG_chang_lan_ban_giao
        ON dbo.VAN_HANH_PHONG (ma_chang, lan_ban_giao) WHERE loai_phieu = 'BAN_GIAO';
    CREATE UNIQUE INDEX UX_VAN_HANH_PHONG_phieu_don
        ON dbo.VAN_HANH_PHONG (ma_phieu_ban_giao) WHERE ma_phieu_ban_giao IS NOT NULL;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
