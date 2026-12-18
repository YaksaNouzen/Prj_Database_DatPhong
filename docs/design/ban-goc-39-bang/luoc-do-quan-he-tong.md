# Lược đồ quan hệ tổng · Hệ thống đặt phòng khách sạn

Bản hợp nhất để nhóm review trước khi triển khai trên SQL Server. Căn cứ gồm [đặc tả](../../requirements.md), [kế hoạch](../../plan.md), [phân công](../../../CONTRIBUTING.md) và các lược đồ thành viên dẫn ở từng mục.

Lược đồ gồm **39 bảng**. Mỗi bảng xuất hiện một lần ở mục của thành viên chủ trì. Các view dùng chung được mô tả ở mục riêng.

- `?` cho phép `NULL`. Các thuộc tính còn lại là `NOT NULL`.
- `PK` là khóa chính, `UK` là khóa duy nhất, `FK` là khóa ngoại. Các cột trong cùng cặp ngoặc tạo thành một khóa ghép. Mỗi nhóm ghi “UK có lọc” đứng riêng là một chỉ mục duy nhất.
- UK có lọc mặc định áp dụng khi giá trị được đánh dấu `?` có mặt. Các trường hợp lọc theo loại phiếu, loại dòng hoặc trạng thái được ghi ngay trong bảng. FK dùng `ON DELETE NO ACTION` và `ON UPDATE NO ACTION`.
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
| `LUOT_GIU_PHONG(ma_giu, ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, luc_het_han, hinh_thuc_tinh_gia, ma_goi?, don_gia_dem_da_bao?, tong_gia_da_bao, muc_coc_da_bao, luc_khach_dong_y?, luc_ket_thuc?, ly_do_ket_thuc?)` | PK `ma_giu`. UK có lọc `ma_don` khi `ly_do_ket_thuc = XAC_NHAN_DAT` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_phong` → `PHONG.ma_phong`. `ma_le_tan` → `NHAN_VIEN.ma_nhan_vien`. `ma_goi?` → `GOI_LUU_TRU.ma_goi` |
| `CHANG_LUU_TRU(ma_chang, ma_don, ma_phong, tu_dem, den_dem, hinh_thuc_tinh_gia, don_gia_ap_dung?, trang_thai, gio_vao_thuc_te, gio_ra_thuc_te?, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong?)` | PK `ma_chang`. UK có lọc `ma_don` khi `trang_thai = DANG_SU_DUNG` (đề xuất TV2) | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_phong` → `PHONG.ma_phong`. `ma_nv_mo`, `ma_nv_dong?` → `NHAN_VIEN.ma_nhan_vien` |
| `XAC_NHAN_DON(ma_xac_nhan, ma_don, lan_xac_nhan, ma_giu?, ma_phuong_an?, luc_xac_nhan, ma_nv_xac_nhan, gio_check_in_thong_bao, hinh_thuc_tinh_gia, ma_goi?, don_gia_dem_chot?, tong_gia_chot, muc_coc_chot, loai_ky_ap_dung, ty_le_coc_ap_dung, moc_hoan_du_gio, moc_hoan_mot_phan_gio, ty_le_hoan_tu_moc_du, ty_le_hoan_tu_moc_mot_phan, ty_le_hoan_duoi_moc, ty_le_hoan_loi_khach_san)` | PK `ma_xac_nhan`. UK `(ma_don, lan_xac_nhan)`. UK có lọc `ma_giu` khi có giá trị. UK có lọc `ma_phuong_an` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_giu?` → `LUOT_GIU_PHONG.ma_giu`. `ma_phuong_an?` → `PHUONG_AN_DOI_PHONG.ma_phuong_an`. `ma_goi?` → `GOI_LUU_TRU.ma_goi`. `ma_nv_xac_nhan` → `NHAN_VIEN.ma_nhan_vien` |
| `LICH_SU_LIEN_HE(ma_lien_he, ma_don, ma_le_tan, thoi_diem_lien_he, kenh_lien_he, ket_qua, ma_phuong_an?, gio_hen_den?, ghi_chu?)` | PK `ma_lien_he` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_le_tan` → `NHAN_VIEN.ma_nhan_vien`. `ma_phuong_an?` → `PHUONG_AN_DOI_PHONG.ma_phuong_an` |
| `PHUONG_AN_DOI_PHONG(ma_phuong_an, ma_don, ma_yeu_cau_doi?, ma_su_co?, ma_phong_de_xuat, tu_ngay_de_xuat, den_ngay_de_xuat, hinh_thuc_tinh_gia, ma_goi_de_xuat?, don_gia_dem_de_xuat?, tong_gia_de_xuat, ma_nv_de_xuat, luc_de_xuat, ket_qua_phan_hoi?, luc_phan_hoi?, ket_qua_ap_dung?, luc_xu_ly?, ma_nv_xu_ly?, ly_do_khong_ap_dung?)` | PK `ma_phuong_an` | `ma_don` → `DON_DAT_PHONG.ma_don`. `ma_yeu_cau_doi?` → `YEU_CAU_THAY_DOI.ma_yeu_cau_doi`. `ma_su_co?` → `SU_CO_PHONG.ma_su_co`. `ma_phong_de_xuat` → `PHONG.ma_phong`. `ma_goi_de_xuat?` → `GOI_LUU_TRU.ma_goi`. `ma_nv_de_xuat`, `ma_nv_xu_ly?` → `NHAN_VIEN.ma_nhan_vien` |

