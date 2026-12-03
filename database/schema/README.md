# Lược đồ cơ sở dữ liệu HotelBooking

`001_schema.sql` là bản tạo lược đồ từ đầu của mốc migration 021 (bản chuyển tiếp). Trên SQL Server, tạo một cơ sở dữ liệu rỗng, chọn nó trong SSMS, mở file và bấm Execute. Không chạy file này trên cơ sở dữ liệu đã có bảng. File không tạo cơ sở dữ liệu, không chuyển dữ liệu cũ và không nhập dữ liệu mẫu.

Gói chỉ chứa bảng, cột, cột tính, mặc định, PK, FK, UNIQUE, CHECK và chỉ mục. Không có truy vấn nghiệp vụ, view, trigger, hàm hoặc stored procedure. Bản gốc 001–021 được giữ riêng để không mất lịch sử migration và các phần chạy ở đợt sau. Nếu chỉ đưa lược đồ lên Git, chọn đúng `database/schema/001_schema.sql` (kèm README này nếu cần); không chọn cả thư mục migration hay thư mục test.

Đã chạy file trên DB SQL Server rỗng và đối chiếu cấu trúc 39 bảng, cột, giá trị mặc định, chỉ mục, FK và CHECK với DB test sau migration 021. DB sau khi dựng có 0 view, 0 trigger, 0 procedure, 0 hàm SQL và 0 dòng dữ liệu. Việc tách file không thay đổi các điểm chuẩn hóa còn mở ở `PHUONG_AN_DOI_PHONG` và `BOI_THUONG_SU_CO`.
