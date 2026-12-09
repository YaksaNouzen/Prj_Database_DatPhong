# View nghiệp vụ TV2 (Lễ tân)

| View | Một dòng | Dùng để |
| --- | --- | --- |
| `dbo.v_TV2_DonVaXacNhan` | Một đơn đặt phòng | Xem giờ nhận đã báo theo phiên bản mới nhất. Đơn chưa xác nhận vẫn có dòng, cột xác nhận để trống. |
| `dbo.v_TV2_PhongDangO` | Một chặng đang mở của đơn đang ở | Xác định phòng thực tế. Với khách theo gói đã chuyển, lấy phòng đích lần bàn giao cuối thay vì phòng mở chặng. |
| `dbo.v_TV2_LienHeGanNhat` | Một đơn đặt phòng | Xem lần liên hệ gần nhất, kể cả liên hệ qua phương án đổi phòng. Không có nhật ký thì các cột liên hệ để trống. |
| `dbo.v_TV2_BuongPhong_PhongDangO` | Một phòng đang có khách | Dành cho buồng phòng: chỉ có mã và số phòng, không có mã đơn, tên, điện thoại, email hay tiền. Phòng không xuất hiện ở đây chưa chắc trống hoặc sẵn sàng giao. |

Các view đọc trạng thái hiện hành, không có tham số và không dựng lịch sử tại một mốc quá khứ. Dùng `WHERE`/`ORDER BY` khi đọc view nếu cần lọc hoặc sắp xếp. Ba view đầu là nội bộ lễ tân, không cấp chung cho buồng phòng.

## Chạy và thử trong SSMS

1. Tạo DB thử rỗng tên `HotelBooking_TV2_...`, rồi chạy [DDL lược đồ](../schema/001_schema.sql) **hoặc** bộ DDL theo TV, không chạy cả hai.
2. Nạp [fixture TV2](../queries/fixtures/tv2_le_tan_fixture.sql).
3. Chạy [001_view_tv2.sql](001_view_tv2.sql), rồi [002_quyen_view_tv2.sql](002_quyen_view_tv2.sql) trên chính DB đó. Các file không sửa bảng và không gán quyền cho tài khoản thật.
4. Chạy [003_kiem_thu_view_tv2.sql](003_kiem_thu_view_tv2.sql) để kiểm tra 4 view và quyền. Script dùng user thử không có login, rồi rollback sau khi kiểm tra.

Script quyền chỉ `GRANT SELECT` trên đúng view buồng phòng cho role `rl_TV2_BuongPhong_XemPhongDangO`. Khi triển khai, DBA mới thêm database user vào role. Không gán người dùng cần bị giới hạn vào `db_datareader`, `db_owner` hay role khác có quyền đọc dữ liệu gốc; quyền cộng thêm có thể cho họ đọc qua lối khác. Ba view TV2 nội bộ không nằm trong quyền của role này. Cách cấp quyền dựa trên các đối tượng cùng chủ sở hữu `dbo` ([Microsoft Learn: ownership chaining](https://learn.microsoft.com/en-us/sql/t-sql/statements/grant-schema-permissions-transact-sql)).
