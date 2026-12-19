# Bộ vấn đáp HotelBooking 25 bảng

Đây là bộ cài SQL Server 25-v3. Xem [thiết kế và rà soát 3NF bản 25](../../../docs/HotelBooking_25_Bang_Ban_Tinh_Gon.md) và [hồ sơ vấn đáp lịch sử 39 bảng](../lich-su-39-bang/README.md).


## Chạy trong SSMS

1. Trong SSMS, tạo DB QA mới tên tùy ý rồi chọn chính DB đó ở từng tab. F5 001. Mở 002, đặt `@Nap=1`, giữ `@CheDo='DEMO'` và đặt `@NgayMoc` nếu muốn lặp lại một kịch bản, rồi F5. Mặc định @Nap=0 chỉ in hướng dẫn.
2. F5 003 sau khi nạp xong. Dữ liệu demo giữ mốc đọc 12:00 giờ Việt Nam ngày nạp hoặc ngày đã chọn. Các Q dùng mốc này tự động. Có thể chạy lại 003 hoặc bôi từ câu lệnh đầu dưới mã Q đến trước GO để chạy riêng. Thủ tục ghi vẫn dùng thời gian thực.
3. Dùng DB QA mới riêng cho mỗi bài 004–007 và cài 001 → 003. Đọc chốt ở đầu từng file. 004 dùng hai tab, 005 dùng user thử, 006 phục hồi sang DB mới, 007 bật @Chay=1 để chạy các fixture nghiệp vụ. Các bài này tự tạo ca thử. Chạy `007` một lượt trên DB QA trống sau `001 → 003`, bỏ qua `002`.

## Dữ liệu DEMO

Dựa trên bộ giả lập bản 30 của Dream Hotel & Apartment. Giả định 65 phòng và ba hạng theo thứ tự Deluxe Studio (30), Deluxe Studio Cityview (22), Executive Balcony Studio (13). Quy mô, giá, ngày lễ, chứng từ và danh tính đều là dữ liệu giả. 90 ngày lịch sử có 1.100 đơn, trong đó 997 có chặng ở (995 đã trả, hai đang ở). Tổng 3.988 đêm sử dụng tương ứng 68,17% công suất giả lập. Hai đơn xác nhận và mười lượt chờ khách cho phần trình bày Q04–Q08. Hóa đơn CHUNG có hai đơn trả khác ngày, RIENG có hoàn trả trước 80.000 ₫ theo chứng từ gốc, và một cọc no-show còn chờ xử lý ở Q16.

002 nạp lịch sử trước khi cài các đối tượng trình bày trong 003. 007 kiểm đường ghi trả sớm thường và lễ, ca CHUNG cấn cọc lễ trước rồi hoàn 500.000 ₫, ca vừa ghi phí vừa hoàn, thử lại và rollback. Giá nhận phòng muộn trong 002 chỉ phục vụ kiểm thử. Số cọc kỳ lễ giả đã được duyệt cho từng ca và không thay quyết định BR22.

| TV | Tìm nhanh | Ca xem |
| --- | --- | --- |
| 1 | Q01–04 | Giá theo kỳ, lịch sử và ước hoàn; nhập khoảng ở trong Q01/tra giá hoặc mốc hủy Q04. |
| 2 | Q05–08 | Khách đến ngày demo, phòng trống, giữ sắp hết và hàng chờ. 004 tranh đúng một phòng. |
| 3 | Q09–12 | Việc dọn, sự cố và phòng chưa có sự cố. 007 cũng có bàn giao gói. |
| 4 | Q13–16 | Số dư tổng, bảng kê chặng và cọc còn chờ. `usp_VD25_QuyetToanCoc` nhận mã tổng, mã quyết toán, nhân viên và chứng từ/người nhận khi hoàn. |
| 5 | Q17–20 | Công suất, lịch lễ, audit kèm mã vai trò và quyền lợi gói. |

20 Q chia đều TV. Các view (gồm view phân quyền buồng phòng), thủ tục, hàm, trigger audit và 5 chỉ mục minh chứng giữ theo các nhóm của 003, có bổ sung lớp bảo vệ cọc và vai trò. Các phép đo Q10/Q13/Q19 ở mục BENCHMARK bên dưới.

### TV2 · Q05B Đơn khách gửi hôm nay

Bôi từ DECLARE đến trước GO ở mục Q05B và chạy lại khi cần làm mới. Q05B hiển thị cả đơn đã xử lý, đưa đơn chờ xếp lên trước. Q05 vẫn dùng để xem khách có ngày đến hôm nay. Có thể nhập @Ngay='20250421'; để NULL sẽ dùng ngày DEMO hoặc ngày hiện tại theo giờ Việt Nam.

Bảng đơn không lưu giờ gửi riêng. Q05B đọc sự kiện TAO_DON trong nhật ký, được ghi trong cùng giao dịch INSERT đơn, theo giờ Việt Nam. Giờ đó là lúc SQL Server ghi nhận đơn. Đơn cũ thiếu sự kiện TAO_DON không có giờ gửi đáng tin cậy để hiển thị. DEMO 002 có giờ gửi giả lập cho ba đơn để so với Q05. Chức năng này cập nhật theo mỗi lần chạy truy vấn, không gửi thông báo chủ động.

