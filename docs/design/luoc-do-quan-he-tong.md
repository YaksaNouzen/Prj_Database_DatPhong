# Lược đồ quan hệ tổng · Hệ thống đặt phòng khách sạn

Bản hợp nhất để nhóm review trước khi triển khai trên SQL Server. Căn cứ gồm [đặc tả](../requirements.md), [kế hoạch](../plan.md), [phân công](../../CONTRIBUTING.md) và các lược đồ thành viên dẫn ở từng mục.

Lược đồ gồm **45 bảng**. Mỗi bảng xuất hiện một lần ở mục của thành viên chủ trì. Các view dùng chung được mô tả ở mục riêng.

- `?` cho phép `NULL`. Các thuộc tính còn lại là `NOT NULL`.
- `PK` là khóa chính, `UK` là khóa duy nhất, `FK` là khóa ngoại. Các cột trong cùng cặp ngoặc tạo thành một khóa ghép. Mỗi nhóm ghi “UK có lọc” đứng riêng là một chỉ mục duy nhất.
- UK có lọc mặc định áp dụng khi giá trị được đánh dấu `?` có mặt. Hai trường hợp lọc theo trạng thái được ghi ngay trong bảng. FK dùng `ON DELETE NO ACTION` và `ON UPDATE NO ACTION`.
- Ngày lịch dùng `date`. Lược đồ thành viên quy ước thời điểm dùng `datetime2(0)` theo giờ khách sạn. Tiền ghi bằng VND và dùng kiểu số chính xác. Kỳ lưu trú và khoảng chặn lịch dùng khoảng nửa mở `[từ ngày, đến ngày)`.

## Luồng dữ liệu chính

`KHACH_HANG` → `LUOT_LUU_TRU` → `DON_DAT_PHONG` → `CHANG_LUU_TRU` → `HOA_DON_PHONG` → `CHI_TIET_HOA_DON_TONG` ← `HOA_DON_TONG`

Một khách có thể có nhiều lượt. Một lượt đã tạo thành công có ít nhất một đơn. Một đơn có thể chưa mở chặng hoặc có nhiều chặng nối tiếp. Một chặng có tối đa một hóa đơn phòng. Một lần quyết toán có ít nhất một hóa đơn phòng, và một hóa đơn phòng có thể được thanh toán qua nhiều lần. Các mức tối thiểu cần đếm bản ghi con được kiểm tra khi hoàn tất giao dịch tương ứng.

## Danh mục bảng và khóa

### TV1 · Khách hàng

Nguồn chi tiết và trạng thái nghiệp vụ [lược đồ TV1](tv1-luoc-do-quan-he.md).

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `KHACH_HANG(ma_khach, ho_ten, so_dien_thoai, email?, so_giay_to?, sql_login?, trang_thai)` | PK `ma_khach`. UK `so_dien_thoai`. UK có lọc `email?`. UK có lọc `so_giay_to?`. UK có lọc `sql_login?` | — |
| `YEU_CAU_THAY_DOI(ma_yeu_cau_doi, ma_don, loai_yeu_cau, mo_ta_nhu_cau?, trang_thai_yc, thoi_diem_tao)` | PK `ma_yeu_cau_doi` | `ma_don` → `DON_DAT_PHONG.ma_don` |
| `PHAN_HOI(ma_phan_hoi, ma_luot, ma_don?, noi_dung, luc_gui, trang_thai, ma_nv_xu_ly?, luc_tiep_nhan?, ket_qua_xu_ly?, luc_ket_thuc?, ma_su_co?)` | PK `ma_phan_hoi` | `ma_luot` → `LUOT_LUU_TRU.ma_luot`. `(ma_luot, ma_don?)` → `DON_DAT_PHONG(ma_luot, ma_don)`. `ma_nv_xu_ly?` → `NHAN_VIEN.ma_nhan_vien`. `ma_su_co?` → `SU_CO_PHONG.ma_su_co` |

### TV2 · Lễ tân

