-- TV5 · Quản lý · 3 function
-- Chạy sau hai file DDL trong database/schema/theo-tv.
--
--   1. ufn_TV5_CapQuyen        (scalar)     : nhân viên có quyền quản lý/trưởng bộ phận tại một thời điểm? (BR19, BR33)
--   2. ufn_TV5_CongSuatPhong   (scalar)     : công suất phòng (%) trong một khoảng ngày (UC19)
--   3. ufn_TV5_TienThucThu     (inline TVF) : tiền vào, tiền hoàn, tiền ròng trong một khoảng thời gian (UC19, BR17)
--
-- Function KHÔNG được sửa dữ liệu (không INSERT/UPDATE/DELETE bảng thật). Nó chỉ tính rồi trả kết quả.
-- Vì vậy function dùng được ngay trong SELECT, WHERE, hoặc trong procedure để kiểm tra điều kiện.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =====================================================================================
   1. ufn_TV5_CapQuyen(@MaNhanVien, @ThoiDiem)  → tinyint
      2 = đang giữ vai trò "Quản lý"
      1 = đang giữ vai trò "Trưởng bộ phận" (được giao quyền theo BR33)
      0 = không có quyền duyệt (hoặc nhân viên đã nghỉ / không tồn tại)

   Bản chất: quyền KHÔNG lưu cứng trong NHAN_VIEN mà lưu theo THỜI GIAN trong PHAN_CONG_VAI_TRO
   (tu_luc, den_luc). Một phân công "có hiệu lực tại @ThoiDiem" khi:
        tu_luc <= @ThoiDiem  AND  (den_luc IS NULL OR @ThoiDiem < den_luc)
   → khoảng nửa mở [tu_luc, den_luc): đúng lúc den_luc là hết quyền.
   ===================================================================================== */
CREATE OR ALTER FUNCTION dbo.ufn_TV5_CapQuyen
(
    @MaNhanVien int,
    @ThoiDiem   datetime2(0)
)
RETURNS tinyint
AS
BEGIN
    IF @MaNhanVien IS NULL OR @ThoiDiem IS NULL
        RETURN 0;

    DECLARE @Cap tinyint;

    SELECT @Cap = MAX(CASE vt.ten_vai_tro
                          WHEN N'Quản lý'        THEN 2
                          WHEN N'Trưởng bộ phận' THEN 1
                          ELSE 0
                      END)
    FROM dbo.NHAN_VIEN         AS nv
    JOIN dbo.PHAN_CONG_VAI_TRO AS pc ON pc.ma_nhan_vien = nv.ma_nhan_vien
    JOIN dbo.VAI_TRO           AS vt ON vt.ma_vai_tro   = pc.ma_vai_tro
    WHERE nv.ma_nhan_vien = @MaNhanVien
      AND nv.trang_thai   = 'HOAT_DONG'                      -- nghỉ việc thì mất quyền
      AND pc.tu_luc      <= @ThoiDiem
      AND (pc.den_luc IS NULL OR @ThoiDiem < pc.den_luc);    -- phân công còn hiệu lực

    RETURN ISNULL(@Cap, 0);                                  -- không có dòng nào → 0
END;
GO

/* =====================================================================================
   2. ufn_TV5_CongSuatPhong(@TuNgay, @DenNgay) → decimal(5,2)  (phần trăm, ví dụ 42.86)

   Công suất = phòng-đêm đã có khách / phòng-đêm có thể bán × 100

   - Kỳ báo cáo là khoảng nửa mở [@TuNgay, @DenNgay): đêm @DenNgay KHÔNG tính.
   - "Phòng-đêm": 1 phòng ở 1 đêm. 3 phòng × 4 đêm = 12 phòng-đêm.
   - Tử số: cộng số đêm của mỗi CHANG_LUU_TRU nằm trong kỳ báo cáo.
            Phần giao của hai khoảng [a1, a2) và [b1, b2) dài
                DATEDIFF(day, MAX(a1, b1), MIN(a2, b2))   nếu > 0, ngược lại 0.
   - Mẫu số: số phòng ĐANG_KINH_DOANH × số đêm của kỳ, trừ các đêm bị bảo trì chặn lịch.
   - Mẫu số = 0 (không có phòng bán) → trả NULL để tránh chia cho 0.
   Hạn chế: dùng trạng thái kinh doanh HIỆN TẠI của phòng (CSDL chưa lưu lịch sử trạng thái).
   ===================================================================================== */
