# Stored procedure và function TV2

Cài [hai hàm](../functions/001_function_tv2.sql) trước [ba thủ tục](001_procedure_tv2.sql) trên DDL theo TV mốc 021. Tên bảng, kiểu dữ liệu và luồng trạng thái dựa trên [đặc tả](../../docs/requirements.md), [kế hoạch](../../docs/plan.md), [DDL](../schema/theo-tv/) và [Q02, Q05, Q07](../queries/tv2_le_tan.sql). Q02 là cơ sở cho kiểm tra lịch đêm, Q05 cho bước kiểm tra cọc và Q07 cho dấu vết bàn giao, dọn, bảo trì.

## Hợp đồng gọi

| Đối tượng | Đầu vào | Kết quả và tác động |
| --- | --- | --- |
| `usp_TV2_GiuPhong` | Mã đơn, phòng, lễ tân, mã gói và ngày gửi đã xác minh tùy chọn | Đọc ngày đến/đi từ đơn. Lấy giá từ bảng giá TV5 hoặc phiên bản gói còn mở bán. Trả mã lượt, hạn từ cột tính, tổng giá, cọc, loại kỳ và cờ tặng dịch vụ BR40. Tạo lượt giữ và chuyển sang `CHO_KHACH_XAC_NHAN` trong cùng giao dịch. Có thể giữ lại cho đơn chờ xác nhận nếu lượt trước đã hết hiệu lực và chưa có xác nhận. |
| `usp_TV2_XacNhanDonLanDau` | Mã đơn, lượt giữ, lễ tân, giờ nhận đã thông báo và ngày gửi đã xác minh tùy chọn | Khách phải đồng ý đúng lượt và đơn đã chuyển sang `CHO_LE_TAN_XAC_NHAN`. Chỉ bỏ qua chính lượt giữ đã kiểm tra khi tra lịch. Đối chiếu cọc theo mã đơn. Chốt chính sách, ghi bản xác nhận 1, kết thúc lượt giữ và chuyển `DA_XAC_NHAN` nguyên tử. Trả mã bản xác nhận, mã lượt, mức cọc chốt và cọc còn sử dụng. |
| `usp_TV2_CheckInTrucTiep` | Mã đơn, lễ tân | Đọc bản xác nhận có hiệu lực, đối chiếu phòng/kỳ đã xác nhận và tình trạng thực tế. Mở một chặng `TRUC_TIEP` rồi chuyển `DANG_O`. Trả mã chặng, xác nhận, phòng và giờ vào. |
| `ufn_TV2_PhongTrongTheoKy` | Hạng, ngày đến, ngày đi, mốc xem, mã lượt giữ loại trừ hoặc NULL | Hàm bảng inline. So khoảng nửa mở `[đến, đi)` và chỉ giữ lượt thỏa `luc_giu <= mốc < luc_het_han` trước khi lượt bị kết thúc. Trả tập rỗng khi tham số bắt buộc thiếu hoặc kỳ sai. Đọc phòng thực tế của chặng gói qua phiếu bàn giao. |
| `ufn_TV2_TinhMucCocBao` | Tổng giá `decimal(19,0)`, loại kỳ, cờ miễn | Trả `decimal(19,0)`. Lễ 100%, thường 30% hoặc miễn 0%. Làm tròn tiền VND bằng `ROUND(..., 0)`, ví dụ 1,5đ thành 2đ. Dữ liệu thiếu, tổng âm, loại kỳ lạ hoặc miễn cọc kỳ lễ trả NULL. |

Ba thủ tục dùng giờ khách sạn GMT+7. Gọi với `IMPLICIT_TRANSACTIONS OFF` và ngoài giao dịch của bên gọi. Vi phạm hợp đồng trả **RETURN 53000** và dòng thông báo, giữ giao dịch bên gọi nguyên vẹn. Các lỗi nghiệp vụ trong giao dịch dùng `THROW`. Khóa ứng dụng theo thứ tự **`TV2:DON:<mã>` → `TV2:PHONG:<mã>`**, sở hữu bởi giao dịch, chờ tối đa 5 giây và kiểm tra mọi mã trả về âm. Lịch và trạng thái được đọc sau khi có khóa. Hàm lịch chỉ đọc lịch đêm, còn khả năng giao phòng thực tế được kiểm riêng lúc check-in.

