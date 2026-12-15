-- BẢO VỆ QUY TẮC NGHIỆP VỤ (lớp cài riêng, không nằm trong bộ vấn đáp).
-- Chạy sau 001 → 002 → 003 của ung-vien-3nf VD-3NF-2, trên DB fixture mới.
-- Nguồn: TV2 database/procedures/001_procedure_tv2.sql; TV4 database/triggers/002_trigger_tv4.sql;
-- TV5 database/procedures/002_procedure_tv5.sql; mở rộng kiểm phạm vi phản hồi TV1.
-- Không sửa fixture cũ, không tự cấp quyền ghi, không coi đây là hoàn tất mọi BR.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
IF @@TRANCOUNT<>0 OR DB_NAME() NOT LIKE N'VanDap[_]Fixture[_]BR[_]%'
 OR NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'VanDap.Schema' AND CONVERT(nvarchar(100),value)=N'VD-3NF-2')
 OR NOT EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'VanDap.003' AND CONVERT(nvarchar(100),value)=N'Hoan tat')
 THROW 55200,N'Chỉ cài trên VanDap_Fixture_BR_<mã> đã chạy đủ 001–003 của VD-3NF-2.',1;
BEGIN TRY
 BEGIN TRAN;
-- TR_TV4_HOA_DON_PHONG_khoa_chot
 EXEC(N'CREATE OR ALTER TRIGGER dbo.TR_TV4_HOA_DON_PHONG_khoa_chot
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
        THROW 54124, N''Hóa đơn phòng đã chốt: không mở lại, sửa hoặc xóa (BR15).'', 1;
END;');

-- TR_TV4_CHI_TIET_HOA_DON_TONG_kiem_tra
 EXEC(N'CREATE OR ALTER TRIGGER dbo.TR_TV4_CHI_TIET_HOA_DON_TONG_kiem_tra
ON dbo.CHI_TIET_HOA_DON_TONG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 54131, N''Chi tiết hóa đơn tổng là chứng từ: không sửa hoặc xóa.'', 1;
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
        THROW 54132, N''Hóa đơn phòng phải thuộc cùng lượt với hóa đơn tổng (BR16, BR17).'', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        WHERE h.luc_chot IS NULL
    )
        THROW 54133, N''Chỉ đưa hóa đơn phòng đã chốt vào hóa đơn tổng.'', 1;
END;');

-- TR_TV4_XU_LY_COC_doi_soat
 EXEC(N'CREATE OR ALTER TRIGGER dbo.TR_TV4_XU_LY_COC_doi_soat
ON dbo.XU_LY_COC
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 55101, N''Dòng xử lý cọc là chứng từ: không sửa hoặc xóa, hãy ghi dòng mới.'', 1;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;
    DECLARE @Khoa bigint;
    SELECT @Khoa=COUNT_BIG(*) FROM dbo.KHOAN_COC k WITH (UPDLOCK,HOLDLOCK)
    WHERE EXISTS (SELECT 1 FROM inserted i WHERE i.ma_coc=k.ma_coc);
    SELECT @Khoa=COUNT_BIG(*) FROM dbo.HOA_DON_PHONG h WITH (UPDLOCK,HOLDLOCK)
    WHERE EXISTS (SELECT 1 FROM inserted i WHERE i.ma_hoa_don_phong=h.ma_hoa_don_phong);

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT ma_coc FROM inserted) AS i
        JOIN dbo.KHOAN_COC AS k ON k.ma_coc = i.ma_coc
        WHERE k.so_tien_nhan < (SELECT SUM(x.so_tien) FROM dbo.XU_LY_COC AS x WHERE x.ma_coc = i.ma_coc)
    )
        THROW 55102, N''Tổng cấn trừ, hoàn và giữ lại vượt số cọc đã nhận (BR23).'', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.KHOAN_COC AS k ON k.ma_coc = i.ma_coc
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = h.ma_chang
        WHERE i.loai_xu_ly = ''CAN_TRU'' AND c.ma_don <> k.ma_don
    )
        THROW 55103, N''Cọc chỉ được cấn vào hóa đơn của chính đơn đã đặt cọc (BR23).'', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.KHOAN_COC AS k ON k.ma_coc = i.ma_coc
        JOIN dbo.XAC_NHAN_DON AS x ON x.ma_xac_nhan = i.ma_xac_nhan
        WHERE x.ma_don <> k.ma_don
    )
        THROW 55104, N''Bản xác nhận gắn vào dòng xử lý phải thuộc đơn của khoản cọc (BR38).'', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.HOA_DON_PHONG AS h ON h.ma_hoa_don_phong = i.ma_hoa_don_phong
        WHERE i.loai_xu_ly = ''CAN_TRU'' AND h.luc_chot IS NULL
    )
        THROW 55106, N''Chỉ cấn cọc vào hóa đơn phòng đã chốt.'', 1;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT ma_hoa_don_phong FROM inserted WHERE loai_xu_ly = ''CAN_TRU'') AS i
        CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(i.ma_hoa_don_phong) AS s
        WHERE s.con_phai_thu < 0
    )
        THROW 55105, N''Số cấn cọc vượt số còn phải thu của hóa đơn.'', 1;
END;');

-- TR_TV4_PHAN_BO_THU_doi_soat
 EXEC(N'CREATE OR ALTER TRIGGER dbo.TR_TV4_PHAN_BO_THU_doi_soat
ON dbo.PHAN_BO_THU
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 54111, N''Dòng phân bổ là chứng từ: không sửa hoặc xóa, hãy ghi dòng mới hoặc điều chỉnh.'', 1;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;
    DECLARE @Khoa bigint;
    SELECT @Khoa=COUNT_BIG(*) FROM dbo.KHOAN_THU k WITH (UPDLOCK,HOLDLOCK)
    WHERE EXISTS (SELECT 1 FROM inserted i WHERE i.ma_khoan_thu=k.ma_khoan_thu);
    SELECT @Khoa=COUNT_BIG(*) FROM dbo.HOA_DON_PHONG h WITH (UPDLOCK,HOLDLOCK)
    WHERE EXISTS (SELECT 1 FROM inserted i WHERE i.ma_hoa_don_phong=h.ma_hoa_don_phong);

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT ma_khoan_thu FROM inserted) AS i
        JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = i.ma_khoan_thu
        WHERE kt.so_tien_thu < (SELECT SUM(p.so_tien_phan_bo) FROM dbo.PHAN_BO_THU AS p WHERE p.ma_khoan_thu = i.ma_khoan_thu)
    )
        THROW 54112, N''Tổng phân bổ vượt số tiền của khoản thu (BR16).'', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = i.ma_khoan_thu
        JOIN dbo.CHI_TIET_HOA_DON_TONG AS d ON d.ma_hoa_don_phong = i.ma_hoa_don_phong
        JOIN dbo.HOA_DON_TONG AS t ON t.ma_hoa_don_tong = d.ma_hoa_don_tong
        WHERE kt.ma_luot <> t.ma_luot
    )
        THROW 54113, N''Khoản thu và hóa đơn tổng phải thuộc cùng một lượt (BR16).'', 1;

    IF EXISTS
    (
        SELECT 1
        FROM (SELECT DISTINCT ma_hoa_don_phong FROM inserted) AS i
        CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(i.ma_hoa_don_phong) AS s
        WHERE s.con_phai_thu < 0
    )
        THROW 54114, N''Phân bổ vượt số còn phải thu của hóa đơn sau cấn cọc (BR16).'', 1;
END;');

-- DON_DAT_PHONG AFTER INSERT,UPDATE
 EXEC(N'CREATE OR ALTER FUNCTION dbo.ufn_BR_GioChuyenPhong(@Moc datetime2(7)) RETURNS bit AS
BEGIN RETURN CASE WHEN CONVERT(time,@Moc)>=''08:00'' AND CONVERT(time,@Moc)<''14:00'' THEN 1 ELSE 0 END; END;');
 EXEC(N'CREATE OR ALTER FUNCTION dbo.ufn_BR_BacHang(@MaHang int) RETURNS int AS
BEGIN RETURN (SELECT CASE ten_hang WHEN N''Standard Bay View'' THEN 1 WHEN N''Deluxe Bay View'' THEN 2 WHEN N''Luxury Corner Suite'' THEN 3 END FROM dbo.HANG_PHONG WHERE ma_hang=@MaHang); END;');
 EXEC(N'CREATE OR ALTER FUNCTION dbo.ufn_BR_PhongDaDon(@ph int,@m datetime2(7)) RETURNS TABLE AS RETURN
(SELECT bg.ma_phieu_vh FROM (SELECT TOP (1) b.ma_phieu_vh,b.luc_ban_giao FROM dbo.v3_VAN_HANH_PHONG b LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=b.ma_su_co WHERE b.loai_phieu=''BAN_GIAO'' AND COALESCE(b.ma_phong,s.ma_phong)=@ph AND b.luc_ban_giao<=@m ORDER BY b.luc_ban_giao DESC,b.ma_phieu_vh DESC) bg
 WHERE EXISTS(SELECT 1 FROM dbo.VAN_HANH_PHONG d WHERE d.ma_phieu_ban_giao=bg.ma_phieu_vh AND d.trang_thai=''DA_DON'' AND d.luc_hoan_tat BETWEEN bg.luc_ban_giao AND @m)
 AND NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c WHERE c.ma_phong=@ph AND c.gio_vao_thuc_te>bg.luc_ban_giao AND c.gio_vao_thuc_te<=@m)
 AND NOT EXISTS(SELECT 1 FROM dbo.VAN_HANH_PHONG v WHERE v.ma_phong_dich=@ph AND v.luc_ban_giao>bg.luc_ban_giao AND v.luc_ban_giao<=@m));');
 EXEC(N'CREATE OR ALTER VIEW dbo.v_BR_ThayTheDaChot AS
SELECT x.ma_don,x.ma_xac_nhan,p.ma_phong_de_xuat AS ma_phong,p.tu_ngay_de_xuat,p.den_ngay_de_xuat
FROM dbo.XAC_NHAN_DON x JOIN dbo.XAC_NHAN_DON cu ON cu.ma_don=x.ma_don AND cu.lan_xac_nhan=x.lan_xac_nhan-1
JOIN dbo.v3_PHUONG_AN_DOI_PHONG p ON p.ma_phuong_an=x.ma_phuong_an
JOIN dbo.v_VD_PhuongAnTheoDon nguon ON nguon.ma_phuong_an=p.ma_phuong_an AND nguon.ma_don=x.ma_don
LEFT JOIN dbo.LUOT_GIU_PHONG g ON g.ma_giu=cu.ma_giu LEFT JOIN dbo.PHUONG_AN_DOI_PHONG pc ON pc.ma_phuong_an=cu.ma_phuong_an
JOIN dbo.SU_CO_PHONG sc ON sc.ma_su_co=p.ma_su_co AND sc.ma_phong=COALESCE(g.ma_phong,pc.ma_phong_de_xuat)
JOIN dbo.PHONG ph ON ph.ma_phong=p.ma_phong_de_xuat AND ph.trang_thai_kinh_doanh=''DANG_KINH_DOANH''
JOIN dbo.DON_DAT_PHONG d ON d.ma_don=x.ma_don AND dbo.ufn_BR_BacHang(ph.ma_hang)>=dbo.ufn_BR_BacHang(d.ma_hang)
WHERE p.ket_qua_phan_hoi=''DONG_Y'' AND p.ket_qua_ap_dung=''DA_AP_DUNG'' AND p.luc_phan_hoi<=x.luc_xac_nhan AND p.luc_xu_ly<=x.luc_xac_nhan
AND x.gio_check_in_thong_bao=cu.gio_check_in_thong_bao AND x.tong_gia_chot=cu.tong_gia_chot AND x.tong_gia_chot=p.tong_gia_de_xuat AND x.muc_coc_chot=cu.muc_coc_chot
AND NOT EXISTS(SELECT x.ma_goi,x.don_gia_dem_chot EXCEPT SELECT cu.ma_goi,cu.don_gia_dem_chot)
AND NOT EXISTS(SELECT x.ma_goi,x.don_gia_dem_chot EXCEPT SELECT p.ma_goi_de_xuat,p.don_gia_dem_de_xuat)
AND NOT EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON moi WHERE moi.ma_don=x.ma_don AND moi.lan_xac_nhan>x.lan_xac_nhan);');
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_Don_TrangThai ON dbo.DON_DAT_PHONG AFTER INSERT,UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS (
    SELECT 1 FROM inserted i LEFT JOIN deleted d ON i.ma_don=d.ma_don
    WHERE i.trang_thai=''DA_XAC_NHAN'' AND (d.ma_don IS NULL OR d.trang_thai<>''DA_XAC_NHAN'' OR ISNULL(d.ma_phong_du_kien,0)<>ISNULL(i.ma_phong_du_kien,0))
      AND (NOT EXISTS(
           SELECT 1 FROM dbo.XAC_NHAN_DON x JOIN dbo.v3_LUOT_GIU_PHONG g ON g.ma_giu=x.ma_giu
           WHERE x.ma_don=i.ma_don AND g.ma_don=i.ma_don AND g.ma_phong=i.ma_phong_du_kien
             AND g.ngay_den_giu=i.ngay_den AND g.ngay_di_giu=i.ngay_di
             AND g.ly_do_ket_thuc=''XAC_NHAN_DAT'' AND g.luc_khach_dong_y<=x.luc_xac_nhan
             AND g.luc_ket_thuc=x.luc_xac_nhan AND x.muc_coc_chot=g.muc_coc_da_bao
             AND x.tong_gia_chot=g.tong_gia_da_bao
             AND NOT EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON xx WHERE xx.ma_don=x.ma_don AND xx.lan_xac_nhan>x.lan_xac_nhan)
             AND x.muc_coc_chot<=ISNULL((SELECT SUM(CONVERT(decimal(38,0),k.so_tien_nhan)) FROM dbo.KHOAN_COC k
                      WHERE k.ma_don=i.ma_don AND k.luc_nhan<=x.luc_xac_nhan),0)
               -ISNULL((SELECT SUM(CONVERT(decimal(38,0),u.so_tien)) FROM dbo.XU_LY_COC u JOIN dbo.KHOAN_COC k ON k.ma_coc=u.ma_coc
                       WHERE k.ma_don=i.ma_don AND u.luc_xu_ly<=x.luc_xac_nhan),0)
      ) OR NOT EXISTS(SELECT 1 FROM dbo.PHONG p WHERE p.ma_phong=i.ma_phong_du_kien AND p.ma_hang=i.ma_hang AND p.trang_thai_kinh_doanh=''DANG_KINH_DOANH''))
 AND NOT EXISTS(SELECT 1 FROM dbo.v_BR_ThayTheDaChot a WHERE a.ma_don=i.ma_don AND a.ma_phong=i.ma_phong_du_kien AND a.tu_ngay_de_xuat=i.ngay_den AND a.den_ngay_de_xuat=i.ngay_di AND d.trang_thai=''DA_XAC_NHAN'')
 ) THROW 55201,N''Chưa xác nhận hợp lệ lượt giữ, phòng hoặc cọc; dùng thủ tục xác nhận TV2.'',1;
 IF EXISTS (
    SELECT 1 FROM inserted i LEFT JOIN deleted d ON i.ma_don=d.ma_don
    WHERE i.trang_thai=''DANG_O'' AND (d.ma_don IS NULL OR d.trang_thai<>''DANG_O'')
      AND (ISNULL(d.trang_thai,'''')<>''DA_XAC_NHAN'' OR NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c WHERE c.ma_don=i.ma_don AND c.gio_ra_thuc_te IS NULL))
 ) THROW 55202,N''Nhận phòng phải đi từ đơn đã xác nhận và có chặng mở.'',1;
 IF EXISTS (
    SELECT 1 FROM inserted i LEFT JOIN deleted d ON i.ma_don=d.ma_don
    WHERE i.trang_thai=''DA_TRA'' AND (d.ma_don IS NULL OR d.trang_thai<>''DA_TRA'')
      AND (ISNULL(d.trang_thai,'''')<>''DANG_O''
        OR EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c LEFT JOIN dbo.HOA_DON_PHONG h ON h.ma_chang=c.ma_chang
          OUTER APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) so
          WHERE c.ma_don=i.ma_don AND (c.gio_ra_thuc_te IS NULL OR h.luc_chot IS NULL OR ISNULL(so.con_phai_thu,1)<>0))
        OR NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c JOIN dbo.VAN_HANH_PHONG bg ON bg.ma_chang=c.ma_chang
          JOIN dbo.VAN_HANH_PHONG don ON don.ma_phieu_ban_giao=bg.ma_phieu_vh
          WHERE c.ma_don=i.ma_don AND c.gio_ra_thuc_te=i.thoi_diem_dong AND bg.ma_phong_dich IS NULL
            AND bg.luc_ban_giao=i.thoi_diem_dong))
 ) THROW 55203,N''Trả phòng cần hóa đơn đã chốt, dư nợ 0, đóng chặng và có phiếu dọn.'',1;
END;');

-- KHOAN_COC AFTER UPDATE
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_Coc_GiuCanCu ON dbo.KHOAN_COC AFTER UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON i.ma_coc=d.ma_coc
   WHERE EXISTS(SELECT i.ma_don,i.so_tien_nhan EXCEPT SELECT d.ma_don,d.so_tien_nhan))
 THROW 55205,N''Không sửa đơn hoặc số tiền của chứng từ cọc đã ghi.'',1;
END;');

-- KHOAN_THU AFTER UPDATE
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_Thu_GiuCanCu ON dbo.KHOAN_THU AFTER UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON i.ma_khoan_thu=d.ma_khoan_thu
   WHERE EXISTS(SELECT i.ma_luot,i.so_tien_thu EXCEPT SELECT d.ma_luot,d.so_tien_thu))
 THROW 55206,N''Không sửa lượt hoặc số tiền của chứng từ thu đã ghi.'',1;
END;');

-- PHAN_HOI AFTER UPDATE
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_PhanHoiSauTraPhong ON dbo.PHAN_HOI AFTER UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_phan_hoi=i.ma_phan_hoi
 WHERE EXISTS(SELECT i.ma_don,i.ma_luot EXCEPT SELECT d.ma_don,d.ma_luot)
   AND ((i.ma_don IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG o WHERE o.ma_don=i.ma_don AND o.trang_thai=''DA_TRA''))
   OR (i.ma_luot IS NOT NULL AND (NOT EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG o WHERE o.ma_luot=i.ma_luot AND o.trang_thai=''DA_TRA'')
     OR EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG o WHERE o.ma_luot=i.ma_luot AND o.trang_thai NOT IN (''DA_TRA'',''DA_HUY'',''NO_SHOW''))))))
 THROW 55221,N''Phạm vi phản hồi mới phải đã trả phòng.'',1;
END;');

