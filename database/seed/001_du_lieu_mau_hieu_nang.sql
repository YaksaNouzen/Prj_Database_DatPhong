-- HotelBooking | Dữ liệu giả phục vụ demo và đo hiệu năng, mốc 021.
-- Chọn DB rỗng tên HotelBooking_Seed_<mã> đã chạy đủ lược đồ trước.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;

IF DB_NAME() NOT LIKE N'HotelBooking[_]Seed[_]%' OR LEN(DB_NAME()) <= LEN(N'HotelBooking_Seed_')
    THROW 52400, N'Chỉ chạy trong DB thử riêng có tên HotelBooking_Seed_<mã>.', 1;
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
   OR OBJECT_ID(N'dbo.LUOT_GIU_PHONG', 'U') IS NULL
   OR COL_LENGTH(N'dbo.DON_DAT_PHONG', N'mien_coc_ap_dung') IS NULL
   OR NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_XU_LY_SU_CO_PHUONG_AN'
       AND is_disabled = 0 AND is_not_trusted = 0)
   OR NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.LUOT_GIU_PHONG')
       AND name = N'UX_LUOT_GIU_PHONG_don_giu' AND is_disabled = 0)
    THROW 52401, N'Cần dựng đủ DDL mốc 021 (bản gộp hoặc cả hai file theo TV).', 1;
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1)
   OR EXISTS (SELECT 1 FROM sys.check_constraints WHERE is_disabled = 1 OR is_not_trusted = 1)
   OR EXISTS (SELECT 1 FROM sys.indexes WHERE is_unique = 1 AND is_disabled = 1)
    THROW 52402, N'Không sinh dữ liệu khi khóa, chỉ mục duy nhất hoặc CHECK đang tắt/chưa được xác thực.', 1;

