# Từ điển ứng viên 3NF

39 bảng, 298 cột cơ sở. Các biểu thức hiển thị và ràng buộc nguồn được giải thích trong [chứng minh 3NF](Chung_Minh_3NF.md). DDL 001 là nguồn chính xác của CHECK, FK và chỉ mục.


### KHACH_HANG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_khach` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã nội bộ của khách. | `1` |
| `ho_ten` | `nvarchar(150)` | `NOT NULL` | Họ tên khách dùng để nhận diện hồ sơ. | `N'Nguyễn Khách Mẫu'` |
| `so_dien_thoai` | `varchar(20)` | `NOT NULL` · duy nhất · `UQ_KHACH_HANG_so_dien_thoai` | Số liên hệ của khách, lưu dạng chuỗi để giữ số 0 đầu. | `'0900000001'` |
| `email` | `nvarchar(254)` | `NULL` · duy nhất có lọc · `UX_KHACH_HANG_email` | Địa chỉ thư điện tử nếu khách cung cấp. | `N'khach.mau@example.com'` |
| `so_giay_to` | `nvarchar(50)` | `NULL` · duy nhất có lọc · `UX_KHACH_HANG_so_giay_to` | Mã giấy tờ nhận dạng nếu được ghi. | `N'GIAY-TO-MAU-01'` |
| `sql_login` | `sysname` | `NULL` · duy nhất có lọc · `UX_KHACH_HANG_sql_login` | Tên tài khoản SQL được gắn với hồ sơ khách nếu có. | `N'khach_mau'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · CHECK `CK_KHACH_HANG_trang_thai` | Tình trạng hồ sơ hoạt động hoặc vô hiệu. | `'HOAT_DONG'` |

### PHAN_HOI

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_phan_hoi` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã phản hồi của khách. | `1` |
| `ma_luot` | `int` | `NULL` · FK → `LUOT_LUU_TRU.ma_luot` | Mã lượt khi phản hồi xét trên cả lượt. Bỏ trống khi phản hồi theo đơn. | `NULL` |
| `ma_don` | `int` | `NULL` · FK → `DON_DAT_PHONG.ma_don` | Mã đơn chịu ảnh hưởng khi khách xác định được đơn. | `1` |
| `noi_dung` | `nvarchar(2000)` | `NOT NULL` · CHECK `CK_PHAN_HOI_noi_dung` | Nội dung khách gửi. | `N'Khóa cửa hoạt động chậm'` |
| `luc_gui` | `datetime2(0)` | `NOT NULL` | Thời điểm khách gửi phản hồi. | `'2026-12-07T11:00:00'` |
| `ma_nv_xu_ly` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên tiếp nhận hoặc xử lý phản hồi. | `1` |
| `luc_tiep_nhan` | `datetime2(0)` | `NULL` | Thời điểm phản hồi được tiếp nhận. | `'2026-12-07T11:10:00'` |
| `ket_qua_xu_ly` | `nvarchar(2000)` | `NULL` | Kết quả xử lý đã ghi khi hoàn tất. | `N'Đã giải thích và chuyển đề nghị hỗ trợ'` |
| `luc_ket_thuc` | `datetime2(0)` | `NULL` | Thời điểm hoàn tất xử lý phản hồi. | `'2026-12-07T11:30:00'` |
| `ma_su_co` | `int` | `NULL` · FK → `SU_CO_PHONG.ma_su_co` | Sự cố phòng đã biết có liên quan đến phản hồi, nếu có. | `1` |

### YEU_CAU_THAY_DOI

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_yeu_cau_doi` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã yêu cầu thay đổi. | `1` |
| `ma_don` | `int` | `NOT NULL` · FK → `DON_DAT_PHONG.ma_don` | Đơn mà khách yêu cầu thay đổi. | `1` |
| `loai_yeu_cau` | `varchar(24)` | `NOT NULL` · CHECK `CK_YEU_CAU_THAY_DOI_loai` | Loại yêu cầu đổi ngày, đổi hạng, đổi phòng hoặc đổi nhiều thông tin. | `'DOI_PHONG'` |
| `mo_ta_nhu_cau` | `nvarchar(1000)` | `NULL` | Nội dung nhu cầu khách gửi thêm. | `N'Muốn đổi sang phòng yên tĩnh'` |
| `trang_thai_yc` | `varchar(24)` | `NOT NULL` · `DEFAULT ('CHO_XU_LY')` · CHECK `CK_YEU_CAU_THAY_DOI_trang_thai` | Tình trạng xử lý yêu cầu thay đổi. | `'TU_CHOI'` |
| `thoi_diem_tao` | `datetime2(0)` | `NOT NULL` | Thời điểm ghi nhận yêu cầu. | `'2026-12-06T08:00:00'` |

### LUOT_LUU_TRU

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_luot` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lượt dùng để nhóm các đơn cùng đợt ở. | `1` |
| `ma_khach` | `int` | `NOT NULL` · FK → `KHACH_HANG.ma_khach` | Khách đứng tên lượt lưu trú. | `1` |

### DON_DAT_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_don` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã đơn đặt phòng. | `1` |
| `ma_luot` | `int` | `NOT NULL` · FK → `LUOT_LUU_TRU.ma_luot` | Lượt lưu trú mà đơn thuộc về. | `1` |
| `ma_hang` | `int` | `NOT NULL` · FK → `HANG_PHONG.ma_hang` | Hạng phòng đã đặt của đơn. | `1` |
| `ngay_den` | `date` | `NOT NULL` | Ngày đến dự kiến của kỳ đặt, được tính vào khoảng ở. | `'2026-12-04'` |
| `ngay_di` | `date` | `NOT NULL` | Ngày rời phòng dự kiến, là đầu mút không tính đêm. | `'2026-12-07'` |
| `trang_thai` | `varchar(24)` | `NOT NULL` · `DEFAULT ('CHO_XEP')` · CHECK `CK_DON_DAT_PHONG_trang_thai` | Trạng thái xử lý của đơn, mặc định chờ xếp. | `'DA_TRA'` |
| `ma_phong_du_kien` | `int` | `NULL` · FK → `PHONG.ma_phong` | Phòng dự kiến giao cho đơn. Phải có khi DA_XAC_NHAN. | `1` |
| `thoi_diem_dong` | `datetime2(0)` | `NULL` | Thời điểm đóng đơn khi đã trả, đã hủy hoặc no-show. | `'2026-12-07T10:15:00'` |
| `ly_do_dong` | `varchar(50)` | `NULL` | Mã hoặc nội dung lý do đóng đơn theo luồng nghiệp vụ. | `'TRA_PHONG'` |
| `ma_nv_dong` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ghi đóng đơn nếu có. | `1` |
| `hinh_thuc_tinh_gia` | `varchar(12)` | `NULL` · CHECK `CK_DON_DAT_PHONG_hinh_thuc_gia` | Hình thức giá theo đêm hoặc gói đã chốt trên đơn. | `'THEO_DEM'` |
| `loai_ky_ap_dung` | `varchar(12)` | `NULL` | Loại kỳ thường hoặc lễ đã chốt để suy chính sách cọc và hoàn. | `'THUONG'` |
| `mien_coc_ap_dung` | `bit` | `NULL` | Quyết định miễn cọc đã chốt. 1 cho miễn cọc kỳ thường, 0 cho có cọc, NULL khi chưa chốt. | `0` |