-- usp_TV2_XacNhanDonLanDau
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_TV2_XacNhanDonLanDau
    @MaDon int, @MaGiu int, @MaLeTan int, @GioCheckInThongBao datetime2(0),
    @NgayGuiYeuCauDaXacMinh date = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0 OR (2 & @@OPTIONS) = 2
    BEGIN
        -- Trả lỗi qua mã RETURN để tránh làm hỏng giao dịch caller bật XACT_ABORT.
        SELECT 53000 AS ma_loi, N''TV2 cần chạy ngoài giao dịch và với IMPLICIT_TRANSACTIONS OFF.'' AS thong_bao;
        RETURN 53000;
    END;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaDon IS NULL OR @MaGiu IS NULL OR @MaLeTan IS NULL OR @GioCheckInThongBao IS NULL
        THROW 53002, N''Thiếu đơn, lượt giữ, lễ tân hoặc giờ nhận đã báo.'', 1;

    DECLARE @TaiNguyen nvarchar(255), @Khoa int, @LoiKhoa nvarchar(2048),
            @Moc datetime2(7), @LucGhi datetime2(0), @Den date, @Di date, @DenGiu date, @DiGiu date,
            @Hang int, @MaPhong int, @TrangThai varchar(24), @CocBao decimal(19,0), @TongGia decimal(19,0),
            @GiaDem decimal(19,0), @GiaGoi decimal(19,0), @Goi int, @HinhThuc varchar(12),
            @LucGiu datetime2(0), @HetHan datetime2(0), @KetThuc datetime2(0), @DongY datetime2(0),
            @MaXacNhan int, @CocCon decimal(38,0), @SoKhoanLech int;

    BEGIN TRY
        BEGIN TRANSACTION;
        SET @TaiNguyen = CONCAT(N''TV2:DON:'', @MaDon);
        EXEC @Khoa = sys.sp_getapplock
            @Resource = @TaiNguyen, @LockMode = ''Exclusive'', @LockOwner = ''Transaction'',
            @LockTimeout = 5000, @DbPrincipal = ''public'';
        IF @Khoa < 0
        BEGIN
            SET @LoiKhoa = CONCAT(N''Không lấy được khóa DON TV2. Mã sp_getapplock: '', @Khoa, N''.'');
            THROW 53001, @LoiKhoa, 1;
        END;
        SELECT @MaPhong = g.ma_phong FROM dbo.v3_LUOT_GIU_PHONG AS g
        WHERE g.ma_giu = @MaGiu AND g.ma_don = @MaDon;
        IF @MaPhong IS NULL THROW 53020, N''Lượt giữ không thuộc đơn này.'', 1;
        SET @TaiNguyen = CONCAT(N''TV2:PHONG:'', @MaPhong);
        EXEC @Khoa = sys.sp_getapplock
            @Resource = @TaiNguyen, @LockMode = ''Exclusive'', @LockOwner = ''Transaction'',
            @LockTimeout = 5000, @DbPrincipal = ''public'';
        IF @Khoa < 0
        BEGIN
            SET @LoiKhoa = CONCAT(N''Không lấy được khóa PHONG TV2. Mã sp_getapplock: '', @Khoa, N''.'');
            THROW 53001, @LoiKhoa, 1;
        END;
        SET @Moc = CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7));
        SET @LucGhi = CONVERT(datetime2(0), CONVERT(char(19), @Moc, 126), 126);
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaLeTan AND trang_thai = ''HOAT_DONG'')
            THROW 53003, N''Không tìm thấy nhân viên lễ tân đang hoạt động.'', 1;
        SELECT @Hang = ma_hang, @Den = ngay_den, @Di = ngay_di, @TrangThai = trang_thai
        FROM dbo.DON_DAT_PHONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_don = @MaDon AND loai_ky_ap_dung IS NULL AND hinh_thuc_tinh_gia IS NULL;
        IF @TrangThai IS NULL OR @TrangThai NOT IN (''CHO_KHACH_XAC_NHAN'',''CHO_LE_TAN_XAC_NHAN'')
           OR EXISTS (SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don = @MaDon)
            THROW 53021, N''Đơn đã xác nhận hoặc không ở trạng thái chờ xác nhận lần đầu.'', 1;

        SELECT @LucGiu = luc_giu, @HetHan = luc_het_han, @KetThuc = luc_ket_thuc, @DongY = luc_khach_dong_y,
               @DenGiu = ngay_den_giu, @DiGiu = ngay_di_giu, @CocBao = muc_coc_da_bao,
               @Goi = ma_goi, @GiaDem = don_gia_dem_da_bao, @GiaGoi = gia_goi_da_bao,
               @TongGia = tong_gia_da_bao, @HinhThuc = hinh_thuc_tinh_gia
        FROM dbo.v3_LUOT_GIU_PHONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_giu = @MaGiu AND ma_don = @MaDon AND ma_phong = @MaPhong;
        IF @LucGiu IS NULL OR @LucGiu > @Moc OR @Moc >= @HetHan OR @KetThuc IS NOT NULL
            THROW 53022, N''Lượt giữ hết hiệu lực. Cần kiểm tra lịch để giữ mới hoặc đề xuất phòng khác.'', 1;
        IF @DongY IS NULL OR @DongY > @Moc OR @TrangThai <> ''CHO_LE_TAN_XAC_NHAN''
            THROW 53024, N''Chưa có đồng ý hợp lệ của khách cho chính lượt giữ này.'', 1;
        IF @Den <> @DenGiu OR @Di <> @DiGiu OR @Den < CONVERT(date, @Moc)
           OR CONVERT(date, @GioCheckInThongBao) <> @Den
           OR NOT EXISTS (SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@Hang, @Den, @Di, @Moc, @MaGiu)
                          WHERE ma_phong = @MaPhong)
            THROW 53025, N''Kỳ ở, giờ nhận đã báo hoặc lịch phòng hiện không phù hợp lượt giữ.'', 1;

        DECLARE @SoDem int = DATEDIFF(day, @Den, @Di), @SoDemLe int,
                @LoaiKy varchar(12), @Mien bit;
        SELECT @SoDemLe = COUNT(*) FROM dbo.LICH_NGAY_LE WITH (HOLDLOCK)
        WHERE ngay_le >= @Den AND ngay_le < @Di AND luc_xac_nhan <= @Moc;
        IF EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE WITH (HOLDLOCK)
                   WHERE ngay_le >= @Den AND ngay_le < @Di AND luc_xac_nhan > @LucGiu)
            THROW 53023, N''Lịch lễ có thay đổi kể từ lúc giữ. Kiểm tra và báo lại cho khách.'', 1;
        SET @LoaiKy = CASE WHEN @SoDemLe > 0 THEN ''LE'' ELSE ''THUONG'' END;
        -- Ngày khách gửi theo lịch khách sạn, do lễ tân đối chiếu từ yêu cầu gốc.
        -- Không dùng giờ giữ/xác nhận thay ngày khách gửi.
        IF @NgayGuiYeuCauDaXacMinh > CONVERT(date, @LucGiu)
            THROW 53007, N''Ngày khách gửi đã xác minh không thể sau ngày giữ phòng.'', 1;
        IF @LoaiKy = ''THUONG'' AND @SoDem > 2 AND @NgayGuiYeuCauDaXacMinh IS NULL
           AND DATEDIFF(day, CONVERT(date, @LucGiu), @Den) <= 2
            THROW 53007, N''Cần lễ tân đối chiếu và nhập ngày khách gửi yêu cầu gốc.'', 1;
        SET @Mien = CASE WHEN @LoaiKy = ''THUONG'' AND
                            (@SoDem <= 2 OR DATEDIFF(day, @NgayGuiYeuCauDaXacMinh, @Den) BETWEEN 1 AND 2)
                         THEN 1 ELSE 0 END;
        -- Đối chiếu thay đổi của danh mục. Chỉ dùng giá đã lưu trên lượt giữ để lập xác nhận.
        IF @Goi IS NULL AND EXISTS
        (
            SELECT 1 FROM dbo.BANG_GIA_PHONG WITH (HOLDLOCK)
            WHERE ma_hang = @Hang AND loai_dem = CASE WHEN @SoDemLe >= @SoDem - @SoDemLe THEN ''LE'' ELSE ''THUONG'' END
              AND tu_ngay <= CONVERT(date, @Moc) AND (den_ngay IS NULL OR CONVERT(date, @LucGiu) < den_ngay)
              AND luc_cap_nhat > @LucGiu
        ) THROW 53023, N''Bảng giá có thay đổi kể từ lúc giữ. Kiểm tra và báo lại cho khách.'', 1;
        IF @Goi IS NOT NULL AND NOT EXISTS
        (
            SELECT 1 FROM dbo.GOI_LUU_TRU WITH (HOLDLOCK)
            WHERE ma_goi = @Goi AND ma_hang = @Hang AND trang_thai_mo_ban = ''MO_BAN''
              AND gia_goi = @GiaGoi AND (so_dem_co_dinh IS NULL OR so_dem_co_dinh = @SoDem)
        ) THROW 53023, N''Điều kiện gói đã thay đổi. Kiểm tra và báo lại cho khách.'', 1;
        IF @CocBao <> dbo.ufn_TV2_TinhMucCocBao(@TongGia, @LoaiKy, @Mien)
            THROW 53023, N''Mức cọc đã báo không khớp chính sách. Cần báo lại cho khách.'', 1;

        -- BR24–25. Mỗi xử lý HOAN, CAN_TRU hoặc GIU_LAI làm giảm chính khoản cọc nguồn.
        SELECT @CocCon = COALESCE(SUM(so_tien_nhan - da_xu_ly), 0),
               @SoKhoanLech = COALESCE(SUM(CASE WHEN da_xu_ly > so_tien_nhan OR sai_don > 0 THEN 1 ELSE 0 END), 0)
        FROM
        (
            SELECT k.ma_coc, CONVERT(decimal(38,0), k.so_tien_nhan) AS so_tien_nhan,
                   SUM(CONVERT(decimal(38,0), COALESCE(u.so_tien, 0))) AS da_xu_ly,
                   SUM(CASE WHEN x.ma_don <> k.ma_don THEN 1 ELSE 0 END) AS sai_don
            FROM dbo.KHOAN_COC AS k WITH (HOLDLOCK)
            LEFT JOIN dbo.XU_LY_COC AS u WITH (HOLDLOCK) ON u.ma_coc = k.ma_coc AND u.luc_xu_ly <= @Moc
            LEFT JOIN dbo.XAC_NHAN_DON AS x ON x.ma_xac_nhan = u.ma_xac_nhan
            WHERE k.ma_don = @MaDon AND k.luc_nhan <= @Moc
            GROUP BY k.ma_coc, k.so_tien_nhan
        ) AS CacKhoan;
        IF @SoKhoanLech > 0
            THROW 53026, N''Dữ liệu xử lý cọc bị lệch đơn hoặc vượt khoản gốc. Cần TV4 đối soát.'', 1;
        IF @CocCon < @CocBao
            THROW 53027, N''Cọc thực nhận còn sử dụng được của đơn chưa đủ.'', 1;

        -- Đọc lại đồng hồ sau khi đối soát để không chuyển lượt đã hết hạn trong lúc kiểm tra.
        SET @Moc = CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7));
        SET @LucGhi = CONVERT(datetime2(0), CONVERT(char(19), @Moc, 126), 126);
        IF @Moc >= @HetHan
            THROW 53022, N''Lượt giữ hết hiệu lực. Cần kiểm tra lịch để giữ mới hoặc đề xuất phòng khác.'', 1;

        -- Thứ tự này tương thích kiểm tra cũ của 015 và 017.
        UPDATE dbo.DON_DAT_PHONG
        SET hinh_thuc_tinh_gia = @HinhThuc, loai_ky_ap_dung = @LoaiKy, mien_coc_ap_dung = @Mien
        WHERE ma_don = @MaDon;
        INSERT dbo.XAC_NHAN_DON
            (ma_don, lan_xac_nhan, ma_giu, luc_xac_nhan, ma_nv_xac_nhan, gio_check_in_thong_bao,
             ma_goi, don_gia_dem_chot, tong_gia_chot, muc_coc_chot)
        VALUES (@MaDon, 1, @MaGiu, @LucGhi, @MaLeTan, @GioCheckInThongBao,
                @Goi, @GiaDem, @TongGia, @CocBao);
        SET @MaXacNhan = CONVERT(int, SCOPE_IDENTITY());
        UPDATE dbo.LUOT_GIU_PHONG
        SET gio_dong_som = @LucGhi, ly_do_ket_thuc = ''XAC_NHAN_DAT''
        WHERE ma_giu = @MaGiu;
        UPDATE dbo.DON_DAT_PHONG
        SET trang_thai = ''DA_XAC_NHAN'', ma_phong_du_kien = @MaPhong
        WHERE ma_don = @MaDon;
        COMMIT TRANSACTION;

        SELECT @MaXacNhan AS ma_xac_nhan, @MaGiu AS ma_giu, @CocBao AS muc_coc_chot, @CocCon AS coc_con_su_dung;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;');

-- usp_TV2_CheckInTrucTiep
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_TV2_CheckInTrucTiep
    @MaDon int, @MaLeTan int, @MaLienHeTuXa int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT <> 0 OR (2 & @@OPTIONS) = 2
    BEGIN
        -- Trả lỗi qua mã RETURN để tránh làm hỏng giao dịch caller bật XACT_ABORT.
        SELECT 53000 AS ma_loi, N''TV2 cần chạy ngoài giao dịch và với IMPLICIT_TRANSACTIONS OFF.'' AS thong_bao;
        RETURN 53000;
    END;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF @MaDon IS NULL OR @MaLeTan IS NULL THROW 53002, N''Thiếu mã đơn hoặc lễ tân.'', 1;

    DECLARE @TaiNguyen nvarchar(255), @Khoa int, @LoiKhoa nvarchar(2048),
            @MaPhong int, @Hang int, @Den date, @Di date, @Moc datetime2(7), @LucGhi datetime2(0),
            @HinhThuc varchar(12), @MaXacNhan int, @DaBao datetime2(0), @GiaDem decimal(19,0),
            @Goi int, @PhieuBanGiao int, @MaChang int, @GioChuan datetime2(0);
    BEGIN TRY
        BEGIN TRANSACTION;
        SET @TaiNguyen = CONCAT(N''TV2:DON:'', @MaDon);
        EXEC @Khoa = sys.sp_getapplock
            @Resource = @TaiNguyen, @LockMode = ''Exclusive'', @LockOwner = ''Transaction'',
            @LockTimeout = 5000, @DbPrincipal = ''public'';
        IF @Khoa < 0
        BEGIN
            SET @LoiKhoa = CONCAT(N''Không lấy được khóa DON TV2. Mã sp_getapplock: '', @Khoa, N''.'');
            THROW 53001, @LoiKhoa, 1;
        END;
        SELECT @MaPhong = ma_phong_du_kien FROM dbo.DON_DAT_PHONG WHERE ma_don = @MaDon;
        IF @MaPhong IS NULL THROW 53030, N''Đơn chưa có phòng đã giao.'', 1;
        SET @TaiNguyen = CONCAT(N''TV2:PHONG:'', @MaPhong);
        EXEC @Khoa = sys.sp_getapplock
            @Resource = @TaiNguyen, @LockMode = ''Exclusive'', @LockOwner = ''Transaction'',
            @LockTimeout = 5000, @DbPrincipal = ''public'';
        IF @Khoa < 0
        BEGIN
            SET @LoiKhoa = CONCAT(N''Không lấy được khóa PHONG TV2. Mã sp_getapplock: '', @Khoa, N''.'');
            THROW 53001, @LoiKhoa, 1;
        END;
        SET @Moc = CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7));
        SET @LucGhi = CONVERT(datetime2(0), CONVERT(char(19), @Moc, 126), 126);
        IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaLeTan AND trang_thai = ''HOAT_DONG'')
            THROW 53003, N''Không tìm thấy nhân viên lễ tân đang hoạt động.'', 1;
        IF EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don = @MaDon AND gio_ra_thuc_te IS NULL)
            THROW 53031, N''Đơn đã có chặng mở.'', 1;
        SELECT @Hang = ma_hang, @Den = ngay_den, @Di = ngay_di, @HinhThuc = hinh_thuc_tinh_gia
        FROM dbo.DON_DAT_PHONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_don = @MaDon AND trang_thai = ''DA_XAC_NHAN'' AND ma_phong_du_kien = @MaPhong
          AND loai_ky_ap_dung IS NOT NULL AND mien_coc_ap_dung IS NOT NULL;
        IF @Hang IS NULL OR EXISTS (SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don = @MaDon)
            THROW 53030, N''Đơn không đủ điều kiện mở chặng nhận phòng đầu tiên.'', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.PHONG
                       WHERE ma_phong = @MaPhong AND (ma_hang = @Hang OR EXISTS(SELECT 1 FROM dbo.v_BR_ThayTheDaChot a WHERE a.ma_don=@MaDon AND a.ma_phong=@MaPhong AND a.tu_ngay_de_xuat=@Den AND a.den_ngay_de_xuat=@Di)) AND trang_thai_kinh_doanh = ''DANG_KINH_DOANH'')
            THROW 53032, N''Phòng đã giao sai hạng hoặc ngừng kinh doanh.'', 1;

        SELECT TOP (1) @MaXacNhan = x.ma_xac_nhan, @DaBao = x.gio_check_in_thong_bao,
                       @GiaDem = x.don_gia_dem_chot, @Goi = x.ma_goi
        FROM dbo.XAC_NHAN_DON AS x WITH (HOLDLOCK)
        WHERE x.ma_don = @MaDon AND x.luc_xac_nhan <= @Moc
        ORDER BY x.lan_xac_nhan DESC, x.luc_xac_nhan DESC, x.ma_xac_nhan DESC;
        IF @MaXacNhan IS NULL OR @HinhThuc IS NULL
           OR (@HinhThuc = ''THEO_DEM'' AND (@GiaDem IS NULL OR @Goi IS NOT NULL))
           OR (@HinhThuc = ''THEO_GOI'' AND (@GiaDem IS NOT NULL OR @Goi IS NULL))
           OR NOT EXISTS
           (
               SELECT 1 FROM dbo.XAC_NHAN_DON AS x
               LEFT JOIN dbo.v3_LUOT_GIU_PHONG AS g ON g.ma_giu = x.ma_giu AND g.ma_don = x.ma_don
               LEFT JOIN dbo.v_VD_PhuongAnTheoDon AS pa ON pa.ma_phuong_an = x.ma_phuong_an AND pa.ma_don = x.ma_don
               WHERE x.ma_xac_nhan = @MaXacNhan
                 AND (g.ma_phong = @MaPhong AND g.ngay_den_giu = @Den AND g.ngay_di_giu = @Di
                      AND g.ly_do_ket_thuc = ''XAC_NHAN_DAT'' AND g.luc_khach_dong_y <= x.luc_xac_nhan
                      AND g.luc_ket_thuc = x.luc_xac_nhan AND g.tong_gia_da_bao = x.tong_gia_chot
                      AND g.muc_coc_da_bao = x.muc_coc_chot
                      AND (g.ma_goi = x.ma_goi OR g.ma_goi IS NULL AND x.ma_goi IS NULL)
                      OR pa.ma_phong_de_xuat = @MaPhong AND pa.tu_ngay_de_xuat = @Den AND pa.den_ngay_de_xuat = @Di
                      AND pa.ket_qua_phan_hoi = ''DONG_Y'' AND pa.ket_qua_ap_dung = ''DA_AP_DUNG''
                      AND pa.luc_phan_hoi <= x.luc_xac_nhan AND pa.luc_xu_ly <= @Moc
                      AND EXISTS (SELECT 1 FROM dbo.v3_PHUONG_AN_DOI_PHONG AS a WHERE a.ma_phuong_an=pa.ma_phuong_an AND a.tong_gia_de_xuat=x.tong_gia_chot)
                      AND (pa.ma_goi_de_xuat = x.ma_goi OR pa.ma_goi_de_xuat IS NULL AND x.ma_goi IS NULL))
           ) THROW 53033, N''Không xác minh được bản xác nhận đang áp dụng cho phòng và kỳ của đơn.'', 1;

        SET @GioChuan = DATEADD(hour, 14, CONVERT(datetime2(0), @Den));
        IF @Moc < @GioChuan OR @Moc < @DaBao OR CONVERT(date, @Moc) >= @Di
            THROW 53034, N''Ngoài giờ nhận đã xác minh hoặc kỳ đã hết. Cần xử lý riêng.'', 1;
        IF @Moc >= DATEADD(hour, 12, @GioChuan)
            THROW 53035, N''Đã hết hạn nhận phòng theo mốc 12 giờ của BR26.'', 1;
        -- Giờ hẹn phục vụ liên lạc/no-show, không chặn khách có mặt khi đơn còn hiệu lực.

        IF EXISTS
        (
            SELECT 1
            FROM dbo.CHANG_LUU_TRU AS c
            JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
            OUTER APPLY
            (
                SELECT TOP (1) v.ma_phong_dich
                FROM dbo.v3_VAN_HANH_PHONG AS v
                WHERE d.hinh_thuc_tinh_gia = ''THEO_GOI'' AND v.loai_ban_giao = ''CHUYEN_PHONG''
                  AND v.ma_chang = c.ma_chang AND v.ma_chang_dich = c.ma_chang
                  AND v.luc_ban_giao <= @Moc
                ORDER BY v.lan_ban_giao DESC, v.luc_ban_giao DESC, v.ma_phieu_vh DESC
            ) AS bg
            WHERE c.gio_vao_thuc_te <= @Moc AND (c.gio_ra_thuc_te IS NULL OR @Moc < c.gio_ra_thuc_te)
              AND COALESCE(bg.ma_phong_dich, c.ma_phong) = @MaPhong
        ) THROW 53037, N''Phòng thực tế đang có khách.'', 1;

        IF EXISTS
        (
            SELECT 1 FROM dbo.v3_VAN_HANH_PHONG AS v
            LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
            WHERE v.loai_phieu = ''BT'' AND v.trang_thai = ''CHAN_LICH'' AND v.luc_lap <= @Moc
              AND COALESCE(v.ma_phong, s.ma_phong) = @MaPhong
              AND v.tu_ngay < @Di AND CONVERT(date, @Moc) < v.den_ngay
        ) THROW 53038, N''Phòng bị chặn bảo trì trong kỳ còn lại.'', 1;

        SELECT TOP (1) @PhieuBanGiao = v.ma_phieu_vh
        FROM dbo.v3_VAN_HANH_PHONG AS v
        LEFT JOIN dbo.SU_CO_PHONG AS s ON s.ma_su_co = v.ma_su_co
        WHERE v.loai_phieu = ''BAN_GIAO'' AND COALESCE(v.ma_phong, s.ma_phong) = @MaPhong
          AND v.luc_ban_giao <= @Moc
        ORDER BY v.luc_ban_giao DESC, v.ma_phieu_vh DESC;
        IF NOT EXISTS
        (
            SELECT 1 FROM dbo.v3_VAN_HANH_PHONG AS don
            JOIN dbo.v3_VAN_HANH_PHONG AS bg ON bg.ma_phieu_vh = don.ma_phieu_ban_giao
            WHERE bg.ma_phieu_vh = @PhieuBanGiao
              AND don.loai_phieu = ''DON'' AND don.trang_thai = ''DA_DON''
              AND don.luc_hoan_tat >= bg.luc_ban_giao AND don.luc_hoan_tat <= @Moc
              AND NOT EXISTS
              (
                  SELECT 1 FROM dbo.CHANG_LUU_TRU AS c
                  WHERE c.ma_phong = @MaPhong AND c.gio_vao_thuc_te > bg.luc_ban_giao
                    AND c.gio_vao_thuc_te <= @Moc
              )
              AND NOT EXISTS
              (
                  SELECT 1 FROM dbo.v3_VAN_HANH_PHONG AS v
                  WHERE v.loai_ban_giao = ''CHUYEN_PHONG'' AND v.ma_phong_dich = @MaPhong
                    AND v.luc_ban_giao > bg.luc_ban_giao AND v.luc_ban_giao <= @Moc
              )
        ) THROW 53039, N''Chưa có chứng cứ phòng đã dọn sau lần sử dụng gần nhất.'', 1;

        -- Có thể đã chờ khóa trong lúc kiểm tra phòng; xét hạn lại ngay trước khi mở chặng.
        SET @Moc = CAST(SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'' AS datetime2(7));
        IF @Moc >= DATEADD(hour, 12, @GioChuan)
            THROW 53035, N''Đã hết hạn nhận phòng theo mốc 12 giờ của BR26.'', 1;
        IF CONVERT(date, @Moc) >= @Di
            THROW 53034, N''Kỳ ở đã hết. Cần xử lý riêng.'', 1;
        SET @LucGhi = CONVERT(datetime2(0), CONVERT(char(19), @Moc, 126), 126);

        IF @MaLienHeTuXa IS NOT NULL AND NOT EXISTS(
          SELECT 1 FROM dbo.LICH_SU_LIEN_HE WITH(UPDLOCK,HOLDLOCK)
          WHERE ma_lien_he=@MaLienHeTuXa AND ma_don=@MaDon AND ket_qua=''DONG_Y_NHAN_TU_XA''
          AND thoi_diem_lien_he BETWEEN (SELECT luc_xac_nhan FROM dbo.XAC_NHAN_DON WHERE ma_xac_nhan=@MaXacNhan) AND @Moc)
          THROW 55330,N''Thiếu xác nhận nhận từ xa của khách cho đơn và lần xác nhận hiện hành.'',1;
        INSERT dbo.CHANG_LUU_TRU
            (ma_don, ma_phong, tu_dem, den_dem, don_gia_ap_dung,
             gio_vao_thuc_te, hinh_thuc_bat_dau, ma_nv_mo)
        VALUES (@MaDon, @MaPhong, @Den, @Di, @GiaDem, @LucGhi, CASE WHEN @MaLienHeTuXa IS NULL THEN ''TRUC_TIEP'' ELSE ''TU_XA'' END, @MaLeTan);
        SET @MaChang = CONVERT(int, SCOPE_IDENTITY());
        UPDATE dbo.DON_DAT_PHONG SET trang_thai = ''DANG_O'' WHERE ma_don = @MaDon;
        COMMIT TRANSACTION;

        SELECT @MaChang AS ma_chang, @MaXacNhan AS ma_xac_nhan, @MaPhong AS ma_phong, @LucGhi AS gio_vao_thuc_te;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;');

