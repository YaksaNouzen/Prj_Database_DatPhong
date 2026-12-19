# Bàn giao kiểm chứng nghiệp vụ HotelBooking

**Mục tiêu:** bổ sung minh chứng cho BR01–BR41 của đồ án CSDL bằng kiểm thử có thể chạy lại trên SQL Server. Nhận tiếp từ bản VD-3NF-2/RC2 đã chạy thử, không xây lại dự án và không coi việc cài thành công là đủ chứng minh nghiệp vụ. Bản Git này là mốc bàn giao tạm, không phải tuyên bố đã nghiệm thu tất cả 41 BR.

## 1. Đọc theo thứ tự này

1. [Yêu cầu gốc](../requirements.md): đọc nguyên văn BR01–BR41, các ca sử dụng và vai trò liên quan.
2. [Ma trận minh chứng hiện tại](Minh_Chung_Rang_Buoc_Nghiep_Vu_Chuong_4.md): tra cơ chế, ca đã đạt và khoảng trống từng BR. Nếu yêu cầu cũ không khớp quyết định đã chốt bên dưới, ghi rõ khác biệt và đối chiếu với Đạt, không âm thầm sửa yêu cầu.
3. [Bộ cài vấn đáp 39 bảng tại mốc lịch sử](https://github.com/YaksaNouzen/Prj_Database_DatPhong/tree/3f8cc5a9195c064e559a1447a1bc792d1a8d3adc/database/van-dap/bo-ba), [chứng minh 3NF](../../database/van-dap/lich-su-39-bang/Chung_Minh_3NF.md), [từ điển dữ liệu](../../database/van-dap/lich-su-39-bang/Phu_Luc_Tu_Dien_Du_Lieu.md).
4. [Gói bảo vệ nghiệp vụ](../../database/triggers/000_Bao_Ve_Quy_Tac_Nghiep_Vu.sql) và [các bài QA](../../database/triggers/tests/), ưu tiên tệp tên QA_*. Bài SQL cũ của các TV vẫn là tài liệu tham khảo, không chạy tất cả lên lược đồ mới.

**Điểm xuất phát:** 39 bảng, 298 cột bảng và 94 FK trên SQL Server. Trong ma trận tại lúc bàn giao, 15 BR có ca chính đạt (12 trực tiếp, 2 có khâu lễ tân, 1 dùng đồng hồ QA và có khâu lễ tân); 26 BR được minh chứng một phần. Đây là phân loại bằng chứng, không phải 15 BR được chứng minh mọi nhánh, càng không phải 41/41 đã cưỡng chế. Kết quả nhóm trước: giữ phòng tranh nhau, check-in/no-show mốc 6/12 giờ, xuất kho hai phiên, cọc muộn, đổi phòng, hủy/hoàn cọc, trả sớm và quyết toán. Tiền hoàn trong SQL là chứng từ, không chứng minh đã chuyển tiền qua ngân hàng.

## 2. Những quyết định cần giữ nguyên

- BR08: giờ Việt Nam, được chuyển từ 08:00:00 đến trước 14:00:00. Thử thêm hai phía biên bằng bản sao QA, không đổi đồng hồ máy. Với đơn theo đêm, đêm ngày chuyển thuộc phòng/chặng mới.
- BR29/37: Standard Bay View < Deluxe Bay View < Luxury Corner Suite; dùng cấp hạng, không dùng giá ngày. Gói khách yêu cầu chỉ cùng/thấp hơn; lỗi khách sạn mới được nâng nếu hết lựa chọn cùng hạng và khách đồng ý. Giữ giá đã chốt. Đổi trong kỳ gói giữ chặng, hóa đơn, giá và dịch vụ; ghi riêng bàn giao, dọn phòng. Không giao được và khách không chấp nhận phương án thì hoàn cọc theo BR29; khâu xác minh sự cố/liên hệ/đồng ý thuộc nhân viên.
- BR22/26: cọc 0% miễn, 30% thường, 100% lễ; lễ tân chốt miễn cọc. Mốc 6 giờ là mốc liên hệ, khách vẫn có thể nhận khi còn hiệu lực và đủ điều kiện; đúng 12 giờ là hết hiệu lực. Không lập xác nhận mới chỉ vì đến muộn.
- BR30/31: gia hạn phải nối đúng kỳ, có khoảng nghỉ là kỳ mới; trả sớm theo đêm tính phần đã dùng, cấn rồi giữ phần cọc dư theo quy tắc; gói giữ giá đã chốt. Nếu chứng từ đã chốt, không sửa ngược dòng gốc để làm test qua.
- Một hóa đơn phòng tối đa vào một hóa đơn tổng. PHAN_BO_THU và XU_LY_COC tra mã tổng qua CHI_TIET_HOA_DON_TONG, không thêm cột lặp. Nguồn phương án đã xác nhận bị khóa; chọn sai phải lập phương án mới.

## 3. Dựng và chạy lại

Tái lập phần này từ worktree riêng tại [commit lịch sử 3f8cc5a](https://github.com/YaksaNouzen/Prj_Database_DatPhong/tree/3f8cc5a9195c064e559a1447a1bc792d1a8d3adc). Đường dẫn bộ cài trong lệnh dưới đây tính từ worktree 39 bảng. Bộ vấn đáp hiện hành dùng thiết kế 25 bảng. Dùng SQL Server/SSMS hoặc sqlcmd có quyền tạo **DB thử**. Với mỗi ca có ghi, dựng một DB trống mới dạng `VanDap_Fixture_BR_Ch4QA_<ma>`; không trộn các ca dùng cùng dữ liệu mẫu. Không dùng DB demo, benchmark hay DB làm việc thật; không xóa DB của người khác. Chạy F5 cả tệp, cùng đúng DB, mỗi tệp một kết nối/tab nếu dùng SSMS, theo thứ tự:

1. `database/van-dap/bo-ba/001_Luoc_Do_Chung.sql` — bảng, khóa, chỉ mục nền và lớp đọc.
2. `002_Du_Lieu_Mau.sql` — giữ chế độ mặc định, không bật benchmark.
3. `003_Nghiep_Vu_Chung.sql` — giữ chế độ mặc định, không bật test tích hợp khi đang chuẩn bị fixture QA.
4. `database/triggers/000_Bao_Ve_Quy_Tac_Nghiep_Vu.sql` — gói bổ sung độc lập; có kiểm tên DB và phiên bản. Đừng sửa bỏ guard để cài vào DB khác.
5. Chạy một bài QA ở `database/triggers/tests/`. Hai script PowerShell nhận `-Database` và `-Instance`; riêng `QA_HaiPhienPhanBo.ps1` cần chạy `QA_ChotPhi.sql` trước trên đúng DB của nó. `QA_GioVaHang.sql` dùng DB có hậu tố `Up` hoặc `Down` cho từng nhánh. `QA_Chuong4.sql` và `QA_ChuyenPhongGoi.sql` có ca phụ thuộc giờ thật: chạy trong [08:00, 14:00) giờ VN; dùng `QA_GioVaHang.sql` để kiểm đúng giây trên bản sao QA.
6. 004 giao dịch đồng thời TV2, 005 phân quyền, 006 sao lưu/phục hồi là các demo độc lập. Không cần bật 006 trong mọi ca; sao lưu/phục hồi dùng fixture và đích riêng. Đọc README để chọn đúng tên DB cho từng demo.

Ví dụ PowerShell chạy từ thư mục repo. Nếu dùng xác thực khác thì điều chỉnh tại máy thử, không đưa thông tin đăng nhập vào Git:

```powershell
$Instance = '.\MSSQLSERVER01'  # thay bằng instance thử của bạn
$Db = 'VanDap_Fixture_BR_Ch4QA_Case01'
if ($Db -notmatch '^VanDap_Fixture_BR_Ch4QA_[A-Za-z0-9]+$') { throw 'Sai tên DB QA' }
& sqlcmd -S $Instance -E -C -b -d master -Q "IF DB_ID(N'$Db') IS NOT NULL THROW 51000, 'DB QA already exists', 1; CREATE DATABASE [$Db];"
if ($LASTEXITCODE -ne 0) { throw 'Không tạo được DB QA mới' }
$dir = 'database/van-dap/bo-ba'
foreach ($f in @("$dir/001_Luoc_Do_Chung.sql", "$dir/002_Du_Lieu_Mau.sql", "$dir/003_Nghiep_Vu_Chung.sql", 'database/triggers/000_Bao_Ve_Quy_Tac_Nghiep_Vu.sql')) {
    & sqlcmd -S $Instance -E -C -I -b -f 65001 -d $Db -i $f
    if ($LASTEXITCODE -ne 0) { throw "Cài lỗi: $f" }
}
& sqlcmd -S $Instance -E -C -I -b -f 65001 -d $Db -i 'database/triggers/tests/QA_MocHuyGiaVaGiu.sql'
if ($LASTEXITCODE -ne 0) { throw 'Ca kiểm thử chưa qua' }
```

Ở DB QA, kiểm lại `DB_NAME()`, đếm `sys.tables` và `sys.columns` (join vào `sys.tables`), đếm `sys.foreign_keys` và kiểm không có FK disabled/untrusted. Khi chạy SQL với bộ chỉ mục lọc, dùng đúng SET options của các bài mẫu. Nếu kiểm đồng thời, dùng hai kết nối có hai @@SPID, một mốc chờ chung hoặc để một phiên giữ giao dịch; tab thứ ba kiểm dữ liệu đã commit. Không dùng liên tiếp hai câu EXEC trên cùng tab rồi gọi là chạy đồng thời.

## 4. Các ca ưu tiên để hoàn tất bằng chứng

### P0. BR40 — từ đủ điều kiện đến dịch vụ tặng đã giao

- Tái lập kỳ qua một đêm lễ, một đêm thường bằng `QA_MocHuyGiaVaGiu.sql`; giữ kiểm tra tổng báo giá, cọc 100% và cờ dịch vụ tặng.
- Đọc bảng dịch vụ/phát sinh/chặng và thủ tục chốt hóa đơn từ 001, 003, 000. Tạo dữ liệu giả có dịch vụ tặng thật sự được ghi nhận cho đúng chặng/đơn, lưu thời điểm và người ghi theo mô hình hiện có. Dùng đường ghi hợp lệ thay vì INSERT lách nếu đường công khai đã có.
- Chốt hóa đơn và chụp hai kết quả: dịch vụ xuất hiện trong hồ sơ đã giao; hóa đơn không cộng tiền cho món tặng. Thử sai nguồn, sai khách/chặng hoặc cố tính phí. Kiểm số dòng và tổng tiền trước/sau; ghi lại hành vi gọi lặp theo đúng nghiệp vụ, không tự đặt quy tắc mới về hạn mức tặng nếu đề không có.
- Nếu chưa có đường ghi từ ưu đãi sang dịch vụ thực tế, ghi rõ thiếu cơ chế; đề xuất cách nhỏ nhất, giữ 3NF. Việc đưa dịch vụ cho khách ngoài đời do nhân viên xác nhận, SQL chỉ kiểm chứng dữ liệu đã ghi.

### P0. BR07/06/35 — hai lễ tân tranh phòng đích

- Từ `QA_GioVaHang.sql`/`QA_ChuyenPhongGoi.sql`, dựng hai đơn đang ở, hai phòng nguồn khác nhau, hai phương án hợp lệ có đồng ý, cùng một phòng đích sạch/trống và kỳ còn lại trùng nhau. Chạy trong giờ thật đã chốt; nếu dùng bản sao giờ QA thì tách và ghi rõ, không thay kết quả thử thủ tục công khai.
- Tab A và B gọi `usp_BR_ChuyenPhong` ở cùng mốc; lưu hai SPID, mã đơn, phòng, mốc, mã lỗi hoặc kết quả. Một đơn thắng, một không được chiếm đích. Nếu có deadlock, lưu mã 1205 và kiểm lại khi thử lại ở phiên thua; không ghi đó là lỗi nghiệp vụ chủ động.
- Ở tab quan sát: đúng một lượt chiếm lịch/phòng; đơn thua vẫn ở phòng cũ, không sót chặng, bàn giao, việc dọn hay hóa đơn; đơn thắng đúng số lần bàn giao/dọn. Đối chiếu thêm đơn gói giữ chặng/hóa đơn và ca hợp lệ khác phòng không bị chặn nhầm.

### P0. BR19 — quyền vai trò và đúng danh tính

- Tạo các principal không login hoặc tài khoản QA riêng trong fixture. Dùng `EXECUTE AS USER` / `REVERT` theo script 005 và `QA_QuyenKhach.sql`, tuyệt đối không cấp sysadmin/db_owner cho người thử. Ghi principal và mã NV đã ánh xạ, không ghi thông tin thật.
- Ma trận mỗi vai quan trọng có (1) đúng mã, được gọi thủ tục thuộc quyền; (2) cùng vai nhưng đổi sang mã nhân viên khác, bị từ chối ở đường có kiểm ánh xạ; (3) gọi thủ tục trái vai hoặc ghi thẳng bảng, bị từ chối; (4) thiếu ánh xạ, không được tự nhận một ID. Truy vấn audit sau REVERT để kiểm đúng tác nhân và ca bị chặn không ghi dữ liệu.
- Kiểm trước các đường lễ tân chuyển/hủy, thu ngân quyết toán/nhận cọc, vận hành kho, quản lý bồi thường/điều chỉnh. Tiếp đến kiểm khách chỉ đọc/đổi đơn được phép. Nếu cách dùng tài khoản chung chưa thể chứng minh người thao tác thật, tách rõ cơ chế do app xác thực và phần SQL cưỡng chế. Không coi kiểm tra “mã NV có tồn tại” là xác minh danh tính.

### P1. Các khoảng trống còn lại theo ma trận

| Nhóm | BR cần xem lại | Hướng chốt bằng chứng |
|---|---|---|
| Chặng, phòng, bảo trì | 06, 07, 11, 34, 35, 41 | Hai đơn cùng lượt có trạng thái độc lập; kiểm không tồn tại chặng mở xung đột theo phạm vi BR; bảo trì thường/khẩn theo vai, audit đổi hạng, đổi hạng tranh giữ phòng; kiểm đúng lịch và bằng chứng thông báo nếu được ghi trong SQL. |
| Nguồn phí, hóa đơn, đối soát | 13–17, 23, 33 | Thử các nguồn phí đúng/sai, chốt rồi gọi lại không nhân đôi, tách kỳ thực thu, cạnh tranh hoàn/cấn cùng khoản, quyền ghi điều chỉnh và tính bất biến dòng đã chốt. Đã có ca tranh phân bổ chỉ một dòng commit; 1205 phải ghi đúng là deadlock và kiểm thử lại nếu cần hành vi sạch. |
| Quyền khách và xác nhận/cọc | 18, 19, 21–22, 24–26, 28, 38 | Thử tuyệt đối mốc hoặc ngoại lệ còn thiếu: đêm lễ, hủy lễ có cọc, đổi lịch trước nhận, cọc đến muộn khi chọn phòng thay thế, xác nhận thay thế/khóa nguồn. Phân biệt điều kiện SQL được kiểm với lễ tân liên hệ hoặc tiền chuyển thực tế. |
| Gia hạn, sự cố, phản hồi và tặng | 30, 36, 39, 40 | Dùng ma trận xác định thiếu nhánh nào sau thử nối kỳ cùng phòng; kiểm nguyên tử và tác nhân qua luồng sự cố, phản hồi/bồi thường, dịch vụ tặng. Không tự mở rộng nghiệp vụ khi yêu cầu hoặc quyết định chưa rõ. |

Khi làm từng nhóm, đọc cả các BR có ca đạt liên quan để chạy lại hồi quy nếu sửa mã. Nếu thấy chuỗi sang trạng thái sai, truy nguyên liệu do SQL, fixture, hay quyền trước khi sửa. Mỗi thay đổi nên nhỏ và có ca âm chứng minh lỗi không còn tái diễn.

## 5. Giao lại kết quả

Mỗi ca nộp script và một dòng minh chứng dạng:

| Mã ca / BR | Commit + fixture | Đầu vào và điều kiện | Kỳ vọng | Kết quả thực tế | Trạng thái | Link script / bằng chứng |
|---|---|---|---|---|---|---|
| VD07-RACE / BR07 | <SHA> / <fixture> | A/B, hai phòng nguồn, một phòng đích | 1 giao dịch thắng, phiên thua không để lại phiếu | <điền kết quả thật: SPID, mã lỗi, số dòng> | Chưa chạy | <đường dẫn tương đối> |

- Sau mỗi test, cập nhật ma trận: **đã thử nhánh chính / một phần / chưa chạy / ngoài SQL**, ghi nhánh cụ thể chưa có chứng cứ. Khi cần ảnh, lấy Results/Messages/Execution Plan thật có dải cột cần thiết, che đường dẫn máy/tên máy/tài khoản; không tạo ảnh giả hoặc đính kèm log nhạy cảm.
- Cuối lượt: nêu nền tảng, SHA, thứ tự cài, số ca đã chạy và PASS/FAIL/SKIP, danh sách BR chuyển trạng thái và BR còn thiếu. Nêu cả phần 3NF riêng (khóa, phụ thuộc hàm, ví dụ), không trộn “39 bảng cài được” thành chứng minh 3NF hoặc phủ BR.
- Chỉ đẩy script tái lập và bảng kết quả đã lọc sang nhánh của nhóm rồi mở PR cho Đạt xem. Không commit .bak/.mdf/.ldf, credential, log thô, ảnh có thông tin riêng, hoặc Word. Không force-push và không động bài nộp của TV khác. Nếu test đòi đổi bảng, báo trước tác động đến lược đồ/chứng minh 3NF.
- Bản vấn đáp chọn các ví dụ tiêu biểu, không liệt kê hết mã của các TV. Trong báo cáo Chương 4, dẫn đến ma trận và repo; chỉ kết luận tới mức đã kiểm. Hai ảnh phân quyền/sao lưu là nhóm minh chứng riêng, không dùng để suy ra 41/41.

## Prompt có thể gửi kèm cho AI nhận việc

> Đọc file bàn giao này và clone đúng commit được gửi. Dựng SQL Server QA riêng theo mục 3, giữ nguyên quyết định mục 2 và lược đồ 39/298/94. Chạy lại một ca đã biết PASS, sau đó thực hiện lần lượt BR40, BR07/06/35 và BR19 theo mục 4. Tiếp tục các khoảng trống còn lại của ma trận; nếu thiếu cơ chế thì sửa nhỏ nhất trong gói bổ sung, có ca đúng/sai, rollback và hồi quy. Không chạy trên demo hoặc máy chủ thật, không đổi đồng hồ, không kết luận PASS từ đọc mã. Trả script có thể chạy lại, trạng thái từng BR, bằng chứng đã lọc, điểm chưa chốt cần hỏi và PR để Đạt duyệt.