### CHANG_LUU_TRU

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_chang` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã chặng lưu trú. | `1` |
| `ma_don` | `int` | `NOT NULL` · duy nhất có lọc · `UX_CHANG_LUU_TRU_don_dang_su_dung` · FK → `DON_DAT_PHONG.ma_don` | Đơn mà chặng phục vụ. | `1` |
| `ma_phong` | `int` | `NOT NULL` · FK → `PHONG.ma_phong` | Phòng dùng khi mở chặng. Với đổi trong kỳ gói, phòng đang ở cần đối chiếu bàn giao. | `1` |
| `tu_dem` | `date` | `NOT NULL` | Ngày đầu tính đêm của chặng. | `'2026-12-04'` |
| `den_dem` | `date` | `NOT NULL` | Đầu mút cuối của khoảng tính đêm, không tính đêm bắt đầu vào ngày này. | `'2026-12-07'` |
| `don_gia_ap_dung` | `decimal(19,0)` | `NULL` · CHECK `CK_CHANG_LUU_TRU_don_gia` | Đơn giá đêm đã chốt riêng cho chặng theo đêm. Theo nghiệp vụ, chặng gói để trống. | `600000` |
| `gio_vao_thuc_te` | `datetime2(0)` | `NOT NULL` | Thời điểm khách bắt đầu chặng thực tế. | `'2026-12-04T14:00:00'` |
| `gio_ra_thuc_te` | `datetime2(0)` | `NULL` | Thời điểm kết thúc chặng thực tế nếu đã đóng. | `'2026-12-07T09:45:00'` |
| `hinh_thuc_bat_dau` | `varchar(16)` | `NOT NULL` | Cách bắt đầu chặng, ví dụ nhận trực tiếp, từ xa, chuyển phòng hoặc gia hạn. | `'TRUC_TIEP'` |
| `ma_nv_mo` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên mở chặng. | `1` |
| `ma_nv_dong` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên đóng chặng nếu chặng đã kết thúc. | `1` |

### LUOT_GIU_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_giu` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lượt giữ phòng tạm. | `1` |
| `ma_don` | `int` | `NOT NULL` · duy nhất có lọc · `UX_LUOT_GIU_PHONG_don_xac_nhan` · FK → `DON_DAT_PHONG.ma_don` | Đơn được giữ phòng. | `1` |
| `ma_phong` | `int` | `NOT NULL` · FK → `PHONG.ma_phong` | Phòng được giữ tạm. | `1` |
| `ngay_den_giu` | `date` | `NOT NULL` | Ngày đầu kỳ phòng được giữ. | `'2026-12-04'` |
| `ngay_di_giu` | `date` | `NOT NULL` | Ngày kết thúc kỳ phòng được giữ, không tính đêm bắt đầu vào ngày này. | `'2026-12-07'` |
| `ma_le_tan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Lễ tân thao tác giữ phòng. | `1` |
| `luc_giu` | `datetime2(0)` | `NOT NULL` | Mốc bắt đầu giữ tạm. | `'2026-12-01T10:00:00'` |
| `ma_goi` | `int` | `NULL` · FK → `GOI_LUU_TRU.ma_goi` | Phiên bản gói dùng để báo giá, nếu báo theo gói. | `NULL` |
| `don_gia_dem_da_bao` | `decimal(19,0)` | `NULL` | Đơn giá một đêm đã báo, giữ giá lịch sử của lượt giữ. | `600000` |
| `muc_coc_da_bao` | `decimal(19,0)` | `NOT NULL` | Số tiền yêu cầu cọc đã báo cho khách, tính bằng VND. | `540000` |
| `luc_khach_dong_y` | `datetime2(0)` | `NULL` | Thời điểm khách đồng ý điều kiện giữ và đặt đã được báo. | `'2026-12-01T10:05:00'` |
| `gio_dong_som` | `datetime2(0)` | NULL, CHECK theo lý do và hạn 30 phút | Giờ đóng thực tế trước hạn. Khi hết hạn, giờ hiệu lực được tính trong view. | `2026-12-04T19:50:00` |
| `ly_do_ket_thuc` | `varchar(50)` | `NULL` | Lý do kết thúc giữ. XAC_NHAN_DAT ghi nhận chuyển từ giữ tạm sang đặt. | `'XAC_NHAN_DAT'` |
| `gia_goi_da_bao` | `decimal(19,0)` | `NULL` | Giá gói đã báo của lượt giữ nếu có mã gói. Giá danh mục thay đổi không cập nhật khoản đã báo. | `NULL` |

### PHUONG_AN_DOI_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_phuong_an` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã phương án báo cho khách. | `1` |
| `ma_don_truc_tiep` | `int` | NULL, FK đơn, XOR với mã yêu cầu | Đơn khi lễ tân lập phương án trực tiếp. | `2` |
| `ma_yeu_cau_doi` | `int` | NULL, FK yêu cầu, XOR với đơn trực tiếp | Khi có yêu cầu, tra mã đơn qua yêu cầu. | `1` |
| `ma_su_co` | `int` | `NULL` · FK → `SU_CO_PHONG.ma_su_co` | Sự cố mà phương án có thể xử lý, nếu có. Một sự cố có thể có nhiều phương án. | `1` |
| `ma_phong_de_xuat` | `int` | `NOT NULL` · FK → `PHONG.ma_phong` | Phòng dự kiến giao nếu phương án được áp dụng. | `1` |
| `tu_ngay_de_xuat` | `date` | `NOT NULL` | Ngày đến trong kỳ được đề xuất. | `'2026-12-04'` |
| `den_ngay_de_xuat` | `date` | `NOT NULL` | Ngày đi trong kỳ được đề xuất. | `'2026-12-07'` |
| `ma_goi_de_xuat` | `int` | `NULL` · FK → `GOI_LUU_TRU.ma_goi` | Phiên bản gói nếu báo giá phương án theo gói. | `NULL` |
| `don_gia_dem_de_xuat` | `decimal(19,0)` | `NULL` | Đơn giá đêm đã báo cho phương án theo đêm. | `600000` |
| `ma_nv_de_xuat` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên lập phương án. | `1` |
| `luc_de_xuat` | `datetime2(0)` | `NOT NULL` | Thời điểm phương án được báo hoặc lập. | `'2026-12-06T09:00:00'` |
| `ket_qua_phan_hoi` | `varchar(24)` | `NULL` | Kết quả khách đồng ý hoặc từ chối phương án. | `'TU_CHOI'` |
| `luc_phan_hoi` | `datetime2(0)` | `NULL` | Thời điểm khách phản hồi về phương án. | `'2026-12-06T09:30:00'` |
| `ket_qua_ap_dung` | `varchar(24)` | `NULL` | Kết quả thực hiện phương án sau khi xử lý. | `'KHONG_AP_DUNG'` |
| `luc_xu_ly` | `datetime2(0)` | `NULL` | Thời điểm xác định kết quả áp dụng. | `'2026-12-06T09:35:00'` |
| `ma_nv_xu_ly` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên xử lý việc áp dụng phương án. | `1` |
| `ly_do_khong_ap_dung` | `nvarchar(1000)` | `NULL` | Lý do phương án không được áp dụng. | `N'Khách chọn giữ phòng hiện tại'` |
| `gia_goi_de_xuat` | `decimal(19,0)` | `NULL` | Giá đã báo cho phương án theo gói, tính bằng VND. | `NULL` |

