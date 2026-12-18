# HotelBooking · Bản thiết kế 25 bảng

Thiết kế 25 bảng, 250 cột vật lý, 73 FK.

## ERD tổng thể và lược đồ tổng

[ERD HTML](design/ban-tinh-gon-25-bang/erd-tong-the.html) · [Ảnh ERD](design/ban-tinh-gon-25-bang/erd-tong-the.png) · [Lược đồ quan hệ](design/ban-tinh-gon-25-bang/luoc-do-quan-he-tong.md)

![ERD tổng thể HotelBooking 25 bảng](design/ban-tinh-gon-25-bang/erd-tong-the.png)

## DDL SQL Server tham khảo

```sql
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;

CREATE TABLE dbo.DICH_VU (
    [ma_dich_vu] [int] IDENTITY(1,1) NOT NULL,
    [ten_dich_vu] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [don_vi_tinh] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [co_tinh_phi] [bit] NOT NULL,
    [gia_hien_hanh] [decimal](19, 0) NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nghiep_vu] varchar(32) NULL,
    CONSTRAINT [PK_DICH_VU] PRIMARY KEY CLUSTERED (	[ma_dich_vu] ASC),
    CONSTRAINT [CK_DICH_VU_gia] CHECK  (([gia_hien_hanh] IS NULL OR [gia_hien_hanh]>=(0))),
    CONSTRAINT [CK_DICH_VU_gia_khi_tinh_phi] CHECK  (([co_tinh_phi]=(0) OR [gia_hien_hanh] IS NOT NULL)),
    CONSTRAINT CK_DICH_VU_NHAN_MUON CHECK (ma_nghiep_vu <> 'NHAN_PHONG_MUON' OR co_tinh_phi=1)
);

CREATE TABLE dbo.HANG_PHONG (
    [ma_hang] [int] IDENTITY(1,1) NOT NULL,
    [ten_hang] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    gia_co_so_dem decimal(19,0) NOT NULL CHECK (gia_co_so_dem>=0),
    CONSTRAINT [PK_HANG_PHONG] PRIMARY KEY CLUSTERED (	[ma_hang] ASC),
    CONSTRAINT [CK_HANG_PHONG_trang_thai] CHECK  (([trang_thai]='NGUNG_BAN' OR [trang_thai]='MO_BAN'))
);

CREATE TABLE dbo.GOI_LUU_TRU (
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
    CONSTRAINT [CK_GOI_LUU_TRU_so_dem] CHECK  (([so_dem_co_dinh] IS NULL OR [so_dem_co_dinh]>(0)))
);

CREATE TABLE dbo.CHI_TIET_GOI (
    [ma_goi] [int] NOT NULL,
    [ma_dich_vu] [int] NOT NULL,
    [so_luong_kem] [decimal](12, 3) NULL,
    CONSTRAINT [PK_CHI_TIET_GOI] PRIMARY KEY CLUSTERED (	[ma_goi] ASC,
    [ma_dich_vu] ASC),
    CONSTRAINT [CK_CHI_TIET_GOI_so_luong] CHECK  (([so_luong_kem] IS NULL OR [so_luong_kem]>(0)))
);

CREATE TABLE dbo.KHACH_HANG (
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

CREATE TABLE dbo.LUOT_LUU_TRU (
    [ma_luot] [int] IDENTITY(1,1) NOT NULL,
    [ma_khach] [int] NOT NULL,
    [che_do_thanh_toan] varchar(5) NULL,
    CONSTRAINT [PK_LUOT_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_luot] ASC),
    CONSTRAINT CK_LUOT_che_do CHECK (che_do_thanh_toan IN ('CHUNG','RIENG'))
);

CREATE TABLE dbo.NHAN_VIEN (
    [ma_nhan_vien] [int] IDENTITY(1,1) NOT NULL,
    [ho_ten] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [sql_login] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_vai_tro] varchar(16) NOT NULL,
    CONSTRAINT CK_NV_VAI_TRO CHECK (ma_vai_tro IN ('QUAN_LY','LE_TAN','THU_NGAN','VAN_HANH','BUONG_PHONG')),
    CONSTRAINT [PK_NHAN_VIEN] PRIMARY KEY CLUSTERED (	[ma_nhan_vien] ASC),
    CONSTRAINT [CK_NHAN_VIEN_trang_thai] CHECK  (([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG'))
);


CREATE TABLE dbo.HOA_DON_TONG (
    [ma_hoa_don_tong] int IDENTITY(1,1) NOT NULL,
    [ma_luot_chung] int NULL,
    [ma_don_rieng] int NULL,
    [ma_giao_dich_thanh_toan] varchar(100) NULL,
    [luc_lap] datetime2(0) NOT NULL,
    [luc_thanh_toan] datetime2(0) NULL,
    [ma_nv_lap] int NOT NULL,
    ma_qt_coc varchar(100) NULL,
    luc_qt_coc datetime2(0) NULL,
    ma_nv_qt_coc int NULL,
    tien_hoan_coc decimal(19,0) NULL,
    phi_tra_som_le decimal(19,0) NULL,
    nguoi_nhan_hoan_coc nvarchar(150) NULL,
    ma_chung_tu_hoan_coc varchar(100) NULL,
    CONSTRAINT CK_HDT_qt_coc CHECK (
        (ma_qt_coc IS NULL AND luc_qt_coc IS NULL AND ma_nv_qt_coc IS NULL AND tien_hoan_coc IS NULL
         AND phi_tra_som_le IS NULL AND nguoi_nhan_hoan_coc IS NULL AND ma_chung_tu_hoan_coc IS NULL)
        OR (ma_qt_coc IS NOT NULL AND LEN(TRIM(ma_qt_coc))>0 AND luc_qt_coc IS NOT NULL AND ma_nv_qt_coc IS NOT NULL
            AND tien_hoan_coc IS NOT NULL AND tien_hoan_coc>=0 AND phi_tra_som_le IS NOT NULL AND phi_tra_som_le>=0
            AND ((tien_hoan_coc=0 AND nguoi_nhan_hoan_coc IS NULL AND ma_chung_tu_hoan_coc IS NULL)
                OR (tien_hoan_coc>0 AND nguoi_nhan_hoan_coc IS NOT NULL AND LEN(TRIM(nguoi_nhan_hoan_coc))>0
                    AND ma_chung_tu_hoan_coc IS NOT NULL AND LEN(TRIM(ma_chung_tu_hoan_coc))>0)))),
    CONSTRAINT PK_HOA_DON_TONG PRIMARY KEY (ma_hoa_don_tong),
    CONSTRAINT CK_HDT_nguon CHECK ((ma_luot_chung IS NULL AND ma_don_rieng IS NOT NULL) OR (ma_luot_chung IS NOT NULL AND ma_don_rieng IS NULL)),
    CONSTRAINT CK_HDT_chot CHECK ((luc_thanh_toan IS NULL AND ma_giao_dich_thanh_toan IS NULL) OR
        (luc_thanh_toan IS NOT NULL AND luc_thanh_toan >= luc_lap AND ma_giao_dich_thanh_toan IS NOT NULL AND LEN(ma_giao_dich_thanh_toan)>0))
);

CREATE TABLE dbo.KHOAN_THU (
    [ma_khoan_thu] int IDENTITY(1,1) NOT NULL,
    [ma_hoa_don_tong] int NULL,
    [ma_thu_goc] int NULL,
    [ma_giao_dich_thu] varchar(100) NOT NULL,
    [loai_thu] varchar(24) NOT NULL,
    [so_tien_thu] decimal(19,0) NOT NULL,
    [phuong_thuc] varchar(24) NULL,
    [luc_thu] datetime2(0) NOT NULL,
    [ma_nv_thu] int NOT NULL,
    [ten_ben_tra] nvarchar(150) NULL,
    CONSTRAINT PK_KHOAN_THU PRIMARY KEY (ma_khoan_thu),
    CONSTRAINT UQ_KHOAN_THU_giao_dich UNIQUE (ma_giao_dich_thu),
    CONSTRAINT CK_THU_nguon CHECK ((loai_thu IN ('TRA_TRUOC','THU_KHI_THANH_TOAN') AND ma_hoa_don_tong IS NOT NULL AND ma_thu_goc IS NULL AND phuong_thuc IS NOT NULL) OR
        (loai_thu='HOAN_THU_TRUOC' AND ma_hoa_don_tong IS NULL AND ma_thu_goc IS NOT NULL AND ma_thu_goc<>ma_khoan_thu AND ten_ben_tra IS NULL AND phuong_thuc IS NULL)),
    CONSTRAINT CK_THU_gia_tri CHECK (so_tien_thu>0 AND LEN(ma_giao_dich_thu)>0 AND phuong_thuc IN ('TIEN_MAT','CHUYEN_KHOAN','THE'))
);

CREATE TABLE dbo.LICH_NGAY_LE (
    [ngay_le] [date] NOT NULL,
    [ten_dip_le] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [nguon_lich] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_xac_nhan] [int] NOT NULL,
    [luc_xac_nhan] [datetime2](0) NOT NULL,
    CONSTRAINT [PK_LICH_NGAY_LE] PRIMARY KEY CLUSTERED (	[ngay_le] ASC)
);

CREATE TABLE dbo.NHAT_KY_KIEM_TOAN (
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
    CONSTRAINT [CK_NHAT_KY_KIEM_TOAN_nguoi_thuc_hien] CHECK  (([ma_nhan_vien] IS NULL OR [ma_khach] IS NULL))
);

CREATE TABLE dbo.PHONG (
    [ma_phong] [int] IDENTITY(1,1) NOT NULL,
    [so_phong] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_hang] [int] NOT NULL,
    [trang_thai_kinh_doanh] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_PHONG] PRIMARY KEY CLUSTERED (	[ma_phong] ASC),
    CONSTRAINT [UQ_PHONG_so_phong] UNIQUE NONCLUSTERED (	[so_phong] ASC),
    CONSTRAINT [CK_PHONG_trang_thai_kinh_doanh] CHECK  (([trang_thai_kinh_doanh]='NGUNG_KINH_DOANH' OR [trang_thai_kinh_doanh]='DANG_KINH_DOANH'))
);

CREATE TABLE dbo.DON_DAT_PHONG (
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
    CONSTRAINT [CK_DON_DAT_PHONG_trang_thai] CHECK  (([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA' OR [trang_thai]='DANG_O' OR [trang_thai]='DA_XAC_NHAN' OR [trang_thai]='CHO_LE_TAN_XAC_NHAN' OR [trang_thai]='CHO_KHACH_XAC_NHAN' OR [trang_thai]='CHO_XEP'))
);

CREATE TABLE dbo.CHANG_LUU_TRU (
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
    luc_lap_hd datetime2(0) NULL,
    ma_nv_chot int NULL,
    luc_chot datetime2(0) NULL,
    luc_gan_tong datetime2(0) NULL,
    ma_chung_tu_phong nvarchar(100) NULL,
    CONSTRAINT CK_CHANG_HD_ton_tai CHECK (luc_lap_hd IS NOT NULL OR
        (ma_nv_chot IS NULL AND luc_chot IS NULL AND luc_gan_tong IS NULL AND ma_chung_tu_phong IS NULL)),
    CONSTRAINT CK_CHANG_gan_tong CHECK (luc_gan_tong IS NULL OR (luc_lap_hd IS NOT NULL AND luc_gan_tong>=luc_lap_hd)),
    CONSTRAINT CK_CHANG_HD_chot CHECK ((luc_chot IS NULL AND ma_nv_chot IS NULL) OR
        (luc_chot IS NOT NULL AND ma_nv_chot IS NOT NULL AND luc_chot>=luc_lap_hd)),
    CONSTRAINT CK_CHANG_HD_so_chung_tu CHECK (ma_chung_tu_phong IS NULL OR LEN(TRIM(ma_chung_tu_phong))>0),
    CONSTRAINT [PK_CHANG_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_chang] ASC),
    CONSTRAINT [CK_CHANG_LUU_TRU_bat_dau] CHECK  (([hinh_thuc_bat_dau]='CHUYEN_PHONG' OR [hinh_thuc_bat_dau]='TRUC_TIEP' OR [hinh_thuc_bat_dau]='GIA_HAN' AND ([gio_ra_thuc_te] IS NOT NULL OR [tu_dem]<[den_dem]))),
    CONSTRAINT [CK_CHANG_LUU_TRU_don_gia] CHECK  (([don_gia_ap_dung] IS NULL OR [don_gia_ap_dung]>=(0))),
    CONSTRAINT [CK_CHANG_LUU_TRU_ky_o] CHECK  (([tu_dem]<=[den_dem])),
    CONSTRAINT [CK_CHANG_LUU_TRU_trang_thai] CHECK  (([gio_ra_thuc_te] IS NULL AND [ma_nv_dong] IS NULL OR [gio_ra_thuc_te] IS NOT NULL AND [gio_ra_thuc_te]>=[gio_vao_thuc_te] AND [ma_nv_dong] IS NOT NULL))
);

CREATE TABLE dbo.KHOAN_COC (
    [ma_coc] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [ma_giao_dich_coc] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_tien_nhan] [decimal](19, 0) NOT NULL,
    [phuong_thuc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_nhan] [datetime2](0) NOT NULL,
    [ma_nv_nhan] [int] NOT NULL,
    da_dung_vao_tong bit NOT NULL CONSTRAINT DF_COC_DA_DUNG DEFAULT(0),
    ma_qt_dong_don varchar(100) NULL,
    luc_qt_dong_don datetime2(0) NULL,
    ma_nv_qt_dong_don int NULL,
    tien_hoan_dong_don decimal(19,0) NULL,
    ma_chung_tu_hoan_dong_don varchar(100) NULL,
    CONSTRAINT CK_COC_mot_lan CHECK (
        (ma_qt_dong_don IS NULL AND luc_qt_dong_don IS NULL AND ma_nv_qt_dong_don IS NULL
         AND tien_hoan_dong_don IS NULL AND ma_chung_tu_hoan_dong_don IS NULL)
        OR (da_dung_vao_tong=0 AND ma_qt_dong_don IS NOT NULL AND LEN(TRIM(ma_qt_dong_don))>0
            AND luc_qt_dong_don IS NOT NULL AND ma_nv_qt_dong_don IS NOT NULL AND tien_hoan_dong_don IS NOT NULL
            AND tien_hoan_dong_don BETWEEN 0 AND so_tien_nhan
            AND ((tien_hoan_dong_don=0 AND ma_chung_tu_hoan_dong_don IS NULL)
                OR (tien_hoan_dong_don>0 AND ma_chung_tu_hoan_dong_don IS NOT NULL AND LEN(TRIM(ma_chung_tu_hoan_dong_don))>0)))),
    CONSTRAINT [PK_KHOAN_COC] PRIMARY KEY CLUSTERED (	[ma_coc] ASC),
    CONSTRAINT [UQ_KHOAN_COC_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_coc] ASC),
    CONSTRAINT [CK_KHOAN_COC_giao_dich] CHECK  ((len([ma_giao_dich_coc])>(0))),
    CONSTRAINT [CK_KHOAN_COC_so_tien] CHECK  (([so_tien_nhan]>(0)))
);

CREATE TABLE dbo.LUOT_GIU_PHONG (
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
    so_dem_le_da_bao int NOT NULL DEFAULT(0),
    CONSTRAINT CK_GIU_SO_DEM_LE CHECK (so_dem_le_da_bao BETWEEN 0 AND DATEDIFF(day,ngay_den_giu,ngay_di_giu)),
    CONSTRAINT [PK_LUOT_GIU_PHONG] PRIMARY KEY CLUSTERED (	[ma_giu] ASC),
    CONSTRAINT [CK_LUOT_GIU_PHONG_bao_gia] CHECK  (([ma_goi] IS NULL AND [don_gia_dem_da_bao] IS NOT NULL AND [don_gia_dem_da_bao]>=(0) AND [gia_goi_da_bao] IS NULL OR [ma_goi] IS NOT NULL AND [don_gia_dem_da_bao] IS NULL AND [gia_goi_da_bao] IS NOT NULL AND [gia_goi_da_bao]>=(0))),
    CONSTRAINT CK_LUOT_GIU_PHONG_ket_thuc CHECK ((ly_do_ket_thuc IS NULL AND gio_dong_som IS NULL) OR (ly_do_ket_thuc IS NOT NULL AND ((ly_do_ket_thuc='HET_HAN_GIU' AND gio_dong_som IS NULL) OR (ly_do_ket_thuc<>'HET_HAN_GIU' AND gio_dong_som IS NOT NULL AND gio_dong_som>=luc_giu AND gio_dong_som<DATEADD(minute,30,luc_giu))))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_khach_dong_y] CHECK  (([luc_khach_dong_y] IS NULL OR [luc_khach_dong_y]>=[luc_giu] AND [luc_khach_dong_y]<(dateadd(minute,(30),[luc_giu])) AND ([gio_dong_som] IS NULL OR [luc_khach_dong_y]<=[gio_dong_som]))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_ky_o] CHECK  (([ngay_den_giu]<[ngay_di_giu])),
    CONSTRAINT [CK_LUOT_GIU_PHONG_tien_coc] CHECK  (([muc_coc_da_bao]>=(0) AND [muc_coc_da_bao]<=(CONVERT([decimal](19,0),case when [ma_goi] IS NULL then datediff(day,[ngay_den_giu],[ngay_di_giu])*[don_gia_dem_da_bao] else [gia_goi_da_bao] end + CONVERT(decimal(19,0),200000)*so_dem_le_da_bao)))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_xac_nhan_dat] CHECK  (([ly_do_ket_thuc] IS NULL OR [ly_do_ket_thuc]<>'XAC_NHAN_DAT' OR [luc_khach_dong_y] IS NOT NULL))
);

CREATE TABLE dbo.SU_CO_PHONG (
    [ma_su_co] [int] IDENTITY(1,1) NOT NULL,
    [ma_phong] [int] NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [thoi_diem_ghi_nhan] [datetime2](0) NOT NULL,
    [mo_ta] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_quyet_dinh] int NULL,
    [luc_quyet_dinh] datetime2(0) NULL,
    [noi_dung_quyet_dinh] nvarchar(2000) NULL,
    CONSTRAINT [PK_SU_CO_PHONG] PRIMARY KEY CLUSTERED (	[ma_su_co] ASC),
    CONSTRAINT CK_SU_CO_QUYET_DINH CHECK ((ma_nv_quyet_dinh IS NULL AND luc_quyet_dinh IS NULL AND noi_dung_quyet_dinh IS NULL) OR
        (ma_nv_quyet_dinh IS NOT NULL AND luc_quyet_dinh IS NOT NULL AND noi_dung_quyet_dinh IS NOT NULL AND LEN(noi_dung_quyet_dinh)>0 AND luc_quyet_dinh>=thoi_diem_ghi_nhan))
);

CREATE TABLE dbo.PHAN_HOI (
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
    CONSTRAINT [CK_PHAN_HOI_trang_thai_xu_ly] CHECK ((luc_tiep_nhan IS NULL AND ma_nv_xu_ly IS NULL AND ket_qua_xu_ly IS NULL AND luc_ket_thuc IS NULL) OR (luc_tiep_nhan IS NOT NULL AND ma_nv_xu_ly IS NOT NULL AND luc_tiep_nhan>=luc_gui AND ((luc_ket_thuc IS NULL AND ket_qua_xu_ly IS NULL) OR (luc_ket_thuc IS NOT NULL AND luc_ket_thuc>=luc_tiep_nhan AND ket_qua_xu_ly IS NOT NULL AND LEN(ket_qua_xu_ly)>0))))
);

CREATE TABLE dbo.VAN_HANH_PHONG (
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
    CONSTRAINT [CK_VAN_HANH_PHONG_trang_thai_ban_giao] CHECK  (([ma_chang] IS NULL OR [trang_thai] IS NULL AND [luc_hoan_tat] IS NULL))
);

CREATE TABLE dbo.PHAT_SINH_CHANG (
    [ma_phat_sinh] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
    [ma_dich_vu] [int] NOT NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    [don_gia_ap_dung] [decimal](19, 0) NOT NULL,
    [thuoc_goi] [bit] NOT NULL,
    [tinh_phi] [bit] NOT NULL,
    [thoi_diem_su_dung] [datetime2](0) NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_xac_nhan] [datetime2](0) NULL,
    ma_xac_nhan_phu_thu int NULL,
    CONSTRAINT [PK_PHAT_SINH_CHANG] PRIMARY KEY CLUSTERED (	[ma_phat_sinh] ASC),
    CONSTRAINT [CK_PHAT_SINH_CHANG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia_ap_dung]>=(0))),
    CONSTRAINT [CK_PHAT_SINH_CHANG_quyen_loi_goi] CHECK  (([thuoc_goi]=(0) OR [ma_dich_vu] IS NOT NULL AND [tinh_phi]=(0))),
    CONSTRAINT [CK_PHAT_SINH_CHANG_xac_nhan] CHECK  ((([trang_thai]<>'DA_XAC_NHAN' OR [luc_xac_nhan] IS NOT NULL) AND ([luc_xac_nhan] IS NULL OR [luc_xac_nhan]>=[thoi_diem_su_dung])))
);

CREATE TABLE dbo.XAC_NHAN_DON (
    [ma_xac_nhan] [int] IDENTITY(1,1) NOT NULL,
    [lan_xac_nhan] [int] NOT NULL,
    [ma_giu] [int] NULL,
    [ma_doi_phong] [int] NULL,
    [luc_xac_nhan] [datetime2](0) NOT NULL,
    [ma_nv_xac_nhan] [int] NOT NULL,
    [gio_check_in_thong_bao] [datetime2](0) NOT NULL,
    [ma_goi] [int] NULL,
    [don_gia_dem_chot] [decimal](19, 0) NULL,
    [tong_gia_chot] [decimal](19, 0) NOT NULL,
    [muc_coc_chot] [decimal](19, 0) NOT NULL,
    [tang_dich_vu] bit NOT NULL DEFAULT (0),
    CONSTRAINT [PK_XAC_NHAN_DON] PRIMARY KEY CLUSTERED (	[ma_xac_nhan] ASC),
    CONSTRAINT [CK_XAC_NHAN_DON_don_gia_dem] CHECK  (([don_gia_dem_chot] IS NULL OR [don_gia_dem_chot]>=(0))),
    CONSTRAINT [CK_XAC_NHAN_DON_nguon] CHECK  (([lan_xac_nhan]=(1) AND [ma_giu] IS NOT NULL AND [ma_doi_phong] IS NULL OR [lan_xac_nhan]>(1) AND [ma_giu] IS NULL AND [ma_doi_phong] IS NOT NULL)),
    CONSTRAINT [CK_XAC_NHAN_DON_tien_coc] CHECK  (([muc_coc_chot]>=(0) AND [muc_coc_chot]<=[tong_gia_chot])),
    CONSTRAINT CK_XAC_NHAN_QUYEN_LOI CHECK (tang_dich_vu=0 OR ma_goi IS NULL),
    CONSTRAINT CK_XAC_NHAN_GIA CHECK ((ma_goi IS NOT NULL AND don_gia_dem_chot IS NULL) OR (ma_goi IS NULL AND don_gia_dem_chot IS NOT NULL))
);

CREATE TABLE dbo.CHI_TIET_HOA_DON_PHONG (
    [ma_dong_hd] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
    [dien_giai] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    [don_gia] [decimal](19, 0) NOT NULL,
    [ma_phat_sinh] [int] NULL,
    [ma_xac_nhan_goi] [int] NULL,
    CONSTRAINT [PK_CHI_TIET_HOA_DON_PHONG] PRIMARY KEY CLUSTERED (	[ma_dong_hd] ASC),
    CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia]>=(0))),
    CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_nguon] CHECK  (([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL AND [so_luong]=floor([so_luong]) OR [ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NOT NULL AND [so_luong]=(1) OR [ma_phat_sinh] IS NOT NULL AND [ma_xac_nhan_goi] IS NULL))
);

CREATE TABLE dbo.BOI_THUONG_SU_CO (
    [ma_boi_thuong] [int] IDENTITY(1,1) NOT NULL,
    [ma_phan_hoi] [int] NULL,
    [ma_don_truc_tiep] [int] NULL,
    [loai_ho_tro] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [gia_tri] [decimal](19, 0) NOT NULL,
    [ma_voucher] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BOI_THUONG_SU_CO_trang_thai]  DEFAULT ('CHO_DUYET'),
    [ma_nv_duyet] [int] NULL,
    [luc_duyet] [datetime2](0) NULL,
    [ma_su_co] int NULL,
    [ma_doi_phong] int NULL,
    CONSTRAINT [PK_BOI_THUONG_SU_CO] PRIMARY KEY CLUSTERED (	[ma_boi_thuong] ASC),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_duyet] CHECK  (([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [luc_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [luc_duyet] IS NOT NULL)),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_gia_tri] CHECK  (([gia_tri]>(0))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_loai] CHECK  (([loai_ho_tro]='BOI_THUONG' AND [ma_voucher] IS NULL OR [loai_ho_tro]='VOUCHER' AND ([ma_voucher] IS NULL OR len([ma_voucher])>(0)) AND ([trang_thai]<>'DA_DUYET' OR [ma_voucher] IS NOT NULL))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT CK_BT_MOT_CAN_CU CHECK ((CASE WHEN ma_su_co IS NULL THEN 0 ELSE 1 END + CASE WHEN ma_doi_phong IS NULL THEN 0 ELSE 1 END + CASE WHEN ma_phan_hoi IS NULL THEN 0 ELSE 1 END)=1
        AND (ma_doi_phong IS NULL OR ma_don_truc_tiep IS NULL))
);

CREATE TABLE dbo.DIEU_CHINH_HOA_DON (
    [ma_dieu_chinh] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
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
    CONSTRAINT [CK_DIEU_CHINH_HOA_DON_so_tien] CHECK  (([so_tien_dieu_chinh]<>(0)))
);

CREATE TABLE dbo.DOI_PHONG (
    [ma_doi_phong] int IDENTITY(1,1) NOT NULL,
    [ma_don] int NOT NULL,
    [ma_su_co] int NULL,
    [loai_yeu_cau] varchar(24) NOT NULL,
    [mo_ta_nhu_cau] nvarchar(1000) NULL,
    [luc_tao] datetime2(0) NOT NULL,
    [ma_phong_dich] int NULL,
    [tu_ngay] date NULL,
    [den_ngay] date NULL,
    [ma_goi] int NULL,
    [don_gia_dem_bao] decimal(19,0) NULL,
    [gia_goi_bao] decimal(19,0) NULL,
    [ma_nv_bao] int NULL,
    [luc_bao] datetime2(0) NULL,
    [phan_hoi] varchar(10) NULL,
    [luc_phan_hoi] datetime2(0) NULL,
    [ket_qua] varchar(16) NULL,
    [ma_nv_xu_ly] int NULL,
    [luc_xu_ly] datetime2(0) NULL,
    [ly_do_that_bai] nvarchar(1000) NULL,
    CONSTRAINT PK_DOI_PHONG PRIMARY KEY (ma_doi_phong),
    CONSTRAINT CK_DOI_LOAI CHECK (loai_yeu_cau IN ('DOI_PHONG','DOI_NGAY','DOI_HANG','DOI_NHIEU_THONG_TIN','GIA_HAN')),
    CONSTRAINT CK_DOI_DICH CHECK (
        (ma_phong_dich IS NULL AND tu_ngay IS NULL AND den_ngay IS NULL AND ma_goi IS NULL AND don_gia_dem_bao IS NULL AND gia_goi_bao IS NULL AND ma_nv_bao IS NULL AND luc_bao IS NULL)
        OR (ma_phong_dich IS NOT NULL AND tu_ngay IS NOT NULL AND den_ngay IS NOT NULL AND tu_ngay<den_ngay AND ma_nv_bao IS NOT NULL AND luc_bao IS NOT NULL AND luc_bao>=luc_tao
            AND ((ma_goi IS NULL AND don_gia_dem_bao IS NOT NULL AND don_gia_dem_bao>=0 AND gia_goi_bao IS NULL) OR
                 (ma_goi IS NOT NULL AND don_gia_dem_bao IS NULL AND gia_goi_bao IS NOT NULL AND gia_goi_bao>=0)))),
    CONSTRAINT CK_DOI_PHAN_HOI CHECK ((phan_hoi IS NULL AND luc_phan_hoi IS NULL) OR
        (phan_hoi IS NOT NULL AND phan_hoi IN ('DONG_Y','TU_CHOI') AND luc_phan_hoi IS NOT NULL AND luc_bao IS NOT NULL AND luc_phan_hoi>=luc_bao)),
    CONSTRAINT CK_DOI_KET_QUA CHECK (
        (ket_qua IS NULL AND ma_nv_xu_ly IS NULL AND luc_xu_ly IS NULL AND ly_do_that_bai IS NULL)
        OR (ket_qua IS NOT NULL AND ma_nv_xu_ly IS NOT NULL AND luc_xu_ly IS NOT NULL AND luc_xu_ly>=luc_tao
            AND (luc_bao IS NULL OR luc_xu_ly>=luc_bao) AND (luc_phan_hoi IS NULL OR luc_xu_ly>=luc_phan_hoi)
            AND ((ket_qua='DA_AP_DUNG' AND phan_hoi IS NOT NULL AND phan_hoi='DONG_Y' AND ly_do_that_bai IS NULL)
                 OR (ket_qua='KHONG_AP_DUNG' AND ly_do_that_bai IS NOT NULL AND LEN(ly_do_that_bai)>0))))
);

ALTER TABLE dbo.GOI_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_GOI_LUU_TRU_HANG_PHONG] FOREIGN KEY ([ma_hang]) REFERENCES dbo.HANG_PHONG ([ma_hang]);
ALTER TABLE dbo.CHI_TIET_GOI WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_GOI_DICH_VU] FOREIGN KEY ([ma_dich_vu]) REFERENCES dbo.DICH_VU ([ma_dich_vu]);
ALTER TABLE dbo.CHI_TIET_GOI WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_GOI_GOI_LUU_TRU] FOREIGN KEY ([ma_goi]) REFERENCES dbo.GOI_LUU_TRU ([ma_goi]);
ALTER TABLE dbo.LUOT_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_LUOT_LUU_TRU_KHACH_HANG] FOREIGN KEY ([ma_khach]) REFERENCES dbo.KHACH_HANG ([ma_khach]);
ALTER TABLE dbo.HOA_DON_TONG WITH CHECK ADD CONSTRAINT [FK_HDT_LUOT] FOREIGN KEY (ma_luot_chung) REFERENCES dbo.LUOT_LUU_TRU (ma_luot);
ALTER TABLE dbo.HOA_DON_TONG WITH CHECK ADD CONSTRAINT [FK_HDT_DON] FOREIGN KEY (ma_don_rieng) REFERENCES dbo.DON_DAT_PHONG (ma_don);
ALTER TABLE dbo.HOA_DON_TONG WITH CHECK ADD CONSTRAINT [FK_HDT_NV] FOREIGN KEY (ma_nv_lap) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);
ALTER TABLE dbo.KHOAN_THU WITH CHECK ADD CONSTRAINT [FK_THU_HDT] FOREIGN KEY (ma_hoa_don_tong) REFERENCES dbo.HOA_DON_TONG (ma_hoa_don_tong);
ALTER TABLE dbo.KHOAN_THU WITH CHECK ADD CONSTRAINT [FK_THU_GOC] FOREIGN KEY (ma_thu_goc) REFERENCES dbo.KHOAN_THU (ma_khoan_thu);
ALTER TABLE dbo.KHOAN_THU WITH CHECK ADD CONSTRAINT [FK_THU_NV] FOREIGN KEY (ma_nv_thu) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);
ALTER TABLE dbo.LICH_NGAY_LE WITH CHECK ADD CONSTRAINT [FK_LICH_NGAY_LE_NV_XAC_NHAN] FOREIGN KEY ([ma_nv_xac_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.NHAT_KY_KIEM_TOAN WITH CHECK ADD CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_KHACH] FOREIGN KEY ([ma_khach]) REFERENCES dbo.KHACH_HANG ([ma_khach]);
ALTER TABLE dbo.NHAT_KY_KIEM_TOAN WITH CHECK ADD CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN] FOREIGN KEY ([ma_nhan_vien]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.PHONG WITH CHECK ADD CONSTRAINT [FK_PHONG_HANG_PHONG] FOREIGN KEY ([ma_hang]) REFERENCES dbo.HANG_PHONG ([ma_hang]);
ALTER TABLE dbo.DON_DAT_PHONG WITH CHECK ADD CONSTRAINT [FK_DON_DAT_PHONG_HANG_PHONG] FOREIGN KEY ([ma_hang]) REFERENCES dbo.HANG_PHONG ([ma_hang]);
ALTER TABLE dbo.DON_DAT_PHONG WITH CHECK ADD CONSTRAINT [FK_DON_DAT_PHONG_LUOT_LUU_TRU] FOREIGN KEY ([ma_luot]) REFERENCES dbo.LUOT_LUU_TRU ([ma_luot]);
ALTER TABLE dbo.DON_DAT_PHONG WITH CHECK ADD CONSTRAINT [FK_DON_DAT_PHONG_NHAN_VIEN] FOREIGN KEY ([ma_nv_dong]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.DON_DAT_PHONG WITH CHECK ADD CONSTRAINT [FK_DON_DAT_PHONG_PHONG] FOREIGN KEY ([ma_phong_du_kien]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_CHANG_LUU_TRU_DON] FOREIGN KEY ([ma_don]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_CHANG_LUU_TRU_NV_DONG] FOREIGN KEY ([ma_nv_dong]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_CHANG_LUU_TRU_NV_MO] FOREIGN KEY ([ma_nv_mo]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_CHANG_LUU_TRU_PHONG] FOREIGN KEY ([ma_phong]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_HOA_DON_PHONG_NV_CHOT] FOREIGN KEY ([ma_nv_chot]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.KHOAN_COC WITH CHECK ADD CONSTRAINT [FK_KHOAN_COC_DON] FOREIGN KEY ([ma_don]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.KHOAN_COC WITH CHECK ADD CONSTRAINT [FK_KHOAN_COC_NV_NHAN] FOREIGN KEY ([ma_nv_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.LUOT_GIU_PHONG WITH CHECK ADD CONSTRAINT [FK_LUOT_GIU_PHONG_DON_DAT_PHONG] FOREIGN KEY ([ma_don]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.LUOT_GIU_PHONG WITH CHECK ADD CONSTRAINT [FK_LUOT_GIU_PHONG_GOI] FOREIGN KEY ([ma_goi]) REFERENCES dbo.GOI_LUU_TRU ([ma_goi]);
ALTER TABLE dbo.LUOT_GIU_PHONG WITH CHECK ADD CONSTRAINT [FK_LUOT_GIU_PHONG_NHAN_VIEN] FOREIGN KEY ([ma_le_tan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.LUOT_GIU_PHONG WITH CHECK ADD CONSTRAINT [FK_LUOT_GIU_PHONG_PHONG] FOREIGN KEY ([ma_phong]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.SU_CO_PHONG WITH CHECK ADD CONSTRAINT [FK_SU_CO_PHONG_NHAN_VIEN] FOREIGN KEY ([ma_nv_ghi_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.SU_CO_PHONG WITH CHECK ADD CONSTRAINT [FK_SU_CO_PHONG_PHONG] FOREIGN KEY ([ma_phong]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.SU_CO_PHONG WITH CHECK ADD CONSTRAINT [FK_SU_CO_NV_QUYET_DINH] FOREIGN KEY (ma_nv_quyet_dinh) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);
ALTER TABLE dbo.PHAN_HOI WITH CHECK ADD CONSTRAINT [FK_PHAN_HOI_DON] FOREIGN KEY ([ma_don]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.PHAN_HOI WITH CHECK ADD CONSTRAINT [FK_PHAN_HOI_LUOT] FOREIGN KEY ([ma_luot]) REFERENCES dbo.LUOT_LUU_TRU ([ma_luot]);
ALTER TABLE dbo.PHAN_HOI WITH CHECK ADD CONSTRAINT [FK_PHAN_HOI_NV_XU_LY] FOREIGN KEY ([ma_nv_xu_ly]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.PHAN_HOI WITH CHECK ADD CONSTRAINT [FK_PHAN_HOI_SU_CO] FOREIGN KEY ([ma_su_co]) REFERENCES dbo.SU_CO_PHONG ([ma_su_co]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_BAN_GIAO] FOREIGN KEY ([ma_phieu_ban_giao]) REFERENCES dbo.VAN_HANH_PHONG ([ma_phieu_vh]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_CHANG] FOREIGN KEY ([ma_chang]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_CHANG_DICH] FOREIGN KEY ([ma_chang_dich]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_NV_HOAN_TAT] FOREIGN KEY ([ma_nv_hoan_tat]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_NV_LAP] FOREIGN KEY ([ma_nv_lap]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_NV_PHU_TRACH] FOREIGN KEY ([ma_nv_phu_trach]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_PHONG] FOREIGN KEY ([ma_phong]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_PHONG_DICH] FOREIGN KEY ([ma_phong_dich]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_SU_CO] FOREIGN KEY ([ma_su_co]) REFERENCES dbo.SU_CO_PHONG ([ma_su_co]);
ALTER TABLE dbo.PHAT_SINH_CHANG WITH CHECK ADD CONSTRAINT [FK_PHAT_SINH_CHANG_CHANG] FOREIGN KEY ([ma_chang]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.PHAT_SINH_CHANG WITH CHECK ADD CONSTRAINT [FK_PHAT_SINH_CHANG_DICH_VU] FOREIGN KEY ([ma_dich_vu]) REFERENCES dbo.DICH_VU ([ma_dich_vu]);
ALTER TABLE dbo.PHAT_SINH_CHANG WITH CHECK ADD CONSTRAINT [FK_PHAT_SINH_CHANG_NHAN_VIEN] FOREIGN KEY ([ma_nv_ghi_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.XAC_NHAN_DON WITH CHECK ADD CONSTRAINT [FK_XAC_NHAN_DON_GOI] FOREIGN KEY ([ma_goi]) REFERENCES dbo.GOI_LUU_TRU ([ma_goi]);
ALTER TABLE dbo.XAC_NHAN_DON WITH CHECK ADD CONSTRAINT [FK_XAC_NHAN_DON_NHAN_VIEN] FOREIGN KEY ([ma_nv_xac_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.XAC_NHAN_DON WITH CHECK ADD CONSTRAINT [FK_XAC_NHAN_GIU] FOREIGN KEY (ma_giu) REFERENCES dbo.LUOT_GIU_PHONG (ma_giu);
ALTER TABLE dbo.XAC_NHAN_DON WITH CHECK ADD CONSTRAINT [FK_XAC_NHAN_DOI] FOREIGN KEY (ma_doi_phong) REFERENCES dbo.DOI_PHONG (ma_doi_phong);
ALTER TABLE dbo.CHI_TIET_HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_HOA_DON] FOREIGN KEY ([ma_chang]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.CHI_TIET_HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH] FOREIGN KEY ([ma_phat_sinh]) REFERENCES dbo.PHAT_SINH_CHANG ([ma_phat_sinh]);
ALTER TABLE dbo.CHI_TIET_HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI] FOREIGN KEY ([ma_xac_nhan_goi]) REFERENCES dbo.XAC_NHAN_DON ([ma_xac_nhan]);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BOI_THUONG_SU_CO_DON] FOREIGN KEY ([ma_don_truc_tiep]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BOI_THUONG_SU_CO_NV_DUYET] FOREIGN KEY ([ma_nv_duyet]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BOI_THUONG_SU_CO_PHAN_HOI] FOREIGN KEY ([ma_phan_hoi]) REFERENCES dbo.PHAN_HOI ([ma_phan_hoi]);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BT_SU_CO] FOREIGN KEY (ma_su_co) REFERENCES dbo.SU_CO_PHONG (ma_su_co);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BT_DOI] FOREIGN KEY (ma_doi_phong) REFERENCES dbo.DOI_PHONG (ma_doi_phong);
ALTER TABLE dbo.DIEU_CHINH_HOA_DON WITH CHECK ADD CONSTRAINT [FK_DIEU_CHINH_HOA_DON_BOI_THUONG] FOREIGN KEY ([ma_boi_thuong]) REFERENCES dbo.BOI_THUONG_SU_CO ([ma_boi_thuong]);
ALTER TABLE dbo.DIEU_CHINH_HOA_DON WITH CHECK ADD CONSTRAINT [FK_DIEU_CHINH_HOA_DON_HOA_DON] FOREIGN KEY ([ma_chang]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.DIEU_CHINH_HOA_DON WITH CHECK ADD CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_DUYET] FOREIGN KEY ([ma_nv_duyet]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.DIEU_CHINH_HOA_DON WITH CHECK ADD CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN] FOREIGN KEY ([ma_nv_ghi_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_DON] FOREIGN KEY (ma_don) REFERENCES dbo.DON_DAT_PHONG (ma_don);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_SU_CO] FOREIGN KEY (ma_su_co) REFERENCES dbo.SU_CO_PHONG (ma_su_co);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_PHONG_DICH] FOREIGN KEY (ma_phong_dich) REFERENCES dbo.PHONG (ma_phong);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_GOI] FOREIGN KEY (ma_goi) REFERENCES dbo.GOI_LUU_TRU (ma_goi);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_NV_BAO] FOREIGN KEY (ma_nv_bao) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_NV_XU_LY] FOREIGN KEY (ma_nv_xu_ly) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);

CREATE UNIQUE NONCLUSTERED INDEX [UX_BOI_THUONG_SU_CO_ma_voucher] ON [dbo].[BOI_THUONG_SU_CO]
(
	[ma_voucher] ASC
)
WHERE ([ma_voucher] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_CHANG_LUU_TRU_don_dang_su_dung] ON [dbo].[CHANG_LUU_TRU]
(
	[ma_don] ASC
)
WHERE (gio_ra_thuc_te IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_phat_sinh] ASC
)
WHERE ([ma_phat_sinh] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_xac_nhan_goi] ASC
)
WHERE ([ma_xac_nhan_goi] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_chang] ASC
)
WHERE ([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_email] ON [dbo].[KHACH_HANG]
(
	[email] ASC
)
WHERE ([email] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_so_giay_to] ON [dbo].[KHACH_HANG]
(
	[so_giay_to] ASC
)
WHERE ([so_giay_to] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_sql_login] ON [dbo].[KHACH_HANG]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_LUOT_GIU_PHONG_don_xac_nhan] ON [dbo].[LUOT_GIU_PHONG]
(
	[ma_don] ASC
)
WHERE ([ly_do_ket_thuc]='XAC_NHAN_DAT')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_NHAN_VIEN_sql_login] ON [dbo].[NHAN_VIEN]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_chang_lan_ban_giao] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_chang] ASC,
	[lan_ban_giao] ASC
)
WHERE ([ma_chang] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_phieu_don] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_phieu_ban_giao] ASC
)
WHERE ([ma_phieu_ban_giao] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_giu] ON [dbo].[XAC_NHAN_DON]
(
	[ma_giu] ASC
)
WHERE ([ma_giu] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_doi_phong] ON [dbo].[XAC_NHAN_DON]
(
	[ma_doi_phong] ASC
)
WHERE ([ma_doi_phong] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE INDEX UX_HDT_CHUNG ON dbo.HOA_DON_TONG(ma_luot_chung) WHERE ma_luot_chung IS NOT NULL;

CREATE UNIQUE INDEX UX_HDT_RIENG ON dbo.HOA_DON_TONG(ma_don_rieng) WHERE ma_don_rieng IS NOT NULL;

CREATE UNIQUE INDEX UX_HDT_GIAO_DICH ON dbo.HOA_DON_TONG(ma_giao_dich_thanh_toan) WHERE ma_giao_dich_thanh_toan IS NOT NULL;

CREATE UNIQUE INDEX UX_DICH_VU_NGHIEP_VU ON dbo.DICH_VU(ma_nghiep_vu) WHERE ma_nghiep_vu IS NOT NULL;

ALTER TABLE dbo.PHAT_SINH_CHANG WITH CHECK ADD CONSTRAINT FK_PSC_XN_PHU_THU FOREIGN KEY(ma_xac_nhan_phu_thu) REFERENCES dbo.XAC_NHAN_DON(ma_xac_nhan);
CREATE UNIQUE INDEX UX_PSC_XN_PHU_THU ON dbo.PHAT_SINH_CHANG(ma_xac_nhan_phu_thu) WHERE ma_xac_nhan_phu_thu IS NOT NULL;
CREATE UNIQUE INDEX UX_CHANG_so_chung_tu_phong ON dbo.CHANG_LUU_TRU(ma_chung_tu_phong) WHERE ma_chung_tu_phong IS NOT NULL;
CREATE INDEX IX_CHANG_da_gan ON dbo.CHANG_LUU_TRU(ma_don,luc_gan_tong) INCLUDE(luc_chot) WHERE luc_gan_tong IS NOT NULL;
CREATE INDEX IX_CTHD_chang ON dbo.CHI_TIET_HOA_DON_PHONG(ma_chang);
CREATE INDEX IX_DCHD_chang ON dbo.DIEU_CHINH_HOA_DON(ma_chang);

ALTER TABLE dbo.KHOAN_COC WITH CHECK ADD CONSTRAINT FK_COC_NV_DONG_DON FOREIGN KEY(ma_nv_qt_dong_don) REFERENCES dbo.NHAN_VIEN(ma_nhan_vien);
ALTER TABLE dbo.HOA_DON_TONG WITH CHECK ADD CONSTRAINT FK_HDT_NV_QT_COC FOREIGN KEY(ma_nv_qt_coc) REFERENCES dbo.NHAN_VIEN(ma_nhan_vien);
CREATE UNIQUE INDEX UX_HDT_qt_coc ON dbo.HOA_DON_TONG(ma_qt_coc) WHERE ma_qt_coc IS NOT NULL;
CREATE UNIQUE INDEX UX_HDT_ct_hoan_coc ON dbo.HOA_DON_TONG(ma_chung_tu_hoan_coc) WHERE ma_chung_tu_hoan_coc IS NOT NULL;
CREATE UNIQUE INDEX UX_COC_qt_dong_don ON dbo.KHOAN_COC(ma_qt_dong_don) WHERE ma_qt_dong_don IS NOT NULL;
CREATE UNIQUE INDEX UX_COC_ct_hoan_dong_don ON dbo.KHOAN_COC(ma_chung_tu_hoan_dong_don) WHERE ma_chung_tu_hoan_dong_don IS NOT NULL;
CREATE INDEX IX_COC_DaDung ON dbo.KHOAN_COC(ma_don) INCLUDE(so_tien_nhan) WHERE da_dung_vao_tong=1;

-- Đọc đơn duy nhất từ đúng nguồn xác nhận. Mỗi nguồn có chỉ mục UNIQUE lọc.
EXEC(N'CREATE VIEW dbo.v_XacNhanTheoDon AS
    SELECT x.*, COALESCE(g.ma_don, d.ma_don) AS ma_don
    FROM dbo.XAC_NHAN_DON x
    LEFT JOIN dbo.LUOT_GIU_PHONG g ON g.ma_giu=x.ma_giu
    LEFT JOIN dbo.DOI_PHONG d ON d.ma_doi_phong=x.ma_doi_phong;');

EXEC(N'CREATE VIEW dbo.v_TongTheoDon AS
SELECT d.ma_don,t.ma_hoa_don_tong
FROM dbo.DON_DAT_PHONG d
JOIN dbo.LUOT_LUU_TRU l ON l.ma_luot=d.ma_luot AND l.che_do_thanh_toan=''RIENG''
JOIN dbo.HOA_DON_TONG t ON t.ma_don_rieng=d.ma_don
UNION ALL
SELECT d.ma_don,t.ma_hoa_don_tong
FROM dbo.DON_DAT_PHONG d
JOIN dbo.LUOT_LUU_TRU l ON l.ma_luot=d.ma_luot AND l.che_do_thanh_toan=''CHUNG''
JOIN dbo.HOA_DON_TONG t ON t.ma_luot_chung=l.ma_luot;');

EXEC(N'CREATE VIEW dbo.v_ChangThuocTong AS
SELECT c.*,t.ma_hoa_don_tong
FROM dbo.CHANG_LUU_TRU c
LEFT JOIN dbo.v_TongTheoDon t ON t.ma_don=c.ma_don AND c.luc_gan_tong IS NOT NULL;');

EXEC(N'CREATE VIEW dbo.v_CocThuocTong AS
SELECT c.*,t.ma_hoa_don_tong AS ma_tong_da_dung
FROM dbo.KHOAN_COC c
LEFT JOIN dbo.v_TongTheoDon t ON t.ma_don=c.ma_don AND c.da_dung_vao_tong=1;');

EXEC(N'-- Dùng chung | Ràng buộc chặng đã lập hóa đơn, có hiệu lực ngay sau 001.
CREATE TRIGGER dbo.tr_VD25_ChiTietCanHoaDon ON dbo.CHI_TIET_HOA_DON_PHONG AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.CHANG_LUU_TRU c WITH (UPDLOCK,HOLDLOCK) ON c.ma_chang=i.ma_chang
        WHERE c.luc_lap_hd IS NULL
    ) THROW 56600,N''Chi tiết phải thuộc chặng đã lập hóa đơn.'',1;
END;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_DieuChinhCanHoaDon ON dbo.DIEU_CHINH_HOA_DON AFTER INSERT, UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        JOIN dbo.CHANG_LUU_TRU c WITH (UPDLOCK,HOLDLOCK) ON c.ma_chang=i.ma_chang
        WHERE c.luc_lap_hd IS NULL
    ) THROW 56601,N''Điều chỉnh phải thuộc chặng đã lập hóa đơn.'',1;
END;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_ChangBaoVeHoaDon ON dbo.CHANG_LUU_TRU AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM deleted d
        LEFT JOIN inserted i ON i.ma_chang=d.ma_chang
        WHERE d.luc_lap_hd IS NOT NULL AND i.luc_lap_hd IS NULL
          AND (d.luc_chot IS NOT NULL OR d.ma_chung_tu_phong IS NOT NULL
               OR EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG l WITH (UPDLOCK,HOLDLOCK) WHERE l.ma_chang=d.ma_chang)
               OR EXISTS(SELECT 1 FROM dbo.DIEU_CHINH_HOA_DON a WITH (UPDLOCK,HOLDLOCK) WHERE a.ma_chang=d.ma_chang))
    ) THROW 56602,N''Không được bỏ hóa đơn còn dòng tiền hoặc đã phát hành/chốt.'',1;
    IF EXISTS (
        SELECT 1 FROM deleted d JOIN inserted i ON i.ma_chang=d.ma_chang
        WHERE d.luc_lap_hd IS NOT NULL AND
             (i.ma_don<>d.ma_don
              OR (d.ma_chung_tu_phong IS NOT NULL AND
                  (i.ma_chung_tu_phong IS NULL OR i.ma_chung_tu_phong<>d.ma_chung_tu_phong))
              OR (d.luc_chot IS NOT NULL AND
                  (i.luc_chot IS NULL OR i.luc_chot<>d.luc_chot OR i.ma_nv_chot<>d.ma_nv_chot
                   OR i.luc_lap_hd<>d.luc_lap_hd)))
    ) THROW 56603,N''Giữ đơn, số chứng từ và thông tin đã chốt.'',1;
    IF EXISTS (
        SELECT 1 FROM deleted d LEFT JOIN inserted i ON i.ma_chang=d.ma_chang
        WHERE d.luc_gan_tong IS NOT NULL AND
          (i.ma_chang IS NULL OR i.luc_gan_tong IS NULL OR i.luc_gan_tong<>d.luc_gan_tong)
    ) THROW 56603,N''Giữ sự kiện đã gắn chặng vào tổng.'',1;
    IF EXISTS (
        SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.ma_chang=i.ma_chang
        LEFT JOIN dbo.v_TongTheoDon n WITH(UPDLOCK,HOLDLOCK) ON n.ma_don=i.ma_don
        LEFT JOIN dbo.HOA_DON_TONG t WITH(UPDLOCK,HOLDLOCK) ON t.ma_hoa_don_tong=n.ma_hoa_don_tong
        WHERE i.luc_gan_tong IS NOT NULL AND d.luc_gan_tong IS NULL
          AND (t.ma_hoa_don_tong IS NULL OR t.luc_thanh_toan IS NOT NULL OR t.ma_qt_coc IS NOT NULL
               OR i.luc_gan_tong<t.luc_lap)
    ) THROW 56604,N''Gắn chặng cần tổng đúng nguồn, còn mở và đã lập.'',1;
END;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_TongBaoVeNguon ON dbo.HOA_DON_TONG AFTER UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM deleted t
        LEFT JOIN inserted i ON i.ma_hoa_don_tong=t.ma_hoa_don_tong
        WHERE (i.ma_hoa_don_tong IS NULL OR ISNULL(i.ma_don_rieng,-1)<>ISNULL(t.ma_don_rieng,-1)
               OR ISNULL(i.ma_luot_chung,-1)<>ISNULL(t.ma_luot_chung,-1) OR i.luc_lap<>t.luc_lap)
          AND (t.ma_qt_coc IS NOT NULL OR t.luc_thanh_toan IS NOT NULL
            OR EXISTS(SELECT 1 FROM dbo.KHOAN_THU k WITH(UPDLOCK,HOLDLOCK) WHERE k.ma_hoa_don_tong=t.ma_hoa_don_tong)
            OR EXISTS(
                SELECT 1 FROM dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK)
                WHERE (d.ma_don=t.ma_don_rieng OR d.ma_luot=t.ma_luot_chung)
                  AND (EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c WITH(UPDLOCK,HOLDLOCK) WHERE c.ma_don=d.ma_don AND c.luc_gan_tong IS NOT NULL)
                       OR EXISTS(SELECT 1 FROM dbo.KHOAN_COC k WITH(UPDLOCK,HOLDLOCK) WHERE k.ma_don=d.ma_don AND k.da_dung_vao_tong=1))))
    ) THROW 56604,N''Không sửa hoặc xóa nguồn tổng đã có chặng/cọc/chứng từ.'',1;
END;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_DonBaoVeLuotHoaDon ON dbo.DON_DAT_PHONG AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(ma_luot) RETURN;
    IF EXISTS (
        SELECT 1 FROM inserted i JOIN deleted d ON d.ma_don=i.ma_don
        WHERE i.ma_luot<>d.ma_luot
          AND (EXISTS(SELECT 1 FROM dbo.HOA_DON_TONG t WITH(UPDLOCK,HOLDLOCK) WHERE t.ma_don_rieng=i.ma_don)
           OR EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c WITH(UPDLOCK,HOLDLOCK) WHERE c.ma_don=i.ma_don AND c.luc_gan_tong IS NOT NULL)
           OR EXISTS(SELECT 1 FROM dbo.KHOAN_COC k WITH(UPDLOCK,HOLDLOCK) WHERE k.ma_don=i.ma_don AND k.da_dung_vao_tong=1))
    ) THROW 56604,N''Giữ lượt của đơn đã có chứng từ.'',1;
END;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_KhoaCheDoLuot ON dbo.LUOT_LUU_TRU AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM deleted d JOIN inserted i ON i.ma_luot=d.ma_luot
              WHERE d.che_do_thanh_toan IS NOT NULL AND ISNULL(i.che_do_thanh_toan,'''')<>d.che_do_thanh_toan)
        THROW 56719,N''Giữ chế độ thanh toán đã chọn khi mở lượt.'',1;
END;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_TongDungCheDo ON dbo.HOA_DON_TONG AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(
        SELECT 1
        FROM inserted t LEFT JOIN dbo.DON_DAT_PHONG d ON d.ma_don=t.ma_don_rieng
        JOIN dbo.LUOT_LUU_TRU l WITH(HOLDLOCK) ON l.ma_luot=COALESCE(t.ma_luot_chung,d.ma_luot)
        WHERE ISNULL(l.che_do_thanh_toan,'''')<>CASE WHEN t.ma_don_rieng IS NULL THEN ''CHUNG'' ELSE ''RIENG'' END
    ) THROW 56720,N''Nguồn tổng phải khớp chế độ của lượt.'',1;
END;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_CocMotLan ON dbo.KHOAN_COC AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(
        SELECT ma_coc,ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan,
               da_dung_vao_tong,ma_qt_dong_don,luc_qt_dong_don,ma_nv_qt_dong_don,tien_hoan_dong_don,ma_chung_tu_hoan_dong_don
        FROM deleted WHERE da_dung_vao_tong=1 OR ma_qt_dong_don IS NOT NULL
        EXCEPT
        SELECT ma_coc,ma_don,ma_giao_dich_coc,so_tien_nhan,phuong_thuc,luc_nhan,ma_nv_nhan,
               da_dung_vao_tong,ma_qt_dong_don,luc_qt_dong_don,ma_nv_qt_dong_don,tien_hoan_dong_don,ma_chung_tu_hoan_dong_don
        FROM inserted
    ) THROW 56716,N''Cọc đã quyết toán được giữ nguyên.'',1;
    IF EXISTS(
        SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.ma_coc=i.ma_coc
        LEFT JOIN dbo.v_TongTheoDon n WITH(UPDLOCK,HOLDLOCK) ON n.ma_don=i.ma_don
        LEFT JOIN dbo.HOA_DON_TONG t WITH(UPDLOCK,HOLDLOCK) ON t.ma_hoa_don_tong=n.ma_hoa_don_tong
        WHERE i.da_dung_vao_tong=1 AND ISNULL(d.da_dung_vao_tong,0)=0
          AND (t.ma_hoa_don_tong IS NULL OR t.ma_qt_coc IS NOT NULL OR t.luc_thanh_toan IS NOT NULL
               OR NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c WITH(HOLDLOCK)
                   WHERE c.ma_don=i.ma_don AND c.luc_gan_tong IS NOT NULL AND c.luc_chot IS NOT NULL))
    ) THROW 56717,N''Chỉ đánh dấu cọc của đơn có chặng chốt trong tổng đúng nguồn chưa quyết toán.'',1;
END;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_KhoaKetQuaCoc ON dbo.HOA_DON_TONG AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(
        SELECT ma_hoa_don_tong,ma_qt_coc,luc_qt_coc,ma_nv_qt_coc,tien_hoan_coc,phi_tra_som_le,nguoi_nhan_hoan_coc,ma_chung_tu_hoan_coc
        FROM deleted WHERE ma_qt_coc IS NOT NULL
        EXCEPT
        SELECT ma_hoa_don_tong,ma_qt_coc,luc_qt_coc,ma_nv_qt_coc,tien_hoan_coc,phi_tra_som_le,nguoi_nhan_hoan_coc,ma_chung_tu_hoan_coc
        FROM inserted
    ) THROW 56718,N''Giữ kết quả cọc đã chốt trên tổng.'',1;
    IF EXISTS(
        SELECT 1 FROM inserted i JOIN deleted d ON d.ma_hoa_don_tong=i.ma_hoa_don_tong
        OUTER APPLY(SELECT SUM(CONVERT(decimal(38,0),k.so_tien_nhan)) AS tien
                    FROM dbo.v_CocThuocTong k WITH(UPDLOCK,HOLDLOCK) WHERE k.ma_tong_da_dung=i.ma_hoa_don_tong) p
        WHERE i.ma_qt_coc IS NOT NULL AND d.ma_qt_coc IS NULL
          AND (p.tien IS NULL OR i.phi_tra_som_le>p.tien-i.tien_hoan_coc)
    ) THROW 56721,N''Kết quả cọc phải khớp nguồn cọc đã ghi trên tổng.'',1;
END;');

EXEC(N'CREATE VIEW dbo.v_KhoanThuChungTu AS
SELECT k.ma_khoan_thu,k.ma_giao_dich_thu,k.loai_thu,k.so_tien_thu,k.luc_thu,k.ma_nv_thu,k.ma_thu_goc,
       COALESCE(k.ma_hoa_don_tong,g.ma_hoa_don_tong) AS ma_hoa_don_tong,
       COALESCE(k.phuong_thuc,g.phuong_thuc) AS phuong_thuc,
       COALESCE(k.ten_ben_tra,g.ten_ben_tra) AS ten_ben_tra
FROM dbo.KHOAN_THU k
LEFT JOIN dbo.KHOAN_THU g ON g.ma_khoan_thu=k.ma_thu_goc;');

EXEC(N'CREATE TRIGGER dbo.tr_VD25_ThuGocBaoVeHoan ON dbo.KHOAN_THU AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.KHOAN_THU g WITH (UPDLOCK,HOLDLOCK) ON g.ma_khoan_thu=i.ma_thu_goc
              WHERE g.loai_thu<>''TRA_TRUOC'')
        THROW 56810,N''Hoàn trả trước phải lấy phương thức từ khoản trả trước gốc.'',1;
    IF EXISTS(
        SELECT 1 FROM deleted d JOIN inserted i ON i.ma_khoan_thu=d.ma_khoan_thu
        WHERE (i.loai_thu<>d.loai_thu OR ISNULL(i.ma_hoa_don_tong,-1)<>ISNULL(d.ma_hoa_don_tong,-1)
               OR ISNULL(i.phuong_thuc,'''')<>ISNULL(d.phuong_thuc,'''') OR ISNULL(i.ten_ben_tra,N'''')<>ISNULL(d.ten_ben_tra,N'''')
               OR i.so_tien_thu<>d.so_tien_thu)
          AND EXISTS(SELECT 1 FROM dbo.KHOAN_THU r WITH(UPDLOCK,HOLDLOCK) WHERE r.ma_thu_goc=d.ma_khoan_thu)
    ) THROW 56811,N''Giữ nội dung khoản gốc đã có chứng từ hoàn.'',1;
END;');
```

