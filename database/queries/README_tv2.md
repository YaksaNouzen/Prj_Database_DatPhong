# Truy vấn lễ tân TV2

[tv2_le_tan.sql](tv2_le_tan.sql) gồm Q01–Q20, đánh giá lịch đặt phòng, xác nhận, liên hệ và lưu trú. Các câu đọc trực tiếp bảng và cột tính trong DDL, dựa trên [đặc tả](../../docs/requirements.md), [kế hoạch](../../docs/plan.md) và [từ điển dữ liệu](../../docs/design/ban-goc-39-bang/tu-dien-du-lieu.md). Mỗi khối có tham số riêng. Trong SSMS chọn toàn bộ khối của câu cần chạy. Dòng `GO` phân cách các khối khi chạy cả file.

## Chạy lại bằng SSMS

1. Tạo một CSDL thử rỗng có tên bắt đầu bằng `HotelBooking_TV2_`, ví dụ `HotelBooking_TV2_Demo`. Chọn đúng CSDL này trên thanh chọn database của từng tab.
2. Mở và chạy lần lượt [001_tao_bang_theo_tv.sql](../schema/theo-tv/001_tao_bang_theo_tv.sql) và [002_chi_muc_va_fk_bo_sung.sql](../schema/theo-tv/002_chi_muc_va_fk_bo_sung.sql).
3. Mở [tv2_le_tan_fixture.sql](fixtures/tv2_le_tan_fixture.sql) và bấm **Execute** để nạp 18 đơn giả. Fixture cần CSDL thử mới và rỗng. File nạp dữ liệu riêng với file truy vấn lễ tân.
4. Mở `tv2_le_tan.sql` trên cùng CSDL thử và bấm **Execute**. Giữ tham số mặc định để so từng kết quả với bảng bên dưới. Để chạy một ca sát biên, chọn một khối và đổi tham số của khối theo bảng ca bổ sung.

Giờ trong tham số là giờ địa phương của đồ án. Khoảng ngày đặt và ca làm dùng đầu bao gồm, cuối loại trừ. Các giá trị `@Moc` cắt mốc của sự kiện có thời gian lưu. Trạng thái hiện hành của đơn và phiếu vẫn được đọc từ bản ghi hiện tại, vì DDL chưa cung cấp đủ lịch sử để dựng lại toàn bộ trạng thái của một mốc cũ.

## Kết quả Q01–Q20

Đã chạy từng câu độc lập trên SQL Server, sau khi dựng hai file DDL trên `HotelBooking_TV2_LienKy_1204`. Đối chiếu số dòng và dữ kiện chính trên fixture. Các kiểm tra này dùng bộ dữ liệu nghiệp vụ nhỏ. Seed hiệu năng 100.000 đơn được giữ riêng và chưa chạy trong đợt này.

Trong bảng, ngày theo định dạng ngày/tháng/năm 2026. Khi tham số chỉ ghi **mốc 20:00**, dùng ngày **04/12**.