### LICH_SU_LIEN_HE

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_lien_he` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lần liên hệ. | `1` |
| `ma_don` | `int` | `NULL` · FK → `DON_DAT_PHONG.ma_don` | Đơn được liên hệ trực tiếp, ví dụ khi khách báo đến muộn. Để trống khi theo phương án. | `1` |
| `ma_le_tan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Lễ tân thực hiện lần liên hệ. | `1` |
| `thoi_diem_lien_he` | `datetime2(0)` | `NOT NULL` | Thời điểm liên hệ. | `'2026-12-04T16:00:00'` |
| `kenh_lien_he` | `varchar(24)` | `NOT NULL` | Kênh liên hệ sử dụng để trao đổi với khách. | `'DIEN_THOAI'` |
| `ket_qua` | `varchar(40)` | `NOT NULL` | Kết quả trao đổi, ví dụ HEN_DEN khi khách báo giờ đến. | `'HEN_DEN'` |
| `ma_phuong_an` | `int` | `NULL` · FK → `PHUONG_AN_DOI_PHONG.ma_phuong_an` | Phương án làm căn cứ liên hệ. Khi có cột này thì tra đơn qua phương án. | `NULL` |
| `gio_hen_den` | `datetime2(0)` | `NULL` | Giờ khách hẹn đến nếu kết quả liên hệ là HEN_DEN. | `'2026-12-04T18:00:00'` |
| `ghi_chu` | `nvarchar(1000)` | `NULL` | Nội dung bổ sung từ lần liên hệ. | `N'Khách báo có thể đến lúc 18 giờ'` |

### XAC_NHAN_DON

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_xac_nhan` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã bản xác nhận để tra điều khoản và đối chiếu cọc. | `1` |
| `ma_don` | `int` | `NOT NULL` · FK → `DON_DAT_PHONG.ma_don` · thành phần FK ghép · `FK_XAC_NHAN_DON_GIU` | Đơn mà bản xác nhận thuộc về. | `1` |
| `lan_xac_nhan` | `int` | `NOT NULL` | Số thứ tự của phiên bản xác nhận trong một đơn. | `1` |
| `ma_giu` | `int` | `NULL` · duy nhất có lọc · `UX_XAC_NHAN_DON_ma_giu` · thành phần FK ghép · `FK_XAC_NHAN_DON_GIU` | Lượt giữ làm căn cứ xác nhận đặt lần đầu. | `1` |
| `ma_phuong_an` | `int` | `NULL` · duy nhất có lọc · `UX_XAC_NHAN_DON_ma_phuong_an` | Phương án đã đồng ý làm căn cứ các lần xác nhận lại. | `NULL` |
| `luc_xac_nhan` | `datetime2(0)` | `NOT NULL` | Mốc lễ tân chốt phiên bản xác nhận. | `'2026-12-01T10:10:00'` |
| `ma_nv_xac_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên lập bản xác nhận. | `1` |
| `gio_check_in_thong_bao` | `datetime2(0)` | `NOT NULL` | Giờ nhận phòng đã báo cho khách, dùng đối chiếu phiên bản và mốc hoàn theo nghiệp vụ. | `'2026-12-04T14:00:00'` |
| `ma_goi` | `int` | `NULL` · FK → `GOI_LUU_TRU.ma_goi` | Phiên bản gói đã chốt nếu bản xác nhận theo gói. | `NULL` |
| `don_gia_dem_chot` | `decimal(19,0)` | `NULL` · CHECK `CK_XAC_NHAN_DON_don_gia_dem` | Đơn giá một đêm đã chốt ở bản xác nhận theo đêm. | `600000` |
| `tong_gia_chot` | `decimal(19,0)` | `NOT NULL` | Tổng giá đã được chốt tại lần xác nhận, tính bằng VND. | `1800000` |
| `muc_coc_chot` | `decimal(19,0)` | `NOT NULL` | Số tiền cọc yêu cầu đã chốt cho phiên bản, tính bằng VND. | `540000` |

