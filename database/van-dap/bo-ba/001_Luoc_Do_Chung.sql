-- SSMS: Chọn DB rỗng VanDap_Fixture_<mã> hoặc VanDap_Bench_<mã>. F5 toàn tệp. Mở tab riêng, chọn cùng DB, chạy 002 (dữ liệu mẫu) rồi 003 (nghiệp vụ và 5 chỉ mục đo).
-- Mục lục theo TV và loại. Ctrl+F dấu [mã] để tới mục.
-- TV1 | Bảng | B-KHACH_HANG | KHACH_HANG — Tạo bảng KHACH_HANG và các ràng buộc khai báo tại bảng.
-- TV1 | Bảng | B-PHAN_HOI | PHAN_HOI — Tạo bảng PHAN_HOI và các ràng buộc khai báo tại bảng.
-- TV1 | Bảng | B-YEU_CAU_THAY_DOI | YEU_CAU_THAY_DOI — Tạo bảng YEU_CAU_THAY_DOI và các ràng buộc khai báo tại bảng.
-- TV1 | Chỉ mục nền | I-UX_KHACH_HANG_email | UX_KHACH_HANG_email — Bảo đảm duy nhất cho khóa UX_KHACH_HANG_email của bảng KHACH_HANG theo điều kiện bên dưới.
-- TV1 | Chỉ mục nền | I-UX_KHACH_HANG_so_giay_to | UX_KHACH_HANG_so_giay_to — Bảo đảm duy nhất cho khóa UX_KHACH_HANG_so_giay_to của bảng KHACH_HANG theo điều kiện bên dưới.
-- TV1 | Chỉ mục nền | I-UX_KHACH_HANG_sql_login | UX_KHACH_HANG_sql_login — Bảo đảm duy nhất cho khóa UX_KHACH_HANG_sql_login của bảng KHACH_HANG theo điều kiện bên dưới.
-- TV2 | Bảng | B-CHANG_LUU_TRU | CHANG_LUU_TRU — Tạo bảng CHANG_LUU_TRU và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-DON_DAT_PHONG | DON_DAT_PHONG — Tạo bảng DON_DAT_PHONG và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-LICH_SU_LIEN_HE | LICH_SU_LIEN_HE — Tạo bảng LICH_SU_LIEN_HE và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-LUOT_GIU_PHONG | LUOT_GIU_PHONG — Tạo bảng LUOT_GIU_PHONG và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-LUOT_LUU_TRU | LUOT_LUU_TRU — Tạo bảng LUOT_LUU_TRU và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-PHUONG_AN_DOI_PHONG | PHUONG_AN_DOI_PHONG — Tạo bảng PHUONG_AN_DOI_PHONG và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-XAC_NHAN_DON | XAC_NHAN_DON — Tạo bảng XAC_NHAN_DON và các ràng buộc khai báo tại bảng.
-- TV2 | Chỉ mục nền | I-IX_VD_PhuongAn_YeuCau | IX_VD_PhuongAn_YeuCau — Tra các phương án của một yêu cầu để kiểm khóa nguồn.
-- TV2 | Chỉ mục nền | I-UX_CHANG_LUU_TRU_don_dang_su_dung | UX_CHANG_LUU_TRU_don_dang_su_dung — Bảo đảm duy nhất cho khóa UX_CHANG_LUU_TRU_don_dang_su_dung của bảng CHANG_LUU_TRU theo điều kiện bên dưới.
-- TV2 | Chỉ mục nền | I-UX_LUOT_GIU_PHONG_don_giu | UX_LUOT_GIU_PHONG_don_giu — Bảo đảm duy nhất cho khóa UX_LUOT_GIU_PHONG_don_giu của bảng LUOT_GIU_PHONG theo điều kiện bên dưới.
-- TV2 | Chỉ mục nền | I-UX_LUOT_GIU_PHONG_don_xac_nhan | UX_LUOT_GIU_PHONG_don_xac_nhan — Bảo đảm duy nhất cho khóa UX_LUOT_GIU_PHONG_don_xac_nhan của bảng LUOT_GIU_PHONG theo điều kiện bên dưới.
-- TV2 | Chỉ mục nền | I-UX_XAC_NHAN_DON_ma_giu | UX_XAC_NHAN_DON_ma_giu — Bảo đảm duy nhất cho khóa UX_XAC_NHAN_DON_ma_giu của bảng XAC_NHAN_DON theo điều kiện bên dưới.
-- TV2 | Chỉ mục nền | I-UX_XAC_NHAN_DON_ma_phuong_an | UX_XAC_NHAN_DON_ma_phuong_an — Bảo đảm duy nhất cho khóa UX_XAC_NHAN_DON_ma_phuong_an của bảng XAC_NHAN_DON theo điều kiện bên dưới.
-- TV2 | FK bổ sung | FK-FK_PHUONG_AN_DOI_PHONG_YEU_CAU | FK_PHUONG_AN_DOI_PHONG_YEU_CAU — Kiểm liên kết của bảng PHUONG_AN_DOI_PHONG với khóa đích khai báo bên dưới.
-- TV2 | FK bổ sung | FK-FK_XAC_NHAN_DON_GIU | FK_XAC_NHAN_DON_GIU — Kiểm liên kết của bảng XAC_NHAN_DON với khóa đích khai báo bên dưới.
-- TV2 | FK bổ sung | FK-FK_XAC_NHAN_DON_PHUONG_AN | FK_XAC_NHAN_DON_PHUONG_AN — Kiểm liên kết của bảng XAC_NHAN_DON với khóa đích khai báo bên dưới.
-- TV3 | Bảng | B-CHI_TIET_CHUNG_TU_KHO | CHI_TIET_CHUNG_TU_KHO — Tạo bảng CHI_TIET_CHUNG_TU_KHO và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-CHUNG_TU_KHO | CHUNG_TU_KHO — Tạo bảng CHUNG_TU_KHO và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-DICH_VU | DICH_VU — Tạo bảng DICH_VU và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-PHAT_SINH_CHANG | PHAT_SINH_CHANG — Tạo bảng PHAT_SINH_CHANG và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-SU_CO_PHONG | SU_CO_PHONG — Tạo bảng SU_CO_PHONG và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-VAN_HANH_PHONG | VAN_HANH_PHONG — Tạo bảng VAN_HANH_PHONG và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-VAT_TU | VAT_TU — Tạo bảng VAT_TU và các ràng buộc khai báo tại bảng.
-- TV3 | Chỉ mục nền | I-UX_PHAT_SINH_CHANG_ma_dong_kho | UX_PHAT_SINH_CHANG_ma_dong_kho — Bảo đảm duy nhất cho khóa UX_PHAT_SINH_CHANG_ma_dong_kho của bảng PHAT_SINH_CHANG theo điều kiện bên dưới.
-- TV3 | Chỉ mục nền | I-UX_VAN_HANH_PHONG_chang_lan_ban_giao | UX_VAN_HANH_PHONG_chang_lan_ban_giao — Bảo đảm duy nhất cho khóa UX_VAN_HANH_PHONG_chang_lan_ban_giao của bảng VAN_HANH_PHONG theo điều kiện bên dưới.
-- TV3 | Chỉ mục nền | I-UX_VAN_HANH_PHONG_phieu_don | UX_VAN_HANH_PHONG_phieu_don — Bảo đảm duy nhất cho khóa UX_VAN_HANH_PHONG_phieu_don của bảng VAN_HANH_PHONG theo điều kiện bên dưới.
-- TV4 | Bảng | B-CHI_TIET_HOA_DON_PHONG | CHI_TIET_HOA_DON_PHONG — Tạo bảng CHI_TIET_HOA_DON_PHONG và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-CHI_TIET_HOA_DON_TONG | CHI_TIET_HOA_DON_TONG — Tạo bảng CHI_TIET_HOA_DON_TONG và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-DIEU_CHINH_HOA_DON | DIEU_CHINH_HOA_DON — Tạo bảng DIEU_CHINH_HOA_DON và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-HOA_DON_PHONG | HOA_DON_PHONG — Tạo bảng HOA_DON_PHONG và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-HOA_DON_TONG | HOA_DON_TONG — Tạo bảng HOA_DON_TONG và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-KHOAN_COC | KHOAN_COC — Tạo bảng KHOAN_COC và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-KHOAN_THU | KHOAN_THU — Tạo bảng KHOAN_THU và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-PHAN_BO_THU | PHAN_BO_THU — Tạo bảng PHAN_BO_THU và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-XU_LY_COC | XU_LY_COC — Tạo bảng XU_LY_COC và các ràng buộc khai báo tại bảng.
-- TV4 | Chỉ mục nền | I-UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh | UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh — Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới.
-- TV4 | Chỉ mục nền | I-UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi | UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi — Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới.
-- TV4 | Chỉ mục nền | I-UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem | UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem — Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới.
-- TV5 | Bảng | B-BANG_GIA_PHONG | BANG_GIA_PHONG — Tạo bảng BANG_GIA_PHONG và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-BO_PHAN | BO_PHAN — Tạo bảng BO_PHAN và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-BOI_THUONG_SU_CO | BOI_THUONG_SU_CO — Tạo bảng BOI_THUONG_SU_CO và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-CHI_TIET_GOI | CHI_TIET_GOI — Tạo bảng CHI_TIET_GOI và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-GOI_LUU_TRU | GOI_LUU_TRU — Tạo bảng GOI_LUU_TRU và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-HANG_PHONG | HANG_PHONG — Tạo bảng HANG_PHONG và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-LICH_NGAY_LE | LICH_NGAY_LE — Tạo bảng LICH_NGAY_LE và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-NHAN_VIEN | NHAN_VIEN — Tạo bảng NHAN_VIEN và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-NHAT_KY_KIEM_TOAN | NHAT_KY_KIEM_TOAN — Tạo bảng NHAT_KY_KIEM_TOAN và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-PHAN_CONG_VAI_TRO | PHAN_CONG_VAI_TRO — Tạo bảng PHAN_CONG_VAI_TRO và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-PHONG | PHONG — Tạo bảng PHONG và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-VAI_TRO | VAI_TRO — Tạo bảng VAI_TRO và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-XU_LY_SU_CO | XU_LY_SU_CO — Tạo bảng XU_LY_SU_CO và các ràng buộc khai báo tại bảng.
-- TV5 | Chỉ mục nền | I-UX_BOI_THUONG_SU_CO_ma_voucher | UX_BOI_THUONG_SU_CO_ma_voucher — Bảo đảm duy nhất cho khóa UX_BOI_THUONG_SU_CO_ma_voucher của bảng BOI_THUONG_SU_CO theo điều kiện bên dưới.
-- TV5 | Chỉ mục nền | I-UX_NHAN_VIEN_sql_login | UX_NHAN_VIEN_sql_login — Bảo đảm duy nhất cho khóa UX_NHAN_VIEN_sql_login của bảng NHAN_VIEN theo điều kiện bên dưới.
-- TV5 | FK bổ sung | FK-FK_XU_LY_SU_CO_PHUONG_AN | FK_XU_LY_SU_CO_PHUONG_AN — Kiểm liên kết của bảng XU_LY_SU_CO với khóa đích khai báo bên dưới.
SET NOEXEC OFF;
GO
IF (DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]_%' AND DB_NAME() NOT LIKE 'VanDap[_]Bench[_]_%')
 OR EXISTS(SELECT 1 FROM sys.tables WHERE is_ms_shipped=0)
 OR EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'VanDap.Schema')
BEGIN
 RAISERROR(N'001 cần DB vấn đáp mới và rỗng. Chọn đúng DB rồi chạy lại.',16,1);
 SET NOEXEC ON;
END;
GO
-- HotelBooking | Phần 1: Tạo bảng theo TV, mốc 021.
-- Chạy trên DB rỗng; thứ tự bảng theo phụ thuộc khóa ngoại.
-- Phần chỉ mục và FK bổ sung đã được ghép ngay dưới phần tạo bảng.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

IF DB_NAME() IN (N'master', N'tempdb', N'model', N'msdb')
   OR EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
    THROW 52410, N'File 001 chỉ chạy trên cơ sở dữ liệu đồ án rỗng. Kiểm tra ô chọn database trong SSMS.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

-- TV5 · Quản lý | BO_PHAN
-- TV5 | BO_PHAN | Tạo bảng BO_PHAN và các ràng buộc khai báo tại bảng. [B-BO_PHAN]
CREATE TABLE [dbo].[BO_PHAN] (
    [ma_bo_phan] [int] IDENTITY(1,1) NOT NULL,
    [ten_bo_phan] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_BO_PHAN] PRIMARY KEY CLUSTERED (	[ma_bo_phan] ASC)
);


