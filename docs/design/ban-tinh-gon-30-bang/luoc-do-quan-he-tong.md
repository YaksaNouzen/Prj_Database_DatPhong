# Lược đồ quan hệ tổng — Hệ thống đặt phòng khách sạn (30 bảng)

Đối chiếu với [DDL đã nghiệm thu và chứng minh 3NF](../../HotelBooking_30_Bang_Ban_Tinh_Gon.md). [ERD tổng thể HTML](erd-tong-the.html) · [Ảnh ERD](erd-tong-the.png).

Lược đồ gồm **30 bảng, 260 cột và 80 FK**. Mỗi bảng xuất hiện một lần ở mục TV chủ trì.

- `?` sau tên thuộc tính cho phép `NULL`. Kiểu SQL Server nằm ngay sau tên cột.
- `PK` là khóa chính, `UK` là khóa duy nhất và `FK` là khóa ngoại. Các cột trong cùng cặp ngoặc là một nhóm khóa. Mỗi UK có lọc ghi đúng điều kiện catalog.
- Bội số ghi số cha mà một dòng con có thể tham chiếu và số con mà một dòng cha có thể có. Mốc nghiệp vụ chặt hơn cần kiểm khi giao dịch. Các FK dùng NO ACTION.

## Luồng dữ liệu chính

`KHACH_HANG` → `LUOT_LUU_TRU` → `DON_DAT_PHONG` → `CHANG_LUU_TRU` → `HOA_DON_PHONG` → `HOA_DON_TONG`.

Mỗi chặng có tối đa một hóa đơn phòng, mỗi hóa đơn phòng thuộc tối đa một hóa đơn tổng. Tổng CHUNG theo lượt, tổng RIENG theo đơn. Xác nhận lấy nguồn XOR từ lượt giữ hoặc lần đổi; mã đơn được đọc qua v_XacNhanTheoDon. Khoản thu và hoàn tiền trả trước dùng hai nguồn XOR là hóa đơn tổng hoặc khoản thu gốc. Bồi thường chọn một căn cứ chính. Xem CHECK và UC/BR để biết khi nào nguồn tùy chọn được phép có giá trị.

## Danh mục bảng và khóa

### TV1 — Khách hàng

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `KHACH_HANG(ma_khach int, ho_ten nvarchar(150), so_dien_thoai varchar(20), email? nvarchar(254), so_giay_to? nvarchar(50), sql_login? sysname, trang_thai varchar(20))` | PK `(ma_khach)`. UK `(so_dien_thoai)`. UK có lọc `(email)` khi `([email] IS NOT NULL)`. UK có lọc `(so_giay_to)` khi `([so_giay_to] IS NOT NULL)`. UK có lọc `(sql_login)` khi `([sql_login] IS NOT NULL)` | – |
| `PHAN_HOI(ma_phan_hoi int, ma_luot? int, ma_don? int, noi_dung nvarchar(2000), luc_gui datetime2(0), ma_nv_xu_ly? int, luc_tiep_nhan? datetime2(0), ket_qua_xu_ly? nvarchar(2000), luc_ket_thuc? datetime2(0), ma_su_co? int)` | PK `(ma_phan_hoi)` | `(ma_don)` → `DON_DAT_PHONG(ma_don)` (0..1 cha, 0..N con). `(ma_luot)` → `LUOT_LUU_TRU(ma_luot)` (0..1 cha, 0..N con). `(ma_nv_xu_ly)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_su_co)` → `SU_CO_PHONG(ma_su_co)` (0..1 cha, 0..N con) |

