# View và phân quyền TV5 · Quản lý

Cài [004_view_tv5.sql](004_view_tv5.sql) rồi [005_quyen_tv5.sql](005_quyen_tv5.sql). Kiểm thử ở [006_kiem_thu_view_tv5.sql](006_kiem_thu_view_tv5.sql).

| View | Người dùng | Nội dung |
| --- | --- | --- |
| `v_TV5_KhachXemDonCuaToi` | Khách hàng (view phân quyền) | Đơn của chính khách đang đăng nhập (`kh.sql_login = USER_NAME()`): hạng, phòng dự kiến, ngày đến/đi, trạng thái, tổng cọc đã nộp. Không có số giấy tờ, điện thoại, email. |
| `v_TV5_TienThucThuTheoNgay` | Quản lý, báo cáo | Theo ngày: tiền cọc, tiền thu, tiền hoàn, tiền ròng. |
| `v_TV5_SuDungVatTu` | Quản lý, báo cáo | Theo vật tư và tháng: nhập, xuất bán cho khách, xuất dùng nội bộ. Chỉ tính chứng từ đã ghi sổ. |

| Role | Quyền |
| --- | --- |
| `rl_TV5_KhachHang` | SELECT `v_TV5_KhachXemDonCuaToi` |
| `rl_TV5_BaoCao` | SELECT hai view báo cáo và `ufn_TV5_TienThucThu`, EXECUTE `ufn_TV5_CongSuatPhong` |
| `rl_TV5_QuanLy` | Thành viên `rl_TV5_BaoCao` + EXECUTE bốn thủ tục TV5 |

Khách không có quyền trên `KHACH_HANG` hay `DON_DAT_PHONG` mà vẫn đọc được view nhờ **ownership chaining**: view và bảng cùng chủ `dbo`, nên SQL Server chỉ kiểm tra quyền ở view.

## Kết quả kiểm thử (05/12/2026, SQL Server 2022)

| Ca | Đầu vào | Mong đợi | Thực tế | Kết quả |
| --- | --- | --- | --- | --- |
| V01 | `kh_minh` và `kh_hoa` đọc view | Minh: 1,2,7 · Hoa: 3,4 | Minh: 1,2,7 · Hoa: 3,4 | PASS |
| V02 | `kh_minh` SELECT `so_giay_to` từ `KHACH_HANG` | Lỗi 229, view không có cột đó | 229, không có cột | PASS |
| V03 | `bc_test` đọc báo cáo rồi gọi `usp_TV5_ThemBangGia` | Đọc được, gọi thủ tục lỗi 229 | 7 dòng, lỗi 229 | PASS |