-- TV3 · Vận hành khách sạn | DICH_VU
-- TV3 | DICH_VU | Tạo bảng DICH_VU và các ràng buộc khai báo tại bảng. [B-DICH_VU]
CREATE TABLE [dbo].[DICH_VU] (
    [ma_dich_vu] [int] IDENTITY(1,1) NOT NULL,
    [ten_dich_vu] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [don_vi_tinh] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [co_tinh_phi] [bit] NOT NULL,
    [gia_hien_hanh] [decimal](19, 0) NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_DICH_VU] PRIMARY KEY CLUSTERED (	[ma_dich_vu] ASC),
    CONSTRAINT [CK_DICH_VU_gia] CHECK  (([gia_hien_hanh] IS NULL OR [gia_hien_hanh]>=(0))),
    CONSTRAINT [CK_DICH_VU_gia_khi_tinh_phi] CHECK  (([co_tinh_phi]=(0) OR [gia_hien_hanh] IS NOT NULL))
);


-- TV5 · Quản lý | HANG_PHONG
-- TV5 | HANG_PHONG | Tạo bảng HANG_PHONG và các ràng buộc khai báo tại bảng. [B-HANG_PHONG]
CREATE TABLE [dbo].[HANG_PHONG] (
    [ma_hang] [int] IDENTITY(1,1) NOT NULL,
    [ten_hang] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_HANG_PHONG] PRIMARY KEY CLUSTERED (	[ma_hang] ASC),
    CONSTRAINT [CK_HANG_PHONG_trang_thai] CHECK  (([trang_thai]='NGUNG_BAN' OR [trang_thai]='MO_BAN'))
);


-- TV5 · Quản lý | GOI_LUU_TRU
-- TV5 | GOI_LUU_TRU | Tạo bảng GOI_LUU_TRU và các ràng buộc khai báo tại bảng. [B-GOI_LUU_TRU]
CREATE TABLE [dbo].[GOI_LUU_TRU] (
    [ma_goi] [int] IDENTITY(1,1) NOT NULL,
    [ma_hang] [int] NOT NULL,
    [ten_goi] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [phien_ban] [int] NOT NULL,
    [so_dem_co_dinh] [int] NULL,
    [gia_goi] [decimal](19, 0) NOT NULL,
    [trang_thai_mo_ban] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_GOI_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_goi] ASC),
    CONSTRAINT [CK_GOI_LUU_TRU_gia] CHECK  (([gia_goi]>=(0))),
    CONSTRAINT [CK_GOI_LUU_TRU_mo_ban] CHECK  (([trang_thai_mo_ban]='NGUNG_BAN' OR [trang_thai_mo_ban]='MO_BAN')),
    CONSTRAINT [CK_GOI_LUU_TRU_phien_ban] CHECK  (([phien_ban]>(0))),
    CONSTRAINT [CK_GOI_LUU_TRU_so_dem] CHECK  (([so_dem_co_dinh] IS NULL OR [so_dem_co_dinh]>(0))),
    CONSTRAINT [FK_GOI_LUU_TRU_HANG_PHONG] FOREIGN KEY([ma_hang]) REFERENCES [dbo].[HANG_PHONG] ([ma_hang])
);


-- TV5 · Quản lý | CHI_TIET_GOI
-- TV5 | CHI_TIET_GOI | Tạo bảng CHI_TIET_GOI và các ràng buộc khai báo tại bảng. [B-CHI_TIET_GOI]
CREATE TABLE [dbo].[CHI_TIET_GOI] (
    [ma_goi] [int] NOT NULL,
    [ma_dich_vu] [int] NOT NULL,
    [so_luong_kem] [decimal](12, 3) NULL,
    CONSTRAINT [PK_CHI_TIET_GOI] PRIMARY KEY CLUSTERED (	[ma_goi] ASC,
    [ma_dich_vu] ASC),
    CONSTRAINT [CK_CHI_TIET_GOI_so_luong] CHECK  (([so_luong_kem] IS NULL OR [so_luong_kem]>(0))),
    CONSTRAINT [FK_CHI_TIET_GOI_DICH_VU] FOREIGN KEY([ma_dich_vu]) REFERENCES [dbo].[DICH_VU] ([ma_dich_vu]),
    CONSTRAINT [FK_CHI_TIET_GOI_GOI_LUU_TRU] FOREIGN KEY([ma_goi]) REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi])
);


-- TV1 · Khách hàng | KHACH_HANG
-- TV1 | KHACH_HANG | Tạo bảng KHACH_HANG và các ràng buộc khai báo tại bảng. [B-KHACH_HANG]
CREATE TABLE [dbo].[KHACH_HANG] (
    [ma_khach] [int] IDENTITY(1,1) NOT NULL,
    [ho_ten] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_dien_thoai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [email] [nvarchar](254) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [so_giay_to] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [sql_login] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_KHACH_HANG] PRIMARY KEY CLUSTERED (	[ma_khach] ASC),
    CONSTRAINT [UQ_KHACH_HANG_so_dien_thoai] UNIQUE NONCLUSTERED (	[so_dien_thoai] ASC),
    CONSTRAINT [CK_KHACH_HANG_trang_thai] CHECK  (([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG'))
);


-- TV2 · Lễ tân | LUOT_LUU_TRU
-- TV2 | LUOT_LUU_TRU | Tạo bảng LUOT_LUU_TRU và các ràng buộc khai báo tại bảng. [B-LUOT_LUU_TRU]
CREATE TABLE [dbo].[LUOT_LUU_TRU] (
    [ma_luot] [int] IDENTITY(1,1) NOT NULL,
    [ma_khach] [int] NOT NULL,
    CONSTRAINT [PK_LUOT_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_luot] ASC),
    CONSTRAINT [FK_LUOT_LUU_TRU_KHACH_HANG] FOREIGN KEY([ma_khach]) REFERENCES [dbo].[KHACH_HANG] ([ma_khach])
);


-- TV5 · Quản lý | NHAN_VIEN
-- TV5 | NHAN_VIEN | Tạo bảng NHAN_VIEN và các ràng buộc khai báo tại bảng. [B-NHAN_VIEN]
CREATE TABLE [dbo].[NHAN_VIEN] (
    [ma_nhan_vien] [int] IDENTITY(1,1) NOT NULL,
    [ho_ten] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [sql_login] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_NHAN_VIEN] PRIMARY KEY CLUSTERED (	[ma_nhan_vien] ASC),
    CONSTRAINT [CK_NHAN_VIEN_trang_thai] CHECK  (([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG'))
);


-- TV5 · Quản lý | BANG_GIA_PHONG
-- TV5 | BANG_GIA_PHONG | Tạo bảng BANG_GIA_PHONG và các ràng buộc khai báo tại bảng. [B-BANG_GIA_PHONG]
CREATE TABLE [dbo].[BANG_GIA_PHONG] (
    [ma_gia] [int] IDENTITY(1,1) NOT NULL,
    [ma_hang] [int] NOT NULL,
    [loai_dem] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [tu_ngay] [date] NOT NULL,
    [den_ngay] [date] NULL,
    [don_gia] [decimal](19, 0) NOT NULL,
    [ma_nv_cap_nhat] [int] NOT NULL,
    [luc_cap_nhat] [datetime2](0) NOT NULL,
    CONSTRAINT [PK_BANG_GIA_PHONG] PRIMARY KEY CLUSTERED (	[ma_gia] ASC),
    CONSTRAINT [UQ_BANG_GIA_PHONG_hang_loai_tu] UNIQUE NONCLUSTERED (	[ma_hang] ASC,
    [loai_dem] ASC,
    [tu_ngay] ASC),
    CONSTRAINT [CK_BANG_GIA_PHONG_don_gia] CHECK  (([don_gia]>=(0))),
    CONSTRAINT [CK_BANG_GIA_PHONG_hieu_luc] CHECK  (([den_ngay] IS NULL OR [den_ngay]>[tu_ngay])),
    CONSTRAINT [CK_BANG_GIA_PHONG_loai_dem] CHECK  (([loai_dem]='LE' OR [loai_dem]='THUONG')),
    CONSTRAINT [FK_BANG_GIA_PHONG_HANG] FOREIGN KEY([ma_hang]) REFERENCES [dbo].[HANG_PHONG] ([ma_hang]),
    CONSTRAINT [FK_BANG_GIA_PHONG_NV_CAP_NHAT] FOREIGN KEY([ma_nv_cap_nhat]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV3 · Vận hành khách sạn | CHUNG_TU_KHO
-- TV3 | CHUNG_TU_KHO | Tạo bảng CHUNG_TU_KHO và các ràng buộc khai báo tại bảng. [B-CHUNG_TU_KHO]
CREATE TABLE [dbo].[CHUNG_TU_KHO] (
    [ma_chung_tu] [int] IDENTITY(1,1) NOT NULL,
    [loai_chung_tu] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_lap] [int] NOT NULL,
    [luc_lap] [datetime2](0) NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_ghi_so] [datetime2](0) NULL,
    CONSTRAINT [PK_CHUNG_TU_KHO] PRIMARY KEY CLUSTERED (	[ma_chung_tu] ASC),
    CONSTRAINT [CK_CHUNG_TU_KHO_ghi_so] CHECK  ((([trang_thai]<>'DA_GHI_SO' OR [luc_ghi_so] IS NOT NULL) AND ([luc_ghi_so] IS NULL OR [luc_ghi_so]>=[luc_lap]))),
    CONSTRAINT [CK_CHUNG_TU_KHO_loai] CHECK  (([loai_chung_tu]='XUAT' OR [loai_chung_tu]='NHAP')),
    CONSTRAINT [CK_CHUNG_TU_KHO_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [FK_CHUNG_TU_KHO_NHAN_VIEN] FOREIGN KEY([ma_nv_lap]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV4 · Thu ngân | HOA_DON_TONG
-- TV4 | HOA_DON_TONG | Tạo bảng HOA_DON_TONG và các ràng buộc khai báo tại bảng. [B-HOA_DON_TONG]
CREATE TABLE [dbo].[HOA_DON_TONG] (
    [ma_hoa_don_tong] [int] IDENTITY(1,1) NOT NULL,
    [ma_luot] [int] NOT NULL,
    [ma_giao_dich_thanh_toan] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_thanh_toan] [datetime2](0) NOT NULL,
    [ma_nv_lap] [int] NOT NULL,
    CONSTRAINT [PK_HOA_DON_TONG] PRIMARY KEY CLUSTERED (	[ma_hoa_don_tong] ASC),
    CONSTRAINT [UQ_HOA_DON_TONG_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_thanh_toan] ASC),
    CONSTRAINT [CK_HOA_DON_TONG_giao_dich] CHECK  ((len([ma_giao_dich_thanh_toan])>(0))),
    CONSTRAINT [FK_HOA_DON_TONG_LUOT] FOREIGN KEY([ma_luot]) REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot]),
    CONSTRAINT [FK_HOA_DON_TONG_NV_LAP] FOREIGN KEY([ma_nv_lap]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV4 · Thu ngân | KHOAN_THU
-- TV4 | KHOAN_THU | Tạo bảng KHOAN_THU và các ràng buộc khai báo tại bảng. [B-KHOAN_THU]
CREATE TABLE [dbo].[KHOAN_THU] (
    [ma_khoan_thu] [int] IDENTITY(1,1) NOT NULL,
    [ma_luot] [int] NOT NULL,
    [ma_giao_dich_thu] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [loai_thu] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_tien_thu] [decimal](19, 0) NOT NULL,
    [phuong_thuc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_thu] [datetime2](0) NOT NULL,
    [ma_nv_thu] [int] NOT NULL,
    [ten_ben_tra] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_KHOAN_THU] PRIMARY KEY CLUSTERED (	[ma_khoan_thu] ASC),
    CONSTRAINT [UQ_KHOAN_THU_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_thu] ASC),
    CONSTRAINT [CK_KHOAN_THU_giao_dich] CHECK  ((len([ma_giao_dich_thu])>(0))),
    CONSTRAINT [CK_KHOAN_THU_loai] CHECK  (([loai_thu]='THU_KHI_THANH_TOAN' OR [loai_thu]='TRA_TRUOC')),
    CONSTRAINT [CK_KHOAN_THU_so_tien] CHECK  (([so_tien_thu]>(0))),
    CONSTRAINT [FK_KHOAN_THU_LUOT] FOREIGN KEY([ma_luot]) REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot]),
    CONSTRAINT [FK_KHOAN_THU_NV_THU] FOREIGN KEY([ma_nv_thu]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV5 · Quản lý | LICH_NGAY_LE
-- TV5 | LICH_NGAY_LE | Tạo bảng LICH_NGAY_LE và các ràng buộc khai báo tại bảng. [B-LICH_NGAY_LE]
CREATE TABLE [dbo].[LICH_NGAY_LE] (
    [ngay_le] [date] NOT NULL,
    [ten_dip_le] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [nguon_lich] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_xac_nhan] [int] NOT NULL,
    [luc_xac_nhan] [datetime2](0) NOT NULL,
    CONSTRAINT [PK_LICH_NGAY_LE] PRIMARY KEY CLUSTERED (	[ngay_le] ASC),
    CONSTRAINT [FK_LICH_NGAY_LE_NV_XAC_NHAN] FOREIGN KEY([ma_nv_xac_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV5 · Quản lý | NHAT_KY_KIEM_TOAN
-- TV5 | NHAT_KY_KIEM_TOAN | Tạo bảng NHAT_KY_KIEM_TOAN và các ràng buộc khai báo tại bảng. [B-NHAT_KY_KIEM_TOAN]
CREATE TABLE [dbo].[NHAT_KY_KIEM_TOAN] (
    [ma_nhat_ky] [int] IDENTITY(1,1) NOT NULL,
    [thoi_diem] [datetime2](0) NOT NULL,
    [tai_khoan_thuc_hien] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nhan_vien] [int] NULL,
    [ma_khach] [int] NULL,
    [hanh_dong] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [doi_tuong] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [khoa_ban_ghi] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [truoc_thay_doi] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [sau_thay_doi] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ma_lien_ket_giao_dich] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_NHAT_KY_KIEM_TOAN] PRIMARY KEY CLUSTERED (	[ma_nhat_ky] ASC),
    CONSTRAINT [CK_NHAT_KY_KIEM_TOAN_nguoi_thuc_hien] CHECK  (([ma_nhan_vien] IS NULL OR [ma_khach] IS NULL)),
    CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_KHACH] FOREIGN KEY([ma_khach]) REFERENCES [dbo].[KHACH_HANG] ([ma_khach]),
    CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN] FOREIGN KEY([ma_nhan_vien]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV5 · Quản lý | PHONG
-- TV5 | PHONG | Tạo bảng PHONG và các ràng buộc khai báo tại bảng. [B-PHONG]
CREATE TABLE [dbo].[PHONG] (
    [ma_phong] [int] IDENTITY(1,1) NOT NULL,
    [so_phong] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_hang] [int] NOT NULL,
    [trang_thai_kinh_doanh] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_PHONG] PRIMARY KEY CLUSTERED (	[ma_phong] ASC),
    CONSTRAINT [UQ_PHONG_so_phong] UNIQUE NONCLUSTERED (	[so_phong] ASC),
    CONSTRAINT [CK_PHONG_trang_thai_kinh_doanh] CHECK  (([trang_thai_kinh_doanh]='NGUNG_KINH_DOANH' OR [trang_thai_kinh_doanh]='DANG_KINH_DOANH')),
    CONSTRAINT [FK_PHONG_HANG_PHONG] FOREIGN KEY([ma_hang]) REFERENCES [dbo].[HANG_PHONG] ([ma_hang])
);


