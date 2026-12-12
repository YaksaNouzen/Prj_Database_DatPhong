-- TV5 · Quản lý · 3 view
-- Chạy sau hai file DDL trong database/schema/theo-tv.
--
--   1. v_TV5_KhachXemDonCuaToi   : VIEW PHÂN QUYỀN — khách chỉ thấy đơn của mình, không thấy cột nhạy cảm.
--   2. v_TV5_TienThucThuTheoNgay : báo cáo tiền vào / hoàn / ròng theo từng ngày (UC19, BR17).
--   3. v_TV5_SuDungVatTu         : báo cáo vật tư theo tháng: nhập, xuất dùng nội bộ, xuất bán (UC19).
--
-- Bản chất view: là một câu SELECT được đặt tên và lưu lại. View KHÔNG chứa dữ liệu riêng;
-- mỗi lần SELECT từ view, SQL Server chạy lại câu SELECT gốc trên các bảng thật.
-- View dùng để: (1) giấu bớt cột/hàng khi phân quyền, (2) đóng gói câu truy vấn hay dùng.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =====================================================================================
   1. View phân quyền cho khách hàng (BR18, tài liệu TV5 mục 4)

   ẨN CỘT: không trả so_giay_to, so_dien_thoai, email của khách, không trả mã nhân viên.
   ẨN HÀNG: WHERE kh.sql_login = USER_NAME() → mỗi khách chỉ thấy dòng của chính mình.
            USER_NAME() là tên người dùng CSDL của phiên đang chạy (ví dụ 'kh_minh').

   Cơ chế bảo mật "ownership chaining": view và các bảng cùng chủ sở hữu dbo. Khách chỉ được
   GRANT SELECT trên VIEW (không có quyền trên bảng). Khi khách đọc view, SQL Server chỉ kiểm tra
   quyền trên view, không kiểm tra lại quyền trên bảng bên dưới → khách đọc được qua view,
   nhưng SELECT thẳng KHACH_HANG thì bị từ chối.
   ===================================================================================== */
CREATE OR ALTER VIEW dbo.v_TV5_KhachXemDonCuaToi
AS
SELECT d.ma_don,
       d.ma_luot,
       h.ten_hang,
       p.so_phong                         AS so_phong_du_kien,
       d.ngay_den,
       d.ngay_di,
       DATEDIFF(day, d.ngay_den, d.ngay_di) AS so_dem,
       d.trang_thai,
       ISNULL(coc.tong_coc_da_nop, 0)     AS tong_coc_da_nop
FROM dbo.KHACH_HANG    AS kh
JOIN dbo.LUOT_LUU_TRU  AS l ON l.ma_khach = kh.ma_khach
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot  = l.ma_luot
JOIN dbo.HANG_PHONG    AS h ON h.ma_hang  = d.ma_hang
LEFT JOIN dbo.PHONG    AS p ON p.ma_phong = d.ma_phong_du_kien    -- đơn chưa xếp phòng vẫn hiện
OUTER APPLY (SELECT SUM(k.so_tien_nhan) AS tong_coc_da_nop
             FROM dbo.KHOAN_COC AS k WHERE k.ma_don = d.ma_don) AS coc
WHERE kh.sql_login = USER_NAME();
GO

/* =====================================================================================
   2. Tiền thực thu theo ngày
   UNION ALL gom 3 nguồn tiền thành 1 danh sách (ngày, loại, số tiền), rồi GROUP BY ngày.
   Quy tắc giống ufn_TV5_TienThucThu: cấn cọc, giữ cọc, phân bổ, voucher KHÔNG phải dòng tiền.
   ===================================================================================== */
CREATE OR ALTER VIEW dbo.v_TV5_TienThucThuTheoNgay
AS
WITH DongTien AS
(
    SELECT CONVERT(date, luc_nhan) AS ngay, so_tien_nhan AS tien_coc, CONVERT(decimal(19,0), 0) AS tien_thu, CONVERT(decimal(19,0), 0) AS tien_hoan
    FROM dbo.KHOAN_COC
    UNION ALL
    SELECT CONVERT(date, luc_thu), 0, so_tien_thu, 0
    FROM dbo.KHOAN_THU
    UNION ALL
    SELECT CONVERT(date, luc_xu_ly), 0, 0, so_tien
    FROM dbo.XU_LY_COC WHERE loai_xu_ly = 'HOAN'
)
SELECT ngay,
       SUM(tien_coc)                                  AS tien_coc,
       SUM(tien_thu)                                  AS tien_thu,
       SUM(tien_hoan)                                 AS tien_hoan,
       SUM(tien_coc) + SUM(tien_thu) - SUM(tien_hoan) AS tien_rong
FROM DongTien
GROUP BY ngay;
GO

/* =====================================================================================
   3. Mức sử dụng vật tư theo tháng (chỉ chứng từ ĐÃ GHI SỔ)
   - nhập          = tổng dòng chứng từ loại NHAP
   - xuất bán      = phần của dòng XUAT đã ghi thành phí cho khách (PHAT_SINH_CHANG tính phí, đã xác nhận)
   - xuất nội bộ   = phần xuất còn lại (dọn phòng, thay đồ…) — vẫn có chứng từ kho (BR13)
   ===================================================================================== */
CREATE OR ALTER VIEW dbo.v_TV5_SuDungVatTu
AS
SELECT vt.ma_vat_tu,
       vt.ten_vat_tu,
       vt.don_vi_tinh,
       DATEFROMPARTS(YEAR(ct.luc_ghi_so), MONTH(ct.luc_ghi_so), 1) AS thang,
       SUM(CASE WHEN ct.loai_chung_tu = 'NHAP' THEN dk.so_luong ELSE 0 END) AS so_luong_nhap,
       SUM(CASE WHEN ct.loai_chung_tu = 'XUAT' THEN ISNULL(ban.so_luong_ban, 0) ELSE 0 END) AS so_luong_xuat_ban,
       SUM(CASE WHEN ct.loai_chung_tu = 'XUAT' THEN dk.so_luong - ISNULL(ban.so_luong_ban, 0) ELSE 0 END) AS so_luong_xuat_noi_bo
FROM dbo.CHI_TIET_CHUNG_TU_KHO AS dk
JOIN dbo.CHUNG_TU_KHO AS ct ON ct.ma_chung_tu = dk.ma_chung_tu
JOIN dbo.VAT_TU       AS vt ON vt.ma_vat_tu   = dk.ma_vat_tu
OUTER APPLY (SELECT SUM(ps.so_luong) AS so_luong_ban
             FROM dbo.PHAT_SINH_CHANG AS ps
             WHERE ps.ma_dong_kho = dk.ma_dong_kho AND ps.tinh_phi = 1 AND ps.trang_thai = 'DA_XAC_NHAN') AS ban
WHERE ct.trang_thai = 'DA_GHI_SO'
GROUP BY vt.ma_vat_tu, vt.ten_vat_tu, vt.don_vi_tinh,
         DATEFROMPARTS(YEAR(ct.luc_ghi_so), MONTH(ct.luc_ghi_so), 1);
GO