### TV2 — Lễ tân

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `LUOT_LUU_TRU(ma_luot int, ma_khach int, che_do_thanh_toan? varchar(5))` | PK `(ma_luot)` | `(ma_khach)` → `KHACH_HANG(ma_khach)` (1..1 cha, 0..N con) |
| `LUOT_GIU_PHONG(ma_giu int, ma_don int, ma_phong int, ngay_den_giu date, ngay_di_giu date, ma_le_tan int, luc_giu datetime2(0), ma_goi? int, don_gia_dem_da_bao? decimal(19,0), muc_coc_da_bao decimal(19,0), luc_khach_dong_y? datetime2(0), gio_dong_som? datetime2(0), ly_do_ket_thuc? varchar(50), gia_goi_da_bao? decimal(19,0))` | PK `(ma_giu)`. UK có lọc `(ma_don)` khi `([ly_do_ket_thuc]='XAC_NHAN_DAT')` | `(ma_don)` → `DON_DAT_PHONG(ma_don)` (1..1 cha, 0..N con). `(ma_goi)` → `GOI_LUU_TRU(ma_goi)` (0..1 cha, 0..N con). `(ma_le_tan)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con). `(ma_phong)` → `PHONG(ma_phong)` (1..1 cha, 0..N con) |
| `DON_DAT_PHONG(ma_don int, ma_luot int, ma_hang int, ngay_den date, ngay_di date, trang_thai varchar(24), ma_phong_du_kien? int, thoi_diem_dong? datetime2(0), ly_do_dong? varchar(50), ma_nv_dong? int, hinh_thuc_tinh_gia? varchar(12), loai_ky_ap_dung? varchar(12), mien_coc_ap_dung? bit)` | PK `(ma_don)`. UK `(ma_luot, ma_don)` | `(ma_hang)` → `HANG_PHONG(ma_hang)` (1..1 cha, 0..N con). `(ma_luot)` → `LUOT_LUU_TRU(ma_luot)` (1..1 cha, 0..N con). `(ma_nv_dong)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_phong_du_kien)` → `PHONG(ma_phong)` (0..1 cha, 0..N con) |
| `XAC_NHAN_DON(ma_xac_nhan int, lan_xac_nhan int, ma_giu? int, ma_doi_phong? int, luc_xac_nhan datetime2(0), ma_nv_xac_nhan int, gio_check_in_thong_bao datetime2(0), ma_goi? int, don_gia_dem_chot? decimal(19,0), tong_gia_chot decimal(19,0), muc_coc_chot decimal(19,0), tang_dich_vu bit)` | PK `(ma_xac_nhan)`. UK có lọc `(ma_doi_phong)` khi `([ma_doi_phong] IS NOT NULL)`. UK có lọc `(ma_giu)` khi `([ma_giu] IS NOT NULL)` | `(ma_doi_phong)` → `DOI_PHONG(ma_doi_phong)` (0..1 cha, 0..1 con). `(ma_goi)` → `GOI_LUU_TRU(ma_goi)` (0..1 cha, 0..N con). `(ma_nv_xac_nhan)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con). `(ma_giu)` → `LUOT_GIU_PHONG(ma_giu)` (0..1 cha, 0..1 con) |
| `DOI_PHONG(ma_doi_phong int, ma_don int, ma_su_co? int, loai_yeu_cau varchar(24), mo_ta_nhu_cau? nvarchar(1000), luc_tao datetime2(0), ma_phong_dich? int, tu_ngay? date, den_ngay? date, ma_goi? int, don_gia_dem_bao? decimal(19,0), gia_goi_bao? decimal(19,0), ma_nv_bao? int, luc_bao? datetime2(0), phan_hoi? varchar(10), luc_phan_hoi? datetime2(0), ket_qua? varchar(16), ma_nv_xu_ly? int, luc_xu_ly? datetime2(0), ly_do_that_bai? nvarchar(1000))` | PK `(ma_doi_phong)` | `(ma_don)` → `DON_DAT_PHONG(ma_don)` (1..1 cha, 0..N con). `(ma_goi)` → `GOI_LUU_TRU(ma_goi)` (0..1 cha, 0..N con). `(ma_nv_bao)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_nv_xu_ly)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_phong_dich)` → `PHONG(ma_phong)` (0..1 cha, 0..N con). `(ma_su_co)` → `SU_CO_PHONG(ma_su_co)` (0..1 cha, 0..N con) |
| `CHANG_LUU_TRU(ma_chang int, ma_don int, ma_phong int, tu_dem date, den_dem date, don_gia_ap_dung? decimal(19,0), gio_vao_thuc_te datetime2(0), gio_ra_thuc_te? datetime2(0), hinh_thuc_bat_dau varchar(16), ma_nv_mo int, ma_nv_dong? int)` | PK `(ma_chang)`. UK có lọc `(ma_don)` khi `([gio_ra_thuc_te] IS NULL)` | `(ma_don)` → `DON_DAT_PHONG(ma_don)` (1..1 cha, 0..N con). `(ma_nv_dong)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_nv_mo)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con). `(ma_phong)` → `PHONG(ma_phong)` (1..1 cha, 0..N con) |

### TV3 — Vận hành khách sạn

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `PHAT_SINH_CHANG(ma_phat_sinh int, ma_chang int, ma_dich_vu int, so_luong decimal(12,3), don_gia_ap_dung decimal(19,0), thuoc_goi bit, tinh_phi bit, thoi_diem_su_dung datetime2(0), ma_nv_ghi_nhan int, trang_thai varchar(24), luc_xac_nhan? datetime2(0))` | PK `(ma_phat_sinh)` | `(ma_chang)` → `CHANG_LUU_TRU(ma_chang)` (1..1 cha, 0..N con). `(ma_dich_vu)` → `DICH_VU(ma_dich_vu)` (1..1 cha, 0..N con). `(ma_nv_ghi_nhan)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con) |
| `VAN_HANH_PHONG(ma_phieu_vh int, ma_phong? int, ma_phong_dich? int, ma_chang? int, ma_chang_dich? int, ma_su_co? int, ma_phieu_ban_giao? int, ma_nv_lap int, luc_lap datetime2(0), lan_ban_giao? int, luc_ban_giao? datetime2(0), ngay_doi_lich? date, loai_chan? varchar(16), tu_ngay? date, den_ngay? date, trang_thai? varchar(20), ma_nv_phu_trach? int, ma_nv_hoan_tat? int, luc_hoan_tat? datetime2(0), ghi_chu? nvarchar(1000))` | PK `(ma_phieu_vh)`. UK có lọc `(ma_chang, lan_ban_giao)` khi `([ma_chang] IS NOT NULL)`. UK có lọc `(ma_phieu_ban_giao)` khi `([ma_phieu_ban_giao] IS NOT NULL)` | `(ma_phieu_ban_giao)` → `VAN_HANH_PHONG(ma_phieu_vh)` (0..1 cha, 0..1 con). `(ma_chang)` → `CHANG_LUU_TRU(ma_chang)` (0..1 cha, 0..N con). `(ma_chang_dich)` → `CHANG_LUU_TRU(ma_chang)` (0..1 cha, 0..N con). `(ma_nv_hoan_tat)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_nv_lap)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con). `(ma_nv_phu_trach)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_phong)` → `PHONG(ma_phong)` (0..1 cha, 0..N con). `(ma_phong_dich)` → `PHONG(ma_phong)` (0..1 cha, 0..N con). `(ma_su_co)` → `SU_CO_PHONG(ma_su_co)` (0..1 cha, 0..N con) |
| `SU_CO_PHONG(ma_su_co int, ma_phong int, ma_nv_ghi_nhan int, thoi_diem_ghi_nhan datetime2(0), mo_ta nvarchar(1000), trang_thai varchar(24), ma_nv_quyet_dinh? int, luc_quyet_dinh? datetime2(0), noi_dung_quyet_dinh? nvarchar(2000))` | PK `(ma_su_co)` | `(ma_nv_quyet_dinh)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_nv_ghi_nhan)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con). `(ma_phong)` → `PHONG(ma_phong)` (1..1 cha, 0..N con) |
| `DICH_VU(ma_dich_vu int, ten_dich_vu nvarchar(150), don_vi_tinh nvarchar(30), co_tinh_phi bit, gia_hien_hanh? decimal(19,0), trang_thai varchar(24), ma_nghiep_vu? varchar(32))` | PK `(ma_dich_vu)`. UK có lọc `(ma_nghiep_vu)` khi `([ma_nghiep_vu] IS NOT NULL)` | – |

