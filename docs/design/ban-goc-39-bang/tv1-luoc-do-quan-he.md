# Lược đồ quan hệ TV1 · Khách hàng

Bản rà soát từ lược đồ TV1 do nhóm cung cấp. Phạm vi gồm UC01–04, UC21 và các điểm giao với TV2, TV4, TV5. Căn cứ gồm [đặc tả](../../requirements.md), [kế hoạch](../../plan.md), [phân công](../../../CONTRIBUTING.md) và [lược đồ TV2](tv2-luoc-do-quan-he.md). Nhóm đối chiếu lại tên và lực lượng quan hệ khi ghép ERD tổng.

## Quy ước

- TV1 chủ trì `KHACH_HANG` và `YEU_CAU_THAY_DOI`. Mục 3 mô tả bảng phương án mà TV1 dùng từ TV2. Mỗi bảng có một PK. Các cột được đánh dấu `?` cho phép `NULL`. Các cột còn lại là `NOT NULL`. Mọi FK dùng `ON DELETE NO ACTION` và `ON UPDATE NO ACTION`. Hủy nghiệp vụ bằng trạng thái để giữ lịch sử.
- `date` biểu diễn ngày lịch khách sạn. Thời điểm có cả ngày lẫn giờ dùng `datetime2(0)` theo giờ khách sạn (Asia/Ho_Chi_Minh). Kỳ ở dùng khoảng nửa mở `[từ ngày, đến ngày)`. Đơn vị tiền tệ là VND.
- `LUOT_LUU_TRU`, `DON_DAT_PHONG`, `LUOT_GIU_PHONG`, `LICH_SU_LIEN_HE` và `PHUONG_AN_DOI_PHONG` thuộc TV2. `KHOAN_COC` và `XU_LY_COC` thuộc TV4. `HANG_PHONG`, `PHONG`, `LICH_NGAY_LE` và `BANG_GIA_PHONG` thuộc TV5. TV1 tìm phòng qua view dùng chung `LICH_PHONG`.

## 1. `KHACH_HANG`

`KHACH_HANG(ma_khach, ho_ten, so_dien_thoai, email?, so_giay_to?, sql_login?, trang_thai)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_khach` | |
| UK | `so_dien_thoai` | |
| UK* | `email?`, `so_giay_to?`, `sql_login?` | Chỉ mục duy nhất có lọc (`WHERE ... IS NOT NULL`) |

- Một khách có `0..n` lượt lưu trú (`LUOT_LUU_TRU.ma_khach` · TV2 tham chiếu `KHACH_HANG.ma_khach`). Mỗi lượt thuộc đúng một khách. Các đơn đặt phòng xác định chủ sở hữu gián tiếp qua `LUOT_LUU_TRU` để tránh lưu lặp `ma_khach` trên `DON_DAT_PHONG`.
- `so_dien_thoai` bắt buộc và duy nhất. Ba cột `email`, `so_giay_to`, `sql_login` cho phép `NULL` nhưng không được trùng giá trị thực bằng Filtered Unique Index trên SQL Server.
- `so_giay_to` là cột nhạy cảm để TV5 che trong view phân quyền. `sql_login` ánh xạ tài khoản SQL Server. Truy vấn và thao tác đối chiếu tài khoản khách đã được xác thực với chủ sở hữu đơn theo BR18. Với mỗi khách dùng một login SQL, có thể đối chiếu `ORIGINAL_LOGIN()` với `sql_login`. TV1 và TV5 review cách cấp tài khoản và trường hợp tài khoản bị vô hiệu.
- Ràng buộc `CHECK`: `trang_thai IN ('HOAT_DONG', 'VO_HIEU')`.

## 2. `YEU_CAU_THAY_DOI`

`YEU_CAU_THAY_DOI(ma_yeu_cau_doi, ma_don, loai_yeu_cau, mo_ta_nhu_cau?, trang_thai_yc, thoi_diem_tao)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_yeu_cau_doi` | |
| FK | `ma_don` | `DON_DAT_PHONG.ma_don` · TV2 |