Cọc còn dùng được là tổng từng khoản thực nhận của đúng đơn sau khi trừ các dòng `HOAN`, `CAN_TRU` và `GIU_LAI` theo khoản nguồn. Nếu đã xử lý quá khoản gốc hoặc bản xác nhận gắn vào dòng xử lý thuộc đơn khác, thủ tục báo đối soát. Các thủ tục không ghi thu, hoàn hoặc lập hóa đơn. Bên triển khai cần cấp quyền `EXECUTE` theo vai trò lễ tân. Kiểm tra mã nhân viên đang hoạt động chỉ xác nhận hồ sơ, còn phân quyền gọi thuộc cấu hình triển khai.

**Miễn cọc BR22.** Lễ tân đối chiếu yêu cầu gốc rồi truyền cùng `@NgayGuiYeuCauDaXacMinh` khi giữ và xác nhận. Đây là ngày khách gửi theo lịch khách sạn, không lấy từ ngày giữ hay `luc_xac_nhan`. Đơn thường được miễn nếu ở tối đa hai đêm hoặc gửi trước 1–2 ngày; không đủ điều kiện thu 30%; kỳ lễ vẫn thu 100%. Thủ tục kiểm tra ngày không sau ngày giữ và mức cọc chốt khớp mức đã báo. DDL không lưu ngày gửi, nên thủ tục không thể tự chứng thực ngày do lễ tân nhập; bản xác nhận lưu giờ chốt và mức cọc, còn đơn lưu chính sách đã chốt.

**Check-in BR26.** Đơn còn hiệu lực, đến không sớm hơn giờ chuẩn và giờ đã báo, phòng sẵn sàng: nhận trực tiếp kể cả qua 6 giờ mà không có hẹn. Tới đủ 12 giờ từ giờ chuẩn hoặc đơn đã đóng thì từ chối. Không tạo bản xác nhận mới. Q08 vẫn phục vụ nhắc gọi và xử lý khách chưa đến.

## Những điều chưa xác minh

| Điều kiện | Hành vi hiện tại | Trạng thái |
| --- | --- | --- |
| Đơn thường trên hai đêm giữ sát ngày nhưng không có ngày gửi đã xác minh | Báo `53007` để lễ tân đối chiếu yêu cầu gốc. | DDL chưa lưu ngày gửi gốc |
| Thay đổi nguồn giá hoặc lịch lễ trong lúc chờ | Dùng giá đã lưu trên lượt giữ. Kiểm các dấu thay đổi TV5 có thời điểm, điều kiện gói hiện còn khớp, và mức cọc có khớp chính sách. Báo kiểm tra và báo lại nếu phát hiện thay đổi ảnh hưởng. DDL không lưu lịch sử xóa hoặc toàn bộ phiên bản bảng giá/lịch lễ, và lượt giữ không lưu bộ điều khoản định danh nguồn giá. | Chưa xác minh được mọi thay đổi ngoài các dấu vết hiện có |
| Quà tặng khi số đêm lễ và thường bằng nhau | Lấy giá lễ và trả cờ BR40. Đặc tả chưa chỉ ra dịch vụ và số lượng cụ thể để tự ghi. | Chưa xác minh cấp quà |
| Phòng mới chưa có dấu vết dọn | Thiếu bằng chứng dọn sau lần sử dụng gần nhất trả `53039`, kể cả phòng chưa có lịch sử. | DDL chưa có cờ sẵn sàng riêng cho phòng mới |
| Tranh lịch qua các phân hệ | Đã kiểm cuộc đua giữa ba thủ tục TV2. Bảo trì và đổi phòng cần dùng cùng khóa phòng. Luồng TV4 ghi cọc/xử lý cọc và các luồng sửa lịch ngoài TV2 chưa được chạy đồng thời với thủ tục. | Chưa xác minh đồng thời toàn hệ thống |
| Dữ liệu cọc cấn/giữ và tương thích trigger nghiệp vụ cũ | Đã rà DDL và logic trừ cả ba loại xử lý. Bộ ca chạy thật kiểm trường hợp hoàn, các ca riêng cho cấn/giữ và bộ migration có trigger chưa chạy. | Chưa chạy |

## Chạy lại trên CSDL thử

