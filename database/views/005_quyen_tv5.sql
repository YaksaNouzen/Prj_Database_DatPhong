-- TV5 · Quản lý · 3 role SQL Server và quyền theo công việc
-- Chạy sau 002_function_tv5.sql, 002_procedure_tv5.sql và 004_view_tv5.sql.
--
-- Nguyên tắc "quyền tối thiểu": mỗi role chỉ được đúng thứ công việc cần, KHÔNG cấp quyền trên bảng.
--   rl_TV5_KhachHang : chỉ đọc view đơn của chính mình.
--   rl_TV5_BaoCao    : đọc các báo cáo (view, function), không sửa được gì.
--   rl_TV5_QuanLy    : như BaoCao + gọi 4 procedure nghiệp vụ quản lý.
-- Người dùng thật được thêm vào role bằng: ALTER ROLE rl_TV5_QuanLy ADD MEMBER [nv_an];
-- Quản lý sửa giá/đổi hạng CHỈ qua procedure → luôn đi qua kiểm tra quyền, khóa, giao dịch và audit.
IF OBJECT_ID(N'dbo.v_TV5_KhachXemDonCuaToi', N'V') IS NULL OR OBJECT_ID(N'dbo.usp_TV5_ThemBangGia', N'P') IS NULL
    THROW 55902, N'Chạy view, function và procedure TV5 trước khi cấp quyền.', 1;

IF DATABASE_PRINCIPAL_ID(N'rl_TV5_KhachHang') IS NULL CREATE ROLE [rl_TV5_KhachHang] AUTHORIZATION [dbo];
IF DATABASE_PRINCIPAL_ID(N'rl_TV5_BaoCao')    IS NULL CREATE ROLE [rl_TV5_BaoCao]    AUTHORIZATION [dbo];
IF DATABASE_PRINCIPAL_ID(N'rl_TV5_QuanLy')    IS NULL CREATE ROLE [rl_TV5_QuanLy]    AUTHORIZATION [dbo];
GO

-- Khách hàng
GRANT SELECT ON OBJECT::dbo.v_TV5_KhachXemDonCuaToi TO [rl_TV5_KhachHang];

-- Báo cáo
GRANT SELECT  ON OBJECT::dbo.v_TV5_TienThucThuTheoNgay TO [rl_TV5_BaoCao];
GRANT SELECT  ON OBJECT::dbo.v_TV5_SuDungVatTu         TO [rl_TV5_BaoCao];
GRANT SELECT  ON OBJECT::dbo.ufn_TV5_TienThucThu       TO [rl_TV5_BaoCao];   -- TVF dùng quyền SELECT
GRANT EXECUTE ON OBJECT::dbo.ufn_TV5_CongSuatPhong     TO [rl_TV5_BaoCao];   -- scalar dùng quyền EXECUTE

-- Quản lý = báo cáo + nghiệp vụ
ALTER ROLE [rl_TV5_BaoCao] ADD MEMBER [rl_TV5_QuanLy];   -- role lồng role: quản lý thừa hưởng quyền báo cáo
GRANT EXECUTE ON OBJECT::dbo.usp_TV5_ThemBangGia    TO [rl_TV5_QuanLy];
GRANT EXECUTE ON OBJECT::dbo.usp_TV5_DoiHangPhong   TO [rl_TV5_QuanLy];
GRANT EXECUTE ON OBJECT::dbo.usp_TV5_DuyetBoiThuong TO [rl_TV5_QuanLy];
GRANT EXECUTE ON OBJECT::dbo.usp_TV5_PhanCongVaiTro TO [rl_TV5_QuanLy];
GO