### DICH_VU

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_dich_vu` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã dịch vụ. | `1` |
| `ten_dich_vu` | `nvarchar(150)` | `NOT NULL` | Tên dịch vụ trên danh mục. | `N'Bữa sáng'` |
| `don_vi_tinh` | `nvarchar(30)` | `NOT NULL` | Đơn vị dùng để ghi số lượng dịch vụ. | `N'suất'` |
| `co_tinh_phi` | `bit` | `NOT NULL` | Cờ cho biết dịch vụ có giá tính phí ở danh mục. | `1` |
| `gia_hien_hanh` | `decimal(19,0)` | `NULL` · CHECK `CK_DICH_VU_gia` | Đơn giá hiện hành của dịch vụ, tính bằng VND. | `80000` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Tình trạng sử dụng của dịch vụ. | `'HOAT_DONG'` |

### CHUNG_TU_KHO

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_chung_tu` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã chứng từ kho. | `1` |
| `loai_chung_tu` | `varchar(12)` | `NOT NULL` · CHECK `CK_CHUNG_TU_KHO_loai` | Phân biệt nhập và xuất vật tư. | `'NHAP'` |
| `ly_do` | `nvarchar(1000)` | `NOT NULL` · CHECK `CK_CHUNG_TU_KHO_ly_do` | Căn cứ hoặc lý do nhập, xuất kho. | `N'Nhập khăn từ lô mẫu'` |
| `ma_nv_lap` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên lập chứng từ. | `1` |
| `luc_lap` | `datetime2(0)` | `NOT NULL` | Thời điểm lập chứng từ kho. | `'2026-12-01T08:00:00'` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Trạng thái ghi sổ của chứng từ. CHECK yêu cầu thời điểm ghi sổ khi là DA_GHI_SO. | `'DA_GHI_SO'` |
| `luc_ghi_so` | `datetime2(0)` | `NULL` | Thời điểm chứng từ được ghi sổ. | `'2026-12-01T08:30:00'` |

### SU_CO_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_su_co` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã sự cố phòng. | `1` |
| `ma_phong` | `int` | `NOT NULL` · FK → `PHONG.ma_phong` | Phòng xảy ra sự cố. | `1` |
| `ma_nv_ghi_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ghi nhận sự cố. | `1` |
| `thoi_diem_ghi_nhan` | `datetime2(0)` | `NOT NULL` | Thời điểm ghi nhận sự cố. | `'2026-12-05T09:00:00'` |
| `mo_ta` | `nvarchar(1000)` | `NOT NULL` | Mô tả hiện tượng được ghi nhận. | `N'Khóa cửa cần kiểm tra'` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Tình trạng xử lý của sự cố. | `'DANG_XU_LY'` |

### VAN_HANH_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_phieu_vh` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã phiếu vận hành. | `1` |
| `ma_phong` | `int` | `NULL` · FK → `PHONG.ma_phong` | Phòng nguồn được ghi trực tiếp khi bàn giao hoặc bảo trì không lấy phòng qua sự cố. | `NULL` |
| `ma_phong_dich` | `int` | `NULL` · FK → `PHONG.ma_phong` | Phòng khách chuyển đến trong phiếu chuyển phòng. | `NULL` |
| `ma_chang` | `int` | `NULL` · FK → `CHANG_LUU_TRU.ma_chang` | Chặng nguồn bắt buộc trên phiếu bàn giao. | `1` |
| `ma_chang_dich` | `int` | `NULL` · FK → `CHANG_LUU_TRU.ma_chang` | Chặng đích trong nhánh chuyển phòng. Theo nghiệp vụ, chuyển trong kỳ gói giữ cùng chặng. | `NULL` |
| `ma_su_co` | `int` | `NULL` · FK → `SU_CO_PHONG.ma_su_co` | Sự cố được dùng để tra phòng nguồn khi bàn giao hoặc bảo trì. | `1` |
| `ma_phieu_ban_giao` | `int` | `NULL` · duy nhất có lọc · `UX_VAN_HANH_PHONG_phieu_don` · FK → `VAN_HANH_PHONG.ma_phieu_vh` | Phiếu bàn giao được tham chiếu để xác định phòng của phiếu dọn. | `NULL` |
| `ma_nv_lap` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên lập phiếu vận hành. | `1` |
| `luc_lap` | `datetime2(0)` | `NOT NULL` | Thời điểm lập phiếu. | `'2026-12-07T09:45:00'` |
| `lan_ban_giao` | `int` | `NULL` | Số thứ tự lần bàn giao trong chặng, là số dương. | `1` |
| `luc_ban_giao` | `datetime2(0)` | `NULL` | Thời điểm bàn giao thực tế. | `'2026-12-07T09:45:00'` |
| `ngay_doi_lich` | `date` | `NULL` | Ngày bắt đầu chặn phòng đích khi chuyển phòng. | `NULL` |
| `loai_chan` | `varchar(16)` | `NULL` | Loại chặn bảo trì thường hoặc khẩn cấp. Phiếu khác để trống. | `NULL` |
| `tu_ngay` | `date` | `NULL` | Ngày bắt đầu chặn phòng bảo trì, có tính ngày này. | `NULL` |
| `den_ngay` | `date` | `NULL` | Ngày hết chặn bảo trì, không tính ngày này. | `NULL` |
| `trang_thai` | `varchar(20)` | `NULL` | Tình trạng dọn hoặc bảo trì. Phiếu bàn giao để trống. | `NULL` |
| `ma_nv_phu_trach` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên được phân công dọn phòng, nếu có. | `NULL` |
| `ma_nv_hoan_tat` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên thực hiện thao tác hoàn tất khi phiếu đã kết thúc. | `NULL` |
| `luc_hoan_tat` | `datetime2(0)` | `NULL` | Thời điểm hoàn tất, đi cùng mã người hoàn tất. | `NULL` |
| `ghi_chu` | `nvarchar(1000)` | `NULL` | Nội dung bổ sung về phiếu. Phiếu bảo trì phải ghi lý do. | `N'Bàn giao khi trả phòng'` |

### VAT_TU

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_vat_tu` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã vật tư trong kho. | `1` |
| `ten_vat_tu` | `nvarchar(150)` | `NOT NULL` | Tên vật tư trong danh mục. | `N'Khăn tắm'` |
| `don_vi_tinh` | `nvarchar(30)` | `NOT NULL` | Đơn vị tồn và giao dịch kho. | `N'cái'` |
| `co_tinh_phi` | `bit` | `NOT NULL` | Cờ vật tư thuộc nhóm có thể tính phí cho khách. | `0` |
| `gia_ban_hien_hanh` | `decimal(19,0)` | `NULL` · CHECK `CK_VAT_TU_gia` | Giá bán hiện hành nếu cần tính phí cho vật tư. | `NULL` |
| `so_luong_ton` | `decimal(12,3)` | `NOT NULL` · `DEFAULT ((0))` · CHECK `CK_VAT_TU_so_luong_ton` | Số lượng tồn được ghi sổ, mặc định bằng 0. | `10.000` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Tình trạng hiện hành của loại vật tư. | `'HOAT_DONG'` |

### CHI_TIET_CHUNG_TU_KHO

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_dong_kho` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã của dòng trên chứng từ kho. | `1` |
| `ma_chung_tu` | `int` | `NOT NULL` · FK → `CHUNG_TU_KHO.ma_chung_tu` | Chứng từ nhập hoặc xuất chứa dòng này. | `1` |
| `ma_vat_tu` | `int` | `NOT NULL` · FK → `VAT_TU.ma_vat_tu` | Vật tư được ghi nhận ở dòng. | `1` |
| `so_luong` | `decimal(12,3)` | `NOT NULL` · CHECK `CK_CHI_TIET_CHUNG_TU_KHO_so_luong` | Số lượng nhập hoặc xuất trên dòng. Hướng nhập/xuất lấy từ chứng từ. | `10.000` |