-- usp_TV5_DoiHangPhong
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_TV5_DoiHangPhong
    @MaPhong    int,
    @MaHangMoi  int,
    @MaNhanVien int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaPhong IS NULL OR @MaHangMoi IS NULL OR @MaNhanVien IS NULL
        THROW 55001, N''Thiếu tham số bắt buộc.'', 1;

    DECLARE @Bay datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
    DECLARE @HomNay date = CONVERT(date, @Bay);
    DECLARE @KhoaTen nvarchar(255) = CONCAT(N''TV2:PHONG:'', @MaPhong);
    DECLARE @KetQuaKhoa int, @HangCu int;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @KetQuaKhoa = sys.sp_getapplock @Resource = @KhoaTen, @LockMode = ''Exclusive'',
                                             @LockOwner = ''Transaction'', @LockTimeout = 5000,
                                             @DbPrincipal = ''public'';
        IF @KetQuaKhoa < 0
            THROW 55000, N''Phòng đang được lễ tân/vận hành thao tác, thử lại sau.'', 1;

        IF dbo.ufn_TV5_CapQuyen(@MaNhanVien, @Bay) < 2
            THROW 55003, N''Chỉ quản lý đang có hiệu lực mới được đổi hạng phòng.'', 1;

        -- UPDLOCK: đọc và giữ khóa sửa trên dòng phòng tới cuối giao dịch.
        SELECT @HangCu = ma_hang FROM dbo.PHONG WITH (UPDLOCK, HOLDLOCK) WHERE ma_phong = @MaPhong;
        IF @HangCu IS NULL
            THROW 55011, N''Phòng không tồn tại.'', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.HANG_PHONG WHERE ma_hang = @MaHangMoi)
            THROW 55004, N''Hạng phòng mới không tồn tại.'', 1;
        IF @HangCu = @MaHangMoi
            THROW 55012, N''Phòng đã thuộc hạng này.'', 1;

        IF EXISTS (SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_phong = @MaPhong)
            THROW 55013, N''Phòng đang có khách ở.'', 1;

        IF EXISTS (SELECT 1 FROM dbo.v3_LUOT_GIU_PHONG
                   WHERE ma_phong = @MaPhong AND luc_ket_thuc IS NULL
                     AND luc_giu <= @Bay AND @Bay < luc_het_han)
            THROW 55014, N''Phòng đang có lượt giữ 30 phút còn hiệu lực.'', 1;

        IF EXISTS (SELECT 1 FROM dbo.DON_DAT_PHONG
                   WHERE ma_phong_du_kien = @MaPhong
                     AND trang_thai IN (''CHO_KHACH_XAC_NHAN'', ''CHO_LE_TAN_XAC_NHAN'', ''DA_XAC_NHAN''))
            THROW 55015, N''Phòng đã được xếp cho đơn chưa nhận phòng.'', 1;

        IF EXISTS (SELECT 1 FROM dbo.VAN_HANH_PHONG AS v
                   LEFT JOIN dbo.SU_CO_PHONG AS sc ON sc.ma_su_co = v.ma_su_co
                   WHERE COALESCE(v.ma_phong, sc.ma_phong) = @MaPhong
                     AND v.tu_ngay IS NOT NULL AND v.trang_thai = ''CHAN_LICH''
                     AND v.den_ngay > @HomNay)
            THROW 55016, N''Phòng đang hoặc sắp bảo trì.'', 1;

        -- Báo cho trigger audit biết ai thực hiện (bảng PHONG không có cột người sửa).
        EXEC sys.sp_set_session_context @key = N''ma_nhan_vien'', @value = @MaNhanVien;

        UPDATE dbo.PHONG SET ma_hang = @MaHangMoi WHERE ma_phong = @MaPhong;   -- TR_TV5_PHONG_audit chạy ở đây

        EXEC sys.sp_set_session_context @key = N''ma_nhan_vien'', @value = NULL;
        COMMIT TRANSACTION;
        SELECT @MaPhong AS ma_phong, @HangCu AS hang_cu, @MaHangMoi AS hang_moi;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        EXEC sys.sp_set_session_context @key = N''ma_nhan_vien'', @value = NULL;
        THROW;
    END CATCH;
END;');

-- usp_TV5_DuyetBoiThuong
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_TV5_DuyetBoiThuong
    @MaBoiThuong int,
    @MaNhanVien  int,
    @KetQua      varchar(20),
    @MaVoucher   varchar(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @MaBoiThuong IS NULL OR @MaNhanVien IS NULL OR @KetQua IS NULL
        THROW 55001, N''Thiếu tham số bắt buộc.'', 1;
    IF @KetQua NOT IN (''DA_DUYET'', ''TU_CHOI'')
        THROW 55002, N''Kết quả chỉ nhận DA_DUYET hoặc TU_CHOI.'', 1;

    DECLARE @Bay datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
    DECLARE @TrangThai varchar(20), @Loai varchar(12), @MaDon int, @MaPhanHoi int;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF dbo.ufn_TV5_CapQuyen(@MaNhanVien, @Bay) < 2
            THROW 55003, N''Chỉ quản lý đang có hiệu lực mới được duyệt bồi thường (BR36).'', 1;

        -- Đọc hồ sơ và khóa dòng: hai quản lý bấm duyệt cùng lúc thì người sau thấy trạng thái đã đổi.
        SELECT @TrangThai = trang_thai, @Loai = loai_ho_tro, @MaDon = ma_don, @MaPhanHoi = ma_phan_hoi
        FROM dbo.v3_BOI_THUONG_SU_CO WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_boi_thuong = @MaBoiThuong;

        IF @TrangThai IS NULL
            THROW 55021, N''Hồ sơ bồi thường không tồn tại.'', 1;
        IF @TrangThai <> ''CHO_DUYET''
            THROW 55022, N''Hồ sơ đã được xử lý, không duyệt lại.'', 1;

        IF @Loai = ''VOUCHER'' AND @KetQua = ''DA_DUYET'' AND (@MaVoucher IS NULL OR LEN(@MaVoucher) = 0)
            THROW 55023, N''Duyệt voucher phải có mã voucher.'', 1;
        IF @Loai = ''BOI_THUONG'' AND @MaVoucher IS NOT NULL
            THROW 55024, N''Hồ sơ bồi thường tiền không có mã voucher.'', 1;
        IF @MaVoucher IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.BOI_THUONG_SU_CO WHERE ma_voucher = @MaVoucher)
            THROW 55025, N''Mã voucher đã được dùng.'', 1;

        -- BR39: hỗ trợ theo phản hồi phải đúng đơn/lượt của phản hồi.
        IF @MaPhanHoi IS NOT NULL AND NOT EXISTS
        (
            SELECT 1
            FROM dbo.PHAN_HOI AS ph
            JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = @MaDon
            WHERE ph.ma_phan_hoi = @MaPhanHoi
              AND (ph.ma_don = d.ma_don OR ph.ma_luot = d.ma_luot)
        )
            THROW 55026, N''Đơn được hỗ trợ không thuộc phản hồi của khách.'', 1;

        UPDATE dbo.BOI_THUONG_SU_CO
        SET trang_thai  = @KetQua,
            ma_nv_duyet = @MaNhanVien,
            luc_duyet   = @Bay,
            ma_voucher  = CASE WHEN @KetQua = ''DA_DUYET'' THEN @MaVoucher END
        WHERE ma_boi_thuong = @MaBoiThuong;          -- TR_TV5_BOI_THUONG_audit chạy ở đây

        COMMIT TRANSACTION;
        SELECT @MaBoiThuong AS ma_boi_thuong, @KetQua AS trang_thai_moi;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;');

-- usp_BR_TraPhong @MaDon int,@MaLeTan int
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.core_BR_Tra @MaDon int,@MaLeTan int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 -- Giao dịch con do thủ tục công khai kiểm soát.
 DECLARE @Phong int,@Chang int,@Khoa int,@TaiNguyen nvarchar(255),@Luc datetime2(0),@Lan int,@Phieu int;
 BEGIN TRY
 BEGIN TRAN;
 SET @TaiNguyen=CONCAT(N''TV2:DON:'',@MaDon);
 EXEC @Khoa=sys.sp_getapplock @Resource=@TaiNguyen,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @Khoa<0 THROW 55211,N''Không khóa được đơn.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaLeTan AND trang_thai=''HOAT_DONG'')
   THROW 55212,N''Cần nhân viên đang hoạt động.'',1;
 SELECT @Phong=ma_phong,@Chang=ma_chang FROM dbo.v_TV2_PhongDangO WHERE ma_don=@MaDon;
 IF @Phong IS NULL OR @Chang IS NULL THROW 55213,N''Đơn không có chặng đang ở.'',1;
 SET @TaiNguyen=CONCAT(N''TV2:PHONG:'',@Phong);
 EXEC @Khoa=sys.sp_getapplock @Resource=@TaiNguyen,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @Khoa<0 THROW 55211,N''Không khóa được phòng.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_don=@MaDon AND ma_chang=@Chang AND ma_phong=@Phong)
   THROW 55213,N''Phòng đang ở vừa thay đổi, hãy thử lại.'',1;
 SET @Luc=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 IF EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c LEFT JOIN dbo.HOA_DON_PHONG h WITH (UPDLOCK,HOLDLOCK) ON h.ma_chang=c.ma_chang
       OUTER APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) so
       WHERE c.ma_don=@MaDon AND (h.luc_chot IS NULL OR ISNULL(so.con_phai_thu,1)<>0))
   THROW 55214,N''Còn nợ hoặc có hóa đơn chưa chốt.'',1;
 UPDATE dbo.CHANG_LUU_TRU SET gio_ra_thuc_te=@Luc,ma_nv_dong=@MaLeTan WHERE ma_chang=@Chang AND gio_ra_thuc_te IS NULL;
 IF @@ROWCOUNT<>1 THROW 55213,N''Chặng đã thay đổi.'',1;
 SELECT @Lan=ISNULL(MAX(lan_ban_giao),0)+1 FROM dbo.VAN_HANH_PHONG WITH (UPDLOCK,HOLDLOCK) WHERE ma_chang=@Chang;
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao)
 VALUES(@Phong,@Chang,@MaLeTan,@Luc,@Lan,@Luc);
 SET @Phieu=CONVERT(int,SCOPE_IDENTITY());
 INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai) VALUES(@Phieu,@MaLeTan,@Luc,''CHO_DON'');
 UPDATE dbo.DON_DAT_PHONG SET trang_thai=''DA_TRA'',thoi_diem_dong=@Luc,ly_do_dong=''TRA_PHONG'',ma_nv_dong=@MaLeTan
 WHERE ma_don=@MaDon AND trang_thai=''DANG_O'';
 IF @@ROWCOUNT<>1 THROW 55213,N''Đơn đã thay đổi.'',1;
 COMMIT;
 SELECT @MaDon AS ma_don,@Chang AS ma_chang,@Phieu AS ma_ban_giao;
 END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
 END CATCH;
END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_TraPhong @MaDon int,@MaLeTan int
AS BEGIN SET NOCOUNT ON; IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55210,N''Mở tab không có giao dịch trước khi trả phòng.'',1;
 DECLARE @ketqua int; EXEC @ketqua=dbo.core_BR_Tra @MaDon,@MaLeTan; RETURN @ketqua; END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.sp_TV3_TiepNhanCongViec @MaPhieuVH int,@MaNhanVien int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
 BEGIN TRAN;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WITH (UPDLOCK,HOLDLOCK) WHERE ma_nhan_vien=@MaNhanVien AND trang_thai=''HOAT_DONG'')
 THROW 55231,N''Nhân viên phụ trách không hoạt động.'',1;
 -- Mô hình hiện tại chỉ cho gán người phụ trách trên phiếu dọn.
 UPDATE dbo.VAN_HANH_PHONG SET ma_nv_phu_trach=@MaNhanVien,trang_thai=''DANG_DON''
 WHERE ma_phieu_vh=@MaPhieuVH AND ma_phieu_ban_giao IS NOT NULL AND trang_thai=''CHO_DON'' AND luc_hoan_tat IS NULL;
 IF @@ROWCOUNT<>1 THROW 55232,N''Phiếu không ở trạng thái chờ dọn.'',1;
 COMMIT;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_Phong_DoiHang ON dbo.PHONG AFTER UPDATE
AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @Phong int,@N int,@Khoa int,@KhoaPhong nvarchar(255),
         @Moc datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 SELECT @Phong=MAX(i.ma_phong),@N=COUNT(*) FROM inserted i JOIN deleted d ON i.ma_phong=d.ma_phong WHERE i.ma_hang<>d.ma_hang;
 IF @N=0 RETURN;
 IF @N>1 THROW 55241,N''Đổi hạng từng phòng để kiểm tra lịch.'',1;
 SET @KhoaPhong=CONCAT(N''TV2:PHONG:'',@Phong);
 EXEC @Khoa=sys.sp_getapplock @Resource=@KhoaPhong,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @Khoa<0 THROW 55241,N''Không lấy được khóa phòng khi đổi hạng.'',1;
 IF EXISTS(SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_phong=@Phong)
 OR EXISTS(SELECT 1 FROM dbo.v3_LUOT_GIU_PHONG WHERE ma_phong=@Phong AND luc_giu<=@Moc AND luc_het_han>@Moc
          AND (luc_ket_thuc IS NULL OR luc_ket_thuc>@Moc))
 OR EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG WHERE ma_phong_du_kien=@Phong AND trang_thai IN (''CHO_KHACH_XAC_NHAN'',''CHO_LE_TAN_XAC_NHAN'',''DA_XAC_NHAN''))
 OR EXISTS(SELECT 1 FROM dbo.VAN_HANH_PHONG v LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=v.ma_su_co
         WHERE COALESCE(v.ma_phong,s.ma_phong)=@Phong AND v.trang_thai=''CHAN_LICH'' AND v.den_ngay>CONVERT(date,@Moc))
 THROW 55242,N''Phòng đang có khách hoặc đã có lịch; không đổi hạng.'',1;
 INSERT dbo.NHAT_KY_KIEM_TOAN(thoi_diem,tai_khoan_thuc_hien,ma_nhan_vien,hanh_dong,doi_tuong,khoa_ban_ghi,truoc_thay_doi,sau_thay_doi)
 SELECT @Moc,ORIGINAL_LOGIN(),(SELECT ma_nhan_vien FROM dbo.NHAN_VIEN WHERE sql_login=ORIGINAL_LOGIN()),
  ''DOI_HANG_PHONG'',N''dbo.PHONG'',CONVERT(nvarchar(15),i.ma_phong),
  (SELECT d.ma_hang FOR JSON PATH,WITHOUT_ARRAY_WRAPPER),(SELECT i.ma_hang FOR JSON PATH,WITHOUT_ARRAY_WRAPPER)
 FROM inserted i JOIN deleted d ON d.ma_phong=i.ma_phong WHERE i.ma_hang<>d.ma_hang;
