# Tích hợp SQL theo thành viên

## Dựng database thử

1. Tạo một CSDL thử rỗng và chọn đúng CSDL đó trong SSMS.
2. Chạy [001 tạo 39 bảng theo TV](schema/theo-tv/001_tao_bang_theo_tv.sql), rồi [002 chỉ mục và khóa ngoại bổ sung](schema/theo-tv/002_chi_muc_va_fk_bo_sung.sql) trên cùng CSDL. Không chạy lại DDL đầy đủ hoặc DDL riêng TV1 trên CSDL này.
3. Cài từng phần theo bảng dưới. Không chạy cả thư mục SQL hàng loạt: fixture, benchmark, test phân quyền và kịch bản khôi phục có mục đích và môi trường thử riêng.

| TV | Hướng dẫn | Ghi chú |
| --- | --- | --- |
| TV1 — Khách hàng | [README TV1](README_tv1.md) | Có bộ dữ liệu 39 bảng dùng cho lab TV1. Script audit có hậu tố `_lab` và các bộ test chỉ chạy trong lab, không cài/chạy trên CSDL chung. |
| TV2 — Lễ tân | [Truy vấn](queries/README_tv2.md), [view](views/README_tv2.md), [thủ tục](procedures/README_tv2.md), [trigger](triggers/README_tv2.md) | Phần đã có trên main, giữ nguyên. |
| TV3 — Vận hành | [ERD tham khảo](../docs/design/ERD_NhanVien_TV3.png) | Chưa tích hợp 6 script SQL và hướng dẫn đo tương ứng. Nhánh `feature/employees` còn tham chiếu `CT_CHUNG_TU_KHO`, `SU_CO` hoặc `AUDIT_LOG` thay vì dùng cấu trúc của DDL chung. Không xem ERD này là lược đồ để tạo bảng. |
| TV4 — Thu ngân | [README TV4](README_tv4.md) | Phần đã có trên main, giữ nguyên. |
| TV5 — Quản lý | [README TV5](README_tv5.md) | Giữ các script và minh chứng riêng, không đưa `tv5_upload.zip` vào main. |

Không chạy chồng fixture của từng TV. Chúng dùng mã cố định và giả định dữ liệu ban đầu khác nhau. Kịch bản sao lưu/phục hồi TV5 chỉ để chạy thủ công trên CSDL demo riêng: nó cố ý xóa dữ liệu mẫu và có thể xóa CSDL đích phục hồi nếu tên đó đã tồn tại. Không chạy trên dữ liệu thật hoặc ghép vào script cài chung.

## Kiểm tra khi tích hợp

- SQL Server 2025, dựng mới bằng hai file DDL theo TV. Cài chung TV1 (không gồm audit lab), TV2, TV4, TV5: 39 bảng, 14 view, 14 thủ tục, 10 hàm, 16 trigger. Không ghi nhận tham chiếu `dbo` chưa phân giải trong danh sách phụ thuộc.
- TV1: nạp đủ 4 file dữ liệu mẫu; chạy truy vấn, 5 file kiểm thử và tạo chỉ mục trên lab riêng. Các file kiểm thử TV1 in kết quả để đối chiếu, không in tổng PASS/FAIL.
- TV5: chạy truy vấn và 27/27 ca đạt (22 hàm/thủ tục, 2 trigger, 3 view/phân quyền) cả trên lab riêng và khi cài chung các phần trên. Tên CSDL trong điều kiện bảo vệ chỉ được thay ở bản sao test tạm, không đổi file SQL. Đã thử sinh 300.000 dòng nhật ký, đo trước/sau và tạo/tháo chỉ mục ở lab riêng.
- Không chạy lại kịch bản sao lưu/phục hồi hoặc ca đồng thời, và chưa kiểm thử luồng xuyên suốt của tất cả vai trò. Không đánh dấu TV3 là hoàn tất.

