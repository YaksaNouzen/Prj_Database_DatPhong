# TV1 — ba procedure chỉ đọc

Mẫu 001_procedure_tv2.sql: file riêng, SET ANSI_NULLS/QUOTED_IDENTIFIER, CREATE OR ALTER, SET NOCOUNT, GO giữa đối tượng. Không chép transaction ghi/khóa applock của TV2 vì TV1 chỉ tra cứu.

Chọn DB đích rồi chạy 003_procedure_tv1.sql; chỉ cần schema thành viên. Procedure giữ CTE gốc, không INSERT EXEC, không phụ thuộc view/function TV1 mới. Mã khách của Q04 là demo, không phải quyền tài khoản.

tests/201_kiem_thu_tv1.sql trên lab: Q01a hai ca, Q01b hai ca, Q04 ba ca. Kỳ vọng ghi trước batch. Đã được chị kiểm các entry EXEC này; bản đóng gói mới chỉ kiểm tĩnh, chưa execute lại.
