# Chứng minh chuẩn ba cho 39 bảng HotelBooking

## Tiêu chí và cách đọc

Quan hệ được xét gồm các cột của từng bảng cơ sở. Mỗi ô giá trị trong lược đồ là nguyên tử theo miền nghiệp vụ. Với mỗi bảng bên dưới, mỗi khóa ứng viên K sinh tập phụ thuộc K → mọi cột của bảng. Khi lấy bao đóng của K ta thu được toàn bộ quan hệ. Khóa đơn đã tối thiểu; với khóa ghép, lý do cần các thành phần nằm ở nhận xét nghiệp vụ. Các tập thuộc tính duy nhất nhưng chứa một khóa nhỏ hơn đã bị loại khỏi danh sách khóa ứng viên.

Chứng minh là có điều kiện theo tập phụ thuộc nghiệp vụ được nêu. Trên phủ phụ thuộc đã xác định, mọi vế trái là siêu khóa của quan hệ tương ứng. Phép suy diễn từ phủ này không tạo ra phụ thuộc không tầm thường có vế trái không chứa khóa. Chỉ mục có điều kiện chỉ chứng minh duy nhất trong tập con tương ứng. Các nhánh XOR, cột vắng mặt ở nhánh không áp dụng và quy tắc giá lịch sử được xét riêng bên dưới. CHECK giới hạn miền, xác nhận liên bảng và việc chạy SQL thành công không tự chứng minh tập FD đầy đủ.

## Thay đổi cần giải thích khi vấn đáp

| Trước | Sau và lý do |
|---|---|
| 320 cột, gồm 20 cột sinh trong bảng | 298 cột cơ sở, 0 computed. Hai bảng nghiệp vụ bỏ mã tổng suy được từ mã hóa đơn phòng. 18 biểu thức hiển thị chuyển sang tám view đọc; hai cờ kỹ thuật của FK được bỏ. View thứ chín giải đơn bồi thường. |
| Bồi thường luôn nhập mã đơn dù căn cứ đã xác định đơn | Chỉ ghi ma_don_truc_tiep khi không căn cứ nào suy được đơn. Nếu cả hai trả về đơn thì phải cùng đơn. Phản hồi cấp lượt chỉ được bồi thường trên đơn của chính lượt đó. |
| Giờ giữ quyết định hạn và giờ đóng do hết hạn | Lưu luc_giu, lý do đóng và gio_dong_som khi đóng trước hạn. View trả hạn bằng giờ giữ cộng 30 phút và trả giờ kết thúc hiệu lực. Tại đúng phút 30 phòng hết bị giữ. |
| FK ghép dùng hai cờ sinh để buộc phương án đã có sự cố | FK đơn tới phương án và trigger kiểm sự cố khi thêm/sửa quyết định hoặc đổi phương án phía cha. Trigger bảo vệ căn cứ bồi thường ở cả hai phía. Khi đã xác nhận, trigger khóa nguồn cũ chạy trước các kiểm tra UPDATE khác. |
| Chỉ mục đo P1 đặt trên hạn sinh | Chuyển khóa đầu sang luc_giu. Khoảng hạn (mốc, mốc + 10 phút] tương ứng khoảng giờ giữ (mốc − 30 phút, mốc − 20 phút]. Cả hai biên bảo toàn dấu so sánh. |

BR38 bảo vệ giá và chính sách đã chốt theo sự kiện. Giả định giá lúc báo, giá lúc xác nhận, giá trên hóa đơn và giá hiện hành có thể khác nhau. Các biểu thức cố định đã biết trong cùng bản ghi được đưa ra view. Các khoản tiền đã thực nhận/phân bổ là sự kiện có thể có nhiều lần và không được suy từ giá danh mục. Nếu nhóm bổ sung quy tắc xác định duy nhất một thuộc tính đang được xem là độc lập, phải kiểm lại bảng tương ứng. Quy tắc quyết toán cuối kỳ đã chốt: mỗi hóa đơn phòng thuộc tối đa một hóa đơn tổng.

## Rà từng bảng

### BANG_GIA_PHONG

Khóa ứng viên: (ma_gia), (ma_hang, loai_dem, tu_ngay).

Cột cơ sở: ma_gia, ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat.

`ma_gia`, `(ma_hang, loai_dem, tu_ngay)`; không có FD từ một bộ phận khóa.

### BO_PHAN

Khóa ứng viên: (ma_bo_phan).