### TV3 · Vận hành khách sạn

Nguồn chi tiết và trạng thái nghiệp vụ [lược đồ TV3](tv3-luoc-do-quan-he.md).

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `SU_CO_PHONG(ma_su_co, ma_phong, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, mo_ta, trang_thai)` | PK `ma_su_co` | `ma_phong` → `PHONG.ma_phong`. `ma_nv_ghi_nhan` → `NHAN_VIEN.ma_nhan_vien`. |
| `VAN_HANH_PHONG(ma_phieu_vh, loai_phieu, ma_phong?, ma_phong_dich?, ma_chang?, ma_chang_dich?, ma_su_co?, ma_phieu_ban_giao?, ma_nv_lap, luc_lap, loai_ban_giao?, lan_ban_giao?, luc_ban_giao?, ngay_doi_lich?, loai_chan?, tu_ngay?, den_ngay?, trang_thai?, ma_nv_phu_trach?, ma_nv_hoan_tat?, luc_hoan_tat?, ghi_chu?)` | PK `ma_phieu_vh`. UK có lọc `(ma_chang, lan_ban_giao)` khi `loai_phieu = BAN_GIAO`. UK có lọc `ma_phieu_ban_giao?`. | `ma_phong?`, `ma_phong_dich?` → `PHONG.ma_phong`. `ma_chang?`, `ma_chang_dich?` → `CHANG_LUU_TRU.ma_chang`. `ma_su_co?` → `SU_CO_PHONG.ma_su_co`. `ma_phieu_ban_giao?` → `VAN_HANH_PHONG.ma_phieu_vh`. `ma_nv_lap`, `ma_nv_phu_trach?`, `ma_nv_hoan_tat?` → `NHAN_VIEN.ma_nhan_vien`. |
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
| `CHI_TIET_HOA_DON_PHONG(ma_dong_hd, ma_hoa_don_phong, loai_dong, dien_giai, so_luong, don_gia, ma_phat_sinh?, ma_xac_nhan_goi?)` | PK `ma_dong_hd`. UK có lọc `ma_phat_sinh`, UK có lọc `ma_hoa_don_phong` khi `loai_dong = TIEN_PHONG_DEM`, UK có lọc `ma_xac_nhan_goi` khi có giá trị. | `ma_hoa_don_phong` → `HOA_DON_PHONG.ma_hoa_don_phong`. `ma_phat_sinh?` → `PHAT_SINH_CHANG.ma_phat_sinh`. `ma_xac_nhan_goi?` → `XAC_NHAN_DON.ma_xac_nhan` · TV2. |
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

### Báo giá phòng theo đêm đã chốt · BR40

