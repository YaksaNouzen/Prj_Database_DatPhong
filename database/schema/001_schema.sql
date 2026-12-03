-- HotelBooking: lược đồ SQL Server sau migration 021, bản chuyển tiếp.
-- Chỉ chạy trên cơ sở dữ liệu rỗng đã chọn trong SSMS.
-- Không phải script nâng cấp hoặc chuyển dữ liệu đang có.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BANG_GIA_PHONG](
	[ma_gia] [int] IDENTITY(1,1) NOT NULL,
	[ma_hang] [int] NOT NULL,
	[loai_dem] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[tu_ngay] [date] NOT NULL,
	[den_ngay] [date] NULL,
	[don_gia] [decimal](19, 0) NOT NULL,
	[ma_nv_cap_nhat] [int] NOT NULL,
	[luc_cap_nhat] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_BANG_GIA_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_gia] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_BANG_GIA_PHONG_hang_loai_tu] UNIQUE NONCLUSTERED 
(
	[ma_hang] ASC,
	[loai_dem] ASC,
	[tu_ngay] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_BANG_GIA_PHONG_don_gia] CHECK  (([don_gia]>=(0)))
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG] CHECK CONSTRAINT [CK_BANG_GIA_PHONG_don_gia]
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_BANG_GIA_PHONG_hieu_luc] CHECK  (([den_ngay] IS NULL OR [den_ngay]>[tu_ngay]))
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG] CHECK CONSTRAINT [CK_BANG_GIA_PHONG_hieu_luc]
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_BANG_GIA_PHONG_loai_dem] CHECK  (([loai_dem]='LE' OR [loai_dem]='THUONG'))
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG] CHECK CONSTRAINT [CK_BANG_GIA_PHONG_loai_dem]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BO_PHAN](
	[ma_bo_phan] [int] IDENTITY(1,1) NOT NULL,
	[ten_bo_phan] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_BO_PHAN] PRIMARY KEY CLUSTERED 
