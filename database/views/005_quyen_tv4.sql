-- TV4 · Vai trò thu ngân. Không gán user thật, không cấp quyền trên bảng hay schema.
-- Chạy sau khi đã cài hàm, view và thủ tục TV4.
-- Thu ngân chỉ đọc qua view và ghi qua thủ tục. Chuỗi sở hữu dbo cho phép view và thủ tục đọc/ghi bảng
-- mà người gọi không cần quyền trực tiếp trên bảng, nên KHACH_HANG.so_giay_to, email và sql_login không lộ ra.
IF OBJECT_ID(N'dbo.v_TV4_ThuNgan_CongNoKhach', N'V') IS NULL
   OR OBJECT_ID(N'dbo.usp_TV4_QuyetToan', N'P') IS NULL
    THROW 54501, N'Chạy 002_function_tv4.sql, 004_view_tv4.sql và 002_procedure_tv4.sql trước khi cấp quyền.', 1;

IF DATABASE_PRINCIPAL_ID(N'rl_TV4_ThuNgan') IS NULL
    CREATE ROLE [rl_TV4_ThuNgan] AUTHORIZATION [dbo];
ELSE IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'rl_TV4_ThuNgan' AND type = 'R')
    THROW 54502, N'Tên rl_TV4_ThuNgan đã được dùng cho đối tượng bảo mật khác.', 1;

GRANT SELECT ON OBJECT::dbo.v_TV4_BangKeHoaDonPhong   TO [rl_TV4_ThuNgan];
GRANT SELECT ON OBJECT::dbo.v_TV4_DoiSoatCoc          TO [rl_TV4_ThuNgan];
GRANT SELECT ON OBJECT::dbo.v_TV4_ChungTuHoaDonTong   TO [rl_TV4_ThuNgan];
GRANT SELECT ON OBJECT::dbo.v_TV4_ThuNgan_CongNoKhach TO [rl_TV4_ThuNgan];

GRANT SELECT  ON OBJECT::dbo.ufn_TV4_TongHopHoaDon TO [rl_TV4_ThuNgan];
GRANT EXECUTE ON OBJECT::dbo.ufn_TV4_CongNoDon     TO [rl_TV4_ThuNgan];
GRANT EXECUTE ON OBJECT::dbo.ufn_TV4_CocConLai     TO [rl_TV4_ThuNgan];

GRANT EXECUTE ON OBJECT::dbo.usp_TV4_NhanCoc               TO [rl_TV4_ThuNgan];
GRANT EXECUTE ON OBJECT::dbo.usp_TV4_ChotHoaDonPhong       TO [rl_TV4_ThuNgan];
GRANT EXECUTE ON OBJECT::dbo.usp_TV4_QuyetToan             TO [rl_TV4_ThuNgan];
GRANT EXECUTE ON OBJECT::dbo.usp_TV4_XuLyCocKhiDongDon     TO [rl_TV4_ThuNgan];

SELECT N'Đã cấp quyền cho rl_TV4_ThuNgan' AS ket_qua;
