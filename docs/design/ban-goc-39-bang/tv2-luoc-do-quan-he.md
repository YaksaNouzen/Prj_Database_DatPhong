# Lược đồ quan hệ TV2 · Lễ tân

Bản dự thảo để nhóm đối chiếu với ERD tổng trước khi viết DDL. Phạm vi gồm UC05–09, UC23–25 và điểm giao với UC21. Căn cứ gồm [đặc tả](../../requirements.md), [kế hoạch](../../plan.md) và [phân công](../../../CONTRIBUTING.md).

## Quy ước

- Các bảng dưới đây do TV2 chủ trì. Mỗi dòng có một PK. Các cột được đánh dấu `?` cho phép `NULL`. Các cột còn lại là `NOT NULL`. Mỗi FK trong tài liệu dùng `ON DELETE NO ACTION` và `ON UPDATE NO ACTION`, kể cả khi FK cho phép `NULL`. Hủy nghiệp vụ bằng trạng thái để giữ lịch sử.
- `date` biểu diễn ngày lịch khách sạn. Thời điểm có cả ngày lẫn giờ, đề xuất dùng `datetime2(0)` theo giờ khách sạn (Asia/Ho_Chi_Minh). Ví dụ, hẹn `01:00` hôm sau phải dùng ngày hôm sau. Kỳ ở dùng khoảng nửa mở `[từ ngày, đến ngày)`.
- Các FK nhân viên dùng `NHAN_VIEN.ma_nhan_vien`. FK yêu cầu đổi dùng `YEU_CAU_THAY_DOI.ma_yeu_cau_doi`. Nhóm xác nhận kiểu khóa và độ dài mã trạng thái trước khi viết DDL.

## 1. `LUOT_LUU_TRU`

`LUOT_LUU_TRU(ma_luot, ma_khach)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_luot` | |
| FK | `ma_khach` | `KHACH_HANG.ma_khach` · TV1 |

- Một lượt thuộc đúng một khách. Một khách có thể có nhiều lượt. Khi mở lượt, tạo đơn đầu tiên cùng giao dịch. Sau đó một lượt có thể chứa nhiều đơn, kể cả các đơn trùng ngày hoặc đã hủy. Các trạng thái của từng đơn xử lý riêng.
- Ngày đầu và cuối của lượt được tính với `MIN(ngay_den)` và `MAX(ngay_di)` từ các đơn, nếu cần hiển thị khoảng đăng ký. Báo cáo kỳ ở thực tế lấy các chặng đã sử dụng. Hai giá trị tổng hợp này không lưu thành cột. Đơn xác định khách qua `ma_luot`.
- Khóa duy nhất ngoài PK chưa đề xuất.

## 2. `DON_DAT_PHONG`

`DON_DAT_PHONG(ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien?, thoi_diem_dong?, ly_do_dong?, ma_nv_dong?)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_don` | |
| UK dùng làm đích FK ghép | `(ma_luot, ma_don)` | `PHAN_HOI` dùng cặp này để buộc đơn thuộc đúng lượt. |
| FK | `ma_luot` | `LUOT_LUU_TRU.ma_luot` |
| FK | `ma_hang` | `HANG_PHONG.ma_hang` · TV5 |
| FK | `ma_phong_du_kien?` | `PHONG.ma_phong` · TV5 |
| FK | `ma_nv_dong?` | `NHAN_VIEN.ma_nhan_vien` · TV5 |

