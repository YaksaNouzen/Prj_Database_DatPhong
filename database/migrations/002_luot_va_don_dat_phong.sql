-- Phụ thuộc: 001_bang_nen.sql.
-- UC01, UC02, UC03, UC04, UC06; BR01, BR03, BR05, BR18, BR34.
-- Tạo lượt kèm đơn đầu tiên và kiểm tra lịch, hạng phòng, bản xác nhận
-- thuộc giao dịch nghiệp vụ khi các bảng liên quan đã có.
USE [HotelBooking];
GO

IF DB_NAME() <> N'HotelBooking'
    THROW 50002, N'Migration 002 phải chạy trong cơ sở dữ liệu HotelBooking.', 1;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.LUOT_LUU_TRU
    (
        ma_luot int IDENTITY(1, 1) NOT NULL,
        ma_khach int NOT NULL,
        CONSTRAINT PK_LUOT_LUU_TRU PRIMARY KEY (ma_luot),
        CONSTRAINT FK_LUOT_LUU_TRU_KHACH_HANG FOREIGN KEY (ma_khach)
            REFERENCES dbo.KHACH_HANG (ma_khach) ON DELETE NO ACTION ON UPDATE NO ACTION
    );

    CREATE TABLE dbo.DON_DAT_PHONG
    (
        ma_don int IDENTITY(1, 1) NOT NULL,
        ma_luot int NOT NULL,
        ma_hang int NOT NULL,
        ngay_den date NOT NULL,
        ngay_di date NOT NULL,
        trang_thai varchar(24) NOT NULL
            CONSTRAINT DF_DON_DAT_PHONG_trang_thai DEFAULT ('CHO_XEP'),
        ma_phong_du_kien int NULL,
        thoi_diem_dong datetime2(0) NULL,
        ly_do_dong varchar(50) NULL,
        ma_nv_dong int NULL,
        CONSTRAINT PK_DON_DAT_PHONG PRIMARY KEY (ma_don),
        CONSTRAINT UQ_DON_DAT_PHONG_luot_don UNIQUE (ma_luot, ma_don),
        CONSTRAINT FK_DON_DAT_PHONG_LUOT_LUU_TRU FOREIGN KEY (ma_luot)
            REFERENCES dbo.LUOT_LUU_TRU (ma_luot) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_DON_DAT_PHONG_HANG_PHONG FOREIGN KEY (ma_hang)
            REFERENCES dbo.HANG_PHONG (ma_hang) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_DON_DAT_PHONG_PHONG FOREIGN KEY (ma_phong_du_kien)
            REFERENCES dbo.PHONG (ma_phong) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT FK_DON_DAT_PHONG_NHAN_VIEN FOREIGN KEY (ma_nv_dong)
            REFERENCES dbo.NHAN_VIEN (ma_nhan_vien) ON DELETE NO ACTION ON UPDATE NO ACTION,
        CONSTRAINT CK_DON_DAT_PHONG_ky_o CHECK (ngay_den < ngay_di),
        CONSTRAINT CK_DON_DAT_PHONG_trang_thai CHECK
        (
            trang_thai IN
            (
                'CHO_XEP', 'CHO_KHACH_XAC_NHAN', 'CHO_LE_TAN_XAC_NHAN', 'DA_XAC_NHAN',
                'DANG_O', 'DA_TRA', 'DA_HUY', 'NO_SHOW'
            )
        ),
        CONSTRAINT CK_DON_DAT_PHONG_phong_da_xac_nhan CHECK
            (trang_thai <> 'DA_XAC_NHAN' OR ma_phong_du_kien IS NOT NULL),
        CONSTRAINT CK_DON_DAT_PHONG_thong_tin_dong CHECK
        (
            (trang_thai IN ('DA_TRA', 'DA_HUY', 'NO_SHOW')
                AND thoi_diem_dong IS NOT NULL AND ly_do_dong IS NOT NULL)
            OR
            (trang_thai NOT IN ('DA_TRA', 'DA_HUY', 'NO_SHOW')
                AND thoi_diem_dong IS NULL AND ly_do_dong IS NULL AND ma_nv_dong IS NULL)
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