END;');
 -- Các vai minh họa: chỉ cấp EXECUTE theo nhiệm vụ, không cấp tài khoản/mật khẩu.
 IF DATABASE_PRINCIPAL_ID(N'br_le_tan') IS NULL CREATE ROLE br_le_tan AUTHORIZATION dbo;
 IF DATABASE_PRINCIPAL_ID(N'br_thu_ngan') IS NULL CREATE ROLE br_thu_ngan AUTHORIZATION dbo;
 IF DATABASE_PRINCIPAL_ID(N'br_van_hanh') IS NULL CREATE ROLE br_van_hanh AUTHORIZATION dbo;
 IF DATABASE_PRINCIPAL_ID(N'br_quan_ly') IS NULL CREATE ROLE br_quan_ly AUTHORIZATION dbo;
 DENY INSERT,UPDATE,DELETE ON SCHEMA::dbo TO br_le_tan,br_thu_ngan,br_van_hanh,br_quan_ly;
 GRANT EXECUTE ON dbo.usp_TV2_GiuPhong TO br_le_tan;
 GRANT EXECUTE ON dbo.usp_TV2_XacNhanDonLanDau TO br_le_tan;
 GRANT EXECUTE ON dbo.usp_TV2_CheckInTrucTiep TO br_le_tan;
 GRANT EXECUTE ON dbo.usp_BR_TraPhong TO br_le_tan;
-- TV4 | Quyết toán cuối kỳ theo từng hóa đơn phòng của VD-3NF-2.
 EXEC(N'CREATE OR ALTER FUNCTION dbo.ufn_TV4_CocConLai (@MaCoc int)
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
END;');
 EXEC(N'CREATE OR ALTER VIEW dbo.v_TV4_ChungTuHoaDonTong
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
    WHERE x.ma_hoa_don_phong = ct.ma_hoa_don_phong
      AND x.loai_xu_ly = ''CAN_TRU''
) AS cc
OUTER APPLY
(
    SELECT SUM(CASE WHEN kt.loai_thu = ''TRA_TRUOC'' THEN p.so_tien_phan_bo END) AS tra_truoc,
           SUM(CASE WHEN kt.loai_thu = ''THU_KHI_THANH_TOAN'' THEN p.so_tien_phan_bo END) AS thu_them
    FROM dbo.PHAN_BO_THU AS p
    JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = p.ma_khoan_thu
    WHERE p.ma_hoa_don_phong = ct.ma_hoa_don_phong
) AS pb;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.core_BR_Quyet
    @MaLuot              int,
    @DanhSachHoaDon      varchar(4000),
    @MaGiaoDichThanhToan varchar(100),
    @MaNv                int,
    @SoTienThuThem       decimal(19,0) = 0,
    @MaGiaoDichThu       varchar(100)  = NULL,
    @PhuongThuc          varchar(24)   = NULL,
    @TenBenTra           nvarchar(150) = NULL,
    @MaHoaDonTong        int = NULL OUTPUT,
    @InKetQua            bit = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaHoaDonTong = NULL;

    -- Giao dịch con do thủ tục công khai kiểm soát.

    SET @SoTienThuThem = COALESCE(@SoTienThuThem, 0);
    SET @MaGiaoDichThanhToan = LTRIM(RTRIM(@MaGiaoDichThanhToan));
    SET @MaGiaoDichThu = NULLIF(LTRIM(RTRIM(@MaGiaoDichThu)), '''');

    IF @MaLuot IS NULL OR @MaNv IS NULL OR NULLIF(@MaGiaoDichThanhToan, '''') IS NULL
       OR LEN(@MaGiaoDichThanhToan) > 70 OR @SoTienThuThem < 0
        THROW 54030, N''Thiếu mã lượt, mã nhân viên, mã giao dịch thanh toán (tối đa 70 ký tự) hoặc số thu thêm âm.'', 1;

    IF @SoTienThuThem > 0 AND (@MaGiaoDichThu IS NULL OR @PhuongThuc IS NULL
                               OR @PhuongThuc NOT IN (''TIEN_MAT'', ''CHUYEN_KHOAN'', ''THE''))
        THROW 54030, N''Thu thêm cần mã giao dịch thu và phương thức TIEN_MAT, CHUYEN_KHOAN hoặc THE.'', 1;

    IF @SoTienThuThem = 0 AND (@MaGiaoDichThu IS NOT NULL OR @PhuongThuc IS NOT NULL)
        THROW 54030, N''Không thu thêm thì không truyền mã giao dịch thu hay phương thức.'', 1;

    IF @DanhSachHoaDon IS NULL
       OR EXISTS (SELECT 1 FROM STRING_SPLIT(@DanhSachHoaDon, '','')
                  WHERE COALESCE(TRY_CONVERT(int, LTRIM(RTRIM(value))), 0) <= 0)
        THROW 54030, N''Danh sách hóa đơn phải là các mã số dương, ngăn cách bằng dấu phẩy.'', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaNv AND trang_thai = ''HOAT_DONG'')
        THROW 54001, N''Nhân viên không tồn tại hoặc đã vô hiệu.'', 1;

    DECLARE @Hd TABLE
    (
        ma_hoa_don_phong int PRIMARY KEY,
        ma_don int NULL,
        ma_luot int NULL,
        luc_chot datetime2(0) NULL,
        con_lai decimal(19,0) NULL
    );
    INSERT @Hd (ma_hoa_don_phong)
    SELECT DISTINCT TRY_CONVERT(int, LTRIM(RTRIM(value))) FROM STRING_SPLIT(@DanhSachHoaDon, '','');

    DECLARE @Now datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
    DECLARE @Res nvarchar(255), @rc int, @Msg nvarchar(2048), @KetQua int = 0;
    DECLARE @MaHdtCu int, @LuotCu int, @MaDonKhoa int;
    DECLARE @H int, @DonH int, @ConLai decimal(19,0), @C int, @CocCon decimal(19,0), @Tien decimal(19,0), @Xn int;
    DECLARE @Kt int, @KtCon decimal(19,0), @ConThu decimal(19,0);

    BEGIN TRY
        BEGIN TRANSACTION;

        SET @Res = CONCAT(N''TV4:LUOT:'', @MaLuot);
        EXEC @rc = sys.sp_getapplock @Resource = @Res, @LockMode = ''Exclusive'',
                                     @LockOwner = ''Transaction'', @LockTimeout = 5000;
        IF @rc < 0 THROW 54090, N''Không lấy được khóa lượt trong 5 giây. Thử lại sau.'', 1;

        -- Gửi lại cùng mã thanh toán: chỉ trả kết quả cũ khi lượt, tập hóa đơn, số thu thêm và mã thu đều khớp.
        SELECT @MaHdtCu = ma_hoa_don_tong, @LuotCu = ma_luot
        FROM dbo.HOA_DON_TONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_giao_dich_thanh_toan = @MaGiaoDichThanhToan;

        IF @MaHdtCu IS NOT NULL
        BEGIN
            IF @LuotCu = @MaLuot
               AND NOT EXISTS (SELECT ma_hoa_don_phong FROM @Hd
                               EXCEPT SELECT ma_hoa_don_phong FROM dbo.CHI_TIET_HOA_DON_TONG WHERE ma_hoa_don_tong = @MaHdtCu)
               AND NOT EXISTS (SELECT ma_hoa_don_phong FROM dbo.CHI_TIET_HOA_DON_TONG WHERE ma_hoa_don_tong = @MaHdtCu
                               EXCEPT SELECT ma_hoa_don_phong FROM @Hd)
               AND @SoTienThuThem = (SELECT COALESCE(SUM(p.so_tien_phan_bo), 0)
                                     FROM dbo.PHAN_BO_THU AS p
                                     JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = p.ma_khoan_thu
                                     WHERE EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_TONG ct WHERE ct.ma_hoa_don_phong=p.ma_hoa_don_phong AND ct.ma_hoa_don_tong=@MaHdtCu) AND kt.loai_thu = ''THU_KHI_THANH_TOAN'')
               AND (@MaGiaoDichThu IS NULL
                    OR EXISTS (SELECT 1 FROM dbo.PHAN_BO_THU AS p
                               JOIN dbo.KHOAN_THU AS kt ON kt.ma_khoan_thu = p.ma_khoan_thu
                               WHERE EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_TONG ct WHERE ct.ma_hoa_don_phong=p.ma_hoa_don_phong AND ct.ma_hoa_don_tong=@MaHdtCu) AND kt.ma_giao_dich_thu = @MaGiaoDichThu))
            BEGIN
                SET @MaHoaDonTong = @MaHdtCu;
                SET @KetQua = 1;
            END
            ELSE
                THROW 54031, N''Mã giao dịch thanh toán đã dùng cho lần quyết toán khác dữ liệu.'', 1;
        END
        ELSE
        BEGIN
            IF @MaGiaoDichThu IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.KHOAN_THU WHERE ma_giao_dich_thu = @MaGiaoDichThu)
                THROW 54032, N''Mã giao dịch thu đã được ghi cho khoản thu khác.'', 1;

            IF NOT EXISTS (SELECT 1 FROM dbo.LUOT_LUU_TRU WHERE ma_luot = @MaLuot)
                THROW 54033, N''Lượt lưu trú không tồn tại.'', 1;

            UPDATE h
            SET ma_don = d.ma_don, ma_luot = d.ma_luot, luc_chot = hp.luc_chot
            FROM @Hd AS h
            JOIN dbo.HOA_DON_PHONG AS hp ON hp.ma_hoa_don_phong = h.ma_hoa_don_phong
            JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang = hp.ma_chang
            JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don;

            IF EXISTS (SELECT 1 FROM @Hd WHERE ma_don IS NULL)
                THROW 54033, N''Danh sách có mã hóa đơn phòng không tồn tại.'', 1;
            IF EXISTS (SELECT 1 FROM @Hd WHERE ma_luot <> @MaLuot)
                THROW 54035, N''Có hóa đơn phòng không thuộc lượt đang quyết toán (BR16).'', 1;
            IF EXISTS (SELECT 1 FROM @Hd WHERE luc_chot IS NULL)
                THROW 54034, N''Có hóa đơn phòng chưa chốt. Chốt bằng usp_TV4_ChotHoaDonPhong trước khi quyết toán.'', 1;

            -- Khóa từng đơn theo mã tăng dần sau khóa lượt để không chạy song song với nhận cọc của đơn đó.
            SET @MaDonKhoa = 0;
            WHILE 1 = 1
            BEGIN
                SELECT @MaDonKhoa = MIN(ma_don) FROM @Hd WHERE ma_don > @MaDonKhoa;
                IF @MaDonKhoa IS NULL BREAK;
                SET @Res = CONCAT(N''TV2:DON:'', @MaDonKhoa);
                EXEC @rc = sys.sp_getapplock @Resource = @Res, @LockMode = ''Exclusive'',
                                             @LockOwner = ''Transaction'', @LockTimeout = 5000;
                IF @rc < 0 THROW 54090, N''Không lấy được khóa đơn trong 5 giây. Thử lại sau.'', 1;
            END;

            UPDATE h SET con_lai = s.con_phai_thu
            FROM @Hd AS h
            CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) AS s;

            IF EXISTS (SELECT 1 FROM @Hd WHERE con_lai < 0)
                THROW 54036, N''Có hóa đơn đang âm công nợ, cần đối soát trước khi quyết toán.'', 1;

            INSERT dbo.HOA_DON_TONG (ma_luot, ma_giao_dich_thanh_toan, luc_thanh_toan, ma_nv_lap)
            VALUES (@MaLuot, @MaGiaoDichThanhToan, @Now, @MaNv);
            SET @MaHoaDonTong = SCOPE_IDENTITY();

            INSERT dbo.CHI_TIET_HOA_DON_TONG (ma_hoa_don_tong, ma_hoa_don_phong)
            SELECT @MaHoaDonTong, ma_hoa_don_phong FROM @Hd;

            -- 1) Cấn cọc: chỉ dùng cọc của chính đơn sở hữu hóa đơn (BR23), khoản nhận sớm dùng trước.
            SET @H = 0;
            WHILE 1 = 1
            BEGIN
                SELECT @H = MIN(ma_hoa_don_phong) FROM @Hd WHERE ma_hoa_don_phong > @H AND con_lai > 0;
                IF @H IS NULL BREAK;

                SELECT @DonH = ma_don, @ConLai = con_lai FROM @Hd WHERE ma_hoa_don_phong = @H;
                SET @Xn = NULL;
                SELECT TOP (1) @Xn = ma_xac_nhan FROM dbo.XAC_NHAN_DON WHERE ma_don = @DonH ORDER BY lan_xac_nhan DESC;

                SET @C = 0;
                WHILE @ConLai > 0
                BEGIN
                    SET @C = (SELECT MIN(k.ma_coc) FROM dbo.KHOAN_COC AS k
                              WHERE k.ma_don = @DonH AND k.ma_coc > @C AND dbo.ufn_TV4_CocConLai(k.ma_coc) > 0);
                    IF @C IS NULL BREAK;

                    SET @CocCon = dbo.ufn_TV4_CocConLai(@C);
                    SET @Tien = CASE WHEN @CocCon < @ConLai THEN @CocCon ELSE @ConLai END;

                    INSERT dbo.XU_LY_COC
                        (ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly,
                         ma_xac_nhan, ma_hoa_don_phong)
                    VALUES (@C, CONCAT(@MaGiaoDichThanhToan, '':C'', @C, '':H'', @H), ''CAN_TRU'', @Tien,
                            N''Cấn cọc khi quyết toán'', @Now, @MaNv, @Xn, @H);

                    SET @ConLai -= @Tien;
                END;

                UPDATE @Hd SET con_lai = @ConLai WHERE ma_hoa_don_phong = @H;
            END;

            -- 2) Tiền trả trước còn dư của lượt (BR16, AC20), khoản nhận sớm dùng trước.
            SET @H = 0;
            WHILE 1 = 1
            BEGIN
                SELECT @H = MIN(ma_hoa_don_phong) FROM @Hd WHERE ma_hoa_don_phong > @H AND con_lai > 0;
                IF @H IS NULL BREAK;

                SELECT @ConLai = con_lai FROM @Hd WHERE ma_hoa_don_phong = @H;
                WHILE @ConLai > 0
                BEGIN
                    SET @Kt = NULL;
                    SELECT TOP (1) @Kt = kt.ma_khoan_thu, @KtCon = kt.so_tien_thu - da.da_phan_bo
                    FROM dbo.KHOAN_THU AS kt
                    CROSS APPLY (SELECT COALESCE(SUM(p.so_tien_phan_bo), 0) AS da_phan_bo
                                 FROM dbo.PHAN_BO_THU AS p WHERE p.ma_khoan_thu = kt.ma_khoan_thu) AS da
                    WHERE kt.ma_luot = @MaLuot AND kt.loai_thu = ''TRA_TRUOC'' AND kt.so_tien_thu > da.da_phan_bo
                    ORDER BY kt.luc_thu, kt.ma_khoan_thu;
                    IF @Kt IS NULL BREAK;

                    SET @Tien = CASE WHEN @KtCon < @ConLai THEN @KtCon ELSE @ConLai END;
                    INSERT dbo.PHAN_BO_THU (ma_khoan_thu, ma_hoa_don_phong, so_tien_phan_bo)
                    VALUES (@Kt, @H, @Tien);
                    SET @ConLai -= @Tien;
                END;

                UPDATE @Hd SET con_lai = @ConLai WHERE ma_hoa_don_phong = @H;
            END;

            -- 3) Tiền thu thêm: không vượt phần còn nợ sau cấn cọc và trả trước, phân bổ hết trong giao dịch.
            IF @SoTienThuThem > 0
            BEGIN
                SET @ConLai = (SELECT COALESCE(SUM(con_lai), 0) FROM @Hd);
                IF @SoTienThuThem > @ConLai
                BEGIN
                    SET @Msg = CONCAT(N''Số thu thêm '', @SoTienThuThem, N''đ vượt số còn phải thu '', @ConLai,
                                      N''đ sau cấn cọc và trả trước (BR16).'');
                    THROW 54037, @Msg, 1;
                END;

                INSERT dbo.KHOAN_THU
                    (ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu, ten_ben_tra)
                VALUES (@MaLuot, @MaGiaoDichThu, ''THU_KHI_THANH_TOAN'', @SoTienThuThem, @PhuongThuc, @Now, @MaNv, @TenBenTra);
                SET @Kt = SCOPE_IDENTITY();

                SET @ConThu = @SoTienThuThem;
                SET @H = 0;
                WHILE @ConThu > 0
                BEGIN
                    SELECT @H = MIN(ma_hoa_don_phong) FROM @Hd WHERE ma_hoa_don_phong > @H AND con_lai > 0;
                    IF @H IS NULL BREAK;

                    SELECT @ConLai = con_lai FROM @Hd WHERE ma_hoa_don_phong = @H;
                    SET @Tien = CASE WHEN @ConThu < @ConLai THEN @ConThu ELSE @ConLai END;

                    INSERT dbo.PHAN_BO_THU (ma_khoan_thu, ma_hoa_don_phong, so_tien_phan_bo)
                    VALUES (@Kt, @H, @Tien);

                    UPDATE @Hd SET con_lai = con_lai - @Tien WHERE ma_hoa_don_phong = @H;
                    SET @ConThu -= @Tien;
                END;

                IF @ConThu <> 0 THROW 54038, N''Khoản thu thêm chưa được phân bổ hết.'', 1;
            END;
        END;

        IF EXISTS (SELECT 1 FROM @Hd h CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) s WHERE s.con_phai_thu <> 0) THROW 55250,N''Hóa đơn còn dư nợ sau phân bổ.'',1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    IF @InKetQua = 1
    BEGIN
        SELECT v.ma_hoa_don_tong, v.ma_giao_dich_thanh_toan, v.ma_luot,
               SUM(v.tong_phai_thu) AS chi_phi,
               SUM(v.coc_can_lan_nay) AS coc_can,
               SUM(v.tra_truoc_phan_bo_lan_nay) AS tra_truoc_da_phan_bo,
               SUM(v.thu_them_lan_nay) AS thu_them,
               SUM(v.con_phai_thu_hien_tai) AS con_phai_thu,
               CASE WHEN @KetQua = 1 THEN N''Đã quyết toán trước đó'' ELSE N''Quyết toán mới'' END AS ket_qua
        FROM dbo.v_TV4_ChungTuHoaDonTong AS v
        WHERE v.ma_hoa_don_tong = @MaHoaDonTong
        GROUP BY v.ma_hoa_don_tong, v.ma_giao_dich_thanh_toan, v.ma_luot;

        SELECT v.ma_hoa_don_phong, v.ma_don, v.so_phong, v.tong_phai_thu, v.coc_can_lan_nay,
               v.tra_truoc_phan_bo_lan_nay, v.thu_them_lan_nay, v.con_phai_thu_hien_tai
        FROM dbo.v_TV4_ChungTuHoaDonTong AS v
        WHERE v.ma_hoa_don_tong = @MaHoaDonTong
        ORDER BY v.ma_hoa_don_phong;
    END;

    RETURN @KetQua;
