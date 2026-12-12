-- TV5 · Quản lý · 4 trigger
-- Chạy sau hai file DDL trong database/schema/theo-tv.
--
--   Trigger NGHIỆP VỤ (thứ CHECK không làm được):
--     1. TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc : hai mức giá cùng hạng + cùng loại đêm không được trùng thời gian.
--   Trigger KIỂM TOÁN (ghi NHAT_KY_KIEM_TOAN, BR19):
--     2. TR_TV5_BANG_GIA_PHONG_audit  : thêm / sửa / xóa giá.
--     3. TR_TV5_PHONG_audit           : đổi hạng phòng (BR41) hoặc đổi trạng thái kinh doanh.
--     4. TR_TV5_BOI_THUONG_audit      : duyệt / từ chối bồi thường (BR29, BR36).
--
-- Ghi nhớ bản chất trigger:
--   - Trigger tự chạy khi có INSERT/UPDATE/DELETE trên bảng, không ai gọi trực tiếp.
--   - AFTER trigger chạy SAU khi dòng đã được ghi, nhưng VẪN NẰM TRONG CÙNG GIAO DỊCH.
--     → THROW trong trigger làm hủy (rollback) cả câu lệnh gây ra nó.
--   - Hai bảng ảo: inserted (dữ liệu mới) và deleted (dữ liệu cũ).
--       INSERT: chỉ có inserted. DELETE: chỉ có deleted. UPDATE: có cả hai.
--   - Một câu lệnh có thể sửa NHIỀU dòng → trigger phải xử lý theo tập (JOIN inserted),
--     không được giả định chỉ có 1 dòng.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =====================================================================================
   1. Không chồng khoảng hiệu lực giá (BR09, BR38, tài liệu TV5 mục 1)

   Vì sao không dùng CHECK? CHECK chỉ nhìn được các cột của CHÍNH dòng đang ghi.
   Muốn biết dòng mới có trùng thời gian với dòng KHÁC hay không thì phải so nhiều dòng
   → cần trigger (hoặc procedure). Đây là "ràng buộc liên hàng".

   Hai khoảng nửa mở [a_tu, a_den) và [b_tu, b_den) chồng nhau khi:
        a_tu < b_den  AND  b_tu < a_den
   den_ngay = NULL nghĩa là "còn hiệu lực mãi" → thay bằng 9999-12-31 khi so sánh.
   Ví dụ: [01/01, 01/12) và [01/12, NULL) KHÔNG chồng (chạm biên đúng ngày 01/12 là hợp lệ).
   ===================================================================================== */
CREATE OR ALTER TRIGGER dbo.TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc
ON dbo.BANG_GIA_PHONG
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;   -- câu lệnh không đụng dòng nào

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS a                            -- dòng vừa thêm/sửa
        JOIN dbo.BANG_GIA_PHONG AS b                  -- so với mọi dòng trong bảng (đã gồm dòng mới)
          ON  b.ma_hang  = a.ma_hang
          AND b.loai_dem = a.loai_dem
          AND b.ma_gia  <> a.ma_gia                   -- không so dòng với chính nó
        WHERE a.tu_ngay < ISNULL(b.den_ngay, '9999-12-31')
          AND b.tu_ngay < ISNULL(a.den_ngay, '9999-12-31')
    )
        THROW 55101, N'Bảng giá bị chồng thời gian hiệu lực với một mức giá khác cùng hạng và loại đêm.', 1;
END;
GO

/* =====================================================================================
   2. Kiểm toán bảng giá: ai thêm / sửa / xóa giá, giá trước và sau.
   Một trigger xử lý cả 3 loại thao tác: nhìn inserted/deleted để biết loại nào.
   ===================================================================================== */
