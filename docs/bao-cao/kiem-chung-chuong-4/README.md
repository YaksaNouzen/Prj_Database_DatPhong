# Kiểm chứng ràng buộc nghiệp vụ Chương 4

- Commit đã kiểm: `294d40d4ea7d5fcd1c4b53fdce06bc66f7c792d1`, SQL Server 17.0.1165.4.
- [Bảng 20 ca (đầu vào, kỳ vọng, kết quả)](Bang_20_ca_kiem_chung.md) · [Ma trận BR01–BR41](Ma_tran_BR01_BR41_FINAL.md) · [Hướng dẫn tái lập](01_Dot_1/Tai_lap_QA_Chuong_4_P0.md).
- Đợt W và B: mỗi đợt 7 PASS, 1 FAIL, 2 SKIP. Hai PASS B03–B04 chỉ áp dụng cho biến thể thử nghiệm; lỗi tức thời còn tái hiện trên commit đã kiểm. Không suy ra 41/41 đạt.
- Các script chỉ dùng fixture QA mới, không chạy trên DB đang làm việc. Chạy từ thư mục gốc repo. Làm theo thứ tự cài và quy tắc an toàn của [bàn giao nhóm](../Ban_Giao_Kiem_Chung_BR01_BR41.md). `FixtureRunner.ps1` được điều chỉnh để chấp nhận commit tài liệu trên nhánh riêng, nhưng vẫn từ chối checkout bẩn và mọi thay đổi trong `database/` so với mốc QA. Script thử biến thể không phải migration.
