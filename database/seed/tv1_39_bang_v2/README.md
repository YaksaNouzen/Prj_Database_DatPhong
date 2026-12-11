# Dữ liệu mẫu khách sạn · 39 bảng · v2

Chọn `HotelBooking_tv1_testview` trong SSMS. Với DB mới, cần có schema theo thành viên (mốc `67e88ea`) và chưa có dữ liệu. Giữ nguyên chốt DB và chốt chống nạp chồng.

1. [01 · Danh mục và nhân sự](01_danh_muc_va_nhan_su.sql)
2. [02 · Đặt phòng và xác nhận](02_dat_phong_va_xac_nhan.sql)
3. [03 · Lưu trú, vận hành và phản hồi](03_luu_tru_van_hanh_va_phan_hoi.sql)
4. [04 · Hóa đơn, thanh toán và kiểm toán](04_hoa_don_thanh_toan_va_kiem_toan.sql)

Nếu file 01 đã thành công và file 02 bản cũ báo Msg 544, giữ dữ liệu 01. Xác nhận giao dịch file 02 đã kết thúc và cả 9 bảng đích của file đó đều rỗng theo hướng dẫn bàn giao, sau đó mở cửa sổ truy vấn mới để chạy **nguyên file 02 v2**. Chỉ chạy 03 rồi 04 sau khi 02 báo đã commit. Nếu còn giao dịch mở hoặc gặp dữ liệu đích đã có, dừng và giữ nguyên dữ liệu.

Các file phủ TV1–TV5. Mỗi bảng có chú thích TV phụ trách.
