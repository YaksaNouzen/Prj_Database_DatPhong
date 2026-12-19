# Demo bảo mật HotelBooking

## 1. Phân quyền trong SSMS

Demo ứng dụng này dùng [bộ SQL lịch sử 39 bảng](https://github.com/YaksaNouzen/Prj_Database_DatPhong/tree/3f8cc5a9195c064e559a1447a1bc792d1a8d3adc/database/van-dap/bo-ba). Để tái lập, lấy 001 → 002 → 003 và [bài phân quyền 005 lịch sử](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/3f8cc5a9195c064e559a1447a1bc792d1a8d3adc/database/van-dap/bo-ba/005_Bao_Mat_Phan_Quyen.sql) cùng commit và chọn đúng DB QA 39 bảng. Bài phân quyền của bản hiện hành nằm trong [bộ vấn đáp 25 bảng](../../database/van-dap/bo-ba/README.md).

002 cấp quyền `SELECT` trên đúng view của mỗi vai trò. 004 đóng vai thử:

| Vai trò | Xem được | Không có quyền |
| --- | --- | --- |
| Buồng phòng | Mã và số phòng đang ở | Bảng khách hàng (lỗi 229) |
| Thu ngân | View bảng kê hóa đơn phòng | Sửa thẳng bảng hóa đơn |
| Vận hành | View phiếu dọn | Xem bảng kê tiền |

Dòng cuối: **REVOKE thì bị 229; GRANT lại thì đọc được**. Mọi thay đổi của bài thử được ROLLBACK; không lưu các user đóng vai.

## 2. Chạy ứng dụng minh họa

Đây là CLI **chỉ tra phòng đang ở**, không phải app đặt phòng đầy đủ. Mật khẩu người dùng được kiểm tra bằng Argon2id; chỉ có chuỗi băm ở biến môi trường, không lưu mật khẩu gốc trong SQL hay Git. Mật khẩu kết nối SQL là một bí mật **khác**, cũng lấy từ biến môi trường. Khi chạy `xem`, app đăng nhập SQL bằng `vd_app_buong_phong`, không dùng tài khoản Windows quản trị; giá trị số phòng truyền qua dấu `?`.

Chuẩn bị **một lần** trên máy demo (PowerShell 7, Python, ODBC Driver 18, SQL Server cục bộ `.\MSSQLSERVER01` đã bật mixed mode). Vào thư mục chứa README này:

```powershell
python -m venv "$env:TEMP\van-dap-bao-mat"
$py = "$env:TEMP\van-dap-bao-mat\Scripts\python.exe"
& $py -m pip install -r requirements.txt
$env:HOTEL_DB_NAME = 'VanDap_Fixture_BaoMat'
$env:HOTEL_DB_PASSWORD = Read-Host 'Đặt mật khẩu SQL mạnh cho tài khoản demo' -MaskInput
& $py .\demo_bao_mat.py cap-tai-khoan
$env:HOTEL_APP_HASH = & $py .\demo_bao_mat.py tao-bam
```

- `cap-tai-khoan` là bước cài đặt riêng, dùng phiên Windows có quyền tạo SQL login. Nó chỉ cấp role buồng phòng, không cấp `db_owner` hoặc `sysadmin`. Chạy một lần; nếu đã tạo login, lần sau nhập lại mật khẩu SQL cũ và bỏ qua bước cấp.
- `tao-bam` hỏi bạn đặt một mật khẩu người dùng app riêng (từ 12 ký tự). Đóng PowerShell thì các biến môi trường trên mất; chuẩn bị lại trong phiên mới.
- Cấu hình tin chứng chỉ cục bộ chỉ phục vụ demo trên máy này; triển khai thật cần chứng chỉ được xác minh và kho bí mật riêng.

**Khi vấn đáp**, chỉ cần chạy lệnh dưới, nhập mật khẩu người dùng app đã đặt:

```powershell
& $py .\demo_bao_mat.py xem 101
```

Thấy `sysadmin=0 | db_owner=0` và dòng `1: 101`. Nhập sai mật khẩu thì app từ chối **trước khi kết nối SQL**. Đổi `101` thành `999` trả về không có phòng, không sửa câu SQL.

Sau buổi demo, nếu muốn gỡ tài khoản thử, đóng app rồi chạy trên DB demo bằng SSMS quản trị:
```sql
USE VanDap_Fixture_BaoMat;
IF DATABASE_PRINCIPAL_ID(N'vd_app_buong_phong') IS NOT NULL DROP USER vd_app_buong_phong;
IF SUSER_ID(N'vd_app_buong_phong') IS NOT NULL DROP LOGIN vd_app_buong_phong;
```

Tài liệu đối chiếu: [SQL Server và truy vấn tham số hóa trong Python](https://learn.microsoft.com/sql/connect/python/mssql-python/migrate-from-pyodbc), [argon2-cffi PasswordHasher](https://argon2-cffi.readthedocs.io/en/stable/api.html).
