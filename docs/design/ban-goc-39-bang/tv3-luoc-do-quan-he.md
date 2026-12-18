# Lược đồ quan hệ TV3 · Vận hành khách sạn

Bản dự thảo cho UC10–13 và các điểm giao về phòng, chặng, sự cố và phí. Căn cứ gồm [đặc tả](../../requirements.md), [phân công](../../../CONTRIBUTING.md) và [lược đồ TV2](tv2-luoc-do-quan-he.md).

## Quy ước

Các bảng dưới đây do TV3 chủ trì. `?` cho phép `NULL`. Cột còn lại là `NOT NULL`. Mọi FK dùng `ON DELETE NO ACTION` và `ON UPDATE NO ACTION`. Thời điểm dùng `datetime2(0)` theo giờ khách sạn, ngày lịch dùng `date`, số tiền là VND. Các mã nhân viên theo vai trò cùng tham chiếu `NHAN_VIEN.ma_nhan_vien` của TV5.

## 1. Phiếu vận hành và sự cố phòng

| Lược đồ | PK / UK | FK |
|---|---|---|
| `VAN_HANH_PHONG(ma_phieu_vh, loai_phieu, ma_phong?, ma_phong_dich?, ma_chang?, ma_chang_dich?, ma_su_co?, ma_phieu_ban_giao?, ma_nv_lap, luc_lap, loai_ban_giao?, lan_ban_giao?, luc_ban_giao?, ngay_doi_lich?, loai_chan?, tu_ngay?, den_ngay?, trang_thai?, ma_nv_phu_trach?, ma_nv_hoan_tat?, luc_hoan_tat?, ghi_chu?)` | PK `ma_phieu_vh`. UK có lọc `(ma_chang, lan_ban_giao)` khi `loai_phieu = BAN_GIAO`. UK có lọc `ma_phieu_ban_giao?`. | `ma_phong?`, `ma_phong_dich?` → `PHONG.ma_phong`. `ma_chang?`, `ma_chang_dich?` → `CHANG_LUU_TRU.ma_chang`. `ma_su_co?` → `SU_CO_PHONG.ma_su_co`. `ma_phieu_ban_giao?` → `VAN_HANH_PHONG.ma_phieu_vh`. `ma_nv_lap`, `ma_nv_phu_trach?`, `ma_nv_hoan_tat?` → `NHAN_VIEN.ma_nhan_vien`. |
| `SU_CO_PHONG(ma_su_co, ma_phong, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, mo_ta, trang_thai)` | PK `ma_su_co` | `ma_phong` → `PHONG.ma_phong`. `ma_nv_ghi_nhan` → `NHAN_VIEN.ma_nhan_vien`. |

| Loại phiếu | Cột và quy tắc |
|---|---|
| `BAN_GIAO` | TV2 ghi phòng nguồn `ma_phong`, chặng nguồn `ma_chang`, loại bàn giao, số lần trong chặng và giờ bàn giao. Nếu chuyển phòng thì có phòng đích, chặng đích và ngày đổi lịch. Nếu trả phòng thì để trống ba cột đích. `ma_su_co` có thể dẫn đến phiếu sự cố của phòng nguồn. Các cột dành cho dọn và bảo trì để trống. |
| `DON` | `ma_phieu_ban_giao` bắt buộc và trỏ đúng phiếu `BAN_GIAO`. Suy ra phòng cần dọn từ phòng nguồn trên phiếu đó. Ghi trạng thái `CHO_DON`, `DANG_DON` hoặc `DA_DON`, có thể phân công người phụ trách. `DA_DON` bắt buộc có người và giờ hoàn tất từ lúc lập phiếu trở đi. Các cột phòng, chặng, sự cố, bàn giao và bảo trì để trống, trừ FK đến phiếu bàn giao. |
| `BT` | Có phòng, khoảng `[tu_ngay, den_ngay)`, lý do trong `ghi_chu`, loại chặn `THONG_THUONG` hoặc `KHAN_CAP` và trạng thái `CHAN_LICH`, `DA_KET_THUC` hoặc `DA_HUY`. Có thể gắn sự cố cùng phòng. Chặn khẩn cấp bắt buộc gắn sự cố. Khoảng ngày có độ dài dương. Khi gỡ chặn hoặc hủy, giữ người và thời điểm kết thúc. Các cột chặng, phòng đích, bàn giao và phân công dọn để trống. |