| Mã | Tham số thử | Kỹ thuật chính | Mong đợi | Thực tế | Kết quả |
| --- | --- | --- | --- | --- | --- |
| Q01 | Ngày 04/12 | `INNER JOIN` bốn bảng, `DATEDIFF` | 1 đơn chờ xếp, 3 đêm | Đơn 1, Khách Minh Mẫu, hạng Chuẩn, 3 đêm | PASS |
| Q02 | Hạng 1, [10/12, 12/12), mốc 20:00 | CTE hợp lịch, `NOT EXISTS` | 3 phòng trống. Giữ hết hạn và hai kỳ chạm ngày đều cho phép đặt | A101, A102, A107. Loại A103 đang giữ, A104 bảo trì, A105 ngừng kinh doanh, A106 đã đặt và A108 đang có khách theo gói | PASS |
| Q03 | Mốc 20:00, 10 phút tiếp theo | Khoảng thời gian và `JOIN` lễ tân | 1 lượt hết hạn đúng 20:10. Bỏ lượt ở mốc 20:00 và 20:11 | Lượt 2 của đơn 4, NV 1, còn 600 giây | PASS |
| Q04 | Mốc 20:00 | `NOT EXISTS` và `EXISTS` | 2 đơn gồm một hết giữ và một chưa từng giữ | Đơn 2 hết giữ, đơn 3 chưa từng giữ. Bỏ đơn 17 còn giữ | PASS |
| Q05 | Mốc 20:00 | `CROSS APPLY TOP (1)`, tổng hợp cọc | 1 đơn đã đồng ý, cần kiểm tra lịch. Cọc báo 360.000đ, ghi nhận 200.000đ | Đơn 4, lượt giữ 2 còn hiệu lực, đúng hai số tiền và 1 khoản cọc | PASS |
| Q06 | [04/12, 05/12), mốc 20:00 | `LEFT JOIN` và `ROW_NUMBER()` | 6 đơn, giữ đơn chưa xác nhận. Đơn 5 lấy phiên bản 2 | Đơn 1, 8, 18 có giá trị xác nhận NULL. Đơn 5 lấy mã 2, đơn 6 lấy mã 3, đơn 7 lấy mã 4 | PASS |
| Q07 | Ca 04/12 [14:00, 16:00), xem lúc 13:30, nhận chuẩn 14:00 | `OUTER APPLY` và `EXISTS` | 3 đơn. Có ca thiếu dọn, ca bảo trì và ca dùng giờ chuẩn | Đơn 5 nhận 15:00, chưa dọn xong. Đơn 6 nhận 14:00 và phòng bảo trì. Đơn 8 thiếu xác nhận, giờ thay thế 14:00 | PASS |
| Q08 | [04/12, 05/12) theo ngày đến, mốc 20:00, nhận chuẩn 14:00 | CTE liên hệ, `OUTER APPLY`, `NOT EXISTS` | 3 đơn. Phân biệt có hẹn, xét mốc 6 giờ, thiếu nhật ký. Loại khách nhận từ xa | Đơn 5 hẹn 01:00, đơn 6 xét no-show 6 giờ, đơn 8 cần xác minh. Vắng đơn 7 đã nhận từ xa | PASS |
| Q09 | [01/12, 05/12), N = 2 | `GROUP BY` và `HAVING` | 1 hạng có ít nhất 2 đơn no-show | Hạng Chuẩn, 2 đơn | PASS |
| Q10 | Mọi đơn, mốc 20:00 | Truy vấn con tương quan `OUTER APPLY TOP (1)` | 18 đơn. Giữ đơn thiếu liên hệ, lấy được cả hai nguồn, mã liên hệ phá hòa | Đủ 18. Đơn 1 trả NULL, đơn 5 lấy liên hệ trực tiếp 1. Đơn 6 lấy liên hệ 3 qua phương án thay cho liên hệ 2 cùng giờ | PASS |
| Q11 | Mốc 20:00, mã nhật ký `BAO_GIA` | `CROSS APPLY TOP (1)` | Chỉ phương án 2 có nhật ký gửi và còn chờ phản hồi | Phương án 2 của đơn 4, nhật ký 4 lúc 18:05. Bỏ phương án 5 thiếu nhật ký và phương án đã phản hồi | PASS |
| Q12 | Mốc 20:00 | `LEFT JOIN` sự cố | 2 phương án được đồng ý, một có sự cố và một không | Phương án 3 đến A106 gắn sự cố 1. Phương án 6 đến A103, sự cố NULL | PASS |
| Q13 | Mốc 20:00 | `CROSS APPLY TOP (1)` theo lịch bàn giao | 1 đơn gói chuyển A107 → A108, vẫn chặng 5 | Đơn 9, chặng 5, phiếu 1 lúc 16:00. Đơn 9 chỉ có một chặng trong fixture | PASS |
| Q14 | Đơn 14 | `LAG()` cho lịch đêm và giờ thực tế | 2 chặng, chặng thứ hai nối cả hai trục | Chặng 1 là đầu tiên. Chặng 2 nối theo ngày 02/12 và theo giờ thực tế 14:00 ngày 02/12 | PASS |
| Q15 | Ca 04/12 [14:00, 16:00) | `INNER JOIN` và `TU_XA` | 1 lần nhận từ xa và có NV ghi nhận | Đơn 7, C303, 15:30, NV 1 | PASS |
| Q16 | Đơn 18, [05/12, 07/12), mốc 20:00 | CTE đệ quy, `NOT EXISTS`, gom theo phòng và `MAXRECURSION` | 2 đêm, mỗi đêm trống 1 phòng nhưng không phòng nào xuyên suốt | Hai dòng có 1 phòng trống mỗi đêm, 0 phòng xuyên suốt, phòng ví dụ NULL | PASS |
| Q17 | Ca 11/12 [08:00, 16:00), trả chuẩn 12:00, mốc 04/12 20:00 | `OUTER APPLY TOP (1)` đọc phòng hiện tại | 1 đơn dự kiến trả, lấy phòng thực tế của chặng mở | Đơn 9, chặng 5, A108, 11/12 12:00 | PASS |
| Q18 | Đóng đơn trong [03/12, 04/12) | `OUTER APPLY` và `LEFT JOIN` nguồn của xác nhận | 1 đơn trả sớm 4 đêm và 1 đơn thiếu xác nhận | Đơn 14 trả 03/12, lịch từ xác nhận 6 là 07/12, còn 4 đêm. Đơn 15 ghi thiếu xác nhận, số đêm NULL | PASS |
| Q19 | Trạng thái hiện hành, mọi lượt | `GROUP BY`, đếm điều kiện trước khi nối | 1 lượt có một đơn đã trả và một đơn đang ở dù có nhiều chặng | Lượt 7, tổng 2 đơn, đã trả 1 và đang ở 1 | PASS |
| Q20 | [04/12 00:00, 05/12 00:00), mốc 20:00 | CTE thường và `LAG()` trước bộ lọc đầu ra | 1 phiên bản xác nhận lại do phương án, giờ báo tăng 60 phút | Đơn 5, phiên bản 2 từ phương án 1, giờ báo 14:00 → 15:00, tăng 60 phút | PASS |

