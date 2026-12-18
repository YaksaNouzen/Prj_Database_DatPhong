# Lược đồ quan hệ TV5 · Quản lý

Bản dự thảo cho UC17–20, UC26–27, UC29 và các điểm giao về danh mục, quyền, báo cáo và kiểm toán. Căn cứ gồm [đặc tả](../../requirements.md), [phân công](../../../CONTRIBUTING.md), [lược đồ TV2](tv2-luoc-do-quan-he.md), [lược đồ TV3](tv3-luoc-do-quan-he.md) và [lược đồ TV4](tv4-luoc-do-quan-he.md).

## Quy ước

Các bảng dưới đây do TV5 chủ trì. `?` cho phép `NULL`. Cột còn lại là `NOT NULL`. Mọi FK dùng `ON DELETE NO ACTION` và `ON UPDATE NO ACTION`. Thời điểm dùng `datetime2(0)` theo giờ khách sạn. Ngày lịch dùng `date`. Kỳ hiệu lực dùng khoảng nửa mở. Giá và giá trị tiền dùng VND.

## 1. Phòng, hạng phòng, lịch lễ và giá niêm yết

| Lược đồ | PK / UK | FK |
|---|---|---|
| `HANG_PHONG(ma_hang, ten_hang, mo_ta?, trang_thai)` | PK `ma_hang` | |
| `PHONG(ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh)` | PK `ma_phong`, UK `so_phong` | `ma_hang` → `HANG_PHONG.ma_hang`. |
| `LICH_NGAY_LE(ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)` | PK `ngay_le` | `ma_nv_xac_nhan` → `NHAN_VIEN.ma_nhan_vien`. |
| `BANG_GIA_PHONG(ma_gia, ma_hang, loai_dem, tu_ngay, den_ngay?, don_gia, ma_nv_cap_nhat, luc_cap_nhat)` | PK `ma_gia`, UK `(ma_hang, loai_dem, tu_ngay)` | `ma_hang` → `HANG_PHONG.ma_hang`. `ma_nv_cap_nhat` → `NHAN_VIEN.ma_nhan_vien`. |

- Mỗi phòng thuộc đúng một hạng. Một hạng có `0..n` phòng. Dùng `HANG_PHONG.trang_thai = MO_BAN` và `PHONG.trang_thai_kinh_doanh = DANG_KINH_DOANH` làm bộ lọc bán phòng. Tình trạng đang ở, dọn phòng và bảo trì lấy từ TV2–TV3. Chỉ quản lý được đổi hạng khi phòng trống, không có người sử dụng, lượt giữ còn hiệu lực, đơn đã đặt trước chưa nhận phòng hoặc bảo trì chưa kết thúc còn hiệu lực hay được lên lịch. Kiểm tra trong cùng giao dịch dưới khóa phòng dùng chung với TV2–TV3 và ghi kiểm toán. Kiểm tra lịch đã cam kết khi đổi trạng thái kinh doanh.
- `LICH_NGAY_LE` lưu một dòng cho mỗi ngày áp dụng chính sách lễ. TV5 ghi lại thời điểm thay đổi và nguồn lịch. TV2 đọc lịch đang có hiệu lực khi xác nhận lần đầu và ghi loại kỳ, mức cọc, tham số hoàn vào `XAC_NHAN_DON`. TV1 và TV4 tra lại bản xác nhận của đơn cũ theo BR38. Sửa lịch lễ không cập nhật các bản xác nhận đã ghi.
- `loai_dem` nhận `THUONG` hoặc `LE`. `CHECK` đơn giá không âm và `den_ngay` nếu có phải sau `tu_ngay`. Một hạng có `0..n` phiên bản giá. Quy tắc liên hàng bảo đảm khoảng hiệu lực của cùng hạng và loại đêm không trùng. Khi báo giá theo BR40, tra một mức giá theo hạng và loại giá đã chọn tại ngày bắt đầu kỳ báo giá. Nếu thiếu mức giá thì báo thiếu cấu hình.
- TV2 dùng danh mục tại thời điểm báo giá rồi lưu giá đã báo theo đêm hoặc theo gói. TV4 dùng giá đã cam kết của chặng, không tính lại khi TV5 đổi giá niêm yết. Danh mục `VAT_TU` và `DICH_VU` dùng chung từ TV3, quyền quản lý danh mục thuộc UC17.

