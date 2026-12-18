# Lược đồ quan hệ TV4 · Thu ngân

Bản dự thảo cho UC14–16, UC22 và các điểm giao về chốt hóa đơn, trả phòng và điều chỉnh. Căn cứ gồm [đặc tả](../../requirements.md), [phân công](../../../CONTRIBUTING.md), [lược đồ TV2](tv2-luoc-do-quan-he.md) và [lược đồ TV3](tv3-luoc-do-quan-he.md).

Sơ đồ ERD TV4: [PNG](ERD_TV4_ThuNgan.png) · [SVG](ERD_TV4_ThuNgan.svg).

## Quy ước

Các bảng dưới đây do TV4 chủ trì. `?` cho phép `NULL`, cột còn lại là `NOT NULL`. Mọi FK dùng `ON DELETE NO ACTION` và `ON UPDATE NO ACTION`. Tiền lưu số chính xác theo VND. Thời điểm dùng `datetime2(0)` theo giờ khách sạn. Tính và đối soát số dư từ chứng từ đã ghi nhận theo đúng đơn, hóa đơn và lần thanh toán.

## 1. Cọc và xử lý cọc

| Lược đồ | PK / UK | FK |
|---|---|---|
| `KHOAN_COC(ma_coc, ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan)` | PK `ma_coc`, UK `ma_giao_dich_coc` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_nv_nhan` → `NHAN_VIEN.ma_nhan_vien`. |
| `XU_LY_COC(ma_xu_ly_coc, ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly, ma_xac_nhan?, ma_hoa_don_tong?, ma_hoa_don_phong?)` | PK `ma_xu_ly_coc`, UK `ma_giao_dich_xu_ly` | `ma_coc` → `KHOAN_COC.ma_coc`. `ma_nv_xu_ly` → `NHAN_VIEN.ma_nhan_vien`. `ma_xac_nhan?` → `XAC_NHAN_DON.ma_xac_nhan`. Cặp `(ma_hoa_don_tong?, ma_hoa_don_phong?)` → `CHI_TIET_HOA_DON_TONG(ma_hoa_don_tong, ma_hoa_don_phong)`. |

- Một đơn có `0..n` lần nhận cọc. Một khoản cọc có `0..n` lần xử lý. `CHECK` số tiền nhận và xử lý dương. `loai_xu_ly` gồm `CAN_TRU`, `HOAN`, `GIU_LAI`. Hai cột FK ghép phải cùng có giá trị khi `CAN_TRU` và cùng `NULL` ở hai trường hợp còn lại.
- Khi cấn, xác định đơn đích qua `HOA_DON_PHONG` → `CHANG_LUU_TRU` → `DON_DAT_PHONG`. Giao dịch kiểm tra trùng đơn với `KHOAN_COC.ma_don`, còn đủ số dư cọc và số cấn không vượt nợ hóa đơn. Tổng số đã cấn, hoàn và giữ lại của một khoản không vượt số đã nhận. Tuần tự hóa thao tác cùng khoản cọc và hóa đơn khi kiểm tra số dư.
- Trước khi xác nhận, đối chiếu mức cọc đã báo trên lượt giữ còn hiệu lực với cọc thực nhận. Sau khi xác nhận, dùng `XAC_NHAN_DON.muc_coc_chot` của đúng đơn. Cọc đến sau hạn đi theo BR28. Với xử lý theo chính sách của đơn đã xác nhận, ghi `ma_xac_nhan` của bản có hiệu lực tại mốc hủy hoặc đối soát và kiểm tra bản đó thuộc đúng đơn của khoản cọc. FK có thể trống khi xử lý khoản đến trễ của đơn chưa từng được xác nhận.
- Khi hủy, lấy `DON_DAT_PHONG.thoi_diem_dong` và `ly_do_dong`, đối chiếu với giờ check-in, các mốc và tỷ lệ trên `XAC_NHAN_DON`. Xác định số phải hoàn một lần từ cọc thực nhận của đúng đơn và trừ phần đã hoàn cho cùng lần hủy để đối soát. Thay đổi lịch lễ hoặc giá sau lúc xác nhận vẫn dùng phiên bản của đơn cũ theo BR38.

## 2. Hóa đơn phòng, chi tiết và điều chỉnh

| Lược đồ | PK / UK | FK |
|---|---|---|
| `HOA_DON_PHONG(ma_hoa_don_phong, ma_chang, trang_thai, luc_lap, ma_nv_chot?, luc_chot?)` | PK `ma_hoa_don_phong`, UK `ma_chang` | `ma_chang` → `CHANG_LUU_TRU.ma_chang`. `ma_nv_chot?` → `NHAN_VIEN.ma_nhan_vien`. |
| `CHI_TIET_HOA_DON_PHONG(ma_dong_hd, ma_hoa_don_phong, loai_dong, dien_giai, so_luong, don_gia, ma_phat_sinh?, ma_xac_nhan_goi?)` | PK `ma_dong_hd`. UK có lọc `ma_phat_sinh`, UK có lọc `ma_hoa_don_phong` khi `loai_dong = TIEN_PHONG_DEM`, UK có lọc `ma_xac_nhan_goi` khi có giá trị. | `ma_hoa_don_phong` → `HOA_DON_PHONG.ma_hoa_don_phong`. `ma_phat_sinh?` → `PHAT_SINH_CHANG.ma_phat_sinh`. `ma_xac_nhan_goi?` → `XAC_NHAN_DON.ma_xac_nhan` · TV2. |
| `DIEU_CHINH_HOA_DON(ma_dieu_chinh, ma_hoa_don_phong, so_tien_dieu_chinh, ly_do, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, trang_thai, ma_nv_duyet?, thoi_diem_duyet?, ma_boi_thuong?)` | PK `ma_dieu_chinh` | `ma_hoa_don_phong` → `HOA_DON_PHONG.ma_hoa_don_phong`. `ma_nv_ghi_nhan`, `ma_nv_duyet?` → `NHAN_VIEN.ma_nhan_vien`. `ma_boi_thuong?` → `BOI_THUONG_SU_CO.ma_boi_thuong` · TV5. |

- Một chặng có `0..1` hóa đơn phòng. Mỗi hóa đơn thuộc đúng một chặng và có `0..n` dòng. Hóa đơn `DA_CHOT` cần người chốt và thời điểm hợp lệ. TV4 khóa cập nhật trực tiếp các dòng đã chốt. Hồ sơ điều chỉnh dùng số có dấu khác 0, kèm lý do. Các trạng thái `DA_DUYET` và `TU_CHOI` cần người và thời điểm duyệt. Chỉ điều chỉnh đã duyệt ảnh hưởng số phải trả. TV5 chốt quyền duyệt và ghi kiểm toán.
- `CHECK`: `so_luong > 0`, `don_gia >= 0`. Mỗi hóa đơn theo đêm có tối đa một dòng `TIEN_PHONG_DEM` với `so_luong` là số đêm phải tính tiền (số nguyên dương) và `don_gia` lấy từ `CHANG_LUU_TRU.don_gia_ap_dung`. Khi chặng không có đêm phải tính tiền, bỏ dòng tiền phòng. Dòng `PHI_PHAT_SINH` dẫn chiếu phát sinh đã xác nhận có `tinh_phi = 1` thuộc cùng chặng, dùng số lượng và đơn giá đã ghi. Dòng `TIEN_GOI` có số lượng 1 và `ma_xac_nhan_goi`. Mỗi FK nguồn chỉ có giá trị với loại dòng tương ứng.
- Ghi tiền gói một lần trên hóa đơn của chặng tính tiền. Dòng `TIEN_GOI` dùng `XAC_NHAN_DON.tong_gia_chot`. Tra bản xác nhận của chặng theo `ma_don` và mốc mở chặng như TV2 quy định, rồi kiểm tra `ma_xac_nhan_goi` trỏ đúng bản đó. Chỉ mục duy nhất có lọc ngăn ghi hai dòng tiền cho cùng bản xác nhận. Đổi phòng trong cùng kỳ gói giữ nguyên hóa đơn, bản xác nhận và giá gói, kể cả nâng hạng do lỗi khách sạn theo BR29 và BR37. Giá gói đã trả trước được giữ khi trả sớm theo BR31. Khoản giảm giá đã duyệt sau khi chốt được ghi qua điều chỉnh. Kỳ ở thêm sau kỳ gói có hóa đơn riêng thuộc lượt và đơn mới.

## 3. Thanh toán và hóa đơn tổng

| Lược đồ | PK / UK | FK |
|---|---|---|
| `HOA_DON_TONG(ma_hoa_don_tong, ma_luot, ma_giao_dich_thanh_toan, luc_thanh_toan, ma_nv_lap)` | PK `ma_hoa_don_tong`, UK `ma_giao_dich_thanh_toan` | `ma_luot` → `LUOT_LUU_TRU.ma_luot`. `ma_nv_lap` → `NHAN_VIEN.ma_nhan_vien`. |
| `CHI_TIET_HOA_DON_TONG(ma_hoa_don_tong, ma_hoa_don_phong)` | PK `(ma_hoa_don_tong, ma_hoa_don_phong)` | `ma_hoa_don_tong` → `HOA_DON_TONG.ma_hoa_don_tong`. `ma_hoa_don_phong` → `HOA_DON_PHONG.ma_hoa_don_phong`. |
| `KHOAN_THU(ma_khoan_thu, ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu, ten_ben_tra?)` | PK `ma_khoan_thu`, UK `ma_giao_dich_thu` | `ma_luot` → `LUOT_LUU_TRU.ma_luot`. `ma_nv_thu` → `NHAN_VIEN.ma_nhan_vien`. |
| `PHAN_BO_THU(ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong, so_tien_phan_bo)` | PK `(ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong)` | `ma_khoan_thu` → `KHOAN_THU.ma_khoan_thu`. Cặp `(ma_hoa_don_tong, ma_hoa_don_phong)` → `CHI_TIET_HOA_DON_TONG(ma_hoa_don_tong, ma_hoa_don_phong)`. |

- Một hóa đơn tổng có `1..n` hóa đơn phòng. Một hóa đơn phòng có thể xuất hiện trong nhiều lần thanh toán. Khoản thu thuộc đúng một lượt lưu trú và có `0..n` dòng phân bổ. `ten_ben_tra` ghi bên trả thực tế khi cần, ví dụ công ty trả cho khách của lượt đó. Giao dịch kiểm tra lượt trên khoản thu, hóa đơn tổng và hóa đơn phòng đích (qua chặng và đơn) đều trùng nhau.
- `loai_thu` là `TRA_TRUOC` hoặc `THU_KHI_THANH_TOAN`. Khi nhận tiền trước ngày ở, ghi một `KHOAN_THU` loại `TRA_TRUOC` ngay tại thời điểm thực nhận. Lúc này có thể chưa có hóa đơn phòng, hóa đơn tổng hay dòng phân bổ. Cọc bảo đảm đặt phòng tiếp tục ghi ở `KHOAN_COC` theo đơn.
- Khi quyết toán, ghi hóa đơn tổng, chi tiết, khoản cấn cọc và phần phân bổ từ khoản trả trước đã có. Nếu nhận thêm tiền, ghi một `KHOAN_THU` loại `THU_KHI_THANH_TOAN` và phân bổ hết khoản đó trên cùng hóa đơn tổng, trong cùng giao dịch. `CHECK (so_tien_thu > 0)` và `CHECK (so_tien_phan_bo > 0)`. Khóa theo lượt trong giao dịch khi phân bổ và kiểm tra lại số dư. Tổng phân bổ lũy kế không vượt khoản thu. Số dư trả trước chưa dùng vẫn thuộc lượt đó. Phần phân bổ cho mỗi hóa đơn không vượt số còn phải thu sau cấn cọc và các lần phân bổ trước.
- Mã giao dịch thu và mã giao dịch thanh toán được kiểm tra lặp riêng. Gửi lại cùng mã và cùng dữ liệu trả về kết quả đã ghi. Cùng mã với dữ liệu khác bị từ chối. Áp dụng cả khi nhận trước và khi quyết toán.
- `CHI_TIET_HOA_DON_TONG` liên kết lần quyết toán với các hóa đơn phòng. Khi cần xem dịch vụ tặng 0đ trên bản hiển thị, tra qua hóa đơn phòng và chặng đến `PHAT_SINH_CHANG`. Không tạo dòng phân bổ tiền cho dịch vụ 0đ.
- Chi tiết hóa đơn tổng trình bày theo từng hóa đơn phòng số cọc cấn, tiền trả trước đã phân bổ và tiền thu thêm trong lần đó. Khi đã trả đủ bằng khoản nhận trước hoặc cấn cọc, vẫn lập hóa đơn tổng với **thu thêm 0đ** và các dòng phân bổ hoặc cấn tương ứng. Một khoản thu mới chỉ phát sinh khi thực nhận thêm. Hóa đơn phòng tổng phí 0đ và không có khoản thanh toán được thể hiện bằng hóa đơn phòng đã chốt.

## 4. Công nợ và giao dịch check-out

Nếu quản lý xử lý `PHAN_HOI` sau check-out và duyệt bồi thường có ảnh hưởng đến tiền, ghi `ma_boi_thuong` trên điều chỉnh. Kiểm tra hồ sơ hỗ trợ đã duyệt và thuộc cùng đơn với hóa đơn. Giữ lịch sử hóa đơn, khoản thu ban đầu.

- Tính số còn phải thu mỗi hóa đơn từ tiền dòng đã chốt cộng điều chỉnh đã duyệt, trừ cọc đã cấn và tiền đã phân bổ. Đối soát từng hóa đơn của đúng đơn, kể cả chặng trước. Tính tổng theo đơn sau khi tổng hợp từng nguồn theo khóa để tránh nhân dòng khi nối bảng.
- Chốt chi phí → cấn cọc và thu thêm nếu có → xác minh các hóa đơn cần chốt của đơn đã chốt và đơn đã hết nợ → TV2 hoàn tất check-out, đóng chặng và tạo việc dọn của TV3. Khi hoàn tất, đọc lại công nợ trong cơ chế giao dịch chung với thao tác ghi thu, cấn và duyệt điều chỉnh. Trạng thái hóa đơn và trạng thái sử dụng của chặng được quản lý riêng.
- TV5 tính thực thu từ `KHOAN_COC` và `KHOAN_THU` theo thời điểm nhận, bao gồm khoản trả trước chưa phân bổ. Hoàn cọc lấy từ `XU_LY_COC` loại `HOAN`. Báo cáo tiền vào đếm mỗi khoản thu một lần, kể cả khi phân bổ qua nhiều hóa đơn hoặc nhiều lần quyết toán.

| Ca đối chiếu | Kết quả |
|---|---|
| Cọc của A 300.000đ, cọc của B 200.000đ, hai hóa đơn lần lượt 1.200.000đ và 900.000đ · AC19 | Một hóa đơn tổng có hai dòng chi tiết. Cấn trên từng đơn, thu thêm 1.600.000đ, phân bổ 900.000đ cho A và 700.000đ cho B. |
| Hóa đơn A 600.000đ, cấn đủ 600.000đ | Có hóa đơn tổng và dòng cấn của đúng đơn. Thu thêm 0đ. |
| Công ty trả trước hôm nay 2.100.000đ, khách ở tuần sau, hóa đơn hai chặng lần lượt 1.200.000đ và 900.000đ | Ngày nhận chỉ có một khoản trả trước 2.100.000đ. Cuối đợt, phân bổ hai khoản 1.200.000đ và 900.000đ từ cùng mã khoản thu, lập hóa đơn tổng với thu thêm 0đ. Báo cáo thực thu ghi 2.100.000đ đúng một lần vào ngày nhận. |
| Chốt phí A còn nợ 100.000đ · AC15, AC18 | Chặng vẫn mở trong lúc thu. Sau khi đủ điều kiện, A có thể check-out, kể cả khi B cùng lượt còn nợ. |
| Khách dùng đồ uống ở A rồi chuyển C · BR14–15 | `ma_phat_sinh` chỉ xuất hiện một lần. Đơn theo đêm ghi trên hóa đơn của chặng A. Đơn theo gói ghi phí ngoài gói trên hóa đơn gói, phòng thực tế tra theo giờ dùng và lịch bàn giao. |
| Ngày lễ được cập nhật sau lúc xác nhận · BR38, AC24 | Đơn cũ dùng `ma_xac_nhan` của chính đơn tại lúc hủy và mức hoàn đã chốt. Đơn xác nhận sau thay đổi dùng giá và chính sách mới. |

TV2 review ranh giới chốt hóa đơn và đóng chặng. TV3 review nguồn phí và khóa phát sinh. TV5 review điều chỉnh đã duyệt, quyền ghi, quy tắc làm tròn VND và nguồn báo cáo thực thu.