END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_TV4_QuyetToan
    @MaLuot              int,
    @DanhSachHoaDon      varchar(4000),
    @MaGiaoDichThanhToan varchar(100),
    @MaNv                int,
    @SoTienThuThem       decimal(19,0) = 0,
    @MaGiaoDichThu       varchar(100)  = NULL,
    @PhuongThuc          varchar(24)   = NULL,
    @TenBenTra           nvarchar(150) = NULL,
    @MaHoaDonTong        int = NULL OUTPUT,
    @InKetQua            bit = 1
AS BEGIN SET NOCOUNT ON; IF @@TRANCOUNT > 0
    BEGIN
        RAISERROR(N''54000: Gọi usp_TV4_QuyetToan ngoài giao dịch của bên gọi.'', 10, 1) WITH NOWAIT;
        RETURN 54000;
    END;
 DECLARE @ketqua int; EXEC @ketqua=dbo.core_BR_Quyet @MaLuot,@DanhSachHoaDon,@MaGiaoDichThanhToan,@MaNv,@SoTienThuThem,@MaGiaoDichThu,@PhuongThuc,@TenBenTra,@MaHoaDonTong OUTPUT,@InKetQua; RETURN @ketqua; END;');
 GRANT EXECUTE ON dbo.usp_TV4_QuyetToan TO br_thu_ngan;
 EXEC(N'CREATE OR ALTER FUNCTION dbo.ufn_BR_TyLeHoanKhiKhachHuy(@Ky varchar(12),@Gio datetime2(0),@LucHuy datetime2(7)) RETURNS decimal(3,2)
AS BEGIN RETURN CASE WHEN @Ky=''LE'' THEN 0 WHEN @Ky=''THUONG'' AND @LucHuy<=DATEADD(hour,-48,@Gio) THEN 1 WHEN @Ky=''THUONG'' AND @LucHuy<=DATEADD(hour,-24,@Gio) THEN 0.5 WHEN @Ky=''THUONG'' THEN 0 END; END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_HuyTheoYeuCauKhach @MaDon int,@MaKhach int,@MaLeTan int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55260,N''Hãy mở giao dịch riêng cho lần hủy.'',1;
 DECLARE @k int,@res nvarchar(255)=CONCAT(''TV2:DON:'',@MaDon),@tt varchar(24),@ky varchar(12),@ph int,@xn int,@gio datetime2(0),@now datetime2(7),@tyle decimal(3,2);
 BEGIN TRY
 BEGIN TRAN;
 EXEC @k=sys.sp_getapplock @Resource=@res,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @k<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaLeTan AND trang_thai=''HOAT_DONG'') THROW 55262,N''Nhân viên không hoạt động.'',1;
 SELECT @tt=d.trang_thai,@ky=d.loai_ky_ap_dung,@ph=d.ma_phong_du_kien
 FROM dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK) JOIN dbo.LUOT_LUU_TRU l ON l.ma_luot=d.ma_luot
 WHERE d.ma_don=@MaDon AND l.ma_khach=@MaKhach;
 IF @tt IS NULL OR @tt NOT IN (''CHO_XEP'',''CHO_KHACH_XAC_NHAN'',''CHO_LE_TAN_XAC_NHAN'',''DA_XAC_NHAN'')
 OR EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=@MaDon) THROW 55263,N''Đơn không thuộc khách hoặc đã qua giai đoạn hủy.'',1;
 DECLARE phong CURSOR LOCAL FAST_FORWARD FOR SELECT ma_phong FROM dbo.LUOT_GIU_PHONG WHERE ma_don=@MaDon AND ly_do_ket_thuc IS NULL UNION SELECT @ph WHERE @ph IS NOT NULL ORDER BY 1;
 OPEN phong; FETCH NEXT FROM phong INTO @ph;
 WHILE @@FETCH_STATUS=0 BEGIN
  SET @res=CONCAT(''TV2:PHONG:'',@ph);
  EXEC @k=sys.sp_getapplock @Resource=@res,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
  IF @k<0 THROW 55261,N''Phòng đang được xử lý.'',1;
  FETCH NEXT FROM phong INTO @ph;
 END;
 CLOSE phong; DEALLOCATE phong;
 SET @now=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 SELECT TOP(1) @xn=ma_xac_nhan,@gio=gio_check_in_thong_bao FROM dbo.XAC_NHAN_DON WHERE ma_don=@MaDon AND luc_xac_nhan<=@now ORDER BY lan_xac_nhan DESC;
 IF EXISTS(SELECT 1 FROM dbo.KHOAN_COC k WITH(UPDLOCK,HOLDLOCK) WHERE k.ma_don=@MaDon AND
 (@xn IS NULL OR @ky IS NULL OR EXISTS(SELECT 1 FROM dbo.XU_LY_COC x WITH(UPDLOCK,HOLDLOCK) WHERE x.ma_coc=k.ma_coc)))
 THROW 55264,N''Cọc chưa có chính sách chốt hoặc đã xử lý. Cần đối soát trước khi hủy.'',1;
 SET @tyle=dbo.ufn_BR_TyLeHoanKhiKhachHuy(@ky,@gio,@now);
 ;WITH coc AS (SELECT ma_coc,so_tien_nhan,SUM(so_tien_nhan) OVER(ORDER BY ma_coc ROWS UNBOUNDED PRECEDING) luy_ke FROM dbo.KHOAN_COC WHERE ma_don=@MaDon),
 hoan AS (SELECT *,ROUND(luy_ke*@tyle,0)-ROUND((luy_ke-so_tien_nhan)*@tyle,0) tien_hoan FROM coc)
 INSERT dbo.XU_LY_COC(ma_coc,ma_giao_dich_xu_ly,loai_xu_ly,so_tien,ly_do,luc_xu_ly,ma_nv_xu_ly,ma_xac_nhan)
 SELECT ma_coc,CONCAT(''BR-HUY:'',ma_coc,'':'',x.loai),x.loai,x.tien,N''Khách chủ động hủy trước nhận phòng'',@now,@MaLeTan,@xn
 FROM hoan CROSS APPLY(VALUES(''HOAN'',tien_hoan),(''GIU_LAI'',so_tien_nhan-tien_hoan))x(loai,tien) WHERE x.tien>0;
 UPDATE dbo.LUOT_GIU_PHONG SET ly_do_ket_thuc=CASE WHEN @now>=DATEADD(minute,30,luc_giu) THEN ''HET_HAN_GIU'' ELSE ''KHACH_HUY'' END,
 gio_dong_som=CASE WHEN @now<DATEADD(minute,30,luc_giu) THEN @now END WHERE ma_don=@MaDon AND ly_do_ket_thuc IS NULL;
 UPDATE dbo.DON_DAT_PHONG SET trang_thai=''DA_HUY'',thoi_diem_dong=@now,ly_do_dong=''KHACH_HUY'',ma_nv_dong=@MaLeTan WHERE ma_don=@MaDon;
 COMMIT;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_HuyTheoYeuCauKhach TO br_le_tan;
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_ChangNoiTiep ON dbo.CHANG_LUU_TRU AFTER INSERT
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM inserted WHERE hinh_thuc_bat_dau IN (''GIA_HAN'',''CHUYEN_PHONG'')) RETURN;
 -- Khóa đơn theo thứ tự mã để hai lần mở chặng cùng đơn cùng kiểm một lịch sử.
 DECLARE @don int,@res nvarchar(255),@rc int;
 DECLARE ds CURSOR LOCAL FAST_FORWARD FOR SELECT DISTINCT ma_don FROM inserted WHERE hinh_thuc_bat_dau IN (''GIA_HAN'',''CHUYEN_PHONG'') ORDER BY ma_don;
 OPEN ds; FETCH NEXT FROM ds INTO @don;
 WHILE @@FETCH_STATUS=0 BEGIN
  SET @res=CONCAT(''TV2:DON:'',@don);
  EXEC @rc=sys.sp_getapplock @Resource=@res,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
  IF @rc<0 THROW 55270,N''Không khóa được lịch sử chặng của đơn.'',1;
  FETCH NEXT FROM ds INTO @don;
 END;
 CLOSE ds; DEALLOCATE ds;
 IF EXISTS(
 SELECT 1 FROM inserted i JOIN dbo.DON_DAT_PHONG d ON d.ma_don=i.ma_don
 OUTER APPLY(SELECT TOP(1) c.ma_chang,c.ma_phong,c.den_dem,c.gio_ra_thuc_te FROM dbo.CHANG_LUU_TRU c WITH(UPDLOCK,HOLDLOCK)
 WHERE c.ma_don=i.ma_don AND c.ma_chang<>i.ma_chang AND c.gio_ra_thuc_te<=i.gio_vao_thuc_te
 ORDER BY c.gio_ra_thuc_te DESC,c.gio_vao_thuc_te DESC,c.ma_chang DESC) truoc
 WHERE i.hinh_thuc_bat_dau IN (''GIA_HAN'',''CHUYEN_PHONG'') AND
 (d.trang_thai<>''DANG_O'' OR ISNULL(d.hinh_thuc_tinh_gia,'''')<>''THEO_DEM'' OR truoc.ma_chang IS NULL OR truoc.den_dem<>i.tu_dem
 OR (i.hinh_thuc_bat_dau=''CHUYEN_PHONG'' AND truoc.ma_phong=i.ma_phong)
 OR EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c WHERE c.ma_don=i.ma_don AND c.ma_chang<>i.ma_chang AND c.tu_dem<i.den_dem AND i.tu_dem<c.den_dem)))
 THROW 55271,N''Chặng nối tiếp phải thuộc đơn theo đêm đang ở, nối đúng đêm và không trùng kỳ. Khi chuyển phải đổi phòng.'',1;
END;');
 -- TV2/TV4 | Chặng nối tiếp theo đêm: quy tắc trên dòng mới.
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_GiaHanCungPhong @MaPhuongAn int,@MaLeTan int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55272,N''Gia hạn cần giao dịch riêng.'',1;
 DECLARE @don int,@ph int,@chang int,@gia decimal(19,0),@tu date,@den date,@hang int,@moc datetime2(0),@ten nvarchar(255),@rc int,@moi int;
 BEGIN TRY
 BEGIN TRAN;
 SELECT @don=ma_don FROM dbo.v_VD_PhuongAnTheoDon WHERE ma_phuong_an=@MaPhuongAn;
 IF @don IS NULL THROW 55273,N''Chưa có phương án gia hạn.'',1;
 SET @ten=CONCAT(''TV2:DON:'',@don);
 EXEC @rc=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @rc<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 SELECT @ph=c.ma_phong,@chang=c.ma_chang,@tu=c.den_dem,@hang=p.ma_hang
 FROM dbo.CHANG_LUU_TRU c WITH(UPDLOCK,HOLDLOCK) JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don JOIN dbo.PHONG p ON p.ma_phong=c.ma_phong
 WHERE c.ma_don=@don AND c.gio_ra_thuc_te IS NULL AND d.hinh_thuc_tinh_gia=''THEO_DEM'' AND d.trang_thai=''DANG_O'';
 IF @chang IS NULL THROW 55274,N''Chỉ gia hạn chặng theo đêm đang ở.'',1;
 SET @ten=CONCAT(''TV2:PHONG:'',@ph);
 EXEC @rc=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @rc<0 THROW 55261,N''Phòng đang được xử lý.'',1;
 SET @moc=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 SELECT @gia=don_gia_dem_de_xuat,@den=den_ngay_de_xuat FROM dbo.v_VD_PhuongAnTheoDon WITH(UPDLOCK,HOLDLOCK)
 WHERE ma_phuong_an=@MaPhuongAn AND ma_don=@don AND ma_phong_de_xuat=@ph AND tu_ngay_de_xuat=@tu AND den_ngay_de_xuat>@tu
 AND ma_goi_de_xuat IS NULL AND ket_qua_phan_hoi=''DONG_Y'' AND luc_phan_hoi<=@moc AND ket_qua_ap_dung IS NULL;
 IF @gia IS NULL OR CONVERT(date,@moc)<>@tu THROW 55275,N''Cần phương án cùng phòng được đồng ý và đến ngày nối chặng.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaLeTan AND trang_thai=''HOAT_DONG'') THROW 55262,N''Nhân viên không hoạt động.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@hang,@tu,@den,@moc,NULL) WHERE ma_phong=@ph) THROW 55276,N''Phòng có lịch chặn trong kỳ gia hạn.'',1;
 UPDATE dbo.CHANG_LUU_TRU SET gio_ra_thuc_te=@moc,ma_nv_dong=@MaLeTan WHERE ma_chang=@chang;
 INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
 VALUES(@don,@ph,@tu,@den,@gia,@moc,''GIA_HAN'',@MaLeTan);
 SET @moi=SCOPE_IDENTITY();
 INSERT dbo.HOA_DON_PHONG(ma_chang,luc_lap) VALUES(@moi,@moc);
 UPDATE dbo.PHUONG_AN_DOI_PHONG SET ket_qua_ap_dung=''DA_AP_DUNG'',luc_xu_ly=@moc,ma_nv_xu_ly=@MaLeTan WHERE ma_phuong_an=@MaPhuongAn;
 COMMIT; SELECT @moi AS ma_chang_gia_han;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_GiaHanCungPhong TO br_le_tan;
 GRANT EXECUTE ON dbo.usp_TV4_NhanCoc TO br_thu_ngan;
 GRANT EXECUTE ON dbo.sp_TV3_TiepNhanCongViec TO br_van_hanh;
 GRANT EXECUTE ON dbo.usp_TV5_DoiHangPhong TO br_quan_ly;
 GRANT EXECUTE ON dbo.usp_TV5_DuyetBoiThuong TO br_quan_ly;
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_ChuyenPhong @MaPhuongAn int,@MaLeTan int
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON; SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55300,N''Cần một giao dịch chuyển phòng riêng.'',1;
 DECLARE @don int,@nguon int,@dich int,@k int,@ten nvarchar(255),@c int,@moi int,@hang int,@hangCu int,@tu date,@den date,@ngay date,@luc datetime2(7),@hinh varchar(12),@gia decimal(19,0),@goi int,@lan int,@bg int,@giabao decimal(19,0),@goibao int,@giagoibao decimal(19,0),@giagoicu decimal(19,0),@sc int,@hangGoc int;
 BEGIN TRY
 BEGIN TRAN;
 SELECT @don=ma_don FROM dbo.v_VD_PhuongAnTheoDon WHERE ma_phuong_an=@MaPhuongAn;
 IF @don IS NULL THROW 55301,N''Không tìm thấy phương án.'',1;
 SET @ten=CONCAT(''TV2:DON:'',@don);
 EXEC @k=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @k<0 THROW 55302,N''Đơn đang được xử lý.'',1;
 SELECT @nguon=o.ma_phong,@c=o.ma_chang,@tu=c.tu_dem,@den=c.den_dem,@gia=c.don_gia_ap_dung,@hinh=d.hinh_thuc_tinh_gia,@hangGoc=d.ma_hang
 FROM dbo.v_TV2_PhongDangO o JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=o.ma_chang JOIN dbo.DON_DAT_PHONG d ON d.ma_don=c.ma_don
 WHERE o.ma_don=@don AND d.trang_thai=''DANG_O'';
 SELECT @dich=ma_phong_de_xuat,@giabao=don_gia_dem_de_xuat,@goibao=ma_goi_de_xuat,@giagoibao=gia_goi_de_xuat,@sc=ma_su_co
 FROM dbo.v_VD_PhuongAnTheoDon WITH(UPDLOCK,HOLDLOCK) WHERE ma_phuong_an=@MaPhuongAn AND ma_don=@don AND ket_qua_phan_hoi=''DONG_Y'' AND ket_qua_ap_dung IS NULL;
 IF @nguon IS NULL OR @dich IS NULL OR @nguon=@dich THROW 55303,N''Cần phương án đã đồng ý cho phòng khác và chặng đang ở.'',1;
 DECLARE @p int;
 DECLARE ds CURSOR LOCAL FAST_FORWARD FOR SELECT n FROM (VALUES(@nguon),(@dich))v(n) ORDER BY n;
 OPEN ds; FETCH NEXT FROM ds INTO @p;
 WHILE @@FETCH_STATUS=0 BEGIN
  SET @ten=CONCAT(''TV2:PHONG:'',@p);
  EXEC @k=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
  IF @k<0 THROW 55302,N''Phòng đang được xử lý.'',1;
  FETCH NEXT FROM ds INTO @p;
 END;
 CLOSE ds; DEALLOCATE ds;
 SET @luc=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time''); SET @ngay=CONVERT(date,@luc);
 IF @ngay<@tu OR @ngay>=@den OR dbo.ufn_BR_GioChuyenPhong(@luc)=0 OR NOT EXISTS (SELECT 1 FROM dbo.PHUONG_AN_DOI_PHONG WHERE ma_phuong_an=@MaPhuongAn AND tu_ngay_de_xuat=@ngay AND den_ngay_de_xuat=@den AND luc_phan_hoi<=@luc)
 THROW 55304,N''Phương án phải còn hiệu lực cho phần kỳ còn lại; chuyển phòng từ 08:00 đến trước 14:00.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaLeTan AND trang_thai=''HOAT_DONG'') THROW 55262,N''Nhân viên không hoạt động.'',1;
 SELECT @hang=ma_hang FROM dbo.PHONG WHERE ma_phong=@dich;
 SELECT @hangCu=ma_hang FROM dbo.PHONG WHERE ma_phong=@nguon;
 IF @sc IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.SU_CO_PHONG WITH(UPDLOCK,HOLDLOCK) WHERE ma_su_co=@sc AND ma_phong=@nguon AND thoi_diem_ghi_nhan<=@luc)
 THROW 55305,N''Sự cố phải thuộc phòng đang giao.'',1;
 DECLARE @bac int=dbo.ufn_BR_BacHang(@hang),@goc int=dbo.ufn_BR_BacHang(@hangGoc),@bacCu int=dbo.ufn_BR_BacHang(@hangCu);
 IF @bac IS NULL OR @goc IS NULL OR @bacCu IS NULL THROW 55305,N''Hạng chưa có thứ tự nghiệp vụ.'',1;
 IF (@bac>@goc OR @bac>@bacCu) AND @sc IS NULL AND @hinh=''THEO_GOI'' THROW 55305,N''Khách mua gói chỉ được đổi cùng hoặc xuống hạng.'',1;
 IF @sc IS NOT NULL AND @bac<>@bacCu AND (@bac<@bacCu OR EXISTS(
 SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@hangCu,@ngay,@den,@luc,NULL) p
 CROSS APPLY dbo.ufn_BR_PhongDaDon(p.ma_phong,@luc) don
 WHERE p.ma_phong<>@nguon AND NOT EXISTS(SELECT 1 FROM dbo.v_TV2_PhongDangO o WHERE o.ma_phong=p.ma_phong)))
 THROW 55305,N''Ưu tiên phòng cùng hạng còn giao được trước khi nâng hạng vì sự cố.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@hang,@ngay,@den,@luc,NULL) WHERE ma_phong=@dich)
 OR EXISTS(SELECT 1 FROM dbo.v_TV2_PhongDangO WHERE ma_phong=@dich) THROW 55306,N''Phòng đích có khách hoặc có lịch chặn.'',1;
 SELECT TOP(1) @bg=v.ma_phieu_vh FROM dbo.v3_VAN_HANH_PHONG v LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=v.ma_su_co WHERE v.loai_phieu=''BAN_GIAO'' AND COALESCE(v.ma_phong,s.ma_phong)=@dich AND v.luc_ban_giao<=@luc ORDER BY v.luc_ban_giao DESC,v.ma_phieu_vh DESC;
 IF NOT EXISTS(SELECT 1 FROM dbo.VAN_HANH_PHONG don JOIN dbo.VAN_HANH_PHONG b ON b.ma_phieu_vh=don.ma_phieu_ban_giao WHERE b.ma_phieu_vh=@bg AND don.trang_thai=''DA_DON'' AND don.luc_hoan_tat BETWEEN b.luc_ban_giao AND @luc
 AND NOT EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU c WHERE c.ma_phong=@dich AND c.gio_vao_thuc_te>b.luc_ban_giao AND c.gio_vao_thuc_te<=@luc)
 AND NOT EXISTS(SELECT 1 FROM dbo.VAN_HANH_PHONG v WHERE v.ma_phong_dich=@dich AND v.luc_ban_giao>b.luc_ban_giao AND v.luc_ban_giao<=@luc))
 THROW 55307,N''Phòng đích chưa có chứng từ dọn sau lần bàn giao gần nhất.'',1;
 IF @hinh=''THEO_DEM'' BEGIN
  IF @giabao IS NULL OR @goibao IS NOT NULL OR (@sc IS NOT NULL AND @giabao<>@gia) THROW 55308,N''Giá phương án không hợp lệ.'',1;
  IF EXISTS(SELECT 1 FROM dbo.HOA_DON_PHONG h WITH(UPDLOCK,HOLDLOCK) WHERE h.ma_chang=@c AND (h.luc_chot IS NOT NULL OR EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG ct WHERE ct.ma_hoa_don_phong=h.ma_hoa_don_phong AND ct.ma_phat_sinh IS NULL)))
  THROW 55309,N''Cần đối soát dòng tiền phòng đã lập trước khi chia kỳ.'',1;
  UPDATE dbo.CHANG_LUU_TRU SET den_dem=@ngay,gio_ra_thuc_te=@luc,ma_nv_dong=@MaLeTan WHERE ma_chang=@c;
  IF NOT EXISTS(SELECT 1 FROM dbo.HOA_DON_PHONG WHERE ma_chang=@c) INSERT dbo.HOA_DON_PHONG(ma_chang,luc_lap) VALUES(@c,@luc);
  INSERT dbo.CHANG_LUU_TRU(ma_don,ma_phong,tu_dem,den_dem,don_gia_ap_dung,gio_vao_thuc_te,hinh_thuc_bat_dau,ma_nv_mo)
  VALUES(@don,@dich,@ngay,@den,@giabao,@luc,''CHUYEN_PHONG'',@MaLeTan);
  SET @moi=SCOPE_IDENTITY(); INSERT dbo.HOA_DON_PHONG(ma_chang,luc_lap) VALUES(@moi,@luc);
 END ELSE BEGIN
  SELECT TOP(1) @goi=ma_goi,@giagoicu=tong_gia_chot FROM dbo.XAC_NHAN_DON WHERE ma_don=@don AND luc_xac_nhan<=@luc ORDER BY lan_xac_nhan DESC;
  IF @hinh<>''THEO_GOI'' OR @goi IS NULL OR @goibao IS NULL OR @goibao<>@goi OR @giagoibao IS NULL OR @giagoibao<>@giagoicu THROW 55308,N''Phải giữ nguyên gói và giá đã chốt.'',1;
  SET @moi=@c;
 END;
 SELECT @lan=ISNULL(MAX(lan_ban_giao),0)+1 FROM dbo.VAN_HANH_PHONG WHERE ma_chang=@c;
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_chang,ma_phong_dich,ma_chang_dich,ngay_doi_lich,ma_nv_lap,luc_lap,lan_ban_giao,luc_ban_giao)
 VALUES(@nguon,@c,@dich,@moi,@ngay,@MaLeTan,@luc,@lan,@luc);
 SET @bg=SCOPE_IDENTITY();
 INSERT dbo.VAN_HANH_PHONG(ma_phieu_ban_giao,ma_nv_lap,luc_lap,trang_thai) VALUES(@bg,@MaLeTan,@luc,''CHO_DON'');
 UPDATE dbo.PHUONG_AN_DOI_PHONG SET ket_qua_ap_dung=''DA_AP_DUNG'',luc_xu_ly=@luc,ma_nv_xu_ly=@MaLeTan WHERE ma_phuong_an=@MaPhuongAn;
 COMMIT; SELECT @moi AS ma_chang_dich,@bg AS ma_ban_giao;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_ChuyenPhong TO br_le_tan;
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_DongKhoDaGhi ON dbo.CHI_TIET_CHUNG_TU_KHO AFTER INSERT,UPDATE,DELETE
AS BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM (SELECT ma_chung_tu FROM inserted UNION SELECT ma_chung_tu FROM deleted) a
 JOIN dbo.CHUNG_TU_KHO h WITH(UPDLOCK,HOLDLOCK) ON h.ma_chung_tu=a.ma_chung_tu WHERE h.trang_thai=''DA_GHI_SO'')
 THROW 55320,N''Không thêm, sửa hoặc xóa dòng của chứng từ đã ghi sổ.'',1;
END;');
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_GhiSoKho ON dbo.CHUNG_TU_KHO AFTER INSERT,UPDATE,DELETE
AS BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM deleted WHERE trang_thai=''DA_GHI_SO'') OR EXISTS(SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.ma_chung_tu=i.ma_chung_tu WHERE d.ma_chung_tu IS NULL AND i.trang_thai=''DA_GHI_SO'')
 THROW 55321,N''Lập nháp, thêm dòng rồi ghi sổ một lần. Chứng từ đã ghi phải giữ lịch sử.'',1;
 IF NOT EXISTS(SELECT 1 FROM inserted WHERE trang_thai=''DA_GHI_SO'') RETURN;
 IF EXISTS(SELECT 1 FROM inserted i WHERE i.trang_thai=''DA_GHI_SO'' AND NOT EXISTS(SELECT 1 FROM dbo.CHI_TIET_CHUNG_TU_KHO d WITH(UPDLOCK,HOLDLOCK) WHERE d.ma_chung_tu=i.ma_chung_tu))
 THROW 55322,N''Chưa có dòng vật tư để ghi sổ.'',1;
 DECLARE @chenh TABLE(ma_vat_tu int PRIMARY KEY, so_luong decimal(38,3));
 INSERT @chenh SELECT d.ma_vat_tu,SUM(CASE i.loai_chung_tu WHEN ''NHAP'' THEN d.so_luong ELSE -d.so_luong END)
 FROM inserted i JOIN dbo.CHI_TIET_CHUNG_TU_KHO d WITH(UPDLOCK,HOLDLOCK) ON d.ma_chung_tu=i.ma_chung_tu WHERE i.trang_thai=''DA_GHI_SO'' GROUP BY d.ma_vat_tu;
 DECLARE @n int=(SELECT COUNT(*) FROM @chenh);
 UPDATE v WITH(UPDLOCK) SET so_luong_ton=v.so_luong_ton+c.so_luong FROM dbo.VAT_TU v JOIN @chenh c ON c.ma_vat_tu=v.ma_vat_tu WHERE v.so_luong_ton+c.so_luong>=0;
 IF @@ROWCOUNT<>@n THROW 55323,N''Xuất vượt tồn. Hủy toàn bộ lần ghi sổ.'',1;
END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_NhapXuatKho @MaVatTu int,@Loai varchar(12),@SoLuong decimal(12,3),@LyDo nvarchar(1000),@MaNv int
AS BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55324,N''Gọi thủ tục ngoài giao dịch.'',1;
 IF @SoLuong IS NULL OR @SoLuong<=0 OR @Loai IS NULL OR @Loai NOT IN(''NHAP'',''XUAT'') OR NULLIF(TRIM(@LyDo),N'''') IS NULL THROW 55325,N''Cần loại, số lượng dương và căn cứ.'',1;
 DECLARE @m datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time''),@h int;
 BEGIN TRY BEGIN TRAN;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaNv AND trang_thai=''HOAT_DONG'') THROW 55262,N''Nhân viên không hoạt động.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.VAT_TU WITH(UPDLOCK,HOLDLOCK) WHERE ma_vat_tu=@MaVatTu) THROW 55325,N''Vật tư không tồn tại.'',1;
 INSERT dbo.CHUNG_TU_KHO(loai_chung_tu,ly_do,ma_nv_lap,luc_lap,trang_thai) VALUES(@Loai,@LyDo,@MaNv,@m,''NHAP_LIEU'');
 SET @h=SCOPE_IDENTITY(); INSERT dbo.CHI_TIET_CHUNG_TU_KHO(ma_chung_tu,ma_vat_tu,so_luong) VALUES(@h,@MaVatTu,@SoLuong);
 UPDATE dbo.CHUNG_TU_KHO SET trang_thai=''DA_GHI_SO'',luc_ghi_so=@m WHERE ma_chung_tu=@h;
 COMMIT; SELECT @h AS ma_chung_tu;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_NhapXuatKho TO br_van_hanh;
 EXEC(N'CREATE OR ALTER FUNCTION dbo.ufn_BR_DuocDongNoShow(@Chuan datetime2(0),@Moc datetime2(7),@LanKhongLienLac datetime2(0),@DaHen bit)
RETURNS bit AS BEGIN
 RETURN CASE WHEN @Moc>=DATEADD(hour,12,@Chuan) OR (@Moc>=DATEADD(hour,6,@Chuan) AND @DaHen=0 AND @LanKhongLienLac BETWEEN DATEADD(hour,6,@Chuan) AND @Moc) THEN 1 ELSE 0 END;
END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_GhiLienHeNhanPhong @MaDon int,@MaLeTan int,@Kenh varchar(24),@KetQua varchar(40),@GioHen datetime2(0)=NULL,@GhiChu nvarchar(1000)=NULL
AS BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55331,N''Gọi ngoài giao dịch.'',1;
 DECLARE @chuan datetime2(0),@m datetime2(7),@r int,@ten nvarchar(255)=CONCAT(''TV2:DON:'',@MaDon);
 BEGIN TRY BEGIN TRAN;
 EXEC @r=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @r<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 SELECT @chuan=DATEADD(hour,14,CONVERT(datetime2(0),ngay_den)) FROM dbo.DON_DAT_PHONG WITH(UPDLOCK,HOLDLOCK) WHERE ma_don=@MaDon AND trang_thai=''DA_XAC_NHAN'';
 SET @m=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 IF @chuan IS NULL OR @m>=DATEADD(hour,12,@chuan) OR NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaLeTan AND trang_thai=''HOAT_DONG'') THROW 55332,N''Đơn hết hiệu lực hoặc nhân viên không hoạt động.'',1;
 IF NULLIF(TRIM(@Kenh),'''') IS NULL OR @KetQua IS NULL OR @KetQua NOT IN(''HEN_DEN'',''KHONG_LIEN_LAC'',''DONG_Y_NHAN_TU_XA'')
 OR (@KetQua=''HEN_DEN'' AND (@GioHen IS NULL OR @GioHen<=@m OR @GioHen<=@chuan OR @GioHen>=DATEADD(hour,12,@chuan))) OR (@KetQua<>''HEN_DEN'' AND @GioHen IS NOT NULL)
 THROW 55333,N''Kết quả hoặc giờ hẹn không phù hợp.'',1;
 INSERT dbo.LICH_SU_LIEN_HE(ma_don,ma_le_tan,thoi_diem_lien_he,kenh_lien_he,ket_qua,gio_hen_den,ghi_chu)
 VALUES(@MaDon,@MaLeTan,CONVERT(datetime2(0),CONVERT(char(19),@m,126),126),@Kenh,@KetQua,@GioHen,@GhiChu);
 DECLARE @id int=SCOPE_IDENTITY(); COMMIT; SELECT @id AS ma_lien_he;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_DongNoShow @MaDon int,@MaLeTan int
AS BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55331,N''Gọi ngoài giao dịch.'',1;
 DECLARE @chuan datetime2(0),@m datetime2(7),@ph int,@r int,@xn int,@thatbai datetime2(0),@hen bit,@ten nvarchar(255)=CONCAT(''TV2:DON:'',@MaDon);
 BEGIN TRY BEGIN TRAN;
 EXEC @r=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @r<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 SELECT @chuan=DATEADD(hour,14,CONVERT(datetime2(0),ngay_den)),@ph=ma_phong_du_kien FROM dbo.DON_DAT_PHONG WITH(UPDLOCK,HOLDLOCK) WHERE ma_don=@MaDon AND trang_thai=''DA_XAC_NHAN'';
 IF @ph IS NULL OR EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=@MaDon) THROW 55334,N''Đơn phải còn xác nhận và chưa nhận phòng.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaLeTan AND trang_thai=''HOAT_DONG'') THROW 55262,N''Nhân viên không hoạt động.'',1;
 SET @ten=CONCAT(''TV2:PHONG:'',@ph); EXEC @r=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @r<0 THROW 55261,N''Phòng đang được xử lý.'',1;
 SET @m=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 SELECT TOP(1) @xn=ma_xac_nhan FROM dbo.XAC_NHAN_DON WHERE ma_don=@MaDon AND luc_xac_nhan<=@m ORDER BY lan_xac_nhan DESC;
 IF @xn IS NULL THROW 55334,N''Không có xác nhận hiện hành.'',1;
 SELECT @thatbai=MAX(CASE WHEN ket_qua=''KHONG_LIEN_LAC'' THEN thoi_diem_lien_he END),
 @hen=COALESCE(MAX(CASE WHEN ket_qua IN(''HEN_DEN'',''DONG_Y_NHAN_TU_XA'') THEN 1 ELSE 0 END),0)
 FROM dbo.LICH_SU_LIEN_HE WITH(UPDLOCK,HOLDLOCK) WHERE ma_don=@MaDon AND thoi_diem_lien_he BETWEEN (SELECT luc_xac_nhan FROM dbo.XAC_NHAN_DON WHERE ma_xac_nhan=@xn) AND @m;
 IF dbo.ufn_BR_DuocDongNoShow(@chuan,@m,@thatbai,@hen)=0 THROW 55335,N''Chưa có căn cứ đóng no-show.'',1;
 INSERT dbo.XU_LY_COC(ma_coc,ma_giao_dich_xu_ly,loai_xu_ly,so_tien,ly_do,luc_xu_ly,ma_nv_xu_ly,ma_xac_nhan)
 SELECT k.ma_coc,CONCAT(''BR-NOSHOW:'',k.ma_coc),''GIU_LAI'',con.tien,N''Khách không đến theo BR26'',@m,@MaLeTan,@xn
 FROM dbo.KHOAN_COC k WITH(UPDLOCK,HOLDLOCK) CROSS APPLY(SELECT dbo.ufn_TV4_CocConLai(k.ma_coc) tien) con WHERE k.ma_don=@MaDon AND con.tien>0;
 UPDATE dbo.DON_DAT_PHONG SET trang_thai=''NO_SHOW'',thoi_diem_dong=@m,ly_do_dong=''NO_SHOW'',ma_nv_dong=@MaLeTan WHERE ma_don=@MaDon;
 COMMIT;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_GhiLienHeNhanPhong TO br_le_tan;
 GRANT EXECUTE ON dbo.usp_BR_DongNoShow TO br_le_tan;
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_BaoTriKiemLich ON dbo.VAN_HANH_PHONG AFTER INSERT,UPDATE
AS BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM inserted WHERE loai_chan IS NOT NULL AND trang_thai=''CHAN_LICH'') RETURN;
 DECLARE @p int,@rc int,@ten nvarchar(255),@m datetime2(7);
 DECLARE ds CURSOR LOCAL FAST_FORWARD FOR SELECT DISTINCT COALESCE(i.ma_phong,s.ma_phong) FROM inserted i LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=i.ma_su_co WHERE i.trang_thai=''CHAN_LICH'' AND i.loai_chan IS NOT NULL ORDER BY 1;
 OPEN ds; FETCH NEXT FROM ds INTO @p;
 WHILE @@FETCH_STATUS=0 BEGIN
  SET @ten=CONCAT(''TV2:PHONG:'',@p); EXEC @rc=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
  IF @rc<0 THROW 55340,N''Phòng đang được xử lý.'',1; FETCH NEXT FROM ds INTO @p;
 END;
 CLOSE ds; DEALLOCATE ds;
 SET @m=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN dbo.SU_CO_PHONG s ON s.ma_su_co=i.ma_su_co
 CROSS APPLY(VALUES(COALESCE(i.ma_phong,s.ma_phong))) p(ma_phong)
 WHERE i.loai_chan=''THONG_THUONG'' AND i.trang_thai=''CHAN_LICH'' AND (
 EXISTS(SELECT 1 FROM dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK) WHERE d.ma_phong_du_kien=p.ma_phong AND d.trang_thai=''DA_XAC_NHAN'' AND d.ngay_den<i.den_ngay AND i.tu_ngay<d.ngay_di)
 OR EXISTS(SELECT 1 FROM dbo.v3_LUOT_GIU_PHONG g WITH(UPDLOCK,HOLDLOCK) WHERE g.ma_phong=p.ma_phong AND g.ngay_den_giu<i.den_ngay AND i.tu_ngay<g.ngay_di_giu AND g.luc_giu<=@m AND g.luc_het_han>@m AND (g.luc_ket_thuc IS NULL OR g.luc_ket_thuc>@m))
 OR EXISTS(SELECT 1 FROM dbo.v_TV2_PhongDangO o JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=o.ma_chang WHERE o.ma_phong=p.ma_phong AND c.tu_dem<i.den_ngay AND i.tu_ngay<c.den_dem)))
 THROW 55341,N''Lịch thường trùng giữ, đơn xác nhận hoặc chặng đang ở. Lễ tân cần xử lý trước.'',1;
END;');
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_SuCoPhongBaoTri ON dbo.SU_CO_PHONG AFTER UPDATE
AS BEGIN SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_su_co=i.ma_su_co JOIN dbo.VAN_HANH_PHONG v WITH(UPDLOCK,HOLDLOCK) ON v.ma_su_co=i.ma_su_co WHERE i.ma_phong<>d.ma_phong AND v.loai_chan IS NOT NULL)
 THROW 55342,N''Không đổi phòng của sự cố đã dùng làm căn cứ bảo trì.'',1;
END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_ChanBaoTri @Tu date,@Den date,@LyDo nvarchar(1000),@MaNv int,@MaPhong int=NULL,@MaSuCo int=NULL
AS BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55343,N''Gọi ngoài giao dịch.'',1;
 IF (@MaPhong IS NULL AND @MaSuCo IS NULL) OR (@MaPhong IS NOT NULL AND @MaSuCo IS NOT NULL) THROW 55343,N''Chọn phòng cho bảo trì thường hoặc mã sự cố cho chặn khẩn.'',1;
 IF @MaSuCo IS NOT NULL AND ISNULL(IS_ROLEMEMBER(''br_quan_ly''),0)<>1 AND ISNULL(IS_ROLEMEMBER(''db_owner''),0)<>1 AND USER_NAME()<>''dbo'' THROW 55344,N''Chặn khẩn cần vai trò quản lý.'',1;
 BEGIN TRY BEGIN TRAN;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaNv AND trang_thai=''HOAT_DONG'') THROW 55262,N''Nhân viên không hoạt động.'',1;
 IF @MaSuCo IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.SU_CO_PHONG WITH(UPDLOCK,HOLDLOCK) WHERE ma_su_co=@MaSuCo) THROW 55343,N''Không tìm thấy sự cố.'',1;
 INSERT dbo.VAN_HANH_PHONG(ma_phong,ma_su_co,tu_ngay,den_ngay,ghi_chu,loai_chan,trang_thai,ma_nv_lap,luc_lap)
 VALUES(@MaPhong,@MaSuCo,@Tu,@Den,@LyDo,CASE WHEN @MaSuCo IS NULL THEN ''THONG_THUONG'' ELSE ''KHAN_CAP'' END,''CHAN_LICH'',@MaNv,CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time''));
 DECLARE @id int=SCOPE_IDENTITY(); COMMIT; SELECT @id AS ma_phieu_vh;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_ChanBaoTri TO br_quan_ly,br_van_hanh;
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_HoanCocDenTre @MaGiu int,@MaCoc int,@MaNv int
AS BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55350,N''Gọi ngoài giao dịch.'',1;
 DECLARE @don int,@ph int,@hang int,@tu date,@den date,@han datetime2(0),@so decimal(19,0),@r int,@ten nvarchar(255),@m datetime2(7);
 BEGIN TRY BEGIN TRAN;
 SELECT @don=ma_don,@ph=ma_phong FROM dbo.LUOT_GIU_PHONG WHERE ma_giu=@MaGiu;
 IF @don IS NULL THROW 55351,N''Không tìm thấy lượt giữ.'',1;
 SET @ten=CONCAT(''TV2:DON:'',@don); EXEC @r=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @r<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 SET @ten=CONCAT(''TV2:PHONG:'',@ph); EXEC @r=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @r<0 THROW 55261,N''Phòng đang được xử lý.'',1;
 SET @m=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 SELECT @han=g.luc_het_han,@tu=g.ngay_den_giu,@den=g.ngay_di_giu,@hang=d.ma_hang FROM dbo.v3_LUOT_GIU_PHONG g WITH(UPDLOCK,HOLDLOCK) JOIN dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK) ON d.ma_don=g.ma_don
 WHERE g.ma_giu=@MaGiu AND g.ma_don=@don AND g.ma_phong=@ph AND g.luc_het_han<=@m AND (g.ly_do_ket_thuc IS NULL OR g.ly_do_ket_thuc=''HET_HAN_GIU'') AND d.trang_thai IN(''CHO_XEP'',''CHO_KHACH_XAC_NHAN'',''CHO_LE_TAN_XAC_NHAN'')
 AND NOT EXISTS(SELECT 1 FROM dbo.LUOT_GIU_PHONG g2 WHERE g2.ma_don=@don AND g2.ma_giu>@MaGiu);
 IF @han IS NULL OR EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON WHERE ma_don=@don) THROW 55351,N''Không phải lượt giữ cuối đã hết hạn của đơn chưa xác nhận.'',1;
 IF EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@hang,@tu,@den,@m,NULL) WHERE ma_phong=@ph) THROW 55352,N''Phòng còn trống; lễ tân cần báo lại phương án với khách.'',1;
 SELECT @so=dbo.ufn_TV4_CocConLai(@MaCoc) FROM dbo.KHOAN_COC WITH(UPDLOCK,HOLDLOCK) WHERE ma_coc=@MaCoc AND ma_don=@don AND luc_nhan BETWEEN @han AND @m;
 IF ISNULL(@so,0)<=0 THROW 55353,N''Cọc không đến trễ, sai đơn hoặc đã xử lý hết.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaNv AND trang_thai=''HOAT_DONG'') THROW 55262,N''Nhân viên không hoạt động.'',1;
 INSERT dbo.XU_LY_COC(ma_coc,ma_giao_dich_xu_ly,loai_xu_ly,so_tien,ly_do,luc_xu_ly,ma_nv_xu_ly)
 VALUES(@MaCoc,CONCAT(''BR-TRE:'',@MaCoc),''HOAN'',@so,N''Cọc đến sau hạn, phòng đã hết chỗ'',@m,@MaNv);
 UPDATE dbo.LUOT_GIU_PHONG SET ly_do_ket_thuc=''HET_HAN_GIU'' WHERE ma_giu=@MaGiu AND ly_do_ket_thuc IS NULL;
 COMMIT;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_HoanCocDenTre TO br_thu_ngan;
 -- TV4 | Chốt giá đêm/gói và nguồn phí xác nhận trên hóa đơn phòng.
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.core_BR_Chot
    @MaChang        int,
    @MaNv           int,
    @ChiLapNhap     bit = 0,
    @MaHoaDonPhong  int = NULL OUTPUT,
    @InKetQua       bit = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @MaHoaDonPhong = NULL;

    -- Giao dịch con do thủ tục công khai kiểm soát.

    IF @MaChang IS NULL OR @MaNv IS NULL OR @ChiLapNhap IS NULL
        THROW 54020, N''Thiếu mã chặng, mã nhân viên hoặc cờ chỉ lập nháp.'', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien = @MaNv AND trang_thai = ''HOAT_DONG'')
        THROW 54001, N''Nhân viên không tồn tại hoặc đã vô hiệu.'', 1;

    DECLARE @MaDon int = (SELECT ma_don FROM dbo.CHANG_LUU_TRU WHERE ma_chang = @MaChang);
    IF @MaDon IS NULL THROW 54021, N''Chặng không tồn tại.'', 1;

    DECLARE @Now datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
    DECLARE @Res nvarchar(255) = CONCAT(N''TV2:DON:'', @MaDon), @rc int, @KetQua int = 0;
    DECLARE @TuDem date, @DenDem date, @DonGia decimal(19,0), @GioVao datetime2(0), @HinhThuc varchar(12),
            @LucChot datetime2(0), @SoDem int, @MaXacNhanGoi int, @GiaGoi decimal(19,0);

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC @rc = sys.sp_getapplock @Resource = @Res, @LockMode = ''Exclusive'',
                                     @LockOwner = ''Transaction'', @LockTimeout = 5000;
        IF @rc < 0 THROW 54090, N''Không lấy được khóa đơn trong 5 giây. Thử lại sau.'', 1;

        SELECT @TuDem = c.tu_dem, @DenDem = c.den_dem, @DonGia = c.don_gia_ap_dung,
               @GioVao = c.gio_vao_thuc_te, @HinhThuc = d.hinh_thuc_tinh_gia
        FROM dbo.CHANG_LUU_TRU AS c
        JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = c.ma_don
        WHERE c.ma_chang = @MaChang;

        SELECT @MaHoaDonPhong = ma_hoa_don_phong, @LucChot = luc_chot
        FROM dbo.HOA_DON_PHONG WITH (UPDLOCK, HOLDLOCK)
        WHERE ma_chang = @MaChang;

        IF @LucChot IS NOT NULL
            SET @KetQua = 1;
        ELSE
        BEGIN
            IF @HinhThuc IS NULL OR @HinhThuc NOT IN (''THEO_DEM'', ''THEO_GOI'')
                THROW 54022, N''Đơn chưa có hình thức tính giá đã chốt.'', 1;

            IF @MaHoaDonPhong IS NULL
            BEGIN
                INSERT dbo.HOA_DON_PHONG (ma_chang, luc_lap) VALUES (@MaChang, @Now);
                SET @MaHoaDonPhong = SCOPE_IDENTITY();
            END;

            IF @HinhThuc = ''THEO_DEM''
            BEGIN
                IF @DonGia IS NULL THROW 54023, N''Chặng theo đêm chưa có đơn giá đã chốt.'', 1;
                SET @SoDem = DATEDIFF(day, @TuDem, @DenDem);
                IF EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_hoa_don_phong=@MaHoaDonPhong
                        AND ma_phat_sinh IS NULL AND ma_xac_nhan_goi IS NULL
                        GROUP BY ma_hoa_don_phong HAVING COUNT_BIG(*)<>1 OR MIN(so_luong)<>@SoDem OR MIN(don_gia)<>@DonGia)
                    THROW 55361,N''Dòng tiền đêm nháp không khớp chặng, cần đối soát trước khi chốt.'',1;
                IF @SoDem > 0
                   AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG
                                   WHERE ma_hoa_don_phong = @MaHoaDonPhong
                                     AND ma_phat_sinh IS NULL AND ma_xac_nhan_goi IS NULL)
                    INSERT dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong, dien_giai, so_luong, don_gia)
                    VALUES (@MaHoaDonPhong,
                            CONCAT(N''Tiền phòng '', @SoDem, N'' đêm ('', CONVERT(char(5), @TuDem, 103),
                                   N''–'', CONVERT(char(5), @DenDem, 103), N'')''),
                            @SoDem, @DonGia);
            END
            ELSE
            BEGIN
                SELECT TOP (1) @MaXacNhanGoi = x.ma_xac_nhan, @GiaGoi = x.tong_gia_chot
                FROM dbo.XAC_NHAN_DON AS x
                WHERE x.ma_don = @MaDon AND x.luc_xac_nhan <= @GioVao
                ORDER BY x.lan_xac_nhan DESC;

                IF @MaXacNhanGoi IS NULL
                    THROW 54025, N''Không tìm thấy bản xác nhận có hiệu lực lúc mở chặng gói.'', 1;

                IF NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_xac_nhan_goi = @MaXacNhanGoi)
                    INSERT dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong, dien_giai, so_luong, don_gia, ma_xac_nhan_goi)
                    VALUES (@MaHoaDonPhong, N''Tiền gói lưu trú'', 1, @GiaGoi, @MaXacNhanGoi);
            END;

            INSERT dbo.CHI_TIET_HOA_DON_PHONG (ma_hoa_don_phong, dien_giai, so_luong, don_gia, ma_phat_sinh)
            SELECT @MaHoaDonPhong,
                   COALESCE(dv.ten_dich_vu, vt.ten_vat_tu, N''Phí phát sinh''),
                   ps.so_luong, ps.don_gia_ap_dung, ps.ma_phat_sinh
            FROM dbo.PHAT_SINH_CHANG AS ps
            LEFT JOIN dbo.DICH_VU AS dv ON dv.ma_dich_vu = ps.ma_dich_vu
            LEFT JOIN dbo.CHI_TIET_CHUNG_TU_KHO AS kho ON kho.ma_dong_kho = ps.ma_dong_kho
            LEFT JOIN dbo.VAT_TU AS vt ON vt.ma_vat_tu = kho.ma_vat_tu
            WHERE ps.ma_chang = @MaChang AND ps.tinh_phi = 1 AND ps.trang_thai = ''DA_XAC_NHAN''
              AND NOT EXISTS (SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG AS ct WHERE ct.ma_phat_sinh = ps.ma_phat_sinh);

            IF @ChiLapNhap = 0
            BEGIN
                IF EXISTS (SELECT 1 FROM dbo.PHAT_SINH_CHANG
                           WHERE ma_chang = @MaChang AND tinh_phi = 1 AND trang_thai = ''CHO_XAC_NHAN'')
                    THROW 54024, N''Chặng còn phí tính phí đang chờ xác nhận. Xác nhận hoặc hủy phí trước khi chốt.'', 1;

                UPDATE dbo.HOA_DON_PHONG
                SET ma_nv_chot = @MaNv, luc_chot = @Now
                WHERE ma_hoa_don_phong = @MaHoaDonPhong;
            END;
        END;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;

    IF @InKetQua = 1
        SELECT b.ma_hoa_don_phong, b.ma_chang, b.ma_don, b.so_phong, b.trang_thai_hoa_don,
               b.tien_dong, b.tong_phai_thu, b.con_phai_thu,
               CASE WHEN @KetQua = 1 THEN N''Đã chốt trước đó'' ELSE N''Đã cập nhật'' END AS ket_qua
        FROM dbo.v_TV4_BangKeHoaDonPhong AS b
        WHERE b.ma_hoa_don_phong = @MaHoaDonPhong;

    RETURN @KetQua;
END;
');

 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_PhiTheoChang ON dbo.PHAT_SINH_CHANG AFTER INSERT,UPDATE
AS BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.CHANG_LUU_TRU c WITH(UPDLOCK,HOLDLOCK) ON c.ma_chang=i.ma_chang
 WHERE i.thoi_diem_su_dung<c.gio_vao_thuc_te OR i.thoi_diem_su_dung>=c.gio_ra_thuc_te) THROW 55362,N''Giờ dùng phải thuộc chặng tính phí.'',1;
 IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.ma_phat_sinh=i.ma_phat_sinh
 LEFT JOIN dbo.DICH_VU dv ON dv.ma_dich_vu=i.ma_dich_vu LEFT JOIN dbo.CHI_TIET_CHUNG_TU_KHO ct ON ct.ma_dong_kho=i.ma_dong_kho
 LEFT JOIN dbo.CHUNG_TU_KHO h ON h.ma_chung_tu=ct.ma_chung_tu LEFT JOIN dbo.VAT_TU v ON v.ma_vat_tu=ct.ma_vat_tu
 WHERE (d.ma_phat_sinh IS NULL OR EXISTS(SELECT i.ma_dich_vu,i.ma_dong_kho,i.tinh_phi EXCEPT SELECT d.ma_dich_vu,d.ma_dong_kho,d.tinh_phi))
 AND ((i.tinh_phi=1 AND COALESCE(dv.co_tinh_phi,v.co_tinh_phi,0)=0) OR (i.ma_dong_kho IS NOT NULL AND (h.loai_chung_tu<>''XUAT'' OR h.trang_thai<>''DA_GHI_SO''))))
 THROW 55363,N''Nguồn vật tư phải đã xuất; nguồn tính phí phải cho phép thu phí.'',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.HOA_DON_PHONG h WITH(UPDLOCK,HOLDLOCK) ON h.ma_chang=i.ma_chang WHERE h.luc_chot IS NOT NULL AND i.tinh_phi=1)
 THROW 55364,N''Hóa đơn đã chốt, hãy dùng chứng từ điều chỉnh.'',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.CHI_TIET_HOA_DON_PHONG l WITH(UPDLOCK,HOLDLOCK) ON l.ma_phat_sinh=i.ma_phat_sinh
 JOIN dbo.HOA_DON_PHONG h ON h.ma_hoa_don_phong=l.ma_hoa_don_phong
 WHERE i.tinh_phi=0 OR i.trang_thai<>''DA_XAC_NHAN'' OR i.ma_chang<>h.ma_chang OR i.so_luong<>l.so_luong OR i.don_gia_ap_dung<>l.don_gia)
 THROW 55365,N''Phát sinh đã lên dòng hóa đơn. Đối soát trước khi sửa.'',1;
END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_TV4_ChotHoaDonPhong
    @MaChang        int,
    @MaNv           int,
    @ChiLapNhap     bit = 0,
    @MaHoaDonPhong  int = NULL OUTPUT,
    @InKetQua       bit = 1
AS BEGIN SET NOCOUNT ON; IF @@TRANCOUNT > 0
    BEGIN
        RAISERROR(N''54000: Gọi usp_TV4_ChotHoaDonPhong ngoài giao dịch của bên gọi.'', 10, 1) WITH NOWAIT;
        RETURN 54000;
    END;
 DECLARE @ketqua int; EXEC @ketqua=dbo.core_BR_Chot @MaChang,@MaNv,@ChiLapNhap,@MaHoaDonPhong OUTPUT,@InKetQua; RETURN @ketqua; END;');
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_DongPhiDungNguon ON dbo.CHI_TIET_HOA_DON_PHONG AFTER INSERT,UPDATE
AS BEGIN SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.HOA_DON_PHONG h ON h.ma_hoa_don_phong=i.ma_hoa_don_phong
 JOIN dbo.PHAT_SINH_CHANG p WITH(UPDLOCK,HOLDLOCK) ON p.ma_phat_sinh=i.ma_phat_sinh
 WHERE p.ma_chang<>h.ma_chang OR p.tinh_phi=0 OR p.trang_thai<>''DA_XAC_NHAN'' OR p.so_luong<>i.so_luong OR p.don_gia_ap_dung<>i.don_gia)
 THROW 55366,N''Dòng phí cần đúng chặng, nguồn đã xác nhận, số lượng và giá đã ghi nhận.'',1;
END;');

 EXEC(N'CREATE OR ALTER VIEW dbo.v_BR_DonCuaKhach AS
 SELECT d.ma_don,d.ma_luot,d.ma_hang,d.ngay_den,d.ngay_di,d.trang_thai
 FROM dbo.DON_DAT_PHONG d JOIN dbo.LUOT_LUU_TRU l ON l.ma_luot=d.ma_luot JOIN dbo.KHACH_HANG k ON k.ma_khach=l.ma_khach
 WHERE k.sql_login=USER_NAME() AND k.trang_thai=''HOAT_DONG'';');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_YeuCauDoi @MaDon int,@Loai varchar(24),@MoTa nvarchar(1000)=NULL
AS BEGIN SET NOCOUNT ON; SET XACT_ABORT ON;
 DECLARE @m datetime2(7),@gio datetime2(0),@tt varchar(24),@ky varchar(12),@rc int,@ten nvarchar(255)=CONCAT(''TV2:DON:'',@MaDon);
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55370,N''Gọi ngoài giao dịch.'',1;
 BEGIN TRY BEGIN TRAN;
 EXEC @rc=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @rc<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 SELECT @tt=d.trang_thai,@ky=d.loai_ky_ap_dung FROM dbo.v_BR_DonCuaKhach own JOIN dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK) ON d.ma_don=own.ma_don WHERE d.ma_don=@MaDon;
 IF @tt IS NULL OR @tt NOT IN(''CHO_XEP'',''CHO_KHACH_XAC_NHAN'',''CHO_LE_TAN_XAC_NHAN'',''DA_XAC_NHAN'') THROW 55371,N''Khách chỉ yêu cầu đổi đơn của mình trước khi nhận.'',1;
 SELECT TOP(1) @gio=gio_check_in_thong_bao FROM dbo.XAC_NHAN_DON WHERE ma_don=@MaDon ORDER BY lan_xac_nhan DESC;
 SET @m=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 IF @tt=''DA_XAC_NHAN'' AND @Loai=''DOI_NGAY'' AND (@ky=''LE'' OR @gio IS NULL OR @m>DATEADD(hour,-24,@gio)) THROW 55372,N''Không được đổi ngày kỳ lễ hoặc khi còn dưới 24 giờ.'',1;
 INSERT dbo.YEU_CAU_THAY_DOI(ma_don,loai_yeu_cau,mo_ta_nhu_cau,thoi_diem_tao) VALUES(@MaDon,@Loai,@MoTa,@m);
 COMMIT; END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_GuiPhanHoi @NoiDung nvarchar(2000),@MaDon int=NULL,@MaLuot int=NULL
AS BEGIN SET NOCOUNT ON;
 IF (@MaDon IS NULL AND @MaLuot IS NULL) OR (@MaDon IS NOT NULL AND @MaLuot IS NOT NULL) THROW 55373,N''Chọn một đơn hoặc một lượt của khách.'',1;
 INSERT dbo.PHAN_HOI(ma_don,ma_luot,noi_dung,luc_gui)
 SELECT @MaDon,@MaLuot,@NoiDung,CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'')
 WHERE EXISTS(SELECT 1 FROM dbo.v_BR_DonCuaKhach d WHERE (@MaDon IS NOT NULL AND d.ma_don=@MaDon OR @MaLuot IS NOT NULL AND d.ma_luot=@MaLuot) AND d.trang_thai=''DA_TRA'');
 IF @@ROWCOUNT<>1 THROW 55374,N''Không xác minh được quyền gửi phản hồi sau trả phòng.'',1;
END;');
 IF DATABASE_PRINCIPAL_ID('br_khach') IS NULL CREATE ROLE br_khach AUTHORIZATION dbo;
 DENY INSERT,UPDATE,DELETE ON SCHEMA::dbo TO br_khach;
 GRANT SELECT ON dbo.v_BR_DonCuaKhach TO br_khach;
 GRANT EXECUTE ON dbo.usp_BR_YeuCauDoi TO br_khach;
 GRANT EXECUTE ON dbo.usp_BR_GuiPhanHoi TO br_khach;
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_DieuChinhHoaDon @MaHoaDon int,@SoTien decimal(19,0),@LyDo nvarchar(1000),@MaBoiThuong int=NULL
AS BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55380,N''Gọi ngoài giao dịch.'',1;
 DECLARE @nv int,@don int,@m datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 BEGIN TRY BEGIN TRAN;
 SELECT @nv=ma_nhan_vien FROM dbo.NHAN_VIEN WITH(UPDLOCK,HOLDLOCK) WHERE sql_login=USER_NAME() AND trang_thai=''HOAT_DONG'';
 IF @nv IS NULL OR NULLIF(TRIM(@LyDo),N'''') IS NULL OR ISNULL(@SoTien,0)=0 THROW 55381,N''Cần nhân viên được ánh xạ, lý do và số điều chỉnh khác 0.'',1;
 SELECT @don=c.ma_don FROM dbo.HOA_DON_PHONG h WITH(UPDLOCK,HOLDLOCK) JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=h.ma_chang WHERE h.ma_hoa_don_phong=@MaHoaDon AND h.luc_chot IS NOT NULL;
 IF @don IS NULL THROW 55382,N''Chỉ ghi điều chỉnh riêng cho hóa đơn đã chốt.'',1;
 IF @MaBoiThuong IS NOT NULL AND NOT EXISTS(SELECT 1 FROM dbo.v3_BOI_THUONG_SU_CO b WITH(UPDLOCK,HOLDLOCK) WHERE b.ma_boi_thuong=@MaBoiThuong AND b.ma_don=@don AND b.trang_thai=''DA_DUYET'') THROW 55383,N''Bồi thường phải được duyệt và đúng đơn.'',1;
 INSERT dbo.DIEU_CHINH_HOA_DON(ma_hoa_don_phong,so_tien_dieu_chinh,ly_do,ma_nv_ghi_nhan,thoi_diem_ghi_nhan,trang_thai,ma_nv_duyet,thoi_diem_duyet,ma_boi_thuong)
 VALUES(@MaHoaDon,@SoTien,@LyDo,@nv,@m,''DA_DUYET'',@nv,@m,@MaBoiThuong);
 COMMIT; END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_GiuDieuChinhDaDuyet ON dbo.DIEU_CHINH_HOA_DON AFTER UPDATE,DELETE
AS BEGIN SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM deleted WHERE trang_thai=''DA_DUYET'') THROW 55384,N''Giữ lịch sử điều chỉnh đã duyệt; ghi chứng từ mới nếu cần sửa.'',1;
END;');
 GRANT EXECUTE ON dbo.usp_BR_DieuChinhHoaDon TO br_quan_ly;
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_TraSom @MaDon int,@MaLeTan int,@MaThuNgan int,@MaThanhToan varchar(70),@ThuThem decimal(19,0)=0,@MaThu varchar(100)=NULL,@PhuongThuc varchar(24)=NULL
AS BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55400,N''Gọi ngoài giao dịch.'',1;
 DECLARE @luot int,@c int,@m datetime2(7),@d date,@tu date,@den date,@gia decimal(19,0),@hinh varchar(12),@ten nvarchar(255),@rc int,@h int,@tong int,@xn int,@ds varchar(max);
 BEGIN TRY BEGIN TRAN;
 SELECT @luot=ma_luot FROM dbo.DON_DAT_PHONG WHERE ma_don=@MaDon;
 IF @luot IS NULL THROW 55401,N''Không có đơn.'',1;
 SET @ten=CONCAT(''TV4:LUOT:'',@luot);
 EXEC @rc=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @rc<0 THROW 55261,N''Lượt đang được xử lý.'',1;
 SET @ten=CONCAT(''TV2:DON:'',@MaDon);
 EXEC @rc=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @rc<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 SET @m=CONVERT(datetime2(7),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time''); SET @d=CONVERT(date,@m);
 SELECT @hinh=d.hinh_thuc_tinh_gia,@c=c.ma_chang,@tu=c.tu_dem,@den=c.den_dem,@gia=c.don_gia_ap_dung
 FROM dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK) JOIN dbo.CHANG_LUU_TRU c WITH(UPDLOCK,HOLDLOCK) ON c.ma_don=d.ma_don AND c.gio_ra_thuc_te IS NULL
 WHERE d.ma_don=@MaDon AND d.ma_luot=@luot AND d.trang_thai=''DANG_O'' AND c.gio_vao_thuc_te<=@m;
 IF @c IS NULL OR @d<@tu OR @d>=@den THROW 55402,N''Không có chặng đang ở trước ngày trả đã đặt.'',1;
 IF @hinh=''THEO_DEM'' BEGIN
  SELECT @h=ma_hoa_don_phong FROM dbo.HOA_DON_PHONG WITH(UPDLOCK,HOLDLOCK) WHERE ma_chang=@c;
  IF EXISTS(SELECT 1 FROM dbo.HOA_DON_PHONG WHERE ma_hoa_don_phong=@h AND luc_chot IS NOT NULL) THROW 55403,N''Hóa đơn đêm đã chốt. Cần chứng từ điều chỉnh trước khi trả sớm.'',1;
  IF EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_hoa_don_phong=@h AND ma_phat_sinh IS NULL AND ma_xac_nhan_goi IS NULL GROUP BY ma_hoa_don_phong HAVING COUNT_BIG(*)<>1 OR MIN(so_luong)<>DATEDIFF(day,@tu,@den) OR MIN(don_gia)<>@gia) THROW 55404,N''Dòng tiền đêm nháp cần đối soát.'',1;
  DELETE dbo.CHI_TIET_HOA_DON_PHONG WHERE ma_hoa_don_phong=@h AND ma_phat_sinh IS NULL AND ma_xac_nhan_goi IS NULL;
  UPDATE dbo.CHANG_LUU_TRU SET den_dem=@d WHERE ma_chang=@c;
 END;
 DECLARE ch CURSOR LOCAL FAST_FORWARD FOR SELECT ma_chang FROM dbo.CHANG_LUU_TRU WHERE ma_don=@MaDon ORDER BY ma_chang;
 DECLARE @i int; OPEN ch; FETCH NEXT FROM ch INTO @i;
 WHILE @@FETCH_STATUS=0 BEGIN
  EXEC @rc=dbo.core_BR_Chot @i,@MaThuNgan,0,@h OUTPUT,0;
  IF @rc NOT IN(0,1) THROW 55405,N''Không chốt được hóa đơn.'',1;
  FETCH NEXT FROM ch INTO @i;
 END;
 CLOSE ch; DEALLOCATE ch;
 SELECT @ds=STRING_AGG(CONVERT(varchar(max),h.ma_hoa_don_phong),'','') WITHIN GROUP(ORDER BY h.ma_hoa_don_phong)
 FROM dbo.HOA_DON_PHONG h JOIN dbo.CHANG_LUU_TRU c ON c.ma_chang=h.ma_chang WHERE c.ma_don=@MaDon AND NOT EXISTS(SELECT 1 FROM dbo.CHI_TIET_HOA_DON_TONG ct WHERE ct.ma_hoa_don_phong=h.ma_hoa_don_phong);
 IF LEN(@ds)>4000 THROW 55405,N''Danh sách vượt giới hạn quyết toán.'',1;
 IF @ds IS NOT NULL BEGIN
  EXEC @rc=dbo.core_BR_Quyet @luot,@ds,@MaThanhToan,@MaThuNgan,@ThuThem,@MaThu,@PhuongThuc,NULL,@tong OUTPUT,0;
  IF @rc NOT IN(0,1) THROW 55405,N''Không quyết toán được.'',1;
 END ELSE IF ISNULL(@ThuThem,0)<>0 THROW 55405,N''Đơn đã quyết toán, không thu thêm.'',1;
 IF @hinh=''THEO_DEM'' BEGIN
  SELECT TOP(1) @xn=ma_xac_nhan FROM dbo.XAC_NHAN_DON WHERE ma_don=@MaDon AND luc_xac_nhan<=@m ORDER BY lan_xac_nhan DESC;
  INSERT dbo.XU_LY_COC(ma_coc,ma_giao_dich_xu_ly,loai_xu_ly,so_tien,ly_do,luc_xu_ly,ma_nv_xu_ly,ma_xac_nhan)
  SELECT k.ma_coc,CONCAT(''BR-TRA-SOM:'',k.ma_coc),''GIU_LAI'',x.tien,N''Cọc dư sau cấn trừ khi trả sớm'',@m,@MaThuNgan,@xn FROM dbo.KHOAN_COC k WITH(UPDLOCK,HOLDLOCK) CROSS APPLY(SELECT dbo.ufn_TV4_CocConLai(k.ma_coc) tien)x WHERE k.ma_don=@MaDon AND x.tien>0;
 END;
 EXEC dbo.core_BR_Tra @MaDon,@MaLeTan;
 COMMIT;
 END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_TraSom TO br_le_tan;
 GRANT EXECUTE ON dbo.usp_TV4_ChotHoaDonPhong TO br_thu_ngan;
 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_HoanViKhongGiaoPhong @MaDon int,@MaSuCo int,@MaLeTan int,@CanCu nvarchar(500)
