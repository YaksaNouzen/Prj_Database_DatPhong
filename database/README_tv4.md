# SQL phần Thu ngân TV4

Phạm vi UC14–16, UC22 và các quy tắc BR13–17, BR22–24, BR28, BR31–33, BR38. Bám [lược đồ TV4](../docs/design/ban-goc-39-bang/tv4-luoc-do-quan-he.md), [ERD TV4](../docs/design/ban-goc-39-bang/ERD_TV4_ThuNgan.png) và DDL theo TV mốc 021 trong [`schema/theo-tv/`](schema/theo-tv/). Không đổi bảng, cột hay khóa của DDL.

| Hạng mục | Tệp | Nội dung |
|---|---|---|
| Hàm | [`functions/002_function_tv4.sql`](functions/002_function_tv4.sql) | `ufn_TV4_TongHopHoaDon` (hàm bảng), `ufn_TV4_CongNoDon`, `ufn_TV4_CocConLai` |
| View | [`views/004_view_tv4.sql`](views/004_view_tv4.sql) | Bảng kê hóa đơn phòng, đối soát cọc, chứng từ hóa đơn tổng, **view phân quyền** công nợ khách (che số điện thoại, ẩn email/giấy tờ, chỉ lượt còn nợ) |
| Quyền | [`views/005_quyen_tv4.sql`](views/005_quyen_tv4.sql) | Vai trò `rl_TV4_ThuNgan`: chỉ `SELECT` view và `EXECUTE` hàm/thủ tục, không có quyền trên bảng |
| Thủ tục | [`procedures/002_procedure_tv4.sql`](procedures/002_procedure_tv4.sql) | `usp_TV4_NhanCoc`, `usp_TV4_ChotHoaDonPhong`, `usp_TV4_QuyetToan`, `usp_TV4_XuLyCocKhiDongDon` |
| Trigger | [`triggers/002_trigger_tv4.sql`](triggers/002_trigger_tv4.sql) | 5 trigger nghiệp vụ, 4 trigger kiểm toán ghi `NHAT_KY_KIEM_TOAN` |
| Truy vấn | [`queries/tv4_thu_ngan.sql`](queries/tv4_thu_ngan.sql) | Q13–Q16 và Q16b |
| Dữ liệu giả | [`queries/fixtures/tv4_thu_ngan_fixture.sql`](queries/fixtures/tv4_thu_ngan_fixture.sql) | 5 lượt, 11 đơn theo AC19, AC20, AC06, AC14, AC10 |
| Kiểm thử | [`procedures/tests/101_kiem_thu_tv4.sql`](procedures/tests/101_kiem_thu_tv4.sql) | 38 ca, in PASS/FAIL |

## Chạy trên CSDL thử

1. Tạo CSDL rỗng tên bắt đầu bằng `HotelBooking_TV4_`, ví dụ `HotelBooking_TV4_Demo`, rồi chọn nó trong SSMS.
2. Chạy lần lượt: `schema/theo-tv/001_tao_bang_theo_tv.sql` → `002_chi_muc_va_fk_bo_sung.sql` → fixture TV4 → hàm → view → thủ tục → trigger → quyền → kiểm thử → truy vấn.
3. Kiểm thử chỉ chạy một lần trên mỗi CSDL thử (nó ghi dữ liệu). Muốn chạy lại thì tạo CSDL mới.

Fixture từ chối CSDL không có tên `HotelBooking_TV4_*` hoặc đã có dữ liệu. Fixture lập hóa đơn ở trạng thái nháp, ghi dòng rồi mới chốt, nên vẫn nạp được khi trigger TV4 đã cài.

## Hợp đồng gọi thủ tục