- `ngay_den`, `ngay_di` là kỳ của đơn, ban đầu do khách yêu cầu và trở thành kỳ đã xác nhận khi đặt thành công. `CHECK (ngay_den < ngay_di)`. Mốc nhận phòng đã thông báo để xét đổi hoặc hủy nằm trên `XAC_NHAN_DON`. Giờ nhận thực tế nằm trên chặng.
- Trạng thái đề xuất gồm `CHO_XEP`, `CHO_KHACH_XAC_NHAN`, `CHO_LE_TAN_XAC_NHAN`, `DA_XAC_NHAN`, `DANG_O`, `DA_TRA`, `DA_HUY`, `NO_SHOW`. `DA_XAC_NHAN` phải có phòng dự kiến và bản xác nhận. Đơn đã đóng cần thời điểm và lý do đóng. `ma_nv_dong` ghi người thực hiện nếu do nhân viên thao tác. Nhóm cần đối chiếu cách audit trường hợp khách tự hủy với TV1 và TV5.
- Hết hạn giữ đưa **đơn** về `CHO_XEP`, bỏ phòng dự kiến nếu đang ghi từ lượt giữ đó và lưu `HET_HAN_GIU` trên lượt giữ. Nếu khách thực sự hủy đơn, chuyển đơn sang `DA_HUY` và lưu `ly_do_dong = KHACH_HUY_DAT_PHONG`.
- Quan hệ `xep_du_kien` dùng chính FK `ma_phong_du_kien`. Một đơn có `0..1` phòng dự kiến. Một phòng có `0..n` đơn từng được xếp. Cả `ma_luot` và `ma_phong_du_kien` có thể lặp. Sau check-in, phòng đang ở và lịch chặn lấy từ chặng.
- TV5 lưu lịch sử trước và sau khi đổi kỳ, hạng hoặc phòng dự kiến theo mã phương án đã áp dụng.

## 3. `LUOT_GIU_PHONG`

`LUOT_GIU_PHONG(ma_giu, ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, luc_het_han, hinh_thuc_tinh_gia, ma_goi?, don_gia_dem_da_bao?, tong_gia_da_bao, muc_coc_da_bao, luc_khach_dong_y?, luc_ket_thuc?, ly_do_ket_thuc?)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_giu` | |
| FK | `ma_don` | `DON_DAT_PHONG.ma_don` |
| FK | `ma_phong` | `PHONG.ma_phong` · TV5 |
| FK | `ma_le_tan` | `NHAN_VIEN.ma_nhan_vien` · TV5 |
| FK | `ma_goi?` | `GOI_LUU_TRU.ma_goi` · TV5, phiên bản có trong báo giá. |

- Một đơn có `0..n` lượt giữ theo thời gian. Mỗi lượt giữ có đúng một phòng và một kỳ riêng để tra lại khi kỳ trên đơn thay đổi. Để giữ hoặc thay lượt giữ, khóa theo `ma_don` trước, sau đó khóa các `ma_phong` liên quan theo thứ tự mã cố định. Sau khi có đủ khóa, lấy mốc giờ hiện tại và đọc lại trạng thái đơn, lượt giữ còn hạn của đơn và lịch chặn phòng. Nếu đơn đã có lượt còn hiệu lực, từ chối tạo lượt thứ hai. Luồng thay lượt giữ phải kết thúc lượt cũ và ghi lượt mới trong cùng giao dịch.
- `CHECK` kỳ giữ có ít nhất một đêm, giá và mức cọc đã báo không âm, mức cọc không lớn hơn tổng giá đã báo. `luc_het_han = luc_giu + 30 phút`. Nếu có `luc_khach_dong_y`, mốc này thuộc khoảng giữ và không muộn hơn thời điểm kết thúc nếu hai thao tác được ghi cùng giây. `luc_ket_thuc` và `ly_do_ket_thuc` ghi cùng nhau. Với `HET_HAN_GIU`, `luc_ket_thuc = luc_het_han`. Với lý do kết thúc trước hạn, `luc_giu <= luc_ket_thuc < luc_het_han`. Dùng `XAC_NHAN_DAT` cho lượt giữ đã chuyển thành đặt chính thức.
- Khi xác nhận đặt, kiểm tra lại lượt giữ còn hiệu lực, khả dụng của phòng, xác nhận của khách và cọc đạt mức đã báo. Ghi lịch đặt và đánh dấu đúng lượt giữ `XAC_NHAN_DAT` trong cùng giao dịch. Dùng chỉ mục duy nhất có lọc theo `ma_don` cho các lượt có lý do `XAC_NHAN_DAT`, để một đơn có tối đa một lượt giữ dùng cho lần xác nhận đặt ban đầu.
- Khi xác nhận, ghi `XAC_NHAN_DON` từ đúng lượt giữ `XAC_NHAN_DAT` trong cùng giao dịch. TV4 đối chiếu giá và mức cọc đã chốt từ bản xác nhận, rồi tra cọc thực nhận từ `KHOAN_COC` của đúng đơn. Nếu cọc đến sau hạn, kiểm tra lại theo BR28. Khi giữ lại được phòng, tạo lượt giữ mới và xác nhận dựa trên lượt mới. Lượt cũ vẫn hết hạn.
- Lượt giữ chặn lịch khi `luc_giu <= hiện_tại < luc_het_han` và chưa kết thúc. Khách đồng ý vẫn giữ nguyên hạn. Hàng chờ lễ tân đánh giá lượt còn hiệu lực theo cùng điều kiện với view, kể cả khi trạng thái lưu trên đơn chưa kịp cập nhật.
- Nếu đơn đang `CHO_KHACH_XAC_NHAN` hoặc `CHO_LE_TAN_XAC_NHAN` mà lượt giữ đã hết hạn và chưa có lượt mới, hàng chờ hiển thị `CHO_XEP` kèm lý do `HET_HAN_GIU` ngay tại mốc hết hạn. Khi xử lý hết hạn hoặc xếp lại, giao dịch kiểm tra đơn vẫn đang chờ và chưa có lượt giữ mới, ghi lý do trên lượt cũ và cập nhật đơn về `CHO_XEP` trước khi xếp lại.