### Danh mục và quyền lợi gói

| Lược đồ | PK / UK | FK |
|---|---|---|
| `GOI_LUU_TRU(ma_goi, ma_hang, ten_goi, phien_ban, so_dem_co_dinh?, gia_goi, trang_thai_mo_ban)` | PK `ma_goi` cho từng phiên bản | `ma_hang` → `HANG_PHONG.ma_hang`. |
| `CHI_TIET_GOI(ma_goi, ma_dich_vu, so_luong_kem?)` | PK `(ma_goi, ma_dich_vu)` | `ma_goi` → `GOI_LUU_TRU.ma_goi`. `ma_dich_vu` → `DICH_VU.ma_dich_vu` · TV3. |

- Một hạng có thể có nhiều gói. Dịch vụ đi kèm được nối qua `CHI_TIET_GOI`. Số lượng đi kèm áp dụng cho cả kỳ gói, phải dương nếu có giá trị. `NULL` biểu diễn dịch vụ đi kèm không giới hạn số lượng. Nếu gói có số đêm cố định, số đêm phải dương và kỳ báo giá phải khớp. Giá gói không âm.
- Khi đổi giá hoặc quyền lợi, tạo phiên bản mới với `ma_goi` riêng, đóng mở bán của phiên bản cũ khi thay thế và giữ nguyên dữ liệu đã báo cho khách. Đơn đã xác nhận truy phiên bản qua `XAC_NHAN_DON.ma_goi`. Việc ngừng bán mới không làm mất quyền lợi của các đơn đã xác nhận.

## 2. Nhân viên, bộ phận và phân quyền

| Lược đồ | PK / UK | FK |
|---|---|---|
| `NHAN_VIEN(ma_nhan_vien, ho_ten, sql_login?, trang_thai)` | PK `ma_nhan_vien`, UK có lọc `sql_login` khi có giá trị | |
| `BO_PHAN(ma_bo_phan, ten_bo_phan, trang_thai)` | PK `ma_bo_phan` | |
| `VAI_TRO(ma_vai_tro, ten_vai_tro, mo_ta?)` | PK `ma_vai_tro` | |
| `PHAN_CONG_VAI_TRO(ma_phan_cong, ma_nhan_vien, ma_vai_tro, ma_bo_phan?, tu_luc, den_luc?, ma_nv_phan_cong?)` | PK `ma_phan_cong` | `ma_nhan_vien`, `ma_nv_phan_cong?` → `NHAN_VIEN.ma_nhan_vien`. `ma_vai_tro` → `VAI_TRO.ma_vai_tro`. `ma_bo_phan?` → `BO_PHAN.ma_bo_phan`. |

- Một nhân viên có `0..n` lượt phân công. Bộ phận có thể để trống cho vai trò áp dụng toàn khách sạn. Mã người phân công có thể trống với dữ liệu khởi tạo ban đầu. Tài khoản nhân viên ngừng hoạt động mất quyền thao tác. Các khóa lịch sử vẫn còn để tra cứu.
- `CHECK` mốc kết thúc phải sau mốc bắt đầu nếu có. Giao dịch kiểm tra trùng hiệu lực của cùng nhân viên, vai trò và phạm vi. Duyệt điều chỉnh hóa đơn cần vai trò quản lý hoặc quyền được giao cho trưởng bộ phận, đang có hiệu lực và đúng phạm vi theo BR33. Định danh người thực hiện lấy từ tài khoản đã được xác thực.
- Phân quyền riêng cho thao tác chặn bảo trì khẩn cấp theo BR11. Nhật ký ghi mã sự cố, phòng, lý do và người ghi lệnh theo dữ liệu TV3.
- Hồ sơ vai trò dùng đối chiếu nghiệp vụ và kiểm toán. Quyền SQL Server tách theo thao tác như đọc dữ liệu giới hạn, gọi nghiệp vụ lễ tân/kho/thu ngân, hoặc phê duyệt. TV1 xác định khách sở hữu đơn qua `KHACH_HANG` → `LUOT_LUU_TRU` → `DON_DAT_PHONG`.

