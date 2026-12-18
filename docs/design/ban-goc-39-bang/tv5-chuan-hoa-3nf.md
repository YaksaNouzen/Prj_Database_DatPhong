# Chuẩn hóa TV5 · Quản lý

Tài liệu kiểm tra 13 bảng do TV5 chủ trì theo DDL [`001_tao_bang_theo_tv.sql`](../../../database/schema/theo-tv/001_tao_bang_theo_tv.sql). Mỗi bảng ghi khóa ứng viên, các phụ thuộc hàm (PTH), rồi kết luận 1NF, 2NF và 3NF. Ba bảng `BANG_GIA_PHONG`, `CHI_TIET_GOI` và `BOI_THUONG_SU_CO` được chứng minh chi tiết để đưa vào báo cáo.

## Nhắc lại định nghĩa

| Khái niệm | Ý nghĩa ngắn | Cách kiểm tra |
|---|---|---|
| Phụ thuộc hàm `X → Y` | Biết `X` thì biết chắc **một** giá trị `Y` | Hai dòng cùng `X` thì phải cùng `Y` |
| Khóa ứng viên | Tập cột nhỏ nhất xác định mọi cột | Bỏ bớt cột nào thì không còn xác định được |
| Thuộc tính khóa | Cột nằm trong **một** khóa ứng viên nào đó | |
| **1NF** | Mỗi ô chứa một giá trị nguyên tố, không có nhóm lặp | Không có cột kiểu "danh sách dịch vụ", không có `dv1, dv2, dv3` |
| **2NF** | 1NF và mọi cột không khóa phụ thuộc vào **toàn bộ** khóa | Chỉ cần xét khi khóa có từ 2 cột trở lên |
| **3NF** | 2NF và không cột không khóa nào phụ thuộc **bắc cầu** qua một cột không khóa khác | Không có `Khóa → A → B` với `A` không phải khóa |

Mẹo nhớ: mọi cột không khóa phải phụ thuộc vào **khóa, toàn bộ khóa, và chỉ khóa thôi**.

Mọi bảng dưới đây đạt 1NF. Các cột đều là kiểu nguyên tố (`int`, `date`, `nvarchar`, `decimal`), không có cột chứa danh sách hay nhóm cột lặp. Quan hệ nhiều–nhiều được tách thành bảng riêng (`CHI_TIET_GOI`, `PHAN_CONG_VAI_TRO`). Riêng `truoc_thay_doi` và `sau_thay_doi` trong `NHAT_KY_KIEM_TOAN` chứa chuỗi JSON. CSDL coi đó là một giá trị chụp lại, không tách và không truy vấn theo từng phần tử, nên vẫn là một giá trị nguyên tố (xem mục 13).

## Chứng minh chi tiết 1 · `BANG_GIA_PHONG`

`BANG_GIA_PHONG(ma_gia, ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)`

**Khóa ứng viên**

- K1 = `{ma_gia}` (PK, IDENTITY).
- K2 = `{ma_hang, loai_dem, tu_ngay}` (UNIQUE `UQ_BANG_GIA_PHONG_hang_loai_tu`). Một hạng, một loại đêm chỉ có một mức giá bắt đầu từ một ngày. Bỏ bất kỳ cột nào thì mất tính duy nhất: hạng 1 có hai dòng `THUONG` khác `tu_ngay`, và cùng `tu_ngay` 01/01/2026 có cả `THUONG` lẫn `LE`.

**Phụ thuộc hàm**

- F1: `ma_gia → ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat`
- F2: `ma_hang, loai_dem, tu_ngay → ma_gia, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat`
- Không có PTH nào khác. `don_gia` không suy ra được từ `ma_hang` (cùng hạng có nhiều mức theo thời gian), cũng không từ `loai_dem` hay `tu_ngay` riêng lẻ. `ma_nv_cap_nhat` không suy ra `luc_cap_nhat`, vì một người cập nhật nhiều lần.

**Kết luận**