-- TV2 · Lễ tân | DON_DAT_PHONG
-- TV2 | DON_DAT_PHONG | Tạo bảng DON_DAT_PHONG và các ràng buộc khai báo tại bảng. [B-DON_DAT_PHONG]
CREATE TABLE [dbo].[DON_DAT_PHONG] (
    [ma_don] [int] IDENTITY(1,1) NOT NULL,
    [ma_luot] [int] NOT NULL,
    [ma_hang] [int] NOT NULL,
    [ngay_den] [date] NOT NULL,
    [ngay_di] [date] NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_DON_DAT_PHONG_trang_thai]  DEFAULT ('CHO_XEP'),
    [ma_phong_du_kien] [int] NULL,
    [thoi_diem_dong] [datetime2](0) NULL,
    [ly_do_dong] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ma_nv_dong] [int] NULL,
    [hinh_thuc_tinh_gia] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [loai_ky_ap_dung] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,






    [mien_coc_ap_dung] [bit] NULL,

    CONSTRAINT [PK_DON_DAT_PHONG] PRIMARY KEY CLUSTERED (	[ma_don] ASC),
    CONSTRAINT [UQ_DON_DAT_PHONG_luot_don] UNIQUE NONCLUSTERED (	[ma_luot] ASC,
    [ma_don] ASC),
    CONSTRAINT [CK_DON_DAT_PHONG_chinh_sach_coc_hoan] CHECK  (([loai_ky_ap_dung] IS NULL AND [mien_coc_ap_dung] IS NULL OR [loai_ky_ap_dung] IS NOT NULL AND [hinh_thuc_tinh_gia] IS NOT NULL AND [mien_coc_ap_dung] IS NOT NULL AND ([loai_ky_ap_dung]='THUONG' OR [loai_ky_ap_dung]='LE' AND [mien_coc_ap_dung]=(0)))),
    CONSTRAINT [CK_DON_DAT_PHONG_chinh_sach_da_xac_nhan] CHECK  (([trang_thai]<>'DA_XAC_NHAN' OR [hinh_thuc_tinh_gia] IS NOT NULL AND [loai_ky_ap_dung] IS NOT NULL AND [mien_coc_ap_dung] IS NOT NULL)),
    CONSTRAINT [CK_DON_DAT_PHONG_hinh_thuc_gia] CHECK  (([hinh_thuc_tinh_gia] IS NULL OR ([hinh_thuc_tinh_gia]='THEO_GOI' OR [hinh_thuc_tinh_gia]='THEO_DEM'))),
    CONSTRAINT [CK_DON_DAT_PHONG_ky_o] CHECK  (([ngay_den]<[ngay_di])),
    CONSTRAINT [CK_DON_DAT_PHONG_phong_da_xac_nhan] CHECK  (([trang_thai]<>'DA_XAC_NHAN' OR [ma_phong_du_kien] IS NOT NULL)),
    CONSTRAINT [CK_DON_DAT_PHONG_thong_tin_dong] CHECK  ((([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA') AND [thoi_diem_dong] IS NOT NULL AND [ly_do_dong] IS NOT NULL OR NOT ([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA') AND [thoi_diem_dong] IS NULL AND [ly_do_dong] IS NULL AND [ma_nv_dong] IS NULL)),
    CONSTRAINT [CK_DON_DAT_PHONG_trang_thai] CHECK  (([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA' OR [trang_thai]='DANG_O' OR [trang_thai]='DA_XAC_NHAN' OR [trang_thai]='CHO_LE_TAN_XAC_NHAN' OR [trang_thai]='CHO_KHACH_XAC_NHAN' OR [trang_thai]='CHO_XEP')),
    CONSTRAINT [FK_DON_DAT_PHONG_HANG_PHONG] FOREIGN KEY([ma_hang]) REFERENCES [dbo].[HANG_PHONG] ([ma_hang]),
    CONSTRAINT [FK_DON_DAT_PHONG_LUOT_LUU_TRU] FOREIGN KEY([ma_luot]) REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot]),
    CONSTRAINT [FK_DON_DAT_PHONG_NHAN_VIEN] FOREIGN KEY([ma_nv_dong]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_DON_DAT_PHONG_PHONG] FOREIGN KEY([ma_phong_du_kien]) REFERENCES [dbo].[PHONG] ([ma_phong])
);


-- TV2 · Lễ tân | CHANG_LUU_TRU
-- TV2 | CHANG_LUU_TRU | Tạo bảng CHANG_LUU_TRU và các ràng buộc khai báo tại bảng. [B-CHANG_LUU_TRU]
CREATE TABLE [dbo].[CHANG_LUU_TRU] (
    [ma_chang] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [ma_phong] [int] NOT NULL,
    [tu_dem] [date] NOT NULL,
    [den_dem] [date] NOT NULL,
    [don_gia_ap_dung] [decimal](19, 0) NULL,

    [gio_vao_thuc_te] [datetime2](0) NOT NULL,
    [gio_ra_thuc_te] [datetime2](0) NULL,
    [hinh_thuc_bat_dau] [varchar](16) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_mo] [int] NOT NULL,
    [ma_nv_dong] [int] NULL,
    CONSTRAINT [PK_CHANG_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_chang] ASC),
    CONSTRAINT [CK_CHANG_LUU_TRU_bat_dau] CHECK  (([hinh_thuc_bat_dau]='CHUYEN_PHONG' OR [hinh_thuc_bat_dau]='TU_XA' OR [hinh_thuc_bat_dau]='TRUC_TIEP' OR [hinh_thuc_bat_dau]='GIA_HAN' AND ([gio_ra_thuc_te] IS NOT NULL OR [tu_dem]<[den_dem]))),
    CONSTRAINT [CK_CHANG_LUU_TRU_don_gia] CHECK  (([don_gia_ap_dung] IS NULL OR [don_gia_ap_dung]>=(0))),
    CONSTRAINT [CK_CHANG_LUU_TRU_ky_o] CHECK  (([tu_dem]<=[den_dem])),
    CONSTRAINT [CK_CHANG_LUU_TRU_trang_thai] CHECK  (([gio_ra_thuc_te] IS NULL AND [ma_nv_dong] IS NULL OR [gio_ra_thuc_te] IS NOT NULL AND [gio_ra_thuc_te]>=[gio_vao_thuc_te] AND [ma_nv_dong] IS NOT NULL)),
    CONSTRAINT [FK_CHANG_LUU_TRU_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_CHANG_LUU_TRU_NV_DONG] FOREIGN KEY([ma_nv_dong]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_CHANG_LUU_TRU_NV_MO] FOREIGN KEY([ma_nv_mo]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_CHANG_LUU_TRU_PHONG] FOREIGN KEY([ma_phong]) REFERENCES [dbo].[PHONG] ([ma_phong])
);


-- TV4 · Thu ngân | HOA_DON_PHONG
-- TV4 | HOA_DON_PHONG | Tạo bảng HOA_DON_PHONG và các ràng buộc khai báo tại bảng. [B-HOA_DON_PHONG]
CREATE TABLE [dbo].[HOA_DON_PHONG] (
    [ma_hoa_don_phong] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
    [luc_lap] [datetime2](0) NOT NULL,
    [ma_nv_chot] [int] NULL,
    [luc_chot] [datetime2](0) NULL,

    CONSTRAINT [PK_HOA_DON_PHONG] PRIMARY KEY CLUSTERED (	[ma_hoa_don_phong] ASC),
    CONSTRAINT [UQ_HOA_DON_PHONG_ma_chang] UNIQUE NONCLUSTERED (	[ma_chang] ASC),
    CONSTRAINT [CK_HOA_DON_PHONG_chot] CHECK  (([ma_nv_chot] IS NULL AND [luc_chot] IS NULL OR [ma_nv_chot] IS NOT NULL AND [luc_chot] IS NOT NULL AND [luc_chot]>=[luc_lap])),
    CONSTRAINT [FK_HOA_DON_PHONG_CHANG] FOREIGN KEY([ma_chang]) REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang]),
    CONSTRAINT [FK_HOA_DON_PHONG_NV_CHOT] FOREIGN KEY([ma_nv_chot]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV4 · Thu ngân | CHI_TIET_HOA_DON_TONG
-- TV4 | CHI_TIET_HOA_DON_TONG | Tạo bảng CHI_TIET_HOA_DON_TONG và các ràng buộc khai báo tại bảng. [B-CHI_TIET_HOA_DON_TONG]
CREATE TABLE [dbo].[CHI_TIET_HOA_DON_TONG] (
    [ma_hoa_don_tong] [int] NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    CONSTRAINT [PK_CHI_TIET_HOA_DON_TONG] PRIMARY KEY CLUSTERED ([ma_hoa_don_phong] ASC),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_TONG_HOA_DON_PHONG] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_TONG_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_tong]) REFERENCES [dbo].[HOA_DON_TONG] ([ma_hoa_don_tong])
);


