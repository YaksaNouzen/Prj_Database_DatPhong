# Truy vấn quản lý TV5

[tv5_quan_ly.sql](tv5_quan_ly.sql) có 20 câu Q01–Q20. Mỗi câu ghi câu hỏi nghiệp vụ, kỹ thuật dùng và lý do. Dữ liệu mẫu nằm ở [fixtures/tv5_quan_ly_fixture.sql](fixtures/tv5_quan_ly_fixture.sql). Kết quả chạy thật nằm ở [ket-qua-tv5.txt](ket-qua-tv5.txt).

## Chạy lại bằng SSMS

Dựng CSDL thử theo [README_tv5](../README_tv5.md) bước 1–8, rồi mở `tv5_quan_ly.sql` và bấm Execute. Mỗi câu nằm trong một batch riêng (`GO`), có thể bôi đen để chạy từng câu.

## Đối chiếu yêu cầu

| Kỹ thuật | Câu |
| --- | --- |
| JOIN từ 3 bảng | Q07, Q10, Q15 |
| OUTER JOIN | Q01, Q10, Q19 |
| GROUP BY + HAVING | Q12, Q16 |
| Truy vấn con tương quan | Q06, Q19 |
| CTE thường | Q08, Q19 |
| CTE đệ quy | Q05 (gom ngày lễ liên tiếp), Q06 (sinh lịch từng ngày) |
| Window function | Q04 `LAG`, Q07 `RANK`, Q09 `SUM/AVG OVER`, Q13 `LEAD`, `ROW_NUMBER` |
| NOT EXISTS / phép chia | Q03, Q11, Q14, Q20 (phép chia) |

## Câu hỏi và kết quả chính trên fixture

| Câu | Câu hỏi | Kết quả |
| --- | --- | --- |
| Q01 | Mỗi hạng có bao nhiêu phòng kinh doanh, bao nhiêu phòng ngừng? | Tiêu chuẩn 4 phòng kinh doanh, 1 ngừng (104); Gia đình ngừng bán, chưa có phòng |
| Q02 | Giá thường và giá lễ của mỗi hạng tại một ngày | Suite chưa có giá lễ |
| Q03 | Hạng đang bán nhưng thiếu giá cho một loại đêm | Suite · LE |
| Q04 | Mỗi lần đổi giá tăng/giảm bao nhiêu % | Tiêu chuẩn thường 500.000 → 550.000 (+10%) |
| Q05 | Gom ngày lễ liên tiếp thành dịp | 24–25/12 và 31/12–01/01, mỗi dịp 2 ngày |
| Q06 | Công suất từng ngày | Cộng cả kỳ 11/46 = 23,91% (khớp `ufn_TV5_CongSuatPhong`) |
| Q07 | Doanh thu tiền phòng theo hạng, xếp hạng | Deluxe 5.400.000, Tiêu chuẩn 3.850.000 |
| Q08 | Tiền thực nhận theo phương thức thanh toán | Chuyển khoản 4.925.000, tiền mặt 2.340.000, thẻ 1.155.000 |
| Q09 | Tiền ròng theo ngày, lũy kế, so với trung bình | Lũy kế tới 04/12 là 8.090.000; ngày 22/11 và 04/12 cao hơn trung bình 1.155.714 |
| Q10 | Ai giữ vai trò gì, ở bộ phận nào, tại một thời điểm | Lan là Trưởng bộ phận sau 01/06/2026 |
| Q11 | Nhân viên hoạt động nhưng chưa có vai trò | Khoa |
| Q12 | Bộ phận có từ N nhân viên được phân công | Buồng phòng: 2 |
| Q13 | Vai trò tiếp theo trong quá trình công tác | Lan: Buồng phòng → Trưởng bộ phận |
| Q14 | Sự cố chưa có quyết định xử lý | Sự cố 3, tồn 4 giờ |
| Q15 | Hồ sơ bồi thường chờ duyệt | Hồ sơ 1 và 2 |
| Q16 | Mỗi quản lý đã duyệt bao nhiêu, tổng giá trị | An: 1 voucher 300.000 |
| Q17 | Phản hồi chưa tiếp nhận quá N giờ | Phản hồi 1, 21 giờ |
| Q18 | Thống kê nhật ký kiểm toán theo người và hành động | Ngay sau fixture: An, `THEM_GIA` 6 lần (trigger ghi khi nạp bảng giá) |
| Q19 | Phòng bán nhiều đêm hơn trung bình cùng hạng | 201, 101, 102 |
| Q20 | Dịch vụ có trong tất cả gói đang bán | Ăn sáng, Đưa đón sân bay |

Q18 được đo hiệu năng trên 300.000 dòng nhật ký ở [performance/tv5](../performance/tv5/README_tv5.md).