CREATE OR ALTER TRIGGER dbo.TR_TV5_BANG_GIA_PHONG_audit
ON dbo.BANG_GIA_PHONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ThoiDiem datetime2(0) =
        CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');

    -- FULL JOIN: dòng chỉ có ở inserted = thêm; chỉ có ở deleted = xóa; có ở cả hai = sửa.
    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         truoc_thay_doi, sau_thay_doi)
    SELECT @ThoiDiem,
           ORIGINAL_LOGIN(),                                   -- tài khoản SQL thật đã đăng nhập
           COALESCE(i.ma_nv_cap_nhat, d.ma_nv_cap_nhat),
           CASE WHEN d.ma_gia IS NULL THEN 'THEM_GIA'
                WHEN i.ma_gia IS NULL THEN 'XOA_GIA'
                ELSE 'SUA_GIA' END,
           N'dbo.BANG_GIA_PHONG',
           CONVERT(nvarchar(11), COALESCE(i.ma_gia, d.ma_gia)),
           -- FOR JSON biến một dòng thành chuỗi JSON, ví dụ {"don_gia":500000,"den_ngay":"2026-12-01"}
           (SELECT d.ma_hang, d.loai_dem, d.tu_ngay, d.den_ngay, d.don_gia
            WHERE d.ma_gia IS NOT NULL FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
           (SELECT i.ma_hang, i.loai_dem, i.tu_ngay, i.den_ngay, i.don_gia
            WHERE i.ma_gia IS NOT NULL FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
    FROM inserted AS i
    FULL JOIN deleted AS d ON d.ma_gia = i.ma_gia;
END;
GO

/* =====================================================================================
   3. Kiểm toán PHONG: chỉ ghi khi ma_hang hoặc trang_thai_kinh_doanh THẬT SỰ đổi.

   Ai là người thực hiện? Bảng PHONG không có cột "người sửa". Procedure usp_TV5_DoiHangPhong
   đặt SESSION_CONTEXT('ma_nhan_vien') trước khi UPDATE → trigger đọc lại giá trị đó.
   Nếu ai đó UPDATE trực tiếp (không qua procedure) thì dò theo sql_login của tài khoản.
   ===================================================================================== */
CREATE OR ALTER TRIGGER dbo.TR_TV5_PHONG_audit
ON dbo.PHONG
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT (UPDATE(ma_hang) OR UPDATE(trang_thai_kinh_doanh)) RETURN;

    DECLARE @ThoiDiem datetime2(0) =
        CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
    DECLARE @MaNV int = TRY_CONVERT(int, SESSION_CONTEXT(N'ma_nhan_vien'));
    IF @MaNV IS NULL
        SELECT @MaNV = ma_nhan_vien FROM dbo.NHAN_VIEN WHERE sql_login = ORIGINAL_LOGIN();

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         truoc_thay_doi, sau_thay_doi)
    SELECT @ThoiDiem, ORIGINAL_LOGIN(), @MaNV,
           CASE WHEN i.ma_hang <> d.ma_hang THEN 'DOI_HANG_PHONG' ELSE 'DOI_TRANG_THAI_KINH_DOANH' END,
           N'dbo.PHONG',
           CONVERT(nvarchar(11), i.ma_phong),
           (SELECT d.ma_hang, d.trang_thai_kinh_doanh FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
           (SELECT i.ma_hang, i.trang_thai_kinh_doanh FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
    FROM inserted AS i
    JOIN deleted  AS d ON d.ma_phong = i.ma_phong
    WHERE i.ma_hang <> d.ma_hang
       OR i.trang_thai_kinh_doanh <> d.trang_thai_kinh_doanh;   -- UPDATE ghi lại giá trị cũ thì bỏ qua
END;
GO

/* =====================================================================================
   4. Kiểm toán duyệt bồi thường: mỗi lần trang_thai đổi, ghi 1 dòng nhật ký.
   Người thực hiện lấy từ chính cột ma_nv_duyet của dòng (CHECK của bảng bắt buộc có khi đã duyệt).
   ===================================================================================== */
CREATE OR ALTER TRIGGER dbo.TR_TV5_BOI_THUONG_audit
ON dbo.BOI_THUONG_SU_CO
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(trang_thai) RETURN;

    DECLARE @ThoiDiem datetime2(0) =
        CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         truoc_thay_doi, sau_thay_doi)
    SELECT @ThoiDiem, ORIGINAL_LOGIN(), i.ma_nv_duyet,
           CASE i.trang_thai WHEN 'DA_DUYET' THEN 'DUYET_BOI_THUONG'
                             WHEN 'TU_CHOI'  THEN 'TU_CHOI_BOI_THUONG'
                             ELSE 'DOI_TRANG_THAI_BOI_THUONG' END,
           N'dbo.BOI_THUONG_SU_CO',
           CONVERT(nvarchar(11), i.ma_boi_thuong),
           (SELECT d.trang_thai, d.gia_tri FOR JSON PATH, WITHOUT_ARRAY_WRAPPER),
           (SELECT i.trang_thai, i.gia_tri, i.ma_voucher FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
    FROM inserted AS i
    JOIN deleted  AS d ON d.ma_boi_thuong = i.ma_boi_thuong
    WHERE i.trang_thai <> d.trang_thai;
END;
GO
