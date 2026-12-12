# TV5 · Quản lý: cách chạy trong SSMS

Phạm vi: UC17–20, UC26–27, UC29. 13 bảng TV5 đã có trong `schema/theo-tv/001_tao_bang_theo_tv.sql` (bảng ghi `-- TV5`).

## Thứ tự chạy

Dùng một CSDL demo riêng, tên bắt đầu bằng `HotelBooking_TV5_` (ví dụ `HotelBooking_TV5_Demo`). Fixture sẽ dừng nếu tên CSDL khác hoặc bảng đã có dữ liệu, để không ghi đè CSDL chung của nhóm.

| Bước | File | Tạo ra |
|---|---|---|
| 1 | `schema/theo-tv/001_tao_bang_theo_tv.sql` | 39 bảng của cả nhóm |
| 2 | `schema/theo-tv/002_chi_muc_va_fk_bo_sung.sql` | chỉ mục, FK bổ sung |
| 3 | `functions/002_function_tv5.sql` | `ufn_TV5_CapQuyen`, `ufn_TV5_CongSuatPhong`, `ufn_TV5_TienThucThu` |
| 4 | `triggers/002_trigger_tv5.sql` | 1 trigger nghiệp vụ + 3 trigger audit |
| 5 | `procedures/002_procedure_tv5.sql` | `usp_TV5_ThemBangGia`, `usp_TV5_DoiHangPhong`, `usp_TV5_DuyetBoiThuong`, `usp_TV5_PhanCongVaiTro` |
| 6 | `views/004_view_tv5.sql` | `v_TV5_KhachXemDonCuaToi` (view phân quyền), `v_TV5_TienThucThuTheoNgay`, `v_TV5_SuDungVatTu` |
| 7 | `views/005_quyen_tv5.sql` | role `rl_TV5_KhachHang`, `rl_TV5_BaoCao`, `rl_TV5_QuanLy` |
| 8 | `queries/fixtures/tv5_quan_ly_fixture.sql` | dữ liệu mẫu cố định (mã IDENTITY cố định) |
| 9 | `queries/tv5_quan_ly.sql` | 20 truy vấn Q01–Q20, kết quả mẫu ở `queries/ket-qua-tv5.txt` |
| 10 | `triggers/tests/101_kiem_thu_trigger_tv5.sql` | T01–T02, kết quả `triggers/tests/ket-qua-tv5-trigger.txt` (2/2 PASS) |
| 11 | `procedures/tests/101_kiem_thu_tv5.sql` | F01–F03, P01–P19, kết quả `procedures/tests/ket-qua-tv5.txt` (22/22 PASS) |
| 12 | `views/006_kiem_thu_view_tv5.sql` | V01–V03 (3/3 PASS, kết quả trong `views/README_tv5.md`) |
| 13 | `procedures/tests/102_hai_phien_tv5.sql` | hai phiên đồng thời, cách chạy và kết quả trong `procedures/README_tv5.md` |
| 14 | `performance/tv5/` | chỉ mục và kế hoạch thực thi trên 300.000 dòng nhật ký, xem `performance/tv5/README_tv5.md` |
| 15 | `backup/tv5_sao_luu_phuc_hoi.sql` | sao lưu, phục hồi ra CSDL mới, chép lại phần bị xóa. Kết quả: `backup/ket-qua-tv5.txt` |

Chạy bước 10–12 ngay sau bước 8, theo thứ tự đó: fixture tạo một lượt giữ phòng 30 phút tính từ lúc nạp, ca P06 cần lượt giữ đó còn hiệu lực. Kiểm thử gọi procedure thật nên làm đổi dữ liệu; muốn chạy lại thì dựng lại CSDL từ bước 1. Bước 13 và 14 mỗi lần cũng dùng một CSDL thử dựng mới.

Ở bước 15, sửa `@ThuMuc` thành thư mục SQL Server được ghi, ví dụ `C:\SQLBackup\` trên Windows (tạo thư mục trước).

## Mã lỗi

| Dải | Nơi ném |
|---|---|
| 55000–55033 | procedure TV5 (55000 khóa bận, 55001–55002 tham số, 55003 không đủ quyền, còn lại là quy tắc nghiệp vụ) |
| 55101 | trigger chống chồng hiệu lực giá |
| 55900–55950 | fixture, phân quyền, sao lưu |

Thiết kế và chuẩn hóa: `docs/design/ERD_TV5_QuanLy.png`, `docs/design/tv5-luoc-do-quan-he.md`, `docs/design/tv5-chuan-hoa-3nf.md`. Mỗi thư mục có `README_tv5.md` riêng theo khuôn TV2. Tài liệu ôn vấn đáp: `docs/hoc-tap/tv5-hieu-ban-chat.md`.