## 4. `CHANG_LUU_TRU`

`CHANG_LUU_TRU(ma_chang, ma_don, ma_phong, tu_dem, den_dem, hinh_thuc_tinh_gia, don_gia_ap_dung?, trang_thai, gio_vao_thuc_te, gio_ra_thuc_te?, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong?)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_chang` | |
| FK | `ma_don` | `DON_DAT_PHONG.ma_don` |
| FK | `ma_phong` | `PHONG.ma_phong` · TV5 |
| FK | `ma_nv_mo`, `ma_nv_dong?` | Mỗi cột trỏ đến `NHAN_VIEN.ma_nhan_vien` · TV5 |

- Một đơn có `0..n` chặng. Mỗi chặng có đúng một đơn. `ma_phong` là phòng lúc mở chặng. Phòng hiện tại lấy theo bàn giao gần nhất của chặng nếu có. Đề xuất chỉ mục duy nhất có lọc trên `ma_don` cho các dòng `DANG_SU_DUNG`. Chỉ duyệt gia hạn và tạo chặng gia hạn tại thời điểm bắt đầu kỳ mới, sau khi kiểm tra khả dụng.
- Áp dụng `GIA_HAN` cho đơn theo đêm. Khách đang ở theo gói muốn ở thêm theo đêm hoặc mua tiếp gói thì kiểm tra khả dụng và đặt một `LUOT_LUU_TRU` mới cho cùng khách, với `DON_DAT_PHONG` và `XAC_NHAN_DON` riêng. Khi nhận phòng cho kỳ mới, mở chặng đầu của đơn mới. Kỳ gói cũ vẫn được xử lý theo cam kết của đơn cũ.
- `tu_dem`, `den_dem` là khoảng đêm phân cho chặng. `gio_vao_thuc_te`, `gio_ra_thuc_te` là mốc sử dụng hoặc bàn giao tính tiền thực tế. `CHECK (tu_dem <= den_dem)`. Khoảng rỗng loại khỏi lịch đêm, ví dụ chặng cũ khi chuyển trước đêm đầu. Chặng gia hạn lúc được duyệt phải có ít nhất một đêm.
- Trạng thái gồm `DANG_SU_DUNG` và `DA_KET_THUC`. Chặng đang sử dụng chưa có giờ ra và người đóng. Chặng kết thúc có người đóng và giờ ra từ giờ vào trở đi. Khi mở chặng, ghi người mở, giờ vào và hình thức `TRUC_TIEP`, `TU_XA`, `CHUYEN_PHONG` hoặc `GIA_HAN`. `CHECK` cần kiểm tra `IS NULL` hoặc `IS NOT NULL` tường minh trong các điều kiện này.
- Chặng đầu theo đêm lấy `XAC_NHAN_DON.don_gia_dem_chot`. Khi chuyển phòng trong kỳ đã chốt, chặng đích theo đêm giữ đơn giá của kỳ đó, kể cả khi chuyển do sự cố theo BR29. Chặng gia hạn lấy giá đã thống nhất tại mốc duyệt gia hạn.
- Chặng `THEO_DEM` lưu `don_gia_ap_dung >= 0`, kể cả khi chưa có đêm phải tính tiền. Chặng `THEO_GOI` để cột này `NULL`. Tiền phòng tính theo số đêm được phân cho chặng nhân đơn giá đã chốt.
- `HOA_DON_PHONG.ma_chang` do TV4 quản lý, là FK `NOT NULL` đến `CHANG_LUU_TRU.ma_chang` và phải `UNIQUE`. Một chặng có `0..1` hóa đơn phòng. Các khoản phí của TV3 tham chiếu chặng sử dụng, nên khoản đã ghi ở A vẫn thuộc chặng A sau khi sang C.