- Một đơn có `0..n` yêu cầu đổi trước check-in. Một yêu cầu có `0..n` phương án. Mỗi phương án có thể tham chiếu `0..1` yêu cầu và luôn có `ma_don`. Giao dịch bảo đảm yêu cầu được dẫn chiếu thuộc cùng đơn. Khóa duy nhất ngoài PK chưa đề xuất.
- Bảng ghi nhu cầu khách chủ động gửi theo UC21. Khi lễ tân xử lý sự cố trước check-in hoặc khi khách đang ở, TV2 có thể tạo phương án trực tiếp theo đơn và `SU_CO_PHONG.ma_su_co`. Trường hợp đó `ma_yeu_cau_doi` có thể trống.
- Khi lễ tân áp dụng thành công một phương án, cập nhật yêu cầu sang `DA_HOAN_TAT` trong cùng giao dịch nếu phương án có yêu cầu. Kiểm tra yêu cầu chưa ở trạng thái kết thúc trước khi áp dụng. Kỳ và hạng đã đặt tiếp tục có hiệu lực trong lúc yêu cầu đang chờ hoặc phương án không áp dụng được.
- Ràng buộc `CHECK`:
  - `loai_yeu_cau IN ('DOI_NGAY', 'DOI_HANG', 'DOI_PHONG', 'DOI_NHIEU_THONG_TIN')`
  - `trang_thai_yc IN ('CHO_XU_LY', 'DA_CO_PHUONG_AN', 'DA_HOAN_TAT', 'TU_CHOI', 'DA_HUY')`
- Giao dịch kiểm tra đơn thuộc đúng khách, chưa check-in và còn được xử lý. Với đơn đã xác nhận ngày thường, khách gửi yêu cầu đổi trước mốc check-in đã thông báo ít nhất 24 giờ. Đơn dịp lễ chỉ đổi khi còn phòng phù hợp và khách xác nhận lại. Sự cố do khách sạn được TV2–TV5 xử lý theo BR29, kể cả trường hợp khách đã nhận phòng.

## 3. Cách TV1 dùng `PHUONG_AN_DOI_PHONG` của TV2