Nguồn chi tiết và trạng thái nghiệp vụ [lược đồ TV2](tv2-luoc-do-quan-he.md).

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `LUOT_LUU_TRU(ma_luot, ma_khach)` | PK `ma_luot` | `ma_khach` → `KHACH_HANG.ma_khach` |
| `DON_DAT_PHONG(ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien?, thoi_diem_dong?, ly_do_dong?, ma_nv_dong?)` | PK `ma_don`. UK `(ma_luot, ma_don)` | `ma_luot` → `LUOT_LUU_TRU.ma_luot`. `ma_hang` → `HANG_PHONG.ma_hang`. `ma_phong_du_kien?` → `PHONG.ma_phong`. `ma_nv_dong?` → `NHAN_VIEN.ma_nhan_vien` |
| `LUOT_GIU_PHONG(ma_giu, ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, luc_het_han, hinh_thuc_tinh_gia, ma_goi?, tong_gia_da_bao, muc_coc_da_bao, luc_khach_dong_y?, luc_ket_thuc?, ly_do_ket_thuc?)` | PK `ma_giu`. UK có lọc `ma_don` khi `ly_do_ket_thuc = XAC_NHAN_DAT` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_phong` → `PHONG.ma_phong`. `ma_le_tan` → `NHAN_VIEN.ma_nhan_vien`. `ma_goi?` → `GOI_LUU_TRU.ma_goi` |
| `CHANG_LUU_TRU(ma_chang, ma_don, ma_phong, tu_dem, den_dem, hinh_thuc_tinh_gia, don_gia_ap_dung?, trang_thai, gio_vao_thuc_te, gio_ra_thuc_te?, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong?)` | PK `ma_chang`. UK có lọc `ma_don` khi `trang_thai = DANG_SU_DUNG` (đề xuất TV2) | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_phong` → `PHONG.ma_phong`. `ma_nv_mo`, `ma_nv_dong?` → `NHAN_VIEN.ma_nhan_vien` |
| `BAN_GIAO_PHONG(ma_ban_giao, ma_chang_cu, lan_ban_giao, ma_phong_cu, ma_phong_moi?, ma_chang_moi?, loai_ban_giao, luc_ban_giao, ngay_doi_lich?, ma_le_tan, ma_su_co?)` | PK `ma_ban_giao`. UK `(ma_chang_cu, lan_ban_giao)` | `ma_chang_cu`, `ma_chang_moi?` → `CHANG_LUU_TRU.ma_chang`. `ma_phong_cu`, `ma_phong_moi?` → `PHONG.ma_phong`. `ma_le_tan` → `NHAN_VIEN.ma_nhan_vien`. `ma_su_co?` → `SU_CO_PHONG.ma_su_co` |
| `XAC_NHAN_DON(ma_xac_nhan, ma_don, lan_xac_nhan, ma_giu?, ma_phuong_an?, luc_xac_nhan, ma_nv_xac_nhan, gio_check_in_thong_bao, hinh_thuc_tinh_gia, ma_goi?, tong_gia_chot, muc_coc_chot, loai_ky_ap_dung, ty_le_coc_ap_dung, moc_hoan_du_gio, moc_hoan_mot_phan_gio, ty_le_hoan_tu_moc_du, ty_le_hoan_tu_moc_mot_phan, ty_le_hoan_duoi_moc, ty_le_hoan_loi_khach_san)` | PK `ma_xac_nhan`. UK `(ma_don, lan_xac_nhan)`. UK có lọc `ma_giu` khi có giá trị. UK có lọc `ma_phuong_an` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_giu?` → `LUOT_GIU_PHONG.ma_giu`. `ma_phuong_an?` → `PHUONG_AN_DOI_PHONG.ma_phuong_an`. `ma_goi?` → `GOI_LUU_TRU.ma_goi`. `ma_nv_xac_nhan` → `NHAN_VIEN.ma_nhan_vien` |
| `GIA_DEM_XAC_NHAN(ma_xac_nhan, ngay_dem, don_gia)` | PK `(ma_xac_nhan, ngay_dem)` | `ma_xac_nhan` → `XAC_NHAN_DON.ma_xac_nhan`. |
| `LICH_SU_LIEN_HE(ma_lien_he, ma_don, ma_le_tan, thoi_diem_lien_he, kenh_lien_he, ket_qua, ma_phuong_an?, gio_hen_den?, ghi_chu?)` | PK `ma_lien_he` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_le_tan` → `NHAN_VIEN.ma_nhan_vien`. `ma_phuong_an?` → `PHUONG_AN_DOI_PHONG.ma_phuong_an` |
| `PHUONG_AN_DOI_PHONG(ma_phuong_an, ma_don, ma_yeu_cau_doi?, ma_su_co?, ma_phong_de_xuat, ma_hang_de_xuat, tu_ngay_de_xuat, den_ngay_de_xuat, hinh_thuc_tinh_gia, ma_goi_de_xuat?, tong_gia_de_xuat, ma_nv_de_xuat, luc_de_xuat, ket_qua_phan_hoi?, luc_phan_hoi?, ket_qua_ap_dung?, luc_xu_ly?, ma_nv_xu_ly?, ly_do_khong_ap_dung?)` | PK `ma_phuong_an` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_yeu_cau_doi?` → `YEU_CAU_THAY_DOI.ma_yeu_cau_doi`. `ma_su_co?` → `SU_CO_PHONG.ma_su_co`. `ma_phong_de_xuat` → `PHONG.ma_phong`. `ma_hang_de_xuat` → `HANG_PHONG.ma_hang`. `ma_goi_de_xuat?` → `GOI_LUU_TRU.ma_goi`. `ma_nv_de_xuat`, `ma_nv_xu_ly?` → `NHAN_VIEN.ma_nhan_vien` |
| `GIA_DEM_LUOT_GIU(ma_giu, ngay_dem, don_gia)` | PK `(ma_giu, ngay_dem)` | `ma_giu` → `LUOT_GIU_PHONG.ma_giu` |
| `GIA_DEM_PHUONG_AN(ma_phuong_an, ngay_dem, don_gia)` | PK `(ma_phuong_an, ngay_dem)` | `ma_phuong_an` → `PHUONG_AN_DOI_PHONG.ma_phuong_an` |
| `GIA_DEM_CHANG(ma_chang, ngay_dem, don_gia)` | PK `(ma_chang, ngay_dem)` | `ma_chang` → `CHANG_LUU_TRU.ma_chang` |

### TV3 · Vận hành khách sạn

Nguồn chi tiết và trạng thái nghiệp vụ [lược đồ TV3](tv3-luoc-do-quan-he.md).

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `CONG_VIEC_DON_PHONG(ma_viec_don, ma_ban_giao, ma_nv_giao, luc_giao, trang_thai, ma_nv_phu_trach?, ma_nv_hoan_tat?, luc_hoan_tat?, ghi_chu?)` | PK `ma_viec_don`, UK `ma_ban_giao` | `ma_ban_giao` → `BAN_GIAO_PHONG.ma_ban_giao` · TV2. `ma_nv_giao`, `ma_nv_phu_trach?`, `ma_nv_hoan_tat?` → `NHAN_VIEN.ma_nhan_vien`. |
| `SU_CO_PHONG(ma_su_co, ma_phong, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, mo_ta, trang_thai)` | PK `ma_su_co` | `ma_phong` → `PHONG.ma_phong`. `ma_nv_ghi_nhan` → `NHAN_VIEN.ma_nhan_vien`. |
| `LICH_BAO_TRI(ma_bao_tri, ma_phong, ma_su_co?, tu_ngay, den_ngay, loai_chan, trang_thai, ly_do, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, ma_nv_ket_thuc?, luc_ket_thuc?)` | PK `ma_bao_tri` | `ma_phong` → `PHONG.ma_phong`. `ma_su_co?` → `SU_CO_PHONG.ma_su_co`. `ma_nv_ghi_nhan`, `ma_nv_ket_thuc?` → `NHAN_VIEN.ma_nhan_vien`. |
| `VAT_TU(ma_vat_tu, ten_vat_tu, don_vi_tinh, co_tinh_phi, gia_ban_hien_hanh?, so_luong_ton, trang_thai)` | PK `ma_vat_tu` | — |
| `DICH_VU(ma_dich_vu, ten_dich_vu, don_vi_tinh, co_tinh_phi, gia_hien_hanh?, trang_thai)` | PK `ma_dich_vu` | — |
| `CHUNG_TU_KHO(ma_chung_tu, loai_chung_tu, ly_do, ma_nv_lap, luc_lap, trang_thai, luc_ghi_so?)` | PK `ma_chung_tu` | `ma_nv_lap` → `NHAN_VIEN.ma_nhan_vien`. |
| `CHI_TIET_CHUNG_TU_KHO(ma_dong_kho, ma_chung_tu, ma_vat_tu, so_luong)` | PK `ma_dong_kho` | `ma_chung_tu` → `CHUNG_TU_KHO.ma_chung_tu`. `ma_vat_tu` → `VAT_TU.ma_vat_tu`. |
| `PHAT_SINH_CHANG(ma_phat_sinh, ma_chang, ma_dich_vu?, ma_dong_kho?, so_luong, don_gia_ap_dung, thuoc_goi, tinh_phi, thoi_diem_su_dung, ma_nv_ghi_nhan, trang_thai, luc_xac_nhan?)` | PK `ma_phat_sinh`. UK có lọc `ma_dong_kho` | `ma_chang` → `CHANG_LUU_TRU.ma_chang`. `ma_dich_vu?` → `DICH_VU.ma_dich_vu`. `ma_dong_kho?` → `CHI_TIET_CHUNG_TU_KHO.ma_dong_kho`. `ma_nv_ghi_nhan` → `NHAN_VIEN.ma_nhan_vien` |

### TV4 · Thu ngân

Nguồn chi tiết và trạng thái nghiệp vụ [lược đồ TV4](tv4-luoc-do-quan-he.md).

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `KHOAN_COC(ma_coc, ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan)` | PK `ma_coc`, UK `ma_giao_dich_coc` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_nv_nhan` → `NHAN_VIEN.ma_nhan_vien`. |
| `XU_LY_COC(ma_xu_ly_coc, ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly, ma_xac_nhan?, ma_hoa_don_tong?, ma_hoa_don_phong?)` | PK `ma_xu_ly_coc`, UK `ma_giao_dich_xu_ly` | `ma_coc` → `KHOAN_COC.ma_coc`. `ma_nv_xu_ly` → `NHAN_VIEN.ma_nhan_vien`. `ma_xac_nhan?` → `XAC_NHAN_DON.ma_xac_nhan`. Cặp `(ma_hoa_don_tong?, ma_hoa_don_phong?)` → `CHI_TIET_HOA_DON_TONG(ma_hoa_don_tong, ma_hoa_don_phong)`. |
| `HOA_DON_PHONG(ma_hoa_don_phong, ma_chang, trang_thai, luc_lap, ma_nv_chot?, luc_chot?)` | PK `ma_hoa_don_phong`, UK `ma_chang` | `ma_chang` → `CHANG_LUU_TRU.ma_chang`. `ma_nv_chot?` → `NHAN_VIEN.ma_nhan_vien`. |
| `CHI_TIET_HOA_DON_PHONG(ma_dong_hd, ma_hoa_don_phong, loai_dong, dien_giai, so_luong, don_gia, ngay_dem?, ma_phat_sinh?, ma_xac_nhan_goi?)` | PK `ma_dong_hd`. UK có lọc `ma_phat_sinh`, UK có lọc `(ma_hoa_don_phong, ngay_dem)`, UK có lọc `ma_xac_nhan_goi` khi có giá trị. | `ma_hoa_don_phong` → `HOA_DON_PHONG.ma_hoa_don_phong`. `ma_phat_sinh?` → `PHAT_SINH_CHANG.ma_phat_sinh`. `ma_xac_nhan_goi?` → `XAC_NHAN_DON.ma_xac_nhan` · TV2. |
| `DIEU_CHINH_HOA_DON(ma_dieu_chinh, ma_hoa_don_phong, so_tien_dieu_chinh, ly_do, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, trang_thai, ma_nv_duyet?, thoi_diem_duyet?, ma_boi_thuong?)` | PK `ma_dieu_chinh` | `ma_hoa_don_phong` → `HOA_DON_PHONG.ma_hoa_don_phong`. `ma_nv_ghi_nhan`, `ma_nv_duyet?` → `NHAN_VIEN.ma_nhan_vien`. `ma_boi_thuong?` → `BOI_THUONG_SU_CO.ma_boi_thuong` · TV5. |
| `HOA_DON_TONG(ma_hoa_don_tong, ma_luot, ma_giao_dich_thanh_toan, luc_thanh_toan, ma_nv_lap)` | PK `ma_hoa_don_tong`, UK `ma_giao_dich_thanh_toan` | `ma_luot` → `LUOT_LUU_TRU.ma_luot`. `ma_nv_lap` → `NHAN_VIEN.ma_nhan_vien`. |
| `CHI_TIET_HOA_DON_TONG(ma_hoa_don_tong, ma_hoa_don_phong)` | PK `(ma_hoa_don_tong, ma_hoa_don_phong)` | `ma_hoa_don_tong` → `HOA_DON_TONG.ma_hoa_don_tong`. `ma_hoa_don_phong` → `HOA_DON_PHONG.ma_hoa_don_phong`. |
| `KHOAN_THU(ma_khoan_thu, ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu, ten_ben_tra?)` | PK `ma_khoan_thu`, UK `ma_giao_dich_thu` | `ma_luot` → `LUOT_LUU_TRU.ma_luot`. `ma_nv_thu` → `NHAN_VIEN.ma_nhan_vien`. |
| `PHAN_BO_THU(ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong, so_tien_phan_bo)` | PK `(ma_khoan_thu, ma_hoa_don_tong, ma_hoa_don_phong)` | `ma_khoan_thu` → `KHOAN_THU.ma_khoan_thu`. Cặp `(ma_hoa_don_tong, ma_hoa_don_phong)` → `CHI_TIET_HOA_DON_TONG(ma_hoa_don_tong, ma_hoa_don_phong)`. |

