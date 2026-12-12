# TV1 — hàm tính toán

Mẫu SET/CREATE OR ALTER/GO của 001_function_tv2.sql. 003_function_tv1.sql không USE, không đọc bảng.
Chọn DB đích trước khi tự chạy; tests/201_kiem_thu_function_tv1.sql chỉ SELECT trong lab, từng batch.

fn_TV1_TinhTienHoanThem(tổng nhận, đã hoàn, tổng xử lý, tỷ lệ %) giữ công thức Q04, chặn âm/chặn phần cọc chưa xử lý; bất kỳ đầu vào NULL trả NULL.
Dù tham số/kết quả decimal(38,0), tổng nhận cần vừa decimal(28,0) do công thức gốc. Tỷ lệ 0..100. Các ca đã kiểm: 270000,40000,0,NULL; chưa kiểm tràn số/giá trị ngoài miền.

fn_TV1_XacDinhTyLeHoan(thời điểm hủy,giờ check-in,loại kỳ,mốc đủ,mốc một phần,tỷ lệ đủ,tỷ lệ một phần,tỷ lệ dưới) dùng DATEADD và <=; không ghi cứng 48/24. Caller kiểm được hủy và xác nhận. Đã kiểm đúng24h,trễ1giây,đúng48h,LE,thiếu giờcheck-in. Không tự gắn hai hàm vào procedure.