- **2NF.** K1 chỉ có một cột nên không thể có phụ thuộc bộ phận vào K1. Với K2, các cột không khóa (`den_ngay`, `don_gia`, `ma_nv_cap_nhat`, `luc_cap_nhat`) chỉ được xác định bởi đủ cả ba cột. Ví dụ `(1, THUONG)` cho 500.000 hoặc 550.000 tùy `tu_ngay`.
- **3NF.** Vế trái của mọi PTH (F1, F2) đều là khóa ứng viên, nên không có bắc cầu qua cột không khóa. Bảng thực chất đạt cả BCNF.
- **Thiết kế tránh dư thừa.** Không lưu cột "giá trước" hay "phần trăm tăng", vì đó là dữ liệu suy ra từ dòng khác (Q04 dùng `LAG()`). Nếu lưu thì khi sửa một dòng phải sửa thêm dòng sau, gây dị thường cập nhật.
- **Phần không thuộc chuẩn hóa.** Quy tắc "các khoảng hiệu lực không chồng nhau" là ràng buộc **giữa nhiều dòng**. Chuẩn hóa và CHECK không diễn đạt được, nên dùng trigger `TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc`.

## Chứng minh chi tiết 2 · `CHI_TIET_GOI` (khóa ghép)

`CHI_TIET_GOI(ma_goi, ma_dich_vu, so_luong_kem)`

**Khóa ứng viên.** Chỉ có K = `{ma_goi, ma_dich_vu}`. Một gói có nhiều dịch vụ, một dịch vụ nằm trong nhiều gói, nên phải đủ cả hai cột mới xác định một dòng.

**Phụ thuộc hàm.** Chỉ có `ma_goi, ma_dich_vu → so_luong_kem`. Cùng dịch vụ Spa (2) có số lượng 1 trong gói 1 và 2 trong gói 2, nên `ma_dich_vu ↛ so_luong_kem`. Cùng gói 2 có Ăn sáng `NULL` (không giới hạn) và Spa 2, nên `ma_goi ↛ so_luong_kem`.

**Kết luận**

- **2NF.** Đây là bảng duy nhất của TV5 có khóa ghép, nên 2NF có ý nghĩa ở đây. `so_luong_kem` phụ thuộc vào **toàn bộ** khóa, không phụ thuộc vào một phần.
- **3NF.** Chỉ có một cột không khóa nên không thể có bắc cầu.
- **Phản ví dụ (nếu thiết kế sai).** Thêm `ten_dich_vu` vào bảng này thì có `ma_dich_vu → ten_dich_vu`, tức phụ thuộc vào **một phần** khóa, vi phạm 2NF. Tên "Ăn sáng" sẽ lặp ở mọi gói, và đổi tên phải sửa nhiều dòng. Tương tự, thêm `gia_goi` thì `ma_goi → gia_goi` cũng vi phạm 2NF. Vì vậy hai cột này nằm ở `DICH_VU` và `GOI_LUU_TRU`.

## Chứng minh chi tiết 3 · `BOI_THUONG_SU_CO`

`BOI_THUONG_SU_CO(ma_boi_thuong, ma_xu_ly_su_co?, ma_phan_hoi?, ma_don, loai_ho_tro, gia_tri, ma_voucher?, ly_do, trang_thai, ma_nv_duyet?, luc_duyet?)`

**Khóa ứng viên**

- K1 = `{ma_boi_thuong}`.
- `ma_voucher` là duy nhất khi có giá trị (chỉ mục UNIQUE có lọc `UX_BOI_THUONG_SU_CO_ma_voucher`). Nhưng cột này cho phép `NULL`, nên không dùng làm khóa của mọi dòng.

**Phụ thuộc hàm cần xét**