## Use Case

| Mã | Tác nhân | Nội dung |
|---|---|---|
| UC01 | Khách hàng | Tìm phòng theo ngày và hạng. Xem giá cơ sở, số đêm lễ, phụ thu dịch vụ và tổng dự kiến trước khi xác nhận. |
| UC02 | Khách hàng | Gửi một hoặc nhiều đơn trong cùng lượt, mỗi đơn có mã và trạng thái chờ xếp riêng |
| UC03 | Khách hàng | Xem yêu cầu và lịch sử đặt của mình |
| UC04 | Khách hàng | Hủy yêu cầu hoặc đơn đủ điều kiện, giải phóng lịch nếu đã xếp |
| UC05 | Lễ tân | Xem hàng chờ, chọn phòng đúng hạng và giữ phòng tạm cho cả kỳ trong 30 phút |
| UC06 | Lễ tân | Kiểm lại đúng lượt giữ, sự đồng ý và mức cọc đã báo. Xác nhận giá phòng và 200.000 ₫ mỗi đêm lễ đã báo, giữ giờ nhận đã thông báo. |
| UC07 | Lễ tân | Lễ tân kiểm giấy tờ, xác nhận đơn còn hiệu lực và phòng sẵn sàng, sau đó nhận trực tiếp và mở chặng. Nếu nhận trong khung tính phí muộn, ghi một phát sinh theo BR26. |
| UC08 | Lễ tân | Chuyển phòng trong cùng đơn. Theo đêm mở chặng mới; theo gói giữ chặng tính tiền và lưu bàn giao. |
| UC09 | Lễ tân | Lễ tân chốt phát sinh, đóng chặng cuối, ghi trả phòng thực tế và giao việc dọn. Chỉ lượt đã chốt CHUNG được hoàn tất bàn giao trước khi tất toán. Với RIENG, thu ngân hoàn tiền dư hoặc thu đủ để đưa số dư tổng riêng về 0 trước hoặc trong cùng giao dịch bàn giao. |
| UC10 | Nhân viên khách sạn | Nhận và hoàn thành công việc dọn phòng theo phân quyền |
| UC11 | Nhân viên khách sạn | Ghi sự cố, cập nhật việc bảo trì và thời hạn chặn lịch theo phương án xử lý |
| UC12 | Nhân viên khách sạn | Ngừng trong bản 30 bảng. Nghiệp vụ nhập, xuất và đối soát vật tư nằm ngoài phạm vi. |
| UC13 | Nhân viên khách sạn | Nhân viên ghi dịch vụ, đồ ăn và thức uống vào đúng chặng tại lúc sử dụng. Xác nhận phát sinh chịu phí, ghi riêng dịch vụ tặng hoặc quyền lợi gói không tính phí. |
| UC14 | Thu ngân | Xem dòng chi tiết và điều chỉnh của chặng có đầu hóa đơn, số chứng từ ngoài nếu có và số dư tại tổng. |
| UC15 | Thu ngân | Thu ngân kiểm chế độ thanh toán của lượt. Chỉ nhận trả trước ở chế độ RIENG và gắn vào tổng nháp của đúng đơn. Ghi thu khi tất toán và hoàn khoản trả trước dư về người nộp, theo chứng từ gốc. |
| UC16 | Thu ngân | Tổng CHUNG gom các đơn cùng lượt, tổng RIÊNG chỉ nhận chặng thuộc đúng đơn. Xem kết quả cọc gộp, thu/hoàn trả trước và số dư. |
| UC17 | Quản lý | Quản lý giá cơ sở trên hạng, phòng, lịch lễ và danh mục dịch vụ. Giá đã chốt của đơn cũ được giữ. |
| UC18 | Quản lý | Gán một mã vai trò cố định cho nhân viên. Quyền thao tác được kiểm theo phiên đăng nhập; lưu kiểm toán đổi vai trò. |
| UC19 | Quản lý | Quản lý xem công suất, doanh thu thực thu theo ngày nhận, tiền hoàn theo ngày hoàn và dịch vụ đã sử dụng. |
| UC20 | Quản lý | Tra cứu nhật ký đổi trạng thái, chốt hóa đơn và thu tiền |
| UC21 | Khách hàng | Khách chọn hoặc xác nhận đúng một phòng đích mỗi lần yêu cầu đổi, có thể yêu cầu đổi ngày hoặc hạng. Lần chưa chọn đích ở trạng thái chờ. |
| UC22 | Thu ngân | Ghi cọc theo đơn. Quyết toán một lần ở tổng CHUNG/RIÊNG phù hợp hoặc xử lý cọc gốc khi khách hủy/no-show. |
| UC23 | Lễ tân | Lễ tân nhận khách đến muộn trực tiếp theo BR26. Từ đúng 02:00 hôm sau, xử lý đơn chưa nhận theo no-show, giải phóng lịch và xử lý cọc. |
| UC24 | Lễ tân | Lễ tân ghi một đích khách đã chọn sau khi tư vấn, lưu phản hồi và kết quả. Kiểm lại tình trạng phòng trước khi áp dụng. Khách có thể thử phương án khác bằng lần mới. |
| UC25 | Lễ tân/Thu ngân | Gia hạn hoặc trả sớm theo dòng chứng từ. Khi quyết toán, ưu tiên cấn nhóm cọc của đơn thực sự trả sớm kỳ lễ, ghi phần dư nhóm đó thành phí và chỉ hoàn dư của nhóm đủ điều kiện theo BR31. Gói giữ giá đã chốt. |
| UC26 | Quản lý | Quản lý ghi tối đa một quyết định chính thức trên mỗi sự cố. Một quyết định chung có thể ảnh hưởng nhiều đơn. Mỗi lần đổi và mỗi hỗ trợ được ghi riêng, có căn cứ và người duyệt. |
| UC27 | Quản lý | Duyệt điều chỉnh có căn cứ trên chặng đã lập hóa đơn. Bảo toàn số chứng từ và thông tin đã chốt. |
| UC28 | Khách hàng | Gửi phản hồi sau trả phòng theo lượt hoặc đơn liên quan |
| UC29 | Quản lý | Tiếp nhận phản hồi sau trả phòng và lưu kết quả xử lý |

