-- TV4 · View thu ngân (UC14, UC16, UC22, BR16, BR17, BR23)
-- Chạy sau database/functions/002_function_tv4.sql. Cài trước thủ tục TV4 vì usp_TV4_QuyetToan đọc v_TV4_ChungTuHoaDonTong.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- UC14 · Bảng kê từng hóa đơn phòng: tiền dòng, điều chỉnh đã duyệt, cọc đã cấn, tiền đã phân bổ và số còn phải thu.
CREATE OR ALTER VIEW dbo.v_TV4_BangKeHoaDonPhong
AS
SELECT h.ma_hoa_don_phong,
       h.trang_thai AS trang_thai_hoa_don,
       h.luc_lap,
       h.luc_chot,
       c.ma_chang,
       c.ma_don,
       d.ma_luot,
       p.so_phong,
       c.tu_dem,
       c.den_dem,
       s.tien_dong,
       s.dieu_chinh_duyet,
       s.tong_phai_thu,
       s.da_can_coc,
       s.da_phan_bo,
       s.con_phai_thu
FROM dbo.HOA_DON_PHONG AS h
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
JOIN dbo.PHONG AS p ON p.ma_phong = c.ma_phong
CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) AS s;
GO

-- UC22, BR23 · Đối soát từng khoản cọc: đã nhận, đã cấn, đã hoàn, đã giữ lại và còn chưa xử lý.
CREATE OR ALTER VIEW dbo.v_TV4_DoiSoatCoc
AS
SELECT k.ma_coc,
       k.ma_don,
       d.ma_luot,
       d.trang_thai AS trang_thai_don,
       k.ma_giao_dich_coc,
       k.luc_nhan,
       k.so_tien_nhan,
       CONVERT(decimal(19,0), COALESCE(x.da_can_tru, 0)) AS da_can_tru,
       CONVERT(decimal(19,0), COALESCE(x.da_hoan, 0))    AS da_hoan,
       CONVERT(decimal(19,0), COALESCE(x.da_giu_lai, 0)) AS da_giu_lai,
       CONVERT(decimal(19,0), k.so_tien_nhan - COALESCE(x.tong_xu_ly, 0)) AS con_chua_xu_ly
FROM dbo.KHOAN_COC AS k
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = k.ma_don
LEFT JOIN
(
    SELECT ma_coc,
           SUM(CASE WHEN loai_xu_ly = 'CAN_TRU' THEN so_tien ELSE 0 END) AS da_can_tru,
           SUM(CASE WHEN loai_xu_ly = 'HOAN'    THEN so_tien ELSE 0 END) AS da_hoan,
           SUM(CASE WHEN loai_xu_ly = 'GIU_LAI' THEN so_tien ELSE 0 END) AS da_giu_lai,
           SUM(so_tien) AS tong_xu_ly
    FROM dbo.XU_LY_COC
    GROUP BY ma_coc
) AS x ON x.ma_coc = k.ma_coc;
GO

-- UC16, BR17 · Chứng từ hóa đơn tổng theo từng hóa đơn phòng: cọc cấn, tiền trả trước đã phân bổ
-- và tiền thu thêm TRONG lần quyết toán đó. Tổng chứng từ lấy bằng GROUP BY ma_hoa_don_tong.
CREATE OR ALTER VIEW dbo.v_TV4_ChungTuHoaDonTong
AS
SELECT t.ma_hoa_don_tong,
       t.ma_giao_dich_thanh_toan,
       t.ma_luot,
       t.luc_thanh_toan,
       t.ma_nv_lap,
       ct.ma_hoa_don_phong,
       c.ma_don,
       ph.so_phong,
       s.tong_phai_thu,
       CONVERT(decimal(19,0), COALESCE(cc.coc_can, 0))  AS coc_can_lan_nay,
       CONVERT(decimal(19,0), COALESCE(pb.tra_truoc, 0)) AS tra_truoc_phan_bo_lan_nay,
       CONVERT(decimal(19,0), COALESCE(pb.thu_them, 0))  AS thu_them_lan_nay,
       s.con_phai_thu AS con_phai_thu_hien_tai
FROM dbo.HOA_DON_TONG AS t
JOIN dbo.CHI_TIET_HOA_DON_TONG AS ct ON ct.ma_hoa_don_tong = t.ma_hoa_don_tong
JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = ct.ma_hoa_don_phong
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
JOIN dbo.PHONG AS ph ON ph.ma_phong = c.ma_phong
CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) AS s
OUTER APPLY
(
    SELECT SUM(x.so_tien) AS coc_can
    FROM dbo.XU_LY_COC AS x
    WHERE x.ma_hoa_don_tong = ct.ma_hoa_don_tong
      AND x.ma_hoa_don_phong = ct.ma_hoa_don_phong
      AND x.loai_xu_ly = 'CAN_TRU'
) AS cc
OUTER APPLY
(
    SELECT SUM(CASE WHEN kt.loai_thu = 'TRA_TRUOC' THEN p.so_tien_phan_bo END) AS tra_truoc,
           SUM(CASE WHEN kt.loai_thu = 'THU_KHI_THANH_TOAN' THEN p.so_tien_phan_bo END) AS thu_them
    FROM dbo.PHAN_BO_THU AS p
    JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = p.ma_khoan_thu
    WHERE p.ma_hoa_don_tong = ct.ma_hoa_don_tong
      AND p.ma_hoa_don_phong = ct.ma_hoa_don_phong
) AS pb;
GO

-- View phục vụ phân quyền · Lượt còn nợ để thu ngân gọi nhắc khách.
-- Chỉ trả họ tên và số điện thoại đã che, không có email, số giấy tờ hay sql_login (ẩn cột);
-- chỉ trả lượt có hóa đơn đã chốt còn nợ (ẩn hàng). Thu ngân đọc khách qua view này, không đọc thẳng KHACH_HANG.
CREATE OR ALTER VIEW dbo.v_TV4_ThuNgan_CongNoKhach
AS
SELECT l.ma_luot,
       k.ho_ten,
       CONVERT(varchar(20),
               CASE WHEN LEN(k.so_dien_thoai) > 3
                    THEN REPLICATE('*', LEN(k.so_dien_thoai) - 3) + RIGHT(k.so_dien_thoai, 3)
                    ELSE '***' END) AS so_dien_thoai_an,
       COUNT(*) AS so_hoa_don_con_no,
       CONVERT(decimal(19,0), SUM(s.con_phai_thu)) AS tong_con_phai_thu
FROM dbo.LUOT_LUU_TRU AS l
JOIN dbo.KHACH_HANG AS k ON k.ma_khach = l.ma_khach
JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = l.ma_luot
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_don = d.ma_don
JOIN dbo.HOA_DON_PHONG AS h ON h.ma_chang = c.ma_chang AND h.luc_chot IS NOT NULL
CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) AS s
WHERE s.con_phai_thu > 0
GROUP BY l.ma_luot, k.ho_ten, k.so_dien_thoai;
GO