### PHAT_SINH_CHANG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_phat_sinh` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lần phát sinh tại chặng. | `1` |
| `ma_chang` | `int` | `NOT NULL` · FK → `CHANG_LUU_TRU.ma_chang` | Chặng sử dụng chịu phát sinh. | `1` |
| `ma_dich_vu` | `int` | `NULL` · FK → `DICH_VU.ma_dich_vu` | Dịch vụ đã thực hiện nếu nguồn là dịch vụ. | `1` |
| `ma_dong_kho` | `int` | `NULL` · duy nhất có lọc · `UX_PHAT_SINH_CHANG_ma_dong_kho` · FK → `CHI_TIET_CHUNG_TU_KHO.ma_dong_kho` | Dòng xuất vật tư nếu nguồn là vật tư. | `NULL` |
| `so_luong` | `decimal(12,3)` | `NOT NULL` | Số đơn vị thực tế đã sử dụng. | `1.000` |
| `don_gia_ap_dung` | `decimal(19,0)` | `NOT NULL` | Đơn giá tại lần sử dụng, tính bằng VND. | `80000` |
| `thuoc_goi` | `bit` | `NOT NULL` | Cờ phát sinh nằm trong quyền lợi gói. Nhánh này yêu cầu là dịch vụ và không tính phí. | `0` |
| `tinh_phi` | `bit` | `NOT NULL` | Cờ dùng để phân biệt phát sinh tính tiền và phát sinh miễn phí. | `0` |
| `thoi_diem_su_dung` | `datetime2(0)` | `NOT NULL` | Thời điểm khách sử dụng dịch vụ hoặc xuất vật tư cho chặng. | `'2026-12-05T08:00:00'` |
| `ma_nv_ghi_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ghi nhận phát sinh. | `1` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Trạng thái ghi nhận, bao gồm DA_XAC_NHAN nếu đã xác nhận. | `'DA_XAC_NHAN'` |
| `luc_xac_nhan` | `datetime2(0)` | `NULL` | Thời điểm xác nhận, nếu có thì từ lúc sử dụng trở đi. | `'2026-12-05T08:15:00'` |

### HOA_DON_TONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_hoa_don_tong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lần quyết toán. | `1` |
| `ma_luot` | `int` | `NOT NULL` · FK → `LUOT_LUU_TRU.ma_luot` | Lượt lưu trú được quyết toán. | `1` |
| `ma_giao_dich_thanh_toan` | `varchar(100)` | `NOT NULL` · duy nhất · `UQ_HOA_DON_TONG_giao_dich` · CHECK `CK_HOA_DON_TONG_giao_dich` | Mã giao dịch dùng để nhận diện lần quyết toán và chống ghi trùng. | `'TT-MAU-001'` |
| `luc_thanh_toan` | `datetime2(0)` | `NOT NULL` | Thời điểm quyết toán được ghi nhận. | `'2026-12-07T10:00:00'` |
| `ma_nv_lap` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên lập lần quyết toán. | `1` |

### KHOAN_THU

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_khoan_thu` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã bản ghi khoản thu. | `1` |
| `ma_luot` | `int` | `NOT NULL` · FK → `LUOT_LUU_TRU.ma_luot` | Lượt lưu trú nhận khoản thu. | `1` |
| `ma_giao_dich_thu` | `varchar(100)` | `NOT NULL` · duy nhất · `UQ_KHOAN_THU_giao_dich` · CHECK `CK_KHOAN_THU_giao_dich` | Mã giao dịch thu dùng để đối soát và chống ghi trùng. | `'THU-MAU-001'` |
| `loai_thu` | `varchar(24)` | `NOT NULL` · CHECK `CK_KHOAN_THU_loai` | Phân biệt khoản trả trước và khoản thực thu khi thanh toán. | `'THU_KHI_THANH_TOAN'` |
| `so_tien_thu` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_KHOAN_THU_so_tien` | Số tiền thực nhận của khoản thu, tính bằng VND. | `1260000` |
| `phuong_thuc` | `varchar(24)` | `NOT NULL` | Cách khách thanh toán khoản thu. | `'CHUYEN_KHOAN'` |
| `luc_thu` | `datetime2(0)` | `NOT NULL` | Thời điểm nhận khoản thu. | `'2026-12-07T10:00:00'` |
| `ma_nv_thu` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ghi nhận khoản thu. | `1` |
| `ten_ben_tra` | `nvarchar(150)` | `NULL` | Tên người hoặc đơn vị thực hiện thanh toán nếu được ghi. | `N'Nguyễn Khách Mẫu'` |

### HOA_DON_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_hoa_don_phong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã hóa đơn phòng. | `1` |
| `ma_chang` | `int` | `NOT NULL` · duy nhất · `UQ_HOA_DON_PHONG_ma_chang` · FK → `CHANG_LUU_TRU.ma_chang` | Chặng được lập hóa đơn, tối đa một hóa đơn mỗi chặng. | `1` |
| `luc_lap` | `datetime2(0)` | `NOT NULL` | Thời điểm lập hóa đơn. | `'2026-12-04T14:00:00'` |
| `ma_nv_chot` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên chốt hóa đơn nếu đã chốt. | `1` |
| `luc_chot` | `datetime2(0)` | `NULL` | Thời điểm chốt hóa đơn, đi cùng người chốt và không sớm hơn lúc lập. | `'2026-12-07T09:50:00'` |

### CHI_TIET_HOA_DON_TONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_hoa_don_tong` | `int` | `NOT NULL` · FK → `HOA_DON_TONG.ma_hoa_don_tong` | Lần quyết toán chứa hóa đơn phòng này. | `1` |
| `ma_hoa_don_phong` | `int` | `NOT NULL` · PK · FK → `HOA_DON_PHONG.ma_hoa_don_phong` | Hóa đơn phòng được đưa vào lần quyết toán. | `1` |