-- TV4 · Thu ngân | KHOAN_COC
-- TV4 | KHOAN_COC | Tạo bảng KHOAN_COC và các ràng buộc khai báo tại bảng. [B-KHOAN_COC]
CREATE TABLE [dbo].[KHOAN_COC] (
    [ma_coc] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [ma_giao_dich_coc] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_tien_nhan] [decimal](19, 0) NOT NULL,
    [phuong_thuc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_nhan] [datetime2](0) NOT NULL,
    [ma_nv_nhan] [int] NOT NULL,
    CONSTRAINT [PK_KHOAN_COC] PRIMARY KEY CLUSTERED (	[ma_coc] ASC),
    CONSTRAINT [UQ_KHOAN_COC_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_coc] ASC),
    CONSTRAINT [CK_KHOAN_COC_giao_dich] CHECK  ((len([ma_giao_dich_coc])>(0))),
    CONSTRAINT [CK_KHOAN_COC_so_tien] CHECK  (([so_tien_nhan]>(0))),
    CONSTRAINT [FK_KHOAN_COC_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_KHOAN_COC_NV_NHAN] FOREIGN KEY([ma_nv_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV2 · Lễ tân | LUOT_GIU_PHONG
-- TV2 | LUOT_GIU_PHONG | Tạo bảng LUOT_GIU_PHONG và các ràng buộc khai báo tại bảng. [B-LUOT_GIU_PHONG]
CREATE TABLE [dbo].[LUOT_GIU_PHONG] (
    [ma_giu] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [ma_phong] [int] NOT NULL,
    [ngay_den_giu] [date] NOT NULL,
    [ngay_di_giu] [date] NOT NULL,
    [ma_le_tan] [int] NOT NULL,
    [luc_giu] [datetime2](0) NOT NULL,
    [ma_goi] [int] NULL,
    [don_gia_dem_da_bao] [decimal](19, 0) NULL,
    [muc_coc_da_bao] [decimal](19, 0) NOT NULL,
    [luc_khach_dong_y] [datetime2](0) NULL,
    [gio_dong_som] [datetime2](0) NULL,
    [ly_do_ket_thuc] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

    [gia_goi_da_bao] [decimal](19, 0) NULL,


    CONSTRAINT [PK_LUOT_GIU_PHONG] PRIMARY KEY CLUSTERED (	[ma_giu] ASC),
    CONSTRAINT [CK_LUOT_GIU_PHONG_bao_gia] CHECK  (([ma_goi] IS NULL AND [don_gia_dem_da_bao] IS NOT NULL AND [don_gia_dem_da_bao]>=(0) AND [gia_goi_da_bao] IS NULL OR [ma_goi] IS NOT NULL AND [don_gia_dem_da_bao] IS NULL AND [gia_goi_da_bao] IS NOT NULL AND [gia_goi_da_bao]>=(0))),
    CONSTRAINT CK_LUOT_GIU_PHONG_ket_thuc CHECK ((ly_do_ket_thuc IS NULL AND gio_dong_som IS NULL) OR (ly_do_ket_thuc IS NOT NULL AND ((ly_do_ket_thuc='HET_HAN_GIU' AND gio_dong_som IS NULL) OR (ly_do_ket_thuc<>'HET_HAN_GIU' AND gio_dong_som IS NOT NULL AND gio_dong_som>=luc_giu AND gio_dong_som<DATEADD(minute,30,luc_giu))))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_khach_dong_y] CHECK  (([luc_khach_dong_y] IS NULL OR [luc_khach_dong_y]>=[luc_giu] AND [luc_khach_dong_y]<(dateadd(minute,(30),[luc_giu])) AND ([gio_dong_som] IS NULL OR [luc_khach_dong_y]<=[gio_dong_som]))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_ky_o] CHECK  (([ngay_den_giu]<[ngay_di_giu])),
    CONSTRAINT [CK_LUOT_GIU_PHONG_tien_coc] CHECK  (([muc_coc_da_bao]>=(0) AND [muc_coc_da_bao]<=(CONVERT([decimal](19,0),case when [ma_goi] IS NULL then datediff(day,[ngay_den_giu],[ngay_di_giu])*[don_gia_dem_da_bao] else [gia_goi_da_bao] end)))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_xac_nhan_dat] CHECK  (([ly_do_ket_thuc] IS NULL OR [ly_do_ket_thuc]<>'XAC_NHAN_DAT' OR [luc_khach_dong_y] IS NOT NULL)),
    CONSTRAINT [FK_LUOT_GIU_PHONG_DON_DAT_PHONG] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_LUOT_GIU_PHONG_GOI] FOREIGN KEY([ma_goi]) REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi]),
    CONSTRAINT [FK_LUOT_GIU_PHONG_NHAN_VIEN] FOREIGN KEY([ma_le_tan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_LUOT_GIU_PHONG_PHONG] FOREIGN KEY([ma_phong]) REFERENCES [dbo].[PHONG] ([ma_phong])
);


-- TV4 · Thu ngân | PHAN_BO_THU
-- TV4 | PHAN_BO_THU | Tạo bảng PHAN_BO_THU và các ràng buộc khai báo tại bảng. [B-PHAN_BO_THU]
CREATE TABLE [dbo].[PHAN_BO_THU] (
    [ma_khoan_thu] [int] NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    [so_tien_phan_bo] [decimal](19, 0) NOT NULL,
    CONSTRAINT [PK_PHAN_BO_THU] PRIMARY KEY CLUSTERED (	[ma_khoan_thu] ASC,
    [ma_hoa_don_phong] ASC),
    CONSTRAINT [CK_PHAN_BO_THU_so_tien] CHECK  (([so_tien_phan_bo]>(0))),
    CONSTRAINT [FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[CHI_TIET_HOA_DON_TONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_PHAN_BO_THU_KHOAN_THU] FOREIGN KEY([ma_khoan_thu]) REFERENCES [dbo].[KHOAN_THU] ([ma_khoan_thu])
);


-- TV3 · Vận hành khách sạn | SU_CO_PHONG
-- TV3 | SU_CO_PHONG | Tạo bảng SU_CO_PHONG và các ràng buộc khai báo tại bảng. [B-SU_CO_PHONG]
CREATE TABLE [dbo].[SU_CO_PHONG] (
    [ma_su_co] [int] IDENTITY(1,1) NOT NULL,
    [ma_phong] [int] NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [thoi_diem_ghi_nhan] [datetime2](0) NOT NULL,
    [mo_ta] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_SU_CO_PHONG] PRIMARY KEY CLUSTERED (	[ma_su_co] ASC),
    CONSTRAINT [FK_SU_CO_PHONG_NHAN_VIEN] FOREIGN KEY([ma_nv_ghi_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_SU_CO_PHONG_PHONG] FOREIGN KEY([ma_phong]) REFERENCES [dbo].[PHONG] ([ma_phong])
);


-- TV1 · Khách hàng | PHAN_HOI
-- TV1 | PHAN_HOI | Tạo bảng PHAN_HOI và các ràng buộc khai báo tại bảng. [B-PHAN_HOI]
CREATE TABLE [dbo].[PHAN_HOI] (
    [ma_phan_hoi] [int] IDENTITY(1,1) NOT NULL,
    [ma_luot] [int] NULL,
    [ma_don] [int] NULL,
    [noi_dung] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_gui] [datetime2](0) NOT NULL,

    [ma_nv_xu_ly] [int] NULL,
    [luc_tiep_nhan] [datetime2](0) NULL,
    [ket_qua_xu_ly] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [luc_ket_thuc] [datetime2](0) NULL,
    [ma_su_co] [int] NULL,
    CONSTRAINT [PK_PHAN_HOI] PRIMARY KEY CLUSTERED (	[ma_phan_hoi] ASC),
    CONSTRAINT [CK_PHAN_HOI_noi_dung] CHECK  ((len([noi_dung])>(0))),
    CONSTRAINT [CK_PHAN_HOI_pham_vi] CHECK  (([ma_luot] IS NOT NULL AND [ma_don] IS NULL OR [ma_luot] IS NULL AND [ma_don] IS NOT NULL)),
    CONSTRAINT [CK_PHAN_HOI_trang_thai_xu_ly] CHECK ((luc_tiep_nhan IS NULL AND ma_nv_xu_ly IS NULL AND ket_qua_xu_ly IS NULL AND luc_ket_thuc IS NULL) OR (luc_tiep_nhan IS NOT NULL AND ma_nv_xu_ly IS NOT NULL AND luc_tiep_nhan>=luc_gui AND ((luc_ket_thuc IS NULL AND ket_qua_xu_ly IS NULL) OR (luc_ket_thuc IS NOT NULL AND luc_ket_thuc>=luc_tiep_nhan AND ket_qua_xu_ly IS NOT NULL AND LEN(ket_qua_xu_ly)>0)))),
    CONSTRAINT [FK_PHAN_HOI_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_PHAN_HOI_LUOT] FOREIGN KEY([ma_luot]) REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot]),
    CONSTRAINT [FK_PHAN_HOI_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHAN_HOI_SU_CO] FOREIGN KEY([ma_su_co]) REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
);


-- TV2 · Lễ tân | PHUONG_AN_DOI_PHONG
-- TV2 | PHUONG_AN_DOI_PHONG | Tạo bảng PHUONG_AN_DOI_PHONG và các ràng buộc khai báo tại bảng. [B-PHUONG_AN_DOI_PHONG]
CREATE TABLE [dbo].[PHUONG_AN_DOI_PHONG] (
    [ma_phuong_an] [int] IDENTITY(1,1) NOT NULL,
    [ma_don_truc_tiep] int NULL,
    [ma_yeu_cau_doi] [int] NULL,
    [ma_su_co] [int] NULL,
    [ma_phong_de_xuat] [int] NOT NULL,
    [tu_ngay_de_xuat] [date] NOT NULL,
    [den_ngay_de_xuat] [date] NOT NULL,
    [ma_goi_de_xuat] [int] NULL,
    [don_gia_dem_de_xuat] [decimal](19, 0) NULL,
    [ma_nv_de_xuat] [int] NOT NULL,
    [luc_de_xuat] [datetime2](0) NOT NULL,
    [ket_qua_phan_hoi] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [luc_phan_hoi] [datetime2](0) NULL,
    [ket_qua_ap_dung] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [luc_xu_ly] [datetime2](0) NULL,
    [ma_nv_xu_ly] [int] NULL,
    [ly_do_khong_ap_dung] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [gia_goi_de_xuat] [decimal](19, 0) NULL,



    CONSTRAINT [PK_PHUONG_AN_DOI_PHONG] PRIMARY KEY CLUSTERED (	[ma_phuong_an] ASC),
    CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_ap_dung] CHECK  (([ket_qua_ap_dung] IS NULL AND [luc_xu_ly] IS NULL AND [ma_nv_xu_ly] IS NULL AND [ly_do_khong_ap_dung] IS NULL OR [ket_qua_ap_dung] IS NOT NULL AND [luc_xu_ly] IS NOT NULL AND [ma_nv_xu_ly] IS NOT NULL AND [luc_xu_ly]>=[luc_de_xuat] AND ([luc_phan_hoi] IS NULL OR [luc_xu_ly]>=[luc_phan_hoi]) AND ([ket_qua_ap_dung]='DA_AP_DUNG' AND [ket_qua_phan_hoi] IS NOT NULL AND [ket_qua_phan_hoi]='DONG_Y' AND [ly_do_khong_ap_dung] IS NULL OR [ket_qua_ap_dung]='KHONG_AP_DUNG' AND [ly_do_khong_ap_dung] IS NOT NULL))),
    CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_bao_gia] CHECK  (([ma_goi_de_xuat] IS NULL AND [don_gia_dem_de_xuat] IS NOT NULL AND [don_gia_dem_de_xuat]>=(0) AND [gia_goi_de_xuat] IS NULL OR [ma_goi_de_xuat] IS NOT NULL AND [don_gia_dem_de_xuat] IS NULL AND [gia_goi_de_xuat] IS NOT NULL AND [gia_goi_de_xuat]>=(0))),
    CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_ky_o] CHECK  (([tu_ngay_de_xuat]<[den_ngay_de_xuat])),
    CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_phan_hoi] CHECK  (([ket_qua_phan_hoi] IS NULL AND [luc_phan_hoi] IS NULL OR [ket_qua_phan_hoi] IS NOT NULL AND ([ket_qua_phan_hoi]='TU_CHOI' OR [ket_qua_phan_hoi]='DONG_Y') AND [luc_phan_hoi] IS NOT NULL AND [luc_phan_hoi]>=[luc_de_xuat])),
    CONSTRAINT CK_VD_PhuongAn_Nguon CHECK ((ma_yeu_cau_doi IS NULL AND ma_don_truc_tiep IS NOT NULL) OR (ma_yeu_cau_doi IS NOT NULL AND ma_don_truc_tiep IS NULL)),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_DON] FOREIGN KEY(ma_don_truc_tiep) REFERENCES dbo.DON_DAT_PHONG(ma_don),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_GOI] FOREIGN KEY([ma_goi_de_xuat]) REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi]),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_NV_DE_XUAT] FOREIGN KEY([ma_nv_de_xuat]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_PHONG] FOREIGN KEY([ma_phong_de_xuat]) REFERENCES [dbo].[PHONG] ([ma_phong]),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_SU_CO] FOREIGN KEY([ma_su_co]) REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
);


