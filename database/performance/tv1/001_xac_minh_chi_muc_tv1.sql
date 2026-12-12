-- TV1: metadata chỉ đọc; không đọc dữ liệu nghiệp vụ.
USE HotelBooking_tv1_testview;
GO
IF DB_NAME()<>N'HotelBooking_tv1_testview' THROW 51000,N'Sai DB lab.',1;

SELECT s.name AS ten_schema,t.name AS ten_bang,i.name AS ten_index,i.type_desc,
       i.is_primary_key,i.is_unique,i.is_disabled,k.cot_khoa,inc.cot_include,i.filter_definition
FROM sys.tables AS t
JOIN sys.schemas AS s ON s.schema_id=t.schema_id
JOIN sys.indexes AS i ON i.object_id=t.object_id
OUTER APPLY (
 SELECT STRING_AGG(CONVERT(nvarchar(max),QUOTENAME(c.name)+
        CASE WHEN ic.is_descending_key=1 THEN N' DESC' ELSE N' ASC' END),N', ')
        WITHIN GROUP(ORDER BY ic.key_ordinal) AS cot_khoa
 FROM sys.index_columns AS ic JOIN sys.columns AS c
 ON c.object_id=ic.object_id AND c.column_id=ic.column_id
 WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.key_ordinal>0
 AND ic.is_included_column=0
) AS k
OUTER APPLY (
 SELECT STRING_AGG(CONVERT(nvarchar(max),QUOTENAME(c.name)),N', ')
        WITHIN GROUP(ORDER BY ic.index_column_id) AS cot_include
 FROM sys.index_columns AS ic JOIN sys.columns AS c
 ON c.object_id=ic.object_id AND c.column_id=ic.column_id
 WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id AND ic.is_included_column=1
) AS inc
WHERE s.name=N'dbo' AND i.is_hypothetical=0
AND t.name IN (N'PHONG',N'HANG_PHONG',N'SU_CO_PHONG',N'VAN_HANH_PHONG',
 N'CHANG_LUU_TRU',N'DON_DAT_PHONG',N'LUOT_GIU_PHONG',N'BANG_GIA_PHONG',
 N'GOI_LUU_TRU',N'CHI_TIET_GOI',N'LICH_NGAY_LE',N'XAC_NHAN_DON',
 N'KHOAN_COC',N'XU_LY_COC',N'LUOT_LUU_TRU')
ORDER BY s.name,t.name,i.index_id;
GO