### TV5 · Quản lý

Nguồn chi tiết và trạng thái nghiệp vụ [lược đồ TV5](tv5-luoc-do-quan-he.md).

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `HANG_PHONG(ma_hang, ten_hang, mo_ta?, trang_thai)` | PK `ma_hang` | — |
| `PHONG(ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh)` | PK `ma_phong`, UK `so_phong` | `ma_hang` → `HANG_PHONG.ma_hang`. |
| `LICH_NGAY_LE(ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan)` | PK `ngay_le` | `ma_nv_xac_nhan` → `NHAN_VIEN.ma_nhan_vien`. |
| `BANG_GIA_PHONG(ma_gia, ma_hang, loai_dem, tu_ngay, den_ngay?, don_gia, ma_nv_cap_nhat, luc_cap_nhat)` | PK `ma_gia`, UK `(ma_hang, loai_dem, tu_ngay)` | `ma_hang` → `HANG_PHONG.ma_hang`. `ma_nv_cap_nhat` → `NHAN_VIEN.ma_nhan_vien`. |
| `GOI_LUU_TRU(ma_goi, ma_hang, ten_goi, phien_ban, so_dem_co_dinh?, gia_goi, trang_thai_mo_ban)` | PK `ma_goi` cho từng phiên bản | `ma_hang` → `HANG_PHONG.ma_hang`. |
| `CHI_TIET_GOI(ma_goi, ma_dich_vu, so_luong_kem?)` | PK `(ma_goi, ma_dich_vu)` | `ma_goi` → `GOI_LUU_TRU.ma_goi`. `ma_dich_vu` → `DICH_VU.ma_dich_vu` · TV3. |
| `NHAN_VIEN(ma_nhan_vien, ho_ten, sql_login?, trang_thai)` | PK `ma_nhan_vien`, UK có lọc `sql_login` khi có giá trị | — |
| `BO_PHAN(ma_bo_phan, ten_bo_phan, trang_thai)` | PK `ma_bo_phan` | — |
| `VAI_TRO(ma_vai_tro, ten_vai_tro, mo_ta?)` | PK `ma_vai_tro` | — |
| `PHAN_CONG_VAI_TRO(ma_phan_cong, ma_nhan_vien, ma_vai_tro, ma_bo_phan?, tu_luc, den_luc?, ma_nv_phan_cong?)` | PK `ma_phan_cong` | `ma_nhan_vien`, `ma_nv_phan_cong?` → `NHAN_VIEN.ma_nhan_vien`. `ma_vai_tro` → `VAI_TRO.ma_vai_tro`. `ma_bo_phan?` → `BO_PHAN.ma_bo_phan`. |
| `XU_LY_SU_CO(ma_xu_ly_su_co, ma_su_co, ma_phuong_an?, ma_nv_quyet_dinh, luc_quyet_dinh, noi_dung_xu_ly)` | PK `ma_xu_ly_su_co` | `ma_su_co` → `SU_CO_PHONG.ma_su_co` · TV3. `ma_phuong_an?` → `PHUONG_AN_DOI_PHONG.ma_phuong_an` · TV2. `ma_nv_quyet_dinh` → `NHAN_VIEN.ma_nhan_vien`. |
| `BOI_THUONG_SU_CO(ma_boi_thuong, ma_xu_ly_su_co?, ma_phan_hoi?, ma_don, loai_ho_tro, gia_tri, ma_voucher?, ly_do, trang_thai, ma_nv_duyet?, luc_duyet?)` | PK `ma_boi_thuong`, UK có lọc `ma_voucher` khi có giá trị | `ma_xu_ly_su_co?` → `XU_LY_SU_CO.ma_xu_ly_su_co`. `ma_phan_hoi?` → `PHAN_HOI.ma_phan_hoi` · TV1. `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_nv_duyet?` → `NHAN_VIEN.ma_nhan_vien`. |
| `NHAT_KY_KIEM_TOAN(ma_nhat_ky, thoi_diem, tai_khoan_thuc_hien, ma_nhan_vien?, ma_khach?, hanh_dong, doi_tuong, khoa_ban_ghi, truoc_thay_doi?, sau_thay_doi?, ma_lien_ket_giao_dich?)` | PK `ma_nhat_ky` | `ma_nhan_vien?` → `NHAN_VIEN.ma_nhan_vien`. `ma_khach?` → `KHACH_HANG.ma_khach` |