### KHOAN_COC

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_coc` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã giao dịch nhận cọc trong hệ thống. | `1` |
| `ma_don` | `int` | `NOT NULL` · FK → `DON_DAT_PHONG.ma_don` | Đơn mà khoản cọc được thu. | `1` |
| `ma_giao_dich_coc` | `varchar(100)` | `NOT NULL` · duy nhất · `UQ_KHOAN_COC_giao_dich` · CHECK `CK_KHOAN_COC_giao_dich` | Mã giao dịch nhận cọc dùng để đối soát và chống ghi trùng. | `'COC-MAU-001'` |
| `so_tien_nhan` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_KHOAN_COC_so_tien` | Số cọc thực nhận, tính bằng VND. | `540000` |
| `phuong_thuc` | `varchar(24)` | `NOT NULL` | Cách khách nộp cọc. | `'CHUYEN_KHOAN'` |
| `luc_nhan` | `datetime2(0)` | `NOT NULL` | Thời điểm khách nộp khoản cọc. | `'2026-12-01T10:08:00'` |
| `ma_nv_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ghi nhận khoản cọc. | `1` |

### PHAN_BO_THU

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_khoan_thu` | `int` | `NOT NULL` · thành phần PK ghép · FK → `KHOAN_THU.ma_khoan_thu` | Khoản thu mà số tiền này được trích để phân bổ. | `1` |
| `ma_hoa_don_phong` | `int` | `NOT NULL` · thành phần PK ghép · FK theo ma_hoa_don_phong · `FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG` | Hóa đơn phòng nhận phần tiền trong lần quyết toán. | `1` |
| `so_tien_phan_bo` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_PHAN_BO_THU_so_tien` | Số tiền phân bổ vào hóa đơn phòng trong lần này, tính bằng VND. | `1260000` |

### CHI_TIET_HOA_DON_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_dong_hd` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã dòng hóa đơn. | `1` |
| `ma_hoa_don_phong` | `int` | `NOT NULL` · duy nhất có lọc · `UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem` · FK → `HOA_DON_PHONG.ma_hoa_don_phong` | Hóa đơn phòng chứa dòng tiền. | `1` |
| `dien_giai` | `nvarchar(500)` | `NOT NULL` | Diễn giải khoản thu trên dòng. | `N'Tiền phòng ba đêm'` |
| `so_luong` | `decimal(12,3)` | `NOT NULL` | Số đơn vị tính tiền. Tiền đêm dùng số nguyên, tiền gói dùng đúng 1. | `3.000` |
| `don_gia` | `decimal(19,0)` | `NOT NULL` | Đơn giá tính tiền trên dòng, tính bằng VND. | `600000` |
| `ma_phat_sinh` | `int` | `NULL` · duy nhất có lọc · `UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh` · FK → `PHAT_SINH_CHANG.ma_phat_sinh` | Lần phát sinh làm nguồn cho dòng phí. | `NULL` |
| `ma_xac_nhan_goi` | `int` | `NULL` · duy nhất có lọc · `UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi` · FK → `XAC_NHAN_DON.ma_xac_nhan` | Bản xác nhận gói làm nguồn cho dòng tiền gói. | `NULL` |

### XU_LY_COC

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_xu_ly_coc` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã bản ghi xử lý cọc. | `1` |
| `ma_coc` | `int` | `NOT NULL` · FK → `KHOAN_COC.ma_coc` | Khoản cọc thực nhận được sử dụng làm nguồn. | `1` |
| `ma_giao_dich_xu_ly` | `varchar(100)` | `NOT NULL` · duy nhất · `UQ_XU_LY_COC_giao_dich` · CHECK `CK_XU_LY_COC_giao_dich` | Mã giao dịch xử lý cọc dùng đối soát và chống ghi trùng. | `'XLC-MAU-001'` |
| `loai_xu_ly` | `varchar(12)` | `NOT NULL` | Hình thức xử lý cọc, gồm hoàn, giữ lại hoặc cấn trừ. | `'CAN_TRU'` |
| `so_tien` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_XU_LY_COC_so_tien` | Số tiền của thao tác xử lý, tính bằng VND. | `540000` |
| `ly_do` | `nvarchar(1000)` | `NOT NULL` · CHECK `CK_XU_LY_COC_ly_do` | Lý do xử lý khoản cọc. | `N'Cấn cọc vào tiền phòng'` |
| `luc_xu_ly` | `datetime2(0)` | `NOT NULL` | Thời điểm xử lý khoản cọc. | `'2026-12-07T10:00:00'` |
| `ma_nv_xu_ly` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên thực hiện xử lý cọc. | `1` |
| `ma_xac_nhan` | `int` | `NULL` · FK → `XAC_NHAN_DON.ma_xac_nhan` | Bản xác nhận được dùng để đối soát điều khoản nếu ghi nhận. | `1` |
| `ma_hoa_don_phong` | `int` | `NULL` · FK theo ma_hoa_don_phong · `FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG` | Hóa đơn phòng nhận cấn cọc trong lần quyết toán. | `1` |

### DIEU_CHINH_HOA_DON

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_dieu_chinh` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã đề nghị điều chỉnh. | `1` |
| `ma_hoa_don_phong` | `int` | `NOT NULL` · FK → `HOA_DON_PHONG.ma_hoa_don_phong` | Hóa đơn phòng chịu khoản điều chỉnh. | `1` |
| `so_tien_dieu_chinh` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_DIEU_CHINH_HOA_DON_so_tien` | Giá trị điều chỉnh có dấu và khác 0, tính bằng VND. Ví dụ số âm là giảm tiền. | `-100000` |
| `ly_do` | `nvarchar(1000)` | `NOT NULL` · CHECK `CK_DIEU_CHINH_HOA_DON_ly_do` | Lý do điều chỉnh ghi để đối soát. | `N'Giảm phí theo hồ sơ hỗ trợ'` |
| `ma_nv_ghi_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên lập đề nghị điều chỉnh. | `1` |
| `thoi_diem_ghi_nhan` | `datetime2(0)` | `NOT NULL` | Thời điểm ghi đề nghị điều chỉnh. | `'2026-12-07T11:40:00'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · `DEFAULT ('CHO_DUYET')` | Trạng thái duyệt đề nghị điều chỉnh. | `'CHO_DUYET'` |
| `ma_nv_duyet` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Người duyệt hoặc từ chối đề nghị. | `NULL` |
| `thoi_diem_duyet` | `datetime2(0)` | `NULL` | Thời điểm quyết định duyệt hoặc từ chối. | `NULL` |
| `ma_boi_thuong` | `int` | `NULL` · FK → `BOI_THUONG_SU_CO.ma_boi_thuong` | Hồ sơ bồi thường làm căn cứ điều chỉnh, nếu có. | `1` |