| Thủ tục | Đầu vào chính | Kết quả và tác động |
|---|---|---|
| `usp_TV4_NhanCoc` | Mã đơn, mã giao dịch cọc, số tiền, phương thức, nhân viên | Ghi một `KHOAN_COC`. Đơn đã đóng thì từ chối (54013). Gửi lại cùng mã, cùng dữ liệu trả khoản cũ với `RETURN 1`; khác dữ liệu báo 54011. |
| `usp_TV4_ChotHoaDonPhong` | Mã chặng, nhân viên, `@ChiLapNhap` | Lập hóa đơn nếu chưa có. Theo đêm: một dòng tiền phòng = số đêm `[tu_dem, den_dem)` × đơn giá chặng. Theo gói: một dòng tiền gói từ bản xác nhận có hiệu lực lúc mở chặng. Thêm phí `tinh_phi = 1` đã xác nhận, mỗi phát sinh một lần. Còn phí đang `CHO_XAC_NHAN` thì không chốt (54024). |
| `usp_TV4_QuyetToan` | Mã lượt, danh sách mã hóa đơn phòng (`'11,12'`), mã giao dịch thanh toán, nhân viên, số thu thêm, mã giao dịch thu, phương thức, bên trả | Một giao dịch: lập hóa đơn tổng và chi tiết → cấn cọc của **chính đơn** sở hữu hóa đơn → phân bổ tiền trả trước còn dư của lượt → ghi khoản thu thêm và phân bổ hết. Hóa đơn xử lý theo mã tăng dần. Thu thêm vượt nợ còn lại báo 54037 và hoàn tác cả phần cấn cọc. Gửi lại cùng mã và cùng dữ liệu trả chứng từ cũ (`RETURN 1`). |
| `usp_TV4_XuLyCocKhiDongDon` | Mã cọc, `HOAN` hoặc `GIU_LAI`, số tiền, lý do, mã giao dịch, nhân viên | Chỉ cho đơn đã hủy, no-show hoặc đã trả (54043). Không vượt số cọc còn lại (54041). Gắn bản xác nhận có hiệu lực tại lúc đóng đơn (BR38). Thu ngân nhập số tiền theo chính sách đã chốt; thủ tục không tự tính tỷ lệ hoàn. |

Bốn thủ tục gọi ngoài giao dịch của bên gọi. Nếu `@@TRANCOUNT > 0`, thủ tục in thông báo và `RETURN 54000`, không đụng giao dịch bên gọi. Lỗi tham số dùng `THROW` trước khi mở giao dịch; lỗi nghiệp vụ trong giao dịch dùng `THROW`, khối `CATCH` hoàn tác rồi ném lại đúng mã. Khóa ứng dụng thuộc giao dịch, chờ tối đa 5 giây: `TV4:LUOT:<mã>` trước, rồi `TV2:DON:<mã>` theo mã tăng dần. Khóa đơn **dùng chung tên với thủ tục TV2** để ghi cọc không chạy song song với lễ tân xác nhận đơn.

## Trigger

| Trigger | Bảng | Quy tắc |
|---|---|---|
| `TR_TV4_CHI_TIET_HOA_DON_PHONG_khoa_chot` | `CHI_TIET_HOA_DON_PHONG` | Không thêm/sửa/xóa dòng của hóa đơn đã chốt (54121). Phí phải đã xác nhận, tính phí, đúng chặng (54122). Dòng gói dùng bản xác nhận của chính đơn (54123). |
| `TR_TV4_HOA_DON_PHONG_khoa_chot` | `HOA_DON_PHONG` | Không mở lại, sửa hay xóa hóa đơn đã chốt (54124). |
| `TR_TV4_XU_LY_COC_doi_soat` | `XU_LY_COC` | Tổng cấn + hoàn + giữ ≤ cọc nhận (54102). Cấn đúng đơn (54103), vào hóa đơn đã chốt (54106), không vượt nợ (54105). Bản xác nhận thuộc đơn của cọc (54104). Chỉ thêm (54101). |
| `TR_TV4_PHAN_BO_THU_doi_soat` | `PHAN_BO_THU` | Tổng phân bổ ≤ khoản thu (54112). Khoản thu và hóa đơn tổng cùng lượt (54113). Không vượt nợ hóa đơn (54114). Chỉ thêm (54111). |
| `TR_TV4_CHI_TIET_HOA_DON_TONG_kiem_tra` | `CHI_TIET_HOA_DON_TONG` | Hóa đơn phòng cùng lượt với hóa đơn tổng (54132) và đã chốt (54133). Chỉ thêm (54131). |
| `TR_TV4_HOA_DON_PHONG_audit_chot` | `HOA_DON_PHONG` | Nhật ký `CHOT_HOA_DON` kèm tổng phải thu lúc chốt. |
| `TR_TV4_KHOAN_COC_audit`, `TR_TV4_KHOAN_THU_audit` | `KHOAN_COC`, `KHOAN_THU` | Nhật ký `NHAN_COC`, `NHAN_TIEN_THU` kèm mã giao dịch; chặn sửa và xóa chứng từ tiền (54141, 54142). |
| `TR_TV4_XU_LY_COC_audit` | `XU_LY_COC` | Nhật ký `XU_LY_COC_CAN_TRU`, `_HOAN`, `_GIU_LAI`. |

Kiểm tra liên hàng bằng trigger bảo vệ cả khi ghi thẳng vào bảng, không qua thủ tục. Thủ tục vẫn kiểm tra trước để báo lỗi sớm và rõ.

## Truy vấn