Đếm đêm lễ và đêm thường trong kỳ đặt, từ ngày đến đến trước ngày đi. Chọn loại giá có nhiều đêm hơn rồi áp dụng một đơn giá cho cả kỳ. Nếu bằng nhau, áp dụng giá lễ và tặng kèm dịch vụ. Ví dụ kỳ có hai đêm lễ và hai đêm thường, đơn giá lễ 800.000đ/đêm thì tiền phòng là 3.200.000đ và khách có dịch vụ tặng. Phí dịch vụ được tính riêng theo sử dụng thực tế, phần tặng không thu phí.

Khi khách dùng dịch vụ tặng, TV3 ghi số lượng thực dùng trong `PHAT_SINH_CHANG` với `tinh_phi = 0`. Dòng này có phí 0đ và được lưu để theo dõi sử dụng. TV4 tính tiền từ các phát sinh đủ điều kiện tính phí. Đơn giá đã báo, đã chốt và đang áp dụng được lưu lần lượt trên báo giá, bản xác nhận và chặng.

| Nghiệp vụ | Ràng buộc trên một dòng hoặc khóa | Kiểm tra trong giao dịch |
|---|---|---|
| Xếp phòng, giữ và xác nhận · BR01–05 | Đơn và lượt giữ có kỳ hợp lệ. Hạn giữ bằng lúc giữ cộng 30 phút. Cặp mốc và lý do kết thúc lượt giữ cùng có hoặc cùng trống theo trạng thái. Mỗi đơn dùng tối đa một lượt giữ để xác nhận ban đầu. | Cùng dùng khóa phòng khi kiểm tra xung đột lịch. Trước khi xác nhận, kiểm tra lượt giữ còn hiệu lực, khách đã đồng ý, phòng còn khả dụng và cọc đạt mức đã báo. Ghi xác nhận và chuyển giữ tạm thành lịch đặt trong cùng giao dịch. Khi thao tác cần cả đơn và phòng, khóa đơn trước. |
| Báo giá và bảo toàn chính sách · BR22, BR38 | Mỗi bản xác nhận có một nguồn là lượt giữ hoặc phương án, mỗi nguồn chỉ dùng một lần. Mã gói bắt buộc với `THEO_GOI` và để trống với `THEO_DEM`. Giá và cọc không âm, cọc không vượt giá, tỷ lệ hoàn nằm trong 0–100. | Kiểm tra nguồn cùng đơn và tổng giá khớp số đêm nhân đơn giá đã chốt. Lưu giá, mức cọc và tham số hoàn theo từng bản xác nhận. Bảng giá cùng hạng và loại đêm không được có hai khoảng hiệu lực trùng nhau. Khi sửa lịch lễ hoặc giá, đơn đã xác nhận trước đó giữ chính sách cũ. |
| Đổi phòng, trả phòng, dọn và bảo trì · BR10–11, BR29, BR35–37 | Bàn giao chuyển phòng cần phòng mới khác phòng cũ, chặng nhận và ngày đổi lịch. Bàn giao trả phòng để trống các cột đích. Mỗi bàn giao có tối đa một việc dọn theo UK. Lịch bảo trì có ngày đầu trước ngày cuối. | Kiểm tra phương án, yêu cầu và liên hệ thuộc đúng đơn. Kiểm tra phòng cùng hạng hoặc thấp hơn khi khách tự yêu cầu đổi phòng trong gói. Xử lý sự cố ưu tiên cùng hạng, nâng hạng khi hết phòng cùng hạng và khách đồng ý, giữ giá đã chốt. Bàn giao và tạo việc dọn trong cùng giao dịch. Phòng chỉ được giao khi đã dọn xong và đủ điều kiện sử dụng. |
| Gói và kỳ ở tiếp · BR30–31, BR37 | Gói có giá không âm. Số đêm cố định và số lượng kèm phải dương khi có giá trị. `CHI_TIET_GOI.so_luong_kem = NULL` biểu diễn không giới hạn. | Với chặng gói, chọn bản xác nhận cùng đơn có `luc_xac_nhan <= gio_vao_thuc_te` và `lan_xac_nhan` lớn nhất, sau đó đối chiếu hình thức và mã gói. Cả dịch vụ và hóa đơn dùng bản này. Đổi phòng trong kỳ gói giữ nguyên chặng, giá, hóa đơn và hạn mức. Khách đang ở theo gói muốn ở tiếp thì tạo lượt và đơn mới dù chọn theo đêm hay mua gói mới. Gia hạn đơn theo đêm mở chặng và hóa đơn mới trong cùng đơn. |
| Kho và phát sinh · BR12–15 | Phát sinh có đúng một nguồn dịch vụ hoặc dòng kho. Số lượng dương, đơn giá và tồn kho không âm. Một dòng xuất bán được dẫn chiếu tối đa một lần. | Cập nhật tồn cùng giao dịch ghi sổ. Ghi phát sinh vào đúng chặng tại lúc sử dụng. Với dịch vụ trong gói, cộng mức dùng cả kỳ, kể cả ở phòng cũ. Ghi phần trong hạn mức và phần tính thêm riêng nếu một lần dùng có cả hai. |
| Chi tiết hóa đơn · BR14–15, BR33 | Tối đa một hóa đơn cho mỗi chặng. Mỗi dòng khai đúng nguồn theo loại `TIEN_PHONG_DEM`, `TIEN_GOI` hoặc `PHI_PHAT_SINH`. UK có lọc bảo đảm tối đa một dòng tiền phòng theo đêm cho mỗi hóa đơn, lặp tiền gói trên cùng bản xác nhận và lặp cùng phát sinh. | Kiểm tra số đêm và đơn giá đêm theo `CHANG_LUU_TRU`, giá gói theo `XAC_NHAN_DON`, phát sinh đã xác nhận và tính phí thuộc đúng chặng. Bảo vệ dòng đã chốt. Sau chốt, chỉ điều chỉnh đã duyệt mới ảnh hưởng công nợ. |
| Cọc, phân bổ và check-out · UC14–16, UC22 | Các khoản nhận, xử lý cọc và phân bổ đều có số tiền dương. Hai cột FK ghép của `XU_LY_COC` cùng có giá trị khi cấn trừ và cùng trống khi hoàn hoặc giữ lại. Mã giao dịch duy nhất dùng để nhận diện lần ghi. | Cấn cọc đúng đơn. Hóa đơn tổng, hóa đơn phòng và khoản thu dùng khi phân bổ phải cùng lượt. Tổng cấn, hoàn và giữ không vượt cọc nhận. Tổng phân bổ không vượt khoản thu và nợ cần trả. Có thể nhận trước khi chưa có hóa đơn. Khi đã trả đủ vẫn lập chứng từ quyết toán với thu thêm 0đ nếu có khoản cấn hoặc phân bổ. Chốt phí, đối soát hết nợ đúng đơn rồi mới đóng chặng và tạo việc dọn. |
| Đổi hạng phòng | Hạng hiện tại lấy từ `PHONG.ma_hang`. Phương án chỉ lưu phòng đề xuất và giá đã báo. | Quản lý chỉ đổi hạng khi phòng trống, không có khách ở, lượt giữ còn hiệu lực, đơn đặt trước hoặc phiếu bảo trì còn chặn hay đã được lên lịch. Dùng chung khóa phòng và ghi nhật ký. Khi áp dụng phương án, kiểm tra lại hạng hiện tại. |
| Phản hồi, bồi thường và kiểm toán · BR33, BR36, BR39 | FK ghép của `PHAN_HOI` kiểm tra đơn thuộc lượt nếu khách chọn đơn. Hồ sơ hỗ trợ có ít nhất một nguồn là quyết định xử lý sự cố hoặc phản hồi. Các mốc tiếp nhận, hoàn tất và duyệt phải theo đúng thứ tự trong từng hồ sơ. | Kiểm tra khách sở hữu lượt và đã trả phòng theo phạm vi phản hồi. Người có quyền xử lý ghi quyết định và kết quả. Liên kết phản hồi, sự cố, đơn bị ảnh hưởng và điều chỉnh tiền đúng hồ sơ. Ghi nhật ký cùng giao dịch nghiệp vụ. |

