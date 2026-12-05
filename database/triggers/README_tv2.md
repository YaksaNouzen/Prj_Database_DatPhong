# Hai trigger TV2 · Lễ tân

[001_trigger_tv2.sql](001_trigger_tv2.sql) cài đúng hai trigger. Hai trigger xử lý theo tập hợp và dùng chung giao dịch với câu lệnh gốc.

- **Đối chiếu báo giá.** `TR_TV2_XAC_NHAN_DON_doi_chieu_bao_gia` đối chiếu `ma_goi`, đơn giá đêm, tổng giá và mức cọc của lần xác nhận 1 với dữ liệu trên đúng lượt giữ. Sai một giá trị thì báo `53101`. Hai giá trị NULL ở hai bên được xem là khớp; thiếu mã gói hoặc đơn giá đang được áp dụng thì không khớp. Phạm vi này giữ nguyên các phiên bản xác nhận từ phương án đổi phòng. Thủ tục ở PR #18 chốt chính sách, ghi xác nhận, kết thúc lượt giữ rồi chuyển đơn sang `DA_XAC_NHAN`. Trigger kiểm giá/cọc ngay khi ghi xác nhận và không đợi lượt giữ kết thúc. Khóa đọc giữ nguồn ổn định đến cuối giao dịch. Sau giao dịch, DDL vẫn cho sửa giá báo trên lượt giữ nên trigger không bảo đảm giá nguồn bất biến.
- **Kiểm toán trạng thái.** `TR_TV2_DON_DAT_PHONG_audit_trang_thai` nối `inserted` với `deleted` theo `ma_don`, ghi một dòng cho mỗi đơn đổi trạng thái. `khoa_ban_ghi` lưu mã đơn dạng chữ số. Hai cột dữ liệu trước/sau chỉ chứa JSON với khóa `trang_thai`. Giờ ghi là giờ khách sạn. `tai_khoan_thuc_hien` là login gốc của kết nối SQL Server từ `ORIGINAL_LOGIN()`. Mã nhân viên và mã khách đều NULL vì login SQL không đủ chứng minh người dùng nghiệp vụ cụ thể. Nếu UPDATE hoặc INSERT log lỗi, thay đổi nằm trong cùng giao dịch và lỗi được trả về.

## Đối chiếu migration và thứ tự cài

