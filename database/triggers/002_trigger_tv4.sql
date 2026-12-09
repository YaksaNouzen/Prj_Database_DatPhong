-- TV4 · Trigger thu ngân
-- Chạy sau database/functions/002_function_tv4.sql. Trigger dùng ufn_TV4_TongHopHoaDon để tính công nợ.
-- Nhóm 1 (nghiệp vụ): quy tắc liên hàng mà CHECK không diễn đạt được (BR15, BR16, BR17, BR23, BR33).
-- Nhóm 2 (kiểm toán): ghi NHAT_KY_KIEM_TOAN khi chốt hóa đơn, nhận cọc, nhận tiền và xử lý cọc (BR19, UC20).
-- Mọi vi phạm dùng THROW 541xx: giao dịch của câu lệnh gây lỗi bị hoàn tác toàn bộ.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

---------------------------------------------------------------------------------------------------
-- Nhóm 1 · Trigger nghiệp vụ
---------------------------------------------------------------------------------------------------

-- BR15, BR13, BR14. Dòng của hóa đơn đã chốt không được thêm, sửa, xóa; nguồn phí và gói phải đúng chặng, đúng đơn.
CREATE OR ALTER TRIGGER dbo.TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot
ON dbo.CHI_TIET_HOA_DON_PHONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT ma_hoa_don_phong FROM inserted UNION SELECT ma_hoa_don_phong FROM deleted) AS a
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = a.ma_hoa_don_phong
        WHERE h.luc_chot IS NOT NULL
    )
        THROW 54121, N'Hóa đơn phòng đã chốt: không thêm, sửa hoặc xóa dòng. Ghi điều chỉnh có duyệt (BR15, BR33).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.PHAT_SINH_CHANG AS ps ON ps.ma_phat_sinh = i.ma_phat_sinh
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        WHERE ps.ma_chang <> h.ma_chang OR ps.tinh_phi <> 1 OR ps.trang_thai <> 'DA_XAC_NHAN'
    )
        THROW 54122, N'Phí phát sinh phải đã xác nhận, có tính phí và thuộc đúng chặng của hóa đơn (BR13, BR14).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.XAC_NHAN_DON AS x ON x.ma_xac_nhan = i.ma_xac_nhan_goi
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
        WHERE x.ma_don <> c.ma_don
    )
        THROW 54123, N'Dòng tiền gói phải dùng bản xác nhận của chính đơn sở hữu chặng.', 1;
END;
GO

-- BR15. Hóa đơn đã chốt không được mở lại, đổi chặng, đổi người/giờ chốt hoặc xóa.
CREATE OR ALTER TRIGGER dbo.TR_TV4_HOA_DON_PHONG_khoa_chot
ON dbo.HOA_DON_PHONG
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM deleted AS d
        LEFT JOIN inserted AS i ON i.ma_hoa_don_phong = d.ma_hoa_don_phong
        WHERE d.luc_chot IS NOT NULL
          AND (i.ma_hoa_don_phong IS NULL
               OR i.luc_chot IS NULL
               OR i.luc_chot <> d.luc_chot
               OR i.ma_nv_chot <> d.ma_nv_chot
               OR i.ma_chang <> d.ma_chang
               OR i.luc_lap <> d.luc_lap)
    )
        THROW 54124, N'Hóa đơn phòng đã chốt: không mở lại, sửa hoặc xóa (BR15).', 1;
END;
GO