## View và số liệu dẫn xuất

| Đầu ra | Nguồn và cách tính |
|---|---|
| `LICH_PHONG` | Gộp giữ tạm còn hiệu lực, đơn đã xác nhận chưa check-in, chặng đang sử dụng và phiếu `VAN_HANH_PHONG` loại `BT` đang chặn. Với bàn giao trong cùng chặng gói, lấy phòng mới và ngày đổi lịch từ lần bàn giao mới nhất. Tình trạng dọn được kiểm tra thêm lúc giao phòng. |
| `VAT_TU_DICH_VU` nếu dùng để báo cáo | Gộp danh mục từ `VAT_TU` và `DICH_VU`, kèm loại nguồn để phân biệt hai hệ mã. |
| Khách tự xem đơn | Tra chủ sở hữu theo `KHACH_HANG.sql_login` → lượt → đơn. Chỉ trả cột cần thiết cho khách và ẩn số giấy tờ. |
| Công suất theo ngày | Đếm phòng-đêm sử dụng thực tế. Với chặng gói đổi phòng, kết hợp bàn giao để xác định phòng theo từng khoảng. Mẫu số phòng-đêm mở bán cần dữ liệu hiệu lực của kinh doanh và bảo trì tại kỳ báo cáo. |
| Thực thu, hoàn và công nợ | Thực thu từ `KHOAN_COC` và `KHOAN_THU` theo lúc nhận. Hoàn cọc từ `XU_LY_COC` loại `HOAN`. Công nợ từng hóa đơn dựa trên dòng đã chốt, điều chỉnh đã duyệt, cọc cấn và phân bổ đã ghi. Tổng hợp từng nguồn theo khóa trước khi nối để tránh nhân số tiền. |

