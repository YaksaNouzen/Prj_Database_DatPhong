# TV1 — BR39 và audit demo

Theo 001_trigger_tv2.sql: CREATE OR ALTER, AFTER INSERT, inserted xử lý theo tập, không scalar lấy một dòng. Bảng PHAN_HOI và NHAT_KY_KIEM_TOAN đã có; không tạo thêm bảng.

003_trigger_tv1.sql không USE: bản BR39 lab để review trước tích hợp. Giữ CHECK XOR theo DDL thật, không giả cả ma_luot/ma_don đều bắt buộc. Theo đơn phải DA_TRA. Theo lượt: có ít nhất một DA_TRA và không còn trạng thái ngoài DA_TRA/DA_HUY/NO_SHOW. Lượt không có cột hoàn tất nên đây là diễn giải lab, cần nhóm duyệt.

004_trigger_audit_tv1_lab.sql có USE/guard lab, chỉ DEMO. TV5 sở hữu audit nhóm; không chép sang DB nhóm trước review. Chỉ JSON mã phản hồi/lượt/đơn/trạng thái, không nội dung; actor ids NULL, login lấy ORIGINAL_LOGIN. Không phụ thuộc thứ tự với BR39; rollback cùng giao dịch.

tests/201_kiem_thu_trigger_tv1.sql: chọn từng T01..T06 đến GO trong cửa sổ riêng; INSERT tạm rồi ROLLBACK, identity có thể tăng. T01/T03 hợp lệ trước1/sau0; T02 đúng51001/0; T04 đúng51002/0; T05 trước phản hồi/audit1/1,sau0/0; T06 đúng51001/0/0, không chạy đồng thời phiên khác ghi phản hồi. Hai ca audit cần cả hai trigger bật. Lỗi khác không tính đạt. Audit âm không chứng minh thứ tự chạy trigger. Chưa thêm ca nhiều hàng/update/concurrency, không tuyên bố đã kiểm các phần này.
