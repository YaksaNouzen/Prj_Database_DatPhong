-- Chạy sau khi nạp seed với @Moc = '2026-12-04T10:00:00'.
IF DB_NAME() NOT LIKE N'HotelBooking[_]Seed[_]TV2[_]%'
    THROW 54010, N'Chọn DB thử HotelBooking_Seed_TV2_.', 1;
SET NOCOUNT ON;

DECLARE @Moc datetime2(0) = '2026-12-04T10:00:00';
IF (SELECT COUNT(*) FROM dbo.DON_DAT_PHONG) <> 100000
   OR (SELECT COUNT(*) FROM dbo.LUOT_GIU_PHONG) <> 100000
   OR (SELECT COUNT(*) FROM dbo.PHONG) <> 200
   OR (SELECT COUNT(*) FROM dbo.LUOT_GIU_PHONG WHERE luc_giu <= @Moc AND @Moc < luc_het_han
       AND (luc_ket_thuc IS NULL OR @Moc < luc_ket_thuc)) <> 100
    THROW 54011, N'Seed không khớp bản mặc định tại mốc 10:00.', 1;

IF NOT EXISTS
(
    SELECT 1 FROM dbo.LUOT_GIU_PHONG AS g
    JOIN dbo.PHONG AS p ON p.ma_phong = g.ma_phong
    WHERE p.so_phong = N'Mẫu-001' AND p.ma_hang = 1
      AND g.ngay_den_giu = '2026-12-06' AND g.ngay_di_giu = '2026-12-07'
      AND g.luc_giu <= @Moc AND @Moc < g.luc_het_han AND g.luc_ket_thuc IS NULL
)
    THROW 54012, N'Lượt giữ Mẫu-001 không khớp tham số Q02.', 1;

SELECT p.so_phong, p.ma_hang, g.ngay_den_giu, g.ngay_di_giu, g.luc_giu, g.luc_het_han
FROM dbo.LUOT_GIU_PHONG AS g JOIN dbo.PHONG AS p ON p.ma_phong = g.ma_phong
WHERE p.so_phong = N'Mẫu-001' AND g.luc_giu <= @Moc AND @Moc < g.luc_het_han
  AND (g.luc_ket_thuc IS NULL OR @Moc < g.luc_ket_thuc);

SELECT t.name AS ten_bang, i.name AS ten_chi_muc, i.is_unique, i.is_primary_key,
       c.name AS ten_cot, ic.key_ordinal, ic.is_included_column, i.filter_definition,
       p.row_count, p.used_page_count * 8 AS used_kib
FROM sys.tables AS t
JOIN sys.indexes AS i ON i.object_id = t.object_id
JOIN sys.index_columns AS ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
JOIN sys.columns AS c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
JOIN sys.dm_db_partition_stats AS p ON p.object_id = i.object_id AND p.index_id = i.index_id
WHERE t.schema_id = SCHEMA_ID(N'dbo')
  AND t.name IN (N'LUOT_GIU_PHONG',N'DON_DAT_PHONG',N'PHONG',N'CHANG_LUU_TRU',N'VAN_HANH_PHONG',
                 N'SU_CO_PHONG',N'HANG_PHONG',N'NHAN_VIEN',N'KHACH_HANG',N'LUOT_LUU_TRU')
ORDER BY t.name, i.index_id, ic.key_ordinal, ic.index_column_id;
