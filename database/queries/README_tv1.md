# TV1 — truy vấn khách hàng

Theo mẫu tv2_le_tan.sql: mỗi mã có mục tiêu và tham số, GO tách biến/batch. Q01a/b là hai phần của Q01, không đánh số lại Q02.

Chọn DB trong SSMS, chạy từng khối tv1_khach_hang.sql. Mã khách là demo; yêu cầu BR18 về tài khoản thật chưa được triển khai. Query không tham chiếu view/procedure/function mới nên chạy độc lập với các object đó, cần schema theo thành viên và dữ liệu thích hợp.

tests/201_kiem_thu_tv1.sql dùng riêng HotelBooking_tv1_testview, fixture39/74 đã nạp. Gồm ca biên Q01a, BR40, đổi khách/nhiều cọc mô phỏng Q02, Q03 đủ ba hình dạng, Q04 chín ca đã bàn giao. Các mô phỏng chỉ xuất hiện ở file test, không chèn vào query sản phẩm.

Q03 nối cả ma_don và ma_yeu_cau_doi, giữ yêu cầu không phương án và phương án trực tiếp; DONG_Y khác DA_AP_DUNG. Q04 không bao phủ BR29. Seed v2 riêng ở seed/tv1_39_bang_v2, chỉ tự nạp khi DB sạch; không chạy lại trên DB hiện có.