### BO_PHAN

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_bo_phan` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã bộ phận. | `1` |
| `ten_bo_phan` | `nvarchar(100)` | `NOT NULL` | Tên bộ phận dùng khi phân công. | `N'Lễ tân'` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Tình trạng hoạt động của bộ phận. | `'HOAT_DONG'` |

### HANG_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_hang` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã hạng phòng. | `1` |
| `ten_hang` | `nvarchar(100)` | `NOT NULL` | Tên hạng phòng dùng trong tìm kiếm và báo giá. | `N'Phòng tiêu chuẩn'` |
| `mo_ta` | `nvarchar(500)` | `NULL` | Mô tả đặc điểm của hạng phòng. | `N'Phòng hai khách'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · CHECK `CK_HANG_PHONG_trang_thai` | Trạng thái mở bán hoặc ngừng bán của hạng. | `'MO_BAN'` |

### GOI_LUU_TRU

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_goi` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã của một phiên bản gói. | `1` |
| `ma_hang` | `int` | `NOT NULL` · FK → `HANG_PHONG.ma_hang` | Hạng phòng mà phiên bản gói áp dụng. | `1` |
| `ten_goi` | `nvarchar(150)` | `NOT NULL` | Tên thương mại của gói. | `N'Nghỉ cuối tuần'` |
| `phien_ban` | `int` | `NOT NULL` · CHECK `CK_GOI_LUU_TRU_phien_ban` | Số phiên bản gói, bắt đầu từ một. | `1` |
| `so_dem_co_dinh` | `int` | `NULL` · CHECK `CK_GOI_LUU_TRU_so_dem` | Số đêm bắt buộc nếu gói có số đêm cố định. | `3` |
| `gia_goi` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_GOI_LUU_TRU_gia` | Giá danh mục của phiên bản gói, tính bằng VND. | `1900000` |
| `trang_thai_mo_ban` | `varchar(20)` | `NOT NULL` · CHECK `CK_GOI_LUU_TRU_mo_ban` | Trạng thái mở bán của phiên bản gói. | `'MO_BAN'` |

### CHI_TIET_GOI

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_goi` | `int` | `NOT NULL` · thành phần PK ghép · FK → `GOI_LUU_TRU.ma_goi` | Phiên bản gói được hưởng dịch vụ. | `1` |
| `ma_dich_vu` | `int` | `NOT NULL` · thành phần PK ghép · FK → `DICH_VU.ma_dich_vu` | Dịch vụ được kèm theo gói. | `1` |
| `so_luong_kem` | `decimal(12,3)` | `NULL` · CHECK `CK_CHI_TIET_GOI_so_luong` | Hạn mức số lượng của dịch vụ trong gói. Theo nghiệp vụ, NULL biểu thị không giới hạn. | `2.000` |

### NHAN_VIEN

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_nhan_vien` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã nhân viên. | `1` |
| `ho_ten` | `nvarchar(150)` | `NOT NULL` | Họ tên nhân viên ghi trên nghiệp vụ. | `N'Nhân Viên Mẫu'` |
| `sql_login` | `sysname` | `NULL` · duy nhất có lọc · `UX_NHAN_VIEN_sql_login` | Tên tài khoản SQL được gắn với nhân viên. | `N'nv_mau'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · CHECK `CK_NHAN_VIEN_trang_thai` | Tình trạng hồ sơ hoạt động hoặc vô hiệu. | `'HOAT_DONG'` |

### BANG_GIA_PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_gia` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã mức giá trong bảng giá. | `1` |
| `ma_hang` | `int` | `NOT NULL` · FK → `HANG_PHONG.ma_hang` | Hạng phòng áp dụng mức giá. | `1` |
| `loai_dem` | `varchar(12)` | `NOT NULL` · CHECK `CK_BANG_GIA_PHONG_loai_dem` | Loại đêm để chọn bảng giá, thường hoặc lễ. | `'THUONG'` |
| `tu_ngay` | `date` | `NOT NULL` | Ngày đầu của khoảng hiệu lực. | `'2026-12-01'` |
| `den_ngay` | `date` | `NULL` | Ngày kết thúc hiệu lực. NULL khi chưa xác định ngày kết thúc. | `'2027-01-01'` |
| `don_gia` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_BANG_GIA_PHONG_don_gia` | Đơn giá một đêm cho hạng và loại đêm, tính bằng VND. | `600000` |
| `ma_nv_cap_nhat` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên cập nhật mức giá. | `1` |
| `luc_cap_nhat` | `datetime2(0)` | `NOT NULL` | Thời điểm cập nhật mức giá. | `'2026-11-30T10:00:00'` |

### LICH_NGAY_LE

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ngay_le` | `date` | `NOT NULL` · PK | Ngày được xác nhận là ngày lễ. | `'2026-09-02'` |
| `ten_dip_le` | `nvarchar(150)` | `NOT NULL` | Tên dịp lễ ứng với ngày lịch. | `N'Quốc khánh'` |
| `nguon_lich` | `nvarchar(250)` | `NOT NULL` | Nguồn lịch được quản lý dùng để đối chiếu. | `N'Lịch lễ minh họa'` |
| `ma_nv_xac_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên xác nhận ngày lễ. | `1` |
| `luc_xac_nhan` | `datetime2(0)` | `NOT NULL` | Thời điểm xác nhận mục lịch lễ. | `'2026-01-02T09:00:00'` |

### NHAT_KY_KIEM_TOAN

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_nhat_ky` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã sự kiện kiểm toán. | `1` |
| `thoi_diem` | `datetime2(0)` | `NOT NULL` | Thời điểm xảy ra thao tác được ghi. | `'2026-12-07T09:50:00'` |
| `tai_khoan_thuc_hien` | `sysname` | `NOT NULL` | Tên tài khoản được ghi tại lúc thao tác. | `N'nv_mau'` |
| `ma_nhan_vien` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên thực hiện nếu xác định theo hồ sơ nhân viên. | `1` |
| `ma_khach` | `int` | `NULL` · FK → `KHACH_HANG.ma_khach` | Khách thực hiện nếu xác định theo hồ sơ khách. | `NULL` |
| `hanh_dong` | `varchar(50)` | `NOT NULL` | Tên thao tác được kiểm toán. | `'CHOT_HOA_DON'` |
| `doi_tuong` | `sysname` | `NOT NULL` | Tên loại đối tượng bị tác động. | `N'HOA_DON_PHONG'` |
| `khoa_ban_ghi` | `nvarchar(500)` | `NOT NULL` | Biểu diễn định danh bản ghi bị tác động. | `N'ma_hoa_don_phong=1'` |
| `truoc_thay_doi` | `nvarchar(max)` | `NULL` | Ảnh chụp dữ liệu trước thao tác, lưu dạng văn bản. | `N'{"trang_thai":"NHAP"}'` |
| `sau_thay_doi` | `nvarchar(max)` | `NULL` | Ảnh chụp dữ liệu sau thao tác, lưu dạng văn bản. | `N'{"trang_thai":"DA_CHOT"}'` |
| `ma_lien_ket_giao_dich` | `varchar(100)` | `NULL` | Mã tương quan để tra các thao tác cùng một giao dịch. | `'AUD-MAU-001'` |