## Ràng buộc dùng chung

| Nghiệp vụ | Ràng buộc trên một dòng hoặc khóa | Kiểm tra trong giao dịch |
|---|---|---|
| Xếp phòng, giữ và xác nhận · BR01–05 | Đơn và lượt giữ có kỳ hợp lệ. Hạn giữ bằng lúc giữ cộng 30 phút. Cặp mốc và lý do kết thúc lượt giữ cùng có hoặc cùng trống theo trạng thái. Mỗi đơn dùng tối đa một lượt giữ để xác nhận ban đầu. | Cùng dùng khóa phòng khi kiểm tra xung đột lịch. Trước khi xác nhận, kiểm tra lượt giữ còn hiệu lực, khách đã đồng ý, phòng còn khả dụng và cọc đạt mức đã báo. Ghi xác nhận và chuyển giữ tạm thành lịch đặt trong cùng giao dịch. Khi thao tác cần cả đơn và phòng, khóa đơn trước. |
| Báo giá và bảo toàn chính sách · BR22, BR38 | Mỗi bản xác nhận có một nguồn là lượt giữ hoặc phương án, mỗi nguồn chỉ dùng một lần. Mã gói bắt buộc với `THEO_GOI` và để trống với `THEO_DEM`. Giá và cọc không âm, cọc không vượt giá, tỷ lệ hoàn nằm trong 0–100. | Kiểm tra nguồn cùng đơn, giá từng đêm đủ kỳ và tổng khớp với giá đã chốt. Lưu giá, mức cọc và tham số hoàn theo từng bản xác nhận. Bảng giá cùng hạng và loại đêm không được có hai khoảng hiệu lực trùng nhau. Khi sửa lịch lễ hoặc giá, đơn đã xác nhận trước đó giữ chính sách cũ. |
| Đổi phòng, trả phòng, dọn và bảo trì · BR10–11, BR29, BR35–37 | Bàn giao chuyển phòng cần phòng mới khác phòng cũ, chặng nhận và ngày đổi lịch. Bàn giao trả phòng để trống các cột đích. Mỗi bàn giao có tối đa một việc dọn theo UK. Lịch bảo trì có ngày đầu trước ngày cuối. | Kiểm tra phương án, yêu cầu và liên hệ thuộc đúng đơn. Kiểm tra phòng cùng hạng hoặc thấp hơn khi khách tự yêu cầu đổi phòng trong gói. Xử lý sự cố ưu tiên cùng hạng, nâng hạng khi hết phòng cùng hạng và khách đồng ý, giữ giá đã chốt. Bàn giao và tạo việc dọn trong cùng giao dịch. Phòng chỉ được giao khi đã dọn xong và đủ điều kiện sử dụng. |
| Gói và kỳ ở tiếp · BR30–31, BR37 | Gói có giá không âm. Số đêm cố định và số lượng kèm phải dương khi có giá trị. `CHI_TIET_GOI.so_luong_kem = NULL` biểu diễn không giới hạn. | Với chặng gói, chọn bản xác nhận cùng đơn có `luc_xac_nhan <= gio_vao_thuc_te` và `lan_xac_nhan` lớn nhất, sau đó đối chiếu hình thức và mã gói. Cả dịch vụ và hóa đơn dùng bản này. Đổi phòng trong kỳ gói giữ nguyên chặng, giá, hóa đơn và hạn mức. Khách đang ở theo gói muốn ở tiếp thì tạo lượt và đơn mới dù chọn theo đêm hay mua gói mới. Gia hạn đơn theo đêm mở chặng và hóa đơn mới trong cùng đơn. |
| Kho và phát sinh · BR12–15 | Phát sinh có đúng một nguồn dịch vụ hoặc dòng kho. Số lượng dương, đơn giá và tồn kho không âm. Một dòng xuất bán được dẫn chiếu tối đa một lần. | Cập nhật tồn cùng giao dịch ghi sổ. Ghi phát sinh vào đúng chặng tại lúc sử dụng. Với dịch vụ trong gói, cộng mức dùng cả kỳ, kể cả ở phòng cũ. Ghi phần trong hạn mức và phần tính thêm riêng nếu một lần dùng có cả hai. |
| Chi tiết hóa đơn · BR14–15, BR33 | Một hóa đơn cho mỗi chặng. Mỗi dòng khai đúng nguồn theo loại `TIEN_PHONG_DEM`, `TIEN_GOI` hoặc `PHI_PHAT_SINH`. UK có lọc chặn lặp tiền đêm trên cùng hóa đơn, lặp tiền gói trên cùng bản xác nhận và lặp cùng phát sinh. | Kiểm tra giá đêm theo `GIA_DEM_CHANG`, giá gói theo `XAC_NHAN_DON`, phát sinh đã xác nhận và tính phí thuộc đúng chặng. Bảo vệ dòng đã chốt. Sau chốt, chỉ điều chỉnh đã duyệt mới ảnh hưởng công nợ. |
| Cọc, phân bổ và check-out · UC14–16, UC22 | Các khoản nhận, xử lý cọc và phân bổ đều có số tiền dương. Hai cột FK ghép của `XU_LY_COC` cùng có giá trị khi cấn trừ và cùng trống khi hoàn hoặc giữ lại. Mã giao dịch duy nhất dùng để nhận diện lần ghi. | Cấn cọc đúng đơn. Hóa đơn tổng, hóa đơn phòng và khoản thu dùng khi phân bổ phải cùng lượt. Tổng cấn, hoàn và giữ không vượt cọc nhận. Tổng phân bổ không vượt khoản thu và nợ cần trả. Có thể nhận trước khi chưa có hóa đơn. Khi đã trả đủ vẫn lập chứng từ quyết toán với thu thêm 0đ nếu có khoản cấn hoặc phân bổ. Chốt phí, đối soát hết nợ đúng đơn rồi mới đóng chặng và tạo việc dọn. |
| Phản hồi, bồi thường và kiểm toán · BR33, BR36, BR39 | FK ghép của `PHAN_HOI` kiểm tra đơn thuộc lượt nếu khách chọn đơn. Hồ sơ hỗ trợ có ít nhất một nguồn là quyết định xử lý sự cố hoặc phản hồi. Các mốc tiếp nhận, hoàn tất và duyệt phải theo đúng thứ tự trong từng hồ sơ. | Kiểm tra khách sở hữu lượt và đã trả phòng theo phạm vi phản hồi. Người có quyền xử lý ghi quyết định và kết quả. Liên kết phản hồi, sự cố, đơn bị ảnh hưởng và điều chỉnh tiền đúng hồ sơ. Ghi nhật ký cùng giao dịch nghiệp vụ. |