## Quy tắc nghiệp vụ

| Mã | Nội dung | TV |
|---|---|---|
| BR01 | Ngày đi phải sau ngày đến. Lịch đêm dùng khoảng nửa mở, ngày đi có thể bằng ngày đến của lượt sau. | TV1–2 |
| BR02 | Yêu cầu chờ xếp phòng chưa giữ chỗ. Lượt giữ tạm chặn phòng cho kỳ đã chọn đến hạn 30 phút, tới khi hủy hoặc tới khi chuyển thành lịch đặt chính thức. Từ thời điểm hết hạn, lượt giữ không còn chặn lịch. | TV1–2 |
| BR03 | Khi giữ hoặc xác nhận, phòng phải phù hợp với hạng đã được khách chấp nhận và còn chỗ cho toàn kỳ. Khi xác nhận phải kiểm tra lại lịch và chuyển chính lượt giữ của đơn thành lịch đặt trong cùng giao dịch. | TV2 |
| BR04 | Mọi thao tác làm đổi lịch phòng dùng cùng cơ chế giao dịch. Hai phiên tranh cùng phòng và kỳ chỉ một phiên giữ thành công. Một đơn có tối đa một lượt giữ còn hiệu lực, kể cả khi hai phiên chọn hai phòng khác nhau. Trong hàng chờ, lễ tân có thể ưu tiên đơn ở lâu hơn trước khi giữ phòng và báo kết quả cho khách. | TV2–3 |
| BR05 | Chỉ nhận phòng trực tiếp cho đơn đã xác nhận còn hiệu lực, đúng thời gian, phòng sẵn sàng và đáp ứng điều kiện nhận. | TV2–3 |
| BR06 | Mỗi đơn có tối đa một chặng đang mở. Chặng nối tiếp thuộc cùng đơn và có thời điểm bàn giao hợp lệ. Các đơn khác nhau trong cùng lượt có thể có chặng đang mở đồng thời. | TV2 |
| BR07 | Giữ nguyên đơn và cọc khi chuyển phòng. Theo đêm đổi chặng; theo gói giữ chặng tính tiền. Bàn giao và giao dọn cùng giao dịch. Thất bại giữ lịch và chứng từ cũ. | TV2–4 |
| BR08 | Mỗi đêm chỉ tính cho một chặng trong cùng đơn. Giờ chuyển phòng từ 08:00 đến trước 14:00 giờ Việt Nam; đêm ngày chuyển tính cho phòng mới với đơn theo đêm. Hai đơn độc lập có thể tính cùng một đêm. | TV2–4 |
| BR09 | Giá cơ sở hiện hành ở HANG_PHONG. Báo và chốt giá phòng, số đêm lễ, phụ thu trước khi lập hóa đơn. Giá dịch vụ áp dụng là giá đã chốt của giao dịch. | TV3–5 |
| BR10 | Trả phòng hoặc chuyển phòng tạo công việc dọn phòng cũ. Phòng phải hoàn thành dọn và không bị bảo trì để nhận khách tiếp theo. | TV2–3 |
| BR11 | Bảo trì chặn phòng trong khoảng hiệu lực. Bảo trì thông thường trùng lượt giữ, lịch đã xác nhận hoặc chặng đang sử dụng phải báo lễ tân xử lý trước khi chặn. Với sự cố làm phòng không an toàn hoặc không thể giao ngay, người được cấp quyền có thể ghi chặn khẩn cấp kèm mã sự cố, lý do, người ghi và thời điểm. Sau khi chặn, báo lễ tân xử lý các đơn bị ảnh hưởng. | TV2–3–5 |
| BR12 | Ngừng trong bản 30 bảng. Chứng từ kho, tồn kho và xuất nhập vật tư nằm ngoài phạm vi. | TV3 |
| BR13 | Chỉ phát sinh dịch vụ đánh dấu tính phí và đã xác nhận được đưa lên hóa đơn. Dịch vụ tặng và quyền lợi đã bao gồm ghi nhận ở chặng với cờ không tính phí. | TV3–4 |
| BR14 | Dịch vụ có tính phí gắn với chặng theo nguồn. Phụ thu lễ 200.000 ₫ mỗi đêm lễ có một nguồn xác nhận, ghi một lần; thử lại hoặc chuyển chặng cùng đơn không nhân đôi. Phí nhận muộn vẫn theo BR26. | TV3–4 |
| BR15 | Chặng có tối đa một đầu hóa đơn. Chỉ ghi dòng tiền hoặc điều chỉnh khi đã lập; không tháo đầu khi còn dòng hoặc đã phát hành/chốt. Giữ số chứng từ ngoài đã phát hành. | TV4 |
| BR16 | Chọn CHUNG/RIÊNG từ đầu và giữ chế độ. Chỉ RIÊNG nhận tiền trả trước. Thu/hoàn trả trước có chứng từ riêng và liên kết khoản gốc. Cấn cọc không phát sinh một khoản thu. | TV4 |
| BR17 | Tổng CHUNG theo lượt, tổng RIÊNG theo đơn. Một đơn có thể có nhiều chặng. Chỉ cộng chặng đã chốt và có thời điểm đã gắn; mã tổng suy theo nguồn RIÊNG/CHUNG, trừ kết quả cấn cọc tại tổng; không chuyển nợ sang đơn khác. | TV4–5 |
| BR18 | Khách chỉ đọc, yêu cầu đổi hoặc hủy đơn của mình trước khi nhận phòng. Khi đóng đơn, áp dụng chính sách cọc tương ứng và giải phóng lịch hoặc lượt giữ còn lại. Khách đã nhận phòng đi theo luồng trả sớm. | TV1–2–4 |
| BR19 | Nhân viên có một mã vai trò từ miền cố định. Xác định quyền và danh tính theo phiên đăng nhập, ghi audit thay đổi nhạy cảm và đổi vai trò. | TV3–5 |
| BR20 | Truy vấn tìm phòng tính từ lịch đặt, lượt giữ chưa hết hạn và lịch bảo trì trong SQL Server. Sau khi ghi và commit thay đổi ảnh hưởng lịch hoặc khi một lượt giữ hết hạn, lần tìm phòng tiếp theo phản ánh trạng thái mới. | TV1–2–5 |
| BR21 | Lễ tân xác nhận ngay khi có xác nhận của khách và đạt mức cọc đã báo theo chính sách. Đơn miễn cọc chỉ cần xác nhận của khách và kiểm tra lại lịch. Lưu ngày giờ nhận phòng được thông báo. | TV1–2–4 |
| BR22 | Giữ tỷ lệ hiện hành của bản trước: kỳ thường 30% khi không miễn. Với kỳ lễ, dùng mức cọc đã được duyệt khi giữ. Cơ sở có gồm phụ thu lễ và đề xuất 500.000 ₫/20% còn chờ xác nhận. | TV2–4–5 |
| BR23 | Mỗi cọc gốc quyết toán một lần. CHUNG ghi cấn, phí nếu có và hoàn gộp trên tổng, dùng một người nhận đã thống nhất, không chia số tiền theo từng cọc/đơn. RIENG chỉ dùng nguồn của đúng đơn. Xác định thứ tự cấn và hoàn theo BR31. Hủy và no-show đối soát cọc gốc theo luồng riêng. Cấn không tạo khoản thu mới. | TV4-5 |
| BR24 | Ngày thường, hoàn đủ cọc nếu hủy trước ít nhất 48 giờ, hoàn nửa nếu còn từ 24 đến dưới 48 giờ và giữ toàn bộ nếu còn dưới 24 giờ. Yêu cầu đổi lịch phải trước check-in ít nhất 24 giờ và khách xác nhận lại. | TV1–2–4 |
| BR25 | Ngày lễ, khách chỉ được hỗ trợ đổi phòng theo nhu cầu nếu còn phòng phù hợp và khách xác nhận lại. Nếu khách chủ động hủy hoặc quyết định không đến, giữ toàn bộ cọc. Trường hợp lỗi khách sạn áp dụng BR29. | TV1–2–4 |
| BR26 | Dùng giờ Việt Nam theo ngày đến. Nhận trực tiếp trước 18:00 không có phí đến muộn. Nếu thực sự nhận từ 18:00 đến trước 02:00 hôm sau, ghi đúng một phát sinh phí của lần nhận đầu, dùng mã nghiệp vụ NHAN_PHONG_MUON và giá dịch vụ đã cấu hình tại lúc phát sinh. Từ đúng 02:00 đơn chưa nhận chuyển no-show, giải phóng lịch, xử lý cọc theo chính sách và không ghi phí muộn. Mức phí chưa được chốt; cấu hình trước khi bật. | TV2–4 |
| BR27 | Ngừng trong bản 30 bảng. Không nhận phòng từ xa. | TV2–4 |
| BR28 | Cọc đến khi lượt giữ đã hết hạn không làm sống lại lượt giữ. Kiểm tra lại và tạo giữ mới hợp lệ nếu có phòng. Nếu phòng cũ đã hết, lưu đúng một đích khách chọn cho mỗi lần đề xuất hoặc ghi hoàn khoản đã nhận. Mỗi giao dịch hoàn cần căn cứ và tham chiếu khoản cọc gốc. | TV2–4 |
| BR29 | Khi khách sạn không giao được phòng hoặc khách báo sự cố cần chuyển khi đang ở, ưu tiên phòng cùng hạng, khách xác nhận đúng đích. Khi hết phòng cùng hạng, có thể nâng hạng nếu khách đồng ý, giữ giá đêm đã chốt hoặc giá gói. Thứ tự Standard < Deluxe < Luxury, độc lập với giá theo ngày. Nếu khách sạn không giao được phòng đã đặt và không có phương án được chấp nhận, hoàn toàn bộ cọc theo căn cứ sự cố và kết quả xử lý. Quản lý duyệt hỗ trợ theo từng hồ sơ; dịch vụ tặng được ghi không tính phí. | TV2–4–5 |
| BR30 | Đơn theo đêm có thể gia hạn sau khi kiểm tra khả dụng. Kỳ gia hạn phải bắt đầu đúng ngày kết thúc chặng hiện tại. Nếu bắt đầu sau ngày đó, xử lý như kỳ ở mới với lượt và đơn riêng. Kỳ gia hạn có chặng tính tiền và hóa đơn riêng, kể cả khi tiếp tục ở cùng phòng. Khách đang ở theo gói muốn ở thêm, dù chọn giá theo đêm hay mua tiếp gói, đặt lượt lưu trú mới với đơn và xác nhận riêng. Giữ nguyên kỳ đã đặt nếu gia hạn hoặc đặt mới không thành công. | TV1–4 |
| BR31 | Dựa vào loại kỳ đã chốt của đơn, không tra lại lịch lễ khi quyết toán. Dùng cọc của các đơn thực sự trả sớm kỳ lễ trước để cấn số phải thu trước phí; ghi phần dư của riêng nhóm này thành phí trả sớm một lần trước khi chốt cấn. Dùng phần cọc đủ điều kiện hoàn để cấn công nợ còn lại rồi hoàn dư của phần đó. Đơn kỳ lễ trả đúng hạn vẫn thuộc nhóm đủ điều kiện hoàn khi quyết toán. Hủy và no-show theo luồng riêng. Với hai nhóm cọc 1 triệu đồng và công nợ 1,5 triệu đồng, CHUNG cấn 1,5 triệu đồng, hoàn 500.000 đồng, phí bằng 0. Phí trả sớm tách khỏi phụ thu đêm lễ và phí đến muộn. Gói giữ giá đã chốt. | TV2-4 |
| BR32 | Bàn giao và giao dọn trong một giao dịch. CHUNG có thể bàn giao từng đơn trước quyết toán tổng; RIÊNG làm đủ đối soát và thu/hoàn trước hoặc trong giao dịch bàn giao. | TV2–3–4 |
| BR33 | Điều chỉnh có lý do và duyệt theo quyền, dẫn về chặng đã lập hóa đơn. Hóa đơn gốc và số chứng từ đã chốt được giữ. | TV3–4–5 |
| BR34 | Một lượt có thể nhóm nhiều đơn cùng khách với các kỳ chồng hoặc nối tiếp trong cùng đợt lưu trú. Mỗi đơn giữ lịch, cọc, trạng thái và các chặng riêng. Khi một đơn bị hủy hoặc no-show, các đơn khác tiếp tục theo lịch riêng. | TV1–2–4 |
| BR35 | Đơn đã xác nhận chặn lịch cho kỳ đặt. Phòng bắt đầu sử dụng từ khi nhận trực tiếp và kết thúc khi chuyển hoặc trả. Kiểm phòng đang dùng, đã dọn và không bị bảo trì trước khi giao. | TV2–3 |
| BR36 | Vận hành ghi sự cố. Lễ tân liên hệ khách và ghi đích đã chọn, phản hồi, kết quả trong DOI_PHONG khi cần đổi. Quản lý lưu tối đa một quyết định chính thức trên sự cố, có thể áp dụng cho nhiều đơn. Hồ sơ bồi thường lưu nguồn và người duyệt riêng. Ghi kiểm toán người thực hiện. | TV2–3–5 |
| BR37 | Đổi phòng theo yêu cầu của khách mua gói chỉ áp dụng cho phòng cùng hạng hoặc thấp hơn. Nâng hạng do lỗi khách sạn thực hiện theo BR29. Khi đổi phòng trong cùng kỳ gói, giữ nguyên chặng tính tiền, giá gói, dịch vụ đi kèm và hóa đơn. Phần vận hành phòng ghi phòng cũ, phòng mới và thời điểm bàn giao để xác định lịch còn lại và việc dọn. Nếu phát sinh sự cố, lập thêm phiếu sự cố. | TV2–5 |
| BR38 | Thay đổi giá cơ sở hoặc lịch lễ chỉ tác động báo giá sau đó. Xác nhận đã khóa giữ giá và số đêm lễ đã báo. | TV1–2–4–5 |
| BR39 | Sau trả thực tế, khách gửi phản hồi theo lượt hoặc theo đơn nếu xác định được. Quản lý tiếp nhận và lưu kết quả. Hồ sơ bồi thường có một căn cứ chính; chỉ nhập đơn trực tiếp khi căn cứ chưa xác định đơn và đơn thuộc đúng lượt nếu nguồn là phản hồi cấp lượt. Bồi thường sau quyết toán truy qua hồ sơ duyệt và điều chỉnh. | TV1–4–5 |
| BR40 | Tiền phòng kỳ theo đêm dùng giá cơ sở đã báo, cộng 200.000 ₫ cho mỗi đêm lễ theo lịch nửa mở. Phụ thu là dòng dịch vụ riêng và không cộng vào đơn giá phòng. Điều kiện quà khi số đêm lễ và thường bằng nhau được giữ; phần cơ sở tính cọc theo BR22. | TV1–5 |
| BR41 | Quản lý chỉ được đổi hạng phòng khi phòng trống, không có khách đang sử dụng, lượt giữ còn hiệu lực, đơn đặt trước chưa nhận phòng hoặc lịch bảo trì đang chặn hay đã được lên lịch. Thao tác kiểm tra và cập nhật dùng chung khóa phòng với lễ tân và vận hành. Ghi nhật ký đổi hạng. | TV2–3–5 |