### PHONG

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_phong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã nội bộ của phòng. | `1` |
| `so_phong` | `nvarchar(20)` | `NOT NULL` · duy nhất · `UQ_PHONG_so_phong` | Số hoặc ký hiệu phòng hiển thị cho khách sạn. | `N'A101'` |
| `ma_hang` | `int` | `NOT NULL` · FK → `HANG_PHONG.ma_hang` | Hạng hiện hành của phòng. | `1` |
| `trang_thai_kinh_doanh` | `varchar(20)` | `NOT NULL` · CHECK `CK_PHONG_trang_thai_kinh_doanh` | Trạng thái phòng được đưa vào kinh doanh. | `'DANG_KINH_DOANH'` |

### VAI_TRO

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_vai_tro` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã danh mục vai trò. | `1` |
| `ten_vai_tro` | `nvarchar(100)` | `NOT NULL` | Tên vai trò nghiệp vụ. | `N'Lễ tân'` |
| `mo_ta` | `nvarchar(500)` | `NULL` | Diễn giải phần việc đi kèm vai trò. | `N'Xếp phòng và liên hệ khách'` |

### PHAN_CONG_VAI_TRO

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_phan_cong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lần phân công. | `1` |
| `ma_nhan_vien` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên được giao vai trò. | `1` |
| `ma_vai_tro` | `int` | `NOT NULL` · FK → `VAI_TRO.ma_vai_tro` | Vai trò được giao cho nhân viên. | `1` |
| `ma_bo_phan` | `int` | `NULL` · FK → `BO_PHAN.ma_bo_phan` | Bộ phận trong phạm vi phân công nếu xác định được. | `1` |
| `tu_luc` | `datetime2(0)` | `NOT NULL` | Thời điểm bắt đầu hiệu lực phân công. | `'2026-12-01T08:00:00'` |
| `den_luc` | `datetime2(0)` | `NULL` | Thời điểm hết hiệu lực, NULL nếu chưa định thời điểm kết thúc. | `NULL` |
| `ma_nv_phan_cong` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên giao vai trò nếu có ghi nhận. | `1` |

### XU_LY_SU_CO

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_xu_ly_su_co` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã quyết định xử lý sự cố. | `1` |
| `ma_su_co` | `int` | `NULL` · FK → `SU_CO_PHONG.ma_su_co` | Sự cố lưu trực tiếp với quyết định độc lập. Để trống nếu dùng phương án. | `NULL` |
| `ma_phuong_an` | `int` | NULL, FK đến PHUONG_AN_DOI_PHONG, XOR với mã sự cố | Phương án đã có sự cố, được chọn làm căn cứ xử lý. | `1` |
| `ma_nv_quyet_dinh` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ra quyết định xử lý. | `1` |
| `luc_quyet_dinh` | `datetime2(0)` | `NOT NULL` | Thời điểm quyết định xử lý. | `'2026-12-06T09:40:00'` |
| `noi_dung_xu_ly` | `nvarchar(2000)` | `NOT NULL` · CHECK `CK_XU_LY_SU_CO_noi_dung` | Nội dung biện pháp xử lý được quyết định. | `N'Kiểm tra khóa và ghi nhận nhu cầu hỗ trợ'` |

### BOI_THUONG_SU_CO

| Cột | Kiểu | Ràng buộc | Ý nghĩa | Ví dụ |
|---|---|---|---|---|
| `ma_boi_thuong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã hồ sơ hỗ trợ bồi thường. | `1` |
| `ma_xu_ly_su_co` | `int` | `NULL` · FK → `XU_LY_SU_CO.ma_xu_ly_su_co` | Quyết định xử lý được dùng làm căn cứ, nếu có. | `1` |
| `ma_phan_hoi` | `int` | `NULL` · FK → `PHAN_HOI.ma_phan_hoi` | Phản hồi của khách được dùng làm căn cứ, nếu có. | `1` |
| `ma_don_truc_tiep` | `int` | NULL, FK đến DON_DAT_PHONG. Trigger kiểm nguồn. | Chỉ nhập đơn đích khi cả hai căn cứ không suy được đơn. | `1` |
| `loai_ho_tro` | `varchar(12)` | `NOT NULL` | Loại hỗ trợ là bồi thường hoặc voucher. | `'BOI_THUONG'` |
| `gia_tri` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_BOI_THUONG_SU_CO_gia_tri` | Giá trị hỗ trợ ghi nhận, tính bằng VND. | `100000` |
| `ma_voucher` | `varchar(100)` | `NULL` · duy nhất có lọc · `UX_BOI_THUONG_SU_CO_ma_voucher` | Mã voucher nếu hỗ trợ bằng voucher. Hồ sơ bồi thường để trống. | `NULL` |
| `ly_do` | `nvarchar(1000)` | `NOT NULL` · CHECK `CK_BOI_THUONG_SU_CO_ly_do` | Lý do đề nghị hỗ trợ hoặc bồi thường. | `N'Cửa phòng cần bảo trì'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · `DEFAULT ('CHO_DUYET')` | Trạng thái chờ duyệt, đã duyệt hoặc từ chối. | `'CHO_DUYET'` |
| `ma_nv_duyet` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Người quyết định duyệt hoặc từ chối hỗ trợ. | `NULL` |
| `luc_duyet` | `datetime2(0)` | `NULL` | Thời điểm quyết định duyệt hoặc từ chối. | `NULL` |