## View và số liệu dẫn xuất

| Đầu ra | Nguồn và cách tính |
|---|---|
| `LICH_PHONG` | Gộp giữ tạm còn hiệu lực, đơn đã xác nhận chưa check-in, chặng đang sử dụng và lịch bảo trì đang chặn. Với bàn giao trong cùng chặng gói, lấy phòng mới và ngày đổi lịch từ lần bàn giao mới nhất. Tình trạng dọn được kiểm tra thêm lúc giao phòng. |
| `VAT_TU_DICH_VU` nếu dùng để báo cáo | Gộp danh mục từ `VAT_TU` và `DICH_VU`, kèm loại nguồn để phân biệt hai hệ mã. |
| Khách tự xem đơn | Tra chủ sở hữu theo `KHACH_HANG.sql_login` → lượt → đơn. Chỉ trả cột cần thiết cho khách và ẩn số giấy tờ. |
| Công suất theo ngày | Đếm phòng-đêm sử dụng thực tế. Với chặng gói đổi phòng, kết hợp bàn giao để xác định phòng theo từng khoảng. Mẫu số phòng-đêm mở bán cần dữ liệu hiệu lực của kinh doanh và bảo trì tại kỳ báo cáo. |
| Thực thu, hoàn và công nợ | Thực thu từ `KHOAN_COC` và `KHOAN_THU` theo lúc nhận. Hoàn cọc từ `XU_LY_COC` loại `HOAN`. Công nợ từng hóa đơn dựa trên dòng đã chốt, điều chỉnh đã duyệt, cọc cấn và phân bổ đã ghi. Tổng hợp từng nguồn theo khóa trước khi nối để tránh nhân số tiền. |