## Rà 3NF theo khóa và phụ thuộc hàm

Bảng dưới tách khóa ứng viên toàn bảng khỏi UNIQUE có điều kiện. Dấu → mô tả FD nghiệp vụ đã đối chiếu với các cột thực. Khi nguồn là một snapshot của sự kiện, giá trị hiện hành ở danh mục có thể đổi mà không làm đổi snapshot. Kiểm thử SQL kiểm thực thi ràng buộc, không tự chứng minh mọi giả định nghiệp vụ.

| Bảng | Khóa ứng viên toàn bảng | FD chính và phạm vi |
| --- | --- | --- |
| DICH_VU | ma_dich_vu | Khóa → tên, đơn vị, giá và trạng thái hiện hành. ma_nghiep_vu chỉ duy nhất khi được gán. |
| HANG_PHONG | ma_hang | Khóa → tên, mô tả, trạng thái và giá cơ sở. PHONG không chép giá theo hạng. |
| GOI_LUU_TRU | ma_goi | Khóa → hạng, tên, phiên bản, số đêm và giá gói. DDL chưa công bố khóa tự nhiên theo tên/phiên bản. |
| CHI_TIET_GOI | (ma_goi, ma_dich_vu) | Cặp khóa → định lượng dịch vụ trong gói; mỗi thành phần không đủ. |
| KHACH_HANG | ma_khach; so_dien_thoai | Mỗi khóa → thông tin liên hệ và hồ sơ. Email, giấy tờ, login là UNIQUE lọc. |
| LUOT_LUU_TRU | ma_luot | Khóa → khách và chế độ đã chọn; không chép tên khách. |
| NHAN_VIEN | ma_nhan_vien | Khóa → họ tên, login, trạng thái, mã vai trò. Login duy nhất khi có; tên/quyền vai trò do cơ chế quyền quản lý. |
| HOA_DON_TONG | ma_hoa_don_tong | Khóa → nguồn XOR, mốc và chứng từ. Lượt CHUNG, đơn RIÊNG và mã giao dịch là khóa theo nhánh. Lưu khoản hoàn và phí đã ghi; tiền cấn suy từ cọc đánh dấu trừ hoàn, công nợ tính khi đọc. |
| KHOAN_THU | ma_khoan_thu; ma_giao_dich_thu | Khóa → sự kiện tiền và nguồn. Nhánh hoàn chỉ giữ ma_thu_goc, không chép phương thức, người nộp và tổng từ gốc. |
| LICH_NGAY_LE | ngay_le | Khóa → dịp, căn cứ và xác nhận ngày lễ. |
| NHAT_KY_KIEM_TOAN | ma_nhat_ky | Khóa → tác vụ, danh tính và dữ liệu trước/sau ở thời điểm ghi. Đây là lịch sử. |
| PHONG | ma_phong; so_phong | Mỗi khóa → hạng và trạng thái vận hành của phòng. |
| DON_DAT_PHONG | ma_don | Khóa → lượt, lịch, trạng thái và chính sách áp dụng. UNIQUE (ma_luot,ma_don) là siêu khóa để tham chiếu, không là khóa tối tiểu. |
| CHANG_LUU_TRU | ma_chang | Khóa → đơn, phòng, thời gian ở, đầu hóa đơn và thời điểm gắn. Tổng suy qua đơn/lượt chỉ khi đã gắn. Mã chứng từ ngoài và đơn có chặng đang ở là duy nhất ở tập lọc tương ứng. |
| KHOAN_COC | ma_coc; ma_giao_dich_coc | Khóa → lần nhận cọc và kết quả đóng đơn hoặc dấu dùng cọc. Tổng chứng từ được suy; không sao tiền cấn/hoàn gộp hay người nhận xuống cọc. Mã đóng/hoàn trực tiếp chỉ duy nhất khi có. |
| LUOT_GIU_PHONG | ma_giu | Khóa → kỳ giữ, phòng, giá/cọc đã báo, mốc và kết quả. Mã đơn chỉ duy nhất với lượt giữ đã xác nhận, vẫn có nhiều lượt giữ lịch sử. |
| SU_CO_PHONG | ma_su_co | Khóa → nội dung sự cố, phòng và quyết định chính thức. Một quyết định có thể liên quan nhiều đơn. |
| PHAN_HOI | ma_phan_hoi | Khóa → nguồn XOR, nội dung và mốc xử lý; trạng thái xử lý suy từ mốc. |
| VAN_HANH_PHONG | ma_phieu_vh | Khóa → dữ kiện vận hành. Cặp (ma_chang,lan_ban_giao) và ma_phieu_ban_giao duy nhất ở các nhánh được lọc. |
| PHAT_SINH_CHANG | ma_phat_sinh | Khóa → lần sử dụng, giá/số lượng và xác nhận. Nguồn xác nhận phụ thu lễ là UNIQUE lọc. Không dùng giá hiện hành để thay giá đã áp dụng. |
| XAC_NHAN_DON | ma_xac_nhan | Khóa → mốc, nguồn XOR và điều khoản đã chốt; nguồn giữ và nguồn đổi là UNIQUE từng nhánh. Cặp đơn suy ra + số lần chỉ là quy tắc nghiệp vụ liên bảng, không là khóa cột thực. |
| CHI_TIET_HOA_DON_PHONG | ma_dong_hd | Khóa → chặng, nội dung, số lượng, giá chứng từ. Nguồn phát sinh, nguồn gói và chặng của dòng tiền theo đêm duy nhất theo nhánh. |
| BOI_THUONG_SU_CO | ma_boi_thuong | Khóa → căn cứ chính, hỗ trợ và duyệt. Voucher chỉ duy nhất khi đã ghi. |
| DIEU_CHINH_HOA_DON | ma_dieu_chinh | Khóa → bút toán, chặng, lý do và duyệt; một chặng có thể có nhiều điều chỉnh. |
| DOI_PHONG | ma_doi_phong | Khóa → lần đề xuất, một đích, phản hồi, mốc và kết quả. Một đơn có nhiều lần đổi. |

