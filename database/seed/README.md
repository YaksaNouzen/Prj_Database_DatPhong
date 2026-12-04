# Dữ liệu giả HotelBooking

Script [001_du_lieu_mau_hieu_nang.sql](001_du_lieu_mau_hieu_nang.sql) tạo bộ dữ liệu cho mốc DDL 021, không dùng dữ liệu thật và không sửa lược đồ.

| Bảng | Số dòng mặc định | Mục đích |
|---|---:|---|
| `DON_DAT_PHONG` | 100.000 | Bảng giao dịch chính, vượt mức tối thiểu 10.000 |
| `LUOT_GIU_PHONG` | 100.000 | Bảng đo hiệu năng, mỗi đơn một lượt giữ |
| `LUOT_LUU_TRU` | 100.000 | Liên kết đơn và khách |
| `KHACH_HANG` | 20.000 | Tên tiếng Việt giả, điện thoại giả và email `example.invalid` |
| `PHONG` | 200 | Ba hạng phòng giả |

Script còn tạo một nhân viên giả, ba hạng phòng, sáu dòng bảng giá và bốn ngày lễ giả lập. Phần dữ liệu tập trung vào đặt/giữ phòng, không phải bộ mẫu đầy đủ cho hóa đơn, kho, thanh toán hay báo cáo.

## Chạy trong SSMS

1. Tạo DB rỗng tên bắt đầu bằng `HotelBooking_Seed_`, chẳng hạn `HotelBooking_Seed_Demo`. Không dùng DB chính.
2. Dựng lược đồ bằng **một** trong hai cách: chạy [`001_schema.sql`](../schema/001_schema.sql) riêng, hoặc chạy hai file trong [`theo-tv/`](../schema/theo-tv/) theo thứ tự 001 rồi 002 trên cùng DB.
3. Chọn đúng DB thử và chạy `001_du_lieu_mau_hieu_nang.sql`. Kết quả in số dòng và `moc_gio_khach_san`. Script từ chối DB đã có dữ liệu; để chạy lại, tạo DB thử mới.

Dữ liệu được ghi trong một giao dịch; nếu kiểm tra thất bại, toàn bộ lần sinh được hoàn tác. Tên người, tên phòng và mô tả dùng Unicode. Giá trị lịch lễ là dữ liệu giả, không phải lịch nghỉ chính thức. Cọc **đã báo** là 0%, 30% hoặc 100% theo BR22; script không ghi nhận đã thu tiền hay đã xác nhận đặt phòng.

## Dùng để đo hiệu năng

Có 100 lượt còn hiệu lực tại mốc in ra và 99.900 lượt đã hết hạn. Giữ nguyên mốc đó khi đo trước/sau, thay vì so với giờ hiện tại vì lượt mở sẽ tự hết hạn sau 30 phút. Có thể dùng các lát cắt theo phòng và khoảng ngày ở, theo mã đơn, hoặc theo thời gian giữ. Script này chỉ sinh dữ liệu, không cài thêm chỉ mục thử nghiệm và không tuyên bố kết quả hiệu năng.