### Bàn giao phòng trong `VAN_HANH_PHONG`

- TV2 ghi phiếu `BAN_GIAO` theo cấu trúc chung của [TV3](tv3-luoc-do-quan-he.md). `ma_chang` và `ma_phong` chỉ chặng và phòng đang dùng trước bàn giao. Khi `CHUYEN_PHONG`, ghi phòng đích khác phòng nguồn, chặng đích và ngày bắt đầu dùng phòng đích trên lịch đêm. Chuyển trong kỳ gói giữ `ma_chang_dich = ma_chang`. Chuyển theo đêm tạo chặng đích khác chặng cũ. Khi `TRA_PHONG`, để trống phòng đích, chặng đích và ngày đổi lịch. Gia hạn cùng phòng không tạo phiếu bàn giao hoặc dọn tại mốc gia hạn.
- Giao dịch kiểm tra phòng nguồn đúng phòng đang dùng, chặng đích thuộc cùng đơn và các mốc tiếp nối hợp lệ. Tạo phiếu `DON` trỏ đến phiếu bàn giao trong cùng giao dịch. Nếu có sự cố, lập hoặc dẫn chiếu phiếu `SU_CO_PHONG` riêng của phòng nguồn. Tra phòng thực tế qua phòng đầu chặng và các phiếu bàn giao theo thời điểm, dùng `lan_ban_giao` xác định thứ tự nếu cùng giây.

### Giá và chính sách cố định theo lần xác nhận

`XAC_NHAN_DON(ma_xac_nhan, ma_don, lan_xac_nhan, ma_giu?, ma_phuong_an?, luc_xac_nhan, ma_nv_xac_nhan, gio_check_in_thong_bao, hinh_thuc_tinh_gia, ma_goi?, don_gia_dem_chot?, tong_gia_chot, muc_coc_chot, loai_ky_ap_dung, ty_le_coc_ap_dung, moc_hoan_du_gio, moc_hoan_mot_phan_gio, ty_le_hoan_tu_moc_du, ty_le_hoan_tu_moc_mot_phan, ty_le_hoan_duoi_moc, ty_le_hoan_loi_khach_san)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_xac_nhan` | |
| UK | `(ma_don, lan_xac_nhan)` | Phiên bản tăng theo từng đơn. |
| UK có lọc | `ma_giu`, `ma_phuong_an` | Mỗi nguồn có giá trị dùng tối đa một lần. |
| FK | `ma_don` | `DON_DAT_PHONG.ma_don` |
| FK | `ma_giu?` | `LUOT_GIU_PHONG.ma_giu` |
| FK | `ma_phuong_an?` | `PHUONG_AN_DOI_PHONG.ma_phuong_an` |
| FK | `ma_goi?` | `GOI_LUU_TRU.ma_goi` · TV5, phiên bản khách đã đồng ý. |
| FK | `ma_nv_xac_nhan` | `NHAN_VIEN.ma_nhan_vien` |