1. Tạo database rỗng tên bắt đầu bằng `HotelBooking_TV2_Proc_`. Chọn đúng database trong SSMS.
2. Chạy thứ tự `database/schema/theo-tv/001_tao_bang_theo_tv.sql`, `002_chi_muc_va_fk_bo_sung.sql`, rồi file hàm và thủ tục. Lần chạy ghi log dùng đúng hai file DDL đó và có **0 trigger nghiệp vụ**. Không chạy chồng migration lên snapshot. Log ghi SHA-256 của DDL.
3. Chạy [fixture](tests/001_fixture_tv2.sql) rồi [ca tuần tự](tests/002_kiem_thu_tv2.sql). Để tái hiện tất cả ca check-in, nạp và chạy cùng ngày trong khoảng 14:00–23:59 giờ khách sạn. Fixture có hẹn hợp lệ cho các ca chạy sau 20:00. Chạy bộ test một lần trên mỗi DB mới. Ca P15 cài một trigger gây lỗi chỉ trên DB thử sau khi đã ghi lượt giữ. P15 kiểm tra rollback và gỡ trigger đó.
4. Chạy [chuẩn bị hai phiên](tests/003_chuan_bi_hai_phien.sql). Ghi lại mã `GiuC03` vừa in. Mở hai cửa sổ SQL có kết nối riêng đến cùng DB thử, bật **Query → SQLCMD Mode** và chạy cùng [script hai phiên](tests/004_hai_phien_tv2.sql). Thêm ba dòng `:setvar Ca C01`, `:setvar Phien A`, `:setvar GiuC03 16` ở đầu cửa sổ A. Đổi `A` thành `B` cho cửa sổ B và thay `16` bằng số thực tế. Mỗi ca bấm A trước, rồi B trong vòng khoảng một giây. Lặp C02–C04 bằng cách đổi biến `Ca` ở cả hai cửa sổ. Trigger thử giữ phiên A thêm 2 giây sau lần ghi đầu để đo được chồng thời gian.
5. Chạy [đối chiếu sau commit](tests/005_doi_chieu_hai_phien.sql) trước khi các lượt giữ thử hết hạn để đếm bản ghi thật và gỡ các trigger chờ của fixture.

## Kết quả SQL Server

Đã chạy ngày 04/12/2026 trên `HotelBooking_TV2_Proc_f9d7133b`. **22/22 ca tuần tự và 4/4 ca đồng thời PASS**. Cả hai phiên ở mỗi ca có SPID khác nhau, thời điểm bắt đầu của B nằm trước khi A kết thúc, và cả hai đều kết thúc với `@@TRANCOUNT = 0`, `XACT_STATE() = 0`. Log ghi từng phiên, giờ UTC và kết quả đối chiếu. [Log kiểm thử](tests/ket-qua-tv2.txt).

