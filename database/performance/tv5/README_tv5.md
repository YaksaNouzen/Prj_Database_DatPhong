# Chỉ mục và hiệu năng TV5 · Nhật ký kiểm toán

Trên SQL Server 2022 (16.0.4315.2), CSDL thử `HotelBooking_TV5_Perf` có 300.006 dòng nhật ký. Sau khi thêm hai chỉ mục, trung vị logical reads giảm **99,4% ở P1** và **87,7% ở P2**. Cả hai câu trả về đúng cùng một tập kết quả như trước.

## Vì sao đo bảng nhật ký

`NHAT_KY_KIEM_TOAN` là bảng TV5 lớn nhanh nhất. Mỗi lần sửa giá, đổi hạng phòng hay duyệt bồi thường, trigger thêm một dòng và không bao giờ xóa. Bảng chỉ có PK clustered `(ma_nhat_ky)`, nên câu lọc theo thời gian hay theo bản ghi đều phải đọc hết bảng. Các bảng TV5 khác là danh mục nhỏ (vài chục đến vài trăm dòng), nên chỉ mục không đổi được bao nhiêu.

## Dữ liệu và cách đo

1. Dựng CSDL thử theo `database/README_tv5.md` bước 1–8, đặt tên `HotelBooking_TV5_Perf`.
2. [001_sinh_nhat_ky_tv5.sql](001_sinh_nhat_ky_tv5.sql) sinh 300.000 dòng trải từ 01/01/2025 đến 04/12/2026, chia đều cho 4 loại đối tượng và 5 nhân viên.
3. [002_truy_van_tv5.sql](002_truy_van_tv5.sql) chứa hai câu đo:
   - **P1**: thân Q18, báo cáo kiểm toán tháng 11/2026.
   - **P2**: tra lịch sử thay đổi của phòng mã 8 (UC20).
4. Chạy 002 một lượt làm nóng rồi 7 lượt lấy trung vị. Bật `SET STATISTICS IO, TIME` và lưu actual plan.
5. Chạy [003_tao_chi_muc_tv5.sql](003_tao_chi_muc_tv5.sql), đo lại như bước 4. Muốn quay về trạng thái trước thì chạy [004_thao_chi_muc_tv5.sql](004_thao_chi_muc_tv5.sql).

## Kết quả trước/sau

| Câu | Dòng kết quả | Logical reads trước → sau | Elapsed ms trước → sau | Plan trước | Plan sau |
| --- | ---: | ---: | ---: | --- | --- |
| P1 · báo cáo theo kỳ | 20 | 15.067 → 87 | 32 → 12 | [before-P1](evidence/before-P1.sqlplan) | [after-P1](evidence/after-P1.sqlplan) |
| P2 · lịch sử một bản ghi | 600 | 15.065 → 1.846 | 59 → 4 | [before-P2](evidence/before-P2.sqlplan) | [after-P2](evidence/after-P2.sqlplan) |

- **Trước**: cả hai câu dùng `Clustered Index Scan` trên `PK_NHAT_KY_KIEM_TOAN`, đọc toàn bộ 300.006 dòng. SQL Server phải chạy song song (`Parallelism`) để đọc nhanh hơn, rồi mới lọc.
- **P1 sau**: `Index Seek` trên `IX_TV5_NHAT_KY_thoi_diem`, chỉ đọc đúng đoạn tháng 11/2026. Chỉ mục có sẵn đủ cột cần dùng nhờ `INCLUDE`, nên không phải quay về bảng.
- **P2 sau**: `Index Seek` trên `IX_TV5_NHAT_KY_doi_tuong_khoa` lấy 600 dòng đã sắp theo `thoi_diem`, nên không còn toán tử `Sort`. Sau đó `Nested Loops` + `Clustered Index Seek` (Key Lookup) lấy hai cột `truoc_thay_doi`, `sau_thay_doi`. Phần lớn của 1.846 lượt đọc nằm ở bước lookup này.

Số liệu từng lượt nằm ở [Messages trước](evidence/before-messages.txt) và [Messages sau](evidence/after-messages.txt). Kết quả đầy đủ nằm ở [before-rows](evidence/before-rows.txt) và [after-rows](evidence/after-rows.txt). Hai tập kết quả có cùng mã băm SHA-256 ([doi-chieu.txt](evidence/doi-chieu.txt)).

## Hai chỉ mục và cái giá phải trả

| Chỉ mục | Khóa | INCLUDE | Dung lượng |
| --- | --- | --- | ---: |
| `IX_TV5_NHAT_KY_thoi_diem` | `thoi_diem` | `ma_nhan_vien, tai_khoan_thuc_hien, hanh_dong` | 15.128 KiB |
| `IX_TV5_NHAT_KY_doi_tuong_khoa` | `doi_tuong, khoa_ban_ghi, thoi_diem` | không | 17.960 KiB |

So với bảng gốc 114.720 KiB, hai chỉ mục thêm khoảng 29% dung lượng. Mỗi lần thêm nhật ký phải ghi vào thêm hai cây. Đổi lại được vì nhật ký chỉ có INSERT, không có UPDATE, và được tra cứu khi kiểm toán. Không đưa `truoc_thay_doi`/`sau_thay_doi` (`nvarchar(max)`) vào INCLUDE: với mỗi bản ghi chỉ vài trăm dòng thì Key Lookup rẻ hơn việc nhân đôi dung lượng nhật ký.

Đây là số đo trên dữ liệu giả ở máy thử. Không dùng để kết luận thời gian chạy trong môi trường thật.