DECLARE @SoDon int = 100000, @SoKhach int = 20000, @SoPhong int = 200, @SoGiuDangMo int = 100;
-- Thay bằng mốc cố định (ví dụ '2026-12-04T10:00:00') nếu cần tái lập đúng ngày giờ.
DECLARE @Moc datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
DECLARE @Ngay date = CONVERT(date, @Moc);
DECLARE @NhanVien int;
IF @SoDon < 100000 OR @SoDon > 1000000
    THROW 52403, N'Số đơn phải từ 100.000 đến 1.000.000; mỗi đơn có một lượt giữ.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @LockResult int;
    EXEC @LockResult = sys.sp_getapplock @Resource = N'HotelBooking_Seed', @LockMode = 'Exclusive',
        @LockOwner = 'Transaction', @LockTimeout = 0;
    IF @LockResult < 0 THROW 52404, N'Một phiên khác đang chạy script dữ liệu mẫu.', 1;
    IF EXISTS (
        SELECT 1 FROM sys.partitions AS p JOIN sys.tables AS t ON t.object_id = p.object_id
        WHERE t.schema_id = SCHEMA_ID(N'dbo') AND p.index_id IN (0,1) AND p.rows > 0
    )
        THROW 52405, N'DB đã có dữ liệu. Dùng một DB thử rỗng khác, không chạy chồng.', 1;

    CREATE TABLE #So (n int NOT NULL PRIMARY KEY);
    ;WITH ChuSo(n) AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS D(n))
    INSERT #So(n)
    SELECT TOP (@SoDon) 1 + a.n + b.n*10 + c.n*100 + d.n*1000 + e.n*10000 + f.n*100000
    FROM ChuSo a CROSS JOIN ChuSo b CROSS JOIN ChuSo c
    CROSS JOIN ChuSo d CROSS JOIN ChuSo e CROSS JOIN ChuSo f
    ORDER BY 1;

    INSERT dbo.NHAN_VIEN(ho_ten, trang_thai) VALUES (N'Lễ tân Kiểm thử', 'HOAT_DONG');
    SET @NhanVien = CONVERT(int, SCOPE_IDENTITY());

    INSERT dbo.HANG_PHONG(ten_hang, mo_ta, trang_thai) VALUES
        (N'Tiêu chuẩn mẫu', N'Phòng đôi tiêu chuẩn', 'MO_BAN'),
        (N'Cao cấp mẫu', N'Phòng nhìn ra thành phố', 'MO_BAN'),
        (N'Gia đình mẫu', N'Phòng có thêm giường phụ', 'MO_BAN');

    SELECT ma_hang, ROW_NUMBER() OVER (ORDER BY ma_hang) AS stt
    INTO #Hang FROM dbo.HANG_PHONG;
    INSERT dbo.PHONG(so_phong, ma_hang, trang_thai_kinh_doanh)
    SELECT CONCAT(N'Mẫu-', RIGHT(CONCAT('000', s.n), 3)), h.ma_hang, 'DANG_KINH_DOANH'
    FROM #So AS s JOIN #Hang AS h ON h.stt = CASE WHEN s.n <= 120 THEN 1 WHEN s.n <= 180 THEN 2 ELSE 3 END
    WHERE s.n <= @SoPhong;

    SELECT ma_phong, ma_hang, CONVERT(int, RIGHT(so_phong, 3)) AS stt
    INTO #Phong FROM dbo.PHONG;
    CREATE UNIQUE CLUSTERED INDEX IX_Phong_stt ON #Phong(stt);

    INSERT dbo.LICH_NGAY_LE(ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)
    SELECT DATEADD(day, x.so_ngay, @Ngay), x.ten, N'Lịch giả lập phục vụ demo', @NhanVien,
           DATEADD(minute, -7 * (@SoDon + 11), @Moc)
    FROM (VALUES (-90,N'Lễ mẫu tháng trước'), (-30,N'Lễ mẫu gần đây'), (3,N'Dịp lễ mẫu sắp tới'),
                 (60,N'Lễ mẫu cuối kỳ')) AS x(so_ngay, ten);

    INSERT dbo.BANG_GIA_PHONG(ma_hang, loai_dem, tu_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
    SELECT h.ma_hang, x.loai, CONVERT(date, DATEADD(minute,-7 * (@SoDon + 11), @Moc)),
           450000 + h.stt*150000, @NhanVien, DATEADD(minute,-7 * (@SoDon + 11), @Moc)
    FROM #Hang AS h CROSS JOIN (VALUES ('THUONG'),('LE')) AS x(loai);

    INSERT dbo.KHACH_HANG(ho_ten, so_dien_thoai, email, trang_thai)
    SELECT CONCAT(CHOOSE(1+s.n%6,N'Nguyễn',N'Trần',N'Lê',N'Phạm',N'Vũ',N'Đỗ'), N' ',
                  CHOOSE(1+(s.n/6)%6,N'An',N'Bảo',N'Chi',N'Duy',N'Hà',N'Lan'), N' (mẫu ',s.n,N')'),
           CONCAT('000',RIGHT(CONCAT('0000000',s.n),7)),
           CONCAT(N'khach',s.n,N'@example.invalid'), 'HOAT_DONG'
    FROM #So AS s WHERE s.n <= @SoKhach;

    SELECT ma_khach, CONVERT(int, RIGHT(so_dien_thoai,7)) AS stt INTO #Khach FROM dbo.KHACH_HANG;
    CREATE UNIQUE CLUSTERED INDEX IX_Khach_stt ON #Khach(stt);
    INSERT dbo.LUOT_LUU_TRU(ma_khach)
    SELECT k.ma_khach FROM #So AS s JOIN #Khach AS k ON k.stt = 1 + (s.n-1)%@SoKhach;

    SELECT ma_luot, CONVERT(int, ROW_NUMBER() OVER(ORDER BY ma_luot)) AS n INTO #Luot FROM dbo.LUOT_LUU_TRU;
    CREATE UNIQUE CLUSTERED INDEX IX_Luot_n ON #Luot(n);

    -- Hạn giữ 30 phút. Mỗi phòng có ít nhất 1400 phút giữa các lần giữ lịch sử.
    -- 100 lượt đang mở thuộc 100 phòng khác nhau. Lượt còn lại đã hết hạn.
    SELECT l.ma_luot, p.ma_phong, p.ma_hang, l.n, m.luc_giu, ky.den, ky.di, bg.don_gia,
           CONVERT(decimal(19,0), bg.don_gia * a.so_dem * cs.phan_tram / 100) AS muc_coc
    INTO #Mau
    FROM #Luot AS l
    JOIN #Phong AS p ON p.stt = 1 + (l.n - 1) % @SoPhong
    CROSS APPLY (SELECT DATEADD(minute, CASE WHEN l.n <= @SoGiuDangMo THEN -(l.n % 15) ELSE -7*(l.n+10) END, @Moc) AS luc_giu) AS m
    CROSS APPLY (SELECT 1 + l.n % 14 AS dat_truoc, 1 + (l.n / 7) % 4 AS so_dem) AS a
    CROSS APPLY (SELECT DATEADD(day, a.dat_truoc, CONVERT(date,m.luc_giu)) AS den,
                        DATEADD(day, a.dat_truoc + a.so_dem, CONVERT(date,m.luc_giu)) AS di) AS ky
    CROSS APPLY (SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE AS ld WHERE ld.ngay_le >= ky.den AND ld.ngay_le < ky.di)
                             THEN 'LE' ELSE 'THUONG' END AS loai) AS k
    CROSS APPLY (SELECT CASE WHEN k.loai = 'LE' THEN 100 WHEN a.so_dem <= 2 OR a.dat_truoc <= 2 THEN 0 ELSE 30 END AS phan_tram) AS cs
    JOIN dbo.BANG_GIA_PHONG AS bg ON bg.ma_hang = p.ma_hang AND bg.loai_dem = k.loai;
    CREATE UNIQUE CLUSTERED INDEX IX_Mau_luot ON #Mau(ma_luot);

    INSERT dbo.DON_DAT_PHONG(ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, thoi_diem_dong, ly_do_dong)
    SELECT ma_luot, ma_hang, den, di,
           CASE WHEN n <= @SoGiuDangMo THEN 'CHO_KHACH_XAC_NHAN' ELSE 'DA_HUY' END,
           CASE WHEN n > @SoGiuDangMo THEN DATEADD(minute,30,luc_giu) END,
           CASE WHEN n > @SoGiuDangMo THEN 'HET_HAN_GIU' END
    FROM #Mau;

    INSERT dbo.LUOT_GIU_PHONG(ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, don_gia_dem_da_bao,
        muc_coc_da_bao, luc_ket_thuc, ly_do_ket_thuc)
    SELECT d.ma_don, m.ma_phong, m.den, m.di, @NhanVien, m.luc_giu, m.don_gia, m.muc_coc,
           CASE WHEN m.n > @SoGiuDangMo THEN DATEADD(minute,30,m.luc_giu) END,
           CASE WHEN m.n > @SoGiuDangMo THEN 'HET_HAN_GIU' END
    FROM #Mau AS m JOIN dbo.DON_DAT_PHONG AS d ON d.ma_luot = m.ma_luot;

    IF (SELECT COUNT_BIG(*) FROM dbo.DON_DAT_PHONG) <> @SoDon
       OR (SELECT COUNT_BIG(*) FROM dbo.LUOT_GIU_PHONG) <> @SoDon
       OR (SELECT COUNT_BIG(*) FROM dbo.LUOT_GIU_PHONG WHERE luc_ket_thuc IS NULL AND luc_giu <= @Moc AND luc_het_han > @Moc) <> @SoGiuDangMo
       OR EXISTS (
          SELECT 1 FROM dbo.LUOT_GIU_PHONG AS g JOIN dbo.DON_DAT_PHONG AS d ON d.ma_don = g.ma_don
          JOIN dbo.PHONG AS p ON p.ma_phong = g.ma_phong
          WHERE p.ma_hang <> d.ma_hang OR g.ngay_den_giu <> d.ngay_den OR g.ngay_di_giu <> d.ngay_di
             OR g.muc_coc_da_bao <> CASE
                 WHEN EXISTS (SELECT 1 FROM dbo.LICH_NGAY_LE AS l WHERE l.ngay_le >= d.ngay_den AND l.ngay_le < d.ngay_di)
                      THEN g.tong_gia_da_bao
                 WHEN DATEDIFF(day,d.ngay_den,d.ngay_di) <= 2 OR DATEDIFF(day,CONVERT(date,g.luc_giu),d.ngay_den) <= 2 THEN 0
                 ELSE g.tong_gia_da_bao * 0.30 END
       )
        THROW 52406, N'Sai số dòng, dữ liệu liên kết hoặc mức cọc. Hủy toàn bộ lần sinh.', 1;

    COMMIT TRANSACTION;
    SELECT @Moc AS moc_gio_khach_san, @SoDon AS don_dat_phong, @SoDon AS luot_giu_phong,
           @SoKhach AS khach_hang, @SoPhong AS phong, @SoGiuDangMo AS luot_giu_con_hieu_luc_tai_moc;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