-- TV2 · Lễ tân | LICH_SU_LIEN_HE
-- TV2 | LICH_SU_LIEN_HE | Tạo bảng LICH_SU_LIEN_HE và các ràng buộc khai báo tại bảng. [B-LICH_SU_LIEN_HE]
CREATE TABLE [dbo].[LICH_SU_LIEN_HE] (
    [ma_lien_he] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NULL,
    [ma_le_tan] [int] NOT NULL,
    [thoi_diem_lien_he] [datetime2](0) NOT NULL,
    [kenh_lien_he] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ket_qua] [varchar](40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_phuong_an] [int] NULL,
    [gio_hen_den] [datetime2](0) NULL,
    [ghi_chu] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_LICH_SU_LIEN_HE] PRIMARY KEY CLUSTERED (	[ma_lien_he] ASC),
    CONSTRAINT [CK_LICH_SU_LIEN_HE_gio_hen] CHECK  (([ket_qua]<>'HEN_DEN' OR [gio_hen_den] IS NOT NULL)),
    CONSTRAINT [CK_LICH_SU_LIEN_HE_nguon_don] CHECK  (([ma_don] IS NOT NULL AND [ma_phuong_an] IS NULL OR [ma_don] IS NULL AND [ma_phuong_an] IS NOT NULL)),
    CONSTRAINT [FK_LICH_SU_LIEN_HE_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_LICH_SU_LIEN_HE_LE_TAN] FOREIGN KEY([ma_le_tan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_LICH_SU_LIEN_HE_PHUONG_AN] FOREIGN KEY([ma_phuong_an]) REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_phuong_an])
);


-- TV5 · Quản lý | VAI_TRO
-- TV5 | VAI_TRO | Tạo bảng VAI_TRO và các ràng buộc khai báo tại bảng. [B-VAI_TRO]
CREATE TABLE [dbo].[VAI_TRO] (
    [ma_vai_tro] [int] IDENTITY(1,1) NOT NULL,
    [ten_vai_tro] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_VAI_TRO] PRIMARY KEY CLUSTERED (	[ma_vai_tro] ASC)
);


-- TV5 · Quản lý | PHAN_CONG_VAI_TRO
-- TV5 | PHAN_CONG_VAI_TRO | Tạo bảng PHAN_CONG_VAI_TRO và các ràng buộc khai báo tại bảng. [B-PHAN_CONG_VAI_TRO]
CREATE TABLE [dbo].[PHAN_CONG_VAI_TRO] (
    [ma_phan_cong] [int] IDENTITY(1,1) NOT NULL,
    [ma_nhan_vien] [int] NOT NULL,
    [ma_vai_tro] [int] NOT NULL,
    [ma_bo_phan] [int] NULL,
    [tu_luc] [datetime2](0) NOT NULL,
    [den_luc] [datetime2](0) NULL,
    [ma_nv_phan_cong] [int] NULL,
    CONSTRAINT [PK_PHAN_CONG_VAI_TRO] PRIMARY KEY CLUSTERED (	[ma_phan_cong] ASC),
    CONSTRAINT [CK_PHAN_CONG_VAI_TRO_hieu_luc] CHECK  (([den_luc] IS NULL OR [den_luc]>[tu_luc])),
    CONSTRAINT [FK_PHAN_CONG_VAI_TRO_BO_PHAN] FOREIGN KEY([ma_bo_phan]) REFERENCES [dbo].[BO_PHAN] ([ma_bo_phan]),
    CONSTRAINT [FK_PHAN_CONG_VAI_TRO_NHAN_VIEN] FOREIGN KEY([ma_nhan_vien]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHAN_CONG_VAI_TRO_NV_PHAN_CONG] FOREIGN KEY([ma_nv_phan_cong]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHAN_CONG_VAI_TRO_VAI_TRO] FOREIGN KEY([ma_vai_tro]) REFERENCES [dbo].[VAI_TRO] ([ma_vai_tro])
);


-- TV3 · Vận hành khách sạn | VAN_HANH_PHONG
-- TV3 | VAN_HANH_PHONG | Tạo bảng VAN_HANH_PHONG và các ràng buộc khai báo tại bảng. [B-VAN_HANH_PHONG]
CREATE TABLE [dbo].[VAN_HANH_PHONG] (
    [ma_phieu_vh] [int] IDENTITY(1,1) NOT NULL,
    [ma_phong] [int] NULL,
    [ma_phong_dich] [int] NULL,
    [ma_chang] [int] NULL,
    [ma_chang_dich] [int] NULL,
    [ma_su_co] [int] NULL,
    [ma_phieu_ban_giao] [int] NULL,
    [ma_nv_lap] [int] NOT NULL,
    [luc_lap] [datetime2](0) NOT NULL,
    [lan_ban_giao] [int] NULL,
    [luc_ban_giao] [datetime2](0) NULL,
    [ngay_doi_lich] [date] NULL,
    [loai_chan] [varchar](16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [tu_ngay] [date] NULL,
    [den_ngay] [date] NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ma_nv_phu_trach] [int] NULL,
    [ma_nv_hoan_tat] [int] NULL,
    [luc_hoan_tat] [datetime2](0) NULL,
    [ghi_chu] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,


    CONSTRAINT [PK_VAN_HANH_PHONG] PRIMARY KEY CLUSTERED (	[ma_phieu_vh] ASC),
    CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_ban_giao] CHECK  (([ma_chang] IS NOT NULL AND [lan_ban_giao] IS NOT NULL AND [lan_ban_giao]>(0) AND [luc_ban_giao] IS NOT NULL AND ([ma_phong_dich] IS NOT NULL AND ([ma_phong] IS NULL OR [ma_phong_dich]<>[ma_phong]) AND [ma_chang_dich] IS NOT NULL AND [ngay_doi_lich] IS NOT NULL OR [ma_phong_dich] IS NULL AND [ma_chang_dich] IS NULL AND [ngay_doi_lich] IS NULL) OR [ma_chang] IS NULL AND [ma_chang_dich] IS NULL AND [ma_phong_dich] IS NULL AND [lan_ban_giao] IS NULL AND [luc_ban_giao] IS NULL AND [ngay_doi_lich] IS NULL)),
    CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_bao_tri] CHECK  (([ma_chang] IS NULL AND [ma_phieu_ban_giao] IS NULL AND [tu_ngay] IS NOT NULL AND [den_ngay] IS NOT NULL AND [tu_ngay]<[den_ngay] AND [ghi_chu] IS NOT NULL AND len([ghi_chu])>(0) AND [loai_chan] IS NOT NULL AND [trang_thai] IS NOT NULL AND ([loai_chan]='THONG_THUONG' OR [loai_chan]='KHAN_CAP' AND [ma_su_co] IS NOT NULL) AND ([trang_thai]='CHAN_LICH' AND [luc_hoan_tat] IS NULL OR ([trang_thai]='DA_HUY' OR [trang_thai]='DA_KET_THUC') AND [luc_hoan_tat] IS NOT NULL) OR ([ma_chang] IS NOT NULL OR [ma_phieu_ban_giao] IS NOT NULL) AND [tu_ngay] IS NULL AND [den_ngay] IS NULL AND [loai_chan] IS NULL)),
    CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_don] CHECK  (([ma_phieu_ban_giao] IS NOT NULL AND [ma_phieu_ban_giao]<>[ma_phieu_vh] AND [ma_phong] IS NULL AND [ma_su_co] IS NULL AND [trang_thai] IS NOT NULL AND ([trang_thai]='DA_DON' AND [luc_hoan_tat] IS NOT NULL OR ([trang_thai]='DANG_DON' OR [trang_thai]='CHO_DON') AND [luc_hoan_tat] IS NULL) OR [ma_phieu_ban_giao] IS NULL AND [ma_nv_phu_trach] IS NULL)),
    CONSTRAINT [CK_VAN_HANH_PHONG_hoan_tat] CHECK  (([ma_nv_hoan_tat] IS NULL AND [luc_hoan_tat] IS NULL OR [ma_nv_hoan_tat] IS NOT NULL AND [luc_hoan_tat] IS NOT NULL AND [luc_hoan_tat]>=[luc_lap])),
    CONSTRAINT [CK_VAN_HANH_PHONG_loai] CHECK  (([ma_chang] IS NULL OR [ma_phieu_ban_giao] IS NULL)),
    CONSTRAINT [CK_VAN_HANH_PHONG_nguon_phong] CHECK  (([ma_phieu_ban_giao] IS NOT NULL AND [ma_phong] IS NULL AND [ma_su_co] IS NULL OR [ma_phieu_ban_giao] IS NULL AND ([ma_phong] IS NOT NULL AND [ma_su_co] IS NULL OR [ma_phong] IS NULL AND [ma_su_co] IS NOT NULL))),
    CONSTRAINT [CK_VAN_HANH_PHONG_trang_thai_ban_giao] CHECK  (([ma_chang] IS NULL OR [trang_thai] IS NULL AND [luc_hoan_tat] IS NULL)),
    CONSTRAINT [FK_VAN_HANH_PHONG_BAN_GIAO] FOREIGN KEY([ma_phieu_ban_giao]) REFERENCES [dbo].[VAN_HANH_PHONG] ([ma_phieu_vh]),
    CONSTRAINT [FK_VAN_HANH_PHONG_CHANG] FOREIGN KEY([ma_chang]) REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang]),
    CONSTRAINT [FK_VAN_HANH_PHONG_CHANG_DICH] FOREIGN KEY([ma_chang_dich]) REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang]),
    CONSTRAINT [FK_VAN_HANH_PHONG_NV_HOAN_TAT] FOREIGN KEY([ma_nv_hoan_tat]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_VAN_HANH_PHONG_NV_LAP] FOREIGN KEY([ma_nv_lap]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_VAN_HANH_PHONG_NV_PHU_TRACH] FOREIGN KEY([ma_nv_phu_trach]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_VAN_HANH_PHONG_PHONG] FOREIGN KEY([ma_phong]) REFERENCES [dbo].[PHONG] ([ma_phong]),
    CONSTRAINT [FK_VAN_HANH_PHONG_PHONG_DICH] FOREIGN KEY([ma_phong_dich]) REFERENCES [dbo].[PHONG] ([ma_phong]),
    CONSTRAINT [FK_VAN_HANH_PHONG_SU_CO] FOREIGN KEY([ma_su_co]) REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
);


-- TV3 · Vận hành khách sạn | VAT_TU
-- TV3 | VAT_TU | Tạo bảng VAT_TU và các ràng buộc khai báo tại bảng. [B-VAT_TU]
CREATE TABLE [dbo].[VAT_TU] (
    [ma_vat_tu] [int] IDENTITY(1,1) NOT NULL,
    [ten_vat_tu] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [don_vi_tinh] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [co_tinh_phi] [bit] NOT NULL,
    [gia_ban_hien_hanh] [decimal](19, 0) NULL,
    [so_luong_ton] [decimal](12, 3) NOT NULL CONSTRAINT [DF_VAT_TU_so_luong_ton]  DEFAULT ((0)),
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_VAT_TU] PRIMARY KEY CLUSTERED (	[ma_vat_tu] ASC),
    CONSTRAINT [CK_VAT_TU_gia] CHECK  (([gia_ban_hien_hanh] IS NULL OR [gia_ban_hien_hanh]>=(0))),
    CONSTRAINT [CK_VAT_TU_gia_khi_tinh_phi] CHECK  (([co_tinh_phi]=(0) OR [gia_ban_hien_hanh] IS NOT NULL)),
    CONSTRAINT [CK_VAT_TU_so_luong_ton] CHECK  (([so_luong_ton]>=(0)))
);