### TV4 — Thu ngân

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `KHOAN_COC(ma_coc int, ma_don int, ma_giao_dich_coc varchar(100), so_tien_nhan decimal(19,0), phuong_thuc varchar(24), luc_nhan datetime2(0), ma_nv_nhan int)` | PK `(ma_coc)`. UK `(ma_giao_dich_coc)` | `(ma_don)` → `DON_DAT_PHONG(ma_don)` (1..1 cha, 0..N con). `(ma_nv_nhan)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con) |
| `XU_LY_COC(ma_xu_ly_coc int, ma_coc int, ma_giao_dich_xu_ly varchar(100), loai_xu_ly varchar(12), so_tien decimal(19,0), ly_do nvarchar(1000), luc_xu_ly datetime2(0), ma_nv_xu_ly int, ma_xac_nhan? int, ma_hoa_don_tong? int)` | PK `(ma_xu_ly_coc)`. UK `(ma_giao_dich_xu_ly)` | `(ma_hoa_don_tong)` → `HOA_DON_TONG(ma_hoa_don_tong)` (0..1 cha, 0..N con). `(ma_coc)` → `KHOAN_COC(ma_coc)` (1..1 cha, 0..N con). `(ma_nv_xu_ly)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con). `(ma_xac_nhan)` → `XAC_NHAN_DON(ma_xac_nhan)` (0..1 cha, 0..N con) |
| `HOA_DON_PHONG(ma_hoa_don_phong int, ma_chang int, luc_lap datetime2(0), ma_nv_chot? int, luc_chot? datetime2(0), ma_hoa_don_tong? int)` | PK `(ma_hoa_don_phong)`. UK `(ma_chang)` | `(ma_hoa_don_tong)` → `HOA_DON_TONG(ma_hoa_don_tong)` (0..1 cha, 0..N con). `(ma_chang)` → `CHANG_LUU_TRU(ma_chang)` (1..1 cha, 0..1 con). `(ma_nv_chot)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con) |
| `CHI_TIET_HOA_DON_PHONG(ma_dong_hd int, ma_hoa_don_phong int, dien_giai nvarchar(500), so_luong decimal(12,3), don_gia decimal(19,0), ma_phat_sinh? int, ma_xac_nhan_goi? int)` | PK `(ma_dong_hd)`. UK có lọc `(ma_phat_sinh)` khi `([ma_phat_sinh] IS NOT NULL)`. UK có lọc `(ma_xac_nhan_goi)` khi `([ma_xac_nhan_goi] IS NOT NULL)`. UK có lọc `(ma_hoa_don_phong)` khi `([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)` | `(ma_hoa_don_phong)` → `HOA_DON_PHONG(ma_hoa_don_phong)` (1..1 cha, 0..N con). `(ma_phat_sinh)` → `PHAT_SINH_CHANG(ma_phat_sinh)` (0..1 cha, 0..1 con). `(ma_xac_nhan_goi)` → `XAC_NHAN_DON(ma_xac_nhan)` (0..1 cha, 0..1 con) |
| `DIEU_CHINH_HOA_DON(ma_dieu_chinh int, ma_hoa_don_phong int, so_tien_dieu_chinh decimal(19,0), ly_do nvarchar(1000), ma_nv_ghi_nhan int, thoi_diem_ghi_nhan datetime2(0), trang_thai varchar(20), ma_nv_duyet? int, thoi_diem_duyet? datetime2(0), ma_boi_thuong? int)` | PK `(ma_dieu_chinh)` | `(ma_boi_thuong)` → `BOI_THUONG_SU_CO(ma_boi_thuong)` (0..1 cha, 0..N con). `(ma_hoa_don_phong)` → `HOA_DON_PHONG(ma_hoa_don_phong)` (1..1 cha, 0..N con). `(ma_nv_duyet)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_nv_ghi_nhan)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con) |
| `HOA_DON_TONG(ma_hoa_don_tong int, ma_luot_chung? int, ma_don_rieng? int, ma_giao_dich_thanh_toan? varchar(100), luc_lap datetime2(0), luc_thanh_toan? datetime2(0), ma_nv_lap int)` | PK `(ma_hoa_don_tong)`. UK có lọc `(ma_luot_chung)` khi `([ma_luot_chung] IS NOT NULL)`. UK có lọc `(ma_giao_dich_thanh_toan)` khi `([ma_giao_dich_thanh_toan] IS NOT NULL)`. UK có lọc `(ma_don_rieng)` khi `([ma_don_rieng] IS NOT NULL)` | `(ma_don_rieng)` → `DON_DAT_PHONG(ma_don)` (0..1 cha, 0..1 con). `(ma_luot_chung)` → `LUOT_LUU_TRU(ma_luot)` (0..1 cha, 0..1 con). `(ma_nv_lap)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con) |
| `KHOAN_THU(ma_khoan_thu int, ma_hoa_don_tong? int, ma_thu_goc? int, ma_giao_dich_thu varchar(100), loai_thu varchar(24), so_tien_thu decimal(19,0), phuong_thuc varchar(24), luc_thu datetime2(0), ma_nv_thu int, ten_ben_tra? nvarchar(150))` | PK `(ma_khoan_thu)`. UK `(ma_giao_dich_thu)` | `(ma_thu_goc)` → `KHOAN_THU(ma_khoan_thu)` (0..1 cha, 0..N con). `(ma_hoa_don_tong)` → `HOA_DON_TONG(ma_hoa_don_tong)` (0..1 cha, 0..N con). `(ma_nv_thu)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con) |

