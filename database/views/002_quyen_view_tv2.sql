-- Script cấp quyền riêng. Không gán user thật, không cấp quyền cấp schema/bảng.
IF OBJECT_ID(N'dbo.v_TV2_BuongPhong_PhongDangO', N'V') IS NULL
    THROW 52501, N'Chạy 001_view_tv2.sql trước khi cấp quyền.', 1;

IF DATABASE_PRINCIPAL_ID(N'rl_TV2_BuongPhong_XemPhongDangO') IS NULL
    CREATE ROLE [rl_TV2_BuongPhong_XemPhongDangO] AUTHORIZATION [dbo];
ELSE IF NOT EXISTS (
    SELECT 1 FROM sys.database_principals
    WHERE name = N'rl_TV2_BuongPhong_XemPhongDangO' AND type = 'R'
)
    THROW 52502, N'Tên vai trò đã được dùng cho đối tượng bảo mật khác.', 1;

GRANT SELECT ON OBJECT::dbo.v_TV2_BuongPhong_PhongDangO
TO [rl_TV2_BuongPhong_XemPhongDangO];