Cột cơ sở: ma_bo_phan, ten_bo_phan, trang_thai.

`ma_bo_phan`; thuộc tính danh mục theo mã bộ phận.

### BOI_THUONG_SU_CO

Khóa ứng viên: (ma_boi_thuong).

Cột cơ sở: ma_boi_thuong, ma_xu_ly_su_co, ma_phan_hoi, ma_don_truc_tiep, loai_ho_tro, gia_tri, ma_voucher, ly_do, trang_thai, ma_nv_duyet, luc_duyet.

Một căn cứ có thể được duyệt nhiều hỗ trợ. Khi căn cứ xác định đơn, đơn đích chỉ xuất hiện trong view. Khi cả hai căn cứ không xác định đơn, việc chọn đơn đích là thông tin riêng của lần bồi thường. Mã voucher duy nhất trong nhánh có voucher.

Duy nhất có điều kiện: (ma_voucher) khi ([ma_voucher] IS NOT NULL).

### CHANG_LUU_TRU

Khóa ứng viên: (ma_chang).

Cột cơ sở: ma_chang, ma_don, ma_phong, tu_dem, den_dem, don_gia_ap_dung, gio_vao_thuc_te, gio_ra_thuc_te, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong.

Giờ ra là sự kiện của chặng. Trạng thái chỉ xuất hiện ở view. Đơn giá là giá đã ghi của kỳ, không lấy giá hiện hành.

Duy nhất có điều kiện: (ma_don) khi ([gio_ra_thuc_te] IS NULL).

### CHI_TIET_CHUNG_TU_KHO

Khóa ứng viên: (ma_dong_kho).

Cột cơ sở: ma_dong_kho, ma_chung_tu, ma_vat_tu, so_luong.

`ma_dong_kho`; chưa có quy tắc một vật tư chỉ xuất hiện một lần trong một chứng từ.

### CHI_TIET_GOI

Khóa ứng viên: (ma_goi, ma_dich_vu).

Cột cơ sở: ma_goi, ma_dich_vu, so_luong_kem.

`(ma_goi, ma_dich_vu)`; phụ thuộc đầy đủ của `so_luong_kem` đã giải thích.

### CHI_TIET_HOA_DON_PHONG

Khóa ứng viên: (ma_dong_hd).

Cột cơ sở: ma_dong_hd, ma_hoa_don_phong, dien_giai, so_luong, don_gia, ma_phat_sinh, ma_xac_nhan_goi.

Các chỉ mục duy nhất theo từng loại dòng không nhận diện mọi dòng trong bảng. Giá và số lượng tính tiền thuộc dòng hóa đơn đã ghi. Loại dòng chỉ hiển thị ở view.

