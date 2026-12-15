# Bản bàn giao 3NF — HotelBooking

Bản quyết toán cuối kỳ VD-3NF-2 gồm 39 bảng, 298 cột. Một hóa đơn phòng nằm trong tối đa một hóa đơn tổng; phân bổ và cấn cọc tra mã tổng qua chi tiết quyết toán. Tìm [KT-QUYET-TOAN] trong 003 để xem các ca thử.

Xem [thay đổi trước/sau, chứng minh 39 bảng và kết quả QA](Chung_Minh_3NF.md). 001 cài cả lớp đọc v3 và ràng buộc nguồn để bảo vệ ngay từ lúc nạp. 002 nạp mẫu, 003 cài nghiệp vụ và chạy truy vấn.

# Chạy bộ vấn đáp trong SSMS

Tạo một CSDL người dùng mới, rỗng, tên tùy chọn (ví dụ `App_test` hoặc `VanDap_Fixture_Demo`). Chọn đúng CSDL đó ở từng tab SSMS. Chạy F5 toàn tệp theo thứ tự sau.

1. [001 — Lược đồ](001_Luoc_Do_Chung.sql) tạo 39 bảng, khóa và chỉ mục nền.
2. [002 — Dữ liệu mẫu](002_Du_Lieu_Mau.sql) nạp dữ liệu giả và kiểm tra quan hệ giữa xác nhận và phương án.
3. [003 — Nghiệp vụ](003_Nghiep_Vu_Chung.sql) cài view, hàm, thủ tục, trigger và quyền. Tìm Q01–Q20 trong mục lục theo TV.

Phần minh họa chạy riêng sau bước 3.

| Tệp | Cách dùng |
|---|---|
| [004 — Giao dịch đồng thời TV2](004_Giao_Dich_Dong_Thoi_TV2.sql) | Dựng fixture mới tên `VanDap_Fixture_DongThoi_<mã>`, chạy tệp rồi mở hai tab theo hướng dẫn cuối tệp. |
| [005 — Bảo mật và phân quyền](005_Bao_Mat_Phan_Quyen.sql) | Thử các vai trò trên fixture có tiền tố `VanDap_Fixture_`. Các tài khoản thử nằm trong giao dịch được rollback. |
| [006 — Sao lưu và phục hồi](006_Sao_Luu_Phu_Hoi.sql) | Dùng fixture chuyên dụng `VanDap_Fixture_SaoLuu`. Khôi phục sang DB mới và đối chiếu dòng minh họa. |

Để thử ghi, dùng fixture mới và đặt `@Test=1` trong 003. Để đo hiệu năng, dùng DB mới riêng (tên tùy chọn), đặt `@Benchmark=1` trong 002 rồi chạy 003. `003` đọc chế độ đã lưu từ `002`; các DB benchmark tạo bằng bản cũ vẫn được nhận theo tiền tố `VanDap_Bench_`. Mỗi chế độ dựng lại từ 001. Tra nghĩa từng cột trong [từ điển dữ liệu](Phu_Luc_Tu_Dien_Du_Lieu.md).

Bản vấn đáp chọn ví dụ tiêu biểu. Xem [hướng dẫn kiểm thử tiếp BR01–BR41](../../../docs/bao-cao/Ban_Giao_Kiem_Chung_BR01_BR41.md) và [ma trận minh chứng](../../../docs/bao-cao/Minh_Chung_Rang_Buoc_Nghiep_Vu_Chuong_4.md). Gói ràng buộc bổ sung cài riêng trên DB QA, không đưa vào bộ vấn đáp.
