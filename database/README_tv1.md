# TV1 · Khách hàng: cách chạy trong SSMS

Phạm vi: UC01–04, UC21, UC28. Bộ này gồm Q01a/Q01b, Q02–Q04, 3 view nội bộ, 3 procedure chỉ đọc, 2 function, trigger BR39, audit demo và 2 index thử. Các luồng ghi đặt/đổi/hủy thực tế, phân quyền login và xử lý phản hồi của quản lý chưa được triển khai trong bộ TV1 này.

## CSDL và file tạo DB chung

[00_create_database.sql](00_create_database.sql) là nguyên bản từ local main commit 2cce641dab405529c2c79c823e30f776fbb76254. File có USE master, tạo HotelBooking nếu chưa có, sau đó USE HotelBooking và SELECT DB_NAME(). Không có DROP, ALTER DATABASE hoặc đổi tên DB.

File chung dùng cho môi trường nhóm khi người thực hiện đã chọn đúng mục đích. **Không tự chạy file này để dựng hoặc đổi tên HotelBooking_tv1_testview.** Chạy file chung sẽ chuyển cửa sổ sang HotelBooking dù trước đó chọn lab. Không tiếp tục chạy schema/seed lab khi cửa sổ còn ở HotelBooking.

Bộ kiểm TV1 dùng đúng HotelBooking_tv1_testview. Chị tự chuẩn bị DB lab rỗng nếu cần dựng mới; gói không cung cấp lệnh tạo/đổi tên DB lab. Khi lab hiện tại đã có schema/dữ liệu 39/74, bỏ qua toàn bộ bước schema và seed.

Trước mỗi file, kiểm dropdown DB và các lệnh USE. Khối chọn lại lab (chỉ khi DB đó đã tồn tại):

~~~sql
USE HotelBooking_tv1_testview;
GO
SELECT DB_NAME() AS database_name;
~~~

## Thứ tự chạy

Chạy thủ công từng file/batch tới GO, không chạy cả thư mục một lần. Các đường dẫn tính từ database/.

| Bước | File | Tạo ra / điều kiện |
|---|---|---|
| Tham chiếu | [00_create_database.sql](00_create_database.sql) | DB chung HotelBooking; không phải bước dựng lab |
| 1 | [schema/theo-tv/001_tao_bang_theo_tv.sql](schema/theo-tv/001_tao_bang_theo_tv.sql) | 39 bảng; chỉ DB lab rỗng |
| 2 | [schema/theo-tv/002_chi_muc_va_fk_bo_sung.sql](schema/theo-tv/002_chi_muc_va_fk_bo_sung.sql) | FK/chỉ mục bổ sung theo thành viên |
| 3 | [seed/tv1_39_bang_v2/01_danh_muc_va_nhan_su.sql](seed/tv1_39_bang_v2/01_danh_muc_va_nhan_su.sql) | Nhóm dữ liệu đầu; DB chưa có data |
| 4 | [seed/tv1_39_bang_v2/02_dat_phong_va_xac_nhan.sql](seed/tv1_39_bang_v2/02_dat_phong_va_xac_nhan.sql) | Đơn/lượt/cọc/xác nhận; đúng v2 sửa IDENTITY |
| 5 | [seed/tv1_39_bang_v2/03_luu_tru_van_hanh_va_phan_hoi.sql](seed/tv1_39_bang_v2/03_luu_tru_van_hanh_va_phan_hoi.sql) | Lưu trú/vận hành/phản hồi |
| 6 | [seed/tv1_39_bang_v2/04_hoa_don_thanh_toan_va_kiem_toan.sql](seed/tv1_39_bang_v2/04_hoa_don_thanh_toan_va_kiem_toan.sql) | Hoàn tất bộ 39 bảng/74 dòng |
| 7 | [views/006_view_tv1.sql](views/006_view_tv1.sql) | 3 view nội bộ, không GRANT |
| 8 | [functions/003_function_tv1.sql](functions/003_function_tv1.sql) | Tính tiền hoàn thêm và chọn tỷ lệ |
| 9 | [procedures/003_procedure_tv1.sql](procedures/003_procedure_tv1.sql) | Tra phòng, tra giá, xem trước hủy; chỉ đọc |
| 10 | [triggers/003_trigger_tv1.sql](triggers/003_trigger_tv1.sql) | BR39 bản lab, AFTER INSERT |
| 11 tùy chọn lab | [triggers/004_trigger_audit_tv1_lab.sql](triggers/004_trigger_audit_tv1_lab.sql) | Audit INSERT phản hồi dùng bảng chung, TV5 cần review |
| 12 | [queries/tv1_khach_hang.sql](queries/tv1_khach_hang.sql) | Q01a/b–Q04 độc lập, mã khách demo |
| 13 | Các file kiểm bên dưới | Từng ca, không nạp lại seed |
| 14 | [performance/tv1/README_tv1.md](performance/tv1/README_tv1.md) | Metadata → đo → chỉ mục → đối chiếu; không xóa index để dựng lại baseline |

**Không chạy seed vào DB đã có dữ liệu; không chạy lại file đã báo thành công.** Giữ nguyên guard và thứ tự01→02v2→03→04. Không trộn seed hiệu năng lớn/fixture theo Q cũ. Nạp seed trước khi cài trigger TV1. Không drop/xóa/đổi tên DB đang dùng để ép chạy lại.