### Ca sát biên chạy bổ sung

| Ca | Tham số thay đổi | Mong đợi | Thực tế | Kết quả |
| --- | --- | --- | --- | --- |
| Q02 ngay trước giờ hết giữ | Mốc 04/12 19:59:59 | A102 còn bị giữ. A101 vẫn trống do kỳ đặt sau bắt đầu đúng ngày khách rời | A101 và A107. Đúng 20:00 có thêm A102 | PASS |
| Q06 ngay trước xác nhận lại | Mốc 04/12 11:59:59 | Đơn 5 còn dùng bản 1 | Mã 1, giờ báo 14:00 | PASS |
| Q08 ngay trước 6 giờ | Mốc 04/12 19:59:59 | Đơn 6 cần gọi lại, chưa tới mốc xét no-show | Đơn 6 trả `CAN_GOI_LAI`. Đúng 20:00 trả `XEM_XET_NO_SHOW_6H` | PASS |
| Q08 có báo giá nhưng chưa có phản hồi | Mốc 04/12 20:01 | Tính log BAO_GIA là bằng chứng liên lạc; đơn 6 không bị gắn nhánh no-show 6 giờ | Đơn 6 trả `CAN_GOI_LAI`, kết quả liên hệ `BAO_GIA` | PASS |
| Q08 đúng 12 giờ | Mốc 05/12 02:00, giữ bộ lọc ngày đến 04/12 | Các đơn 5, 6, 8 chưa nhận cần xem xét no-show. Đơn 7 đã nhận từ xa nên vắng mặt | Ba đơn 5, 6, 8 đều trả `XEM_XET_NO_SHOW_12H` | PASS |
| Q13 trước bàn giao | Mốc 04/12 15:59:59 | Chưa có đơn nào đã chuyển trong kỳ gói tại mốc | 0 dòng trước 16:00. Sau bàn giao đơn 9 xuất hiện, số chặng của đơn vẫn là 1 | PASS |
| Q16 gia hạn liền kỳ một đêm | Đơn 18, [05/12, 06/12) | Chấp nhận ngày bắt đầu trùng ngày kết thúc chặng; chỉ B202 còn trống | 1 phòng xuyên suốt, B202 | PASS |
| Q16 kỳ mới cách ngày | Đơn 18, [07/12, 08/12) | Từ chối gia hạn; xử lý như kỳ ở mới | SQL Server báo mã 51018 | PASS |
| Q16 kỳ chồng lên chặng hiện tại | Đơn 18, [04/12, 07/12) | Từ chối vì không nối đúng ngày kết thúc chặng | SQL Server báo mã 51018 | PASS |
| Q16 đơn theo gói | Đơn 9, [11/12, 13/12) | Cảnh báo chuyển sang lượt và đơn mới theo BR30 | SQL Server báo mã 51017 | PASS |
| Q16 quá giới hạn | Đến 01/05/2027, giữ ngày bắt đầu 05/12/2026 | Từ chối trên 90 đêm | SQL Server báo mã 51016 | PASS |