-- TV3 · Vận hành khách sạn | CHI_TIET_CHUNG_TU_KHO
-- TV3 | CHI_TIET_CHUNG_TU_KHO | Tạo bảng CHI_TIET_CHUNG_TU_KHO và các ràng buộc khai báo tại bảng. [B-CHI_TIET_CHUNG_TU_KHO]
CREATE TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO] (
    [ma_dong_kho] [int] IDENTITY(1,1) NOT NULL,
    [ma_chung_tu] [int] NOT NULL,
    [ma_vat_tu] [int] NOT NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    CONSTRAINT [PK_CHI_TIET_CHUNG_TU_KHO] PRIMARY KEY CLUSTERED (	[ma_dong_kho] ASC),
    CONSTRAINT [CK_CHI_TIET_CHUNG_TU_KHO_so_luong] CHECK  (([so_luong]>(0))),
    CONSTRAINT [FK_CHI_TIET_CHUNG_TU_KHO_CHUNG_TU] FOREIGN KEY([ma_chung_tu]) REFERENCES [dbo].[CHUNG_TU_KHO] ([ma_chung_tu]),
    CONSTRAINT [FK_CHI_TIET_CHUNG_TU_KHO_VAT_TU] FOREIGN KEY([ma_vat_tu]) REFERENCES [dbo].[VAT_TU] ([ma_vat_tu])
);


-- TV3 · Vận hành khách sạn | PHAT_SINH_CHANG
-- TV3 | PHAT_SINH_CHANG | Tạo bảng PHAT_SINH_CHANG và các ràng buộc khai báo tại bảng. [B-PHAT_SINH_CHANG]
CREATE TABLE [dbo].[PHAT_SINH_CHANG] (
    [ma_phat_sinh] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
    [ma_dich_vu] [int] NULL,
    [ma_dong_kho] [int] NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    [don_gia_ap_dung] [decimal](19, 0) NOT NULL,
    [thuoc_goi] [bit] NOT NULL,
    [tinh_phi] [bit] NOT NULL,
    [thoi_diem_su_dung] [datetime2](0) NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_xac_nhan] [datetime2](0) NULL,
    CONSTRAINT [PK_PHAT_SINH_CHANG] PRIMARY KEY CLUSTERED (	[ma_phat_sinh] ASC),
    CONSTRAINT [CK_PHAT_SINH_CHANG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia_ap_dung]>=(0))),
    CONSTRAINT [CK_PHAT_SINH_CHANG_nguon] CHECK  (([ma_dich_vu] IS NOT NULL AND [ma_dong_kho] IS NULL OR [ma_dich_vu] IS NULL AND [ma_dong_kho] IS NOT NULL)),
    CONSTRAINT [CK_PHAT_SINH_CHANG_quyen_loi_goi] CHECK  (([thuoc_goi]=(0) OR [ma_dich_vu] IS NOT NULL AND [tinh_phi]=(0))),
    CONSTRAINT [CK_PHAT_SINH_CHANG_xac_nhan] CHECK  ((([trang_thai]<>'DA_XAC_NHAN' OR [luc_xac_nhan] IS NOT NULL) AND ([luc_xac_nhan] IS NULL OR [luc_xac_nhan]>=[thoi_diem_su_dung]))),
    CONSTRAINT [FK_PHAT_SINH_CHANG_CHANG] FOREIGN KEY([ma_chang]) REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang]),
    CONSTRAINT [FK_PHAT_SINH_CHANG_DICH_VU] FOREIGN KEY([ma_dich_vu]) REFERENCES [dbo].[DICH_VU] ([ma_dich_vu]),
    CONSTRAINT [FK_PHAT_SINH_CHANG_DONG_KHO] FOREIGN KEY([ma_dong_kho]) REFERENCES [dbo].[CHI_TIET_CHUNG_TU_KHO] ([ma_dong_kho]),
    CONSTRAINT [FK_PHAT_SINH_CHANG_NHAN_VIEN] FOREIGN KEY([ma_nv_ghi_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV2 · Lễ tân | XAC_NHAN_DON
-- TV2 | XAC_NHAN_DON | Tạo bảng XAC_NHAN_DON và các ràng buộc khai báo tại bảng. [B-XAC_NHAN_DON]
CREATE TABLE [dbo].[XAC_NHAN_DON] (
    [ma_xac_nhan] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [lan_xac_nhan] [int] NOT NULL,
    [ma_giu] [int] NULL,
    [ma_phuong_an] [int] NULL,
    [luc_xac_nhan] [datetime2](0) NOT NULL,
    [ma_nv_xac_nhan] [int] NOT NULL,
    [gio_check_in_thong_bao] [datetime2](0) NOT NULL,
    [ma_goi] [int] NULL,
    [don_gia_dem_chot] [decimal](19, 0) NULL,
    [tong_gia_chot] [decimal](19, 0) NOT NULL,
    [muc_coc_chot] [decimal](19, 0) NOT NULL,
    CONSTRAINT [PK_XAC_NHAN_DON] PRIMARY KEY CLUSTERED (	[ma_xac_nhan] ASC),
    CONSTRAINT [UQ_XAC_NHAN_DON_don_lan] UNIQUE NONCLUSTERED (	[ma_don] ASC,
    [lan_xac_nhan] ASC),
    CONSTRAINT [CK_XAC_NHAN_DON_don_gia_dem] CHECK  (([don_gia_dem_chot] IS NULL OR [don_gia_dem_chot]>=(0))),
    CONSTRAINT [CK_XAC_NHAN_DON_nguon] CHECK  (([lan_xac_nhan]=(1) AND [ma_giu] IS NOT NULL AND [ma_phuong_an] IS NULL OR [lan_xac_nhan]>(1) AND [ma_giu] IS NULL AND [ma_phuong_an] IS NOT NULL)),
    CONSTRAINT [CK_XAC_NHAN_DON_tien_coc] CHECK  (([muc_coc_chot]>=(0) AND [muc_coc_chot]<=[tong_gia_chot])),
    CONSTRAINT [FK_XAC_NHAN_DON_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_XAC_NHAN_DON_GOI] FOREIGN KEY([ma_goi]) REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi]),
    CONSTRAINT [FK_XAC_NHAN_DON_NHAN_VIEN] FOREIGN KEY([ma_nv_xac_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV4 · Thu ngân | CHI_TIET_HOA_DON_PHONG
-- TV4 | CHI_TIET_HOA_DON_PHONG | Tạo bảng CHI_TIET_HOA_DON_PHONG và các ràng buộc khai báo tại bảng. [B-CHI_TIET_HOA_DON_PHONG]
CREATE TABLE [dbo].[CHI_TIET_HOA_DON_PHONG] (
    [ma_dong_hd] [int] IDENTITY(1,1) NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    [dien_giai] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    [don_gia] [decimal](19, 0) NOT NULL,
    [ma_phat_sinh] [int] NULL,
    [ma_xac_nhan_goi] [int] NULL,

    CONSTRAINT [PK_CHI_TIET_HOA_DON_PHONG] PRIMARY KEY CLUSTERED (	[ma_dong_hd] ASC),
    CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia]>=(0))),
    CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_nguon] CHECK  (([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL AND [so_luong]=floor([so_luong]) OR [ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NOT NULL AND [so_luong]=(1) OR [ma_phat_sinh] IS NOT NULL AND [ma_xac_nhan_goi] IS NULL)),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_HOA_DON] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH] FOREIGN KEY([ma_phat_sinh]) REFERENCES [dbo].[PHAT_SINH_CHANG] ([ma_phat_sinh]),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI] FOREIGN KEY([ma_xac_nhan_goi]) REFERENCES [dbo].[XAC_NHAN_DON] ([ma_xac_nhan])
);


-- TV4 · Thu ngân | XU_LY_COC
-- TV4 | XU_LY_COC | Tạo bảng XU_LY_COC và các ràng buộc khai báo tại bảng. [B-XU_LY_COC]
CREATE TABLE [dbo].[XU_LY_COC] (
    [ma_xu_ly_coc] [int] IDENTITY(1,1) NOT NULL,
    [ma_coc] [int] NOT NULL,
    [ma_giao_dich_xu_ly] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [loai_xu_ly] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_tien] [decimal](19, 0) NOT NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_xu_ly] [datetime2](0) NOT NULL,
    [ma_nv_xu_ly] [int] NOT NULL,
    [ma_xac_nhan] [int] NULL,
    [ma_hoa_don_phong] [int] NULL,
    CONSTRAINT [PK_XU_LY_COC] PRIMARY KEY CLUSTERED (	[ma_xu_ly_coc] ASC),
    CONSTRAINT [UQ_XU_LY_COC_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_xu_ly] ASC),
    CONSTRAINT [CK_XU_LY_COC_giao_dich] CHECK  ((len([ma_giao_dich_xu_ly])>(0))),
    CONSTRAINT [CK_XU_LY_COC_hoa_don] CHECK  (([loai_xu_ly]='CAN_TRU' AND [ma_hoa_don_phong] IS NOT NULL OR ([loai_xu_ly]='GIU_LAI' OR [loai_xu_ly]='HOAN') AND [ma_hoa_don_phong] IS NULL)),
    CONSTRAINT [CK_XU_LY_COC_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [CK_XU_LY_COC_so_tien] CHECK  (([so_tien]>(0))),
    CONSTRAINT [FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[CHI_TIET_HOA_DON_TONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_XU_LY_COC_KHOAN_COC] FOREIGN KEY([ma_coc]) REFERENCES [dbo].[KHOAN_COC] ([ma_coc]),
    CONSTRAINT [FK_XU_LY_COC_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_XU_LY_COC_XAC_NHAN] FOREIGN KEY([ma_xac_nhan]) REFERENCES [dbo].[XAC_NHAN_DON] ([ma_xac_nhan])
);


-- TV5 · Quản lý | XU_LY_SU_CO
-- TV5 | XU_LY_SU_CO | Tạo bảng XU_LY_SU_CO và các ràng buộc khai báo tại bảng. [B-XU_LY_SU_CO]
CREATE TABLE [dbo].[XU_LY_SU_CO] (
    [ma_xu_ly_su_co] [int] IDENTITY(1,1) NOT NULL,
    [ma_su_co] [int] NULL,
    [ma_phuong_an] [int] NULL,
    [ma_nv_quyet_dinh] [int] NOT NULL,
    [luc_quyet_dinh] [datetime2](0) NOT NULL,
    [noi_dung_xu_ly] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,

    CONSTRAINT [PK_XU_LY_SU_CO] PRIMARY KEY CLUSTERED (	[ma_xu_ly_su_co] ASC),
    CONSTRAINT [CK_XU_LY_SU_CO_nguon_su_co] CHECK  (([ma_su_co] IS NOT NULL AND [ma_phuong_an] IS NULL OR [ma_su_co] IS NULL AND [ma_phuong_an] IS NOT NULL)),
    CONSTRAINT [CK_XU_LY_SU_CO_noi_dung] CHECK  ((len([noi_dung_xu_ly])>(0))),
    CONSTRAINT [FK_XU_LY_SU_CO_NV_QUYET_DINH] FOREIGN KEY([ma_nv_quyet_dinh]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_XU_LY_SU_CO_SU_CO] FOREIGN KEY([ma_su_co]) REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
);


-- TV5 · Quản lý | BOI_THUONG_SU_CO
-- TV5 | BOI_THUONG_SU_CO | Tạo bảng BOI_THUONG_SU_CO và các ràng buộc khai báo tại bảng. [B-BOI_THUONG_SU_CO]
CREATE TABLE [dbo].[BOI_THUONG_SU_CO] (
    [ma_boi_thuong] [int] IDENTITY(1,1) NOT NULL,
    [ma_xu_ly_su_co] [int] NULL,
    [ma_phan_hoi] [int] NULL,
    [ma_don_truc_tiep] [int] NULL,
    [loai_ho_tro] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [gia_tri] [decimal](19, 0) NOT NULL,
    [ma_voucher] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BOI_THUONG_SU_CO_trang_thai]  DEFAULT ('CHO_DUYET'),
    [ma_nv_duyet] [int] NULL,
    [luc_duyet] [datetime2](0) NULL,
    CONSTRAINT [PK_BOI_THUONG_SU_CO] PRIMARY KEY CLUSTERED (	[ma_boi_thuong] ASC),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_duyet] CHECK  (([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [luc_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [luc_duyet] IS NOT NULL)),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_gia_tri] CHECK  (([gia_tri]>(0))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_loai] CHECK  (([loai_ho_tro]='BOI_THUONG' AND [ma_voucher] IS NULL OR [loai_ho_tro]='VOUCHER' AND ([ma_voucher] IS NULL OR len([ma_voucher])>(0)) AND ([trang_thai]<>'DA_DUYET' OR [ma_voucher] IS NOT NULL))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_nguon] CHECK  (([ma_xu_ly_su_co] IS NOT NULL OR [ma_phan_hoi] IS NOT NULL)),
    CONSTRAINT [FK_BOI_THUONG_SU_CO_DON] FOREIGN KEY([ma_don_truc_tiep]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_BOI_THUONG_SU_CO_NV_DUYET] FOREIGN KEY([ma_nv_duyet]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_BOI_THUONG_SU_CO_PHAN_HOI] FOREIGN KEY([ma_phan_hoi]) REFERENCES [dbo].[PHAN_HOI] ([ma_phan_hoi]),
    CONSTRAINT [FK_BOI_THUONG_SU_CO_XU_LY] FOREIGN KEY([ma_xu_ly_su_co]) REFERENCES [dbo].[XU_LY_SU_CO] ([ma_xu_ly_su_co])
);