- F1: `ma_boi_thuong →` mọi cột còn lại.
- F2: `ma_voucher → ma_boi_thuong` khi voucher khác `NULL`. Vế trái là khóa của phần có voucher, nên không gây bắc cầu.
- **Có `ma_phan_hoi → ma_don` không?** Không. Phản hồi có thể ghi theo **lượt** (nhiều đơn), và một phản hồi có thể sinh nhiều hồ sơ hỗ trợ cho các đơn khác nhau trong lượt. Vì vậy cần lưu `ma_don` riêng, đó không phải dữ liệu thừa. Procedure `usp_TV5_DuyetBoiThuong` kiểm tra đơn có thuộc phản hồi hay không (lỗi 55026).
- **Có `ma_xu_ly_su_co → ma_don` không?** Không. Sự cố gắn với **phòng**, mà phòng có nhiều đơn theo thời gian, và một quyết định có thể hỗ trợ nhiều khách bị ảnh hưởng.
- **Có `ma_nv_duyet → luc_duyet` không?** Không. Một quản lý duyệt nhiều hồ sơ ở nhiều thời điểm.
- `trang_thai`, `ma_nv_duyet`, `luc_duyet` có ràng buộc đi kèm (`DA_DUYET` thì bắt buộc có người và thời điểm duyệt). Đó là CHECK trên giá trị, không phải PTH giữa các cột không khóa.

**Kết luận.** Mọi PTH đều có vế trái là khóa, nên bảng đạt **2NF** (khóa một cột) và **3NF** (không có bắc cầu).

**Phản ví dụ.** Lưu thêm `ten_khach` vào đây sẽ tạo bắc cầu `ma_boi_thuong → ma_don → ma_luot → ma_khach → ten_khach`. Đổi tên khách thì phải sửa mọi hồ sơ, vi phạm 3NF. Tên khách được lấy qua JOIN (Q15).

## Kiểm tra các bảng còn lại

| # | Bảng | Khóa ứng viên | PTH chính (vế trái → vế phải) | 2NF | 3NF | Ghi chú |
|---|---|---|---|---|---|---|
| 4 | `HANG_PHONG(ma_hang, ten_hang, mo_ta?, trang_thai)` | `ma_hang` | `ma_hang → ten_hang, mo_ta, trang_thai` | ✔ | ✔ | Giá **không** lưu ở đây mà ở `BANG_GIA_PHONG`, vì giá thay đổi theo thời gian. |
| 5 | `PHONG(ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh)` | `ma_phong`, `so_phong` | `ma_phong → so_phong, ma_hang, trang_thai_kinh_doanh`; `so_phong → ma_phong` | ✔ | ✔ | Không lưu `ten_hang` (sẽ tạo bắc cầu `ma_phong → ma_hang → ten_hang`). Không lưu "đang có khách", vì suy ra từ `CHANG_LUU_TRU`. |
| 6 | `LICH_NGAY_LE(ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)` | `ngay_le` | `ngay_le →` mọi cột | ✔ | ✔ | `ten_dip_le ↛ nguon_lich`, vì cùng tên dịp có thể đến từ nguồn khác nhau qua các năm. Không lưu "dịp bắt đầu/kết thúc" (Q05 suy ra bằng CTE đệ quy). |
| 7 | `GOI_LUU_TRU(ma_goi, ma_hang, ten_goi, phien_ban, so_dem_co_dinh?, gia_goi, trang_thai_mo_ban)` | `ma_goi` | `ma_goi →` mọi cột | ✔ | ✔ | Mỗi phiên bản là một dòng riêng, nên giá gói của đơn cũ không bị đổi (BR38). Đề xuất thêm UNIQUE `(ten_goi, phien_ban)` nếu nhóm muốn ràng buộc tên phiên bản. Khi đó đây là khóa ứng viên thứ hai, vẫn đạt 3NF. |
| 8 | `NHAN_VIEN(ma_nhan_vien, ho_ten, sql_login?, trang_thai)` | `ma_nhan_vien`; `sql_login` khi khác `NULL` | `ma_nhan_vien →` mọi cột | ✔ | ✔ | Vai trò **không** lưu ở đây (một người nhiều vai trò theo thời gian), mà tách sang `PHAN_CONG_VAI_TRO`. |
| 9 | `BO_PHAN(ma_bo_phan, ten_bo_phan, trang_thai)` | `ma_bo_phan` | `ma_bo_phan →` mọi cột | ✔ | ✔ | |
| 10 | `VAI_TRO(ma_vai_tro, ten_vai_tro, mo_ta?)` | `ma_vai_tro` | `ma_vai_tro →` mọi cột | ✔ | ✔ | |
| 11 | `PHAN_CONG_VAI_TRO(ma_phan_cong, ma_nhan_vien, ma_vai_tro, ma_bo_phan?, tu_luc, den_luc?, ma_nv_phan_cong?)` | `ma_phan_cong` | `ma_phan_cong →` mọi cột | ✔ | ✔ | Bảng nối n–n giữa `NHAN_VIEN` và `VAI_TRO`, có thêm thời gian. `ma_nhan_vien ↛ ma_vai_tro` (Lan có 2 vai trò). Không lưu `ten_vai_tro` (tránh bắc cầu qua `ma_vai_tro`). Quy tắc không trùng hiệu lực nằm ở `usp_TV5_PhanCongVaiTro`. |
| 12 | `XU_LY_SU_CO(ma_xu_ly_su_co, ma_su_co?, ma_phuong_an?, ma_nv_quyet_dinh, luc_quyet_dinh, noi_dung_xu_ly, yeu_cau_phuong_an_co_su_co)` | `ma_xu_ly_su_co` | `ma_xu_ly_su_co →` mọi cột | ✔ | ✔ | `yeu_cau_phuong_an_co_su_co` là cột tính hằng số `1`, chỉ để làm vế FK ghép tới `PHUONG_AN_DOI_PHONG(ma_phuong_an, co_su_co)`. Cột này không mang thông tin riêng nên không tạo PTH bắc cầu. Một sự cố có nhiều quyết định theo thời gian, nên `ma_su_co` không phải khóa. |
| 13 | `NHAT_KY_KIEM_TOAN(ma_nhat_ky, thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien?, ma_khach?, hanh_dong, doi_tuong, khoa_ban_ghi, truoc_thay_doi?, sau_thay_doi?, ma_lien_ket_giao_dich?)` | `ma_nhat_ky` | `ma_nhat_ky →` mọi cột | ✔ | ✔ | Xem giải thích ngay dưới bảng. |