- TV2 ghi bản xác nhận trong cùng giao dịch với xác nhận đặt. Mỗi bản có đúng một nguồn cùng đơn: lượt giữ dùng lúc đặt ban đầu hoặc phương án đã được áp dụng trước check-in. `luc_xac_nhan` là thời điểm lễ tân xác nhận đặt hoặc áp dụng thành công phương án. `gio_check_in_thong_bao` lưu mốc khách đã được báo, dùng để tính thời gian còn lại khi hủy.
- Xác nhận `THEO_GOI` lưu đúng phiên bản gói đã báo ở lượt giữ hoặc phương án đã áp dụng, cùng giá đã chốt. Xác nhận `THEO_DEM` để `ma_goi` trống. Với chặng `THEO_GOI`, tra các bản xác nhận của cùng `ma_don` có `luc_xac_nhan <= gio_vao_thuc_te` của chặng, rồi lấy bản có `lan_xac_nhan` lớn nhất. Bản đó phải có hình thức `THEO_GOI` và có `ma_goi`. Dùng cùng bản xác nhận để tính quyền lợi dịch vụ và lập dòng `TIEN_GOI`. Bàn giao phòng trong kỳ gói giữ nguyên chặng và mốc tra bản xác nhận.
- Lưu trực tiếp loại kỳ `THUONG` hoặc `LE`, giá, mức cọc và các tham số hoàn trên phiên bản đã chốt. `CHECK` giá và mức cọc không âm, mức cọc không vượt tổng giá, `moc_hoan_du_gio >= moc_hoan_mot_phan_gio >= 0` (hai phép so sánh) và tỷ lệ từ 0 đến 100. Ngày thường dùng mốc 48 và 24 giờ với tỷ lệ 100/50/0. Khách tự hủy kỳ lễ áp dụng tỷ lệ 0 ở cả ba mức. Nếu khách sạn không giao được và không có phương án được chấp nhận theo BR29, tỷ lệ hoàn là 100. Khi xác nhận theo đêm, kiểm tra số đêm của kỳ đã được xác nhận nhân `don_gia_dem_chot` bằng `tong_gia_chot`.
- Phiên bản đã ghi giữ nguyên. Khi đổi trước check-in thành công, tạo phiên bản mới với giờ nhận và báo giá đã được khách đồng ý. Giữ chính sách lễ/cọc/hoàn đã cam kết của đơn theo BR38, kể cả khi TV5 sửa lịch lễ. Đổi trong kỳ gói ghi bàn giao và giữ bản xác nhận của kỳ gói. TV1 và TV4 dùng phiên bản mới nhất đã có hiệu lực tại lúc hủy hoặc đối soát; kết quả xử lý cọc ghi mã bản xác nhận đã dùng.

## 5. `LICH_SU_LIEN_HE`

`LICH_SU_LIEN_HE(ma_lien_he, ma_don, ma_le_tan, thoi_diem_lien_he, kenh_lien_he, ket_qua, ma_phuong_an?, gio_hen_den?, ghi_chu?)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_lien_he` | |
| FK | `ma_don` | `DON_DAT_PHONG.ma_don` |
| FK | `ma_le_tan` | `NHAN_VIEN.ma_nhan_vien` · TV5 |
| FK | `ma_phuong_an?` | `PHUONG_AN_DOI_PHONG.ma_phuong_an` |

- Một đơn có `0..n` lần liên hệ. Mỗi lần liên hệ thuộc đúng một đơn và một lễ tân. Nếu lần liên hệ có mã phương án, giao dịch kiểm tra phương án thuộc cùng đơn. FK có thể trống với lần liên hệ về việc đến muộn hoặc nhận phòng. Khóa duy nhất ngoài PK chưa đề xuất.
- Một phương án có `0..n` lần liên hệ. Ví dụ, lần đầu không gọi được khách và lần sau khách đồng ý phòng C đều tham chiếu mã phương án C. Phương án C ghi `DONG_Y` tại mốc khách đồng ý.
- Lưu ngày giờ, kênh, người thực hiện và kết quả để tra cứu theo đơn, xử lý no-show và xác định khách phản hồi phương án nào. Ảnh chụp hoặc nhật ký cuộc gọi có thể lưu riêng làm minh chứng bổ sung nếu cần. Bảng này chỉ cần thông tin nghiệp vụ của lần liên hệ.
- Ghi kết quả như không liên lạc được, khách hẹn đến, khách đồng ý nhận từ xa hoặc liên hệ về phương án đổi. Khi kết quả là khách hẹn đến, `gio_hen_den` bắt buộc và có cả ngày lẫn giờ. Kết quả đồng ý với phòng hoặc giá cụ thể được lưu trên phương án tương ứng.
- BR26 dùng giờ nhận chuẩn của ngày đến để tính hai mốc. Sau 6 giờ mà vẫn không liên lạc được thì ghi no-show. Khi khách báo đến muộn, giờ hẹn hợp lệ trong giới hạn 12 giờ. Nếu giờ chuẩn là 14:00 ngày 03/11, giờ hẹn 01:00 ngày 04/11 hợp lệ và hạn cuối là 02:00 ngày 04/11. Đơn đã check-in từ xa được xử lý như đang ở theo BR27.