## Giới hạn nghiệp vụ khi đọc DDL

- **Q01, Q07, Q17.** Q01 dùng ngày đến của đơn đang `CHO_XEP`. Q07 ưu tiên giờ khách đã được báo và ghi rõ khi phải dùng giờ chuẩn. Cờ khách đang ở, bảo trì và dọn phòng là các dấu hiệu tách riêng. Q17 tính giờ trả dự kiến từ ngày kết thúc chặng mở và tham số giờ chuẩn.
- **Q02, Q16.** Hai câu kiểm tra lịch đặt, hạn giữ, chặng đang ở và bảo trì. Chúng kiểm tra khả dụng theo đêm. Q16 chỉ nhận ngày bắt đầu trùng ngày kết thúc chặng hiện tại. Nếu ở lại sau một quãng nghỉ, lễ tân xử lý như kỳ ở mới. Khi chuyển gói, chặng giữ nguyên và lịch còn lại theo phòng đến từ phiếu bàn giao. Việc có thể giao phòng ngay phụ thuộc tình trạng khách thực tế và vệ sinh như ở Q07.
- **Q05.** Tổng cọc là khoản thu đã ghi nhận tới mốc theo mã đơn. DDL phần cọc không gắn mỗi khoản thu với lượt giữ đang hiển thị. Kết quả yêu cầu lễ tân kiểm tra lịch và đối soát trước khi chốt.
- **Q08, Q11.** `ket_qua` của liên hệ là cột văn bản. Mặc định dùng quy ước fixture `KHONG_LIEN_LAC_DUOC` và `BAO_GIA`. Đổi tham số mã nếu dữ liệu thực dùng mã khác. Q08 xét mốc 6 giờ từ dấu vết liên hệ sau giờ chuẩn. `BAO_GIA` tính là bằng chứng liên lạc dù chưa phản hồi, không phải khách đã đồng ý hoặc nhận phòng; mốc xem xét no-show 12 giờ vẫn áp dụng nếu khách chưa nhận phòng. Q08 đọc giờ hẹn đã ghi trong giới hạn BR26. DDL không có trạng thái hủy hẹn riêng. Q11 chỉ đưa vào các phương án có nhật ký báo giá liên kết đến phương án. Nhật ký là bằng chứng đã ghi việc gửi.
- **Q18.** So ngày trả thực tế với ngày đi trong nguồn của phiên bản xác nhận có hiệu lực lúc nhận phòng đầu tiên. Kết quả đánh dấu thiếu dữ kiện nếu thiếu chặng, bản xác nhận, lịch ở nguồn hoặc có gia hạn mà nguồn xác nhận không lưu lịch gia hạn. DDL không có bản chụp riêng của ngày đi theo từng lần xác nhận nếu ngày ở nguồn bị sửa về sau.