**Vì sao `tai_khoan_thuc_hien` và `ma_nhan_vien` cùng có trong `NHAT_KY_KIEM_TOAN` mà không vi phạm 3NF?** Ngày hôm nay `sql_login → ma_nhan_vien`, nhưng nhật ký lưu **giá trị tại thời điểm xảy ra**. Login có thể bị đổi hoặc cấp cho người khác, và có dòng nhật ký do tài khoản không phải nhân viên ghi (ví dụ `sa` khi nạp dữ liệu, hoặc khách). Vì vậy PTH `tai_khoan_thuc_hien → ma_nhan_vien` không đúng với mọi trạng thái hợp lệ của bảng, đây là dữ liệu chụp lại (snapshot) có chủ đích. Tương tự, `truoc_thay_doi` và `sau_thay_doi` chụp lại giá trị lúc đó. Không được JOIN lấy giá trị hiện tại, vì như vậy nhật ký mất ý nghĩa kiểm toán.

## Kết luận

Cả 13 bảng TV5 đạt 3NF, và phần lớn đạt BCNF vì mọi PTH đều có vế trái là khóa ứng viên. Có ba loại quy tắc không thể hiện được bằng chuẩn hóa hoặc CHECK, nên được đặt ở chỗ khác:

| Quy tắc | Vì sao chuẩn hóa/CHECK không đủ | Nơi thực thi |
|---|---|---|
| Giá cùng hạng và loại đêm không chồng thời gian | So sánh nhiều dòng | Trigger `TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc` + `usp_TV5_ThemBangGia` |
| Phân công cùng vai trò không trùng hiệu lực | So sánh nhiều dòng | `usp_TV5_PhanCongVaiTro` |
| Chỉ đổi hạng khi phòng không vướng lịch (BR41) | Đọc bảng của TV2–TV3 và cần khóa đồng thời | `usp_TV5_DoiHangPhong` |
