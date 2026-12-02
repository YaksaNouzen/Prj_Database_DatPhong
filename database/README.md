# Triển khai cơ sở dữ liệu trên SQL Server

## Tạo CSDL phát triển trong SSMS

Mở `00_create_database.sql` trong SSMS, kết nối instance SQL Server dành cho đồ án rồi bấm **Execute**. Tài khoản cần quyền tạo CSDL nếu instance chưa có `HotelBooking`. Script tạo CSDL khi cần và chuyển cửa sổ đang chạy sang CSDL đó. Nếu đã có CSDL cùng tên, hãy xác nhận đó là CSDL phát triển của nhóm trước khi chạy các script DDL sau này.

Trên cơ sở dữ liệu phát triển mới, chạy lần lượt các file trong [`migrations/`](migrations/) từ `001` đến `014`. Các migration `001`–`013` tạo 39 bảng và ràng buộc. Migration `014` tạo hai view `LICH_PHONG` và `VAT_TU_DICH_VU`. Mỗi migration chạy trong một giao dịch riêng. Nếu gặp lỗi, dừng trước khi chạy file tiếp theo và kiểm tra migration đã báo lỗi.

Các quy tắc liên nhiều dòng hoặc nhiều bảng, như chống trùng lịch khi hai phiên giữ phòng đồng thời, cập nhật tồn khi ghi sổ và kiểm tra tổng phân bổ, được triển khai trong giao dịch nghiệp vụ. Xem [lược đồ quan hệ tổng](../docs/design/luoc-do-quan-he-tong.md#ràng-buộc-dùng-chung) để đối chiếu phạm vi từng ràng buộc.

## Nơi đặt SQL sau khi chốt thiết kế

| Đường dẫn | Nội dung |
|---|---|
| `migrations/` | DDL T-SQL theo phiên bản, chạy trong SSMS theo số thứ tự. Dùng mẫu `001_mo_ta.sql`, `002_mo_ta.sql`. |
| `seed/` | Dữ liệu mẫu sinh bằng T-SQL. Dùng dữ liệu tiếng Việt giả và ghi rõ cách chạy lại. |
| `programmability/` | Nguồn view, procedure, function và trigger. Ghi thứ tự chạy hoặc chỉ rõ migration triển khai từng đối tượng. |
| `security/` | Role và quyền trên SQL Server theo phạm vi của từng công việc. |
| `queries.sql` | Truy vấn nghiệp vụ, mỗi truy vấn có mã và câu hỏi. |
| `performance/` và `backup/` | Kế hoạch thực thi, chỉ mục và thao tác sao lưu/phục hồi khi tới mốc hoàn thiện CSDL. |

Mỗi thay đổi DDL ghi mã UC/BR liên quan và phụ thuộc vào các script trước đó. Người tích hợp chốt số thứ tự khi review PR. Nếu một script đã được nhóm áp dụng, đưa điều chỉnh vào script có số mới để mọi người chạy theo cùng thứ tự.

## Thứ tự phụ thuộc giữa TV1 và TV2

Khi dựng CSDL mới, lấy `database/migrations/001`–`014` làm bộ DDL tích hợp. Script `database/001_tv1_customer.sql` trên `feature/customers` là bản thiết kế trước khi chốt khóa dùng chung. Nếu chạy chung, script này sẽ tạo lại bốn bảng đã có và dùng PK `(ma_don, lan_yc)` cho `YEU_CAU_THAY_DOI`. FK của phương án đổi phòng cần `YEU_CAU_THAY_DOI.ma_yeu_cau_doi`, được tạo ở migration `003`. Khi tích hợp nhánh TV1, chuyển các truy vấn và nghiệp vụ cần giữ sang schema mới trước khi chạy.

Với CSDL đã có dữ liệu từ script TV1 cũ, dùng CSDL mới để dựng bộ migration, rồi đối chiếu từng loại dữ liệu trước khi chuyển. Khi chuyển yêu cầu, giữ bảng ánh xạ `(ma_don, lan_yc)` sang `ma_yeu_cau_doi` mới để nối lại bản ghi liên quan. Bản ghi đề xuất xếp hoặc thay phòng do sự cố cần được phân loại riêng vì schema tích hợp tách yêu cầu của khách khỏi phương án của lễ tân.

Trình tự cho các bảng liên quan gồm:

1. TV1 tạo `KHACH_HANG`. TV5 chuẩn bị bảng danh mục và nhân viên mà đơn hoặc lượt giữ tham chiếu.
2. TV2 tạo một lần `LUOT_LUU_TRU` và `DON_DAT_PHONG`, với FK từ lượt tới `KHACH_HANG` và từ đơn tới lượt.
3. TV1 tạo `YEU_CAU_THAY_DOI` với PK `ma_yeu_cau_doi` và FK `ma_don` đến `DON_DAT_PHONG.ma_don`.
4. TV2 tạo `PHUONG_AN_DOI_PHONG` sau khi các đích FK đã có, gồm `SU_CO_PHONG` của TV3 và `YEU_CAU_THAY_DOI.ma_yeu_cau_doi` của TV1. Tạo FK liên hệ đến `PHUONG_AN_DOI_PHONG.ma_phuong_an` sau khi bảng phương án có mặt.

Chi tiết tại [lược đồ TV1](../docs/design/tv1-luoc-do-quan-he.md) và [lược đồ TV2](../docs/design/tv2-luoc-do-quan-he.md).
