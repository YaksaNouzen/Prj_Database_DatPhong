-- TV4 · Hàm tính công nợ và số dư cọc (UC14, UC22, BR15–17, BR23, BR32, BR33)
-- Chạy sau DDL theo TV (001 và 002) trên cùng CSDL. Cài trước view, thủ tục và trigger TV4.
-- Công nợ không lưu thành cột: tính từ dòng hóa đơn, điều chỉnh đã duyệt, cọc đã cấn và tiền đã phân bổ.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Hàm bảng inline: bảng kê số tiền của một hóa đơn phòng.
-- tong_phai_thu = Σ (so_luong × don_gia) + Σ điều chỉnh DA_DUYET.
-- con_phai_thu  = tong_phai_thu − Σ cọc CAN_TRU − Σ phân bổ thu.
-- Thành tiền mỗi dòng làm tròn VND bằng ROUND(..., 0). Trả tập rỗng nếu mã NULL hoặc không tồn tại.
CREATE OR ALTER FUNCTION dbo.ufn_TV4_TongHopHoaDon (@MaHoaDonPhong int)
RETURNS TABLE
AS
RETURN
(
    SELECT h.ma_hoa_don_phong,
           tien.tien_dong,
           dc.dieu_chinh_duyet,
           CONVERT(decimal(19,0), tien.tien_dong + dc.dieu_chinh_duyet) AS tong_phai_thu,
           cc.da_can_coc,
           pb.da_phan_bo,
           CONVERT(decimal(19,0), tien.tien_dong + dc.dieu_chinh_duyet - cc.da_can_coc - pb.da_phan_bo) AS con_phai_thu
    FROM dbo.HOA_DON_PHONG AS h
    CROSS APPLY
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(ROUND(ct.so_luong * ct.don_gia, 0)), 0)) AS tien_dong
        FROM dbo.CHI_TIET_HOA_DON_PHONG AS ct
        WHERE ct.ma_hoa_don_phong = h.ma_hoa_don_phong
    ) AS tien
    CROSS APPLY
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(d.so_tien_dieu_chinh), 0)) AS dieu_chinh_duyet
        FROM dbo.DIEU_CHINH_HOA_DON AS d
        WHERE d.ma_hoa_don_phong = h.ma_hoa_don_phong AND d.trang_thai = 'DA_DUYET'
    ) AS dc
    CROSS APPLY
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(x.so_tien), 0)) AS da_can_coc
        FROM dbo.XU_LY_COC AS x
        WHERE x.ma_hoa_don_phong = h.ma_hoa_don_phong AND x.loai_xu_ly = 'CAN_TRU'
    ) AS cc
    CROSS APPLY
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(p.so_tien_phan_bo), 0)) AS da_phan_bo
        FROM dbo.PHAN_BO_THU AS p
        WHERE p.ma_hoa_don_phong = h.ma_hoa_don_phong
    ) AS pb
    WHERE h.ma_hoa_don_phong = @MaHoaDonPhong
);
GO

-- Hàm vô hướng: công nợ của một đơn, cộng mọi hóa đơn phòng ĐÃ CHỐT của các chặng thuộc đơn (kể cả chặng trước).
-- Trả NULL nếu mã đơn NULL hoặc không tồn tại; 0 nếu đơn chưa có hóa đơn chốt.
-- BR32: thủ tục trả phòng của TV2 gọi hàm này và kiểm tra thêm đơn không còn hóa đơn NHAP.
CREATE OR ALTER FUNCTION dbo.ufn_TV4_CongNoDon (@MaDon int)
RETURNS decimal(19,0)
AS
BEGIN
    IF @MaDon IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_don = @MaDon)
        RETURN NULL;

    RETURN
    (
        SELECT CONVERT(decimal(19,0), COALESCE(SUM(s.con_phai_thu), 0))
        FROM dbo.CHANG_LUU_TRU AS c
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_chang = c.ma_chang
        CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) AS s
        WHERE c.ma_don = @MaDon AND h.luc_chot IS NOT NULL
    );
END;
GO

-- Hàm vô hướng: số cọc còn chưa xử lý của một khoản cọc = số thực nhận − Σ (CAN_TRU + HOAN + GIU_LAI).
-- Trả NULL nếu mã NULL hoặc không tồn tại. Số âm nghĩa là dữ liệu cần đối soát (trigger TV4 chặn khi ghi).
CREATE OR ALTER FUNCTION dbo.ufn_TV4_CocConLai (@MaCoc int)
RETURNS decimal(19,0)
AS
BEGIN
    IF @MaCoc IS NULL RETURN NULL;

    RETURN
    (
        SELECT CONVERT(decimal(19,0), k.so_tien_nhan - COALESCE(SUM(x.so_tien), 0))
        FROM dbo.KHOAN_COC AS k
        LEFT JOIN dbo.XU_LY_COC AS x ON x.ma_coc = k.ma_coc
        WHERE k.ma_coc = @MaCoc
        GROUP BY k.so_tien_nhan
    );
END;
GO
