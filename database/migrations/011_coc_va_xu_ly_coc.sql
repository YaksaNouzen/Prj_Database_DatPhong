-- Phụ thuộc: 001_bang_nen.sql đến 010_hoa_don_tong_va_khoan_thu.sql.
-- UC14, UC22; BR21–25, BR28–29, BR31–32, BR38.
-- Giao dịch xử lý kiểm tra đúng đơn và bản xác nhận, đọc lại số dư cọc
-- cùng công nợ hóa đơn, rồi ghi kết quả dưới khóa tương ứng.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50011, N'Migration 011 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.KHOAN_COC
    (
        ma_coc int IDENTITY(1, 1) NOT NULL,
        ma_don int NOT NULL,
        ma_giao_dich_coc varchar(100) NOT NULL,
        so_tien_nhan decimal(19, 0) NOT NULL,
        phuong_thuc varchar(24) NOT NULL,
        luc_nhan datetime2(0) NOT NULL,
        ma_nv_nhan int NOT NULL,
        CONSTRAINT PK_KHOAN_COC PRIMARY KEY (ma_coc),
        CONSTRAINT UQ_KHOAN_COC_giao_dich UNIQUE (ma_giao_dich_coc),
        CONSTRAINT FK_KHOAN_COC_DON FOREIGN KEY (ma_don)
            REFERENCES dbo.DON_DAT_PHONG (ma_don) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_KHOAN_COC_NV_NHAN FOREIGN KEY (ma_nv_nhan)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_KHOAN_COC_giao_dich CHECK (LEN(ma_giao_dich_coc) > 0),
        CONSTRAINT CK_KHOAN_COC_so_tien CHECK (so_tien_nhan > 0)
    );

    CREATE TABLE dbo.XU_LY_COC
    (
        ma_xu_ly_coc int IDENTITY(1, 1) NOT NULL,
        ma_coc int NOT NULL,
        ma_giao_dich_xu_ly varchar(100) NOT NULL,
        loai_xu_ly varchar(12) NOT NULL,
        so_tien decimal(19, 0) NOT NULL,
        ly_do nvarchar(1000) NOT NULL,
        luc_xu_ly datetime2(0) NOT NULL,
        ma_nv_xu_ly int NOT NULL,
        ma_xac_nhan int NULL,
        ma_hoa_don_tong int NULL,
        ma_hoa_don_phong int NULL,
        CONSTRAINT PK_XU_LY_COC PRIMARY KEY (ma_xu_ly_coc),
        CONSTRAINT UQ_XU_LY_COC_giao_dich UNIQUE (ma_giao_dich_xu_ly),
        CONSTRAINT FK_XU_LY_COC_KHOAN_COC FOREIGN KEY (ma_coc)
            REFERENCES dbo.KHOAN_COC (ma_coc) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XU_LY_COC_NV_XU_LY FOREIGN KEY (ma_nv_xu_ly)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XU_LY_COC_XAC_NHAN FOREIGN KEY (ma_xac_nhan)
            REFERENCES dbo.XAC_NHAN_DON (ma_xac_nhan) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG FOREIGN KEY (ma_hoa_don_tong, ma_hoa_don_phong)
            REFERENCES dbo.CHI_TIET_HOA_DON_TONG (ma_hoa_don_tong, ma_hoa_don_phong)
            ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_XU_LY_COC_giao_dich CHECK (LEN(ma_giao_dich_xu_ly) > 0),
        CONSTRAINT CK_XU_LY_COC_ly_do CHECK (LEN(ly_do) > 0),
        CONSTRAINT CK_XU_LY_COC_so_tien CHECK (so_tien > 0),
        CONSTRAINT CK_XU_LY_COC_hoa_don CHECK
        (
            (loai_xu_ly = 'CAN_TRU' AND ma_hoa_don_tong IS NOT NULL AND ma_hoa_don_phong IS NOT NULL)
            OR (loai_xu_ly IN ('HOAN', 'GIU_LAI') AND ma_hoa_don_tong IS NULL AND ma_hoa_don_phong IS NULL)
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