### TV2 · Hàng chờ Q05C và tình trạng phòng

Trong 003, tìm Q05C, bôi từ DECLARE đến trước GO rồi chạy. Để @MaDon=NULL để xem toàn bộ hàng chờ qua các ngày, hoặc nhập một mã đơn. CHO_XEP và CHO_LE_TAN_XAC_NHAN thuộc việc lễ tân. CHO_KHACH_XAC_NHAN hiện riêng với bước chờ khách. Giờ nhận, phòng, hạn giữ và cọc có thể để NULL khi chưa có nguồn. DEMO có đơn chờ lễ tân từ hôm qua, chưa có phòng, và một đơn cùng trạng thái thiếu nhật ký nhận để kiểm cả hai nhánh. Q05 vẫn xem khách đến và Q05B vẫn xem đơn gửi trong ngày.

Mở `SELECT * FROM dbo.v_TV2_TrangThaiPhong ORDER BY so_phong;` để xem DANG_O/TRONG. View đọc chặng chưa có giờ ra và lấy phòng đích từ phiếu chuyển trong cùng chặng nếu có. DEMO có DR-01 và DR-54 đang ở, DR-53 đã được giải phóng sau chuyển gói. TRONG chỉ cho biết không có khách đang chiếm. Cần xem riêng phiếu dọn, bảo trì và trạng thái kinh doanh trước khi giao phòng.

Hai trigger `tr_TV2_ChangKiemChiemPhong` và `tr_TV2_BanGiaoKiemChiemPhong` khóa kiểm tra trong giao dịch và chặn các ghi chặng/phiếu làm hai chặng mở chiếm cùng phòng. Không có cột trạng thái chiếm thứ hai. Cập nhật trạng thái đọc đến từ view, không phải câu UPDATE của trigger. Khi chuyển theo đêm hoặc gia hạn, đóng/mở chặng trong cùng giao dịch. Trigger chiếm phòng không đổi trạng thái đơn, chứng từ tiền hoặc lập phiếu dọn.

Để trình bày ca ghi, dùng DB QA trống riêng, chạy 001 → 003, bật @Chay=1 trong 007 và chạy cả file. Tìm `KT-TV2-CHIEM-PHONG` trong mã và log. Ca thử in trạng thái trước/sau nhận, chuyển gói và trả, kiểm gia hạn, lệnh nhiều hàng, trùng phòng, phiếu dọn và rollback.

## BENCHMARK trên DB QA riêng

1. Tạo DB QA mới, chạy `001`. Trong `002` đặt `@Nap=1` và đổi `@CheDo='DEMO'` thành `@CheDo='BENCHMARK'`. Giữ `@NgayMoc` mặc định hoặc chọn mốc cố định. Chạy `002`, rồi `003`. Lịch sử tổng hợp tạo 160 kỳ bốn đêm cho mỗi phòng, xen một đêm trống, bắt đầu 805 ngày trước mốc chọn. Dữ liệu tổng hợp gồm 10.400 đơn và 104.000 sự kiện audit.
2. Mở `008_Do_Hieu_Nang.sql` trên DB BENCHMARK. Bật Actual Execution Plan bằng **Ctrl+M**, giữ `@XmlPlan=0`, chọn `@Pha='TRUOC'` và F5. Script tắt đúng ba chỉ mục trong một giao dịch, đọc ba câu và rollback để khôi phục chỉ mục. Chạy lại cùng file với `@Pha='SAU'`. 008 mặc định chỉ in hướng dẫn và yêu cầu dấu BENCHMARK cùng phiên bản 003.
3. Giữ nguyên `@MaPhong=1`, `@MaTong=5000` và dữ liệu giữa hai pha. So kết quả hàng ở Results, logical reads và thời gian ở Messages, toán tử thật ở Execution Plan. Có thể dùng `@XmlPlan=1` với sqlcmd để xuất XML. `OPTION(RECOMPILE)` áp dụng cho cả hai pha, các khóa và chỉ mục nền giữ nguyên.

Đã kiểm trên hai CSDL QA riêng với mốc 21/04/2025. BENCHMARK có 10.400 đơn và 104.000 sự kiện audit. DEMO có 1.100 đơn và 3.988 đêm. Hai bộ có 25 bảng và 73 FK bật, trusted. DBCC CHECKCONSTRAINTS không báo vi phạm.

Ba cặp đo sau một lượt làm nóng, dùng trung vị. Logical reads cộng các bảng do STATISTICS IO báo. CPU và elapsed tính theo ms do STATISTICS TIME báo. Mọi cặp trả cùng tập kết quả. Các số sát 0 ms chỉ phản ánh độ phân giải của lần thử.