Duy nhất có điều kiện: (ma_phat_sinh) khi ([ma_phat_sinh] IS NOT NULL) · (ma_xac_nhan_goi) khi ([ma_xac_nhan_goi] IS NOT NULL) · (ma_hoa_don_phong) khi ([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL).

### CHI_TIET_HOA_DON_TONG

Khóa ứng viên: (ma_hoa_don_phong).

Cột cơ sở: ma_hoa_don_tong, ma_hoa_don_phong.

FD ma_hoa_don_phong → ma_hoa_don_tong có vế trái là khóa. Một tổng chứa nhiều hóa đơn phòng nên chiều ngược lại không đúng. Hóa đơn phòng chưa quyết toán chưa có dòng trong bảng này.

### CHUNG_TU_KHO

Khóa ứng viên: (ma_chung_tu).

Cột cơ sở: ma_chung_tu, loai_chung_tu, ly_do, ma_nv_lap, luc_lap, trang_thai, luc_ghi_so.

`ma_chung_tu`; tiêu đề chứng từ, không lặp dòng vật tư.

### DICH_VU

Khóa ứng viên: (ma_dich_vu).

Cột cơ sở: ma_dich_vu, ten_dich_vu, don_vi_tinh, co_tinh_phi, gia_hien_hanh, trang_thai.

`ma_dich_vu`; cờ tính phí giới hạn giá, không quyết định một đơn giá chung.

### DIEU_CHINH_HOA_DON

Khóa ứng viên: (ma_dieu_chinh).

Cột cơ sở: ma_dieu_chinh, ma_hoa_don_phong, so_tien_dieu_chinh, ly_do, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, trang_thai, ma_nv_duyet, thoi_diem_duyet, ma_boi_thuong.

`ma_dieu_chinh`; ghi một sự kiện điều chỉnh/duyệt, không mặc định một hóa đơn chỉ có một điều chỉnh.

### DON_DAT_PHONG

Khóa ứng viên: (ma_don).

Cột cơ sở: ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien, thoi_diem_dong, ly_do_dong, ma_nv_dong, hinh_thuc_tinh_gia, loai_ky_ap_dung, mien_coc_ap_dung.

Hạng được khách chấp nhận và phòng dự kiến là hai thông tin khác nhau. Quy tắc cọc/hoàn cố định theo loại kỳ và miễn cọc nằm ở view. Hình thức và chính sách chốt một lần theo BR38.

### GOI_LUU_TRU

Khóa ứng viên: (ma_goi).

Cột cơ sở: ma_goi, ma_hang, ten_goi, phien_ban, so_dem_co_dinh, gia_goi, trang_thai_mo_ban.

`ma_goi`; giá và phiên bản theo gói, chưa khai báo UNIQUE cho bộ hạng–tên–phiên bản.

### HANG_PHONG

Khóa ứng viên: (ma_hang).

Cột cơ sở: ma_hang, ten_hang, mo_ta, trang_thai.

`ma_hang`; thông tin mô tả hạng tập trung ở đây.

### HOA_DON_PHONG

Khóa ứng viên: (ma_hoa_don_phong), (ma_chang).

Cột cơ sở: ma_hoa_don_phong, ma_chang, luc_lap, ma_nv_chot, luc_chot.

Mỗi chặng có tối đa một hóa đơn (BR15). Cả mã chặng và mã hóa đơn đều nhận diện dòng. Trạng thái theo giờ chốt được trình bày ở view.

### HOA_DON_TONG

Khóa ứng viên: (ma_hoa_don_tong), (ma_giao_dich_thanh_toan).

Cột cơ sở: ma_hoa_don_tong, ma_luot, ma_giao_dich_thanh_toan, luc_thanh_toan, ma_nv_lap.

`ma_hoa_don_tong`, `ma_giao_dich_thanh_toan`; không lặp tổng tiền hay tên khách.

### KHACH_HANG

Khóa ứng viên: (ma_khach), (so_dien_thoai).

Cột cơ sở: ma_khach, ho_ten, so_dien_thoai, email, so_giay_to, sql_login, trang_thai.

`ma_khach`, `so_dien_thoai`; email, giấy tờ, SQL login chỉ duy nhất khi có giá trị†.

Duy nhất có điều kiện: (email) khi ([email] IS NOT NULL) · (so_giay_to) khi ([so_giay_to] IS NOT NULL) · (sql_login) khi ([sql_login] IS NOT NULL).

### KHOAN_COC

Khóa ứng viên: (ma_coc), (ma_giao_dich_coc).

Cột cơ sở: ma_coc, ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan.

`ma_coc`, `ma_giao_dich_coc`; một đơn có thể nhận nhiều lần.

### KHOAN_THU

Khóa ứng viên: (ma_khoan_thu), (ma_giao_dich_thu).

Cột cơ sở: ma_khoan_thu, ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu, ten_ben_tra.

`ma_khoan_thu`, `ma_giao_dich_thu`; người thực trả là dữ liệu thời điểm thu, không nhất thiết là khách.

### LICH_NGAY_LE

Khóa ứng viên: (ngay_le).

Cột cơ sở: ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan.

`ngay_le`; tên lễ không mặc định xác định nguồn hay một ngày duy nhất.

### LICH_SU_LIEN_HE

Khóa ứng viên: (ma_lien_he).

Cột cơ sở: ma_lien_he, ma_don, ma_le_tan, thoi_diem_lien_he, kenh_lien_he, ket_qua, ma_phuong_an, gio_hen_den, ghi_chu.

`ma_lien_he`; lưu một nguồn: phương án hoặc đơn trực tiếp.

### LUOT_GIU_PHONG

Khóa ứng viên: (ma_giu).

Cột cơ sở: ma_giu, ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, ma_goi, don_gia_dem_da_bao, muc_coc_da_bao, luc_khach_dong_y, gio_dong_som, ly_do_ket_thuc, gia_goi_da_bao.

Mã giữ xác định lần báo giá và lịch giữ. Các mốc, phòng và giá có thể khác nhau giữa nhiều lần giữ của một đơn. Hạn 30 phút và giờ kết thúc do hết hạn nằm ở view. Chỉ lưu giờ đóng sớm theo sự kiện thực tế.

Duy nhất có điều kiện: (ma_don) khi ([ly_do_ket_thuc]='XAC_NHAN_DAT').

### LUOT_LUU_TRU

Khóa ứng viên: (ma_luot).

Cột cơ sở: ma_luot, ma_khach.

`ma_luot → ma_khach`; không sao chép thuộc tính khách.

### NHAN_VIEN

Khóa ứng viên: (ma_nhan_vien).

Cột cơ sở: ma_nhan_vien, ho_ten, sql_login, trang_thai.

`ma_nhan_vien`; SQL login†; vai trò theo thời kỳ nằm ở bảng phân công.

Duy nhất có điều kiện: (sql_login) khi ([sql_login] IS NOT NULL).

### NHAT_KY_KIEM_TOAN

Khóa ứng viên: (ma_nhat_ky).

Cột cơ sở: ma_nhat_ky, thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien, ma_khach, hanh_dong, doi_tuong, khoa_ban_ghi, truoc_thay_doi, sau_thay_doi, ma_lien_ket_giao_dich.

`ma_nhat_ky`; tài khoản/nhân viên và nội dung trước/sau là dữ liệu của sự kiện, không giả định ánh xạ tài khoản bất biến qua thời gian.

### PHAN_BO_THU

Khóa ứng viên: (ma_khoan_thu, ma_hoa_don_phong).

Cột cơ sở: ma_khoan_thu, ma_hoa_don_phong, so_tien_phan_bo.

(ma_khoan_thu, ma_hoa_don_phong) → so_tien_phan_bo. Một khoản thu phân bổ cho nhiều phòng và một phòng nhận nhiều khoản thu, nên từng thành phần không xác định số tiền. Trước đây ma_hoa_don_phong → ma_hoa_don_tong gây lặp ở mọi dòng phân bổ cùng phòng. Nay FK một cột đến chi tiết quyết toán cho phép lấy đúng tổng bằng JOIN.

### PHAN_CONG_VAI_TRO

Khóa ứng viên: (ma_phan_cong).

Cột cơ sở: ma_phan_cong, ma_nhan_vien, ma_vai_tro, ma_bo_phan, tu_luc, den_luc, ma_nv_phan_cong.

`ma_phan_cong`; nhân viên có thể có nhiều phân công theo thời gian/bộ phận.

### PHAN_HOI

Khóa ứng viên: (ma_phan_hoi).

Cột cơ sở: ma_phan_hoi, ma_luot, ma_don, noi_dung, luc_gui, ma_nv_xu_ly, luc_tiep_nhan, ket_qua_xu_ly, luc_ket_thuc, ma_su_co.

Lượt hoặc đơn là hai bối cảnh XOR. Không lưu lượt khi đã chọn đơn. Mốc tiếp nhận/kết thúc xác định trạng thái ở view.

### PHAT_SINH_CHANG

Khóa ứng viên: (ma_phat_sinh).

Cột cơ sở: ma_phat_sinh, ma_chang, ma_dich_vu, ma_dong_kho, so_luong, don_gia_ap_dung, thuoc_goi, tinh_phi, thoi_diem_su_dung, ma_nv_ghi_nhan, trang_thai, luc_xac_nhan.

`ma_phat_sinh`; mã dòng kho†, dịch vụ hoặc dòng kho. Giá dịch vụ ghi nhận không phải giá danh mục hiện tại.

Duy nhất có điều kiện: (ma_dong_kho) khi ([ma_dong_kho] IS NOT NULL).

### PHONG

Khóa ứng viên: (ma_phong), (so_phong).

Cột cơ sở: ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh.

`ma_phong`, `so_phong`; chỉ giữ FK hạng; việc đang ở được tra theo lịch.

### PHUONG_AN_DOI_PHONG

Khóa ứng viên: (ma_phuong_an).

Cột cơ sở: ma_phuong_an, ma_don_truc_tiep, ma_yeu_cau_doi, ma_su_co, ma_phong_de_xuat, tu_ngay_de_xuat, den_ngay_de_xuat, ma_goi_de_xuat, don_gia_dem_de_xuat, ma_nv_de_xuat, luc_de_xuat, ket_qua_phan_hoi, luc_phan_hoi, ket_qua_ap_dung, luc_xu_ly, ma_nv_xu_ly, ly_do_khong_ap_dung, gia_goi_de_xuat.

Nguồn XOR giữa yêu cầu và đơn trực tiếp. Giá đề xuất và mốc kỳ là ảnh chụp của phương án. Tổng và hình thức suy từ giá, ngày và gói nằm ở view.

### SU_CO_PHONG

Khóa ứng viên: (ma_su_co).

Cột cơ sở: ma_su_co, ma_phong, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, mo_ta, trang_thai.

`ma_su_co`; một phòng có nhiều sự cố theo thời gian.

### VAI_TRO

Khóa ứng viên: (ma_vai_tro).

Cột cơ sở: ma_vai_tro, ten_vai_tro, mo_ta.

`ma_vai_tro`; thuộc tính danh mục.

### VAN_HANH_PHONG

Khóa ứng viên: (ma_phieu_vh).

Cột cơ sở: ma_phieu_vh, ma_phong, ma_phong_dich, ma_chang, ma_chang_dich, ma_su_co, ma_phieu_ban_giao, ma_nv_lap, luc_lap, lan_ban_giao, luc_ban_giao, ngay_doi_lich, loai_chan, tu_ngay, den_ngay, trang_thai, ma_nv_phu_trach, ma_nv_hoan_tat, luc_hoan_tat, ghi_chu.

Ba loại phiếu có khóa điều kiện khác nhau. Số lần bàn giao cần cả mã chặng. Phòng thực tế có thể đổi bên trong chặng gói. Loại phiếu và loại bàn giao được suy ở view.

Duy nhất có điều kiện: (ma_chang, lan_ban_giao) khi ([ma_chang] IS NOT NULL) · (ma_phieu_ban_giao) khi ([ma_phieu_ban_giao] IS NOT NULL).

### VAT_TU

Khóa ứng viên: (ma_vat_tu).

Cột cơ sở: ma_vat_tu, ten_vat_tu, don_vi_tinh, co_tinh_phi, gia_ban_hien_hanh, so_luong_ton, trang_thai.

`ma_vat_tu`; tồn là số tổng tích lũy cần khớp sổ kho, không phải FD từ một cột không khóa trong cùng bảng.

### XAC_NHAN_DON

Khóa ứng viên: (ma_xac_nhan), (ma_don, lan_xac_nhan).

Cột cơ sở: ma_xac_nhan, ma_don, lan_xac_nhan, ma_giu, ma_phuong_an, luc_xac_nhan, ma_nv_xac_nhan, gio_check_in_thong_bao, ma_goi, don_gia_dem_chot, tong_gia_chot, muc_coc_chot.

`ma_xac_nhan`, `(ma_don, lan_xac_nhan)`; mã giữ hoặc mã phương án chỉ duy nhất trong nhánh tương ứng†. Giá/giờ đã chốt có thể đổi giữa lần xác nhận, không phụ thuộc chỉ `ma_don`.

Duy nhất có điều kiện: (ma_giu) khi ([ma_giu] IS NOT NULL) · (ma_phuong_an) khi ([ma_phuong_an] IS NOT NULL).

### XU_LY_COC

Khóa ứng viên: (ma_xu_ly_coc), (ma_giao_dich_xu_ly).

Cột cơ sở: ma_xu_ly_coc, ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly, ma_xac_nhan, ma_hoa_don_phong.

`ma_xu_ly_coc`, `ma_giao_dich_xu_ly`; một khoản cọc có thể xử lý nhiều phần. Với CAN_TRU, hóa đơn phòng xác định hóa đơn tổng qua chi tiết quyết toán. Lưu cả hai sẽ tạo phụ thuộc bắc cầu từ khóa giao dịch qua hóa đơn phòng. Chỉ lưu FK hóa đơn phòng; HOAN và GIU_LAI để trống FK.

### XU_LY_SU_CO

Khóa ứng viên: (ma_xu_ly_su_co).

Cột cơ sở: ma_xu_ly_su_co, ma_su_co, ma_phuong_an, ma_nv_quyet_dinh, luc_quyet_dinh, noi_dung_xu_ly.

Một sự cố có thể có nhiều quyết định. Ghi đúng một nguồn: sự cố trực tiếp hoặc phương án có sự cố. Không còn cờ hằng. FK và trigger hai phía kiểm nguồn.

### YEU_CAU_THAY_DOI

Khóa ứng viên: (ma_yeu_cau_doi).

Cột cơ sở: ma_yeu_cau_doi, ma_don, loai_yeu_cau, mo_ta_nhu_cau, trang_thai_yc, thoi_diem_tao.

`ma_yeu_cau_doi`; một đơn có thể có nhiều yêu cầu.

## Kiểm chứng nền trước khi đổi khóa quyết toán

Chạy 001, 002, 003 bằng ba lần gọi sqlcmd riêng với -b -f 65001 -C trên máy .\MSSQLSERVER01. Ba chế độ fixture, test ghi và benchmark đều hoàn thành. Chữ ký lược đồ VD-3NF-1 tách biệt với bo-ba.

- Fixture so bằng EXCEPT hai chiều trên các cột công khai của 39 bảng, ngoại trừ hai cờ kỹ thuật đã bỏ. Không có dòng khác. Toàn bộ kết quả 003 mặc định (gồm 20 Q) trùng cả SHA-256 với lần chạy bo-ba độc lập.
- Benchmark mỗi bản có 100.000 đơn và 100.000 lượt giữ. Thứ tự cấp IDENTITY khi INSERT SELECT không được cam kết; so theo mã đơn tự tăng giữa hai DB độc lập cho kết quả khác. So theo mã lượt, bỏ IDENTITY của đơn và lần giữ, các thuộc tính đơn và giá trị giữ công khai khớp. Mỗi lượt benchmark có đúng một đơn, mỗi đơn có đúng một lần giữ.
- P1/P2/P3 dùng cùng dữ liệu và tham số trước/sau chỉ mục. Logical reads trên bảng đích lần lượt 1197 → 2, 824 → 2, 1197 → 10. XML actual plan và IO/TIME trong log benchmark.
- Chạy chế độ test của 003: các ca có sẵn và nhóm KT-3NF đều PASS, gồm chặn căn cứ khác đơn, nguồn nhập trùng/thiếu, sai lượt, đổi nguồn cha, và giữ đúng biên 30 phút. Ca hai kết nối độc lập: A gắn phản hồi vào bồi thường trong giao dịch chưa commit, B đổi đơn của phản hồi. B phải chờ, sau commit nhận lỗi 54105, đơn đã giải vẫn là 1.
- 004 dựng thành công phần minh họa hai phiên, 005 thử quyền thành công. 006 chạy bằng bản sao thay riêng tên DB đích sang QA, xác minh bản ghi 1 → 0 → 1 sau khôi phục. Không chạy lại hai phiên minh họa giữ phòng cũ của 004.
- Phạm vi kết luận là chuẩn hóa dưới các giả định nghiệp vụ ở từng bảng. Ma trận thực thi đủ 41 BR là phần đánh giá riêng.

Nguồn: [đặc tả nghiệp vụ](../../../docs/requirements.md), [ma trận minh chứng Chương 4](../../../docs/bao-cao/Minh_Chung_Rang_Buoc_Nghiep_Vu_Chuong_4.md), [DDL ứng viên](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/3f8cc5a9195c064e559a1447a1bc792d1a8d3adc/database/van-dap/bo-ba/001_Luoc_Do_Chung.sql), [các ca kiểm thử](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/3f8cc5a9195c064e559a1447a1bc792d1a8d3adc/database/van-dap/bo-ba/003_Nghiep_Vu_Chung.sql).

## Quyết toán cuối kỳ — phiên bản VD-3NF-2

Luật mới chỉ tạo một phụ thuộc mới trên các thuộc tính hiện có: ma_hoa_don_phong → ma_hoa_don_tong ở tập hóa đơn đã quyết toán. Rà cột của 39 bảng cho thấy chỉ CHI_TIET_HOA_DON_TONG, PHAN_BO_THU và XU_LY_COC trước đây cùng mang hai mã. HOA_DON_TONG lưu khóa của chính nó. Các bảng khác không cần đổi khóa do quyết định này. Phân rã bảo toàn dữ liệu: dòng phân bổ nối đúng một chi tiết qua FK bắt buộc; xử lý cọc nối đúng một chi tiết ở nhánh cấn, dùng LEFT JOIN nếu cần hiển thị cả hoàn/giữ.

Nhóm KT-QUYET-TOAN trong 003 kiểm tra một hóa đơn phòng bị từ chối khi thêm vào tổng thứ hai; cấn thiếu đích, cấn vào hóa đơn chưa có trong chi tiết và hoàn/giữ có đích đều bị chặn. Ca dương dùng hai khoản thu cùng phân bổ vào một hóa đơn phòng và cùng một tổng có hai hóa đơn phòng. Phép thử xác nhận quan hệ khóa, không chứng minh các giới hạn lũy kế tiền.