-- TV4 · Thu ngân | DIEU_CHINH_HOA_DON
-- TV4 | DIEU_CHINH_HOA_DON | Tạo bảng DIEU_CHINH_HOA_DON và các ràng buộc khai báo tại bảng. [B-DIEU_CHINH_HOA_DON]
CREATE TABLE [dbo].[DIEU_CHINH_HOA_DON] (
    [ma_dieu_chinh] [int] IDENTITY(1,1) NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    [so_tien_dieu_chinh] [decimal](19, 0) NOT NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [thoi_diem_ghi_nhan] [datetime2](0) NOT NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_DIEU_CHINH_HOA_DON_trang_thai]  DEFAULT ('CHO_DUYET'),
    [ma_nv_duyet] [int] NULL,
    [thoi_diem_duyet] [datetime2](0) NULL,
    [ma_boi_thuong] [int] NULL,
    CONSTRAINT [PK_DIEU_CHINH_HOA_DON] PRIMARY KEY CLUSTERED (	[ma_dieu_chinh] ASC),
    CONSTRAINT [CK_DIEU_CHINH_HOA_DON_duyet] CHECK  (([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [thoi_diem_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [thoi_diem_duyet] IS NOT NULL AND [thoi_diem_duyet]>=[thoi_diem_ghi_nhan])),
    CONSTRAINT [CK_DIEU_CHINH_HOA_DON_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [CK_DIEU_CHINH_HOA_DON_so_tien] CHECK  (([so_tien_dieu_chinh]<>(0))),
    CONSTRAINT [FK_DIEU_CHINH_HOA_DON_BOI_THUONG] FOREIGN KEY([ma_boi_thuong]) REFERENCES [dbo].[BOI_THUONG_SU_CO] ([ma_boi_thuong]),
    CONSTRAINT [FK_DIEU_CHINH_HOA_DON_HOA_DON] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_DUYET] FOREIGN KEY([ma_nv_duyet]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN] FOREIGN KEY([ma_nv_ghi_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV1 · Khách hàng | YEU_CAU_THAY_DOI
-- TV1 | YEU_CAU_THAY_DOI | Tạo bảng YEU_CAU_THAY_DOI và các ràng buộc khai báo tại bảng. [B-YEU_CAU_THAY_DOI]
CREATE TABLE [dbo].[YEU_CAU_THAY_DOI] (
    [ma_yeu_cau_doi] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [loai_yeu_cau] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta_nhu_cau] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai_yc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_YEU_CAU_THAY_DOI_trang_thai]  DEFAULT ('CHO_XU_LY'),
    [thoi_diem_tao] [datetime2](0) NOT NULL,
    CONSTRAINT [PK_YEU_CAU_THAY_DOI] PRIMARY KEY CLUSTERED (	[ma_yeu_cau_doi] ASC),
    CONSTRAINT [CK_YEU_CAU_THAY_DOI_loai] CHECK  (([loai_yeu_cau]='DOI_NHIEU_THONG_TIN' OR [loai_yeu_cau]='DOI_PHONG' OR [loai_yeu_cau]='DOI_HANG' OR [loai_yeu_cau]='DOI_NGAY')),
    CONSTRAINT [CK_YEU_CAU_THAY_DOI_trang_thai] CHECK  (([trang_thai_yc]='DA_HUY' OR [trang_thai_yc]='TU_CHOI' OR [trang_thai_yc]='DA_HOAN_TAT' OR [trang_thai_yc]='DA_CO_PHUONG_AN' OR [trang_thai_yc]='CHO_XU_LY')),
    CONSTRAINT [FK_YEU_CAU_THAY_DOI_DON_DAT_PHONG] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
);

    IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
        THROW 52411, N'File 001 chưa tạo đủ 39 bảng dbo.', 1;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- HotelBooking | Phần 2: Chỉ mục và FK cần chỉ mục đích.
-- Chạy sau 001_tao_bang_theo_tv.sql trong cùng DB.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
   OR OBJECT_ID(N'dbo.LUOT_LUU_TRU', 'U') IS NULL
   OR OBJECT_ID(N'dbo.DIEU_CHINH_HOA_DON', 'U') IS NULL
   OR COL_LENGTH(N'dbo.DON_DAT_PHONG', N'mien_coc_ap_dung') IS NULL
    THROW 52412, N'File 002 cần 39 bảng đúng mốc 021. Chạy file 001 trên DB rỗng, rồi chạy 002 trong cùng DB.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

-- Chỉ mục riêng (gồm cả chỉ mục lọc).
-- TV5 | UX_BOI_THUONG_SU_CO_ma_voucher | Bảo đảm duy nhất cho khóa UX_BOI_THUONG_SU_CO_ma_voucher của bảng BOI_THUONG_SU_CO theo điều kiện bên dưới. [I-UX_BOI_THUONG_SU_CO_ma_voucher]
CREATE UNIQUE NONCLUSTERED INDEX [UX_BOI_THUONG_SU_CO_ma_voucher] ON [dbo].[BOI_THUONG_SU_CO]
(
	[ma_voucher] ASC
)
WHERE ([ma_voucher] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_CHANG_LUU_TRU_don_dang_su_dung | Bảo đảm duy nhất cho khóa UX_CHANG_LUU_TRU_don_dang_su_dung của bảng CHANG_LUU_TRU theo điều kiện bên dưới. [I-UX_CHANG_LUU_TRU_don_dang_su_dung]
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHANG_LUU_TRU_don_dang_su_dung] ON [dbo].[CHANG_LUU_TRU]
(
	[ma_don] ASC
)
WHERE (gio_ra_thuc_te IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV4 | UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh | Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới. [I-UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh]
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_phat_sinh] ASC
)
WHERE ([ma_phat_sinh] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV4 | UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi | Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới. [I-UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi]
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_xac_nhan_goi] ASC
)
WHERE ([ma_xac_nhan_goi] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV4 | UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem | Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới. [I-UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem]
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_hoa_don_phong] ASC
)
WHERE ([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV1 | UX_KHACH_HANG_email | Bảo đảm duy nhất cho khóa UX_KHACH_HANG_email của bảng KHACH_HANG theo điều kiện bên dưới. [I-UX_KHACH_HANG_email]
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_email] ON [dbo].[KHACH_HANG]
(
	[email] ASC
)
WHERE ([email] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV1 | UX_KHACH_HANG_so_giay_to | Bảo đảm duy nhất cho khóa UX_KHACH_HANG_so_giay_to của bảng KHACH_HANG theo điều kiện bên dưới. [I-UX_KHACH_HANG_so_giay_to]
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_so_giay_to] ON [dbo].[KHACH_HANG]
(
	[so_giay_to] ASC
)
WHERE ([so_giay_to] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV1 | UX_KHACH_HANG_sql_login | Bảo đảm duy nhất cho khóa UX_KHACH_HANG_sql_login của bảng KHACH_HANG theo điều kiện bên dưới. [I-UX_KHACH_HANG_sql_login]
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_sql_login] ON [dbo].[KHACH_HANG]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_LUOT_GIU_PHONG_don_giu | Bảo đảm duy nhất cho khóa UX_LUOT_GIU_PHONG_don_giu của bảng LUOT_GIU_PHONG theo điều kiện bên dưới. [I-UX_LUOT_GIU_PHONG_don_giu]
CREATE UNIQUE NONCLUSTERED INDEX [UX_LUOT_GIU_PHONG_don_giu] ON [dbo].[LUOT_GIU_PHONG]
(
	[ma_don] ASC,
	[ma_giu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_LUOT_GIU_PHONG_don_xac_nhan | Bảo đảm duy nhất cho khóa UX_LUOT_GIU_PHONG_don_xac_nhan của bảng LUOT_GIU_PHONG theo điều kiện bên dưới. [I-UX_LUOT_GIU_PHONG_don_xac_nhan]
CREATE UNIQUE NONCLUSTERED INDEX [UX_LUOT_GIU_PHONG_don_xac_nhan] ON [dbo].[LUOT_GIU_PHONG]
(
	[ma_don] ASC
)
WHERE ([ly_do_ket_thuc]='XAC_NHAN_DAT')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV5 | UX_NHAN_VIEN_sql_login | Bảo đảm duy nhất cho khóa UX_NHAN_VIEN_sql_login của bảng NHAN_VIEN theo điều kiện bên dưới. [I-UX_NHAN_VIEN_sql_login]
CREATE UNIQUE NONCLUSTERED INDEX [UX_NHAN_VIEN_sql_login] ON [dbo].[NHAN_VIEN]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV3 | UX_PHAT_SINH_CHANG_ma_dong_kho | Bảo đảm duy nhất cho khóa UX_PHAT_SINH_CHANG_ma_dong_kho của bảng PHAT_SINH_CHANG theo điều kiện bên dưới. [I-UX_PHAT_SINH_CHANG_ma_dong_kho]
CREATE UNIQUE NONCLUSTERED INDEX [UX_PHAT_SINH_CHANG_ma_dong_kho] ON [dbo].[PHAT_SINH_CHANG]
(
	[ma_dong_kho] ASC
)
WHERE ([ma_dong_kho] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);





-- TV2 | IX_VD_PhuongAn_YeuCau | Tra các phương án của một yêu cầu để kiểm khóa nguồn. [I-IX_VD_PhuongAn_YeuCau]
CREATE INDEX IX_VD_PhuongAn_YeuCau ON dbo.PHUONG_AN_DOI_PHONG(ma_yeu_cau_doi) WHERE ma_yeu_cau_doi IS NOT NULL;






-- TV3 | UX_VAN_HANH_PHONG_chang_lan_ban_giao | Bảo đảm duy nhất cho khóa UX_VAN_HANH_PHONG_chang_lan_ban_giao của bảng VAN_HANH_PHONG theo điều kiện bên dưới. [I-UX_VAN_HANH_PHONG_chang_lan_ban_giao]
CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_chang_lan_ban_giao] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_chang] ASC,
	[lan_ban_giao] ASC
)
WHERE ([ma_chang] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV3 | UX_VAN_HANH_PHONG_phieu_don | Bảo đảm duy nhất cho khóa UX_VAN_HANH_PHONG_phieu_don của bảng VAN_HANH_PHONG theo điều kiện bên dưới. [I-UX_VAN_HANH_PHONG_phieu_don]
CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_phieu_don] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_phieu_ban_giao] ASC
)
WHERE ([ma_phieu_ban_giao] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_XAC_NHAN_DON_ma_giu | Bảo đảm duy nhất cho khóa UX_XAC_NHAN_DON_ma_giu của bảng XAC_NHAN_DON theo điều kiện bên dưới. [I-UX_XAC_NHAN_DON_ma_giu]
CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_giu] ON [dbo].[XAC_NHAN_DON]
(
	[ma_giu] ASC
)
WHERE ([ma_giu] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_XAC_NHAN_DON_ma_phuong_an | Bảo đảm duy nhất cho khóa UX_XAC_NHAN_DON_ma_phuong_an của bảng XAC_NHAN_DON theo điều kiện bên dưới. [I-UX_XAC_NHAN_DON_ma_phuong_an]
CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_phuong_an] ON [dbo].[XAC_NHAN_DON]
(
	[ma_phuong_an] ASC
)
WHERE ([ma_phuong_an] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);









-- Các khóa ngoại này cần chỉ mục UNIQUE đích ở phần trên.
-- TV2 | FK_PHUONG_AN_DOI_PHONG_YEU_CAU | Kiểm liên kết của bảng PHUONG_AN_DOI_PHONG với khóa đích khai báo bên dưới. [FK-FK_PHUONG_AN_DOI_PHONG_YEU_CAU]
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_YEU_CAU] FOREIGN KEY([ma_yeu_cau_doi])
REFERENCES [dbo].[YEU_CAU_THAY_DOI] ([ma_yeu_cau_doi]);