| Q | Logical reads trước → sau | CPU ms trước → sau | Elapsed ms trước → sau | Actual Plan sau |
| --- | ---: | ---: | ---: | --- |
| Q10 | 35 → 39 | 0 → 0 | 0 → 0 | IX_VD3_SuCo · Tăng đọc |
| Q13 | 322 → 179 | 0 → 0 | 4 → 3 | IX_VD4_ThuTong · Giảm đọc |
| Q19 | 2421 → 65 | 94 → 0 | 42 → 0 | IX_VD5_NhatKy · Giảm đọc |

Q10 tăng bốn lượt đọc vì phải tìm lại dòng đầy đủ sau seek; chưa thấy lợi ích ở ca này. Q13 đổi một lượt quét KHOAN_THU thành seek, vẫn quét nhánh tìm khoản hoàn. Q19 đọc theo chỉ mục audit đã sắp thứ tự và chỉ lấy TOP 30. Lượt nạp BENCHMARK QA mất khoảng sáu phút, phần lớn ở trigger kiểm tra hóa đơn.

Kết quả đo thu bằng sqlcmd. Có thể tái lập và mở kế hoạch thực thi theo hướng dẫn 008 ở trên.

## Quyết toán cọc

- Tổng lấy đúng thành viên theo CHUNG/RIÊNG. Số cấn tính từ nguồn cọc gốc đã đánh dấu dùng, trừ phần hoàn gộp được lưu trên tổng. CHUNG có một người nhận hoàn đã thống nhất. Cọc đã dùng được khóa. Dòng cấn không ghi vào `KHOAN_THU`.
- Hàm công nợ cộng phí trả sớm lễ riêng tại tổng. Số phí bằng phần dư của nhóm cọc lễ trả sớm trước khi tính phí; nguyên giá gói và phụ thu đêm lễ/nhận phòng muộn giữ nguồn riêng. Hàm tính không phát lệnh hoàn tiền bên ngoài; chứng từ hoàn và người nhận do người gọi đối chiếu.
- Hủy/no-show quyết toán trên cọc gốc. Ca khách hủy thường theo mốc 24/48 giờ, khách hủy lễ/no-show giữ theo chính sách hiện có. Ca thiếu chính sách hoặc hủy vì lỗi khách sạn cần đường duyệt riêng.
- Khi quyết toán, cấn trước cọc của các đơn thực sự trả sớm kỳ lễ theo loại kỳ đã chốt. Phần dư nhóm này là phí trả sớm ghi một lần. Chỉ hoàn phần dư của nhóm cọc đủ điều kiện. Với cọc mỗi nhóm 1.000.000 ₫ và số phải thu 1.500.000 ₫, tổng CHUNG cấn 1.500.000 ₫, hoàn 500.000 ₫ và phí bằng 0. Cơ sở cọc có gồm phụ thu lễ và đề xuất 500.000 ₫/20% còn chờ quyết định. Giữ tỷ lệ hiện hành và điều kiện quà theo giới hạn đã ghi trong hồ sơ.
- Mã vai trò thuộc miền cố định và được kiểm toán khi đổi. Đây là dữ kiện nghiệp vụ; quyền SQL do quyền của phiên kiểm soát. Bộ này chưa triển khai bảng gán tài khoản sản xuất và không cấp quyền ghi bảng cho user thử.
- Chặng chỉ lưu thời điểm gắn; cọc chỉ lưu dấu đã dùng. Các view v_TongTheoDon, v_ChangThuocTong và v_CocThuocTong suy đích theo RIÊNG/CHUNG. Gọi usp_VD25_GanChangVaoTong với mã chặng và tổng dự kiến để đối chiếu nguồn trước khi đánh dấu. Chặng chưa đánh dấu không thuộc tổng dù đã lập đầu. Tổng nháp trống xóa được; sau khi có chứng từ hoặc dấu sử dụng, trigger khóa đường sửa/xóa nguồn cả hai phía. Bỏ hai FK đích đã dư, giữ các FK thực về đơn/lượt và chứng từ.

- Khoản hoàn trả trước suy phương thức và tên người nộp từ khoản thu gốc qua v_KhoanThuChungTu. Khi đã có hoàn, nội dung nguồn được bảo vệ. Bản 25-v3 cài trên DB mới; nếu chuyển dữ liệu phải đối chiếu mã tổng cũ với đích suy và đối chiếu phương thức hoàn với gốc trước khi bỏ cột.

## Minh chứng QA

007 xác nhận cọc CHUNG và RIENG, trả sớm thường và lễ, cấn không sinh thu, hoãn cấn khi có lỗi, no-show, hủy trước hạn và luồng chiếm phòng.

004 xác nhận hai phiên chỉ một phiên giữ được, 005 đọc view và từ chối bảng gốc với 229, 006 sao lưu/phục hồi cho kết quả 1 → 0 → 1. Các Q demo lấy mốc thời gian từ 002.

Rà soát khóa và phụ thuộc hàm theo [hồ sơ thiết kế 25 bảng](../../../docs/HotelBooking_25_Bang_Ban_Tinh_Gon.md#rà-3nf-theo-khóa-và-phụ-thuộc-hàm).