| Mã | Câu hỏi | Kỹ thuật |
|---|---|---|
| Q13 | Bảng kê hóa đơn của một lượt và số còn phải thu | INNER JOIN 6 bảng, CTE tổng hợp từng nguồn tiền, LEFT JOIN |
| Q14 | Hóa đơn có tiền dòng cao hơn trung bình của các hóa đơn cùng lượt | GROUP BY + HAVING với truy vấn con tương quan |
| Q15 | Thực thu, hoàn và lũy kế theo ngày | CTE + UNION ALL, window `SUM() OVER`, `RANK() OVER` |
| Q16 | Cọc của đơn đã đóng còn chưa xử lý | LEFT OUTER JOIN, NOT EXISTS |
| Q16b | Lượt mà mọi hóa đơn đã chốt đều đã lên hóa đơn tổng | Phép chia bằng hai tầng NOT EXISTS |

## Ca kiểm thử

| Ca | Nội dung | Mong đợi |
|---|---|---|
| F01–F03 | Ba hàm trên hóa đơn 7, cọc 4–6, đơn 7/9/10 và mã không tồn tại | Số tiền đúng; mã không tồn tại trả NULL |
| P01–P04 | Nhận cọc, gửi lại cùng mã, khác số tiền, đơn đã hủy, nhân viên vô hiệu | `RETURN 1`, 54011, 54013, 54001 |
| P05–P06 | Chốt chặng 11 khi còn phí chờ xác nhận, rồi chốt lại | 54024; sau đó 950.000đ, bỏ phí miễn phí |
| T01–T04 | Sửa dòng, thêm dòng, mở lại hóa đơn đã chốt | 54121, 54121, 54124; hóa đơn giữ nguyên |
| P07 | Quyết toán hóa đơn còn nháp | 54034 |
| P08–P11 | **AC19** gộp hai phòng, gửi lại cùng mã, cùng mã khác số | Chi phí 2.100.000, cấn 500.000, thu thêm 1.600.000 (900.000 + 700.000); `RETURN 1`; 54031 |
| P12 | **AC20** công ty trả trước | Phân bổ 2.100.000 từ khoản trả trước, thu thêm 0, không có khoản thu mới |
| P13–P14 | **AC06** thu 1.500.000 rồi 600.000 | Hai chứng từ, nợ 0, tổng thu 2.100.000, gửi lại mã lần 1 không thu lặp |
| P15–P18 | Thu vượt nợ, sai lượt, danh sách sai định dạng | 54037 và không để lại dữ liệu dở dang; 54035; 54030 |
| P19 | Gọi trong giao dịch bên gọi với `XACT_ABORT ON` | `RETURN 54000`, giao dịch bên gọi vẫn commit được |
| P20–P22 | **AC10** hoàn khi đơn đang ở, giữ 50% sau hủy, hoàn vượt | 54043; hoàn 450.000 + giữ 450.000, gắn bản xác nhận 9; 54041 |
| T05–T10 | Ghi thẳng vào bảng bỏ qua thủ tục | 54102, 54103, 54111, 54112, 54132, 54142 |
| A01 | Nhật ký kiểm toán | 7 lần chốt, 3 khoản thu, 1 cọc, 1 lần giữ cọc, đủ mã nhân viên |
| V01–V02 | Vai trò thu ngân đọc view, bị chặn đọc `KHACH_HANG`; đối soát **AC14** | 1 lượt còn nợ 2.150.000, số điện thoại `*******401`, lỗi 229; cấn 600.000 + giữ 200.000 |

## Kết quả SQL Server

Chưa chạy trên SQL Server. Các tệp đã qua kiểm tra cú pháp T-SQL bằng sqlfluff (dialect `tsql`) và đối chiếu tên cột với DDL 39 bảng. Ghi kết quả thật vào đây sau khi chạy.

## Điểm cần nhóm chốt

| Điểm | Hành vi hiện tại |
|---|---|
| Giá trị `trang_thai` của `PHAT_SINH_CHANG` (TV3) | Phí chờ là `CHO_XAC_NHAN`; chốt hóa đơn từ chối khi còn phí này. TV3 xác nhận tên trạng thái chờ và trạng thái hủy. |
| `ufn_TV4_CongNoDon` chỉ cộng hóa đơn đã chốt | Thủ tục trả phòng của TV2 cần kiểm tra thêm đơn không còn hóa đơn `NHAP` (BR32). |
| Tỷ lệ hoàn cọc khi hủy | Thu ngân nhập số tiền; thủ tục chỉ kiểm tra không vượt số cọc còn lại và gắn bản xác nhận theo BR38. |
| Phương thức thanh toán | `TIEN_MAT`, `CHUYEN_KHOAN`, `THE` kiểm tra trong thủ tục; DDL chưa có `CHECK` cho cột này. |
| Thứ tự số tệp (`002_`, `004_`, `005_`, `101_`) | Đặt sau tệp TV2 để không trùng; người tích hợp chốt lại khi review PR. |