-- TV2 | FK_XAC_NHAN_DON_GIU | Kiểm liên kết của bảng XAC_NHAN_DON với khóa đích khai báo bên dưới. [FK-FK_XAC_NHAN_DON_GIU]
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_GIU] FOREIGN KEY([ma_don], [ma_giu])
REFERENCES [dbo].[LUOT_GIU_PHONG] ([ma_don], [ma_giu]);


-- TV2 | FK_XAC_NHAN_DON_PHUONG_AN | Kiểm liên kết của bảng XAC_NHAN_DON với khóa đích khai báo bên dưới. [FK-FK_XAC_NHAN_DON_PHUONG_AN]
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_PHUONG_AN] FOREIGN KEY([ma_phuong_an])
REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_phuong_an]);


-- TV5 | FK_XU_LY_SU_CO_PHUONG_AN | Kiểm liên kết của bảng XU_LY_SU_CO với khóa đích khai báo bên dưới. [FK-FK_XU_LY_SU_CO_PHUONG_AN]
ALTER TABLE [dbo].[XU_LY_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_SU_CO_PHUONG_AN] FOREIGN KEY([ma_phuong_an])
REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_phuong_an]);

    IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys
                   WHERE parent_object_id = OBJECT_ID(N'dbo.XU_LY_SU_CO')
                     AND name = N'FK_XU_LY_SU_CO_PHUONG_AN'
                     AND is_disabled = 0 AND is_not_trusted = 0)
       OR NOT EXISTS (SELECT 1 FROM sys.indexes
                      WHERE object_id = OBJECT_ID(N'dbo.LUOT_GIU_PHONG')
                        AND name = N'UX_LUOT_GIU_PHONG_don_giu' AND is_disabled = 0)
        THROW 52413, N'File 002 chưa hoàn tất khóa ngoại hoặc chỉ mục nền mốc 021.', 1;
EXEC(N'CREATE VIEW dbo.v3_HOA_DON_PHONG AS SELECT b.*,
(CONVERT([varchar](20),case when [luc_chot] IS NULL then ''NHAP'' else ''DA_CHOT'' end)) AS [trang_thai] FROM dbo.HOA_DON_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_BOI_THUONG_SU_CO AS
SELECT b.*, h.ma_don AS don_phan_hoi, COALESCE(p.ma_don_truc_tiep,y.ma_don) AS don_xu_ly,
 CASE WHEN h.ma_don IS NOT NULL AND h.ma_don<>COALESCE(p.ma_don_truc_tiep,y.ma_don) THEN NULL
      ELSE COALESCE(h.ma_don,p.ma_don_truc_tiep,y.ma_don,b.ma_don_truc_tiep) END AS ma_don
FROM dbo.BOI_THUONG_SU_CO b
LEFT JOIN dbo.PHAN_HOI h ON h.ma_phan_hoi=b.ma_phan_hoi
LEFT JOIN dbo.XU_LY_SU_CO x ON x.ma_xu_ly_su_co=b.ma_xu_ly_su_co
LEFT JOIN dbo.PHUONG_AN_DOI_PHONG p ON p.ma_phuong_an=x.ma_phuong_an
LEFT JOIN dbo.YEU_CAU_THAY_DOI y ON y.ma_yeu_cau_doi=p.ma_yeu_cau_doi;');
EXEC(N'CREATE VIEW dbo.v3_CHANG_LUU_TRU AS SELECT b.*,
CONVERT(varchar(20),CASE WHEN gio_ra_thuc_te IS NULL THEN ''DANG_SU_DUNG'' ELSE ''DA_KET_THUC'' END) AS [trang_thai] FROM dbo.CHANG_LUU_TRU AS b;');
EXEC(N'CREATE VIEW dbo.v3_PHUONG_AN_DOI_PHONG AS SELECT b.*,
(CONVERT([varchar](12),case when [ma_goi_de_xuat] IS NULL then ''THEO_DEM'' else ''THEO_GOI'' end)) AS [hinh_thuc_tinh_gia],
(CONVERT([decimal](19,0),case when [ma_goi_de_xuat] IS NULL then datediff(day,[tu_ngay_de_xuat],[den_ngay_de_xuat])*[don_gia_dem_de_xuat] else [gia_goi_de_xuat] end)) AS [tong_gia_de_xuat] FROM dbo.PHUONG_AN_DOI_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_DON_DAT_PHONG AS SELECT b.*,
(case when [loai_ky_ap_dung]=''THUONG'' then (48)  end) AS [moc_hoan_du_gio],
(case when [loai_ky_ap_dung]=''THUONG'' then (24)  end) AS [moc_hoan_mot_phan_gio],
(CONVERT([decimal](5,2),case [loai_ky_ap_dung] when ''THUONG'' then (100) when ''LE'' then (0)  end)) AS [ty_le_hoan_tu_moc_du],
(CONVERT([decimal](5,2),case [loai_ky_ap_dung] when ''THUONG'' then (50) when ''LE'' then (0)  end)) AS [ty_le_hoan_tu_moc_mot_phan],
(CONVERT([decimal](5,2),case when [loai_ky_ap_dung] IS NOT NULL then (0)  end)) AS [ty_le_hoan_duoi_moc],
(CONVERT([decimal](5,2),case when [loai_ky_ap_dung] IS NOT NULL then (100)  end)) AS [ty_le_hoan_loi_khach_san],
(CONVERT([decimal](5,2),case when [loai_ky_ap_dung]=''LE'' then (100) when [loai_ky_ap_dung]=''THUONG'' AND [mien_coc_ap_dung]=(1) then (0) when [loai_ky_ap_dung]=''THUONG'' AND [mien_coc_ap_dung]=(0) then (30)  end)) AS [ty_le_coc_ap_dung] FROM dbo.DON_DAT_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_LUOT_GIU_PHONG AS SELECT b.*,
(dateadd(minute,(30),[luc_giu])) AS [luc_het_han],
(CONVERT([varchar](12),case when [ma_goi] IS NULL then ''THEO_DEM'' else ''THEO_GOI'' end)) AS [hinh_thuc_tinh_gia],
(CONVERT([decimal](19,0),case when [ma_goi] IS NULL then datediff(day,[ngay_den_giu],[ngay_di_giu])*[don_gia_dem_da_bao] else [gia_goi_da_bao] end)) AS [tong_gia_da_bao],
CASE WHEN ly_do_ket_thuc=''HET_HAN_GIU'' THEN DATEADD(minute,30,luc_giu) ELSE gio_dong_som END AS luc_ket_thuc FROM dbo.LUOT_GIU_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_PHAN_HOI AS SELECT b.*,
CONVERT(varchar(20),CASE WHEN luc_ket_thuc IS NOT NULL THEN ''DA_XU_LY'' WHEN luc_tiep_nhan IS NOT NULL THEN ''DANG_XU_LY'' ELSE ''MOI_GUI'' END) AS [trang_thai] FROM dbo.PHAN_HOI AS b;');
EXEC(N'CREATE VIEW dbo.v3_CHI_TIET_HOA_DON_PHONG AS SELECT b.*,
(CONVERT([varchar](20),case when [ma_xac_nhan_goi] IS NOT NULL then ''TIEN_GOI'' when [ma_phat_sinh] IS NOT NULL then ''PHI_PHAT_SINH'' else ''TIEN_PHONG_DEM'' end)) AS [loai_dong] FROM dbo.CHI_TIET_HOA_DON_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_VAN_HANH_PHONG AS SELECT b.*,
(CONVERT([varchar](12),case when [ma_chang] IS NOT NULL then ''BAN_GIAO'' when [ma_phieu_ban_giao] IS NOT NULL then ''DON'' else ''BT'' end)) AS [loai_phieu],
(CONVERT([varchar](16),case when [ma_chang] IS NOT NULL then case when [ma_phong_dich] IS NOT NULL then ''CHUYEN_PHONG'' else ''TRA_PHONG'' end  end)) AS [loai_ban_giao] FROM dbo.VAN_HANH_PHONG AS b;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_BoiThuong ON dbo.BOI_THUONG_SU_CO AFTER INSERT,UPDATE AS
IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.v3_BOI_THUONG_SU_CO v WITH(UPDLOCK,HOLDLOCK) ON v.ma_boi_thuong=i.ma_boi_thuong
 LEFT JOIN dbo.PHAN_HOI h WITH(UPDLOCK,HOLDLOCK) ON h.ma_phan_hoi=i.ma_phan_hoi
 LEFT JOIN dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK) ON d.ma_don=v.ma_don
 WHERE h.ma_luot<>d.ma_luot OR v.ma_don IS NULL OR (i.ma_don_truc_tiep IS NOT NULL AND (v.don_phan_hoi IS NOT NULL OR v.don_xu_ly IS NOT NULL)))
 THROW 54101,N''Căn cứ khác đơn, thiếu đơn hoặc lưu trùng đơn trực tiếp.'',1;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_XuLy ON dbo.XU_LY_SU_CO AFTER INSERT,UPDATE AS
BEGIN
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.PHUONG_AN_DOI_PHONG p WITH(UPDLOCK,HOLDLOCK) ON p.ma_phuong_an=i.ma_phuong_an WHERE p.ma_su_co IS NULL)
 THROW 54102,N''Phương án xử lý phải có sự cố.'',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON i.ma_xu_ly_su_co=d.ma_xu_ly_su_co
 JOIN dbo.BOI_THUONG_SU_CO b WITH(UPDLOCK,HOLDLOCK) ON b.ma_xu_ly_su_co=i.ma_xu_ly_su_co
 WHERE EXISTS(SELECT i.ma_phuong_an,i.ma_su_co EXCEPT SELECT d.ma_phuong_an,d.ma_su_co))
 THROW 54103,N''Giữ nguồn xử lý đã dùng cho bồi thường.'',1;
END;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_PhuongAn ON dbo.PHUONG_AN_DOI_PHONG AFTER UPDATE AS
IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_phuong_an=i.ma_phuong_an
 JOIN dbo.XU_LY_SU_CO x WITH(UPDLOCK,HOLDLOCK) ON x.ma_phuong_an=i.ma_phuong_an
 WHERE i.ma_su_co IS NULL OR (EXISTS(SELECT i.ma_su_co,i.ma_don_truc_tiep,i.ma_yeu_cau_doi EXCEPT SELECT d.ma_su_co,d.ma_don_truc_tiep,d.ma_yeu_cau_doi) AND EXISTS (SELECT 1 FROM dbo.BOI_THUONG_SU_CO b WITH(UPDLOCK,HOLDLOCK) WHERE b.ma_xu_ly_su_co=x.ma_xu_ly_su_co)))
 THROW 54104,N''Giữ căn cứ phương án đã dùng để xử lý sự cố.'',1;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_PhanHoi ON dbo.PHAN_HOI AFTER UPDATE AS
IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_phan_hoi=i.ma_phan_hoi
 JOIN dbo.BOI_THUONG_SU_CO b WITH(UPDLOCK,HOLDLOCK) ON b.ma_phan_hoi=i.ma_phan_hoi
 WHERE EXISTS(SELECT i.ma_don,i.ma_luot EXCEPT SELECT d.ma_don,d.ma_luot))
 THROW 54105,N''Giữ bối cảnh phản hồi đã dùng cho bồi thường.'',1;');
EXEC(N'CREATE TRIGGER dbo.tr_VD_KhoaDonYeuCau ON dbo.YEU_CAU_THAY_DOI AFTER UPDATE AS
IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_yeu_cau_doi=i.ma_yeu_cau_doi
 JOIN dbo.PHUONG_AN_DOI_PHONG p WITH(UPDLOCK,HOLDLOCK) ON p.ma_yeu_cau_doi=i.ma_yeu_cau_doi
 WHERE i.ma_don<>d.ma_don)
 THROW 53804,N''Giữ đơn của yêu cầu đã có phương án.'',1;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_DonCuaLuot ON dbo.DON_DAT_PHONG AFTER UPDATE AS
BEGIN
 IF NOT UPDATE(ma_luot) RETURN;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON i.ma_don=d.ma_don
 JOIN dbo.v3_BOI_THUONG_SU_CO v WITH(UPDLOCK,HOLDLOCK) ON v.ma_don=i.ma_don
 JOIN dbo.PHAN_HOI h WITH(UPDLOCK,HOLDLOCK) ON h.ma_phan_hoi=v.ma_phan_hoi
 WHERE d.ma_luot<>i.ma_luot AND h.ma_luot<>i.ma_luot)
 THROW 54106,N''Đơn đích phải thuộc lượt đã ghi trong phản hồi.'',1;
END;');
    EXEC sys.sp_addextendedproperty @name=N'VanDap.Schema',@value=N'VD-3NF-2';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

