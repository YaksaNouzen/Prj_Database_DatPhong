# TV3 – Index và benchmark hiệu năng

## Trạng thái và giới hạn

Các index dưới đây là ứng viên dựa trên ERD TV3, truy vấn Lần 2, view Lần 3, procedure/function Lần 4 và trigger Lần 5. Nhánh hiện tại chưa có DDL chính thức cho các bảng; không thể xác nhận kiểu dữ liệu, độ dài khóa, nullability, index PK/UNIQUE hay index đã triển khai trong database. Chưa có database test độc lập và dữ liệu kiểm thử được xác nhận. Vì vậy chưa tạo index, chưa chạy benchmark và không có số liệu hiệu năng thực tế.

## Danh sách ứng viên

| Index ứng viên | Cột khóa | Truy vấn / nghiệp vụ liên quan | Nhận xét và điều kiện |
|---|---|---|---|
| `IX_TV3_VAN_HANH_PHONG_Loai_TuNgay` | `VAN_HANH_PHONG(loai_phieu, tu_ngay, ma_phieu_vh)` | Q03 lọc loại dọn phòng; một phần Q19 | Thứ tự cột ưu tiên lọc loại rồi ngày. Q19 không lọc `loai_phieu`, nên có thể không dùng để seek/order; phải đo. |
| `IX_TV3_SU_CO_MaPhong_ThoiDiem` | `SU_CO(ma_phong, thoi_diem_ghi_nhan)` | Q09, Q13; tra cứu lịch sử theo phòng | Cột đầu phù hợp anti-join/thống kê theo phòng. Chưa chắc giúp Q04 sắp xếp toàn cục theo thời điểm. |
| `IX_TV3_CHUNG_TU_KHO_Loai_ThoiDiem` | `CHUNG_TU_KHO(loai_chung_tu, thoi_diem_lap)` | Q07, Q14 | Q07 sắp xếp theo thời điểm nhưng không lọc loại; Q14 tổng hợp nhập/xuất. Hiệu quả phụ thuộc chọn lọc và kế hoạch join. |
| `IX_TV3_CT_CHUNG_TU_KHO_MaVatTu_MaChungTu` | `CT_CHUNG_TU_KHO(ma_vat_tu, ma_chung_tu)` | Q14 | Thứ tự đầu giúp join từ danh mục vật tư sang dòng kho. Q08 nối theo mã chứng từ, nên index này không tối ưu đường nối đó. |
| `IX_TV3_PHAT_SINH_CHANG_MaChang_TrangThai` | `PHAT_SINH_CHANG(ma_chang, trang_thai)` | Q15; `fn_TV3_TinhChiPhiPhatSinh` Lần 4 | Q15 nối theo `ma_chang` nhưng không lọc trạng thái. Function lọc thêm `tinh_phi`; cần đo trước khi cân nhắc thêm cột. |

Script `database/performance/INDEX_TV3_05_Indexes.sql` kiểm tra bảng/cột và index có cùng tiền tố khóa trước khi tạo, không xóa index, không dùng `INCLUDE`/filtered index. Script mặc định dừng; chỉ mở chốt xác nhận khi đã kết nối đúng database test/bản sao độc lập. Kiểm tra metadata không thay thế việc xác minh DDL và đánh giá index tương đương với DBA.

## Cách chạy benchmark trong SSMS

1. Dùng database test hoặc bản sao độc lập đã được phê duyệt, có bộ dữ liệu cố định và đủ đại diện. Không chạy DDL index trên database dùng chung/production.
2. Mở `database/performance/BENCHMARK_TV3_Index_Performance.sql`, bật **Include Actual Execution Plan** (`Ctrl+M`). Chạy các truy vấn trước khi tạo index; lưu tab Messages và plan thực tế.
3. Ghi logical reads theo từng bảng từ `SET STATISTICS IO`, CPU time/elapsed time từ `SET STATISTICS TIME`, cùng scan/seek, sort, join, estimate-vs-actual rows và cảnh báo plan. Lặp đủ lần theo quy trình nhóm đã thống nhất; không xóa cache trên môi trường dùng chung.
4. Sau khi xác minh DDL, index hiện có và quyền hạn, chạy `INDEX_TV3_05_Indexes.sql` trên cùng database test (mở chốt xác nhận trong script). Chạy lại đúng các truy vấn với tham số, dữ liệu và điều kiện tương đương.
5. So sánh actual plan và số đo trước/sau. Ghi phiên bản SQL Server, cấu hình, số dòng bảng, thời điểm chạy, lượt chạy, tham số và mọi thay đổi dữ liệu. Không kết luận tăng tốc chỉ từ một lần chạy.

Benchmark gồm Q03, Q09, Q13, Q14, Q15 và Q19. Một vài index chỉ là ứng viên gián tiếp cho truy vấn tương ứng; optimizer có thể chọn plan khác hoặc không dùng index. Đánh giá lợi ích đọc cùng chi phí ghi/lưu trữ trước khi chốt.

## Bảng kết quả (để trống đến khi đo)

| Truy vấn | Logical reads trước | CPU ms trước | Elapsed ms trước | Plan trước | Logical reads sau | CPU ms sau | Elapsed ms sau | Plan sau | Nhận xét |
|---|---:|---:|---:|---|---:|---:|---:|---|---|
| Q03 | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo |
| Q09 | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo |
| Q13 | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo |
| Q14 | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo |
| Q15 | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo |
| Q19 | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo | Chưa đo |

## Cần xác nhận trước khi áp dụng

- DDL đã review của các bảng nêu trên, kiểu/độ dài cột và phiên bản SQL Server.
- Danh sách index thực tế trên database mục tiêu và xác nhận không tạo index trùng/dư thừa.
- Tên database test/bản sao độc lập, dữ liệu và người phê duyệt chạy DDL.
- Mã loại/trạng thái và tần suất thực tế của các truy vấn TV3.
- Kết quả actual plan/IO/TIME sau khi chạy benchmark; hiện chưa có kết quả đo.