- Lấy phương án qua `ma_don` và đối chiếu chủ sở hữu của đơn. `ma_yeu_cau_doi` dùng để nối thêm yêu cầu nếu có. Bộ cột chuẩn ở [lược đồ TV2](tv2-luoc-do-quan-he.md#6-phuong_an_doi_phong), gồm `ma_phuong_an`, `tu_ngay_de_xuat`, `den_ngay_de_xuat`, `tong_gia_de_xuat`, `ket_qua_phan_hoi`, `luc_phan_hoi` và `ket_qua_ap_dung`.
- Khách phản hồi đúng `ma_phuong_an`. Khi lễ tân ghi nhận qua liên hệ, một phương án có thể có nhiều dòng `LICH_SU_LIEN_HE`. Gọi phòng C lần đầu không được và lần sau khách đồng ý thì cả hai dòng cùng tham chiếu phương án C. Đơn theo đêm đọc đơn giá đã báo và số đêm từ phương án. Đơn theo gói đọc tổng giá gói của phương án.
- Nếu C hết chỗ sau khi khách đồng ý, C giữ `ket_qua_phan_hoi = DONG_Y` và ghi `ket_qua_ap_dung = KHONG_AP_DUNG`. D là phương án khác với phản hồi còn `NULL`, hiển thị là chờ phản hồi. Lễ tân kiểm tra lại khả dụng và chỉ đổi lịch khi áp dụng thành công.

## Nguồn đọc cho truy vấn tìm phòng và quyền khách hàng

| Nghiệp vụ TV1 | Bảng / View sử dụng | Điều kiện lọc chính |
|---|---|---|
| Tìm hạng phòng còn trống · Q01 (UC01, BR01, BR20) | `HANG_PHONG`, `PHONG`, `LICH_PHONG`, `BANG_GIA_PHONG`, `GOI_LUU_TRU` và `CHI_TIET_GOI` | Kiểm tra `ngay_den < ngay_di`, hạng `MO_BAN` và phòng `DANG_KINH_DOANH`. Dùng `NOT EXISTS` trên các dòng chặn đã có hiệu lực của **cùng `ma_phong`**, với `tu_ngay < ngay_di AND ngay_den < den_ngay`. Chọn một đơn giá cho cả kỳ theo số đêm lễ và đêm thường theo BR40. Nếu bằng nhau, báo giá lễ kèm thông tin dịch vụ tặng. Với gói mở bán phù hợp hạng và kỳ, hiển thị giá gói và dịch vụ đi kèm. |
| Xem lịch sử lượt và đơn · Q02 (UC03, BR18, BR34) | `KHACH_HANG` → `LUOT_LUU_TRU` → `DON_DAT_PHONG`, nối thêm `HANG_PHONG` và tổng hợp `KHOAN_COC` theo đơn | Lọc theo chủ sở hữu từ tài khoản đã xác thực. Tổng hợp cọc trước khi nối để giữ một dòng kết quả cho mỗi đơn nếu cần. |
| Xem yêu cầu đổi và phương án · Q03 (UC21, UC24) | Xem yêu cầu qua `YEU_CAU_THAY_DOI.ma_don`. Xem phương án qua `PHUONG_AN_DOI_PHONG.ma_don` | Lọc đúng khách sở hữu đơn. Có thể thấy yêu cầu đang chờ chưa có phương án và phương án do lễ tân đề xuất xử lý sự cố. |
| Đối chiếu điều kiện hủy và mốc hoàn cọc · Q04 (UC04, BR18, BR24–25, BR38) | `DON_DAT_PHONG`, `XAC_NHAN_DON`, `KHOAN_COC`, `XU_LY_COC` | Kiểm tra chính chủ, đơn chưa check-in và còn được xử lý. Lấy bản xác nhận mới nhất tại lúc hủy, dùng giờ check-in đã thông báo và các mốc, tỷ lệ hoàn trên bản đó. Sự cố do khách sạn theo BR29. |

### `PHAN_HOI` sau trả phòng

`PHAN_HOI(ma_phan_hoi, ma_luot, ma_don?, noi_dung, luc_gui, trang_thai, ma_nv_xu_ly?, luc_tiep_nhan?, ket_qua_xu_ly?, luc_ket_thuc?, ma_su_co?)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_phan_hoi` | |
| FK | `ma_luot` | `LUOT_LUU_TRU.ma_luot` · TV2 |
| FK ghép | `(ma_luot, ma_don?)` | `DON_DAT_PHONG(ma_luot, ma_don)` · TV2. Nếu có `ma_don`, FK buộc đơn thuộc đúng lượt. |
| FK | `ma_nv_xu_ly?` | `NHAN_VIEN.ma_nhan_vien` · TV5 |
| FK | `ma_su_co?` | `SU_CO_PHONG.ma_su_co` · TV3, nếu TV5 đối chiếu được với sự cố đã ghi. |

- TV1 chủ trì bảng. Một lượt có `0..n` phản hồi. Mỗi phản hồi thuộc đúng một lượt và có `0..1` đơn liên quan. Xác định người gửi qua chủ của lượt. Khi gửi theo đơn, kiểm tra đơn đã trả. Khi gửi chung cả lượt, kiểm tra lượt đã hoàn tất và có ít nhất một đơn đã trả. Nội dung bắt buộc, trạng thái ban đầu `MOI_GUI`, `ma_nv_xu_ly` và mốc tiếp nhận để `NULL`.
- TV5 tiếp nhận và ghi `DANG_XU_LY` cùng người xử lý và mốc tiếp nhận. Khi `DA_XU_LY`, ghi thêm kết quả và thời điểm hoàn tất. `CHECK` mốc tiếp nhận không trước lúc gửi và mốc hoàn tất không trước lúc tiếp nhận. Việc liên kết sự cố cần đối chiếu với lịch phòng thực tế của lượt hoặc đơn.

## Giao dịch và tình huống đối chiếu

| Quy tắc liên hàng | Dữ liệu thay đổi và kết quả cần đối chiếu |
|---|---|
| Tìm phòng theo khoảng nửa mở và lượt giữ hết hạn · BR01, BR02, BR20, AC02, AC07, AC08 | Phòng có đơn `[1, 3)` và bảo trì `[4, 5)` còn trống cho `[3, 4)` và xung đột cho `[2, 4)`, `[3, 5)`. Tại đúng `luc_het_han`, lượt giữ thôi chặn, đơn chờ xác nhận quay về `CHO_XEP` với lý do lượt giữ `HET_HAN_GIU`. Phòng xuất hiện lại nếu đang kinh doanh và không còn lịch chặn khác. |
| Tạo lượt và gửi một hoặc nhiều đơn · BR01, BR02, BR34, AC16 | Khách gửi yêu cầu mới sẽ mở `LUOT_LUU_TRU` (nếu là đợt mới) và tạo một hoặc nhiều `DON_DAT_PHONG` ở trạng thái chờ xếp trong cùng giao dịch. Đơn mới chưa tạo `LUOT_GIU_PHONG` và chưa chặn lịch tìm phòng. |
| Khách phản hồi đề nghị · UC21, UC24, BR21, BR24–25, BR29 | Với giữ tạm ban đầu, ghi `LUOT_GIU_PHONG.luc_khach_dong_y` trong hạn và chuyển đơn sang chờ lễ tân xác nhận cuối. Với phương án đổi, ghi `ket_qua_phan_hoi` và `luc_phan_hoi` trên đúng phương án. Hai luồng đều kiểm tra lại khả dụng trước khi ghi lịch đặt hoặc đổi lịch. |
| Khách tự hủy đơn · UC04, BR18, BR24–25, BR34, AC10 | Kiểm tra đơn thuộc đúng khách, còn được hủy và chưa check-in. Đóng đơn `DA_HUY` với `KHACH_HUY_DAT_PHONG` và kết thúc lượt giữ còn hiệu lực nếu có trong cùng giao dịch. TV4 đối soát cọc của đơn. Đơn ngày thường hoàn đủ khi còn từ 48 giờ, hoàn nửa khi còn từ 24 đến dưới 48 giờ, giữ toàn bộ dưới 24 giờ. Khách tự hủy đơn lễ thì giữ cọc đã thu. TV4 ghi nhận xử lý tiền theo chính sách và kết quả thực tế. Các đơn khác trong lượt xử lý riêng. |
| Phản hồi sau trả phòng · BR39, AC25 | Khách gửi cho cả lượt với `ma_don = NULL`, hoặc chọn đơn đã trả trong đúng lượt. Đơn của lượt khác bị từ chối. Phản hồi mới chưa có người xử lý, TV5 ghi người tiếp nhận và kết quả sau đó. |

## Các chỗ đã sửa so với bản gửi

| Vị trí | Thay đổi và căn cứ |
|---|---|
| Quy ước và mục 3 | Dùng một bộ cột phương án thuộc TV2. Bỏ lược đồ và khóa trùng ở TV1, gồm đề xuất FK ghép phòng–hạng. Kiểm tra phòng đúng hạng khi áp dụng theo BR03 và BR07. |
| Mục 2 và Q03 | Yêu cầu do khách gửi và phương án do lễ tân tạo khi có sự cố đi qua các luồng phù hợp. Tra phương án trực tiếp theo đơn để bao phủ cả ca A → C khi đang ở. |
| Mục 3 và ca phản hồi | Tách đồng ý lượt giữ ban đầu khỏi đồng ý phương án đổi. Lưu hai lần liên hệ về C và giữ riêng lịch sử phương án C, D. |
| Q01 và ca hết hạn | Thêm điều kiện trùng mã phòng. Dùng khoảng nửa mở và đúng `luc_het_han`. `HET_HAN_GIU` thuộc lượt giữ, đơn quay về `CHO_XEP`. |
| Q02 và Q04 | Xác thực theo chủ sở hữu của đơn. Đối chiếu ngưỡng hoàn cọc bằng ngày giờ đã thông báo. Phân biệt khách chủ động hủy, kỳ lễ và sự cố do khách sạn. |

TV2 review quyền sở hữu bảng phương án trên ERD tổng, khóa yêu cầu và nguồn lịch. TV4 review cọc và hoàn tiền. TV5 review ánh xạ tài khoản, lịch lễ, giá niêm yết và dữ liệu nhạy cảm. Ghi việc AI hỗ trợ đối chiếu quy tắc và rà soát lược đồ vào phụ lục báo cáo.
