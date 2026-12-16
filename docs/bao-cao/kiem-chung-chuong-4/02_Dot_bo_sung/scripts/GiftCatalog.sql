
SET NOCOUNT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%GiftCatalog' THROW 55990,'QA only',1;
SELECT DB_NAME() AS fixture, @@SPID AS spid;
SELECT DISTINCT OBJECT_NAME(d.referencing_id) AS referencing_object, o.type_desc
FROM sys.sql_expression_dependencies d JOIN sys.objects o ON o.object_id=d.referencing_id
WHERE d.referenced_id=OBJECT_ID('dbo.PHAT_SINH_CHANG')
 OR d.referenced_entity_name='PHAT_SINH_CHANG'
ORDER BY referencing_object;
SELECT OBJECT_NAME(p.major_id) AS object_name, u.name AS principal_name,p.permission_name,p.state_desc
FROM sys.database_permissions p JOIN sys.database_principals u ON u.principal_id=p.grantee_principal_id
WHERE p.major_id=OBJECT_ID('dbo.PHAT_SINH_CHANG')
ORDER BY principal_name,permission_name;
SELECT OBJECT_NAME(o.object_id) AS result_or_module
FROM sys.objects o JOIN sys.sql_modules m ON m.object_id=o.object_id
WHERE m.definition LIKE '%tang_dich_vu_br40%';
SELECT name AS related_column FROM sys.columns
WHERE object_id=OBJECT_ID('dbo.PHAT_SINH_CHANG') AND
 (name LIKE '%tang%' OR name LIKE '%goi%' OR name LIKE '%phi%' OR name LIKE '%xac_nhan%');