- Tạo đúng một phiếu dọn khi khách rời phòng do chuyển hoặc trả. Tạo cùng giao dịch với phiếu bàn giao, dùng khóa duy nhất trên `ma_phieu_ban_giao` để chống tạo lặp. Phòng chỉ được giao khi đã dọn xong, không có khách sử dụng và không còn phiếu bảo trì đang chặn tại thời điểm giao.
- Bảo trì thường dùng cùng khóa phòng với luồng giữ và đặt. Nếu lịch xung đột, trả danh sách bị ảnh hưởng. Chặn khẩn cấp được ghi khi đủ điều kiện BR11. Sau đó báo lễ tân để xử lý các đơn bị ảnh hưởng trong giao dịch riêng.

## 2. Danh mục và chứng từ kho

| Lược đồ | PK / UK | FK |
|---|---|---|
| `VAT_TU(ma_vat_tu, ten_vat_tu, don_vi_tinh, co_tinh_phi, gia_ban_hien_hanh?, so_luong_ton, trang_thai)` | PK `ma_vat_tu` | |
| `DICH_VU(ma_dich_vu, ten_dich_vu, don_vi_tinh, co_tinh_phi, gia_hien_hanh?, trang_thai)` | PK `ma_dich_vu` | |
| `CHUNG_TU_KHO(ma_chung_tu, loai_chung_tu, ly_do, ma_nv_lap, luc_lap, trang_thai, luc_ghi_so?)` | PK `ma_chung_tu` | `ma_nv_lap` → `NHAN_VIEN.ma_nhan_vien`. |
| `CHI_TIET_CHUNG_TU_KHO(ma_dong_kho, ma_chung_tu, ma_vat_tu, so_luong)` | PK `ma_dong_kho` | `ma_chung_tu` → `CHUNG_TU_KHO.ma_chung_tu`. `ma_vat_tu` → `VAT_TU.ma_vat_tu`. |

- Một chứng từ ghi sổ có `1..n` dòng. Mỗi dòng thuộc đúng một chứng từ và một vật tư. Một vật tư có `0..n` dòng kho. `loai_chung_tu` là `NHAP` hoặc `XUAT`. `CHECK (so_luong > 0)` và `CHECK (so_luong_ton >= 0)`. Mặt hàng hoặc dịch vụ có tính phí cần giá hiện hành không âm. Chứng từ `DA_GHI_SO` phải có `luc_ghi_so`.
- `so_luong_ton` là số dư của kho khách sạn. Đề xuất khởi tạo tồn bằng chứng từ nhập và cập nhật tồn cùng giao dịch ghi sổ. Cộng gộp các dòng xuất theo vật tư khi kiểm tra số dư. Nếu số tồn không đủ, hoàn tác cả chứng từ. Chứng từ đã ghi sổ giữ nguyên để đối chiếu lịch sử nhập xuất.
- TV3 chủ trì cấu trúc hai danh mục. TV5 dùng quyền quản lý danh mục theo UC17 và có thể tổng hợp báo cáo từ hai nguồn. Nếu tên `VAT_TU_DICH_VU` được dùng cho báo cáo, đó là view có cột loại nguồn.

## 3. `PHAT_SINH_CHANG`

`PHAT_SINH_CHANG(ma_phat_sinh, ma_chang, ma_dich_vu?, ma_dong_kho?, so_luong, don_gia_ap_dung, thuoc_goi, tinh_phi, thoi_diem_su_dung, ma_nv_ghi_nhan, trang_thai, luc_xac_nhan?)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_phat_sinh` | |
| FK | `ma_chang` | `CHANG_LUU_TRU.ma_chang` · TV2 |
| FK | `ma_dich_vu?` | `DICH_VU.ma_dich_vu` |
| FK | `ma_dong_kho?` | `CHI_TIET_CHUNG_TU_KHO.ma_dong_kho` |
| FK | `ma_nv_ghi_nhan` | `NHAN_VIEN.ma_nhan_vien` · TV5 |
| UK có lọc | `ma_dong_kho` | Áp dụng cho dòng có mã. Một dòng xuất bán thuộc tối đa một phát sinh phí. |

