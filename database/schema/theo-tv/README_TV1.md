# Schema theo thành viên — nguồn nguyên bản

Hai file SQL được xuất byte-for-byte bằng git cat-file blob từ commit 67e88ea6eac6442c052f666636ca6d5769efecf0 của checkout OneDrive. Không dùng database/schema/001_schema.sql merged.
Đã so Git blob với 2cce641: cả hai giống hệt. Chi tiết hash trong NGUON_SCHEMA_SEED.json ở gốc.

Chỉ khi chị tự chuẩn bị được một DB rỗng dành cho lab đúng tên HotelBooking_tv1_testview, chọn DB đó trong SSMS rồi chạy thủ công:
1. 001_tao_bang_theo_tv.sql
2. 002_chi_muc_va_fk_bo_sung.sql

Giữ nguyên file gốc của nhóm: file001 chặn DB hệ thống và DB đã có bảng; file002 kiểm39 bảng và mốc021. Hai file không tự tạo DB và không USE đổi DB.
Sau đó mới nạp 4 file seed v2, chưa cài trigger BR39 trước seed.

Nếu HotelBooking_tv1_testview hiện đã có schema/dữ liệu dùng kiểm trước đây, bỏ qua cả schema và seed. Không drop/xóa/đổi tên DB đang có; gói không cung cấp thao tác đó. Không đổi guard seed sang DB khác.