| Ca | Đầu vào | Mong đợi | Thực tế | Kết quả |
| --- | --- | --- | --- | --- |
| F01 | Tổng 1.800.000 và 5 và 100 | Cọc 0/30/100% và 1,5đ làm tròn thành 2đ | 0, 540.000, 100 và 1,5 → 2 và 1,2 → 1 và kiểm tra cả giá cực đại | PASS |
| F02 | Thiếu/sai loại kỳ, tiền, ngày hoặc hạng | Scalar NULL, TVF rỗng | NULL và tập rỗng đúng các trường hợp | PASS |
| F03 | Đơn gói 204, đã chuyển 14 → 15 giữ nguyên chặng | Phòng 14 khả dụng, 15 chặn theo kỳ còn lại | 14 khả dụng và 15 bị chặn và đúng một chặng | PASS |
| P01 | Đơn 1, phòng 1, 2 đêm thường | Chờ xếp → chờ khách → xác nhận → đang ở và cọc 0 | Cọc 0 và chặng mở TRUC_TIEP giá 600.000đ và một bản xác nhận | PASS |
| P02 | Đơn 5, 3 đêm, phòng 5 và 540.000đ của đơn 15 | Thiếu cọc và cọc sai đơn cùng bị chặn 53027 | Mã 53027, giao dịch đã đóng | PASS |
| P03 | Thêm đúng 540.000đ vào đơn 5 | Xác nhận thành công đúng ngưỡng và giữ giá báo | Chốt 540.000đ, giá đêm 600.000đ | PASS |
| P04 | Đơn 6 gồm một đêm lễ, hai đêm thường | Giá đêm thường 600.000đ, cọc 100% và đã hoàn 1đ thì bị chặn | Mã 53027, giao dịch đã đóng | PASS |
| P05 | Đơn 7 chưa đồng ý, thử dùng lượt đó cho đơn 8 | 53024 và 53020 | 53024 và 53020 và không tạo bản xác nhận | PASS |
| P06 | Đơn 9/10 chạm ngày, đơn 8 thử chồng phòng 12 đã giữ bởi 7 | Hai kỳ chạm được giữ và kỳ chồng bị chặn 53006 | Cả 9 và 10 có lượt giữ và 8 bị chặn 53006 | PASS |
| P07 | Đơn 11, lượt có hạn bằng giây hiện tại | TVF chặn trước hạn và mở đúng hạn và xác nhận từ chối 53022 | TVF so đúng hai mốc và 53022 và hạn 2026-12-04T22:58:26 | PASS |
| P08 | Đơn 21, chặn phòng 12 sau báo giá | 53025 khi xác nhận lại lịch | Mã 53025, giao dịch đã đóng | PASS |
| P09 | Đơn 2, phòng 2 có phiếu CHO_DON | 53039, đơn giữ nguyên đã xác nhận | Mã 53039, giao dịch đã đóng | PASS |
| P10 | Đơn 3 confirm phòng 3, sau đó chặn bảo trì | 53038, đơn giữ nguyên đã xác nhận | Mã 53038, giao dịch đã đóng | PASS |
| P11 | Đơn 4 có lịch xác nhận, phòng 4 đang có khách | 53037, đơn giữ nguyên đã xác nhận | Mã 53037, giao dịch đã đóng | PASS |
| P12 | Gọi check-in lại đơn 1 đang có chặng mở và gọi confirm lần 2 đơn 5 | 53031 và 53021, vẫn chỉ có một chặng/xác nhận | 53031 và 53021 và một chặng, một xác nhận | PASS |
| P13 | Đơn 19, 3 đêm thường, ngày đến mai, đơn không có ngày gửi | 53007 và không ghi lượt giữ | Mã 53007, giao dịch đã đóng | PASS |
| P14 | Đơn 20, một đêm lễ và một đêm thường | Giá lễ 800.000đ, cọc 1.600.000đ, trả cờ quà BR40 | 800.000đ/đêm, cọc 1.600.000đ | PASS |
| P15 | Đơn 22 bị lỗi ở UPDATE đơn sau khi INSERT lượt giữ | 53902 và không còn lượt, trạng thái và giao dịch giữ nguyên | 53902 xuất hiện sau INSERT và rollback về CHO_XEP và không còn lượt | PASS |
| P16 | Đơn 23 dùng gói hai đêm, phòng 6 | Đọc giá gói 1.000.000đ và chặng trực tiếp không lưu giá đêm | 1.000.000đ trọn gói và giá đêm NULL | PASS |
| P17 | Đơn 24, phòng 13 không có dấu vết dọn | 53039, chưa xác minh sẵn sàng | Mã 53039, giao dịch đã đóng | PASS |
| P18 | Gọi khi caller có giao dịch và XACT_ABORT ON | Từ chối mà giao dịch caller vẫn committable | 53000 và giao dịch caller vẫn có thể commit trước khi test tự rollback | PASS |
| P19 | Đơn 6 nộp bù 1đ đã hoàn | Đủ đúng ngưỡng 100% sau đối soát | Chốt 1.800.000đ sau khi trừ 1đ hoàn và cộng 1đ nộp bù | PASS |
| C01 | Đơn 12/13, cùng phòng 7 và kỳ | Một lượt hiệu lực; phiên B 53006 | A commit, B trả 53006. Đếm sau commit: 1. | PASS |
| C02 | Cùng đơn 15, phòng 7 và 8 | Một lượt hiệu lực; phiên B 53005 | A commit, B trả 53005. Đếm sau commit: 1. | PASS |
| C03 | Hai lần xác nhận cùng lượt 16 của đơn 14 | Một xác nhận lần đầu; phiên B 53021 | A commit, B trả 53021. Đếm sau commit: 1. | PASS |
| C04 | Hai lần check-in đơn 18 | Một chặng mở; phiên B 53031 | A commit, B trả 53031. Đếm sau commit: 1. | PASS |

### Kiểm thử hai quy tắc đã chốt

Chạy [006_han_nhan_phong_va_coc_tv2.sql](tests/006_han_nhan_phong_va_coc_tv2.sql) sau fixture 001 trên một CSDL thử riêng mới. Không chạy sau bộ 002 trên cùng CSDL vì bộ 002 đã dùng và thay đổi dữ liệu fixture. Bộ 006 kiểm ngày gửi đã xác minh, cọc đã báo/chốt, khách đến đúng +6 giờ và +11:59:59 không có hẹn, đúng +12 giờ và đơn đã đóng no-show. Các ca cọc chạy thủ tục gốc; ca mốc check-in dùng bản sao với giờ điều khiển trong CSDL thử, không đổi đồng hồ SQL Server.
