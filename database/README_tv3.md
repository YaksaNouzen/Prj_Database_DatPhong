# TV3 – Vận hành khách sạn: sản phẩm nộp bài

Các tệp SQL và báo cáo giữ nguyên từ commit [51c13e1](https://github.com/YaksaNouzen/Prj_Database_DatPhong/commit/51c13e1c6a368b0aee4194cb6be69358418dbe2b) của nhánh feature/employees. Đây là bản lưu sản phẩm của thành viên, **không phải bản cài CSDL chung hoặc bản vấn đáp**.

- [Truy vấn nghiệp vụ](queries/QTV3_20_TruyVanNghiepVu.sql) và [view](views/VTV3_03_Views.sql).
- [Thủ tục và hàm](programmability/SP_FN_TV3_03_Procedures_02_Functions.sql), [trigger](programmability/TRG_TV3_02_Triggers.sql).
- [Chỉ mục](performance/INDEX_TV3_05_Indexes.sql), [benchmark](performance/BENCHMARK_TV3_Index_Performance.sql) và [hướng dẫn đo](../docs/TV3_INDEX_PERFORMANCE.md).
- [Báo cáo kỹ thuật](../docs/tv3/BAO_CAO_HOAN_THIEN_TV3.md) và [ERD tham khảo](../docs/design/ban-goc-39-bang/ERD_NhanVien_TV3.png).

## Trạng thái

- Đã thử cài được trên SQL Server với DDL chung; ở bản sao kiểm thử đã đổi lệnh USE sang tên database lab. Tệp gốc vẫn có USE HotelBooking: **đừng chạy hàng loạt hoặc chạy thẳng trên database chung**.
- Chưa tích hợp nghiệp vụ: giao phiếu BT lỗi ràng buộc 547; trigger kho chặn fixture TV5 với lỗi 51302 và chưa cập nhật tồn nhập; khi giá danh mục đổi, xác nhận dòng có giá đã chốt bị lỗi 51202. Chưa có benchmark trước/sau trên dữ liệu đại diện.
- [Quy trình cài chung](README_tich_hop.md) không cài các tệp TV3 liệt kê ở trên. Khi làm bản vấn đáp, chỉ chuyển vào bộ cài những phần đã sửa và kiểm thử qua luồng demo được chọn.