## 3. Quyết định xử lý sự cố và bồi thường

| Lược đồ | PK / UK | FK |
|---|---|---|
| `XU_LY_SU_CO(ma_xu_ly_su_co, ma_su_co, ma_phuong_an?, ma_nv_quyet_dinh, luc_quyet_dinh, noi_dung_xu_ly)` | PK `ma_xu_ly_su_co` | `ma_su_co` → `SU_CO_PHONG.ma_su_co` · TV3. `ma_phuong_an?` → `PHUONG_AN_DOI_PHONG.ma_phuong_an` · TV2. `ma_nv_quyet_dinh` → `NHAN_VIEN.ma_nhan_vien`. |
| `BOI_THUONG_SU_CO(ma_boi_thuong, ma_xu_ly_su_co?, ma_phan_hoi?, ma_don, loai_ho_tro, gia_tri, ma_voucher?, ly_do, trang_thai, ma_nv_duyet?, luc_duyet?)` | PK `ma_boi_thuong`, UK có lọc `ma_voucher` khi có giá trị | `ma_xu_ly_su_co?` → `XU_LY_SU_CO.ma_xu_ly_su_co`. `ma_phan_hoi?` → `PHAN_HOI.ma_phan_hoi` · TV1. `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_nv_duyet?` → `NHAN_VIEN.ma_nhan_vien`. |

- Một sự cố có `0..n` quyết định xử lý. Một quyết định hoặc phản hồi có thể có nhiều hồ sơ hỗ trợ. Hồ sơ hỗ trợ phải gắn ít nhất một nguồn: quyết định xử lý sự cố hoặc phản hồi. Nếu có phản hồi, kiểm tra đơn hỗ trợ thuộc lượt phản hồi và khớp đơn được nêu trên phản hồi nếu có. Khi duyệt hỗ trợ, kiểm tra đơn bị ảnh hưởng và quyền người duyệt.
- `CHECK (gia_tri > 0)`. Loại hỗ trợ gồm `VOUCHER` hoặc `BOI_THUONG`. Hồ sơ `DA_DUYET` hoặc `TU_CHOI` cần người và thời điểm duyệt. Nếu đã duyệt voucher, cần mã voucher. Hồ sơ lưu quyết định duyệt hỗ trợ. Hoàn cọc của đơn do TV4 ghi ở `XU_LY_COC` và có thể tra cùng đơn.
- Xác nhận của khách và việc áp dụng phương án thuộc TV2. TV5 lưu quyết định xử lý và duyệt hỗ trợ theo BR29 và BR36. `DIEU_CHINH_HOA_DON` do TV4 chủ trì. TV5 áp dụng quyền duyệt và ghi lịch sử người duyệt.

Theo UC29 và BR39, quản lý tiếp nhận qua `PHAN_HOI` do TV1 chủ trì, ghi người tiếp nhận, thời điểm và kết quả. Phản hồi có thể gắn sự cố đã ghi trong kỳ ở. Hồ sơ duyệt giảm giá, voucher hoặc hỗ trợ sau trả phòng ghi mã phản hồi để đối chiếu. Các khoản điều chỉnh tiền tra qua TV4.

## 4. Kiểm toán, view và báo cáo

`NHAT_KY_KIEM_TOAN(ma_nhat_ky, thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien?, ma_khach?, hanh_dong, doi_tuong, khoa_ban_ghi, truoc_thay_doi?, sau_thay_doi?, ma_lien_ket_giao_dich?)`