-- BR23. Tổng cấn, hoàn, giữ lại không vượt số cọc đã nhận; cọc chỉ cấn vào hóa đơn đã chốt của chính đơn;
-- số cấn không vượt công nợ hóa đơn; bản xác nhận gắn kèm thuộc đúng đơn. Dòng xử lý là chứng từ: chỉ thêm.
CREATE OR ALTER TRIGGER dbo.TR_TV4_XU_LY_COC_doi_soat
ON dbo.XU_LY_COC
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 54101, N'Dòng xử lý cọc là chứng từ: không sửa hoặc xóa, hãy ghi dòng mới.', 1;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT ma_coc FROM inserted) AS i
        JOIN dbo.KHOAN_COC AS k ON k.ma_coc = i.ma_coc
        WHERE k.so_tien_nhan < (SELECT SUM(x.so_tien) FROM dbo.XU_LY_COC AS x WHERE x.ma_coc = i.ma_coc)
    )
        THROW 54102, N'Tổng cấn trừ, hoàn và giữ lại vượt số cọc đã nhận (BR23).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.KHOAN_COC AS k ON k.ma_coc = i.ma_coc
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
        WHERE i.loai_xu_ly = 'CAN_TRU' AND c.ma_don <> k.ma_don
    )
        THROW 54103, N'Cọc chỉ được cấn vào hóa đơn của chính đơn đã đặt cọc (BR23).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.KHOAN_COC AS k ON k.ma_coc = i.ma_coc
        JOIN dbo.XAC_NHAN_DON AS x ON x.ma_xac_nhan = i.ma_xac_nhan
        WHERE x.ma_don <> k.ma_don
    )
        THROW 54104, N'Bản xác nhận gắn vào dòng xử lý phải thuộc đơn của khoản cọc (BR38).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        WHERE i.loai_xu_ly = 'CAN_TRU' AND h.luc_chot IS NULL
    )
        THROW 54106, N'Chỉ cấn cọc vào hóa đơn phòng đã chốt.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT ma_hoa_don_phong FROM inserted WHERE loai_xu_ly = 'CAN_TRU') AS i
        CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(i.ma_hoa_don_phong) AS s
        WHERE s.con_phai_thu < 0
    )
        THROW 54105, N'Số cấn cọc vượt số còn phải thu của hóa đơn.', 1;
END;
GO

-- BR16. Tổng phân bổ lũy kế không vượt khoản thu; khoản thu và hóa đơn tổng cùng lượt;
-- phân bổ không làm hóa đơn âm công nợ. Dòng phân bổ là chứng từ: chỉ thêm.
CREATE OR ALTER TRIGGER dbo.TR_TV4_PHAN_BO_THU_doi_soat
ON dbo.PHAN_BO_THU
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 54111, N'Dòng phân bổ là chứng từ: không sửa hoặc xóa, hãy ghi dòng mới hoặc điều chỉnh.', 1;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT ma_khoan_thu FROM inserted) AS i
        JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = i.ma_khoan_thu
        WHERE kt.so_tien_thu < (SELECT SUM(p.so_tien_phan_bo) FROM dbo.PHAN_BO_THU AS p WHERE p.ma_khoan_thu = i.ma_khoan_thu)
    )
        THROW 54112, N'Tổng phân bổ vượt số tiền của khoản thu (BR16).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = i.ma_khoan_thu
        JOIN dbo.HOA_DON_TONG AS t ON t.ma_hoa_don_tong = i.ma_hoa_don_tong
        WHERE kt.ma_luot <> t.ma_luot
    )
        THROW 54113, N'Khoản thu và hóa đơn tổng phải thuộc cùng một lượt (BR16).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT ma_hoa_don_phong FROM inserted) AS i
        CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(i.ma_hoa_don_phong) AS s
        WHERE s.con_phai_thu < 0
    )
        THROW 54114, N'Phân bổ vượt số còn phải thu của hóa đơn sau cấn cọc (BR16).', 1;
END;
GO

-- BR16, BR17. Hóa đơn phòng trên hóa đơn tổng phải đã chốt và cùng lượt với hóa đơn tổng. Chi tiết chỉ thêm.
CREATE OR ALTER TRIGGER dbo.TR_TV4_CHI_TIET_HOA_DON_TONG_kiem_tra
ON dbo.CHI_TIET_HOA_DON_TONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 54131, N'Chi tiết hóa đơn tổng là chứng từ: không sửa hoặc xóa.', 1;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.HOA_DON_TONG AS t ON t.ma_hoa_don_tong = i.ma_hoa_don_tong
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
        JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
        WHERE d.ma_luot <> t.ma_luot
    )
        THROW 54132, N'Hóa đơn phòng phải thuộc cùng lượt với hóa đơn tổng (BR16, BR17).', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        WHERE h.luc_chot IS NULL
    )
        THROW 54133, N'Chỉ đưa hóa đơn phòng đã chốt vào hóa đơn tổng.', 1;
END;
GO

---------------------------------------------------------------------------------------------------
-- Nhóm 2 · Trigger kiểm toán (BR19, UC20). Ghi trong cùng giao dịch với thao tác gốc.
---------------------------------------------------------------------------------------------------

