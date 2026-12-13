# Từ điển dữ liệu HotelBooking

**Mục lục Ctrl+F theo bảng**

[KHACH_HANG](#khach_hang) · [PHAN_HOI](#phan_hoi) · [YEU_CAU_THAY_DOI](#yeu_cau_thay_doi) · [LUOT_LUU_TRU](#luot_luu_tru) · [DON_DAT_PHONG](#don_dat_phong) · [CHANG_LUU_TRU](#chang_luu_tru) · [LUOT_GIU_PHONG](#luot_giu_phong) · [PHUONG_AN_DOI_PHONG](#phuong_an_doi_phong) · [LICH_SU_LIEN_HE](#lich_su_lien_he) · [XAC_NHAN_DON](#xac_nhan_don) · [DICH_VU](#dich_vu) · [CHUNG_TU_KHO](#chung_tu_kho) · [SU_CO_PHONG](#su_co_phong) · [VAN_HANH_PHONG](#van_hanh_phong) · [VAT_TU](#vat_tu) · [CHI_TIET_CHUNG_TU_KHO](#chi_tiet_chung_tu_kho) · [PHAT_SINH_CHANG](#phat_sinh_chang) · [HOA_DON_TONG](#hoa_don_tong) · [KHOAN_THU](#khoan_thu) · [HOA_DON_PHONG](#hoa_don_phong) · [CHI_TIET_HOA_DON_TONG](#chi_tiet_hoa_don_tong) · [KHOAN_COC](#khoan_coc) · [PHAN_BO_THU](#phan_bo_thu) · [CHI_TIET_HOA_DON_PHONG](#chi_tiet_hoa_don_phong) · [XU_LY_COC](#xu_ly_coc) · [DIEU_CHINH_HOA_DON](#dieu_chinh_hoa_don) · [BO_PHAN](#bo_phan) · [HANG_PHONG](#hang_phong) · [GOI_LUU_TRU](#goi_luu_tru) · [CHI_TIET_GOI](#chi_tiet_goi) · [NHAN_VIEN](#nhan_vien) · [BANG_GIA_PHONG](#bang_gia_phong) · [LICH_NGAY_LE](#lich_ngay_le) · [NHAT_KY_KIEM_TOAN](#nhat_ky_kiem_toan) · [PHONG](#phong) · [VAI_TRO](#vai_tro) · [PHAN_CONG_VAI_TRO](#phan_cong_vai_tro) · [XU_LY_SU_CO](#xu_ly_su_co) · [BOI_THUONG_SU_CO](#boi_thuong_su_co)

PHAN_HOI.trang_thai là cột tính từ hai mốc xử lý. Phần cuối giữ phân tích chuẩn hóa TV5.

**Phạm vi** là 39 bảng vật lý và 320 cột của mốc chuyển tiếp 021 trên `main`. Trong bộ ba, 001_Luoc_Do_Chung.sql tạo bảng, chỉ mục và FK nền. 002_Nghiep_Vu_Chung.sql cài nghiệp vụ và năm chỉ mục đo. Tên TV lấy theo chú thích trên từng bảng của DDL. Ý nghĩa tham chiếu đặc tả và phân công nhóm. [DDL tạo bảng](../../schema/theo-tv/001_tao_bang_theo_tv.sql) · [DDL chỉ mục và FK bổ sung](../../schema/theo-tv/002_chi_muc_va_fk_bo_sung.sql) · [Đặc tả nghiệp vụ](../../../docs/requirements.md) · [Phân công](../../../CONTRIBUTING.md)

- Thời điểm dùng giờ khách sạn. Tiền dùng VND. Số lượng có thể có phần thập phân theo kiểu từng cột. Các cột chuỗi trên bản này dùng `SQL_Latin1_General_CP1_CI_AS`.
- `NULL` và `NOT NULL` theo metadata SQL Server. Một số cột tính có metadata `NULL` dù công thức trả giá trị trong mọi trường hợp hợp lệ. Cột tính ghi rõ `PERSISTED` hoặc không lưu vật lý và chỉ dùng để đọc.
- Các ví dụ là dữ liệu giả. Giá trị `1` ở khóa ngoại trỏ mã mẫu của bảng liên quan. Ví dụ ở cột `IDENTITY` là mã được cấp, còn ví dụ ở cột tính là kết quả SQL Server trả ra.
- Các mục **Ràng buộc cấp bảng** liệt kê điều kiện thực thi trong hai file DDL. Các ghi chú **Nghiệp vụ** nêu điều cần kiểm tra thêm ngoài hai file. Chỉ mục duy nhất có lọc chỉ áp dụng khi thỏa điều kiện lọc.

## TV1 · Khách hàng

3 bảng, 24 cột.

### KHACH_HANG

Mỗi dòng đại diện cho một hồ sơ khách hàng.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_khach` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã nội bộ của khách. | `1` |
| `ho_ten` | `nvarchar(150)` | `NOT NULL` | Họ tên khách dùng để nhận diện hồ sơ. | `N'Nguyễn Khách Mẫu'` |
| `so_dien_thoai` | `varchar(20)` | `NOT NULL` · duy nhất · `UQ_KHACH_HANG_so_dien_thoai` | Số liên hệ của khách, lưu dạng chuỗi để giữ số 0 đầu. | `'0900000001'` |
| `email` | `nvarchar(254)` | `NULL` · duy nhất có lọc · `UX_KHACH_HANG_email` | Địa chỉ thư điện tử nếu khách cung cấp. | `N'khach.mau@example.com'` |
| `so_giay_to` | `nvarchar(50)` | `NULL` · duy nhất có lọc · `UX_KHACH_HANG_so_giay_to` | Mã giấy tờ nhận dạng nếu được ghi. | `N'GIAY-TO-MAU-01'` |
| `sql_login` | `sysname` | `NULL` · duy nhất có lọc · `UX_KHACH_HANG_sql_login` | Tên tài khoản SQL được gắn với hồ sơ khách nếu có. | `N'khach_mau'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · CHECK `CK_KHACH_HANG_trang_thai` | Tình trạng hồ sơ hoạt động hoặc vô hiệu. | `'HOAT_DONG'` |

**Ràng buộc cấp bảng**

- PK `PK_KHACH_HANG` trên `(ma_khach)`. `CLUSTERED`.
- UNIQUE `UQ_KHACH_HANG_so_dien_thoai` trên `(so_dien_thoai)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_KHACH_HANG_email` trên `(email)` khi `([email] IS NOT NULL)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_KHACH_HANG_so_giay_to` trên `(so_giay_to)` khi `([so_giay_to] IS NOT NULL)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_KHACH_HANG_sql_login` trên `(sql_login)` khi `([sql_login] IS NOT NULL)`. `NONCLUSTERED`.
- CHECK `CK_KHACH_HANG_trang_thai`. `([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG')`.

**Nghiệp vụ.** Theo BR18, quyền đọc và sửa hồ sơ phụ thuộc vào chủ sở hữu. Các khóa và chỉ mục ở đây bảo vệ định danh, không cấp quyền truy cập.

### PHAN_HOI

Mỗi dòng đại diện cho một phản hồi của khách về một lượt hoặc một đơn cụ thể.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_phan_hoi` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã phản hồi của khách. | `1` |
| `ma_luot` | `int` | `NULL` · FK → `LUOT_LUU_TRU.ma_luot` | Mã lượt khi phản hồi xét trên cả lượt. Bỏ trống khi phản hồi theo đơn. | `NULL` |
| `ma_don` | `int` | `NULL` · FK → `DON_DAT_PHONG.ma_don` | Mã đơn chịu ảnh hưởng khi khách xác định được đơn. | `1` |
| `noi_dung` | `nvarchar(2000)` | `NOT NULL` · CHECK `CK_PHAN_HOI_noi_dung` | Nội dung khách gửi. | `N'Khóa cửa hoạt động chậm'` |
| `luc_gui` | `datetime2(0)` | `NOT NULL` | Thời điểm khách gửi phản hồi. | `'2026-12-07T11:00:00'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · `DEFAULT ('MOI_GUI')` | Trạng thái tiếp nhận và xử lý phản hồi. | `'DA_XU_LY'` |
| `ma_nv_xu_ly` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên tiếp nhận hoặc xử lý phản hồi. | `1` |
| `luc_tiep_nhan` | `datetime2(0)` | `NULL` | Thời điểm phản hồi được tiếp nhận. | `'2026-12-07T11:10:00'` |
| `ket_qua_xu_ly` | `nvarchar(2000)` | `NULL` | Kết quả xử lý đã ghi khi hoàn tất. | `N'Đã giải thích và chuyển đề nghị hỗ trợ'` |
| `luc_ket_thuc` | `datetime2(0)` | `NULL` | Thời điểm hoàn tất xử lý phản hồi. | `'2026-12-07T11:30:00'` |
| `ma_su_co` | `int` | `NULL` · FK → `SU_CO_PHONG.ma_su_co` | Sự cố phòng đã biết có liên quan đến phản hồi, nếu có. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_PHAN_HOI` trên `(ma_phan_hoi)`. `CLUSTERED`.
- FK `FK_PHAN_HOI_DON`. `(ma_don)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAN_HOI_LUOT`. `(ma_luot)` → `LUOT_LUU_TRU(ma_luot)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAN_HOI_NV_XU_LY`. `(ma_nv_xu_ly)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAN_HOI_SU_CO`. `(ma_su_co)` → `SU_CO_PHONG(ma_su_co)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_PHAN_HOI_noi_dung`. `(len([noi_dung])>(0))`.
- CHECK `CK_PHAN_HOI_pham_vi`. `([ma_luot] IS NOT NULL AND [ma_don] IS NULL OR [ma_luot] IS NULL AND [ma_don] IS NOT NULL)`.
- CHECK `CK_PHAN_HOI_trang_thai_xu_ly`. `([trang_thai]='MOI_GUI' AND [ma_nv_xu_ly] IS NULL AND [luc_tiep_nhan] IS NULL AND [ket_qua_xu_ly] IS NULL AND [luc_ket_thuc] IS NULL OR ([trang_thai]='DA_XU_LY' OR [trang_thai]='DANG_XU_LY') AND [ma_nv_xu_ly] IS NOT NULL AND [luc_tiep_nhan] IS NOT NULL AND [luc_tiep_nhan]>=[luc_gui] AND ([trang_thai]='DANG_XU_LY' AND [ket_qua_xu_ly] IS NULL AND [luc_ket_thuc] IS NULL OR [trang_thai]='DA_XU_LY' AND [ket_qua_xu_ly] IS NOT NULL AND len([ket_qua_xu_ly])>(0) AND [luc_ket_thuc] IS NOT NULL AND [luc_ket_thuc]>=[luc_tiep_nhan]))`.

**Nghiệp vụ.** Theo BR39, phản hồi gắn lượt hoặc đơn sau trả phòng. CHECK chỉ bắt buộc đúng một mã phạm vi và kiểm tra dữ liệu xử lý. Khi phản hồi theo đơn, lượt hiệu lực lấy từ `DON_DAT_PHONG.ma_luot`; thời điểm sau trả phòng và chủ sở hữu cần được đối chiếu trong nghiệp vụ.

### YEU_CAU_THAY_DOI

Mỗi dòng đại diện cho một yêu cầu thay đổi của khách đối với một đơn.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_yeu_cau_doi` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã yêu cầu thay đổi. | `1` |
| `ma_don` | `int` | `NOT NULL` · FK → `DON_DAT_PHONG.ma_don` | Đơn mà khách yêu cầu thay đổi. | `1` |
| `loai_yeu_cau` | `varchar(24)` | `NOT NULL` · CHECK `CK_YEU_CAU_THAY_DOI_loai` | Loại yêu cầu đổi ngày, đổi hạng, đổi phòng hoặc đổi nhiều thông tin. | `'DOI_PHONG'` |
| `mo_ta_nhu_cau` | `nvarchar(1000)` | `NULL` | Nội dung nhu cầu khách gửi thêm. | `N'Muốn đổi sang phòng yên tĩnh'` |
| `trang_thai_yc` | `varchar(24)` | `NOT NULL` · `DEFAULT ('CHO_XU_LY')` · CHECK `CK_YEU_CAU_THAY_DOI_trang_thai` | Tình trạng xử lý yêu cầu thay đổi. | `'TU_CHOI'` |
| `thoi_diem_tao` | `datetime2(0)` | `NOT NULL` | Thời điểm ghi nhận yêu cầu. | `'2026-12-06T08:00:00'` |

**Ràng buộc cấp bảng**

- PK `PK_YEU_CAU_THAY_DOI` trên `(ma_yeu_cau_doi)`. `CLUSTERED`.

- FK `FK_YEU_CAU_THAY_DOI_DON_DAT_PHONG`. `(ma_don)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_YEU_CAU_THAY_DOI_loai`. `([loai_yeu_cau]='DOI_NHIEU_THONG_TIN' OR [loai_yeu_cau]='DOI_PHONG' OR [loai_yeu_cau]='DOI_HANG' OR [loai_yeu_cau]='DOI_NGAY')`.
- CHECK `CK_YEU_CAU_THAY_DOI_trang_thai`. `([trang_thai_yc]='DA_HUY' OR [trang_thai_yc]='TU_CHOI' OR [trang_thai_yc]='DA_HOAN_TAT' OR [trang_thai_yc]='DA_CO_PHUONG_AN' OR [trang_thai_yc]='CHO_XU_LY')`.

**Nghiệp vụ.** Theo BR18 và BR24–25, yêu cầu phải do đúng khách và đúng thời hạn. DDL kiểm tra mã đơn, loại yêu cầu và trạng thái.

## TV2 · Lễ tân

7 bảng, 93 cột.

### LUOT_LUU_TRU

Mỗi dòng đại diện cho một lượt lưu trú của một khách, có thể nhóm nhiều đơn.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_luot` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lượt dùng để nhóm các đơn cùng đợt ở. | `1` |
| `ma_khach` | `int` | `NOT NULL` · FK → `KHACH_HANG.ma_khach` | Khách đứng tên lượt lưu trú. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_LUOT_LUU_TRU` trên `(ma_luot)`. `CLUSTERED`.
- FK `FK_LUOT_LUU_TRU_KHACH_HANG`. `(ma_khach)` → `KHACH_HANG(ma_khach)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.

**Nghiệp vụ.** Theo BR34, các đơn của cùng lượt được quản lý riêng về lịch và cọc. Lượt chỉ lưu mã khách và không có các cột ngày hoặc trạng thái.

### DON_DAT_PHONG

Mỗi dòng đại diện cho một đơn đặt cho một phòng trong một kỳ của một lượt lưu trú.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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
| `moc_hoan_du_gio` | `int` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Số giờ tối thiểu trước giờ nhận đã báo để hoàn đủ theo kỳ thường. Kỳ lễ hoặc chưa chốt trả NULL. | `48` |
| `moc_hoan_mot_phan_gio` | `int` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Mốc giờ thấp hơn dùng để hoàn một phần theo kỳ thường. Kỳ lễ hoặc chưa chốt trả NULL. | `24` |
| `ty_le_hoan_tu_moc_du` | `decimal(5,2)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Tỷ lệ phần trăm hoàn khi đạt mốc trên, thường 100.00 và lễ 0.00. Chưa chốt trả NULL. | `100.00` |
| `ty_le_hoan_tu_moc_mot_phan` | `decimal(5,2)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Tỷ lệ phần trăm hoàn ở khoảng giữa hai mốc, thường 50.00 và lễ 0.00. Chưa chốt trả NULL. | `50.00` |
| `ty_le_hoan_duoi_moc` | `decimal(5,2)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Tỷ lệ phần trăm khi dưới mốc hoàn, trả 0.00 nếu đã chốt kỳ. | `0.00` |
| `ty_le_hoan_loi_khach_san` | `decimal(5,2)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Tỷ lệ 100.00 khi đã chốt kỳ. Điều kiện áp dụng lỗi khách sạn thuộc BR29. | `100.00` |
| `mien_coc_ap_dung` | `bit` | `NULL` | Quyết định miễn cọc đã chốt. 1 cho miễn cọc kỳ thường, 0 cho có cọc, NULL khi chưa chốt. | `0` |
| `ty_le_coc_ap_dung` | `decimal(5,2)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Phần trăm cọc tính từ loại kỳ và quyết định miễn. Lễ 100.00, thường 30.00, thường được miễn 0.00, chưa chốt trả NULL. | `30.00` |

**Ràng buộc cấp bảng**

- PK `PK_DON_DAT_PHONG` trên `(ma_don)`. `CLUSTERED`.
- UNIQUE `UQ_DON_DAT_PHONG_luot_don` trên `(ma_luot, ma_don)`. `NONCLUSTERED`.
- FK `FK_DON_DAT_PHONG_HANG_PHONG`. `(ma_hang)` → `HANG_PHONG(ma_hang)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_DON_DAT_PHONG_LUOT_LUU_TRU`. `(ma_luot)` → `LUOT_LUU_TRU(ma_luot)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_DON_DAT_PHONG_NHAN_VIEN`. `(ma_nv_dong)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_DON_DAT_PHONG_PHONG`. `(ma_phong_du_kien)` → `PHONG(ma_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_DON_DAT_PHONG_chinh_sach_coc_hoan`. `([loai_ky_ap_dung] IS NULL AND [mien_coc_ap_dung] IS NULL OR [loai_ky_ap_dung] IS NOT NULL AND [hinh_thuc_tinh_gia] IS NOT NULL AND [mien_coc_ap_dung] IS NOT NULL AND ([loai_ky_ap_dung]='THUONG' OR [loai_ky_ap_dung]='LE' AND [mien_coc_ap_dung]=(0)))`.
- CHECK `CK_DON_DAT_PHONG_chinh_sach_da_xac_nhan`. `([trang_thai]<>'DA_XAC_NHAN' OR [hinh_thuc_tinh_gia] IS NOT NULL AND [loai_ky_ap_dung] IS NOT NULL AND [mien_coc_ap_dung] IS NOT NULL)`.
- CHECK `CK_DON_DAT_PHONG_hinh_thuc_gia`. `([hinh_thuc_tinh_gia] IS NULL OR ([hinh_thuc_tinh_gia]='THEO_GOI' OR [hinh_thuc_tinh_gia]='THEO_DEM'))`.
- CHECK `CK_DON_DAT_PHONG_ky_o`. `([ngay_den]<[ngay_di])`.
- CHECK `CK_DON_DAT_PHONG_phong_da_xac_nhan`. `([trang_thai]<>'DA_XAC_NHAN' OR [ma_phong_du_kien] IS NOT NULL)`.
- CHECK `CK_DON_DAT_PHONG_thong_tin_dong`. `(([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA') AND [thoi_diem_dong] IS NOT NULL AND [ly_do_dong] IS NOT NULL OR NOT ([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA') AND [thoi_diem_dong] IS NULL AND [ly_do_dong] IS NULL AND [ma_nv_dong] IS NULL)`.
- CHECK `CK_DON_DAT_PHONG_trang_thai`. `([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA' OR [trang_thai]='DANG_O' OR [trang_thai]='DA_XAC_NHAN' OR [trang_thai]='CHO_LE_TAN_XAC_NHAN' OR [trang_thai]='CHO_KHACH_XAC_NHAN' OR [trang_thai]='CHO_XEP')`.

**Công thức cột tính**

- `moc_hoan_du_gio` = `(case when [loai_ky_ap_dung]='THUONG' then (48) end)`.
- `moc_hoan_mot_phan_gio` = `(case when [loai_ky_ap_dung]='THUONG' then (24) end)`.
- `ty_le_hoan_tu_moc_du` = `(CONVERT([decimal](5,2),case [loai_ky_ap_dung] when 'THUONG' then (100) when 'LE' then (0) end))`.
- `ty_le_hoan_tu_moc_mot_phan` = `(CONVERT([decimal](5,2),case [loai_ky_ap_dung] when 'THUONG' then (50) when 'LE' then (0) end))`.
- `ty_le_hoan_duoi_moc` = `(CONVERT([decimal](5,2),case when [loai_ky_ap_dung] IS NOT NULL then (0) end))`.
- `ty_le_hoan_loi_khach_san` = `(CONVERT([decimal](5,2),case when [loai_ky_ap_dung] IS NOT NULL then (100) end))`.
- `ty_le_coc_ap_dung` = `(CONVERT([decimal](5,2),case when [loai_ky_ap_dung]='LE' then (100) when [loai_ky_ap_dung]='THUONG' AND [mien_coc_ap_dung]=(1) then (0) when [loai_ky_ap_dung]='THUONG' AND [mien_coc_ap_dung]=(0) then (30) end))`.

**Nghiệp vụ.** BR22 dùng lễ 100%, thường 30% hoặc miễn 0%. Đơn ở `DA_XAC_NHAN` bị CHECK chặn nếu thiếu phòng dự kiến hoặc dữ kiện chính sách. Việc phải có bản xác nhận hợp lệ, đủ cọc, phòng còn trống và giữ bất biến điều khoản là kiểm tra nghiệp vụ ngoài hai file này.

### CHANG_LUU_TRU

Mỗi dòng đại diện cho một chặng sử dụng phòng và tính tiền của một đơn.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_chang` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã chặng lưu trú. | `1` |
| `ma_don` | `int` | `NOT NULL` · duy nhất có lọc · `UX_CHANG_LUU_TRU_don_dang_su_dung` · FK → `DON_DAT_PHONG.ma_don` | Đơn mà chặng phục vụ. | `1` |
| `ma_phong` | `int` | `NOT NULL` · FK → `PHONG.ma_phong` | Phòng dùng khi mở chặng. Với đổi trong kỳ gói, phòng đang ở cần đối chiếu bàn giao. | `1` |
| `tu_dem` | `date` | `NOT NULL` | Ngày đầu tính đêm của chặng. | `'2026-12-04'` |
| `den_dem` | `date` | `NOT NULL` | Đầu mút cuối của khoảng tính đêm, không tính đêm bắt đầu vào ngày này. | `'2026-12-07'` |
| `don_gia_ap_dung` | `decimal(19,0)` | `NULL` · CHECK `CK_CHANG_LUU_TRU_don_gia` | Đơn giá đêm đã chốt riêng cho chặng theo đêm. Theo nghiệp vụ, chặng gói để trống. | `600000` |
| `trang_thai` | `varchar(20)` | Cột tính, chỉ đọc | Giờ ra trống cho DANG_SU_DUNG, đã có giờ ra cho DA_KET_THUC. | `DA_KET_THUC` |
| `gio_vao_thuc_te` | `datetime2(0)` | `NOT NULL` | Thời điểm khách bắt đầu chặng thực tế. | `'2026-12-04T14:00:00'` |
| `gio_ra_thuc_te` | `datetime2(0)` | `NULL` | Thời điểm kết thúc chặng thực tế nếu đã đóng. | `'2026-12-07T09:45:00'` |
| `hinh_thuc_bat_dau` | `varchar(16)` | `NOT NULL` | Cách bắt đầu chặng, ví dụ nhận trực tiếp, từ xa, chuyển phòng hoặc gia hạn. | `'TRUC_TIEP'` |
| `ma_nv_mo` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên mở chặng. | `1` |
| `ma_nv_dong` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên đóng chặng nếu chặng đã kết thúc. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_CHANG_LUU_TRU` trên `(ma_chang)`. `CLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_CHANG_LUU_TRU_don_dang_su_dung` trên `(ma_don)` khi `([gio_ra_thuc_te] IS NULL)`. `NONCLUSTERED`.
- FK `FK_CHANG_LUU_TRU_DON`. `(ma_don)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_CHANG_LUU_TRU_NV_DONG`. `(ma_nv_dong)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_CHANG_LUU_TRU_NV_MO`. `(ma_nv_mo)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_CHANG_LUU_TRU_PHONG`. `(ma_phong)` → `PHONG(ma_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_CHANG_LUU_TRU_bat_dau`. `([hinh_thuc_bat_dau]='CHUYEN_PHONG' OR [hinh_thuc_bat_dau]='TU_XA' OR [hinh_thuc_bat_dau]='TRUC_TIEP' OR [hinh_thuc_bat_dau]='GIA_HAN' AND ([gio_ra_thuc_te] IS NOT NULL OR [tu_dem]<[den_dem]))`.
- CHECK `CK_CHANG_LUU_TRU_don_gia`. `([don_gia_ap_dung] IS NULL OR [don_gia_ap_dung]>=(0))`.
- CHECK `CK_CHANG_LUU_TRU_ky_o`. `([tu_dem]<=[den_dem])`.
- CHECK `CK_CHANG_LUU_TRU_trang_thai`. `([gio_ra_thuc_te] IS NULL AND [ma_nv_dong] IS NULL OR [gio_ra_thuc_te] IS NOT NULL AND [gio_ra_thuc_te]>=[gio_vao_thuc_te] AND [ma_nv_dong] IS NOT NULL)`.

**Nghiệp vụ.** Chỉ mục có lọc giới hạn một chặng đang sử dụng trên mỗi đơn. Điều kiện đã xác nhận trước check-in, theo đêm phải có đơn giá, theo gói để đơn giá trống và các chặng không tính trùng đêm thuộc kiểm tra nghiệp vụ (BR05–08, BR37).

### LUOT_GIU_PHONG

Mỗi dòng đại diện cho một lần giữ tạm một phòng cho một đơn và một khoảng ngày.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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
| `luc_ket_thuc` | `datetime2(0)` | `NULL` | Mốc kết thúc lượt giữ. Bằng hạn giữ nếu lý do là HET_HAN_GIU. | `'2026-12-01T10:10:00'` |
| `ly_do_ket_thuc` | `varchar(50)` | `NULL` | Lý do kết thúc giữ. XAC_NHAN_DAT ghi nhận chuyển từ giữ tạm sang đặt. | `'XAC_NHAN_DAT'` |
| `luc_het_han` | `datetime2(0)` | `NULL` · cột tính `PERSISTED` · chỉ đọc | Hạn cuối của lượt giữ, bằng thời điểm giữ cộng 30 phút. | `'2026-12-01T10:30:00'` |
| `gia_goi_da_bao` | `decimal(19,0)` | `NULL` | Giá gói đã báo của lượt giữ nếu có mã gói. Giá danh mục thay đổi không cập nhật khoản đã báo. | `NULL` |
| `hinh_thuc_tinh_gia` | `varchar(12)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | THEO_DEM khi không có mã gói, THEO_GOI khi có mã gói. | `'THEO_DEM'` |
| `tong_gia_da_bao` | `decimal(19,0)` | `NULL` · cột tính `PERSISTED` · chỉ đọc | Tổng báo giá. Theo đêm lấy số đêm nhân đơn giá đã báo, theo gói lấy giá gói đã báo. | `1800000` |

**Ràng buộc cấp bảng**

- PK `PK_LUOT_GIU_PHONG` trên `(ma_giu)`. `CLUSTERED`.
- Chỉ mục UNIQUE `UX_LUOT_GIU_PHONG_don_giu` trên `(ma_don, ma_giu)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_LUOT_GIU_PHONG_don_xac_nhan` trên `(ma_don)` khi `([ly_do_ket_thuc]='XAC_NHAN_DAT')`. `NONCLUSTERED`.
- FK `FK_LUOT_GIU_PHONG_DON_DAT_PHONG`. `(ma_don)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_LUOT_GIU_PHONG_GOI`. `(ma_goi)` → `GOI_LUU_TRU(ma_goi)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_LUOT_GIU_PHONG_NHAN_VIEN`. `(ma_le_tan)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_LUOT_GIU_PHONG_PHONG`. `(ma_phong)` → `PHONG(ma_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_LUOT_GIU_PHONG_bao_gia`. `([ma_goi] IS NULL AND [don_gia_dem_da_bao] IS NOT NULL AND [don_gia_dem_da_bao]>=(0) AND [gia_goi_da_bao] IS NULL OR [ma_goi] IS NOT NULL AND [don_gia_dem_da_bao] IS NULL AND [gia_goi_da_bao] IS NOT NULL AND [gia_goi_da_bao]>=(0))`.
- CHECK `CK_LUOT_GIU_PHONG_ket_thuc`. `([luc_ket_thuc] IS NULL AND [ly_do_ket_thuc] IS NULL OR [luc_ket_thuc] IS NOT NULL AND [ly_do_ket_thuc] IS NOT NULL AND ([ly_do_ket_thuc]='HET_HAN_GIU' AND [luc_ket_thuc]=[luc_het_han] OR [ly_do_ket_thuc]<>'HET_HAN_GIU' AND [luc_ket_thuc]>=[luc_giu] AND [luc_ket_thuc]<[luc_het_han]))`.
- CHECK `CK_LUOT_GIU_PHONG_khach_dong_y`. `([luc_khach_dong_y] IS NULL OR [luc_khach_dong_y]>=[luc_giu] AND [luc_khach_dong_y]<[luc_het_han] AND ([luc_ket_thuc] IS NULL OR [luc_khach_dong_y]<=[luc_ket_thuc]))`.
- CHECK `CK_LUOT_GIU_PHONG_ky_o`. `([ngay_den_giu]<[ngay_di_giu])`.
- CHECK `CK_LUOT_GIU_PHONG_tien_coc`. `([muc_coc_da_bao]>=(0) AND [muc_coc_da_bao]<=[tong_gia_da_bao])`.
- CHECK `CK_LUOT_GIU_PHONG_xac_nhan_dat`. `([ly_do_ket_thuc] IS NULL OR [ly_do_ket_thuc]<>'XAC_NHAN_DAT' OR [luc_khach_dong_y] IS NOT NULL)`.

**Công thức cột tính**

- `luc_het_han` = `(dateadd(minute,(30),[luc_giu]))`.
- `hinh_thuc_tinh_gia` = `(CONVERT([varchar](12),case when [ma_goi] IS NULL then 'THEO_DEM' else 'THEO_GOI' end))`.
- `tong_gia_da_bao` = `(CONVERT([decimal](19,0),case when [ma_goi] IS NULL then datediff(day,[ngay_den_giu],[ngay_di_giu])*[don_gia_dem_da_bao] else [gia_goi_da_bao] end))`.

**Nghiệp vụ.** BR02 dùng mốc hết hạn đúng 30 phút. Chỉ mục có lọc chỉ giới hạn lượt giữ mang lý do `XAC_NHAN_DAT` theo đơn. Chống giữ trùng phòng hoặc có nhiều lượt cùng còn hạn vẫn cần kiểm tra lịch trong giao dịch nghiệp vụ (BR03–04).

### PHUONG_AN_DOI_PHONG

Mỗi dòng đại diện cho một phương án đổi phòng, hạng hoặc kỳ ở được báo cho khách.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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
| `hinh_thuc_tinh_gia` | `varchar(12)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | THEO_DEM khi thiếu mã gói đề xuất, THEO_GOI nếu có. | `'THEO_DEM'` |
| `tong_gia_de_xuat` | `decimal(19,0)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Theo đêm lấy số đêm nhân giá đã báo, theo gói lấy giá gói đề xuất. | `1800000` |
| `co_su_co` | `bit` | `NULL` · cột tính `PERSISTED` · chỉ đọc | Cờ kỹ thuật nhận 1 khi có mã sự cố, làm đích FK ghép cho quyết định xử lý. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_PHUONG_AN_DOI_PHONG` trên `(ma_phuong_an)`. `CLUSTERED`.
- Chỉ mục UNIQUE `UX_PHUONG_AN_DOI_PHONG_dinh_danh_co_su_co` trên `(ma_phuong_an, co_su_co)`. `NONCLUSTERED`.
- CHECK `CK_VD_PhuongAn_Nguon` bắt buộc đúng một nguồn. Chỉ mục `IX_VD_PhuongAn_YeuCau` hỗ trợ khóa và tra cứu các phương án của yêu cầu.
- FK `FK_PHUONG_AN_DOI_PHONG_DON`. `(ma_don_truc_tiep)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHUONG_AN_DOI_PHONG_GOI`. `(ma_goi_de_xuat)` → `GOI_LUU_TRU(ma_goi)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHUONG_AN_DOI_PHONG_NV_DE_XUAT`. `(ma_nv_de_xuat)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHUONG_AN_DOI_PHONG_NV_XU_LY`. `(ma_nv_xu_ly)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHUONG_AN_DOI_PHONG_PHONG`. `(ma_phong_de_xuat)` → `PHONG(ma_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHUONG_AN_DOI_PHONG_SU_CO`. `(ma_su_co)` → `SU_CO_PHONG(ma_su_co)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHUONG_AN_DOI_PHONG_YEU_CAU` tham chiếu PK `YEU_CAU_THAY_DOI(ma_yeu_cau_doi)`.
- CHECK `CK_PHUONG_AN_DOI_PHONG_ap_dung`. `([ket_qua_ap_dung] IS NULL AND [luc_xu_ly] IS NULL AND [ma_nv_xu_ly] IS NULL AND [ly_do_khong_ap_dung] IS NULL OR [ket_qua_ap_dung] IS NOT NULL AND [luc_xu_ly] IS NOT NULL AND [ma_nv_xu_ly] IS NOT NULL AND [luc_xu_ly]>=[luc_de_xuat] AND ([luc_phan_hoi] IS NULL OR [luc_xu_ly]>=[luc_phan_hoi]) AND ([ket_qua_ap_dung]='DA_AP_DUNG' AND [ket_qua_phan_hoi] IS NOT NULL AND [ket_qua_phan_hoi]='DONG_Y' AND [ly_do_khong_ap_dung] IS NULL OR [ket_qua_ap_dung]='KHONG_AP_DUNG' AND [ly_do_khong_ap_dung] IS NOT NULL))`.
- CHECK `CK_PHUONG_AN_DOI_PHONG_bao_gia`. `([ma_goi_de_xuat] IS NULL AND [don_gia_dem_de_xuat] IS NOT NULL AND [don_gia_dem_de_xuat]>=(0) AND [gia_goi_de_xuat] IS NULL OR [ma_goi_de_xuat] IS NOT NULL AND [don_gia_dem_de_xuat] IS NULL AND [gia_goi_de_xuat] IS NOT NULL AND [gia_goi_de_xuat]>=(0))`.
- CHECK `CK_PHUONG_AN_DOI_PHONG_ky_o`. `([tu_ngay_de_xuat]<[den_ngay_de_xuat])`.
- CHECK `CK_PHUONG_AN_DOI_PHONG_phan_hoi`. `([ket_qua_phan_hoi] IS NULL AND [luc_phan_hoi] IS NULL OR [ket_qua_phan_hoi] IS NOT NULL AND ([ket_qua_phan_hoi]='TU_CHOI' OR [ket_qua_phan_hoi]='DONG_Y') AND [luc_phan_hoi] IS NOT NULL AND [luc_phan_hoi]>=[luc_de_xuat])`.

**Công thức cột tính**

- `hinh_thuc_tinh_gia` = `(CONVERT([varchar](12),case when [ma_goi_de_xuat] IS NULL then 'THEO_DEM' else 'THEO_GOI' end))`.
- `tong_gia_de_xuat` = `(CONVERT([decimal](19,0),case when [ma_goi_de_xuat] IS NULL then datediff(day,[tu_ngay_de_xuat],[den_ngay_de_xuat])*[don_gia_dem_de_xuat] else [gia_goi_de_xuat] end))`.
- `co_su_co` = `(CONVERT([bit],case when [ma_su_co] IS NOT NULL then (1) else (0) end))`.

**Nghiệp vụ.** Nguồn yêu cầu hoặc đơn trực tiếp xác định đơn hiệu lực. Mã sự cố là căn cứ độc lập; co_su_co được tính từ mã sự cố.

### LICH_SU_LIEN_HE

Mỗi dòng đại diện cho một lần lễ tân liên hệ về một đơn hoặc một phương án.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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

**Ràng buộc cấp bảng**

- PK `PK_LICH_SU_LIEN_HE` trên `(ma_lien_he)`. `CLUSTERED`.
- FK `FK_LICH_SU_LIEN_HE_DON`. `(ma_don)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_LICH_SU_LIEN_HE_LE_TAN`. `(ma_le_tan)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_LICH_SU_LIEN_HE_PHUONG_AN`. `(ma_phuong_an)` → `PHUONG_AN_DOI_PHONG(ma_phuong_an)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_LICH_SU_LIEN_HE_gio_hen`. `([ket_qua]<>'HEN_DEN' OR [gio_hen_den] IS NOT NULL)`.
- CHECK `CK_LICH_SU_LIEN_HE_nguon_don`. `([ma_don] IS NOT NULL AND [ma_phuong_an] IS NULL OR [ma_don] IS NULL AND [ma_phuong_an] IS NOT NULL)`.

**Nghiệp vụ.** Báo đến muộn dùng mã đơn trực tiếp theo BR26, giữ nguyên phiên bản xác nhận. `HEN_DEN` cần có giờ hẹn theo CHECK. Giới hạn 12 giờ và điều kiện no-show thuộc nghiệp vụ.

### XAC_NHAN_DON

Mỗi dòng đại diện cho một phiên bản xác nhận điều khoản của một đơn.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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

**Ràng buộc cấp bảng**

- PK `PK_XAC_NHAN_DON` trên `(ma_xac_nhan)`. `CLUSTERED`.
- UNIQUE `UQ_XAC_NHAN_DON_don_lan` trên `(ma_don, lan_xac_nhan)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_XAC_NHAN_DON_ma_giu` trên `(ma_giu)` khi `([ma_giu] IS NOT NULL)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_XAC_NHAN_DON_ma_phuong_an` trên `(ma_phuong_an)` khi `([ma_phuong_an] IS NOT NULL)`. `NONCLUSTERED`.
- FK `FK_XAC_NHAN_DON_DON`. `(ma_don)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XAC_NHAN_DON_GIU`. `(ma_don, ma_giu)` → `LUOT_GIU_PHONG(ma_don, ma_giu)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XAC_NHAN_DON_GOI`. `(ma_goi)` → `GOI_LUU_TRU(ma_goi)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XAC_NHAN_DON_NHAN_VIEN`. `(ma_nv_xac_nhan)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XAC_NHAN_DON_PHUONG_AN` tham chiếu PK `PHUONG_AN_DOI_PHONG(ma_phuong_an)`.
- CHECK `CK_XAC_NHAN_DON_don_gia_dem`. `([don_gia_dem_chot] IS NULL OR [don_gia_dem_chot]>=(0))`.
- CHECK `CK_XAC_NHAN_DON_nguon`. `([lan_xac_nhan]=(1) AND [ma_giu] IS NOT NULL AND [ma_phuong_an] IS NULL OR [lan_xac_nhan]>(1) AND [ma_giu] IS NULL AND [ma_phuong_an] IS NOT NULL)`.
- CHECK `CK_XAC_NHAN_DON_tien_coc`. `([muc_coc_chot]>=(0) AND [muc_coc_chot]<=[tong_gia_chot])`.

**Nghiệp vụ.** Xác nhận đầu tiên đối chiếu bằng FK ghép theo lượt giữ. Xác nhận qua phương án dùng trigger cùng đơn. Sau xác nhận, sai nguồn phải lập phương án mới. Yêu cầu đã có phương án giữ nguyên đơn.

## TV3 · Vận hành khách sạn

7 bảng, 64 cột.

### DICH_VU

Mỗi dòng đại diện cho một dịch vụ có thể phục vụ khách.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_dich_vu` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã dịch vụ. | `1` |
| `ten_dich_vu` | `nvarchar(150)` | `NOT NULL` | Tên dịch vụ trên danh mục. | `N'Bữa sáng'` |
| `don_vi_tinh` | `nvarchar(30)` | `NOT NULL` | Đơn vị dùng để ghi số lượng dịch vụ. | `N'suất'` |
| `co_tinh_phi` | `bit` | `NOT NULL` | Cờ cho biết dịch vụ có giá tính phí ở danh mục. | `1` |
| `gia_hien_hanh` | `decimal(19,0)` | `NULL` · CHECK `CK_DICH_VU_gia` | Đơn giá hiện hành của dịch vụ, tính bằng VND. | `80000` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Tình trạng sử dụng của dịch vụ. | `'HOAT_DONG'` |

**Ràng buộc cấp bảng**

- PK `PK_DICH_VU` trên `(ma_dich_vu)`. `CLUSTERED`.
- CHECK `CK_DICH_VU_gia`. `([gia_hien_hanh] IS NULL OR [gia_hien_hanh]>=(0))`.
- CHECK `CK_DICH_VU_gia_khi_tinh_phi`. `([co_tinh_phi]=(0) OR [gia_hien_hanh] IS NOT NULL)`.

### CHUNG_TU_KHO

Mỗi dòng đại diện cho một chứng từ nhập hoặc xuất kho.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_chung_tu` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã chứng từ kho. | `1` |
| `loai_chung_tu` | `varchar(12)` | `NOT NULL` · CHECK `CK_CHUNG_TU_KHO_loai` | Phân biệt nhập và xuất vật tư. | `'NHAP'` |
| `ly_do` | `nvarchar(1000)` | `NOT NULL` · CHECK `CK_CHUNG_TU_KHO_ly_do` | Căn cứ hoặc lý do nhập, xuất kho. | `N'Nhập khăn từ lô mẫu'` |
| `ma_nv_lap` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên lập chứng từ. | `1` |
| `luc_lap` | `datetime2(0)` | `NOT NULL` | Thời điểm lập chứng từ kho. | `'2026-12-01T08:00:00'` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Trạng thái ghi sổ của chứng từ. CHECK yêu cầu thời điểm ghi sổ khi là DA_GHI_SO. | `'DA_GHI_SO'` |
| `luc_ghi_so` | `datetime2(0)` | `NULL` | Thời điểm chứng từ được ghi sổ. | `'2026-12-01T08:30:00'` |

**Ràng buộc cấp bảng**

- PK `PK_CHUNG_TU_KHO` trên `(ma_chung_tu)`. `CLUSTERED`.
- FK `FK_CHUNG_TU_KHO_NHAN_VIEN`. `(ma_nv_lap)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_CHUNG_TU_KHO_ghi_so`. `(([trang_thai]<>'DA_GHI_SO' OR [luc_ghi_so] IS NOT NULL) AND ([luc_ghi_so] IS NULL OR [luc_ghi_so]>=[luc_lap]))`.
- CHECK `CK_CHUNG_TU_KHO_loai`. `([loai_chung_tu]='XUAT' OR [loai_chung_tu]='NHAP')`.
- CHECK `CK_CHUNG_TU_KHO_ly_do`. `(len([ly_do])>(0))`.

**Nghiệp vụ.** Theo BR12, ghi sổ cần cập nhật tồn cùng giao dịch. CHECK kiểm tra điều kiện thời điểm ghi sổ, không tự thay số tồn.

### SU_CO_PHONG

Mỗi dòng đại diện cho một sự cố được ghi nhận tại một phòng.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_su_co` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã sự cố phòng. | `1` |
| `ma_phong` | `int` | `NOT NULL` · FK → `PHONG.ma_phong` | Phòng xảy ra sự cố. | `1` |
| `ma_nv_ghi_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ghi nhận sự cố. | `1` |
| `thoi_diem_ghi_nhan` | `datetime2(0)` | `NOT NULL` | Thời điểm ghi nhận sự cố. | `'2026-12-05T09:00:00'` |
| `mo_ta` | `nvarchar(1000)` | `NOT NULL` | Mô tả hiện tượng được ghi nhận. | `N'Khóa cửa cần kiểm tra'` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Tình trạng xử lý của sự cố. | `'DANG_XU_LY'` |

**Ràng buộc cấp bảng**

- PK `PK_SU_CO_PHONG` trên `(ma_su_co)`. `CLUSTERED`.
- FK `FK_SU_CO_PHONG_NHAN_VIEN`. `(ma_nv_ghi_nhan)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_SU_CO_PHONG_PHONG`. `(ma_phong)` → `PHONG(ma_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.

**Nghiệp vụ.** Theo BR36, ghi phòng và nhân viên phát hiện hoặc tiếp nhận sự cố. Các phiếu dùng sự cố đọc phòng theo mã sự cố hiện tại.

### VAN_HANH_PHONG

Mỗi dòng đại diện cho một phiếu bàn giao, dọn phòng hoặc bảo trì.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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
| `loai_phieu` | `varchar(12)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Có chặng là BAN_GIAO. Có mã phiếu bàn giao cha là DON. Cả hai trống là BT. | `'BAN_GIAO'` |
| `loai_ban_giao` | `varchar(16)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Chỉ tính cho BAN_GIAO. Có phòng đích là CHUYEN_PHONG, thiếu phòng đích là TRA_PHONG. | `'TRA_PHONG'` |

**Ràng buộc cấp bảng**

- PK `PK_VAN_HANH_PHONG` trên `(ma_phieu_vh)`. `CLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_VAN_HANH_PHONG_chang_lan_ban_giao` trên `(ma_chang, lan_ban_giao)` khi `([ma_chang] IS NOT NULL)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_VAN_HANH_PHONG_phieu_don` trên `(ma_phieu_ban_giao)` khi `([ma_phieu_ban_giao] IS NOT NULL)`. `NONCLUSTERED`.
- FK `FK_VAN_HANH_PHONG_BAN_GIAO`. `(ma_phieu_ban_giao)` → `VAN_HANH_PHONG(ma_phieu_vh)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_VAN_HANH_PHONG_CHANG`. `(ma_chang)` → `CHANG_LUU_TRU(ma_chang)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_VAN_HANH_PHONG_CHANG_DICH`. `(ma_chang_dich)` → `CHANG_LUU_TRU(ma_chang)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_VAN_HANH_PHONG_NV_HOAN_TAT`. `(ma_nv_hoan_tat)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_VAN_HANH_PHONG_NV_LAP`. `(ma_nv_lap)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_VAN_HANH_PHONG_NV_PHU_TRACH`. `(ma_nv_phu_trach)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_VAN_HANH_PHONG_PHONG`. `(ma_phong)` → `PHONG(ma_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_VAN_HANH_PHONG_PHONG_DICH`. `(ma_phong_dich)` → `PHONG(ma_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_VAN_HANH_PHONG_SU_CO`. `(ma_su_co)` → `SU_CO_PHONG(ma_su_co)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_VAN_HANH_PHONG_du_lieu_ban_giao`. `([ma_chang] IS NOT NULL AND [lan_ban_giao] IS NOT NULL AND [lan_ban_giao]>(0) AND [luc_ban_giao] IS NOT NULL AND ([ma_phong_dich] IS NOT NULL AND ([ma_phong] IS NULL OR [ma_phong_dich]<>[ma_phong]) AND [ma_chang_dich] IS NOT NULL AND [ngay_doi_lich] IS NOT NULL OR [ma_phong_dich] IS NULL AND [ma_chang_dich] IS NULL AND [ngay_doi_lich] IS NULL) OR [ma_chang] IS NULL AND [ma_chang_dich] IS NULL AND [ma_phong_dich] IS NULL AND [lan_ban_giao] IS NULL AND [luc_ban_giao] IS NULL AND [ngay_doi_lich] IS NULL)`.
- CHECK `CK_VAN_HANH_PHONG_du_lieu_bao_tri`. `([ma_chang] IS NULL AND [ma_phieu_ban_giao] IS NULL AND [tu_ngay] IS NOT NULL AND [den_ngay] IS NOT NULL AND [tu_ngay]<[den_ngay] AND [ghi_chu] IS NOT NULL AND len([ghi_chu])>(0) AND [loai_chan] IS NOT NULL AND [trang_thai] IS NOT NULL AND ([loai_chan]='THONG_THUONG' OR [loai_chan]='KHAN_CAP' AND [ma_su_co] IS NOT NULL) AND ([trang_thai]='CHAN_LICH' AND [luc_hoan_tat] IS NULL OR ([trang_thai]='DA_HUY' OR [trang_thai]='DA_KET_THUC') AND [luc_hoan_tat] IS NOT NULL) OR ([ma_chang] IS NOT NULL OR [ma_phieu_ban_giao] IS NOT NULL) AND [tu_ngay] IS NULL AND [den_ngay] IS NULL AND [loai_chan] IS NULL)`.
- CHECK `CK_VAN_HANH_PHONG_du_lieu_don`. `([ma_phieu_ban_giao] IS NOT NULL AND [ma_phieu_ban_giao]<>[ma_phieu_vh] AND [ma_phong] IS NULL AND [ma_su_co] IS NULL AND [trang_thai] IS NOT NULL AND ([trang_thai]='DA_DON' AND [luc_hoan_tat] IS NOT NULL OR ([trang_thai]='DANG_DON' OR [trang_thai]='CHO_DON') AND [luc_hoan_tat] IS NULL) OR [ma_phieu_ban_giao] IS NULL AND [ma_nv_phu_trach] IS NULL)`.
- CHECK `CK_VAN_HANH_PHONG_hoan_tat`. `([ma_nv_hoan_tat] IS NULL AND [luc_hoan_tat] IS NULL OR [ma_nv_hoan_tat] IS NOT NULL AND [luc_hoan_tat] IS NOT NULL AND [luc_hoan_tat]>=[luc_lap])`.
- CHECK `CK_VAN_HANH_PHONG_loai`. `([ma_chang] IS NULL OR [ma_phieu_ban_giao] IS NULL)`.
- CHECK `CK_VAN_HANH_PHONG_nguon_phong`. `([ma_phieu_ban_giao] IS NOT NULL AND [ma_phong] IS NULL AND [ma_su_co] IS NULL OR [ma_phieu_ban_giao] IS NULL AND ([ma_phong] IS NOT NULL AND [ma_su_co] IS NULL OR [ma_phong] IS NULL AND [ma_su_co] IS NOT NULL))`.
- CHECK `CK_VAN_HANH_PHONG_trang_thai_ban_giao`. `([ma_chang] IS NULL OR [trang_thai] IS NULL AND [luc_hoan_tat] IS NULL)`.

**Công thức cột tính**

- `loai_phieu` = `(CONVERT([varchar](12),case when [ma_chang] IS NOT NULL then 'BAN_GIAO' when [ma_phieu_ban_giao] IS NOT NULL then 'DON' else 'BT' end))`.
- `loai_ban_giao` = `(CONVERT([varchar](16),case when [ma_chang] IS NOT NULL then case when [ma_phong_dich] IS NOT NULL then 'CHUYEN_PHONG' else 'TRA_PHONG' end end))`.

**Nghiệp vụ.** Theo BR07, BR10–11 và BR37, phiếu dọn lấy phòng nguồn từ phiếu bàn giao, rồi tra tiếp sự cố nếu bàn giao dùng nguồn đó. FK tự tham chiếu xác minh mã phiếu tồn tại. Việc phiếu cha phải đúng loại bàn giao, phòng đích khác phòng suy từ sự cố, chặng đích cùng đơn và tạo việc dọn trong giao dịch bàn giao cần kiểm soát nghiệp vụ. Gói chuyển phòng giữ cùng chặng.

### VAT_TU

Mỗi dòng đại diện cho một loại vật tư có thể quản lý tồn kho.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_vat_tu` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã vật tư trong kho. | `1` |
| `ten_vat_tu` | `nvarchar(150)` | `NOT NULL` | Tên vật tư trong danh mục. | `N'Khăn tắm'` |
| `don_vi_tinh` | `nvarchar(30)` | `NOT NULL` | Đơn vị tồn và giao dịch kho. | `N'cái'` |
| `co_tinh_phi` | `bit` | `NOT NULL` | Cờ vật tư thuộc nhóm có thể tính phí cho khách. | `0` |
| `gia_ban_hien_hanh` | `decimal(19,0)` | `NULL` · CHECK `CK_VAT_TU_gia` | Giá bán hiện hành nếu cần tính phí cho vật tư. | `NULL` |
| `so_luong_ton` | `decimal(12,3)` | `NOT NULL` · `DEFAULT ((0))` · CHECK `CK_VAT_TU_so_luong_ton` | Số lượng tồn được ghi sổ, mặc định bằng 0. | `10.000` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Tình trạng hiện hành của loại vật tư. | `'HOAT_DONG'` |

**Ràng buộc cấp bảng**

- PK `PK_VAT_TU` trên `(ma_vat_tu)`. `CLUSTERED`.
- CHECK `CK_VAT_TU_gia`. `([gia_ban_hien_hanh] IS NULL OR [gia_ban_hien_hanh]>=(0))`.
- CHECK `CK_VAT_TU_gia_khi_tinh_phi`. `([co_tinh_phi]=(0) OR [gia_ban_hien_hanh] IS NOT NULL)`.
- CHECK `CK_VAT_TU_so_luong_ton`. `([so_luong_ton]>=(0))`.

**Nghiệp vụ.** CHECK bảo vệ tồn lưu trong bảng không âm. Đối chiếu số tồn với các dòng nhập/xuất và ghi sổ cùng giao dịch là quy tắc BR12.

### CHI_TIET_CHUNG_TU_KHO

Mỗi dòng đại diện cho một dòng vật tư và số lượng trên chứng từ kho.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_dong_kho` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã của dòng trên chứng từ kho. | `1` |
| `ma_chung_tu` | `int` | `NOT NULL` · FK → `CHUNG_TU_KHO.ma_chung_tu` | Chứng từ nhập hoặc xuất chứa dòng này. | `1` |
| `ma_vat_tu` | `int` | `NOT NULL` · FK → `VAT_TU.ma_vat_tu` | Vật tư được ghi nhận ở dòng. | `1` |
| `so_luong` | `decimal(12,3)` | `NOT NULL` · CHECK `CK_CHI_TIET_CHUNG_TU_KHO_so_luong` | Số lượng nhập hoặc xuất trên dòng. Hướng nhập/xuất lấy từ chứng từ. | `10.000` |

**Ràng buộc cấp bảng**

- PK `PK_CHI_TIET_CHUNG_TU_KHO` trên `(ma_dong_kho)`. `CLUSTERED`.
- FK `FK_CHI_TIET_CHUNG_TU_KHO_CHUNG_TU`. `(ma_chung_tu)` → `CHUNG_TU_KHO(ma_chung_tu)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_CHI_TIET_CHUNG_TU_KHO_VAT_TU`. `(ma_vat_tu)` → `VAT_TU(ma_vat_tu)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_CHI_TIET_CHUNG_TU_KHO_so_luong`. `([so_luong]>(0))`.

### PHAT_SINH_CHANG

Mỗi dòng đại diện cho một lần dùng dịch vụ hoặc xuất vật tư gắn với một chặng.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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

**Ràng buộc cấp bảng**

- PK `PK_PHAT_SINH_CHANG` trên `(ma_phat_sinh)`. `CLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_PHAT_SINH_CHANG_ma_dong_kho` trên `(ma_dong_kho)` khi `([ma_dong_kho] IS NOT NULL)`. `NONCLUSTERED`.
- FK `FK_PHAT_SINH_CHANG_CHANG`. `(ma_chang)` → `CHANG_LUU_TRU(ma_chang)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAT_SINH_CHANG_DICH_VU`. `(ma_dich_vu)` → `DICH_VU(ma_dich_vu)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAT_SINH_CHANG_DONG_KHO`. `(ma_dong_kho)` → `CHI_TIET_CHUNG_TU_KHO(ma_dong_kho)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAT_SINH_CHANG_NHAN_VIEN`. `(ma_nv_ghi_nhan)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_PHAT_SINH_CHANG_gia_va_so_luong`. `([so_luong]>(0) AND [don_gia_ap_dung]>=(0))`.
- CHECK `CK_PHAT_SINH_CHANG_nguon`. `([ma_dich_vu] IS NOT NULL AND [ma_dong_kho] IS NULL OR [ma_dich_vu] IS NULL AND [ma_dong_kho] IS NOT NULL)`.
- CHECK `CK_PHAT_SINH_CHANG_quyen_loi_goi`. `([thuoc_goi]=(0) OR [ma_dich_vu] IS NOT NULL AND [tinh_phi]=(0))`.
- CHECK `CK_PHAT_SINH_CHANG_xac_nhan`. `(([trang_thai]<>'DA_XAC_NHAN' OR [luc_xac_nhan] IS NOT NULL) AND ([luc_xac_nhan] IS NULL OR [luc_xac_nhan]>=[thoi_diem_su_dung]))`.

**Nghiệp vụ.** BR13–14 yêu cầu chỉ thu phí phát sinh đã xác nhận, thuộc đúng chặng. Bảng bảo vệ đúng một nguồn và chặn trùng dòng kho, còn kiểm tra dòng kho thực sự là xuất và phát sinh đủ điều kiện lên hóa đơn thuộc nghiệp vụ.

## TV4 · Thu ngân

9 bảng, 62 cột.

### HOA_DON_TONG

Mỗi dòng đại diện cho một lần quyết toán của một lượt lưu trú.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_hoa_don_tong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lần quyết toán. | `1` |
| `ma_luot` | `int` | `NOT NULL` · FK → `LUOT_LUU_TRU.ma_luot` | Lượt lưu trú được quyết toán. | `1` |
| `ma_giao_dich_thanh_toan` | `varchar(100)` | `NOT NULL` · duy nhất · `UQ_HOA_DON_TONG_giao_dich` · CHECK `CK_HOA_DON_TONG_giao_dich` | Mã giao dịch dùng để nhận diện lần quyết toán và chống ghi trùng. | `'TT-MAU-001'` |
| `luc_thanh_toan` | `datetime2(0)` | `NOT NULL` | Thời điểm quyết toán được ghi nhận. | `'2026-12-07T10:00:00'` |
| `ma_nv_lap` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên lập lần quyết toán. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_HOA_DON_TONG` trên `(ma_hoa_don_tong)`. `CLUSTERED`.
- UNIQUE `UQ_HOA_DON_TONG_giao_dich` trên `(ma_giao_dich_thanh_toan)`. `NONCLUSTERED`.
- FK `FK_HOA_DON_TONG_LUOT`. `(ma_luot)` → `LUOT_LUU_TRU(ma_luot)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_HOA_DON_TONG_NV_LAP`. `(ma_nv_lap)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_HOA_DON_TONG_giao_dich`. `(len([ma_giao_dich_thanh_toan])>(0))`.

**Nghiệp vụ.** Theo BR17, lần quyết toán có thể có phần thu thêm bằng 0 và vẫn được lập. Các khoản tổng hợp không nằm trong các cột của bảng này.

### KHOAN_THU

Mỗi dòng đại diện cho một giao dịch nhận tiền của một lượt, gồm trả trước hoặc thu khi quyết toán.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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

**Ràng buộc cấp bảng**

- PK `PK_KHOAN_THU` trên `(ma_khoan_thu)`. `CLUSTERED`.
- UNIQUE `UQ_KHOAN_THU_giao_dich` trên `(ma_giao_dich_thu)`. `NONCLUSTERED`.
- FK `FK_KHOAN_THU_LUOT`. `(ma_luot)` → `LUOT_LUU_TRU(ma_luot)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_KHOAN_THU_NV_THU`. `(ma_nv_thu)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_KHOAN_THU_giao_dich`. `(len([ma_giao_dich_thu])>(0))`.
- CHECK `CK_KHOAN_THU_loai`. `([loai_thu]='THU_KHI_THANH_TOAN' OR [loai_thu]='TRA_TRUOC')`.
- CHECK `CK_KHOAN_THU_so_tien`. `([so_tien_thu]>(0))`.

**Nghiệp vụ.** Khoản trả trước có thể được ghi khi chưa có hóa đơn. UNIQUE chặn lặp mã giao dịch. Việc xử lý gửi lại cùng mã và việc phân bổ đủ khi quyết toán thuộc BR16.

### HOA_DON_PHONG

Mỗi dòng đại diện cho một hóa đơn cho một chặng lưu trú.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_hoa_don_phong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã hóa đơn phòng. | `1` |
| `ma_chang` | `int` | `NOT NULL` · duy nhất · `UQ_HOA_DON_PHONG_ma_chang` · FK → `CHANG_LUU_TRU.ma_chang` | Chặng được lập hóa đơn, tối đa một hóa đơn mỗi chặng. | `1` |
| `luc_lap` | `datetime2(0)` | `NOT NULL` | Thời điểm lập hóa đơn. | `'2026-12-04T14:00:00'` |
| `ma_nv_chot` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên chốt hóa đơn nếu đã chốt. | `1` |
| `luc_chot` | `datetime2(0)` | `NULL` | Thời điểm chốt hóa đơn, đi cùng người chốt và không sớm hơn lúc lập. | `'2026-12-07T09:50:00'` |
| `trang_thai` | `varchar(20)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | NHAP khi chưa có giờ chốt, DA_CHOT khi đã có giờ chốt. | `'DA_CHOT'` |

**Ràng buộc cấp bảng**

- PK `PK_HOA_DON_PHONG` trên `(ma_hoa_don_phong)`. `CLUSTERED`.
- UNIQUE `UQ_HOA_DON_PHONG_ma_chang` trên `(ma_chang)`. `NONCLUSTERED`.
- FK `FK_HOA_DON_PHONG_CHANG`. `(ma_chang)` → `CHANG_LUU_TRU(ma_chang)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_HOA_DON_PHONG_NV_CHOT`. `(ma_nv_chot)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_HOA_DON_PHONG_chot`. `([ma_nv_chot] IS NULL AND [luc_chot] IS NULL OR [ma_nv_chot] IS NOT NULL AND [luc_chot] IS NOT NULL AND [luc_chot]>=[luc_lap])`.

**Công thức cột tính**

- `trang_thai` = `(CONVERT([varchar](20),case when [luc_chot] IS NULL then 'NHAP' else 'DA_CHOT' end))`.

**Nghiệp vụ.** UNIQUE giới hạn một hóa đơn mỗi chặng. CHECK chốt buộc người và giờ chốt cùng có hoặc cùng trống. Theo BR15, hóa đơn đã chốt phải được bảo vệ khỏi sửa trực tiếp. Hai file chỉ dựng bảng và chưa thực thi khóa ghi theo trạng thái này.

### CHI_TIET_HOA_DON_TONG

Mỗi dòng đại diện cho một hóa đơn phòng được đưa vào một lần quyết toán.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_hoa_don_tong` | `int` | `NOT NULL` · thành phần PK ghép · FK → `HOA_DON_TONG.ma_hoa_don_tong` | Lần quyết toán chứa hóa đơn phòng này. | `1` |
| `ma_hoa_don_phong` | `int` | `NOT NULL` · thành phần PK ghép · FK → `HOA_DON_PHONG.ma_hoa_don_phong` | Hóa đơn phòng được đưa vào lần quyết toán. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_CHI_TIET_HOA_DON_TONG` trên `(ma_hoa_don_tong, ma_hoa_don_phong)`. `CLUSTERED`.
- FK `FK_CHI_TIET_HOA_DON_TONG_HOA_DON_PHONG`. `(ma_hoa_don_phong)` → `HOA_DON_PHONG(ma_hoa_don_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_CHI_TIET_HOA_DON_TONG_HOA_DON_TONG`. `(ma_hoa_don_tong)` → `HOA_DON_TONG(ma_hoa_don_tong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.

**Nghiệp vụ.** PK ghép bảo vệ một cặp hóa đơn tổng–hóa đơn phòng khỏi ghi trùng. Nghiệp vụ phải bảo đảm hóa đơn phòng và lần quyết toán thuộc cùng lượt.

### KHOAN_COC

Mỗi dòng đại diện cho một giao dịch nhận cọc của một đơn.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_coc` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã giao dịch nhận cọc trong hệ thống. | `1` |
| `ma_don` | `int` | `NOT NULL` · FK → `DON_DAT_PHONG.ma_don` | Đơn mà khoản cọc được thu. | `1` |
| `ma_giao_dich_coc` | `varchar(100)` | `NOT NULL` · duy nhất · `UQ_KHOAN_COC_giao_dich` · CHECK `CK_KHOAN_COC_giao_dich` | Mã giao dịch nhận cọc dùng để đối soát và chống ghi trùng. | `'COC-MAU-001'` |
| `so_tien_nhan` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_KHOAN_COC_so_tien` | Số cọc thực nhận, tính bằng VND. | `540000` |
| `phuong_thuc` | `varchar(24)` | `NOT NULL` | Cách khách nộp cọc. | `'CHUYEN_KHOAN'` |
| `luc_nhan` | `datetime2(0)` | `NOT NULL` | Thời điểm khách nộp khoản cọc. | `'2026-12-01T10:08:00'` |
| `ma_nv_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ghi nhận khoản cọc. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_KHOAN_COC` trên `(ma_coc)`. `CLUSTERED`.
- UNIQUE `UQ_KHOAN_COC_giao_dich` trên `(ma_giao_dich_coc)`. `NONCLUSTERED`.
- FK `FK_KHOAN_COC_DON`. `(ma_don)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_KHOAN_COC_NV_NHAN`. `(ma_nv_nhan)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_KHOAN_COC_giao_dich`. `(len([ma_giao_dich_coc])>(0))`.
- CHECK `CK_KHOAN_COC_so_tien`. `([so_tien_nhan]>(0))`.

**Nghiệp vụ.** Cọc thực nhận có thể khác mức cọc đã báo hoặc đã chốt ở từng thời điểm. BR21–23 dùng giao dịch thu thực tế để đối chiếu, không đồng nhất hai loại số tiền.

### PHAN_BO_THU

Mỗi dòng đại diện cho một phần của khoản thu được phân bổ vào một hóa đơn phòng trong một lần quyết toán.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_khoan_thu` | `int` | `NOT NULL` · thành phần PK ghép · FK → `KHOAN_THU.ma_khoan_thu` | Khoản thu mà số tiền này được trích để phân bổ. | `1` |
| `ma_hoa_don_tong` | `int` | `NOT NULL` · thành phần PK ghép · thành phần FK ghép · `FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG` | Lần quyết toán ghi nhận việc phân bổ. | `1` |
| `ma_hoa_don_phong` | `int` | `NOT NULL` · thành phần PK ghép · thành phần FK ghép · `FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG` | Hóa đơn phòng nhận phần tiền trong lần quyết toán. | `1` |
| `so_tien_phan_bo` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_PHAN_BO_THU_so_tien` | Số tiền phân bổ vào hóa đơn phòng trong lần này, tính bằng VND. | `1260000` |

**Ràng buộc cấp bảng**

- PK `PK_PHAN_BO_THU` trên `(ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong)`. `CLUSTERED`.
- FK `FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG`. `(ma_hoa_don_tong, ma_hoa_don_phong)` → `CHI_TIET_HOA_DON_TONG(ma_hoa_don_tong, ma_hoa_don_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAN_BO_THU_KHOAN_THU`. `(ma_khoan_thu)` → `KHOAN_THU(ma_khoan_thu)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_PHAN_BO_THU_so_tien`. `([so_tien_phan_bo]>(0))`.

**Nghiệp vụ.** CHECK yêu cầu số phân bổ dương, FK ghép buộc đích nằm trong chi tiết của đúng hóa đơn tổng đã chọn. Kiểm tra khoản thu có cùng lượt, tổng lũy kế không vượt khoản đã thu và không vượt công nợ thuộc BR16.

### CHI_TIET_HOA_DON_PHONG

Mỗi dòng đại diện cho một dòng tiền đêm, tiền gói hoặc phí phát sinh trên hóa đơn phòng.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_dong_hd` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã dòng hóa đơn. | `1` |
| `ma_hoa_don_phong` | `int` | `NOT NULL` · duy nhất có lọc · `UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem` · FK → `HOA_DON_PHONG.ma_hoa_don_phong` | Hóa đơn phòng chứa dòng tiền. | `1` |
| `dien_giai` | `nvarchar(500)` | `NOT NULL` | Diễn giải khoản thu trên dòng. | `N'Tiền phòng ba đêm'` |
| `so_luong` | `decimal(12,3)` | `NOT NULL` | Số đơn vị tính tiền. Tiền đêm dùng số nguyên, tiền gói dùng đúng 1. | `3.000` |
| `don_gia` | `decimal(19,0)` | `NOT NULL` | Đơn giá tính tiền trên dòng, tính bằng VND. | `600000` |
| `ma_phat_sinh` | `int` | `NULL` · duy nhất có lọc · `UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh` · FK → `PHAT_SINH_CHANG.ma_phat_sinh` | Lần phát sinh làm nguồn cho dòng phí. | `NULL` |
| `ma_xac_nhan_goi` | `int` | `NULL` · duy nhất có lọc · `UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi` · FK → `XAC_NHAN_DON.ma_xac_nhan` | Bản xác nhận gói làm nguồn cho dòng tiền gói. | `NULL` |
| `loai_dong` | `varchar(20)` | `NULL` · cột tính, không `PERSISTED` · chỉ đọc | Có mã xác nhận gói là TIEN_GOI. Có mã phát sinh là PHI_PHAT_SINH. Cả hai trống là TIEN_PHONG_DEM. | `'TIEN_PHONG_DEM'` |

**Ràng buộc cấp bảng**

- PK `PK_CHI_TIET_HOA_DON_PHONG` trên `(ma_dong_hd)`. `CLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh` trên `(ma_phat_sinh)` khi `([ma_phat_sinh] IS NOT NULL)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi` trên `(ma_xac_nhan_goi)` khi `([ma_xac_nhan_goi] IS NOT NULL)`. `NONCLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem` trên `(ma_hoa_don_phong)` khi `([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)`. `NONCLUSTERED`.
- FK `FK_CHI_TIET_HOA_DON_PHONG_HOA_DON`. `(ma_hoa_don_phong)` → `HOA_DON_PHONG(ma_hoa_don_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH`. `(ma_phat_sinh)` → `PHAT_SINH_CHANG(ma_phat_sinh)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI`. `(ma_xac_nhan_goi)` → `XAC_NHAN_DON(ma_xac_nhan)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_CHI_TIET_HOA_DON_PHONG_gia_va_so_luong`. `([so_luong]>(0) AND [don_gia]>=(0))`.
- CHECK `CK_CHI_TIET_HOA_DON_PHONG_nguon`. `([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL AND [so_luong]=floor([so_luong]) OR [ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NOT NULL AND [so_luong]=(1) OR [ma_phat_sinh] IS NOT NULL AND [ma_xac_nhan_goi] IS NULL)`.

**Công thức cột tính**

- `loai_dong` = `(CONVERT([varchar](20),case when [ma_xac_nhan_goi] IS NOT NULL then 'TIEN_GOI' when [ma_phat_sinh] IS NOT NULL then 'PHI_PHAT_SINH' else 'TIEN_PHONG_DEM' end))`.

**Nghiệp vụ.** Chỉ mục có lọc giới hạn một dòng đêm mỗi hóa đơn và một lần dùng mỗi phát sinh hoặc xác nhận gói. Đúng chặng, đúng phiên bản gói, phí đã xác nhận và bảo vệ hóa đơn đã chốt là kiểm tra nghiệp vụ (BR13–15).

### XU_LY_COC

Mỗi dòng đại diện cho một giao dịch hoàn, giữ lại hoặc cấn trừ một phần cọc.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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
| `ma_hoa_don_tong` | `int` | `NULL` · thành phần FK ghép · `FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG` | Lần quyết toán nhận cấn cọc khi loại xử lý là CAN_TRU. | `1` |
| `ma_hoa_don_phong` | `int` | `NULL` · thành phần FK ghép · `FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG` | Hóa đơn phòng nhận cấn cọc trong lần quyết toán. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_XU_LY_COC` trên `(ma_xu_ly_coc)`. `CLUSTERED`.
- UNIQUE `UQ_XU_LY_COC_giao_dich` trên `(ma_giao_dich_xu_ly)`. `NONCLUSTERED`.
- FK `FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG`. `(ma_hoa_don_tong, ma_hoa_don_phong)` → `CHI_TIET_HOA_DON_TONG(ma_hoa_don_tong, ma_hoa_don_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XU_LY_COC_KHOAN_COC`. `(ma_coc)` → `KHOAN_COC(ma_coc)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XU_LY_COC_NV_XU_LY`. `(ma_nv_xu_ly)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XU_LY_COC_XAC_NHAN`. `(ma_xac_nhan)` → `XAC_NHAN_DON(ma_xac_nhan)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_XU_LY_COC_giao_dich`. `(len([ma_giao_dich_xu_ly])>(0))`.
- CHECK `CK_XU_LY_COC_hoa_don`. `([loai_xu_ly]='CAN_TRU' AND [ma_hoa_don_tong] IS NOT NULL AND [ma_hoa_don_phong] IS NOT NULL OR ([loai_xu_ly]='GIU_LAI' OR [loai_xu_ly]='HOAN') AND [ma_hoa_don_tong] IS NULL AND [ma_hoa_don_phong] IS NULL)`.
- CHECK `CK_XU_LY_COC_ly_do`. `(len([ly_do])>(0))`.
- CHECK `CK_XU_LY_COC_so_tien`. `([so_tien]>(0))`.

**Nghiệp vụ.** CHECK ràng buộc hai mã hóa đơn cùng có khi cấn trừ. FK của khoản cọc và bản xác nhận chỉ kiểm từng nguồn tồn tại. Cùng đơn, đúng phiên bản có hiệu lực và tổng số xử lý không vượt cọc thực nhận phải được đối chiếu theo BR23–25 và BR38.

### DIEU_CHINH_HOA_DON

Mỗi dòng đại diện cho một đề nghị điều chỉnh số tiền của một hóa đơn phòng.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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

**Ràng buộc cấp bảng**

- PK `PK_DIEU_CHINH_HOA_DON` trên `(ma_dieu_chinh)`. `CLUSTERED`.
- FK `FK_DIEU_CHINH_HOA_DON_BOI_THUONG`. `(ma_boi_thuong)` → `BOI_THUONG_SU_CO(ma_boi_thuong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_DIEU_CHINH_HOA_DON_HOA_DON`. `(ma_hoa_don_phong)` → `HOA_DON_PHONG(ma_hoa_don_phong)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_DIEU_CHINH_HOA_DON_NV_DUYET`. `(ma_nv_duyet)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN`. `(ma_nv_ghi_nhan)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_DIEU_CHINH_HOA_DON_duyet`. `([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [thoi_diem_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [thoi_diem_duyet] IS NOT NULL AND [thoi_diem_duyet]>=[thoi_diem_ghi_nhan])`.
- CHECK `CK_DIEU_CHINH_HOA_DON_ly_do`. `(len([ly_do])>(0))`.
- CHECK `CK_DIEU_CHINH_HOA_DON_so_tien`. `([so_tien_dieu_chinh]<>(0))`.

**Nghiệp vụ.** CHECK buộc trạng thái duyệt đi cùng người và thời điểm, và số tiền điều chỉnh khác 0. BR33 yêu cầu đúng quyền duyệt và chỉ đưa điều chỉnh đã duyệt vào công nợ.

## TV5 · Quản lý

13 bảng, 77 cột.

### BO_PHAN

Mỗi dòng đại diện cho một bộ phận trong khách sạn.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_bo_phan` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã bộ phận. | `1` |
| `ten_bo_phan` | `nvarchar(100)` | `NOT NULL` | Tên bộ phận dùng khi phân công. | `N'Lễ tân'` |
| `trang_thai` | `varchar(24)` | `NOT NULL` | Tình trạng hoạt động của bộ phận. | `'HOAT_DONG'` |

**Ràng buộc cấp bảng**

- PK `PK_BO_PHAN` trên `(ma_bo_phan)`. `CLUSTERED`.

### HANG_PHONG

Mỗi dòng đại diện cho một hạng phòng dùng khi báo giá và đặt phòng.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_hang` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã hạng phòng. | `1` |
| `ten_hang` | `nvarchar(100)` | `NOT NULL` | Tên hạng phòng dùng trong tìm kiếm và báo giá. | `N'Phòng tiêu chuẩn'` |
| `mo_ta` | `nvarchar(500)` | `NULL` | Mô tả đặc điểm của hạng phòng. | `N'Phòng hai khách'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · CHECK `CK_HANG_PHONG_trang_thai` | Trạng thái mở bán hoặc ngừng bán của hạng. | `'MO_BAN'` |

**Ràng buộc cấp bảng**

- PK `PK_HANG_PHONG` trên `(ma_hang)`. `CLUSTERED`.
- CHECK `CK_HANG_PHONG_trang_thai`. `([trang_thai]='NGUNG_BAN' OR [trang_thai]='MO_BAN')`.

### GOI_LUU_TRU

Mỗi dòng đại diện cho một phiên bản gói lưu trú được bán cho một hạng phòng.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_goi` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã của một phiên bản gói. | `1` |
| `ma_hang` | `int` | `NOT NULL` · FK → `HANG_PHONG.ma_hang` | Hạng phòng mà phiên bản gói áp dụng. | `1` |
| `ten_goi` | `nvarchar(150)` | `NOT NULL` | Tên thương mại của gói. | `N'Nghỉ cuối tuần'` |
| `phien_ban` | `int` | `NOT NULL` · CHECK `CK_GOI_LUU_TRU_phien_ban` | Số phiên bản gói, bắt đầu từ một. | `1` |
| `so_dem_co_dinh` | `int` | `NULL` · CHECK `CK_GOI_LUU_TRU_so_dem` | Số đêm bắt buộc nếu gói có số đêm cố định. | `3` |
| `gia_goi` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_GOI_LUU_TRU_gia` | Giá danh mục của phiên bản gói, tính bằng VND. | `1900000` |
| `trang_thai_mo_ban` | `varchar(20)` | `NOT NULL` · CHECK `CK_GOI_LUU_TRU_mo_ban` | Trạng thái mở bán của phiên bản gói. | `'MO_BAN'` |

**Ràng buộc cấp bảng**

- PK `PK_GOI_LUU_TRU` trên `(ma_goi)`. `CLUSTERED`.
- FK `FK_GOI_LUU_TRU_HANG_PHONG`. `(ma_hang)` → `HANG_PHONG(ma_hang)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_GOI_LUU_TRU_gia`. `([gia_goi]>=(0))`.
- CHECK `CK_GOI_LUU_TRU_mo_ban`. `([trang_thai_mo_ban]='NGUNG_BAN' OR [trang_thai_mo_ban]='MO_BAN')`.
- CHECK `CK_GOI_LUU_TRU_phien_ban`. `([phien_ban]>(0))`.
- CHECK `CK_GOI_LUU_TRU_so_dem`. `([so_dem_co_dinh] IS NULL OR [so_dem_co_dinh]>(0))`.

**Nghiệp vụ.** Theo BR30–31 và BR37, giá cho một đơn gói lấy từ lần chốt, còn hạn mức dịch vụ tính theo cả kỳ. Giá tại danh mục là giá dùng cho báo giá mới.

### CHI_TIET_GOI

Mỗi dòng đại diện cho một dịch vụ đi kèm một phiên bản gói.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_goi` | `int` | `NOT NULL` · thành phần PK ghép · FK → `GOI_LUU_TRU.ma_goi` | Phiên bản gói được hưởng dịch vụ. | `1` |
| `ma_dich_vu` | `int` | `NOT NULL` · thành phần PK ghép · FK → `DICH_VU.ma_dich_vu` | Dịch vụ được kèm theo gói. | `1` |
| `so_luong_kem` | `decimal(12,3)` | `NULL` · CHECK `CK_CHI_TIET_GOI_so_luong` | Hạn mức số lượng của dịch vụ trong gói. Theo nghiệp vụ, NULL biểu thị không giới hạn. | `2.000` |

**Ràng buộc cấp bảng**

- PK `PK_CHI_TIET_GOI` trên `(ma_goi, ma_dich_vu)`. `CLUSTERED`.
- FK `FK_CHI_TIET_GOI_DICH_VU`. `(ma_dich_vu)` → `DICH_VU(ma_dich_vu)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_CHI_TIET_GOI_GOI_LUU_TRU`. `(ma_goi)` → `GOI_LUU_TRU(ma_goi)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_CHI_TIET_GOI_so_luong`. `([so_luong_kem] IS NULL OR [so_luong_kem]>(0))`.

### NHAN_VIEN

Mỗi dòng đại diện cho một nhân viên có thể tham gia nghiệp vụ.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_nhan_vien` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã nhân viên. | `1` |
| `ho_ten` | `nvarchar(150)` | `NOT NULL` | Họ tên nhân viên ghi trên nghiệp vụ. | `N'Nhân Viên Mẫu'` |
| `sql_login` | `sysname` | `NULL` · duy nhất có lọc · `UX_NHAN_VIEN_sql_login` | Tên tài khoản SQL được gắn với nhân viên. | `N'nv_mau'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · CHECK `CK_NHAN_VIEN_trang_thai` | Tình trạng hồ sơ hoạt động hoặc vô hiệu. | `'HOAT_DONG'` |

**Ràng buộc cấp bảng**

- PK `PK_NHAN_VIEN` trên `(ma_nhan_vien)`. `CLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_NHAN_VIEN_sql_login` trên `(sql_login)` khi `([sql_login] IS NOT NULL)`. `NONCLUSTERED`.
- CHECK `CK_NHAN_VIEN_trang_thai`. `([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG')`.

### BANG_GIA_PHONG

Mỗi dòng đại diện cho một mức giá đêm cho một hạng, loại đêm và khoảng hiệu lực.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_gia` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã mức giá trong bảng giá. | `1` |
| `ma_hang` | `int` | `NOT NULL` · FK → `HANG_PHONG.ma_hang` | Hạng phòng áp dụng mức giá. | `1` |
| `loai_dem` | `varchar(12)` | `NOT NULL` · CHECK `CK_BANG_GIA_PHONG_loai_dem` | Loại đêm để chọn bảng giá, thường hoặc lễ. | `'THUONG'` |
| `tu_ngay` | `date` | `NOT NULL` | Ngày đầu của khoảng hiệu lực. | `'2026-12-01'` |
| `den_ngay` | `date` | `NULL` | Ngày kết thúc hiệu lực. NULL khi chưa xác định ngày kết thúc. | `'2027-01-01'` |
| `don_gia` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_BANG_GIA_PHONG_don_gia` | Đơn giá một đêm cho hạng và loại đêm, tính bằng VND. | `600000` |
| `ma_nv_cap_nhat` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên cập nhật mức giá. | `1` |
| `luc_cap_nhat` | `datetime2(0)` | `NOT NULL` | Thời điểm cập nhật mức giá. | `'2026-11-30T10:00:00'` |

**Ràng buộc cấp bảng**

- PK `PK_BANG_GIA_PHONG` trên `(ma_gia)`. `CLUSTERED`.
- UNIQUE `UQ_BANG_GIA_PHONG_hang_loai_tu` trên `(ma_hang, loai_dem, tu_ngay)`. `NONCLUSTERED`.
- FK `FK_BANG_GIA_PHONG_HANG`. `(ma_hang)` → `HANG_PHONG(ma_hang)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_BANG_GIA_PHONG_NV_CAP_NHAT`. `(ma_nv_cap_nhat)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_BANG_GIA_PHONG_don_gia`. `([don_gia]>=(0))`.
- CHECK `CK_BANG_GIA_PHONG_hieu_luc`. `([den_ngay] IS NULL OR [den_ngay]>[tu_ngay])`.
- CHECK `CK_BANG_GIA_PHONG_loai_dem`. `([loai_dem]='LE' OR [loai_dem]='THUONG')`.

**Nghiệp vụ.** UNIQUE buộc bộ hạng–loại đêm–ngày bắt đầu duy nhất. Việc các khoảng giá không chồng nhau và việc chọn biểu giá theo số đêm thuộc kiểm tra nghiệp vụ (BR09, BR40).

### LICH_NGAY_LE

Mỗi dòng đại diện cho một ngày lịch được xác nhận là ngày lễ.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ngay_le` | `date` | `NOT NULL` · PK | Ngày được xác nhận là ngày lễ. | `'2026-09-02'` |
| `ten_dip_le` | `nvarchar(150)` | `NOT NULL` | Tên dịp lễ ứng với ngày lịch. | `N'Quốc khánh'` |
| `nguon_lich` | `nvarchar(250)` | `NOT NULL` | Nguồn lịch được quản lý dùng để đối chiếu. | `N'Lịch lễ minh họa'` |
| `ma_nv_xac_nhan` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên xác nhận ngày lễ. | `1` |
| `luc_xac_nhan` | `datetime2(0)` | `NOT NULL` | Thời điểm xác nhận mục lịch lễ. | `'2026-01-02T09:00:00'` |

**Ràng buộc cấp bảng**

- PK `PK_LICH_NGAY_LE` trên `(ngay_le)`. `CLUSTERED`.
- FK `FK_LICH_NGAY_LE_NV_XAC_NHAN`. `(ma_nv_xac_nhan)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.

### NHAT_KY_KIEM_TOAN

Mỗi dòng đại diện cho một sự kiện kiểm toán gắn với thao tác và đối tượng.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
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

**Ràng buộc cấp bảng**

- PK `PK_NHAT_KY_KIEM_TOAN` trên `(ma_nhat_ky)`. `CLUSTERED`.
- FK `FK_NHAT_KY_KIEM_TOAN_KHACH`. `(ma_khach)` → `KHACH_HANG(ma_khach)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN`. `(ma_nhan_vien)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_NHAT_KY_KIEM_TOAN_nguoi_thuc_hien`. `([ma_nhan_vien] IS NULL OR [ma_khach] IS NULL)`.

**Nghiệp vụ.** CHECK cấm ghi đồng thời mã nhân viên và mã khách, và cho phép cả hai trống. Bảng lưu sự kiện do cơ chế kiểm toán ghi, không tự sinh lịch sử.

### PHONG

Mỗi dòng đại diện cho một phòng vật lý của khách sạn.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_phong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã nội bộ của phòng. | `1` |
| `so_phong` | `nvarchar(20)` | `NOT NULL` · duy nhất · `UQ_PHONG_so_phong` | Số hoặc ký hiệu phòng hiển thị cho khách sạn. | `N'A101'` |
| `ma_hang` | `int` | `NOT NULL` · FK → `HANG_PHONG.ma_hang` | Hạng hiện hành của phòng. | `1` |
| `trang_thai_kinh_doanh` | `varchar(20)` | `NOT NULL` · CHECK `CK_PHONG_trang_thai_kinh_doanh` | Trạng thái phòng được đưa vào kinh doanh. | `'DANG_KINH_DOANH'` |

**Ràng buộc cấp bảng**

- PK `PK_PHONG` trên `(ma_phong)`. `CLUSTERED`.
- UNIQUE `UQ_PHONG_so_phong` trên `(so_phong)`. `NONCLUSTERED`.
- FK `FK_PHONG_HANG_PHONG`. `(ma_hang)` → `HANG_PHONG(ma_hang)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_PHONG_trang_thai_kinh_doanh`. `([trang_thai_kinh_doanh]='NGUNG_KINH_DOANH' OR [trang_thai_kinh_doanh]='DANG_KINH_DOANH')`.

**Nghiệp vụ.** Theo BR41, chỉ đổi hạng nếu phòng không có khách, giữ phòng, đặt trước hoặc bảo trì liên quan. FK hạng bảo vệ mã hạng tồn tại.

### VAI_TRO

Mỗi dòng đại diện cho một vai trò nghiệp vụ của nhân viên.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_vai_tro` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã danh mục vai trò. | `1` |
| `ten_vai_tro` | `nvarchar(100)` | `NOT NULL` | Tên vai trò nghiệp vụ. | `N'Lễ tân'` |
| `mo_ta` | `nvarchar(500)` | `NULL` | Diễn giải phần việc đi kèm vai trò. | `N'Xếp phòng và liên hệ khách'` |

**Ràng buộc cấp bảng**

- PK `PK_VAI_TRO` trên `(ma_vai_tro)`. `CLUSTERED`.

### PHAN_CONG_VAI_TRO

Mỗi dòng đại diện cho một lần giao vai trò cho nhân viên trong một khoảng thời gian.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_phan_cong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã lần phân công. | `1` |
| `ma_nhan_vien` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên được giao vai trò. | `1` |
| `ma_vai_tro` | `int` | `NOT NULL` · FK → `VAI_TRO.ma_vai_tro` | Vai trò được giao cho nhân viên. | `1` |
| `ma_bo_phan` | `int` | `NULL` · FK → `BO_PHAN.ma_bo_phan` | Bộ phận trong phạm vi phân công nếu xác định được. | `1` |
| `tu_luc` | `datetime2(0)` | `NOT NULL` | Thời điểm bắt đầu hiệu lực phân công. | `'2026-12-01T08:00:00'` |
| `den_luc` | `datetime2(0)` | `NULL` | Thời điểm hết hiệu lực, NULL nếu chưa định thời điểm kết thúc. | `NULL` |
| `ma_nv_phan_cong` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên giao vai trò nếu có ghi nhận. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_PHAN_CONG_VAI_TRO` trên `(ma_phan_cong)`. `CLUSTERED`.
- FK `FK_PHAN_CONG_VAI_TRO_BO_PHAN`. `(ma_bo_phan)` → `BO_PHAN(ma_bo_phan)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAN_CONG_VAI_TRO_NHAN_VIEN`. `(ma_nhan_vien)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAN_CONG_VAI_TRO_NV_PHAN_CONG`. `(ma_nv_phan_cong)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_PHAN_CONG_VAI_TRO_VAI_TRO`. `(ma_vai_tro)` → `VAI_TRO(ma_vai_tro)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_PHAN_CONG_VAI_TRO_hieu_luc`. `([den_luc] IS NULL OR [den_luc]>[tu_luc])`.

**Nghiệp vụ.** Thời hạn phân công và người giao vai trò là dữ liệu nghiệp vụ. Bảng này không đồng nghĩa với việc đã cấp vai trò hay quyền truy cập trên SQL Server.

### XU_LY_SU_CO

Mỗi dòng đại diện cho một quyết định xử lý sự cố, có thể dựa trên phương án đổi.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_xu_ly_su_co` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã quyết định xử lý sự cố. | `1` |
| `ma_su_co` | `int` | `NULL` · FK → `SU_CO_PHONG.ma_su_co` | Sự cố lưu trực tiếp với quyết định độc lập. Để trống nếu dùng phương án. | `NULL` |
| `ma_phuong_an` | `int` | `NULL` · thành phần FK ghép · `FK_XU_LY_SU_CO_PHUONG_AN` | Phương án có gắn sự cố làm nguồn cho quyết định, nếu có. | `1` |
| `ma_nv_quyet_dinh` | `int` | `NOT NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Nhân viên ra quyết định xử lý. | `1` |
| `luc_quyet_dinh` | `datetime2(0)` | `NOT NULL` | Thời điểm quyết định xử lý. | `'2026-12-06T09:40:00'` |
| `noi_dung_xu_ly` | `nvarchar(2000)` | `NOT NULL` · CHECK `CK_XU_LY_SU_CO_noi_dung` | Nội dung biện pháp xử lý được quyết định. | `N'Kiểm tra khóa và ghi nhận nhu cầu hỗ trợ'` |
| `yeu_cau_phuong_an_co_su_co` | `bit` | `NULL` · cột tính `PERSISTED` · chỉ đọc · thành phần FK ghép · `FK_XU_LY_SU_CO_PHUONG_AN` | Cột kỹ thuật hằng 1 để FK chỉ cho chọn phương án đã gắn sự cố. | `1` |

**Ràng buộc cấp bảng**

- PK `PK_XU_LY_SU_CO` trên `(ma_xu_ly_su_co)`. `CLUSTERED`.
- FK `FK_XU_LY_SU_CO_NV_QUYET_DINH`. `(ma_nv_quyet_dinh)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XU_LY_SU_CO_PHUONG_AN`. `(ma_phuong_an, yeu_cau_phuong_an_co_su_co)` → `PHUONG_AN_DOI_PHONG(ma_phuong_an, co_su_co)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_XU_LY_SU_CO_SU_CO`. `(ma_su_co)` → `SU_CO_PHONG(ma_su_co)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_XU_LY_SU_CO_nguon_su_co`. `([ma_su_co] IS NOT NULL AND [ma_phuong_an] IS NULL OR [ma_su_co] IS NULL AND [ma_phuong_an] IS NOT NULL)`.
- CHECK `CK_XU_LY_SU_CO_noi_dung`. `(len([noi_dung_xu_ly])>(0))`.

**Công thức cột tính**

- `yeu_cau_phuong_an_co_su_co` = `(CONVERT([bit],(1)))`.

**Nghiệp vụ.** CHECK buộc chọn đúng một nguồn. Cặp FK có cột tính buộc phương án tham chiếu phải đang gắn sự cố. Đổi sang một mã sự cố khác trên phương án sẽ làm dữ kiện tra cứu thay đổi; FK này không lưu ảnh lịch sử của mã sự cố.

### BOI_THUONG_SU_CO

Mỗi dòng đại diện cho một hồ sơ bồi thường hoặc voucher đối với một đơn.

| Cột | Kiểu SQL Server | Ràng buộc | Ý nghĩa | Ví dụ hợp lệ |
|---|---|---|---|---|
| `ma_boi_thuong` | `int` | `NOT NULL` · `IDENTITY(1,1)` · PK | Mã hồ sơ hỗ trợ bồi thường. | `1` |
| `ma_xu_ly_su_co` | `int` | `NULL` · FK → `XU_LY_SU_CO.ma_xu_ly_su_co` | Quyết định xử lý được dùng làm căn cứ, nếu có. | `1` |
| `ma_phan_hoi` | `int` | `NULL` · FK → `PHAN_HOI.ma_phan_hoi` | Phản hồi của khách được dùng làm căn cứ, nếu có. | `1` |
| `ma_don` | `int` | `NOT NULL` · FK → `DON_DAT_PHONG.ma_don` | Đơn đích của hồ sơ. Bản chuyển tiếp yêu cầu lưu mã này dù căn cứ có thể chỉ ra đơn. | `1` |
| `loai_ho_tro` | `varchar(12)` | `NOT NULL` | Loại hỗ trợ là bồi thường hoặc voucher. | `'BOI_THUONG'` |
| `gia_tri` | `decimal(19,0)` | `NOT NULL` · CHECK `CK_BOI_THUONG_SU_CO_gia_tri` | Giá trị hỗ trợ ghi nhận, tính bằng VND. | `100000` |
| `ma_voucher` | `varchar(100)` | `NULL` · duy nhất có lọc · `UX_BOI_THUONG_SU_CO_ma_voucher` | Mã voucher nếu hỗ trợ bằng voucher. Hồ sơ bồi thường để trống. | `NULL` |
| `ly_do` | `nvarchar(1000)` | `NOT NULL` · CHECK `CK_BOI_THUONG_SU_CO_ly_do` | Lý do đề nghị hỗ trợ hoặc bồi thường. | `N'Cửa phòng cần bảo trì'` |
| `trang_thai` | `varchar(20)` | `NOT NULL` · `DEFAULT ('CHO_DUYET')` | Trạng thái chờ duyệt, đã duyệt hoặc từ chối. | `'CHO_DUYET'` |
| `ma_nv_duyet` | `int` | `NULL` · FK → `NHAN_VIEN.ma_nhan_vien` | Người quyết định duyệt hoặc từ chối hỗ trợ. | `NULL` |
| `luc_duyet` | `datetime2(0)` | `NULL` | Thời điểm quyết định duyệt hoặc từ chối. | `NULL` |

**Ràng buộc cấp bảng**

- PK `PK_BOI_THUONG_SU_CO` trên `(ma_boi_thuong)`. `CLUSTERED`.
- Chỉ mục UNIQUE có lọc `UX_BOI_THUONG_SU_CO_ma_voucher` trên `(ma_voucher)` khi `([ma_voucher] IS NOT NULL)`. `NONCLUSTERED`.
- FK `FK_BOI_THUONG_SU_CO_DON`. `(ma_don)` → `DON_DAT_PHONG(ma_don)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_BOI_THUONG_SU_CO_NV_DUYET`. `(ma_nv_duyet)` → `NHAN_VIEN(ma_nhan_vien)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_BOI_THUONG_SU_CO_PHAN_HOI`. `(ma_phan_hoi)` → `PHAN_HOI(ma_phan_hoi)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- FK `FK_BOI_THUONG_SU_CO_XU_LY`. `(ma_xu_ly_su_co)` → `XU_LY_SU_CO(ma_xu_ly_su_co)`. `ON DELETE NO ACTION`, `ON UPDATE NO ACTION`.
- CHECK `CK_BOI_THUONG_SU_CO_duyet`. `([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [luc_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [luc_duyet] IS NOT NULL)`.
- CHECK `CK_BOI_THUONG_SU_CO_gia_tri`. `([gia_tri]>(0))`.
- CHECK `CK_BOI_THUONG_SU_CO_loai`. `([loai_ho_tro]='BOI_THUONG' AND [ma_voucher] IS NULL OR [loai_ho_tro]='VOUCHER' AND ([ma_voucher] IS NULL OR len([ma_voucher])>(0)) AND ([trang_thai]<>'DA_DUYET' OR [ma_voucher] IS NOT NULL))`.
- CHECK `CK_BOI_THUONG_SU_CO_ly_do`. `(len([ly_do])>(0))`.
- CHECK `CK_BOI_THUONG_SU_CO_nguon`. `([ma_xu_ly_su_co] IS NOT NULL OR [ma_phan_hoi] IS NOT NULL)`.

**Nghiệp vụ.** Bản chuyển tiếp có mã đơn đích bắt buộc, cần ít nhất một căn cứ và chấp nhận cả hai căn cứ cùng có. SQL chỉ kiểm từng FK. Việc các căn cứ cùng chỉ về đơn đích hoặc cùng lượt phải được đối chiếu theo BR29, BR36 và BR39.

## Đối chiếu với tài liệu cũ

- Bản nháp mô tả một số cột thay đổi, gộp nhiều cột vào một dòng và có cả các đầu ra chỉ đọc. Bản này kiểm đếm từng cột vật lý và cột tính trong 39 bảng. Các đầu ra ngoài bảng và truy vấn hủy, đối soát của bản nháp nằm ngoài phạm vi từ điển.
- Dòng hướng dẫn ghi chính sách trong bản nháp còn nói nhập tỷ lệ cọc. DDL hiện ghi `loai_ky_ap_dung` và `mien_coc_ap_dung`. `ty_le_coc_ap_dung` là cột tính. Mức lễ hiện hành là **100.00%**, thường **30.00%**, thường được miễn **0.00%**.
- Lược đồ nghiệp vụ mô tả giờ nhận, việc giữ bản xác nhận và bảo vệ hóa đơn đã chốt. Các mô tả này không phải ràng buộc của gói chỉ tạo bảng. Ví dụ, CHECK của `DON_DAT_PHONG` yêu cầu dữ kiện xác nhận trên đơn nhưng chưa đòi hỏi phải lưu một dòng `XAC_NHAN_DON`. CHECK của `HOA_DON_PHONG` xác minh dữ kiện chốt, còn khóa ghi sau khi chốt nằm ngoài hai file.
- Thiết kế đích đề cập bỏ mã đơn lặp ở `PHUONG_AN_DOI_PHONG` và `BOI_THUONG_SU_CO`. Bản DDL chuyển tiếp vẫn giữ cả hai cột `ma_don NOT NULL`. Cả hai căn cứ bồi thường có thể cùng được ghi.
- Một số mô tả nghiệp vụ nói phiếu dọn trỏ đúng loại bàn giao, khoản xử lý cọc đi cùng đơn và các khoản phân bổ đi cùng lượt. DDL hiện chỉ kiểm các FK, CHECK và chỉ mục đã liệt kê dưới từng bảng.

## Kiểm chứng

Đối chiếu danh sách `bảng.cột` trong Markdown với metadata của DB test dựng từ cả hai file trên `main`. Kết quả **39 bảng, 320 cột, 0 thiếu, 0 thừa, 0 trùng**. Metadata gồm **18 cột tính, 94 FK, 89 CHECK, 68 chỉ mục**. Trong 68 chỉ mục có 39 chỉ mục PK. Đã ghi một bộ dữ liệu mẫu liên kết đủ 39 bảng, đọc lại 320 giá trị mẫu và hoàn tác giao dịch kiểm tra.

# Chuẩn hóa TV5 · Quản lý

Tài liệu kiểm tra 13 bảng do TV5 chủ trì theo DDL [`001_tao_bang_theo_tv.sql`](../../schema/theo-tv/001_tao_bang_theo_tv.sql). Mỗi bảng ghi khóa ứng viên, các phụ thuộc hàm (PTH), rồi kết luận 1NF, 2NF và 3NF. Ba bảng `BANG_GIA_PHONG`, `CHI_TIET_GOI` và `BOI_THUONG_SU_CO` được chứng minh chi tiết để đưa vào báo cáo.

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