## Checklist cập nhật ERD tổng trước khi viết DDL

Đối chiếu với bản HTML ERD gói lưu trú và xác nhận đơn. Giữ bố cục luồng chính, cập nhật các ô, đường nối và chú thích sau. Nếu ô ERD trình bày đầy đủ thuộc tính, dùng danh mục bảng và khóa bên trên làm nguồn cho tên cột, PK, UK, FK và cột tùy chọn của từng ô.

| Khu vực ERD | Cần sửa trên sơ đồ |
|---|---|
| Vận hành và lịch phòng | Giữ một ô `VAN_HANH_PHONG` (TV3). Thể hiện ba loại `BAN_GIAO`, `DON`, `BT`. Thêm FK tự tham chiếu `ma_phieu_ban_giao` từ phiếu dọn đến phiếu bàn giao, tối đa một phiếu dọn cho mỗi bàn giao. Vẽ hai vai trò phòng nguồn/đích và hai vai trò chặng nguồn/đích. Giữ `SU_CO_PHONG` riêng, nối tùy chọn từ phiếu vận hành. `LICH_PHONG` đọc lịch chặn từ phiếu `BT` và dùng phiếu bàn giao để đổi phòng còn chiếm trong chặng gói. |
| Phương án đổi và hạng phòng | Đổi chủ trì `PHUONG_AN_DOI_PHONG` sang TV2. Nối đến `DON_DAT_PHONG` bắt buộc, `YEU_CAU_THAY_DOI` và `SU_CO_PHONG` tùy chọn. Bỏ `ma_hang_de_xuat` cùng đường nối trực tiếp sang hạng, lấy hạng qua phòng đề xuất. Ghi riêng kết quả phản hồi và kết quả áp dụng. Chú thích quy tắc cấm đổi hạng của BR41 trên `PHONG`. |
| Báo giá, xác nhận và lưu trú | Thêm đơn giá đêm tùy chọn trên `LUOT_GIU_PHONG`, `PHUONG_AN_DOI_PHONG` và `XAC_NHAN_DON`. Giữ `CHANG_LUU_TRU.don_gia_ap_dung` cho chặng theo đêm. Thêm `luc_khach_dong_y` vào lượt giữ. Bổ sung nguồn xác nhận từ lượt giữ hoặc phương án, cùng các cột chính sách cọc và hoàn đã chốt trong `XAC_NHAN_DON`. Từ `DON_DAT_PHONG` đến `XAC_NHAN_DON` là một đơn có 0..n phiên bản. Nếu bản vẽ trung gian có bốn bảng giá từng đêm, bỏ các ô đó. Ghi BR40 trong chú thích giá. |
| Khách và phản hồi | Các cột `email`, `so_giay_to`, `sql_login` của khách là tùy chọn và duy nhất khi có giá trị. `PHAN_HOI` bắt buộc thuộc một lượt, tùy chọn chọn đơn trong cùng lượt, dùng FK ghép `(ma_luot, ma_don)` đến UK tương ứng ở `DON_DAT_PHONG`. Thể hiện người xử lý, sự cố và các mốc xử lý tùy chọn. Bản lược đồ hiện chỉ lưu nội dung phản hồi, nên bỏ `diem_dg` khỏi hình khi đối chiếu bản này. |
| Hóa đơn phòng | Đổi `CHI_TIET_HOA_DON` thành `CHI_TIET_HOA_DON_PHONG`, PK là `ma_dong_hd`, FK đến hóa đơn phòng. Mỗi hóa đơn theo đêm có tối đa một dòng tiền phòng, số lượng là số đêm tính tiền. Nối tùy chọn tới bản xác nhận cho dòng tiền gói và tới phát sinh cho dòng phí. Mỗi chặng có 0..1 hóa đơn phòng. |
| Hóa đơn tổng và khoản thu | Nối `HOA_DON_TONG.ma_luot` đến lượt. Giữ `CHI_TIET_HOA_DON_TONG` với PK ghép của hai hóa đơn. Bỏ quan hệ trực tiếp qua `HOA_DON_TONG.ma_thu`. `PHAN_BO_THU` trỏ đến `KHOAN_THU` và cặp khóa của `CHI_TIET_HOA_DON_TONG`, dùng cả ba mã làm PK. `XU_LY_COC` chỉ dẫn chiếu cặp khóa này khi cấn. Dịch vụ tặng 0đ tra qua hóa đơn phòng và chặng đến phát sinh. |
| Danh mục, vai trò và bồi thường | Thêm `BANG_GIA_PHONG` nối hạng phòng và nhân viên cập nhật. `LICH_NGAY_LE` dùng `ngay_le` làm PK. Đổi `CT_CHUNG_TU_KHO` thành `CHI_TIET_CHUNG_TU_KHO`. Thay `VAI_TRO_QUYEN` bằng `VAI_TRO`, `BO_PHAN`, `PHAN_CONG_VAI_TRO`. Thay `BOI_THUONG_VOUCHER` bằng `XU_LY_SU_CO` và `BOI_THUONG_SU_CO`, nối điều chỉnh hóa đơn đến hồ sơ bồi thường khi có. |