-- Ghi một dòng khi hóa đơn chuyển từ NHAP sang DA_CHOT, kèm tổng phải thu tại lúc chốt.
CREATE OR ALTER TRIGGER dbo.TR_TV4_HOA_DON_PHONG_audit_chot
ON dbo.HOA_DON_PHONG
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT UPDATE(luc_chot) RETURN;

    DECLARE @ThoiDiem datetime2(0) =
        CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         truoc_thay_doi, sau_thay_doi)
    SELECT @ThoiDiem, ORIGINAL_LOGIN(), i.ma_nv_chot, 'CHOT_HOA_DON', N'dbo.HOA_DON_PHONG',
           CONVERT(nvarchar(11), i.ma_hoa_don_phong),
           N'{"trang_thai":"NHAP"}',
           CONCAT(N'{"trang_thai":"DA_CHOT","ma_chang":', i.ma_chang,
                  N',"tong_phai_thu":', s.tong_phai_thu,
                  N',"luc_chot":"', CONVERT(varchar(19), i.luc_chot, 126), N'"}')
    FROM inserted AS i
    JOIN deleted AS d ON d.ma_hoa_don_phong = i.ma_hoa_don_phong
    CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(i.ma_hoa_don_phong) AS s
    WHERE d.luc_chot IS NULL AND i.luc_chot IS NOT NULL;
END;
GO

-- Nhận cọc: ghi nhật ký khi thêm; khoản cọc là chứng từ nên chặn sửa và xóa.
CREATE OR ALTER TRIGGER dbo.TR_TV4_KHOAN_COC_audit
ON dbo.KHOAN_COC
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 54141, N'Khoản cọc là chứng từ tiền: không sửa hoặc xóa. Ghi hoàn hoặc giữ lại bằng XU_LY_COC.', 1;

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         sau_thay_doi, ma_lien_ket_giao_dich)
    SELECT CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),
           ORIGINAL_LOGIN(), i.ma_nv_nhan, 'NHAN_COC', N'dbo.KHOAN_COC',
           CONVERT(nvarchar(11), i.ma_coc),
           CONCAT(N'{"ma_don":', i.ma_don, N',"so_tien_nhan":', i.so_tien_nhan,
                  N',"phuong_thuc":"', i.phuong_thuc, N'"}'),
           i.ma_giao_dich_coc
    FROM inserted AS i;
END;
GO

-- Nhận tiền (trả trước hoặc thu thêm): ghi nhật ký khi thêm; khoản thu là chứng từ nên chặn sửa và xóa.
CREATE OR ALTER TRIGGER dbo.TR_TV4_KHOAN_THU_audit
ON dbo.KHOAN_THU
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 54142, N'Khoản thu là chứng từ tiền: không sửa hoặc xóa. Ghi điều chỉnh có duyệt nếu ghi sai.', 1;

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         sau_thay_doi, ma_lien_ket_giao_dich)
    SELECT CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),
           ORIGINAL_LOGIN(), i.ma_nv_thu, 'NHAN_TIEN_THU', N'dbo.KHOAN_THU',
           CONVERT(nvarchar(11), i.ma_khoan_thu),
           CONCAT(N'{"ma_luot":', i.ma_luot, N',"loai_thu":"', i.loai_thu,
                  N'","so_tien_thu":', i.so_tien_thu, N',"phuong_thuc":"', i.phuong_thuc, N'"}'),
           i.ma_giao_dich_thu
    FROM inserted AS i;
END;
GO

-- Cấn trừ, hoàn hoặc giữ lại cọc: mỗi dòng một bản ghi nhật ký.
CREATE OR ALTER TRIGGER dbo.TR_TV4_XU_LY_COC_audit
ON dbo.XU_LY_COC
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT dbo.NHAT_KY_KIEM_TOAN
        (thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, hanh_dong, doi_tuong, khoa_ban_ghi,
         sau_thay_doi, ma_lien_ket_giao_dich)
    SELECT CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time'),
           ORIGINAL_LOGIN(), i.ma_nv_xu_ly, CONCAT('XU_LY_COC_', i.loai_xu_ly), N'dbo.XU_LY_COC',
           CONVERT(nvarchar(11), i.ma_xu_ly_coc),
           CONCAT(N'{"ma_coc":', i.ma_coc, N',"loai_xu_ly":"', i.loai_xu_ly, N'","so_tien":', i.so_tien,
                  N',"ma_hoa_don_phong":', COALESCE(CONVERT(varchar(11), i.ma_hoa_don_phong), 'null'), N'}'),
           i.ma_giao_dich_xu_ly
    FROM inserted AS i;
END;
GO