### TV5 — Quản lý

| Quan hệ và thuộc tính | PK và UK | FK |
|---|---|---|
| `HANG_PHONG(ma_hang int, ten_hang nvarchar(100), mo_ta? nvarchar(500), trang_thai varchar(20))` | PK `(ma_hang)` | – |
| `BANG_GIA_PHONG(ma_gia int, ma_hang int, loai_dem varchar(12), tu_ngay date, den_ngay? date, don_gia decimal(19,0), ma_nv_cap_nhat int, luc_cap_nhat datetime2(0))` | PK `(ma_gia)`. UK `(ma_hang, loai_dem, tu_ngay)` | `(ma_hang)` → `HANG_PHONG(ma_hang)` (1..1 cha, 0..N con). `(ma_nv_cap_nhat)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con) |
| `LICH_NGAY_LE(ngay_le date, ten_dip_le nvarchar(150), nguon_lich nvarchar(250), ma_nv_xac_nhan int, luc_xac_nhan datetime2(0))` | PK `(ngay_le)` | `(ma_nv_xac_nhan)` → `NHAN_VIEN(ma_nhan_vien)` (1..1 cha, 0..N con) |
| `GOI_LUU_TRU(ma_goi int, ma_hang int, ten_goi nvarchar(150), phien_ban int, so_dem_co_dinh? int, gia_goi decimal(19,0), trang_thai_mo_ban varchar(20))` | PK `(ma_goi)` | `(ma_hang)` → `HANG_PHONG(ma_hang)` (1..1 cha, 0..N con) |
| `CHI_TIET_GOI(ma_goi int, ma_dich_vu int, so_luong_kem? decimal(12,3))` | PK `(ma_goi, ma_dich_vu)` | `(ma_dich_vu)` → `DICH_VU(ma_dich_vu)` (1..1 cha, 0..N con). `(ma_goi)` → `GOI_LUU_TRU(ma_goi)` (1..1 cha, 0..N con) |
| `PHONG(ma_phong int, so_phong nvarchar(20), ma_hang int, trang_thai_kinh_doanh varchar(20))` | PK `(ma_phong)`. UK `(so_phong)` | `(ma_hang)` → `HANG_PHONG(ma_hang)` (1..1 cha, 0..N con) |
| `BOI_THUONG_SU_CO(ma_boi_thuong int, ma_phan_hoi? int, ma_don_truc_tiep? int, loai_ho_tro varchar(12), gia_tri decimal(19,0), ma_voucher? varchar(100), ly_do nvarchar(1000), trang_thai varchar(20), ma_nv_duyet? int, luc_duyet? datetime2(0), ma_su_co? int, ma_doi_phong? int)` | PK `(ma_boi_thuong)`. UK có lọc `(ma_voucher)` khi `([ma_voucher] IS NOT NULL)` | `(ma_don_truc_tiep)` → `DON_DAT_PHONG(ma_don)` (0..1 cha, 0..N con). `(ma_nv_duyet)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con). `(ma_phan_hoi)` → `PHAN_HOI(ma_phan_hoi)` (0..1 cha, 0..N con). `(ma_doi_phong)` → `DOI_PHONG(ma_doi_phong)` (0..1 cha, 0..N con). `(ma_su_co)` → `SU_CO_PHONG(ma_su_co)` (0..1 cha, 0..N con) |
| `BO_PHAN(ma_bo_phan int, ten_bo_phan nvarchar(100), trang_thai varchar(24))` | PK `(ma_bo_phan)` | – |
| `VAI_TRO(ma_vai_tro int, ten_vai_tro nvarchar(100), mo_ta? nvarchar(500))` | PK `(ma_vai_tro)` | – |
| `NHAN_VIEN(ma_nhan_vien int, ho_ten nvarchar(150), sql_login? sysname, trang_thai varchar(20), ma_vai_tro int, ma_bo_phan? int)` | PK `(ma_nhan_vien)`. UK có lọc `(sql_login)` khi `([sql_login] IS NOT NULL)` | `(ma_bo_phan)` → `BO_PHAN(ma_bo_phan)` (0..1 cha, 0..N con). `(ma_vai_tro)` → `VAI_TRO(ma_vai_tro)` (1..1 cha, 0..N con) |
| `NHAT_KY_KIEM_TOAN(ma_nhat_ky int, thoi_diem datetime2(0), tai_khoan_thuc_hien sysname, ma_nhan_vien? int, ma_khach? int, hanh_dong varchar(50), doi_tuong sysname, khoa_ban_ghi nvarchar(500), truoc_thay_doi? nvarchar(max), sau_thay_doi? nvarchar(max), ma_lien_ket_giao_dich? varchar(100))` | PK `(ma_nhat_ky)` | `(ma_khach)` → `KHACH_HANG(ma_khach)` (0..1 cha, 0..N con). `(ma_nhan_vien)` → `NHAN_VIEN(ma_nhan_vien)` (0..1 cha, 0..N con) |

## View dùng chung

`v_XacNhanTheoDon` đọc mã đơn từ đúng nguồn xác nhận. View nằm ngoài 30 bảng vật lý.
