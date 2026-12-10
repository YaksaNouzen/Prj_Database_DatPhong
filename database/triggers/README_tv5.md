# Trigger TV5 · Quản lý

Cài [002_trigger_tv5.sql](002_trigger_tv5.sql) sau hai file DDL trong [theo-tv](../schema/theo-tv/), trước procedure TV5.

| Trigger | Bảng · sự kiện | Loại | Việc làm |
| --- | --- | --- | --- |
| `TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc` | `BANG_GIA_PHONG` · INSERT, UPDATE | Nghiệp vụ | Hai mức giá cùng hạng, cùng loại đêm không được chồng thời gian hiệu lực (khoảng nửa mở, NULL = mãi mãi). Vi phạm thì lỗi 55101 và câu lệnh bị hủy. CHECK không làm được vì phải so với dòng khác. |
| `TR_TV5_BANG_GIA_PHONG_audit` | `BANG_GIA_PHONG` · INSERT, UPDATE, DELETE | Kiểm toán | Ghi `THEM_GIA`/`SUA_GIA`/`XOA_GIA` kèm JSON trước/sau. |
| `TR_TV5_PHONG_audit` | `PHONG` · UPDATE | Kiểm toán | Ghi `DOI_HANG_PHONG` hoặc `DOI_TRANG_THAI_KINH_DOANH` khi giá trị thật sự đổi. Người làm lấy từ `SESSION_CONTEXT('ma_nhan_vien')`, nếu không có thì tra theo `sql_login`. |
| `TR_TV5_BOI_THUONG_audit` | `BOI_THUONG_SU_CO` · UPDATE | Kiểm toán | Ghi `DUYET_BOI_THUONG`/`TU_CHOI_BOI_THUONG`. Người làm lấy từ `ma_nv_duyet`. |

Mọi trigger xử lý theo tập (`inserted`/`deleted` có thể nhiều dòng) và ghi `ORIGINAL_LOGIN()`, nên sửa thẳng bằng SSMS không qua procedure vẫn để lại dấu vết.

## Kiểm thử

[tests/101_kiem_thu_trigger_tv5.sql](tests/101_kiem_thu_trigger_tv5.sql): T01 chèn giá chồng thời gian bị chặn 55101, số dòng giữ nguyên. T02 chèn giá không chồng được nhận và nhật ký `THEM_GIA` tăng 1. Kết quả 2/2 PASS ở [ket-qua-tv5-trigger.txt](tests/ket-qua-tv5-trigger.txt). Ca audit cho `PHONG` và `BOI_THUONG_SU_CO` nằm trong kiểm thử procedure (P10, P14, P16).