AS BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON; SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 OR NULLIF(TRIM(@CanCu),N'''') IS NULL THROW 55410,N''Cần căn cứ lễ tân đã xác minh và giao dịch riêng.'',1;
 DECLARE @m datetime2(0),@ph int,@xn int,@rc int,@ten nvarchar(255)=CONCAT(''TV2:DON:'',@MaDon);
 BEGIN TRY BEGIN TRAN;
 EXEC @rc=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @rc<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 SELECT @ph=ma_phong_du_kien FROM dbo.DON_DAT_PHONG WITH(UPDLOCK,HOLDLOCK) WHERE ma_don=@MaDon AND trang_thai=''DA_XAC_NHAN'';
 IF @ph IS NULL OR EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=@MaDon) THROW 55411,N''Chỉ hoàn lỗi giao phòng trước nhận.'',1;
 SET @ten=CONCAT(''TV2:PHONG:'',@ph); EXEC @rc=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @rc<0 THROW 55261,N''Phòng đang được xử lý.'',1;
 SET @m=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 IF NOT EXISTS(SELECT 1 FROM dbo.SU_CO_PHONG WHERE ma_su_co=@MaSuCo AND ma_phong=@ph AND thoi_diem_ghi_nhan<=@m)
 OR NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaLeTan AND trang_thai=''HOAT_DONG'') THROW 55412,N''Sai sự cố hoặc nhân viên.'',1;
 IF EXISTS(SELECT 1 FROM dbo.v_VD_PhuongAnTheoDon WHERE ma_don=@MaDon AND (ma_su_co=@MaSuCo OR luc_de_xuat>=(SELECT thoi_diem_ghi_nhan FROM dbo.SU_CO_PHONG WHERE ma_su_co=@MaSuCo)) AND ISNULL(ket_qua_phan_hoi,'''')<>''TU_CHOI'' AND ISNULL(ket_qua_ap_dung,'''')<>''KHONG_AP_DUNG'') THROW 55413,N''Còn phương án chưa giải quyết hoặc khách đã chấp nhận.'',1;
 SELECT TOP(1) @xn=ma_xac_nhan FROM dbo.XAC_NHAN_DON WHERE ma_don=@MaDon AND luc_xac_nhan<=@m ORDER BY lan_xac_nhan DESC;
 IF @xn IS NULL OR EXISTS(SELECT 1 FROM dbo.XU_LY_COC x JOIN dbo.KHOAN_COC k ON k.ma_coc=x.ma_coc WHERE k.ma_don=@MaDon AND x.loai_xu_ly<>''HOAN'') THROW 55414,N''Cần đối soát các khoản đã cấn hoặc giữ lại trước khi hoàn toàn bộ.'',1;
 INSERT dbo.XU_LY_COC(ma_coc,ma_giao_dich_xu_ly,loai_xu_ly,so_tien,ly_do,luc_xu_ly,ma_nv_xu_ly,ma_xac_nhan)
 SELECT k.ma_coc,CONCAT(''BR-KHONG-GIAO:'',k.ma_coc),''HOAN'',a.tien,CONCAT(N''Sự cố '',@MaSuCo,N''. '',@CanCu),@m,@MaLeTan,@xn FROM dbo.KHOAN_COC k WITH(UPDLOCK,HOLDLOCK) CROSS APPLY(SELECT dbo.ufn_TV4_CocConLai(k.ma_coc) tien)a WHERE k.ma_don=@MaDon AND a.tien>0;
 UPDATE dbo.DON_DAT_PHONG SET trang_thai=''DA_HUY'',thoi_diem_dong=@m,ly_do_dong=''KHACH_SAN_KHONG_GIAO'',ma_nv_dong=@MaLeTan WHERE ma_don=@MaDon;
 COMMIT; END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_HoanViKhongGiaoPhong TO br_le_tan;
 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_GiuXacNhanDaLap ON dbo.XAC_NHAN_DON AFTER UPDATE,DELETE
AS BEGIN SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM deleted) THROW 55385,N''Bản xác nhận đã lập là lịch sử. Lập lần xác nhận tiếp theo khi khách đổi điều khoản.'',1;
END;');

 EXEC(N'CREATE OR ALTER TRIGGER dbo.tr_BR_GiuChinhSachDaChot ON dbo.DON_DAT_PHONG AFTER UPDATE
AS BEGIN SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_don=i.ma_don
 WHERE d.loai_ky_ap_dung IS NOT NULL AND EXISTS(SELECT d.loai_ky_ap_dung,d.hinh_thuc_tinh_gia,d.mien_coc_ap_dung EXCEPT SELECT i.loai_ky_ap_dung,i.hinh_thuc_tinh_gia,i.mien_coc_ap_dung)
 AND EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON x WITH(UPDLOCK,HOLDLOCK) WHERE x.ma_don=i.ma_don))
 THROW 55386,N''Hình thức giá và chính sách cọc đã chốt phải giữ nguyên trên đơn.'',1;
END;');

 EXEC(N'CREATE OR ALTER PROCEDURE dbo.usp_BR_ThayPhongTruocNhan @MaPhuongAn int,@MaLeTan int
AS BEGIN SET NOCOUNT ON; SET XACT_ABORT ON; SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
 IF @@TRANCOUNT<>0 OR (2 & @@OPTIONS)=2 THROW 55420,N''Gọi ngoài giao dịch.'',1;
 DECLARE @don int,@cu int,@ph int,@hang int,@hangMoi int,@tu date,@den date,@m datetime2(0),@xn int,@lan int,@ten nvarchar(255),@r int,@p int;
 BEGIN TRY BEGIN TRAN;
 SELECT @don=ma_don FROM dbo.v_VD_PhuongAnTheoDon WHERE ma_phuong_an=@MaPhuongAn;
 IF @don IS NULL THROW 55421,N''Không có phương án.'',1;
 SET @ten=CONCAT(''TV2:DON:'',@don); EXEC @r=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @r<0 THROW 55261,N''Đơn đang được xử lý.'',1;
 SELECT @cu=ma_phong_du_kien,@hang=ma_hang,@tu=ngay_den,@den=ngay_di FROM dbo.DON_DAT_PHONG WITH(UPDLOCK,HOLDLOCK) WHERE ma_don=@don AND trang_thai=''DA_XAC_NHAN'';
 SELECT @ph=ma_phong_de_xuat FROM dbo.v_VD_PhuongAnTheoDon WITH(UPDLOCK,HOLDLOCK) WHERE ma_phuong_an=@MaPhuongAn AND ma_don=@don AND tu_ngay_de_xuat=@tu AND den_ngay_de_xuat=@den AND ket_qua_phan_hoi=''DONG_Y'' AND ket_qua_ap_dung IS NULL;
 IF @cu IS NULL OR @ph IS NULL OR @cu=@ph OR EXISTS(SELECT 1 FROM dbo.CHANG_LUU_TRU WHERE ma_don=@don) THROW 55421,N''Cần đơn chưa nhận và phương án khác phòng đã đồng ý.'',1;
 DECLARE ds CURSOR LOCAL FAST_FORWARD FOR SELECT v FROM (VALUES(@cu),(@ph)) k(v) ORDER BY v;
 OPEN ds; FETCH NEXT FROM ds INTO @p;
 WHILE @@FETCH_STATUS=0 BEGIN SET @ten=CONCAT(''TV2:PHONG:'',@p); EXEC @r=sys.sp_getapplock @Resource=@ten,@LockMode=''Exclusive'',@LockOwner=''Transaction'',@LockTimeout=5000;
 IF @r<0 THROW 55261,N''Phòng đang được xử lý.'',1; FETCH NEXT FROM ds INTO @p; END;
 CLOSE ds; DEALLOCATE ds;
 SET @m=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE ''SE Asia Standard Time'');
 IF @m>=DATEADD(hour,26,CONVERT(datetime2(0),@tu)) OR @m>=CONVERT(datetime2(0),@den) THROW 55421,N''Đã hết kỳ hoặc hết hiệu lực nhận phòng.'',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.NHAN_VIEN WHERE ma_nhan_vien=@MaLeTan AND trang_thai=''HOAT_DONG'') THROW 55262,N''Nhân viên không hoạt động.'',1;
 SELECT @hangMoi=ma_hang FROM dbo.PHONG WHERE ma_phong=@ph;
 IF dbo.ufn_BR_BacHang(@hangMoi) IS NULL OR dbo.ufn_BR_BacHang(@hang) IS NULL OR dbo.ufn_BR_BacHang(@hangMoi)<dbo.ufn_BR_BacHang(@hang)
 OR NOT EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@hangMoi,@tu,@den,@m,NULL) WHERE ma_phong=@ph)
 OR (@hangMoi<>@hang AND EXISTS(SELECT 1 FROM dbo.ufn_TV2_PhongTrongTheoKy(@hang,@tu,@den,@m,NULL) a WHERE a.ma_phong<>@cu AND (@tu>CONVERT(date,@m) OR EXISTS(SELECT 1 FROM dbo.ufn_BR_PhongDaDon(a.ma_phong,@m))))) THROW 55422,N''Kiểm tra lịch và ưu tiên phòng cùng hạng.'',1;
 SELECT TOP(1) @xn=ma_xac_nhan,@lan=lan_xac_nhan FROM dbo.XAC_NHAN_DON WHERE ma_don=@don ORDER BY lan_xac_nhan DESC;
 IF NOT EXISTS(SELECT 1 FROM dbo.XAC_NHAN_DON x JOIN dbo.v3_PHUONG_AN_DOI_PHONG pa ON pa.ma_phuong_an=@MaPhuongAn JOIN dbo.SU_CO_PHONG sc ON sc.ma_su_co=pa.ma_su_co AND sc.ma_phong=@cu AND sc.thoi_diem_ghi_nhan<=@m WHERE x.ma_xac_nhan=@xn AND pa.luc_phan_hoi<=@m AND pa.tong_gia_de_xuat=x.tong_gia_chot AND NOT EXISTS(SELECT pa.ma_goi_de_xuat,pa.don_gia_dem_de_xuat EXCEPT SELECT x.ma_goi,x.don_gia_dem_chot)) THROW 55423,N''Cần sự cố đúng phòng và giữ nguyên giá đã chốt.'',1;
 UPDATE dbo.PHUONG_AN_DOI_PHONG SET ket_qua_ap_dung=''DA_AP_DUNG'',luc_xu_ly=@m,ma_nv_xu_ly=@MaLeTan WHERE ma_phuong_an=@MaPhuongAn;
 INSERT dbo.XAC_NHAN_DON(ma_don,lan_xac_nhan,ma_phuong_an,luc_xac_nhan,ma_nv_xac_nhan,gio_check_in_thong_bao,ma_goi,don_gia_dem_chot,tong_gia_chot,muc_coc_chot)
 SELECT @don,@lan+1,@MaPhuongAn,@m,@MaLeTan,gio_check_in_thong_bao,ma_goi,don_gia_dem_chot,tong_gia_chot,muc_coc_chot FROM dbo.XAC_NHAN_DON WHERE ma_xac_nhan=@xn;
 UPDATE dbo.DON_DAT_PHONG SET ma_phong_du_kien=@ph WHERE ma_don=@don;
 COMMIT; END TRY BEGIN CATCH IF XACT_STATE()<>0 ROLLBACK; THROW; END CATCH;
END;');
 GRANT EXECUTE ON dbo.usp_BR_ThayPhongTruocNhan TO br_le_tan;
 COMMIT; PRINT N'Đã cài lớp quy tắc bổ sung.';
END TRY BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
END CATCH;