- Một chặng có `0..n` phát sinh. Mỗi phát sinh thuộc đúng một chặng và có đúng một nguồn. `CHECK` yêu cầu có `ma_dich_vu` hoặc `ma_dong_kho` theo hai trường hợp loại trừ. Với nguồn kho, vật tư được xác định qua dòng xuất. Một lần bán có thể có nhiều dòng nếu khách dùng nhiều món.
- `CHECK (so_luong > 0)` và `CHECK (don_gia_ap_dung >= 0)`. Dòng `DA_XAC_NHAN` cần có `luc_xac_nhan` từ lúc sử dụng trở đi. Giao dịch kiểm tra chặng khớp thời điểm sử dụng, nguồn được phép tính phí nếu `tinh_phi = 1`, và hàng bán từ kho có dòng xuất đã ghi sổ với đúng số lượng. Giá ghi tại phát sinh giữ nguyên khi danh mục đổi giá.
- Với dịch vụ trong kỳ gói, tra bản xác nhận của chặng theo `ma_don` và mốc mở chặng như TV2 quy định, rồi kiểm tra `CHI_TIET_GOI` theo phiên bản gói trên bản xác nhận đó. Cộng số lượng dịch vụ đã xác nhận là thuộc gói trong cả kỳ, kể cả lần dùng ở phòng cũ. Đối chiếu hạn mức cùng giao dịch ghi phát sinh dưới khóa đơn. Phần trong hạn mức ghi `thuoc_goi = 1, tinh_phi = 0`. Phần vượt hạn mức ghi thành dòng dịch vụ tính thêm nếu áp dụng. Nếu một lần dùng có cả phần trong và ngoài gói, tách số lượng thành hai dòng. Bàn giao phòng không đặt lại hạn mức. Nếu khách mua gói cho lượt lưu trú mới, hạn mức tính riêng theo bản xác nhận của đơn mới.
- Dịch vụ tặng ngoài quyền lợi gói ghi số lượng thực dùng với `thuoc_goi = 0` và `tinh_phi = 0`. Phát sinh này có phí 0đ, không cần mã hồ sơ bồi thường hoặc thông tin duyệt của quản lý.
- TV4 chỉ đưa `ma_phat_sinh` đã xác nhận và có `tinh_phi = 1` vào tối đa một dòng chi tiết hóa đơn, đồng thời kiểm tra hóa đơn thuộc đúng `ma_chang`. Khoản thuộc hóa đơn đã chốt xử lý qua điều chỉnh được duyệt theo BR33.

## Giao dịch và ca đối chiếu

| Ca | Kết quả |
|---|---|
| Phòng A vừa trả hoặc vừa chuyển khách đi · BR05, BR10, BR35 | Phòng chỉ được giao sau khi việc dọn hoàn tất, không còn chặng sử dụng và không còn bảo trì hiệu lực tại thời điểm giao. |
| Lịch bảo trì đụng giữ hoặc đặt · BR04, BR11 | Dùng cùng khóa phòng với TV2. Bảo trì thông thường gặp xung đột thì chưa chặn. Sự cố đủ điều kiện khẩn cấp chặn ngay và báo lễ tân. Giao dịch bảo trì chỉ khóa phòng. Khi xử lý các đơn bị ảnh hưởng, dùng giao dịch riêng với thứ tự khóa đơn trước, phòng sau. |
| Xuất vật tư dọn phòng · AC05 | Chứng từ xuất giảm tồn. Phát sinh tính phí không được tạo. |
| Khách uống ở A rồi chuyển sang C · BR07, BR12–15 | Ghi sổ giảm tồn một lần và tạo một phát sinh cho chặng tính tiền tại thời điểm dùng. Theo đêm, phí nằm trên hóa đơn A. Theo gói, phòng thực tế tra từ phiếu `BAN_GIAO` theo giờ dùng, phí ngoài gói vẫn trên hóa đơn gói. |
| Gói A → C rồi trả · BR37, AC23 | Lần chuyển lưu phòng cũ A, phòng mới C và giờ bàn giao, tạo việc dọn A. Lần trả ghi phòng cũ C và tạo việc dọn C. Nếu do sự cố, có phiếu `SU_CO_PHONG` riêng. Cả hai lần cùng thuộc chặng tính tiền ban đầu. |
| Dịch vụ đưa đón · UC13 | Ghi phát sinh dịch vụ thuộc chặng sử dụng. Giao dịch kho chỉ phát sinh khi có nghiệp vụ nhập hoặc xuất vật tư. |

TV2 review nguồn chặn bảo trì và điểm giao chặng. TV4 review khóa phát sinh, thời điểm chốt và quy tắc đưa phí lên hóa đơn. TV5 review quyền và mã sự cố dùng chung.