| Khóa | Cột | Đích |
|---|---|---|
| PK | `ma_nhat_ky` | |
| FK | `ma_nhan_vien?` | `NHAN_VIEN.ma_nhan_vien` |
| FK | `ma_khach?` | `KHACH_HANG.ma_khach` · TV1 |

- Một tài khoản có thể phát sinh nhiều dòng nhật ký. `tai_khoan_thuc_hien` lưu định danh tại thời điểm thực hiện. Gắn tối đa một FK người thực hiện phù hợp loại tài khoản. `doi_tuong` và `khoa_ban_ghi` lưu định danh đối tượng qua nhiều loại thao tác. Nhật ký dùng quyền chỉ thêm, ghi dữ liệu trước/sau cần thiết và bỏ trường giấy tờ nhạy cảm khỏi dữ liệu hiển thị.
- Các mốc gồm đổi trạng thái đơn, áp dụng phương án, chốt hóa đơn, nhận hoặc hoàn tiền và duyệt điều chỉnh hoặc bồi thường. Dữ liệu thay đổi và nhật ký thành công ghi trong cùng giao dịch. Khi đổi phòng, nhật ký có mã phương án và lịch cũ/mới để tra lại.

| View hoặc chỉ số | Nguồn và quy tắc |
|---|---|
| View khách tự xem đơn | Lọc qua `KHACH_HANG.sql_login`, lượt và đơn. Chỉ trả trường cần dùng, không hiển thị `so_giay_to`. TV1 và TV5 cùng review định danh và quyền xem. |
| View công suất theo ngày | Tử số đếm phòng-đêm thực tế từ khoảng đêm của chặng. Mẫu số đề xuất là phòng-đêm mở bán, đã trừ bảo trì có hiệu lực. Báo cáo lịch sử cần tái dựng trạng thái kinh doanh và bảo trì tại kỳ báo cáo từ nguồn lịch sử. Khi mẫu số là 0, để tỷ lệ trống. |
| View tiền thực thu và hoàn | Tổng tiền vào từ `KHOAN_COC` và `KHOAN_THU` theo lúc thực nhận. Khoản trả trước được tính vào ngày nhận, kể cả khi chưa phân bổ. Tiền hoàn cọc từ `XU_LY_COC` loại `HOAN`. Phân bổ, cấn cọc, giữ cọc và giá trị voucher không cộng vào tiền vào. |
| Báo cáo sử dụng vật tư | Nguồn là chi tiết `CHUNG_TU_KHO` đã ghi sổ và `VAT_TU` của TV3. Tách nhập, xuất dùng nội bộ và xuất bán theo căn cứ chứng từ hoặc dòng có phát sinh phí. |

| Ca đối chiếu | Kết quả |
|---|---|
| Phòng hỏng dịp lễ · AC12 | Ghi sự cố và phương án. Nếu khách từ chối phòng thay thế, TV2 xử lý đóng đơn theo BR29, TV4 hoàn toàn bộ cọc và TV5 lưu hỗ trợ đã duyệt. |
| Đổi giá sau khi đã chốt đơn · BR09, BR22 | Giá và mức cọc đã chốt của đơn cũ tra được từ báo giá TV2. Giá mới áp dụng cho báo giá phát sinh sau đó. |
| Nhân viên không có quyền duyệt · BR19, BR33 | Quy trình từ chối thao tác duyệt. Số tiền hóa đơn và dữ liệu điều chỉnh giữ theo trạng thái đang có. |
| Một khoản thu phân bổ hai phòng · AC19 | Khoản thu được tính đúng một lần trong báo cáo thực thu. Chi tiết từng hóa đơn tra qua `PHAN_BO_THU`. |

TV1 review quyền xem của khách. TV2–TV3 review trạng thái phòng, giá và sự cố. TV4 review quyền duyệt, nguồn báo cáo thực thu, hoàn cọc và điều chỉnh.