CREATE OR ALTER FUNCTION dbo.ufn_TV5_CongSuatPhong
(
    @TuNgay  date,
    @DenNgay date
)
RETURNS decimal(5,2)
AS
BEGIN
    IF @TuNgay IS NULL OR @DenNgay IS NULL OR @DenNgay <= @TuNgay
        RETURN NULL;

    DECLARE @SoDemKy int = DATEDIFF(day, @TuNgay, @DenNgay);
    DECLARE @PhongDemCoKhach int, @PhongDemBaoTri int, @SoPhongBan int;

    -- Tử số: phòng-đêm có khách (chặng đã kết thúc hoặc đang ở đều tính).
    SELECT @PhongDemCoKhach = ISNULL(SUM(
               DATEDIFF(day,
                        CASE WHEN c.tu_dem  > @TuNgay  THEN c.tu_dem  ELSE @TuNgay  END,   -- MAX(đầu)
                        CASE WHEN c.den_dem < @DenNgay THEN c.den_dem ELSE @DenNgay END)), -- MIN(cuối)
           0)
    FROM dbo.CHANG_LUU_TRU AS c
    JOIN dbo.PHONG AS p ON p.ma_phong = c.ma_phong
    WHERE p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
      AND c.tu_dem < @DenNgay AND @TuNgay < c.den_dem;      -- hai khoảng có giao nhau

    -- Số phòng đang kinh doanh.
    SELECT @SoPhongBan = COUNT(*) FROM dbo.PHONG WHERE trang_thai_kinh_doanh = 'DANG_KINH_DOANH';

    -- Phòng-đêm bị bảo trì chặn (phiếu bảo trì có tu_ngay/den_ngay, chưa hủy).
    -- Phiếu khẩn cấp không ghi ma_phong mà ghi ma_su_co → lấy phòng qua SU_CO_PHONG.
    SELECT @PhongDemBaoTri = ISNULL(SUM(
               DATEDIFF(day,
                        CASE WHEN v.tu_ngay  > @TuNgay  THEN v.tu_ngay  ELSE @TuNgay  END,
                        CASE WHEN v.den_ngay < @DenNgay THEN v.den_ngay ELSE @DenNgay END)),
           0)
    FROM dbo.VAN_HANH_PHONG AS v
    LEFT JOIN dbo.SU_CO_PHONG AS sc ON sc.ma_su_co = v.ma_su_co
    JOIN dbo.PHONG AS p ON p.ma_phong = COALESCE(v.ma_phong, sc.ma_phong)
    WHERE v.tu_ngay IS NOT NULL                    -- chỉ phiếu bảo trì mới có tu_ngay
      AND v.trang_thai <> 'DA_HUY'
      AND p.trang_thai_kinh_doanh = 'DANG_KINH_DOANH'
      AND v.tu_ngay < @DenNgay AND @TuNgay < v.den_ngay;

    DECLARE @MauSo int = @SoPhongBan * @SoDemKy - @PhongDemBaoTri;
    IF @MauSo <= 0
        RETURN NULL;

    -- Nhân 100.0 (số thập phân) trước khi chia để không bị chia nguyên (int/int cắt phần lẻ).
    RETURN CONVERT(decimal(5,2), ROUND(100.0 * @PhongDemCoKhach / @MauSo, 2));
END;
GO

/* =====================================================================================
   3. ufn_TV5_TienThucThu(@TuLuc, @DenLuc) → bảng 1 dòng (tien_vao, tien_hoan, tien_rong)

   Đây là INLINE TABLE-VALUED FUNCTION: thân chỉ có MỘT câu SELECT, trả về một bảng.
   Dùng như một bảng: SELECT * FROM dbo.ufn_TV5_TienThucThu('2026-12-01', '2026-12-08');

   Quy tắc (BR17, tài liệu TV5 mục 4):
   - Tiền vào  = cọc nhận (KHOAN_COC.luc_nhan) + tiền thu (KHOAN_THU.luc_thu) trong [@TuLuc, @DenLuc).
   - Tiền hoàn = XU_LY_COC loại 'HOAN' (tiền thật sự trả lại khách).
   - KHÔNG cộng: cấn cọc (CAN_TRU), giữ cọc (GIU_LAI), phân bổ thu, voucher → không phải dòng tiền mới.
     Ví dụ: cọc 500k đã tính lúc nhận; khi cấn vào hóa đơn thì không tính lần 2 (tránh đếm trùng).
   ===================================================================================== */
CREATE OR ALTER FUNCTION dbo.ufn_TV5_TienThucThu
(
    @TuLuc  datetime2(0),
    @DenLuc datetime2(0)
)
RETURNS TABLE
AS
RETURN
(
    WITH DongTien AS
    (
        SELECT so_tien_nhan AS tien_vao, CONVERT(decimal(19,0), 0) AS tien_hoan
        FROM dbo.KHOAN_COC WHERE luc_nhan >= @TuLuc AND luc_nhan < @DenLuc
        UNION ALL
        SELECT so_tien_thu, 0
        FROM dbo.KHOAN_THU WHERE luc_thu >= @TuLuc AND luc_thu < @DenLuc
        UNION ALL
        SELECT 0, so_tien
        FROM dbo.XU_LY_COC WHERE loai_xu_ly = 'HOAN' AND luc_xu_ly >= @TuLuc AND luc_xu_ly < @DenLuc
    )
    SELECT ISNULL(SUM(tien_vao), 0)                     AS tien_vao,
           ISNULL(SUM(tien_hoan), 0)                    AS tien_hoan,
           ISNULL(SUM(tien_vao), 0) - ISNULL(SUM(tien_hoan), 0) AS tien_rong
    FROM DongTien
);
GO
