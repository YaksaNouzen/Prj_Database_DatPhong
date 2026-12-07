# Lược đồ cơ sở dữ liệu HotelBooking

Các tệp trong thư mục này dựng lược đồ từ đầu theo mốc migration 021 (bản chuyển tiếp). Tạo một cơ sở dữ liệu rỗng trên SQL Server, chọn nó trong SSMS, rồi dùng **một trong hai cách** (không chạy cả hai):

2. **Bản theo thành viên:** chạy [`001_tao_bang_theo_tv.sql`](theo-tv/001_tao_bang_theo_tv.sql), sau đó chạy [`002_chi_muc_va_fk_bo_sung.sql`](theo-tv/002_chi_muc_va_fk_bo_sung.sql) trên **cùng cơ sở dữ liệu** để bổ sung các chỉ mục và bốn khóa ngoại còn lại.
2. **Bản gộp để giảng viên kiểm tra:** chạy [`001_schema.sql`](001_schema.sql).

Không chạy cả hai bộ trên cùng cơ sở dữ liệu và không dùng để nâng cấp cơ sở dữ liệu đã có bảng. Các script không tạo cơ sở dữ liệu, không chuyển dữ liệu cũ và không nhập dữ liệu mẫu.

Gói chỉ chứa bảng, cột, cột tính, mặc định, PK, FK, UNIQUE, CHECK và chỉ mục. Không có truy vấn nghiệp vụ, view, trigger, hàm hoặc stored procedure. Bản gốc 001–021 được giữ riêng để không mất lịch sử migration và các phần chạy ở đợt sau.

Đã chạy file trên DB SQL Server rỗng và đối chiếu cấu trúc 39 bảng, cột, giá trị mặc định, chỉ mục, FK và CHECK với DB test sau migration 021. DB sau khi dựng có 0 view, 0 trigger, 0 procedure, 0 hàm SQL và 0 dòng dữ liệu. Việc tách file không thay đổi các điểm chuẩn hóa còn mở ở `PHUONG_AN_DOI_PHONG` và `BOI_THUONG_SU_CO`.

### Chạy bản theo thành viên trong SSMS

1. Chọn **cùng một cơ sở dữ liệu đồ án rỗng** trong hai tab. Bỏ chọn đoạn SQL đang bôi đen, nếu có.
2. Bấm F5 chạy toàn bộ file 001. File này tạo đủ 39 bảng; các nhãn TV dùng để tra cứu phần phụ trách, không phải các khối SQL chạy riêng.
3. Khi file 001 thành công, bấm F5 chạy toàn bộ file 002 trong **cùng cơ sở dữ liệu**. File 002 bổ sung chỉ mục nền và khóa ngoại. Các chỉ mục demo TV2 là bước riêng trong thư mục performance.
4. Nếu chạy seed và gặp 52401 dù đã có 39 bảng, kiểm tra Messages của file 002 và cơ sở dữ liệu đang chọn. Không chạy chồng bản 001_schema.sql để sửa.

Mỗi file theo TV dùng một giao dịch riêng: gặp lỗi thực thi thì hoàn tác phần đang chạy. Không cần dùng SQLCMD mode trong SSMS.