### Thứ tự triển khai DDL

1. Tạo bảng danh mục và khóa đích trước, gồm khách hàng, nhân viên, hạng, phòng và dịch vụ. Tạo bảng giá, lịch lễ, gói và phân công sau các bảng đích tương ứng.
2. Tạo các bảng lượt, đơn, giữ, yêu cầu, xác nhận và chặng theo phụ thuộc. Tạo `SU_CO_PHONG` trước phương án nếu gắn FK ngay. Với FK liên phần chưa có bảng đích, thêm bằng `ALTER TABLE` sau khi hai đầu đã tồn tại.
3. Tạo phiếu vận hành, chứng từ kho, phát sinh, phản hồi, xử lý sự cố và bồi thường theo khóa đích. Tạo hóa đơn phòng, hóa đơn tổng, chi tiết quyết toán, khoản thu và phân bổ. Thêm chỉ mục duy nhất có lọc và các ràng buộc nguồn theo loại dòng hoặc loại phiếu.
4. Kiểm tra trong SSMS các ca chuyển phòng gói giữ nguyên chặng, chặn bảo trì, đổi hạng khi có giữ/đặt, kỳ có số đêm lễ và thường bằng nhau, hóa đơn phòng theo số đêm, và quyết toán thu thêm 0đ. Các khóa dùng chung cần nhóm review trước khi viết migration.

AI hỗ trợ hợp nhất bảng, đối chiếu cột và khóa đích, và chỉ ra điểm cần review. Nhóm xác nhận mô hình và lập chứng minh chuẩn hóa trong báo cáo.