## 6. `PHUONG_AN_DOI_PHONG`

`PHUONG_AN_DOI_PHONG(ma_phuong_an, ma_don, ma_yeu_cau_doi?, ma_su_co?, ma_phong_de_xuat, tu_ngay_de_xuat, den_ngay_de_xuat, hinh_thuc_tinh_gia, ma_goi_de_xuat?, don_gia_dem_de_xuat?, tong_gia_de_xuat, ma_nv_de_xuat, luc_de_xuat, ket_qua_phan_hoi?, luc_phan_hoi?, ket_qua_ap_dung?, luc_xu_ly?, ma_nv_xu_ly?, ly_do_khong_ap_dung?)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_phuong_an` | |
| FK | `ma_don` | `DON_DAT_PHONG.ma_don` |
| FK | `ma_yeu_cau_doi?` | `YEU_CAU_THAY_DOI.ma_yeu_cau_doi` · TV1 |
| FK | `ma_su_co?` | `SU_CO_PHONG.ma_su_co` · TV3 |
| FK | `ma_phong_de_xuat` | `PHONG.ma_phong` · TV5 |
| FK | `ma_goi_de_xuat?` | `GOI_LUU_TRU.ma_goi` · TV5, phiên bản trong phương án báo cho khách. |
| FK | `ma_nv_de_xuat`, `ma_nv_xu_ly?` | Mỗi cột trỏ đến `NHAN_VIEN.ma_nhan_vien` · TV5 |

- Một đơn có thể có nhiều phương án. Một yêu cầu thay đổi có thể có nhiều phương án. FK yêu cầu có thể trống khi lễ tân đề xuất thay phòng vì sự cố. Nếu gắn sự cố, kiểm tra phòng và kỳ liên quan. Nếu có yêu cầu, giao dịch kiểm tra yêu cầu thuộc cùng đơn với phương án. Khóa duy nhất ngoài PK chưa đề xuất.
- Mỗi phương án lưu nội dung đã báo. Hạng đề xuất tra qua `PHONG.ma_hang`. Khi áp dụng, kiểm tra lại phòng còn phù hợp, kể cả khi hạng đã đổi lúc phòng trống. Nếu phòng, hạng hoặc điều kiện báo giá thay đổi, tạo lại phương án và lấy phản hồi của khách trước khi áp dụng. `ket_qua_phan_hoi` gồm `DONG_Y` hoặc `TU_CHOI`, để trống khi chưa phản hồi. Khi khách phản hồi qua lễ tân, ghi lần liên hệ tham chiếu phương án và cập nhật kết quả phản hồi của phương án trong cùng giao dịch. `ket_qua_ap_dung` gồm `DA_AP_DUNG` hoặc `KHONG_AP_DUNG`, với người và thời điểm xử lý. Nếu không áp dụng, ghi lý do. Chỉ được áp dụng phương án khách đã đồng ý.
- `CHECK` khoảng đề xuất có ít nhất một đêm, giá không âm, kết quả và thời điểm tương ứng có cùng nhau và các mốc theo đúng thứ tự. Một lần áp dụng thành công ghi trong cùng giao dịch với thay đổi lịch, cùng mã phương án trong nhật ký TV5. Ca C hết chỗ giữ phản hồi `DONG_Y` trên C và ghi `KHONG_AP_DUNG` vì hết chỗ. D có mã khác và kết quả phản hồi còn trống.

## Đơn giá phòng đã chốt