## Kiểm thử và kết quả đã xác nhận

| Phần | File kiểm | Mốc đã kiểm trong Work |
|---|---|---|
| Truy vấn | [queries/tests/201_kiem_thu_tv1.sql](queries/tests/201_kiem_thu_tv1.sql) | Q01a/b–Q04 và các ca sâu đã bàn giao; mô phỏng CTE ghi rõ |
| View | [views/007_kiem_thu_view_tv1.sql](views/007_kiem_thu_view_tv1.sql) | 3 view, khách 2 |
| Procedure | [procedures/tests/201_kiem_thu_tv1.sql](procedures/tests/201_kiem_thu_tv1.sql) | Q01a: 2 ca, Q01b: 2 ca, Q04: 3 ca |
| Function | [functions/tests/201_kiem_thu_function_tv1.sql](functions/tests/201_kiem_thu_function_tv1.sql) | Tiền hoàn: 4 ca; tỷ lệ: 5 ca |
| Trigger | [triggers/tests/201_kiem_thu_trigger_tv1.sql](triggers/tests/201_kiem_thu_trigger_tv1.sql) | BR39: 4 ca; audit: 2 ca |
| Hiệu năng | [performance/tv1/evidence/doi-chieu.csv](performance/tv1/evidence/doi-chieu.csv) | Logical reads26→26,66→66,16→16; chưa chứng minh tăng tốc |

Ví dụ EXEC chỉ đọc đã kiểm, chạy riêng khi procedure đã được tạo:

~~~sql
EXEC dbo.usp_TV1_TraPhongTrong
    @MaHang=2, @NgayDen='20261218', @NgayDi='20261220',
    @MocLuc='2026-12-08T10:00:00';
~~~

Kỳ vọng Cao cấp còn1 phòng. Ca18–21/12 trả0 dòng. Q01b cùng kỳ18–20/12 có2 phương án giá1.800.000đ. Q04 khách 2/đơn2 hủy19/12/2026 lúc14:00 hoàn dự kiến270.000đ.

Các test trigger có INSERT tạm và ROLLBACK, cần cửa sổ riêng với @@TRANCOUNT=0; identity có thể nhảy. Audit âm không chạy đồng thời phiên khác thêm phản hồi. File mới chỉ kiểm tĩnh, không tự execute lại trong lần đóng gói. Kết quả Work do chị trực tiếp chạy; không giả lập raw Messages/sqlplan.

## Mã lỗi và điểm cần review

| Mã | Ý nghĩa |
|---|---|
| 51001 | BR39: đơn chưa DA_TRA; trong loader cũng dùng mã này cho kiểm schema, phải đọc ngữ cảnh |
| 51002 | BR39: lượt chưa đủ điều kiện hoàn tất |
| 51010–51012 | Guard ca thử: giao dịch mở, cách sinh khóa, thiếu trigger |
| 10609 | DDL index cũ sai do computed loai_phieu trong filter; bản gói đã sửa |

- PHAN_HOI trong DDL thật chọn một ma_luot hoặc ma_don theo CHECK XOR; tài liệu logic còn mô tả khác, cần nhóm chốt. LUOT_LUU_TRU không có cột hoàn tất; trigger lab diễn giải có ít nhất 1 DA_TRA và không còn đơn ngoài DA_TRA/DA_HUY/NO_SHOW. Không trình bày đó là quy tắc đã duyệt cho DB nhóm.
- Audit chỉ demo lab; TV5 chủ trì audit dùng chung. Không ghi nội dung phản hồi, không suy actor từ chủ đơn. Không tự thêm trùng trigger của nhóm.
- View và procedure lọc mã khách demo chưa phải phân quyền. Hai khách mẫu chưa có sql_login; chưa kiểm đăng nhập, GRANT hoặc tách quyền.
- Q04 chỉ xem trước, không ghi hủy/hoàn và chưa xử lý BR29. BR22/AC09 về thu cọc lễ còn mâu thuẫn, không giải quyết trong bộ này.
- Hàm tiền giữ phép ép tổng nhận decimal(28,0); chưa hỗ trợ mọi tổng 38 chữ số. Tỷ lệ theo phần trăm, miền nghiệp vụ 0..100.
- Hai index là thử nghiệm lab; không khẳng định đủ chỉ tiêu chỉ mục toàn nhóm.

Thiết kế và nguồn đóng gói: [README_TV1 ở gốc](../README_TV1.md), [nguồn schema/seed](../NGUON_SCHEMA_SEED.json), [kiểm tĩnh](../KIEM_TRA_TINH.md). Mỗi thư mục có README_tv1 riêng.

Bố cục tài liệu tham khảo database/README.md trên local main 2cce641 và database/README_tv5.md tại commit 4507a7aca4d73ab9a4b5c90c129134ddc28f7ea0 trên origin/feature/management. README_tv5 chưa có trong local main; chưa xác minh remote do DNS. Chỉ theo bố cục “Phạm vi / Thứ tự chạy / Mã lỗi”, không sao chép phạm vi TV5 hay kết quả kiểm của TV5 sang TV1.