## Điểm cần nhóm xác nhận trước khi viết DDL

- **Đồng bộ ERD và bản lược đồ.** Bản hợp nhất dùng tên và khóa trong các lược đồ thành viên hiện tại. Ví dụ, lịch bàn giao, việc dọn và bảo trì được lưu ở `BAN_GIAO_PHONG`, `CONG_VIEC_DON_PHONG` và `LICH_BAO_TRI`. Dòng hóa đơn phòng dùng `ma_dong_hd` làm PK. Phân bổ thu tham chiếu cả hóa đơn tổng lẫn hóa đơn phòng. Nhóm đối chiếu các điểm này khi chốt hình ERD.
- **Giá trị đã chốt và chuẩn hóa.** Xác nhận ý nghĩa lịch sử của `PHUONG_AN_DOI_PHONG.ma_hang_de_xuat` nếu giữ cùng `ma_phong_de_xuat`. Nếu hạng chỉ là hạng hiện hành suy ra từ phòng, cần xem lại phụ thuộc hàm. Đối chiếu thêm cột `CHANG_LUU_TRU.don_gia_ap_dung` với `GIA_DEM_CHANG`: tài liệu TV2 giữ cột này cho chặng có đồng giá, còn TV4 tính tiền từ các dòng giá từng đêm. Nhóm chốt nguồn tính và cách giữ dữ liệu khớp nhau.
- **Dịch vụ tặng thêm do sự cố.** BR29 có ví dụ tặng dịch vụ. Hồ sơ hỗ trợ hiện mô tả loại `VOUCHER` hoặc `BOI_THUONG`, còn vận hành có phát sinh dịch vụ không tính phí. TV3–TV5 cần chốt cách truy vết dịch vụ được tặng về quyết định đã duyệt nếu cần đối soát đến từng dịch vụ.
- **Thứ tự triển khai.** Tạo các bảng và khóa đích trước khi thêm FK liên phần. Có thể tạo theo nhóm danh mục, đặt và lưu trú, vận hành, quản lý xử lý, rồi thu ngân, sau đó thêm các FK dùng chung bằng `ALTER TABLE`. Nhóm review khóa được chia sẻ, kiểu dữ liệu của cột liên kết và cơ chế giao dịch trước khi dựng DDL.

AI hỗ trợ hợp nhất bảng, đối chiếu cột và khóa đích, và chỉ ra điểm cần review. Nhóm xác nhận mô hình và lập chứng minh chuẩn hóa trong báo cáo.