- Theo BR40, đếm đêm lễ và đêm thường trong kỳ `[ngày đến, ngày đi)`. Chọn giá lễ nếu đêm lễ nhiều hơn, giá thường nếu đêm thường nhiều hơn. Nếu bằng nhau, lấy giá lễ và thông báo dịch vụ tặng. Tra mức giá của hạng và loại đã chọn theo ngày bắt đầu kỳ báo giá. Áp dụng một mức cho toàn kỳ.
- Với `THEO_DEM`, lượt giữ, phương án và bản xác nhận phải có đơn giá đêm tương ứng, không âm. Mã gói để trống. Tổng giá phòng báo hoặc chốt bằng số đêm nhân đơn giá. Khi mở chặng, ghi đơn giá đã thỏa thuận theo nguồn ở mục 4. Kiểm tra mỗi đêm dùng thực tế thuộc đúng một chặng tính tiền khi chuyển phòng hoặc trả sớm. Ví dụ 3 đêm giá 600.000đ/đêm thì tiền phòng là 1.800.000đ và phí dịch vụ phát sinh tính riêng.
- Với `THEO_GOI`, lượt giữ, phương án và bản xác nhận có mã phiên bản gói. Các cột đơn giá đêm để trống. Khi bán gói, kiểm tra hạng và số đêm cố định nếu có. Khi đổi phòng theo BR29 hoặc BR37, giữ quyền lợi gói đã mua. Gói trả trước giữ nguyên giá khi trả sớm theo BR31.
- Trước khi xác nhận lần đầu, kiểm tra lại giá và lịch lễ. Nếu báo giá còn chờ bị ảnh hưởng, báo lại và lấy phản hồi trước khi ghi bản xác nhận. Giữ thông tin giá và điều kiện đã chốt theo BR38.

## Nguồn cho view `LICH_PHONG`

| Nguồn | Dòng có hiệu lực | Khoảng đêm |
|---|---|---|
| `LUOT_GIU_PHONG` | Còn trong hạn và chưa kết thúc | `[ngay_den_giu, ngay_di_giu)` |
| `DON_DAT_PHONG` | `DA_XAC_NHAN` và chưa check-in | `[ngay_den, ngay_di)` ở `ma_phong_du_kien` |
| Lưu trú sau check-in | Lấy chặng `DANG_SU_DUNG`. Nếu chặng có bàn giao cùng chặng, lấy phòng mới và `ngay_doi_lich` từ `lan_ban_giao` lớn nhất. Nếu chưa có, lấy `CHANG_LUU_TRU.ma_phong` và `tu_dem`. Chặng mới do gia hạn có hiệu lực sau giao dịch mở chặng. | Từ ngày bắt đầu của phòng hiện tại đến `den_dem`, loại khoảng rỗng. Đêm ngày chuyển thuộc phòng mới. |
| `VAN_HANH_PHONG` loại `BT` | `trang_thai = CHAN_LICH` | `[tu_ngay, den_ngay)` của phiếu |

Sau check-in, dùng nguồn lưu trú tương ứng ở trên. Giữ chặng đã kết thúc để đối chiếu hóa đơn. Điều kiện trùng lịch là `bat_dau_cu < ket_thuc_moi AND bat_dau_moi < ket_thuc_cu`. Khi giao phòng, kiểm tra thêm tình trạng đang sử dụng, việc dọn và bảo trì thực tế với TV3.

Các thao tác đổi trạng thái đơn hoặc lịch có liên quan dùng cùng thứ tự khóa: đơn trước, phòng sau. Khóa độc quyền giữ tới khi giao dịch hoàn tất. Giao dịch bảo trì chỉ khóa theo phòng, ghi chặn nếu đủ điều kiện theo TV3 và trả danh sách đơn bị ảnh hưởng. Xử lý các đơn trong giao dịch sau, theo thứ tự khóa chung.

## Giao dịch và tình huống đối chiếu