| Nguồn | Phạm vi đã có | Cách giữ khi cài |
| --- | --- | --- |
| 015–016, `TR_DON_DAT_PHONG_dieu_khoan_co_dinh` và `TR_XAC_NHAN_DON_dieu_khoan_don` | Giữ điều khoản đã chốt, kiểm hình thức và đơn giá/gói phù hợp với đơn | Giữ nguyên. Hai quy tắc này chưa đối chiếu toàn bộ điều khoản với báo giá trên lượt giữ. |
| 017–018, `TR_DON_DAT_PHONG_can_ban_xac_nhan` và `TR_XAC_NHAN_DON_giu_ban_xac_nhan` | Đơn chuyển xác nhận phải có bản xác nhận, bảo vệ lịch sử khỏi sửa/xóa | Giữ nguyên. Việc chặn sửa bản đã ghi là một quy tắc riêng với đối chiếu giá/cọc lúc ghi. Ở nhánh migration, nếu thử sửa giá của bản cũ, mã 51801 hoặc 53101 có thể xuất hiện trước vì SQL Server không bảo đảm thứ tự hai trigger UPDATE. |
| 013 và DDL theo TV | Có bảng `NHAT_KY_KIEM_TOAN` | Chưa có trigger ghi chuyển trạng thái đơn trong các migration hiện tại. Dùng bảng có sẵn. |
| [PR #18](https://github.com/YaksaNouzen/Prj_Database_DatPhong/pull/18) | Hàm, thủ tục và các ca hồi quy TV2 | Đối chiếu nội dung file hàm, thủ tục và ca biên 006 với diff PR. Kết quả dùng đúng nội dung PR và không dựa vào trạng thái merge. |

1. Dựng **một** nền trên DB thử mới. Dùng hai file trong [DDL theo TV](../schema/theo-tv/) nếu dựng snapshot, hoặc migrations 001–021 nếu kiểm tương thích với trigger cũ. Hai nền là hai đường dựng riêng. Với migration, chỉ dùng bản sao đã đổi cả đích `USE` và điều kiện bảo vệ `DB_NAME()` sang DB thử; không sửa migration gốc.
2. Cài hàm, thủ tục PR #18 rồi chạy `001_trigger_tv2.sql`. Thứ tự này giữ nguyên trigger nghiệp vụ cũ trên nền migrations. Nếu cài lại riêng script mới, `CREATE OR ALTER` cập nhật hai đối tượng theo đúng tên.
3. Trên DB thử tên bắt đầu bằng `HotelBooking_TV2_Proc_`, nạp [fixture PR #18](../procedures/tests/001_fixture_tv2.sql) rồi chạy [002_kiem_thu_trigger_tv2.sql](tests/002_kiem_thu_trigger_tv2.sql). Trên DB thử mới khác, cài tương tự rồi chạy [ca biên 006 của PR](../procedures/tests/006_han_nhan_phong_va_coc_tv2.sql) và [003_kiem_thu_luong_pr18.sql](tests/003_kiem_thu_luong_pr18.sql).
4. Có thể chạy lại [bộ hồi quy 002 của PR](../procedures/tests/002_kiem_thu_tv2.sql) sau 14:00 trên DB thử mới để dùng giờ thực cho check-in. Đợt chạy này bắt đầu trước 14:00. Lần chạy nguyên file có 8 ca tự báo **CHƯA CHẠY** theo điều kiện giờ. Lần chạy lại dùng bản sao của riêng thủ tục check-in ở mốc 14:05 và mở điều kiện giờ của bản sao test 002, cho kết quả **22/22 PASS**. Giữ và xác nhận luôn dùng giờ thực. Các ca 006 dùng bản sao thủ tục với đồng hồ thử tại mốc 6/12 giờ. Các bản sao chỉ có trong DB thử.

## Kết quả SQL Server trước khi bổ sung đối chiếu đơn giá và mã gói (05/12/2026)

Bộ trigger đạt **10/10 trên snapshot và 10/10 trên nền migrations 001–021**. Phần PR #18 đạt **22/22 ca hồi quy khi chạy lại với giờ check-in thử**, cộng 7/7 ca ở 006 và 1/1 ca xác nhận luồng kèm kiểm đủ log. Lần chạy theo giờ thực trước 14:00 được giữ riêng trong log với trạng thái nguyên gốc. Chưa chạy lại bộ hai phiên tranh phòng của PR #18 trong đợt trigger này. [Log SQL Server](tests/ket-qua-tv2-trigger.txt).

| Ca | Đầu vào | Kỳ vọng | Thực tế | Kết quả |
| --- | --- | --- | --- | --- |
| A01 | Đơn 1 chuyển CHO_XEP → CHO_KHACH_XAC_NHAN | 1 log đúng khóa, cũ/mới, thời điểm và login SQL | 1 log, đúng JSON, thời điểm và login SQL, không gán mã tác nhân | PASS |
| A02 | Một UPDATE chạm 3 đơn, chỉ đơn 1 và 2 đổi trạng thái | 2 log mới, mỗi đơn giữ cặp trạng thái riêng | 2 log đúng khóa 1 và 2, đơn 3 không sinh log | PASS |
| A03 | SET trang_thai = trang_thai. cập nhật riêng phòng | 0 log mới | 0 log mới | PASS |
| A04 | Đơn 3 đổi trạng thái trong BEGIN TRAN rồi ROLLBACK | Thấy 1 log trong giao dịch, sau rollback log và trạng thái quay lại | 1 log trước rollback, 0 log mới sau rollback, đơn về CHO_XEP | PASS |
| N01 | Đơn 5, tổng 1.800.000 và cọc 540.000, lượt chưa kết thúc | Chấp nhận xác nhận trực tiếp lần 1 | Lưu 1 bản, giá 1.800.000đ, cọc 540.000đ, lượt vẫn chưa kết thúc | PASS |
| N02 | Đơn 6, tổng chốt 1.800.001, cọc vẫn 540.000 | 53101 và không ghi xác nhận | Nhận mã 53101, giao dịch đã đóng | PASS |
| N03 | Đơn 7, tổng đúng 1.800.000, cọc sai 540.001 | 53101 và không ghi xác nhận | Nhận mã 53101, giao dịch đã đóng | PASS |
| N04 | Một INSERT ghi đơn 8 đúng và đơn 9 sai tổng | 53101 và không ghi cả hai | Nhận mã 53101, giao dịch đã đóng | PASS |
| N05 | Phương án đổi phòng của đơn 5 đã đồng ý, bản 2 giá 2.100.000 | Chấp nhận giá/cọc bản 2 khác báo giá lần đầu | Lưu bản 2, giá 2.100.000đ, cọc 630.000đ | PASS |
| N06 | UPDATE trực tiếp giá bản 1 đã ghi ở snapshot | 53101, giá và cọc cũ nguyên vẹn | Nhận mã 53101, giao dịch đã đóng | PASS |
| I01 | Đơn 18, giữ → xác nhận → check-in | Đang ở, một xác nhận, đủ bốn cặp trạng thái | `DANG_O`, 1 xác nhận, 4 log, check-in 14:05 giờ mô phỏng | PASS |
| COC-01 | Thiếu hoặc nhập ngày gửi ở tương lai | Báo 53007 | Từ chối cả hai | PASS |
| COC-02 | Khách gửi trước ba ngày | Cọc 30% | 540.000đ trên tổng 1.800.000đ | PASS |
| COC-03 | Khách gửi trước hai ngày | Cọc 0%. Ngày gửi khi xác nhận sai với báo giá phải bị từ chối | Xác nhận cọc 0đ, từ chối lần gọi lệch | PASS |
| P19 | Cọc lễ đã hoàn 1đ rồi nộp bù | Chốt đúng 100% sau đối soát | 1.800.000đ | PASS |
| CI-01 | +6 giờ, chưa có liên hệ | Quy tắc trong PR #18 cho nhận đơn còn mở | Mở chặng lúc 20:00 | PASS |
| CI-02 | +11:59:59, không có giờ hẹn | Còn một giây trước hạn thì nhận | Mở chặng lúc 01:59:59 hôm sau | PASS |
| CI-03 | Đúng +12 giờ | Từ chối 53035 | Nhận mã 53035 | PASS |
| CI-04 | Đơn đã NO_SHOW trước hạn | Từ chối 53030, giữ lịch sử | Nhận mã 53030, không tạo chặng hoặc bản mới | PASS |

### Hồi quy PR #18 với giờ check-in thử

| Ca | Đầu vào | Kỳ vọng | Thực tế | Kết quả |
| --- | --- | --- | --- | --- |
| F01 | Tổng 1.800.000. 5. 100 | Cọc 0/30/100%. 1,5đ làm tròn thành 2đ | 0, 540.000, 100. 1,5 → 2. 1,2 → 1. kiểm tra cả giá cực đại | PASS |
| F02 | Thiếu/sai loại kỳ, tiền, ngày hoặc hạng | Scalar NULL, TVF rỗng | NULL và tập rỗng đúng các trường hợp | PASS |
| F03 | Đơn gói 204, đã chuyển 14 → 15 giữ nguyên chặng | Phòng 14 khả dụng, 15 chặn theo kỳ còn lại | 14 khả dụng. 15 bị chặn. đúng một chặng | PASS |
| P01 | Đơn 1, phòng 1, 2 đêm thường | Chờ xếp → chờ khách → xác nhận → đang ở. cọc 0 | Cọc 0. chặng mở TRUC_TIEP giá 600.000đ. một bản xác nhận | PASS |
| P02 | Đơn 5, 3 đêm, phòng 5. 540.000đ của đơn 15 | Thiếu cọc và cọc sai đơn cùng bị chặn 53027 | Mã 53027, giao dịch đã đóng | PASS |
| P03 | Thêm đúng 540.000đ vào đơn 5 | Xác nhận thành công đúng ngưỡng và giữ giá báo | Chốt 540.000đ, giá đêm 600.000đ | PASS |
| P04 | Đơn 6 gồm một đêm lễ, hai đêm thường | Giá đêm thường 600.000đ, cọc 100%. đã hoàn 1đ thì bị chặn | Mã 53027, giao dịch đã đóng | PASS |
| P05 | Đơn 7 chưa đồng ý, thử dùng lượt đó cho đơn 8 | 53024 và 53020 | 53024 và 53020. không tạo bản xác nhận | PASS |
| P06 | Đơn 9/10 chạm ngày, đơn 8 thử chồng phòng 12 đã giữ bởi 7 | Hai kỳ chạm được giữ. kỳ chồng bị chặn 53006 | Cả 9 và 10 có lượt giữ. 8 bị chặn 53006 | PASS |
| P07 | Đơn 11, lượt có hạn bằng giây hiện tại | TVF chặn trước hạn và mở đúng hạn. xác nhận từ chối 53022 | TVF so đúng hai mốc. 53022. hạn 2026-12-05T12:53:45 | PASS |
| P08 | Đơn 21, chặn phòng 12 sau báo giá | 53025 khi xác nhận lại lịch | Mã 53025, giao dịch đã đóng | PASS |
| P09 | Đơn 2, phòng 2 có phiếu CHO_DON | 53039, đơn giữ nguyên đã xác nhận | Mã 53039, giao dịch đã đóng | PASS |
| P10 | Đơn 3 confirm phòng 3, sau đó chặn bảo trì | 53038, đơn giữ nguyên đã xác nhận | Mã 53038, giao dịch đã đóng | PASS |
| P11 | Đơn 4 có lịch xác nhận, phòng 4 đang có khách | 53037, đơn giữ nguyên đã xác nhận | Mã 53037, giao dịch đã đóng | PASS |
| P12 | Gọi check-in lại đơn 1 đang có chặng mở. gọi confirm lần 2 đơn 5 | 53031 và 53021, vẫn chỉ có một chặng/xác nhận | 53031 và 53021. một chặng, một xác nhận | PASS |
| P13 | Đơn 19, 3 đêm thường, ngày đến mai, đơn không có ngày gửi | 53007 và không ghi lượt giữ | Mã 53007, giao dịch đã đóng | PASS |
| P14 | Đơn 20, một đêm lễ và một đêm thường | Giá lễ 800.000đ, cọc 1.600.000đ, trả cờ quà BR40 | 800.000đ/đêm, cọc 1.600.000đ | PASS |
| P15 | Đơn 22 bị lỗi ở UPDATE đơn sau khi INSERT lượt giữ | 53902. không còn lượt, trạng thái và giao dịch giữ nguyên | 53902 xuất hiện sau INSERT. rollback về CHO_XEP và không còn lượt | PASS |
| P16 | Đơn 23 dùng gói hai đêm, phòng 6 | Đọc giá gói 1.000.000đ. chặng trực tiếp không lưu giá đêm | 1.000.000đ trọn gói. giá đêm NULL | PASS |
| P17 | Đơn 24, phòng 13 không có dấu vết dọn | 53039, chưa xác minh sẵn sàng | Mã 53039, giao dịch đã đóng | PASS |
| P18 | Gọi khi caller có giao dịch và XACT_ABORT ON | Từ chối mà giao dịch caller vẫn committable | 53000. giao dịch caller vẫn có thể commit trước khi test tự rollback | PASS |
| P19 | Đơn 6 nộp bù 1đ đã hoàn | Đủ đúng ngưỡng 100% sau đối soát | Chốt 1.800.000đ sau khi trừ 1đ hoàn và cộng 1đ nộp bù | PASS |


## Chạy lại sau khi bổ sung đối chiếu đơn giá và mã gói

Chạy [004_kiem_thu_doi_chieu_bao_gia.sql](tests/004_kiem_thu_doi_chieu_bao_gia.sql) sau fixture 001 của PR #18 trên DB thử mới, tách khỏi các ca 002 và 003.

- **6/6 ca mới đạt trên mỗi nền:** DDL theo TV và migrations 001–021 cùng các trigger cũ. Sai đơn giá, thiếu đơn giá, sai mã gói cùng giá, thiếu mã gói hoặc ghi đơn giá đêm cho đơn theo gói đều trả 53101. Đúng gói, đơn giá đêm NULL thì lưu được.
- **10/10 ca trigger cũ**, **7/7 ca cọc/check-in** và **1/1 ca giữ → xác nhận → check-in với bốn log đúng** đạt khi chạy lại trên nền DDL theo TV. Giờ check-in ở ca sát mốc dùng bản sao có đồng hồ thử; không đổi giờ SQL Server.
- Không chạy lại ca tranh phòng hai phiên trong đợt bổ sung này. Trigger chỉ kiểm dữ liệu khi ghi bản xác nhận đầu; không khóa vĩnh viễn báo giá ở lượt giữ hay sửa dữ liệu lịch sử.