(
	[ma_bo_phan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BOI_THUONG_SU_CO](
	[ma_boi_thuong] [int] IDENTITY(1,1) NOT NULL,
	[ma_xu_ly_su_co] [int] NULL,
	[ma_phan_hoi] [int] NULL,
	[ma_don] [int] NOT NULL,
	[loai_ho_tro] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[gia_tri] [decimal](19, 0) NOT NULL,
	[ma_voucher] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_nv_duyet] [int] NULL,
	[luc_duyet] [datetime2](0) NULL,
 CONSTRAINT [PK_BOI_THUONG_SU_CO] PRIMARY KEY CLUSTERED 
(
	[ma_boi_thuong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_BOI_THUONG_SU_CO_ma_voucher] ON [dbo].[BOI_THUONG_SU_CO]
(
	[ma_voucher] ASC
)
WHERE ([ma_voucher] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] ADD  CONSTRAINT [DF_BOI_THUONG_SU_CO_trang_thai]  DEFAULT ('CHO_DUYET') FOR [trang_thai]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [CK_BOI_THUONG_SU_CO_duyet] CHECK  (([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [luc_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [luc_duyet] IS NOT NULL))
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [CK_BOI_THUONG_SU_CO_duyet]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [CK_BOI_THUONG_SU_CO_gia_tri] CHECK  (([gia_tri]>(0)))
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [CK_BOI_THUONG_SU_CO_gia_tri]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [CK_BOI_THUONG_SU_CO_loai] CHECK  (([loai_ho_tro]='BOI_THUONG' AND [ma_voucher] IS NULL OR [loai_ho_tro]='VOUCHER' AND ([ma_voucher] IS NULL OR len([ma_voucher])>(0)) AND ([trang_thai]<>'DA_DUYET' OR [ma_voucher] IS NOT NULL)))
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [CK_BOI_THUONG_SU_CO_loai]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [CK_BOI_THUONG_SU_CO_ly_do] CHECK  ((len([ly_do])>(0)))
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [CK_BOI_THUONG_SU_CO_ly_do]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [CK_BOI_THUONG_SU_CO_nguon] CHECK  (([ma_xu_ly_su_co] IS NOT NULL OR [ma_phan_hoi] IS NOT NULL))
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [CK_BOI_THUONG_SU_CO_nguon]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CHANG_LUU_TRU](
	[ma_chang] [int] IDENTITY(1,1) NOT NULL,
	[ma_don] [int] NOT NULL,
	[ma_phong] [int] NOT NULL,
	[tu_dem] [date] NOT NULL,
	[den_dem] [date] NOT NULL,
	[don_gia_ap_dung] [decimal](19, 0) NULL,
	[trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[gio_vao_thuc_te] [datetime2](0) NOT NULL,
	[gio_ra_thuc_te] [datetime2](0) NULL,
	[hinh_thuc_bat_dau] [varchar](16) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_nv_mo] [int] NOT NULL,
	[ma_nv_dong] [int] NULL,
 CONSTRAINT [PK_CHANG_LUU_TRU] PRIMARY KEY CLUSTERED 
(
	[ma_chang] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHANG_LUU_TRU_don_dang_su_dung] ON [dbo].[CHANG_LUU_TRU]
(
	[ma_don] ASC
)
WHERE ([trang_thai]='DANG_SU_DUNG')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [CK_CHANG_LUU_TRU_bat_dau] CHECK  (([hinh_thuc_bat_dau]='CHUYEN_PHONG' OR [hinh_thuc_bat_dau]='TU_XA' OR [hinh_thuc_bat_dau]='TRUC_TIEP' OR [hinh_thuc_bat_dau]='GIA_HAN' AND ([trang_thai]='DA_KET_THUC' OR [tu_dem]<[den_dem])))
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU] CHECK CONSTRAINT [CK_CHANG_LUU_TRU_bat_dau]
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [CK_CHANG_LUU_TRU_don_gia] CHECK  (([don_gia_ap_dung] IS NULL OR [don_gia_ap_dung]>=(0)))
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU] CHECK CONSTRAINT [CK_CHANG_LUU_TRU_don_gia]
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [CK_CHANG_LUU_TRU_ky_o] CHECK  (([tu_dem]<=[den_dem]))
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU] CHECK CONSTRAINT [CK_CHANG_LUU_TRU_ky_o]
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [CK_CHANG_LUU_TRU_trang_thai] CHECK  (([trang_thai]='DANG_SU_DUNG' AND [gio_ra_thuc_te] IS NULL AND [ma_nv_dong] IS NULL OR [trang_thai]='DA_KET_THUC' AND [gio_ra_thuc_te] IS NOT NULL AND [gio_ra_thuc_te]>=[gio_vao_thuc_te] AND [ma_nv_dong] IS NOT NULL))
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU] CHECK CONSTRAINT [CK_CHANG_LUU_TRU_trang_thai]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO](
	[ma_dong_kho] [int] IDENTITY(1,1) NOT NULL,
	[ma_chung_tu] [int] NOT NULL,
	[ma_vat_tu] [int] NOT NULL,
	[so_luong] [decimal](12, 3) NOT NULL,
 CONSTRAINT [PK_CHI_TIET_CHUNG_TU_KHO] PRIMARY KEY CLUSTERED 
(
	[ma_dong_kho] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO]  WITH CHECK ADD  CONSTRAINT [CK_CHI_TIET_CHUNG_TU_KHO_so_luong] CHECK  (([so_luong]>(0)))
GO
ALTER TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO] CHECK CONSTRAINT [CK_CHI_TIET_CHUNG_TU_KHO_so_luong]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CHI_TIET_GOI](
	[ma_goi] [int] NOT NULL,
	[ma_dich_vu] [int] NOT NULL,
	[so_luong_kem] [decimal](12, 3) NULL,
 CONSTRAINT [PK_CHI_TIET_GOI] PRIMARY KEY CLUSTERED 
(
	[ma_goi] ASC,
	[ma_dich_vu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[CHI_TIET_GOI]  WITH CHECK ADD  CONSTRAINT [CK_CHI_TIET_GOI_so_luong] CHECK  (([so_luong_kem] IS NULL OR [so_luong_kem]>(0)))
GO
ALTER TABLE [dbo].[CHI_TIET_GOI] CHECK CONSTRAINT [CK_CHI_TIET_GOI_so_luong]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CHI_TIET_HOA_DON_PHONG](
	[ma_dong_hd] [int] IDENTITY(1,1) NOT NULL,
	[ma_hoa_don_phong] [int] NOT NULL,
	[dien_giai] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[so_luong] [decimal](12, 3) NOT NULL,
	[don_gia] [decimal](19, 0) NOT NULL,
	[ma_phat_sinh] [int] NULL,
	[ma_xac_nhan_goi] [int] NULL,
	[loai_dong]  AS (CONVERT([varchar](20),case when [ma_xac_nhan_goi] IS NOT NULL then 'TIEN_GOI' when [ma_phat_sinh] IS NOT NULL then 'PHI_PHAT_SINH' else 'TIEN_PHONG_DEM' end)),
 CONSTRAINT [PK_CHI_TIET_HOA_DON_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_dong_hd] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_phat_sinh] ASC
)
WHERE ([ma_phat_sinh] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_xac_nhan_goi] ASC
)
WHERE ([ma_xac_nhan_goi] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_hoa_don_phong] ASC
)
WHERE ([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia]>=(0)))
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG] CHECK CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_gia_va_so_luong]
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_nguon] CHECK  (([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL AND [so_luong]=floor([so_luong]) OR [ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NOT NULL AND [so_luong]=(1) OR [ma_phat_sinh] IS NOT NULL AND [ma_xac_nhan_goi] IS NULL))
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG] CHECK CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_nguon]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CHI_TIET_HOA_DON_TONG](
	[ma_hoa_don_tong] [int] NOT NULL,
	[ma_hoa_don_phong] [int] NOT NULL,
 CONSTRAINT [PK_CHI_TIET_HOA_DON_TONG] PRIMARY KEY CLUSTERED 
(
	[ma_hoa_don_tong] ASC,
	[ma_hoa_don_phong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CHUNG_TU_KHO](
	[ma_chung_tu] [int] IDENTITY(1,1) NOT NULL,
	[loai_chung_tu] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_nv_lap] [int] NOT NULL,
	[luc_lap] [datetime2](0) NOT NULL,
	[trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[luc_ghi_so] [datetime2](0) NULL,
 CONSTRAINT [PK_CHUNG_TU_KHO] PRIMARY KEY CLUSTERED 
(
	[ma_chung_tu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[CHUNG_TU_KHO]  WITH CHECK ADD  CONSTRAINT [CK_CHUNG_TU_KHO_ghi_so] CHECK  ((([trang_thai]<>'DA_GHI_SO' OR [luc_ghi_so] IS NOT NULL) AND ([luc_ghi_so] IS NULL OR [luc_ghi_so]>=[luc_lap])))
GO
ALTER TABLE [dbo].[CHUNG_TU_KHO] CHECK CONSTRAINT [CK_CHUNG_TU_KHO_ghi_so]
GO
ALTER TABLE [dbo].[CHUNG_TU_KHO]  WITH CHECK ADD  CONSTRAINT [CK_CHUNG_TU_KHO_loai] CHECK  (([loai_chung_tu]='XUAT' OR [loai_chung_tu]='NHAP'))
GO
ALTER TABLE [dbo].[CHUNG_TU_KHO] CHECK CONSTRAINT [CK_CHUNG_TU_KHO_loai]
GO
ALTER TABLE [dbo].[CHUNG_TU_KHO]  WITH CHECK ADD  CONSTRAINT [CK_CHUNG_TU_KHO_ly_do] CHECK  ((len([ly_do])>(0)))
GO
ALTER TABLE [dbo].[CHUNG_TU_KHO] CHECK CONSTRAINT [CK_CHUNG_TU_KHO_ly_do]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DICH_VU](
	[ma_dich_vu] [int] IDENTITY(1,1) NOT NULL,
	[ten_dich_vu] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[don_vi_tinh] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[co_tinh_phi] [bit] NOT NULL,
	[gia_hien_hanh] [decimal](19, 0) NULL,
	[trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_DICH_VU] PRIMARY KEY CLUSTERED 
(
	[ma_dich_vu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[DICH_VU]  WITH CHECK ADD  CONSTRAINT [CK_DICH_VU_gia] CHECK  (([gia_hien_hanh] IS NULL OR [gia_hien_hanh]>=(0)))
GO
ALTER TABLE [dbo].[DICH_VU] CHECK CONSTRAINT [CK_DICH_VU_gia]
GO
ALTER TABLE [dbo].[DICH_VU]  WITH CHECK ADD  CONSTRAINT [CK_DICH_VU_gia_khi_tinh_phi] CHECK  (([co_tinh_phi]=(0) OR [gia_hien_hanh] IS NOT NULL))
GO
ALTER TABLE [dbo].[DICH_VU] CHECK CONSTRAINT [CK_DICH_VU_gia_khi_tinh_phi]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DIEU_CHINH_HOA_DON](
	[ma_dieu_chinh] [int] IDENTITY(1,1) NOT NULL,
	[ma_hoa_don_phong] [int] NOT NULL,
	[so_tien_dieu_chinh] [decimal](19, 0) NOT NULL,
	[ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_nv_ghi_nhan] [int] NOT NULL,
	[thoi_diem_ghi_nhan] [datetime2](0) NOT NULL,
	[trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_nv_duyet] [int] NULL,
	[thoi_diem_duyet] [datetime2](0) NULL,
	[ma_boi_thuong] [int] NULL,
 CONSTRAINT [PK_DIEU_CHINH_HOA_DON] PRIMARY KEY CLUSTERED 
(
	[ma_dieu_chinh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON] ADD  CONSTRAINT [DF_DIEU_CHINH_HOA_DON_trang_thai]  DEFAULT ('CHO_DUYET') FOR [trang_thai]
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON]  WITH CHECK ADD  CONSTRAINT [CK_DIEU_CHINH_HOA_DON_duyet] CHECK  (([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [thoi_diem_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [thoi_diem_duyet] IS NOT NULL AND [thoi_diem_duyet]>=[thoi_diem_ghi_nhan]))
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON] CHECK CONSTRAINT [CK_DIEU_CHINH_HOA_DON_duyet]
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON]  WITH CHECK ADD  CONSTRAINT [CK_DIEU_CHINH_HOA_DON_ly_do] CHECK  ((len([ly_do])>(0)))
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON] CHECK CONSTRAINT [CK_DIEU_CHINH_HOA_DON_ly_do]
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON]  WITH CHECK ADD  CONSTRAINT [CK_DIEU_CHINH_HOA_DON_so_tien] CHECK  (([so_tien_dieu_chinh]<>(0)))
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON] CHECK CONSTRAINT [CK_DIEU_CHINH_HOA_DON_so_tien]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DON_DAT_PHONG](
	[ma_don] [int] IDENTITY(1,1) NOT NULL,
	[ma_luot] [int] NOT NULL,
	[ma_hang] [int] NOT NULL,
	[ngay_den] [date] NOT NULL,
	[ngay_di] [date] NOT NULL,
	[trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_phong_du_kien] [int] NULL,
	[thoi_diem_dong] [datetime2](0) NULL,
	[ly_do_dong] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ma_nv_dong] [int] NULL,
	[hinh_thuc_tinh_gia] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[loai_ky_ap_dung] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[moc_hoan_du_gio]  AS (case when [loai_ky_ap_dung]='THUONG' then (48)  end),
	[moc_hoan_mot_phan_gio]  AS (case when [loai_ky_ap_dung]='THUONG' then (24)  end),
	[ty_le_hoan_tu_moc_du]  AS (CONVERT([decimal](5,2),case [loai_ky_ap_dung] when 'THUONG' then (100) when 'LE' then (0)  end)),
	[ty_le_hoan_tu_moc_mot_phan]  AS (CONVERT([decimal](5,2),case [loai_ky_ap_dung] when 'THUONG' then (50) when 'LE' then (0)  end)),
	[ty_le_hoan_duoi_moc]  AS (CONVERT([decimal](5,2),case when [loai_ky_ap_dung] IS NOT NULL then (0)  end)),
	[ty_le_hoan_loi_khach_san]  AS (CONVERT([decimal](5,2),case when [loai_ky_ap_dung] IS NOT NULL then (100)  end)),
	[mien_coc_ap_dung] [bit] NULL,
	[ty_le_coc_ap_dung]  AS (CONVERT([decimal](5,2),case when [loai_ky_ap_dung]='LE' then (100) when [loai_ky_ap_dung]='THUONG' AND [mien_coc_ap_dung]=(1) then (0) when [loai_ky_ap_dung]='THUONG' AND [mien_coc_ap_dung]=(0) then (30)  end)),
 CONSTRAINT [PK_DON_DAT_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_don] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_DON_DAT_PHONG_luot_don] UNIQUE NONCLUSTERED 
(
	[ma_luot] ASC,
	[ma_don] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] ADD  CONSTRAINT [DF_DON_DAT_PHONG_trang_thai]  DEFAULT ('CHO_XEP') FOR [trang_thai]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_DON_DAT_PHONG_chinh_sach_coc_hoan] CHECK  (([loai_ky_ap_dung] IS NULL AND [mien_coc_ap_dung] IS NULL OR [loai_ky_ap_dung] IS NOT NULL AND [hinh_thuc_tinh_gia] IS NOT NULL AND [mien_coc_ap_dung] IS NOT NULL AND ([loai_ky_ap_dung]='THUONG' OR [loai_ky_ap_dung]='LE' AND [mien_coc_ap_dung]=(0))))
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [CK_DON_DAT_PHONG_chinh_sach_coc_hoan]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_DON_DAT_PHONG_chinh_sach_da_xac_nhan] CHECK  (([trang_thai]<>'DA_XAC_NHAN' OR [hinh_thuc_tinh_gia] IS NOT NULL AND [loai_ky_ap_dung] IS NOT NULL AND [mien_coc_ap_dung] IS NOT NULL))
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [CK_DON_DAT_PHONG_chinh_sach_da_xac_nhan]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_DON_DAT_PHONG_hinh_thuc_gia] CHECK  (([hinh_thuc_tinh_gia] IS NULL OR ([hinh_thuc_tinh_gia]='THEO_GOI' OR [hinh_thuc_tinh_gia]='THEO_DEM')))
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [CK_DON_DAT_PHONG_hinh_thuc_gia]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_DON_DAT_PHONG_ky_o] CHECK  (([ngay_den]<[ngay_di]))
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [CK_DON_DAT_PHONG_ky_o]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_DON_DAT_PHONG_phong_da_xac_nhan] CHECK  (([trang_thai]<>'DA_XAC_NHAN' OR [ma_phong_du_kien] IS NOT NULL))
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [CK_DON_DAT_PHONG_phong_da_xac_nhan]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_DON_DAT_PHONG_thong_tin_dong] CHECK  ((([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA') AND [thoi_diem_dong] IS NOT NULL AND [ly_do_dong] IS NOT NULL OR NOT ([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA') AND [thoi_diem_dong] IS NULL AND [ly_do_dong] IS NULL AND [ma_nv_dong] IS NULL))
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [CK_DON_DAT_PHONG_thong_tin_dong]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_DON_DAT_PHONG_trang_thai] CHECK  (([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA' OR [trang_thai]='DANG_O' OR [trang_thai]='DA_XAC_NHAN' OR [trang_thai]='CHO_LE_TAN_XAC_NHAN' OR [trang_thai]='CHO_KHACH_XAC_NHAN' OR [trang_thai]='CHO_XEP'))
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [CK_DON_DAT_PHONG_trang_thai]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[GOI_LUU_TRU](
	[ma_goi] [int] IDENTITY(1,1) NOT NULL,
	[ma_hang] [int] NOT NULL,
	[ten_goi] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[phien_ban] [int] NOT NULL,
	[so_dem_co_dinh] [int] NULL,
	[gia_goi] [decimal](19, 0) NOT NULL,
	[trang_thai_mo_ban] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_GOI_LUU_TRU] PRIMARY KEY CLUSTERED 
(
	[ma_goi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[GOI_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [CK_GOI_LUU_TRU_gia] CHECK  (([gia_goi]>=(0)))
GO
ALTER TABLE [dbo].[GOI_LUU_TRU] CHECK CONSTRAINT [CK_GOI_LUU_TRU_gia]
GO
ALTER TABLE [dbo].[GOI_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [CK_GOI_LUU_TRU_mo_ban] CHECK  (([trang_thai_mo_ban]='NGUNG_BAN' OR [trang_thai_mo_ban]='MO_BAN'))
GO
ALTER TABLE [dbo].[GOI_LUU_TRU] CHECK CONSTRAINT [CK_GOI_LUU_TRU_mo_ban]
GO
ALTER TABLE [dbo].[GOI_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [CK_GOI_LUU_TRU_phien_ban] CHECK  (([phien_ban]>(0)))
GO
ALTER TABLE [dbo].[GOI_LUU_TRU] CHECK CONSTRAINT [CK_GOI_LUU_TRU_phien_ban]
GO
ALTER TABLE [dbo].[GOI_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [CK_GOI_LUU_TRU_so_dem] CHECK  (([so_dem_co_dinh] IS NULL OR [so_dem_co_dinh]>(0)))
GO
ALTER TABLE [dbo].[GOI_LUU_TRU] CHECK CONSTRAINT [CK_GOI_LUU_TRU_so_dem]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[HANG_PHONG](
	[ma_hang] [int] IDENTITY(1,1) NOT NULL,
	[ten_hang] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_HANG_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_hang] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[HANG_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_HANG_PHONG_trang_thai] CHECK  (([trang_thai]='NGUNG_BAN' OR [trang_thai]='MO_BAN'))
GO
ALTER TABLE [dbo].[HANG_PHONG] CHECK CONSTRAINT [CK_HANG_PHONG_trang_thai]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[HOA_DON_PHONG](
	[ma_hoa_don_phong] [int] IDENTITY(1,1) NOT NULL,
	[ma_chang] [int] NOT NULL,
	[luc_lap] [datetime2](0) NOT NULL,
	[ma_nv_chot] [int] NULL,
	[luc_chot] [datetime2](0) NULL,
	[trang_thai]  AS (CONVERT([varchar](20),case when [luc_chot] IS NULL then 'NHAP' else 'DA_CHOT' end)),
 CONSTRAINT [PK_HOA_DON_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_hoa_don_phong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_HOA_DON_PHONG_ma_chang] UNIQUE NONCLUSTERED 
(
	[ma_chang] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[HOA_DON_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_HOA_DON_PHONG_chot] CHECK  (([ma_nv_chot] IS NULL AND [luc_chot] IS NULL OR [ma_nv_chot] IS NOT NULL AND [luc_chot] IS NOT NULL AND [luc_chot]>=[luc_lap]))
GO
ALTER TABLE [dbo].[HOA_DON_PHONG] CHECK CONSTRAINT [CK_HOA_DON_PHONG_chot]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[HOA_DON_TONG](
	[ma_hoa_don_tong] [int] IDENTITY(1,1) NOT NULL,
	[ma_luot] [int] NOT NULL,
	[ma_giao_dich_thanh_toan] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[luc_thanh_toan] [datetime2](0) NOT NULL,
	[ma_nv_lap] [int] NOT NULL,
 CONSTRAINT [PK_HOA_DON_TONG] PRIMARY KEY CLUSTERED 
(
	[ma_hoa_don_tong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_HOA_DON_TONG_giao_dich] UNIQUE NONCLUSTERED 
(
	[ma_giao_dich_thanh_toan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[HOA_DON_TONG]  WITH CHECK ADD  CONSTRAINT [CK_HOA_DON_TONG_giao_dich] CHECK  ((len([ma_giao_dich_thanh_toan])>(0)))
GO
ALTER TABLE [dbo].[HOA_DON_TONG] CHECK CONSTRAINT [CK_HOA_DON_TONG_giao_dich]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KHACH_HANG](
	[ma_khach] [int] IDENTITY(1,1) NOT NULL,
	[ho_ten] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[so_dien_thoai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[email] [nvarchar](254) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[so_giay_to] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[sql_login] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_KHACH_HANG] PRIMARY KEY CLUSTERED 
(
	[ma_khach] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_KHACH_HANG_so_dien_thoai] UNIQUE NONCLUSTERED 
(
	[so_dien_thoai] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_email] ON [dbo].[KHACH_HANG]
(
	[email] ASC
)
WHERE ([email] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_so_giay_to] ON [dbo].[KHACH_HANG]
(
	[so_giay_to] ASC
)
WHERE ([so_giay_to] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_sql_login] ON [dbo].[KHACH_HANG]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[KHACH_HANG]  WITH CHECK ADD  CONSTRAINT [CK_KHACH_HANG_trang_thai] CHECK  (([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG'))
GO
ALTER TABLE [dbo].[KHACH_HANG] CHECK CONSTRAINT [CK_KHACH_HANG_trang_thai]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KHOAN_COC](
	[ma_coc] [int] IDENTITY(1,1) NOT NULL,
	[ma_don] [int] NOT NULL,
	[ma_giao_dich_coc] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[so_tien_nhan] [decimal](19, 0) NOT NULL,
	[phuong_thuc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[luc_nhan] [datetime2](0) NOT NULL,
	[ma_nv_nhan] [int] NOT NULL,
 CONSTRAINT [PK_KHOAN_COC] PRIMARY KEY CLUSTERED 
(
	[ma_coc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_KHOAN_COC_giao_dich] UNIQUE NONCLUSTERED 
(
	[ma_giao_dich_coc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[KHOAN_COC]  WITH CHECK ADD  CONSTRAINT [CK_KHOAN_COC_giao_dich] CHECK  ((len([ma_giao_dich_coc])>(0)))
GO
ALTER TABLE [dbo].[KHOAN_COC] CHECK CONSTRAINT [CK_KHOAN_COC_giao_dich]
GO
ALTER TABLE [dbo].[KHOAN_COC]  WITH CHECK ADD  CONSTRAINT [CK_KHOAN_COC_so_tien] CHECK  (([so_tien_nhan]>(0)))
GO
ALTER TABLE [dbo].[KHOAN_COC] CHECK CONSTRAINT [CK_KHOAN_COC_so_tien]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KHOAN_THU](
	[ma_khoan_thu] [int] IDENTITY(1,1) NOT NULL,
	[ma_luot] [int] NOT NULL,
	[ma_giao_dich_thu] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[loai_thu] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[so_tien_thu] [decimal](19, 0) NOT NULL,
	[phuong_thuc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[luc_thu] [datetime2](0) NOT NULL,
	[ma_nv_thu] [int] NOT NULL,
	[ten_ben_tra] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_KHOAN_THU] PRIMARY KEY CLUSTERED 
(
	[ma_khoan_thu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_KHOAN_THU_giao_dich] UNIQUE NONCLUSTERED 
(
	[ma_giao_dich_thu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[KHOAN_THU]  WITH CHECK ADD  CONSTRAINT [CK_KHOAN_THU_giao_dich] CHECK  ((len([ma_giao_dich_thu])>(0)))
GO
ALTER TABLE [dbo].[KHOAN_THU] CHECK CONSTRAINT [CK_KHOAN_THU_giao_dich]
GO
ALTER TABLE [dbo].[KHOAN_THU]  WITH CHECK ADD  CONSTRAINT [CK_KHOAN_THU_loai] CHECK  (([loai_thu]='THU_KHI_THANH_TOAN' OR [loai_thu]='TRA_TRUOC'))
GO
ALTER TABLE [dbo].[KHOAN_THU] CHECK CONSTRAINT [CK_KHOAN_THU_loai]
GO
ALTER TABLE [dbo].[KHOAN_THU]  WITH CHECK ADD  CONSTRAINT [CK_KHOAN_THU_so_tien] CHECK  (([so_tien_thu]>(0)))
GO
ALTER TABLE [dbo].[KHOAN_THU] CHECK CONSTRAINT [CK_KHOAN_THU_so_tien]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LICH_NGAY_LE](
	[ngay_le] [date] NOT NULL,
	[ten_dip_le] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[nguon_lich] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_nv_xac_nhan] [int] NOT NULL,
	[luc_xac_nhan] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_LICH_NGAY_LE] PRIMARY KEY CLUSTERED 
(
	[ngay_le] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LICH_SU_LIEN_HE](
	[ma_lien_he] [int] IDENTITY(1,1) NOT NULL,
	[ma_don] [int] NULL,
	[ma_le_tan] [int] NOT NULL,
	[thoi_diem_lien_he] [datetime2](0) NOT NULL,
	[kenh_lien_he] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ket_qua] [varchar](40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_phuong_an] [int] NULL,
	[gio_hen_den] [datetime2](0) NULL,
	[ghi_chu] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_LICH_SU_LIEN_HE] PRIMARY KEY CLUSTERED 
(
	[ma_lien_he] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE]  WITH CHECK ADD  CONSTRAINT [CK_LICH_SU_LIEN_HE_gio_hen] CHECK  (([ket_qua]<>'HEN_DEN' OR [gio_hen_den] IS NOT NULL))
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE] CHECK CONSTRAINT [CK_LICH_SU_LIEN_HE_gio_hen]
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE]  WITH CHECK ADD  CONSTRAINT [CK_LICH_SU_LIEN_HE_nguon_don] CHECK  (([ma_don] IS NOT NULL AND [ma_phuong_an] IS NULL OR [ma_don] IS NULL AND [ma_phuong_an] IS NOT NULL))
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE] CHECK CONSTRAINT [CK_LICH_SU_LIEN_HE_nguon_don]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LUOT_GIU_PHONG](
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
	[luc_ket_thuc] [datetime2](0) NULL,
	[ly_do_ket_thuc] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[luc_het_han]  AS (dateadd(minute,(30),[luc_giu])) PERSISTED,
	[gia_goi_da_bao] [decimal](19, 0) NULL,
	[hinh_thuc_tinh_gia]  AS (CONVERT([varchar](12),case when [ma_goi] IS NULL then 'THEO_DEM' else 'THEO_GOI' end)),
	[tong_gia_da_bao]  AS (CONVERT([decimal](19,0),case when [ma_goi] IS NULL then datediff(day,[ngay_den_giu],[ngay_di_giu])*[don_gia_dem_da_bao] else [gia_goi_da_bao] end)) PERSISTED,
 CONSTRAINT [PK_LUOT_GIU_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_giu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_LUOT_GIU_PHONG_don_giu] ON [dbo].[LUOT_GIU_PHONG]
(
	[ma_don] ASC,
	[ma_giu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_LUOT_GIU_PHONG_don_xac_nhan] ON [dbo].[LUOT_GIU_PHONG]
(
	[ma_don] ASC
)
WHERE ([ly_do_ket_thuc]='XAC_NHAN_DAT')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_LUOT_GIU_PHONG_bao_gia] CHECK  (([ma_goi] IS NULL AND [don_gia_dem_da_bao] IS NOT NULL AND [don_gia_dem_da_bao]>=(0) AND [gia_goi_da_bao] IS NULL OR [ma_goi] IS NOT NULL AND [don_gia_dem_da_bao] IS NULL AND [gia_goi_da_bao] IS NOT NULL AND [gia_goi_da_bao]>=(0)))
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [CK_LUOT_GIU_PHONG_bao_gia]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_LUOT_GIU_PHONG_ket_thuc] CHECK  (([luc_ket_thuc] IS NULL AND [ly_do_ket_thuc] IS NULL OR [luc_ket_thuc] IS NOT NULL AND [ly_do_ket_thuc] IS NOT NULL AND ([ly_do_ket_thuc]='HET_HAN_GIU' AND [luc_ket_thuc]=[luc_het_han] OR [ly_do_ket_thuc]<>'HET_HAN_GIU' AND [luc_ket_thuc]>=[luc_giu] AND [luc_ket_thuc]<[luc_het_han])))
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [CK_LUOT_GIU_PHONG_ket_thuc]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_LUOT_GIU_PHONG_khach_dong_y] CHECK  (([luc_khach_dong_y] IS NULL OR [luc_khach_dong_y]>=[luc_giu] AND [luc_khach_dong_y]<[luc_het_han] AND ([luc_ket_thuc] IS NULL OR [luc_khach_dong_y]<=[luc_ket_thuc])))
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [CK_LUOT_GIU_PHONG_khach_dong_y]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_LUOT_GIU_PHONG_ky_o] CHECK  (([ngay_den_giu]<[ngay_di_giu]))
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [CK_LUOT_GIU_PHONG_ky_o]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_LUOT_GIU_PHONG_tien_coc] CHECK  (([muc_coc_da_bao]>=(0) AND [muc_coc_da_bao]<=[tong_gia_da_bao]))
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [CK_LUOT_GIU_PHONG_tien_coc]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_LUOT_GIU_PHONG_xac_nhan_dat] CHECK  (([ly_do_ket_thuc] IS NULL OR [ly_do_ket_thuc]<>'XAC_NHAN_DAT' OR [luc_khach_dong_y] IS NOT NULL))
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [CK_LUOT_GIU_PHONG_xac_nhan_dat]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LUOT_LUU_TRU](
	[ma_luot] [int] IDENTITY(1,1) NOT NULL,
	[ma_khach] [int] NOT NULL,
 CONSTRAINT [PK_LUOT_LUU_TRU] PRIMARY KEY CLUSTERED 
(
	[ma_luot] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[NHAN_VIEN](
	[ma_nhan_vien] [int] IDENTITY(1,1) NOT NULL,
	[ho_ten] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[sql_login] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_NHAN_VIEN] PRIMARY KEY CLUSTERED 
(
	[ma_nhan_vien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
SET ANSI_PADDING ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_NHAN_VIEN_sql_login] ON [dbo].[NHAN_VIEN]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[NHAN_VIEN]  WITH CHECK ADD  CONSTRAINT [CK_NHAN_VIEN_trang_thai] CHECK  (([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG'))
GO
ALTER TABLE [dbo].[NHAN_VIEN] CHECK CONSTRAINT [CK_NHAN_VIEN_trang_thai]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[NHAT_KY_KIEM_TOAN](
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
 CONSTRAINT [PK_NHAT_KY_KIEM_TOAN] PRIMARY KEY CLUSTERED 
(
	[ma_nhat_ky] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[NHAT_KY_KIEM_TOAN]  WITH CHECK ADD  CONSTRAINT [CK_NHAT_KY_KIEM_TOAN_nguoi_thuc_hien] CHECK  (([ma_nhan_vien] IS NULL OR [ma_khach] IS NULL))
GO
ALTER TABLE [dbo].[NHAT_KY_KIEM_TOAN] CHECK CONSTRAINT [CK_NHAT_KY_KIEM_TOAN_nguoi_thuc_hien]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PHAN_BO_THU](
	[ma_khoan_thu] [int] NOT NULL,
	[ma_hoa_don_tong] [int] NOT NULL,
	[ma_hoa_don_phong] [int] NOT NULL,
	[so_tien_phan_bo] [decimal](19, 0) NOT NULL,
 CONSTRAINT [PK_PHAN_BO_THU] PRIMARY KEY CLUSTERED 
(
	[ma_khoan_thu] ASC,
	[ma_hoa_don_tong] ASC,
	[ma_hoa_don_phong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[PHAN_BO_THU]  WITH CHECK ADD  CONSTRAINT [CK_PHAN_BO_THU_so_tien] CHECK  (([so_tien_phan_bo]>(0)))
GO
ALTER TABLE [dbo].[PHAN_BO_THU] CHECK CONSTRAINT [CK_PHAN_BO_THU_so_tien]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PHAN_CONG_VAI_TRO](
	[ma_phan_cong] [int] IDENTITY(1,1) NOT NULL,
	[ma_nhan_vien] [int] NOT NULL,
	[ma_vai_tro] [int] NOT NULL,
	[ma_bo_phan] [int] NULL,
	[tu_luc] [datetime2](0) NOT NULL,
	[den_luc] [datetime2](0) NULL,
	[ma_nv_phan_cong] [int] NULL,
 CONSTRAINT [PK_PHAN_CONG_VAI_TRO] PRIMARY KEY CLUSTERED 
(
	[ma_phan_cong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO]  WITH CHECK ADD  CONSTRAINT [CK_PHAN_CONG_VAI_TRO_hieu_luc] CHECK  (([den_luc] IS NULL OR [den_luc]>[tu_luc]))
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO] CHECK CONSTRAINT [CK_PHAN_CONG_VAI_TRO_hieu_luc]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PHAN_HOI](
	[ma_phan_hoi] [int] IDENTITY(1,1) NOT NULL,
	[ma_luot] [int] NULL,
	[ma_don] [int] NULL,
	[noi_dung] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[luc_gui] [datetime2](0) NOT NULL,
	[trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_nv_xu_ly] [int] NULL,
	[luc_tiep_nhan] [datetime2](0) NULL,
	[ket_qua_xu_ly] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[luc_ket_thuc] [datetime2](0) NULL,
	[ma_su_co] [int] NULL,
 CONSTRAINT [PK_PHAN_HOI] PRIMARY KEY CLUSTERED 
(
	[ma_phan_hoi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[PHAN_HOI] ADD  CONSTRAINT [DF_PHAN_HOI_trang_thai]  DEFAULT ('MOI_GUI') FOR [trang_thai]
GO
ALTER TABLE [dbo].[PHAN_HOI]  WITH CHECK ADD  CONSTRAINT [CK_PHAN_HOI_noi_dung] CHECK  ((len([noi_dung])>(0)))
GO
ALTER TABLE [dbo].[PHAN_HOI] CHECK CONSTRAINT [CK_PHAN_HOI_noi_dung]
GO
ALTER TABLE [dbo].[PHAN_HOI]  WITH CHECK ADD  CONSTRAINT [CK_PHAN_HOI_pham_vi] CHECK  (([ma_luot] IS NOT NULL AND [ma_don] IS NULL OR [ma_luot] IS NULL AND [ma_don] IS NOT NULL))
GO
ALTER TABLE [dbo].[PHAN_HOI] CHECK CONSTRAINT [CK_PHAN_HOI_pham_vi]
GO
ALTER TABLE [dbo].[PHAN_HOI]  WITH CHECK ADD  CONSTRAINT [CK_PHAN_HOI_trang_thai_xu_ly] CHECK  (([trang_thai]='MOI_GUI' AND [ma_nv_xu_ly] IS NULL AND [luc_tiep_nhan] IS NULL AND [ket_qua_xu_ly] IS NULL AND [luc_ket_thuc] IS NULL OR ([trang_thai]='DA_XU_LY' OR [trang_thai]='DANG_XU_LY') AND [ma_nv_xu_ly] IS NOT NULL AND [luc_tiep_nhan] IS NOT NULL AND [luc_tiep_nhan]>=[luc_gui] AND ([trang_thai]='DANG_XU_LY' AND [ket_qua_xu_ly] IS NULL AND [luc_ket_thuc] IS NULL OR [trang_thai]='DA_XU_LY' AND [ket_qua_xu_ly] IS NOT NULL AND len([ket_qua_xu_ly])>(0) AND [luc_ket_thuc] IS NOT NULL AND [luc_ket_thuc]>=[luc_tiep_nhan])))
GO
ALTER TABLE [dbo].[PHAN_HOI] CHECK CONSTRAINT [CK_PHAN_HOI_trang_thai_xu_ly]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PHAT_SINH_CHANG](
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
 CONSTRAINT [PK_PHAT_SINH_CHANG] PRIMARY KEY CLUSTERED 
(
	[ma_phat_sinh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_PHAT_SINH_CHANG_ma_dong_kho] ON [dbo].[PHAT_SINH_CHANG]
(
	[ma_dong_kho] ASC
)
WHERE ([ma_dong_kho] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG]  WITH CHECK ADD  CONSTRAINT [CK_PHAT_SINH_CHANG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia_ap_dung]>=(0)))
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG] CHECK CONSTRAINT [CK_PHAT_SINH_CHANG_gia_va_so_luong]
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG]  WITH CHECK ADD  CONSTRAINT [CK_PHAT_SINH_CHANG_nguon] CHECK  (([ma_dich_vu] IS NOT NULL AND [ma_dong_kho] IS NULL OR [ma_dich_vu] IS NULL AND [ma_dong_kho] IS NOT NULL))
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG] CHECK CONSTRAINT [CK_PHAT_SINH_CHANG_nguon]
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG]  WITH CHECK ADD  CONSTRAINT [CK_PHAT_SINH_CHANG_quyen_loi_goi] CHECK  (([thuoc_goi]=(0) OR [ma_dich_vu] IS NOT NULL AND [tinh_phi]=(0)))
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG] CHECK CONSTRAINT [CK_PHAT_SINH_CHANG_quyen_loi_goi]
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG]  WITH CHECK ADD  CONSTRAINT [CK_PHAT_SINH_CHANG_xac_nhan] CHECK  ((([trang_thai]<>'DA_XAC_NHAN' OR [luc_xac_nhan] IS NOT NULL) AND ([luc_xac_nhan] IS NULL OR [luc_xac_nhan]>=[thoi_diem_su_dung])))
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG] CHECK CONSTRAINT [CK_PHAT_SINH_CHANG_xac_nhan]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PHONG](
	[ma_phong] [int] IDENTITY(1,1) NOT NULL,
	[so_phong] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ma_hang] [int] NOT NULL,
	[trang_thai_kinh_doanh] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_phong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_PHONG_so_phong] UNIQUE NONCLUSTERED 
(
	[so_phong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[PHONG]  WITH CHECK ADD  CONSTRAINT [CK_PHONG_trang_thai_kinh_doanh] CHECK  (([trang_thai_kinh_doanh]='NGUNG_KINH_DOANH' OR [trang_thai_kinh_doanh]='DANG_KINH_DOANH'))
GO
ALTER TABLE [dbo].[PHONG] CHECK CONSTRAINT [CK_PHONG_trang_thai_kinh_doanh]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PHUONG_AN_DOI_PHONG](
	[ma_phuong_an] [int] IDENTITY(1,1) NOT NULL,
	[ma_don] [int] NOT NULL,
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
	[hinh_thuc_tinh_gia]  AS (CONVERT([varchar](12),case when [ma_goi_de_xuat] IS NULL then 'THEO_DEM' else 'THEO_GOI' end)),
	[tong_gia_de_xuat]  AS (CONVERT([decimal](19,0),case when [ma_goi_de_xuat] IS NULL then datediff(day,[tu_ngay_de_xuat],[den_ngay_de_xuat])*[don_gia_dem_de_xuat] else [gia_goi_de_xuat] end)),
	[co_su_co]  AS (CONVERT([bit],case when [ma_su_co] IS NOT NULL then (1) else (0) end)) PERSISTED,
 CONSTRAINT [PK_PHUONG_AN_DOI_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_phuong_an] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
SET ARITHABORT ON
SET CONCAT_NULL_YIELDS_NULL ON
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
SET ANSI_PADDING ON
SET ANSI_WARNINGS ON
SET NUMERIC_ROUNDABORT OFF
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_PHUONG_AN_DOI_PHONG_dinh_danh_co_su_co] ON [dbo].[PHUONG_AN_DOI_PHONG]
(
	[ma_phuong_an] ASC,
	[co_su_co] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_PHUONG_AN_DOI_PHONG_don_phuong_an] ON [dbo].[PHUONG_AN_DOI_PHONG]
(
	[ma_don] ASC,
	[ma_phuong_an] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_ap_dung] CHECK  (([ket_qua_ap_dung] IS NULL AND [luc_xu_ly] IS NULL AND [ma_nv_xu_ly] IS NULL AND [ly_do_khong_ap_dung] IS NULL OR [ket_qua_ap_dung] IS NOT NULL AND [luc_xu_ly] IS NOT NULL AND [ma_nv_xu_ly] IS NOT NULL AND [luc_xu_ly]>=[luc_de_xuat] AND ([luc_phan_hoi] IS NULL OR [luc_xu_ly]>=[luc_phan_hoi]) AND ([ket_qua_ap_dung]='DA_AP_DUNG' AND [ket_qua_phan_hoi] IS NOT NULL AND [ket_qua_phan_hoi]='DONG_Y' AND [ly_do_khong_ap_dung] IS NULL OR [ket_qua_ap_dung]='KHONG_AP_DUNG' AND [ly_do_khong_ap_dung] IS NOT NULL)))
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_ap_dung]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_bao_gia] CHECK  (([ma_goi_de_xuat] IS NULL AND [don_gia_dem_de_xuat] IS NOT NULL AND [don_gia_dem_de_xuat]>=(0) AND [gia_goi_de_xuat] IS NULL OR [ma_goi_de_xuat] IS NOT NULL AND [don_gia_dem_de_xuat] IS NULL AND [gia_goi_de_xuat] IS NOT NULL AND [gia_goi_de_xuat]>=(0)))
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_bao_gia]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_ky_o] CHECK  (([tu_ngay_de_xuat]<[den_ngay_de_xuat]))
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_ky_o]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_phan_hoi] CHECK  (([ket_qua_phan_hoi] IS NULL AND [luc_phan_hoi] IS NULL OR [ket_qua_phan_hoi] IS NOT NULL AND ([ket_qua_phan_hoi]='TU_CHOI' OR [ket_qua_phan_hoi]='DONG_Y') AND [luc_phan_hoi] IS NOT NULL AND [luc_phan_hoi]>=[luc_de_xuat]))
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_phan_hoi]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SU_CO_PHONG](
	[ma_su_co] [int] IDENTITY(1,1) NOT NULL,
	[ma_phong] [int] NOT NULL,
	[ma_nv_ghi_nhan] [int] NOT NULL,
	[thoi_diem_ghi_nhan] [datetime2](0) NOT NULL,
	[mo_ta] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_SU_CO_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_su_co] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[VAI_TRO](
	[ma_vai_tro] [int] IDENTITY(1,1) NOT NULL,
	[ten_vai_tro] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
 CONSTRAINT [PK_VAI_TRO] PRIMARY KEY CLUSTERED 
(
	[ma_vai_tro] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[VAN_HANH_PHONG](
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
	[loai_phieu]  AS (CONVERT([varchar](12),case when [ma_chang] IS NOT NULL then 'BAN_GIAO' when [ma_phieu_ban_giao] IS NOT NULL then 'DON' else 'BT' end)),
	[loai_ban_giao]  AS (CONVERT([varchar](16),case when [ma_chang] IS NOT NULL then case when [ma_phong_dich] IS NOT NULL then 'CHUYEN_PHONG' else 'TRA_PHONG' end  end)),
 CONSTRAINT [PK_VAN_HANH_PHONG] PRIMARY KEY CLUSTERED 
(
	[ma_phieu_vh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_chang_lan_ban_giao] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_chang] ASC,
	[lan_ban_giao] ASC
)
WHERE ([ma_chang] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_phieu_don] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_phieu_ban_giao] ASC
)
WHERE ([ma_phieu_ban_giao] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_ban_giao] CHECK  (([ma_chang] IS NOT NULL AND [lan_ban_giao] IS NOT NULL AND [lan_ban_giao]>(0) AND [luc_ban_giao] IS NOT NULL AND ([ma_phong_dich] IS NOT NULL AND ([ma_phong] IS NULL OR [ma_phong_dich]<>[ma_phong]) AND [ma_chang_dich] IS NOT NULL AND [ngay_doi_lich] IS NOT NULL OR [ma_phong_dich] IS NULL AND [ma_chang_dich] IS NULL AND [ngay_doi_lich] IS NULL) OR [ma_chang] IS NULL AND [ma_chang_dich] IS NULL AND [ma_phong_dich] IS NULL AND [lan_ban_giao] IS NULL AND [luc_ban_giao] IS NULL AND [ngay_doi_lich] IS NULL))
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_ban_giao]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_bao_tri] CHECK  (([ma_chang] IS NULL AND [ma_phieu_ban_giao] IS NULL AND [tu_ngay] IS NOT NULL AND [den_ngay] IS NOT NULL AND [tu_ngay]<[den_ngay] AND [ghi_chu] IS NOT NULL AND len([ghi_chu])>(0) AND [loai_chan] IS NOT NULL AND [trang_thai] IS NOT NULL AND ([loai_chan]='THONG_THUONG' OR [loai_chan]='KHAN_CAP' AND [ma_su_co] IS NOT NULL) AND ([trang_thai]='CHAN_LICH' AND [luc_hoan_tat] IS NULL OR ([trang_thai]='DA_HUY' OR [trang_thai]='DA_KET_THUC') AND [luc_hoan_tat] IS NOT NULL) OR ([ma_chang] IS NOT NULL OR [ma_phieu_ban_giao] IS NOT NULL) AND [tu_ngay] IS NULL AND [den_ngay] IS NULL AND [loai_chan] IS NULL))
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_bao_tri]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_don] CHECK  (([ma_phieu_ban_giao] IS NOT NULL AND [ma_phieu_ban_giao]<>[ma_phieu_vh] AND [ma_phong] IS NULL AND [ma_su_co] IS NULL AND [trang_thai] IS NOT NULL AND ([trang_thai]='DA_DON' AND [luc_hoan_tat] IS NOT NULL OR ([trang_thai]='DANG_DON' OR [trang_thai]='CHO_DON') AND [luc_hoan_tat] IS NULL) OR [ma_phieu_ban_giao] IS NULL AND [ma_nv_phu_trach] IS NULL))
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_don]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_VAN_HANH_PHONG_hoan_tat] CHECK  (([ma_nv_hoan_tat] IS NULL AND [luc_hoan_tat] IS NULL OR [ma_nv_hoan_tat] IS NOT NULL AND [luc_hoan_tat] IS NOT NULL AND [luc_hoan_tat]>=[luc_lap]))
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [CK_VAN_HANH_PHONG_hoan_tat]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_VAN_HANH_PHONG_loai] CHECK  (([ma_chang] IS NULL OR [ma_phieu_ban_giao] IS NULL))
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [CK_VAN_HANH_PHONG_loai]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_VAN_HANH_PHONG_nguon_phong] CHECK  (([ma_phieu_ban_giao] IS NOT NULL AND [ma_phong] IS NULL AND [ma_su_co] IS NULL OR [ma_phieu_ban_giao] IS NULL AND ([ma_phong] IS NOT NULL AND [ma_su_co] IS NULL OR [ma_phong] IS NULL AND [ma_su_co] IS NOT NULL)))
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [CK_VAN_HANH_PHONG_nguon_phong]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [CK_VAN_HANH_PHONG_trang_thai_ban_giao] CHECK  (([ma_chang] IS NULL OR [trang_thai] IS NULL AND [luc_hoan_tat] IS NULL))
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [CK_VAN_HANH_PHONG_trang_thai_ban_giao]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[VAT_TU](
	[ma_vat_tu] [int] IDENTITY(1,1) NOT NULL,
	[ten_vat_tu] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[don_vi_tinh] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[co_tinh_phi] [bit] NOT NULL,
	[gia_ban_hien_hanh] [decimal](19, 0) NULL,
	[so_luong_ton] [decimal](12, 3) NOT NULL,
	[trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_VAT_TU] PRIMARY KEY CLUSTERED 
(
	[ma_vat_tu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[VAT_TU] ADD  CONSTRAINT [DF_VAT_TU_so_luong_ton]  DEFAULT ((0)) FOR [so_luong_ton]
GO
ALTER TABLE [dbo].[VAT_TU]  WITH CHECK ADD  CONSTRAINT [CK_VAT_TU_gia] CHECK  (([gia_ban_hien_hanh] IS NULL OR [gia_ban_hien_hanh]>=(0)))
GO
ALTER TABLE [dbo].[VAT_TU] CHECK CONSTRAINT [CK_VAT_TU_gia]
GO
ALTER TABLE [dbo].[VAT_TU]  WITH CHECK ADD  CONSTRAINT [CK_VAT_TU_gia_khi_tinh_phi] CHECK  (([co_tinh_phi]=(0) OR [gia_ban_hien_hanh] IS NOT NULL))
GO
ALTER TABLE [dbo].[VAT_TU] CHECK CONSTRAINT [CK_VAT_TU_gia_khi_tinh_phi]
GO
ALTER TABLE [dbo].[VAT_TU]  WITH CHECK ADD  CONSTRAINT [CK_VAT_TU_so_luong_ton] CHECK  (([so_luong_ton]>=(0)))
GO
ALTER TABLE [dbo].[VAT_TU] CHECK CONSTRAINT [CK_VAT_TU_so_luong_ton]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[XAC_NHAN_DON](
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
 CONSTRAINT [PK_XAC_NHAN_DON] PRIMARY KEY CLUSTERED 
(
	[ma_xac_nhan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_XAC_NHAN_DON_don_lan] UNIQUE NONCLUSTERED 
(
	[ma_don] ASC,
	[lan_xac_nhan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_giu] ON [dbo].[XAC_NHAN_DON]
(
	[ma_giu] ASC
)
WHERE ([ma_giu] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_phuong_an] ON [dbo].[XAC_NHAN_DON]
(
	[ma_phuong_an] ASC
)
WHERE ([ma_phuong_an] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [CK_XAC_NHAN_DON_don_gia_dem] CHECK  (([don_gia_dem_chot] IS NULL OR [don_gia_dem_chot]>=(0)))
GO
ALTER TABLE [dbo].[XAC_NHAN_DON] CHECK CONSTRAINT [CK_XAC_NHAN_DON_don_gia_dem]
GO
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [CK_XAC_NHAN_DON_nguon] CHECK  (([lan_xac_nhan]=(1) AND [ma_giu] IS NOT NULL AND [ma_phuong_an] IS NULL OR [lan_xac_nhan]>(1) AND [ma_giu] IS NULL AND [ma_phuong_an] IS NOT NULL))
GO
ALTER TABLE [dbo].[XAC_NHAN_DON] CHECK CONSTRAINT [CK_XAC_NHAN_DON_nguon]
GO
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [CK_XAC_NHAN_DON_tien_coc] CHECK  (([muc_coc_chot]>=(0) AND [muc_coc_chot]<=[tong_gia_chot]))
GO
ALTER TABLE [dbo].[XAC_NHAN_DON] CHECK CONSTRAINT [CK_XAC_NHAN_DON_tien_coc]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[XU_LY_COC](
	[ma_xu_ly_coc] [int] IDENTITY(1,1) NOT NULL,
	[ma_coc] [int] NOT NULL,
	[ma_giao_dich_xu_ly] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[loai_xu_ly] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[so_tien] [decimal](19, 0) NOT NULL,
	[ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[luc_xu_ly] [datetime2](0) NOT NULL,
	[ma_nv_xu_ly] [int] NOT NULL,
	[ma_xac_nhan] [int] NULL,
	[ma_hoa_don_tong] [int] NULL,
	[ma_hoa_don_phong] [int] NULL,
 CONSTRAINT [PK_XU_LY_COC] PRIMARY KEY CLUSTERED 
(
	[ma_xu_ly_coc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF),
 CONSTRAINT [UQ_XU_LY_COC_giao_dich] UNIQUE NONCLUSTERED 
(
	[ma_giao_dich_xu_ly] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[XU_LY_COC]  WITH CHECK ADD  CONSTRAINT [CK_XU_LY_COC_giao_dich] CHECK  ((len([ma_giao_dich_xu_ly])>(0)))
GO
ALTER TABLE [dbo].[XU_LY_COC] CHECK CONSTRAINT [CK_XU_LY_COC_giao_dich]
GO
ALTER TABLE [dbo].[XU_LY_COC]  WITH CHECK ADD  CONSTRAINT [CK_XU_LY_COC_hoa_don] CHECK  (([loai_xu_ly]='CAN_TRU' AND [ma_hoa_don_tong] IS NOT NULL AND [ma_hoa_don_phong] IS NOT NULL OR ([loai_xu_ly]='GIU_LAI' OR [loai_xu_ly]='HOAN') AND [ma_hoa_don_tong] IS NULL AND [ma_hoa_don_phong] IS NULL))
GO
ALTER TABLE [dbo].[XU_LY_COC] CHECK CONSTRAINT [CK_XU_LY_COC_hoa_don]
GO
ALTER TABLE [dbo].[XU_LY_COC]  WITH CHECK ADD  CONSTRAINT [CK_XU_LY_COC_ly_do] CHECK  ((len([ly_do])>(0)))
GO
ALTER TABLE [dbo].[XU_LY_COC] CHECK CONSTRAINT [CK_XU_LY_COC_ly_do]
GO
ALTER TABLE [dbo].[XU_LY_COC]  WITH CHECK ADD  CONSTRAINT [CK_XU_LY_COC_so_tien] CHECK  (([so_tien]>(0)))
GO
ALTER TABLE [dbo].[XU_LY_COC] CHECK CONSTRAINT [CK_XU_LY_COC_so_tien]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[XU_LY_SU_CO](
	[ma_xu_ly_su_co] [int] IDENTITY(1,1) NOT NULL,
	[ma_su_co] [int] NULL,
	[ma_phuong_an] [int] NULL,
	[ma_nv_quyet_dinh] [int] NOT NULL,
	[luc_quyet_dinh] [datetime2](0) NOT NULL,
	[noi_dung_xu_ly] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[yeu_cau_phuong_an_co_su_co]  AS (CONVERT([bit],(1))) PERSISTED,
 CONSTRAINT [PK_XU_LY_SU_CO] PRIMARY KEY CLUSTERED 
(
	[ma_xu_ly_su_co] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
ALTER TABLE [dbo].[XU_LY_SU_CO]  WITH CHECK ADD  CONSTRAINT [CK_XU_LY_SU_CO_nguon_su_co] CHECK  (([ma_su_co] IS NOT NULL AND [ma_phuong_an] IS NULL OR [ma_su_co] IS NULL AND [ma_phuong_an] IS NOT NULL))
GO
ALTER TABLE [dbo].[XU_LY_SU_CO] CHECK CONSTRAINT [CK_XU_LY_SU_CO_nguon_su_co]
GO
ALTER TABLE [dbo].[XU_LY_SU_CO]  WITH CHECK ADD  CONSTRAINT [CK_XU_LY_SU_CO_noi_dung] CHECK  ((len([noi_dung_xu_ly])>(0)))
GO
ALTER TABLE [dbo].[XU_LY_SU_CO] CHECK CONSTRAINT [CK_XU_LY_SU_CO_noi_dung]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[YEU_CAU_THAY_DOI](
	[ma_yeu_cau_doi] [int] IDENTITY(1,1) NOT NULL,
	[ma_don] [int] NOT NULL,
	[loai_yeu_cau] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[mo_ta_nhu_cau] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[trang_thai_yc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[thoi_diem_tao] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_YEU_CAU_THAY_DOI] PRIMARY KEY CLUSTERED 
(
	[ma_yeu_cau_doi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
)
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_YEU_CAU_THAY_DOI_don_yeu_cau] ON [dbo].[YEU_CAU_THAY_DOI]
(
	[ma_don] ASC,
	[ma_yeu_cau_doi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF)
GO
ALTER TABLE [dbo].[YEU_CAU_THAY_DOI] ADD  CONSTRAINT [DF_YEU_CAU_THAY_DOI_trang_thai]  DEFAULT ('CHO_XU_LY') FOR [trang_thai_yc]
GO
ALTER TABLE [dbo].[YEU_CAU_THAY_DOI]  WITH CHECK ADD  CONSTRAINT [CK_YEU_CAU_THAY_DOI_loai] CHECK  (([loai_yeu_cau]='DOI_NHIEU_THONG_TIN' OR [loai_yeu_cau]='DOI_PHONG' OR [loai_yeu_cau]='DOI_HANG' OR [loai_yeu_cau]='DOI_NGAY'))
GO
ALTER TABLE [dbo].[YEU_CAU_THAY_DOI] CHECK CONSTRAINT [CK_YEU_CAU_THAY_DOI_loai]
GO
ALTER TABLE [dbo].[YEU_CAU_THAY_DOI]  WITH CHECK ADD  CONSTRAINT [CK_YEU_CAU_THAY_DOI_trang_thai] CHECK  (([trang_thai_yc]='DA_HUY' OR [trang_thai_yc]='TU_CHOI' OR [trang_thai_yc]='DA_HOAN_TAT' OR [trang_thai_yc]='DA_CO_PHUONG_AN' OR [trang_thai_yc]='CHO_XU_LY'))
GO
ALTER TABLE [dbo].[YEU_CAU_THAY_DOI] CHECK CONSTRAINT [CK_YEU_CAU_THAY_DOI_trang_thai]
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_BANG_GIA_PHONG_HANG] FOREIGN KEY([ma_hang])
REFERENCES [dbo].[HANG_PHONG] ([ma_hang])
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG] CHECK CONSTRAINT [FK_BANG_GIA_PHONG_HANG]
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_BANG_GIA_PHONG_NV_CAP_NHAT] FOREIGN KEY([ma_nv_cap_nhat])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[BANG_GIA_PHONG] CHECK CONSTRAINT [FK_BANG_GIA_PHONG_NV_CAP_NHAT]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_BOI_THUONG_SU_CO_DON] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [FK_BOI_THUONG_SU_CO_DON]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_BOI_THUONG_SU_CO_NV_DUYET] FOREIGN KEY([ma_nv_duyet])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [FK_BOI_THUONG_SU_CO_NV_DUYET]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_BOI_THUONG_SU_CO_PHAN_HOI] FOREIGN KEY([ma_phan_hoi])
REFERENCES [dbo].[PHAN_HOI] ([ma_phan_hoi])
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [FK_BOI_THUONG_SU_CO_PHAN_HOI]
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_BOI_THUONG_SU_CO_XU_LY] FOREIGN KEY([ma_xu_ly_su_co])
REFERENCES [dbo].[XU_LY_SU_CO] ([ma_xu_ly_su_co])
GO
ALTER TABLE [dbo].[BOI_THUONG_SU_CO] CHECK CONSTRAINT [FK_BOI_THUONG_SU_CO_XU_LY]
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [FK_CHANG_LUU_TRU_DON] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU] CHECK CONSTRAINT [FK_CHANG_LUU_TRU_DON]
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [FK_CHANG_LUU_TRU_NV_DONG] FOREIGN KEY([ma_nv_dong])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU] CHECK CONSTRAINT [FK_CHANG_LUU_TRU_NV_DONG]
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [FK_CHANG_LUU_TRU_NV_MO] FOREIGN KEY([ma_nv_mo])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU] CHECK CONSTRAINT [FK_CHANG_LUU_TRU_NV_MO]
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [FK_CHANG_LUU_TRU_PHONG] FOREIGN KEY([ma_phong])
REFERENCES [dbo].[PHONG] ([ma_phong])
GO
ALTER TABLE [dbo].[CHANG_LUU_TRU] CHECK CONSTRAINT [FK_CHANG_LUU_TRU_PHONG]
GO
ALTER TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_CHUNG_TU_KHO_CHUNG_TU] FOREIGN KEY([ma_chung_tu])
REFERENCES [dbo].[CHUNG_TU_KHO] ([ma_chung_tu])
GO
ALTER TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO] CHECK CONSTRAINT [FK_CHI_TIET_CHUNG_TU_KHO_CHUNG_TU]
GO
ALTER TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_CHUNG_TU_KHO_VAT_TU] FOREIGN KEY([ma_vat_tu])
REFERENCES [dbo].[VAT_TU] ([ma_vat_tu])
GO
ALTER TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO] CHECK CONSTRAINT [FK_CHI_TIET_CHUNG_TU_KHO_VAT_TU]
GO
ALTER TABLE [dbo].[CHI_TIET_GOI]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_GOI_DICH_VU] FOREIGN KEY([ma_dich_vu])
REFERENCES [dbo].[DICH_VU] ([ma_dich_vu])
GO
ALTER TABLE [dbo].[CHI_TIET_GOI] CHECK CONSTRAINT [FK_CHI_TIET_GOI_DICH_VU]
GO
ALTER TABLE [dbo].[CHI_TIET_GOI]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_GOI_GOI_LUU_TRU] FOREIGN KEY([ma_goi])
REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi])
GO
ALTER TABLE [dbo].[CHI_TIET_GOI] CHECK CONSTRAINT [FK_CHI_TIET_GOI_GOI_LUU_TRU]
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_HOA_DON] FOREIGN KEY([ma_hoa_don_phong])
REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong])
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG] CHECK CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_HOA_DON]
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH] FOREIGN KEY([ma_phat_sinh])
REFERENCES [dbo].[PHAT_SINH_CHANG] ([ma_phat_sinh])
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG] CHECK CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH]
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI] FOREIGN KEY([ma_xac_nhan_goi])
REFERENCES [dbo].[XAC_NHAN_DON] ([ma_xac_nhan])
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_PHONG] CHECK CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI]
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_TONG]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_HOA_DON_TONG_HOA_DON_PHONG] FOREIGN KEY([ma_hoa_don_phong])
REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong])
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_TONG] CHECK CONSTRAINT [FK_CHI_TIET_HOA_DON_TONG_HOA_DON_PHONG]
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_TONG]  WITH CHECK ADD  CONSTRAINT [FK_CHI_TIET_HOA_DON_TONG_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_tong])
REFERENCES [dbo].[HOA_DON_TONG] ([ma_hoa_don_tong])
GO
ALTER TABLE [dbo].[CHI_TIET_HOA_DON_TONG] CHECK CONSTRAINT [FK_CHI_TIET_HOA_DON_TONG_HOA_DON_TONG]
GO
ALTER TABLE [dbo].[CHUNG_TU_KHO]  WITH CHECK ADD  CONSTRAINT [FK_CHUNG_TU_KHO_NHAN_VIEN] FOREIGN KEY([ma_nv_lap])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[CHUNG_TU_KHO] CHECK CONSTRAINT [FK_CHUNG_TU_KHO_NHAN_VIEN]
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON]  WITH CHECK ADD  CONSTRAINT [FK_DIEU_CHINH_HOA_DON_BOI_THUONG] FOREIGN KEY([ma_boi_thuong])
REFERENCES [dbo].[BOI_THUONG_SU_CO] ([ma_boi_thuong])
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON] CHECK CONSTRAINT [FK_DIEU_CHINH_HOA_DON_BOI_THUONG]
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON]  WITH CHECK ADD  CONSTRAINT [FK_DIEU_CHINH_HOA_DON_HOA_DON] FOREIGN KEY([ma_hoa_don_phong])
REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong])
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON] CHECK CONSTRAINT [FK_DIEU_CHINH_HOA_DON_HOA_DON]
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON]  WITH CHECK ADD  CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_DUYET] FOREIGN KEY([ma_nv_duyet])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON] CHECK CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_DUYET]
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON]  WITH CHECK ADD  CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN] FOREIGN KEY([ma_nv_ghi_nhan])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[DIEU_CHINH_HOA_DON] CHECK CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_DON_DAT_PHONG_HANG_PHONG] FOREIGN KEY([ma_hang])
REFERENCES [dbo].[HANG_PHONG] ([ma_hang])
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [FK_DON_DAT_PHONG_HANG_PHONG]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_DON_DAT_PHONG_LUOT_LUU_TRU] FOREIGN KEY([ma_luot])
REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot])
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [FK_DON_DAT_PHONG_LUOT_LUU_TRU]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_DON_DAT_PHONG_NHAN_VIEN] FOREIGN KEY([ma_nv_dong])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [FK_DON_DAT_PHONG_NHAN_VIEN]
GO
ALTER TABLE [dbo].[DON_DAT_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_DON_DAT_PHONG_PHONG] FOREIGN KEY([ma_phong_du_kien])
REFERENCES [dbo].[PHONG] ([ma_phong])
GO
ALTER TABLE [dbo].[DON_DAT_PHONG] CHECK CONSTRAINT [FK_DON_DAT_PHONG_PHONG]
GO
ALTER TABLE [dbo].[GOI_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [FK_GOI_LUU_TRU_HANG_PHONG] FOREIGN KEY([ma_hang])
REFERENCES [dbo].[HANG_PHONG] ([ma_hang])
GO
ALTER TABLE [dbo].[GOI_LUU_TRU] CHECK CONSTRAINT [FK_GOI_LUU_TRU_HANG_PHONG]
GO
ALTER TABLE [dbo].[HOA_DON_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_HOA_DON_PHONG_CHANG] FOREIGN KEY([ma_chang])
REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang])
GO
ALTER TABLE [dbo].[HOA_DON_PHONG] CHECK CONSTRAINT [FK_HOA_DON_PHONG_CHANG]
GO
ALTER TABLE [dbo].[HOA_DON_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_HOA_DON_PHONG_NV_CHOT] FOREIGN KEY([ma_nv_chot])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[HOA_DON_PHONG] CHECK CONSTRAINT [FK_HOA_DON_PHONG_NV_CHOT]
GO
ALTER TABLE [dbo].[HOA_DON_TONG]  WITH CHECK ADD  CONSTRAINT [FK_HOA_DON_TONG_LUOT] FOREIGN KEY([ma_luot])
REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot])
GO
ALTER TABLE [dbo].[HOA_DON_TONG] CHECK CONSTRAINT [FK_HOA_DON_TONG_LUOT]
GO
ALTER TABLE [dbo].[HOA_DON_TONG]  WITH CHECK ADD  CONSTRAINT [FK_HOA_DON_TONG_NV_LAP] FOREIGN KEY([ma_nv_lap])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[HOA_DON_TONG] CHECK CONSTRAINT [FK_HOA_DON_TONG_NV_LAP]
GO
ALTER TABLE [dbo].[KHOAN_COC]  WITH CHECK ADD  CONSTRAINT [FK_KHOAN_COC_DON] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[KHOAN_COC] CHECK CONSTRAINT [FK_KHOAN_COC_DON]
GO
ALTER TABLE [dbo].[KHOAN_COC]  WITH CHECK ADD  CONSTRAINT [FK_KHOAN_COC_NV_NHAN] FOREIGN KEY([ma_nv_nhan])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[KHOAN_COC] CHECK CONSTRAINT [FK_KHOAN_COC_NV_NHAN]
GO
ALTER TABLE [dbo].[KHOAN_THU]  WITH CHECK ADD  CONSTRAINT [FK_KHOAN_THU_LUOT] FOREIGN KEY([ma_luot])
REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot])
GO
ALTER TABLE [dbo].[KHOAN_THU] CHECK CONSTRAINT [FK_KHOAN_THU_LUOT]
GO
ALTER TABLE [dbo].[KHOAN_THU]  WITH CHECK ADD  CONSTRAINT [FK_KHOAN_THU_NV_THU] FOREIGN KEY([ma_nv_thu])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[KHOAN_THU] CHECK CONSTRAINT [FK_KHOAN_THU_NV_THU]
GO
ALTER TABLE [dbo].[LICH_NGAY_LE]  WITH CHECK ADD  CONSTRAINT [FK_LICH_NGAY_LE_NV_XAC_NHAN] FOREIGN KEY([ma_nv_xac_nhan])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[LICH_NGAY_LE] CHECK CONSTRAINT [FK_LICH_NGAY_LE_NV_XAC_NHAN]
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE]  WITH CHECK ADD  CONSTRAINT [FK_LICH_SU_LIEN_HE_DON] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE] CHECK CONSTRAINT [FK_LICH_SU_LIEN_HE_DON]
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE]  WITH CHECK ADD  CONSTRAINT [FK_LICH_SU_LIEN_HE_LE_TAN] FOREIGN KEY([ma_le_tan])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE] CHECK CONSTRAINT [FK_LICH_SU_LIEN_HE_LE_TAN]
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE]  WITH CHECK ADD  CONSTRAINT [FK_LICH_SU_LIEN_HE_PHUONG_AN] FOREIGN KEY([ma_phuong_an])
REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_phuong_an])
GO
ALTER TABLE [dbo].[LICH_SU_LIEN_HE] CHECK CONSTRAINT [FK_LICH_SU_LIEN_HE_PHUONG_AN]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_LUOT_GIU_PHONG_DON_DAT_PHONG] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [FK_LUOT_GIU_PHONG_DON_DAT_PHONG]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_LUOT_GIU_PHONG_GOI] FOREIGN KEY([ma_goi])
REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi])
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [FK_LUOT_GIU_PHONG_GOI]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_LUOT_GIU_PHONG_NHAN_VIEN] FOREIGN KEY([ma_le_tan])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [FK_LUOT_GIU_PHONG_NHAN_VIEN]
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_LUOT_GIU_PHONG_PHONG] FOREIGN KEY([ma_phong])
REFERENCES [dbo].[PHONG] ([ma_phong])
GO
ALTER TABLE [dbo].[LUOT_GIU_PHONG] CHECK CONSTRAINT [FK_LUOT_GIU_PHONG_PHONG]
GO
ALTER TABLE [dbo].[LUOT_LUU_TRU]  WITH CHECK ADD  CONSTRAINT [FK_LUOT_LUU_TRU_KHACH_HANG] FOREIGN KEY([ma_khach])
REFERENCES [dbo].[KHACH_HANG] ([ma_khach])
GO
ALTER TABLE [dbo].[LUOT_LUU_TRU] CHECK CONSTRAINT [FK_LUOT_LUU_TRU_KHACH_HANG]
GO
ALTER TABLE [dbo].[NHAT_KY_KIEM_TOAN]  WITH CHECK ADD  CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_KHACH] FOREIGN KEY([ma_khach])
REFERENCES [dbo].[KHACH_HANG] ([ma_khach])
GO
ALTER TABLE [dbo].[NHAT_KY_KIEM_TOAN] CHECK CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_KHACH]
GO
ALTER TABLE [dbo].[NHAT_KY_KIEM_TOAN]  WITH CHECK ADD  CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN] FOREIGN KEY([ma_nhan_vien])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[NHAT_KY_KIEM_TOAN] CHECK CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN]
GO
ALTER TABLE [dbo].[PHAN_BO_THU]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_tong], [ma_hoa_don_phong])
REFERENCES [dbo].[CHI_TIET_HOA_DON_TONG] ([ma_hoa_don_tong], [ma_hoa_don_phong])
GO
ALTER TABLE [dbo].[PHAN_BO_THU] CHECK CONSTRAINT [FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG]
GO
ALTER TABLE [dbo].[PHAN_BO_THU]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_BO_THU_KHOAN_THU] FOREIGN KEY([ma_khoan_thu])
REFERENCES [dbo].[KHOAN_THU] ([ma_khoan_thu])
GO
ALTER TABLE [dbo].[PHAN_BO_THU] CHECK CONSTRAINT [FK_PHAN_BO_THU_KHOAN_THU]
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_CONG_VAI_TRO_BO_PHAN] FOREIGN KEY([ma_bo_phan])
REFERENCES [dbo].[BO_PHAN] ([ma_bo_phan])
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO] CHECK CONSTRAINT [FK_PHAN_CONG_VAI_TRO_BO_PHAN]
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_CONG_VAI_TRO_NHAN_VIEN] FOREIGN KEY([ma_nhan_vien])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO] CHECK CONSTRAINT [FK_PHAN_CONG_VAI_TRO_NHAN_VIEN]
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_CONG_VAI_TRO_NV_PHAN_CONG] FOREIGN KEY([ma_nv_phan_cong])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO] CHECK CONSTRAINT [FK_PHAN_CONG_VAI_TRO_NV_PHAN_CONG]
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_CONG_VAI_TRO_VAI_TRO] FOREIGN KEY([ma_vai_tro])
REFERENCES [dbo].[VAI_TRO] ([ma_vai_tro])
GO
ALTER TABLE [dbo].[PHAN_CONG_VAI_TRO] CHECK CONSTRAINT [FK_PHAN_CONG_VAI_TRO_VAI_TRO]
GO
ALTER TABLE [dbo].[PHAN_HOI]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_HOI_DON] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[PHAN_HOI] CHECK CONSTRAINT [FK_PHAN_HOI_DON]
GO
ALTER TABLE [dbo].[PHAN_HOI]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_HOI_LUOT] FOREIGN KEY([ma_luot])
REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot])
GO
ALTER TABLE [dbo].[PHAN_HOI] CHECK CONSTRAINT [FK_PHAN_HOI_LUOT]
GO
ALTER TABLE [dbo].[PHAN_HOI]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_HOI_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[PHAN_HOI] CHECK CONSTRAINT [FK_PHAN_HOI_NV_XU_LY]
GO
ALTER TABLE [dbo].[PHAN_HOI]  WITH CHECK ADD  CONSTRAINT [FK_PHAN_HOI_SU_CO] FOREIGN KEY([ma_su_co])
REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
GO
ALTER TABLE [dbo].[PHAN_HOI] CHECK CONSTRAINT [FK_PHAN_HOI_SU_CO]
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG]  WITH CHECK ADD  CONSTRAINT [FK_PHAT_SINH_CHANG_CHANG] FOREIGN KEY([ma_chang])
REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang])
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG] CHECK CONSTRAINT [FK_PHAT_SINH_CHANG_CHANG]
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG]  WITH CHECK ADD  CONSTRAINT [FK_PHAT_SINH_CHANG_DICH_VU] FOREIGN KEY([ma_dich_vu])
REFERENCES [dbo].[DICH_VU] ([ma_dich_vu])
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG] CHECK CONSTRAINT [FK_PHAT_SINH_CHANG_DICH_VU]
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG]  WITH CHECK ADD  CONSTRAINT [FK_PHAT_SINH_CHANG_DONG_KHO] FOREIGN KEY([ma_dong_kho])
REFERENCES [dbo].[CHI_TIET_CHUNG_TU_KHO] ([ma_dong_kho])
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG] CHECK CONSTRAINT [FK_PHAT_SINH_CHANG_DONG_KHO]
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG]  WITH CHECK ADD  CONSTRAINT [FK_PHAT_SINH_CHANG_NHAN_VIEN] FOREIGN KEY([ma_nv_ghi_nhan])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[PHAT_SINH_CHANG] CHECK CONSTRAINT [FK_PHAT_SINH_CHANG_NHAN_VIEN]
GO
ALTER TABLE [dbo].[PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHONG_HANG_PHONG] FOREIGN KEY([ma_hang])
REFERENCES [dbo].[HANG_PHONG] ([ma_hang])
GO
ALTER TABLE [dbo].[PHONG] CHECK CONSTRAINT [FK_PHONG_HANG_PHONG]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_DON] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_DON]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_GOI] FOREIGN KEY([ma_goi_de_xuat])
REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi])
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_GOI]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_NV_DE_XUAT] FOREIGN KEY([ma_nv_de_xuat])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_NV_DE_XUAT]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_NV_XU_LY]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_PHONG] FOREIGN KEY([ma_phong_de_xuat])
REFERENCES [dbo].[PHONG] ([ma_phong])
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_PHONG]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_SU_CO] FOREIGN KEY([ma_su_co])
REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_SU_CO]
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_YEU_CAU] FOREIGN KEY([ma_don], [ma_yeu_cau_doi])
REFERENCES [dbo].[YEU_CAU_THAY_DOI] ([ma_don], [ma_yeu_cau_doi])
GO
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG] CHECK CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_YEU_CAU]
GO
ALTER TABLE [dbo].[SU_CO_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_SU_CO_PHONG_NHAN_VIEN] FOREIGN KEY([ma_nv_ghi_nhan])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[SU_CO_PHONG] CHECK CONSTRAINT [FK_SU_CO_PHONG_NHAN_VIEN]
GO
ALTER TABLE [dbo].[SU_CO_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_SU_CO_PHONG_PHONG] FOREIGN KEY([ma_phong])
REFERENCES [dbo].[PHONG] ([ma_phong])
GO
ALTER TABLE [dbo].[SU_CO_PHONG] CHECK CONSTRAINT [FK_SU_CO_PHONG_PHONG]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_BAN_GIAO] FOREIGN KEY([ma_phieu_ban_giao])
REFERENCES [dbo].[VAN_HANH_PHONG] ([ma_phieu_vh])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_BAN_GIAO]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_CHANG] FOREIGN KEY([ma_chang])
REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_CHANG]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_CHANG_DICH] FOREIGN KEY([ma_chang_dich])
REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_CHANG_DICH]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_NV_HOAN_TAT] FOREIGN KEY([ma_nv_hoan_tat])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_NV_HOAN_TAT]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_NV_LAP] FOREIGN KEY([ma_nv_lap])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_NV_LAP]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_NV_PHU_TRACH] FOREIGN KEY([ma_nv_phu_trach])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_NV_PHU_TRACH]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_PHONG] FOREIGN KEY([ma_phong])
REFERENCES [dbo].[PHONG] ([ma_phong])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_PHONG]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_PHONG_DICH] FOREIGN KEY([ma_phong_dich])
REFERENCES [dbo].[PHONG] ([ma_phong])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_PHONG_DICH]
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_VAN_HANH_PHONG_SU_CO] FOREIGN KEY([ma_su_co])
REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
GO
ALTER TABLE [dbo].[VAN_HANH_PHONG] CHECK CONSTRAINT [FK_VAN_HANH_PHONG_SU_CO]
GO
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_DON] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[XAC_NHAN_DON] CHECK CONSTRAINT [FK_XAC_NHAN_DON_DON]
GO
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_GIU] FOREIGN KEY([ma_don], [ma_giu])
REFERENCES [dbo].[LUOT_GIU_PHONG] ([ma_don], [ma_giu])
GO
ALTER TABLE [dbo].[XAC_NHAN_DON] CHECK CONSTRAINT [FK_XAC_NHAN_DON_GIU]
GO
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_GOI] FOREIGN KEY([ma_goi])
REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi])
GO
ALTER TABLE [dbo].[XAC_NHAN_DON] CHECK CONSTRAINT [FK_XAC_NHAN_DON_GOI]
GO
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_NHAN_VIEN] FOREIGN KEY([ma_nv_xac_nhan])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[XAC_NHAN_DON] CHECK CONSTRAINT [FK_XAC_NHAN_DON_NHAN_VIEN]
GO
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_PHUONG_AN] FOREIGN KEY([ma_don], [ma_phuong_an])
REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_don], [ma_phuong_an])
GO
ALTER TABLE [dbo].[XAC_NHAN_DON] CHECK CONSTRAINT [FK_XAC_NHAN_DON_PHUONG_AN]
GO
ALTER TABLE [dbo].[XU_LY_COC]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_tong], [ma_hoa_don_phong])
REFERENCES [dbo].[CHI_TIET_HOA_DON_TONG] ([ma_hoa_don_tong], [ma_hoa_don_phong])
GO
ALTER TABLE [dbo].[XU_LY_COC] CHECK CONSTRAINT [FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG]
GO
ALTER TABLE [dbo].[XU_LY_COC]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_COC_KHOAN_COC] FOREIGN KEY([ma_coc])
REFERENCES [dbo].[KHOAN_COC] ([ma_coc])
GO
ALTER TABLE [dbo].[XU_LY_COC] CHECK CONSTRAINT [FK_XU_LY_COC_KHOAN_COC]
GO
ALTER TABLE [dbo].[XU_LY_COC]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_COC_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[XU_LY_COC] CHECK CONSTRAINT [FK_XU_LY_COC_NV_XU_LY]
GO
ALTER TABLE [dbo].[XU_LY_COC]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_COC_XAC_NHAN] FOREIGN KEY([ma_xac_nhan])
REFERENCES [dbo].[XAC_NHAN_DON] ([ma_xac_nhan])
GO
ALTER TABLE [dbo].[XU_LY_COC] CHECK CONSTRAINT [FK_XU_LY_COC_XAC_NHAN]
GO
ALTER TABLE [dbo].[XU_LY_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_SU_CO_NV_QUYET_DINH] FOREIGN KEY([ma_nv_quyet_dinh])
REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
GO
ALTER TABLE [dbo].[XU_LY_SU_CO] CHECK CONSTRAINT [FK_XU_LY_SU_CO_NV_QUYET_DINH]
GO
ALTER TABLE [dbo].[XU_LY_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_SU_CO_PHUONG_AN] FOREIGN KEY([ma_phuong_an], [yeu_cau_phuong_an_co_su_co])
REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_phuong_an], [co_su_co])
GO
ALTER TABLE [dbo].[XU_LY_SU_CO] CHECK CONSTRAINT [FK_XU_LY_SU_CO_PHUONG_AN]
GO
ALTER TABLE [dbo].[XU_LY_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_SU_CO_SU_CO] FOREIGN KEY([ma_su_co])
REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
GO
ALTER TABLE [dbo].[XU_LY_SU_CO] CHECK CONSTRAINT [FK_XU_LY_SU_CO_SU_CO]
GO
ALTER TABLE [dbo].[YEU_CAU_THAY_DOI]  WITH CHECK ADD  CONSTRAINT [FK_YEU_CAU_THAY_DOI_DON_DAT_PHONG] FOREIGN KEY([ma_don])
REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
GO
ALTER TABLE [dbo].[YEU_CAU_THAY_DOI] CHECK CONSTRAINT [FK_YEU_CAU_THAY_DOI_DON_DAT_PHONG]
GO