| Quy tắc liên hàng | Dữ liệu thay đổi và kết quả cần đối chiếu |
|---|---|
| Giữ, xác nhận và đổi trước check-in · BR02–04, BR11, BR20, BR24–29 | Dùng thứ tự khóa đơn rồi phòng và kiểm tra lại trước khi ghi. Khi đổi trước check-in, kiểm tra phản hồi đúng phương án, chính sách và cọc. Lịch cũ được thay bằng lịch mới khi giao dịch hoàn tất. Hai đơn tranh cùng phòng và cùng kỳ chỉ một lượt giữ thành công. Hai lễ tân giữ A và B cho cùng một đơn cũng chỉ một lượt thành công. |
| Hết hạn và cọc đến muộn · BR02, BR21–22, BR28 | Lượt 1 hết hạn đúng 10:30 và thôi chặn phòng. Đơn về `CHO_XEP`, lý do của lượt 1 là `HET_HAN_GIU`. Khi cọc đến muộn và phòng vẫn khả dụng, lễ tân tạo lượt 2. Nếu lượt 2 được dùng để xác nhận, `XAC_NHAN_DON.ma_giu` trỏ đến lượt 2. |
| Hủy hoặc no-show · BR18, BR24–29, BR34 | Kiểm tra đơn chưa check-in, điều kiện hủy hoặc hạn no-show và kết quả liên hệ. Cập nhật trạng thái đóng, giải phóng lịch của đúng đơn và phối hợp xử lý cọc theo chính sách. Đơn cùng lượt tiếp tục theo lịch riêng. |
| Check-in và chuyển phòng · BR05–10, BR27, BR35, BR37 | Check-in mở chặng đầu. Khi chuyển A sang C ngày 05/11 của kỳ 03–07/11, khóa theo thứ tự đã chốt và kiểm tra C sẵn sàng, trống phần còn lại. A hết chặn từ đêm 05, C chặn cho `[05/11, 07/11)`. Theo đêm thì đóng chặng và hóa đơn A, mở chặng và hóa đơn C. Theo gói thì lưu bàn giao và giữ nguyên chặng tính tiền, hóa đơn gói. Giữ nguyên đơn và cọc, giao dọn A trong cùng giao dịch. Hoàn tác nếu một bước lỗi. |
| Gia hạn theo đêm · BR06, BR30 | Khách đặt theo đêm đang ở A từ 03/11 đến 05/11 và muốn ở tiếp đến 07/11. Đến mốc 05/11, kiểm tra phòng A còn trống cho `[05/11, 07/11)`. Nếu đủ điều kiện, trong cùng giao dịch duyệt gia hạn, chốt chi phí và hóa đơn kỳ cũ, đóng chặng cũ, mở chặng mới và hóa đơn nháp mới. Giữ nguyên đơn và cọc, không thu cọc mới hoặc giao dọn khi khách ở tiếp cùng phòng. Nếu xung đột hoặc một bước lỗi, giữ kỳ đã cam kết. |
| Đặt tiếp sau kỳ gói · BR30 | Khách mua gói ở A từ 03/11 đến 05/11 và muốn ở tiếp đến 07/11. Kiểm tra lịch cho kỳ tiếp theo và đặt lượt mới, kể cả khi khách chọn lại phòng A hoặc mua cùng loại gói. Kỳ 05/11–07/11 có đơn và xác nhận riêng. |
| Check-out hoặc trả sớm · BR31–32 | Chốt phí, thanh toán và kiểm tra lại công nợ của đúng đơn bằng 0. Khi hoàn tất, ghi giờ ra và đóng chặng cuối, ghi phiếu `BAN_GIAO` với `loai_ban_giao = TRA_PHONG` cho phòng đang sử dụng, giải phóng đêm chưa dùng và giao dọn phòng đó. Nếu đơn A hết nợ, A có thể trả dù B cùng lượt còn nợ. |

Khi review, TV1 đối chiếu `KHACH_HANG`, `YEU_CAU_THAY_DOI` và nguồn đọc `LICH_PHONG`. TV3 đối chiếu chặng, sự cố, bảo trì và việc dọn. TV4 đối chiếu FK hóa đơn, giá đã chốt, cọc và cách kiểm tra công nợ. TV5 đối chiếu khóa phòng, hạng, nhân viên và nhật ký. Ghi việc dùng AI hỗ trợ tổng hợp bản dự thảo và rà quy tắc vào phụ lục báo cáo.
