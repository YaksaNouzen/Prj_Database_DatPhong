# TV1 — ba view nội bộ

Mẫu 001_view_tv2.sql, không USE và không ORDER BY trong định nghĩa. Chọn DB đích trước khi tự chạy 006_view_tv1.sql, sau schema thành viên. Không cấp quyền.

- vw_TV1_LichSuDatPhong: một dòng mỗi đơn, GROUP BY cọc trước LEFT JOIN.
- vw_TV1_YeuCauVaPhuongAnDoiPhong: FULL OUTER JOIN khớp cả hai khóa; ma_khach lấy từ đúng đơn ở cả hai nhánh.
- vw_TV1_ChinhSachHuyDon: dữ liệu đầu vào Q04, không tính quyền hủy hay tiền hoàn vì cần thời điểm.

007_kiem_thu_view_tv1.sql có USE lab và guard; chạy từng khối khách2. Ba view đã được chị kiểm trên lab, chưa làm phân quyền login. Tên/số file để nhóm review, không chạy tự động trên DB nhóm.