### Toàn vẹn khi suy hóa đơn tổng

`v_TongTheoDon` dùng hai nhánh loại trừ nhau. Chế độ của lượt không đổi sau khi chọn. Mỗi nhánh có UNIQUE lọc trên tổng nên một đơn suy tối đa một đích. `CHANG_LUU_TRU` chỉ lưu `luc_gan_tong`; `KHOAN_COC` chỉ lưu `da_dung_vao_tong`. Chặng nháp chưa đánh dấu có thể có đầu hóa đơn nhưng chưa thuộc tổng. `v_ChangThuocTong`, `v_CocThuocTong` và `v_KhoanThuChungTu` dựng lại đích/phương thức khi đọc.

Các FK thân chặng, đơn, lượt, tổng và khoản thu gốc được giữ ở các quan hệ thực. Hai FK đích trùng đã bỏ; SQL Server không hỗ trợ FK tới view dẫn xuất. Trigger tại cả đầu nguồn và hướng ghi dấu kiểm tồn tại và dùng khóa trong giao dịch để bảo vệ phụ thuộc này. Sau khi gắn, không xóa/đổi nguồn tổng, không chuyển lượt của đơn đã có chứng từ và không tháo dấu chặng/cọc. Tổng nháp trống có thể xóa. Các mã chứng từ ngoài, cấn gộp, chế độ CHUNG/RIÊNG và khoản gốc của lần hoàn vẫn bảo toàn. Khi chuyển dữ liệu cũ cần đối chiếu từng mã tổng cũ với đích suy trước khi bỏ cột; lịch sử lệch nguồn phải được xử lý riêng.

Chưa duyệt toàn bộ FD chỉ có trong đặc tả ngoài DDL, đặc biệt quy tắc duy nhất số lần xác nhận theo đơn và các snapshot bằng nhau ở nhánh xác nhận đầu. Cơ sở cọc lễ và thay đổi tỷ lệ vẫn chờ quyết định. Không dùng kết quả kiểm 3NF để tự suy các chính sách đó.

## Đối chiếu với các phiên trước

25 bảng kế thừa 27 bảng và giảm hai bảng. Lịch sử thiết kế 30 và bản gốc 39 vẫn có liên kết riêng trong mục lục thiết kế. Ở nhánh tài liệu, SQL dưới đây là DDL tham khảo để đối chiếu thực thể và khóa.
