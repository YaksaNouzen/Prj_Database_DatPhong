# HotelBooking — 39 bảng, bản gốc

Mốc `main` `36ef8f5eb014c628ccd3980bb7baf4faabdb72c6`. SQL và đặc tả dưới đây trích nguyên văn từ hai tệp nguồn cùng commit. [DDL gốc](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/36ef8f5eb014c628ccd3980bb7baf4faabdb72c6/database/van-dap/bo-ba/001_Luoc_Do_Chung.sql) · [Đặc tả gốc](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/36ef8f5eb014c628ccd3980bb7baf4faabdb72c6/docs/requirements.md) · [Chứng minh 3NF gốc](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/36ef8f5eb014c628ccd3980bb7baf4faabdb72c6/database/van-dap/bo-ba/Chung_Minh_3NF.md)

[ERD và lược đồ tổng bản gốc trong docs/design](design/ban-goc-39-bang/).

## ERD tổng thể

Năm cụm bao quát đủ **39 bảng**. Mũi tên đi từ bảng được tham chiếu đến bảng mang khóa ngoại trên các quan hệ chủ đạo. Bốn bảng tô xanh giúp lần theo luồng từ đơn đến chặng, hóa đơn phòng và hóa đơn tổng. Xem [ERD chi tiết và nguồn nguyên bản](#erd) để tra đủ **94 FK** và bội số từng quan hệ.

```mermaid
flowchart LR
    subgraph booking["1 · Đặt và đổi phòng"]
        direction TB
        KHACH_HANG["KHACH_HANG"]
        LUOT_LUU_TRU["LUOT_LUU_TRU"]
        DON_DAT_PHONG["DON_DAT_PHONG"]
        LUOT_GIU_PHONG["LUOT_GIU_PHONG"]
        XAC_NHAN_DON["XAC_NHAN_DON"]
        YEU_CAU_THAY_DOI["YEU_CAU_THAY_DOI"]
        PHUONG_AN_DOI_PHONG["PHUONG_AN_DOI_PHONG"]
        LICH_SU_LIEN_HE["LICH_SU_LIEN_HE"]
    end
    subgraph stay["2 · Phòng, lưu trú và sự cố"]
        direction TB
        HANG_PHONG["HANG_PHONG"]
        PHONG["PHONG"]
        CHANG_LUU_TRU["CHANG_LUU_TRU"]
        VAN_HANH_PHONG["VAN_HANH_PHONG"]
        SU_CO_PHONG["SU_CO_PHONG"]
        XU_LY_SU_CO["XU_LY_SU_CO"]
        PHAN_HOI["PHAN_HOI"]
        BOI_THUONG_SU_CO["BOI_THUONG_SU_CO"]
    end
    subgraph service["3 · Giá, gói và dịch vụ"]
        direction TB
        BANG_GIA_PHONG["BANG_GIA_PHONG"]
        LICH_NGAY_LE["LICH_NGAY_LE"]
        GOI_LUU_TRU["GOI_LUU_TRU"]
        CHI_TIET_GOI["CHI_TIET_GOI"]
        DICH_VU["DICH_VU"]
        PHAT_SINH_CHANG["PHAT_SINH_CHANG"]
        VAT_TU["VAT_TU"]
        CHUNG_TU_KHO["CHUNG_TU_KHO"]
        CHI_TIET_CHUNG_TU_KHO["CHI_TIET_CHUNG_TU_KHO"]
    end
    subgraph billing["4 · Hóa đơn, cọc và thanh toán"]
        direction TB
        HOA_DON_PHONG["HOA_DON_PHONG"]
        CHI_TIET_HOA_DON_PHONG["CHI_TIET_HOA_DON_PHONG"]
        HOA_DON_TONG["HOA_DON_TONG"]
        CHI_TIET_HOA_DON_TONG["CHI_TIET_HOA_DON_TONG"]
        KHOAN_COC["KHOAN_COC"]
        XU_LY_COC["XU_LY_COC"]
        KHOAN_THU["KHOAN_THU"]
        PHAN_BO_THU["PHAN_BO_THU"]
        DIEU_CHINH_HOA_DON["DIEU_CHINH_HOA_DON"]
    end
    subgraph staff["5 · Nhân sự và kiểm toán"]
        direction TB
        BO_PHAN["BO_PHAN"]
        VAI_TRO["VAI_TRO"]
        NHAN_VIEN["NHAN_VIEN"]
        PHAN_CONG_VAI_TRO["PHAN_CONG_VAI_TRO"]
        NHAT_KY_KIEM_TOAN["NHAT_KY_KIEM_TOAN"]
    end
    KHACH_HANG -->|"lượt của khách"| LUOT_LUU_TRU
    LUOT_LUU_TRU -->|"gồm các đơn"| DON_DAT_PHONG
    DON_DAT_PHONG -->|"giữ tạm"| LUOT_GIU_PHONG
    LUOT_GIU_PHONG -->|"nguồn xác nhận đầu"| XAC_NHAN_DON
    DON_DAT_PHONG -->|"yêu cầu đổi"| YEU_CAU_THAY_DOI
    YEU_CAU_THAY_DOI -->|"phương án"| PHUONG_AN_DOI_PHONG
    PHUONG_AN_DOI_PHONG -->|"nguồn xác nhận đổi"| XAC_NHAN_DON
    DON_DAT_PHONG -->|"liên hệ"| LICH_SU_LIEN_HE
    HANG_PHONG -->|"gồm các phòng"| PHONG
    DON_DAT_PHONG -->|"chặng tính tiền"| CHANG_LUU_TRU
    PHONG -->|"phòng tính tiền"| CHANG_LUU_TRU
    CHANG_LUU_TRU -->|"bàn giao"| VAN_HANH_PHONG
    PHONG -->|"sự cố tại phòng"| SU_CO_PHONG
    SU_CO_PHONG -->|"căn cứ vận hành"| VAN_HANH_PHONG
    SU_CO_PHONG -->|"căn cứ đổi"| PHUONG_AN_DOI_PHONG
    SU_CO_PHONG -->|"quyết định xử lý"| XU_LY_SU_CO
    XU_LY_SU_CO -->|"căn cứ hỗ trợ"| BOI_THUONG_SU_CO
    DON_DAT_PHONG -->|"phản hồi theo đơn"| PHAN_HOI
    PHAN_HOI -->|"căn cứ hỗ trợ"| BOI_THUONG_SU_CO
    HANG_PHONG -->|"giá theo hạng"| BANG_GIA_PHONG
    HANG_PHONG -->|"gói theo hạng"| GOI_LUU_TRU
    GOI_LUU_TRU -->|"quyền lợi gói"| CHI_TIET_GOI
    DICH_VU -->|"dịch vụ trong gói"| CHI_TIET_GOI
    DICH_VU -->|"dịch vụ sử dụng"| PHAT_SINH_CHANG
    CHANG_LUU_TRU -->|"sử dụng ở chặng"| PHAT_SINH_CHANG
    CHUNG_TU_KHO -->|"dòng chứng từ"| CHI_TIET_CHUNG_TU_KHO
    VAT_TU -->|"vật tư"| CHI_TIET_CHUNG_TU_KHO
    CHI_TIET_CHUNG_TU_KHO -->|"nguồn vật tư"| PHAT_SINH_CHANG
    CHANG_LUU_TRU -->|"hóa đơn theo chặng"| HOA_DON_PHONG
    HOA_DON_PHONG -->|"dòng tiền"| CHI_TIET_HOA_DON_PHONG
    PHAT_SINH_CHANG -->|"nguồn dòng phí"| CHI_TIET_HOA_DON_PHONG
    HOA_DON_TONG -->|"gồm hóa đơn phòng"| CHI_TIET_HOA_DON_TONG
    HOA_DON_PHONG -->|"thuộc một tổng"| CHI_TIET_HOA_DON_TONG
    LUOT_LUU_TRU -->|"chứng từ của lượt"| HOA_DON_TONG
    DON_DAT_PHONG -->|"cọc theo đơn"| KHOAN_COC
    KHOAN_COC -->|"hoàn, cấn hoặc giữ"| XU_LY_COC
    CHI_TIET_HOA_DON_TONG -->|"đích cấn cọc"| XU_LY_COC
    LUOT_LUU_TRU -->|"thu theo lượt"| KHOAN_THU
    KHOAN_THU -->|"phân bổ khoản thu"| PHAN_BO_THU
    CHI_TIET_HOA_DON_TONG -->|"đích phân bổ"| PHAN_BO_THU
    HOA_DON_PHONG -->|"điều chỉnh"| DIEU_CHINH_HOA_DON
    BO_PHAN -->|"phạm vi bộ phận"| PHAN_CONG_VAI_TRO
    VAI_TRO -->|"quyền được giao"| PHAN_CONG_VAI_TRO
    NHAN_VIEN -->|"người nhận vai trò"| PHAN_CONG_VAI_TRO
    NHAN_VIEN -->|"người thực hiện"| NHAT_KY_KIEM_TOAN
    NHAN_VIEN -->|"xác nhận lịch lễ"| LICH_NGAY_LE
    classDef focus fill:#E5F0FF,stroke:#315C92,color:#162A45,stroke-width:2px;
    class DON_DAT_PHONG,CHANG_LUU_TRU,HOA_DON_PHONG,HOA_DON_TONG focus;
```

## Lược đồ quan hệ tổng

Mỗi dòng trình bày một bảng và toàn bộ cột vật lý theo thứ tự DDL. **PK** là khóa chính, **UQ** là ràng buộc hoặc chỉ mục duy nhất trên toàn bảng, **UQ\*** là chỉ mục duy nhất có điều kiện. **FK** ghi nhóm cột tại bảng hiện tại và nhóm cột đích theo đúng thứ tự. Mỗi cặp ngoặc gom các cột thuộc cùng một khóa. Một nhóm UQ có thể chứa PK để hỗ trợ FK ghép.

Ở các nhánh XOR, CHECK quy định nguồn nào được dùng. Đọc thêm điều kiện nguồn và phụ thuộc hàm tại [chứng minh 3NF tại mốc gốc](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/36ef8f5eb014c628ccd3980bb7baf4faabdb72c6/database/van-dap/bo-ba/Chung_Minh_3NF.md). Dùng khối DDL bên dưới để cài SQL Server.

### 1 · Đặt và đổi phòng

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `KHACH_HANG` | `ma_khach`, `ho_ten`, `so_dien_thoai`, `email`, `so_giay_to`, `sql_login`, `trang_thai` | `PK (ma_khach)` · `UQ (so_dien_thoai)` · `UQ* (email) khi ([email] IS NOT NULL)` · `UQ* (so_giay_to) khi ([so_giay_to] IS NOT NULL)` · `UQ* (sql_login) khi ([sql_login] IS NOT NULL)` |
| `LUOT_LUU_TRU` | `ma_luot`, `ma_khach` | `PK (ma_luot)` · `FK (ma_khach) → KHACH_HANG(ma_khach)` |
| `DON_DAT_PHONG` | `ma_don`, `ma_luot`, `ma_hang`, `ngay_den`, `ngay_di`, `trang_thai`, `ma_phong_du_kien`, `thoi_diem_dong`, `ly_do_dong`, `ma_nv_dong`, `hinh_thuc_tinh_gia`, `loai_ky_ap_dung`, `mien_coc_ap_dung` | `PK (ma_don)` · `UQ (ma_luot, ma_don)` · `FK (ma_hang) → HANG_PHONG(ma_hang)` · `FK (ma_luot) → LUOT_LUU_TRU(ma_luot)` · `FK (ma_nv_dong) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong_du_kien) → PHONG(ma_phong)` |
| `LUOT_GIU_PHONG` | `ma_giu`, `ma_don`, `ma_phong`, `ngay_den_giu`, `ngay_di_giu`, `ma_le_tan`, `luc_giu`, `ma_goi`, `don_gia_dem_da_bao`, `muc_coc_da_bao`, `luc_khach_dong_y`, `gio_dong_som`, `ly_do_ket_thuc`, `gia_goi_da_bao` | `PK (ma_giu)` · `UQ (ma_don, ma_giu)` · `UQ* (ma_don) khi ([ly_do_ket_thuc]='XAC_NHAN_DAT')` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_goi) → GOI_LUU_TRU(ma_goi)` · `FK (ma_le_tan) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong) → PHONG(ma_phong)` |
| `XAC_NHAN_DON` | `ma_xac_nhan`, `ma_don`, `lan_xac_nhan`, `ma_giu`, `ma_phuong_an`, `luc_xac_nhan`, `ma_nv_xac_nhan`, `gio_check_in_thong_bao`, `ma_goi`, `don_gia_dem_chot`, `tong_gia_chot`, `muc_coc_chot` | `PK (ma_xac_nhan)` · `UQ (ma_don, lan_xac_nhan)` · `UQ* (ma_giu) khi ([ma_giu] IS NOT NULL)` · `UQ* (ma_phuong_an) khi ([ma_phuong_an] IS NOT NULL)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_goi) → GOI_LUU_TRU(ma_goi)` · `FK (ma_nv_xac_nhan) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_don, ma_giu) → LUOT_GIU_PHONG(ma_don, ma_giu)` · `FK (ma_phuong_an) → PHUONG_AN_DOI_PHONG(ma_phuong_an)` |
| `YEU_CAU_THAY_DOI` | `ma_yeu_cau_doi`, `ma_don`, `loai_yeu_cau`, `mo_ta_nhu_cau`, `trang_thai_yc`, `thoi_diem_tao` | `PK (ma_yeu_cau_doi)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` |
| `PHUONG_AN_DOI_PHONG` | `ma_phuong_an`, `ma_don_truc_tiep`, `ma_yeu_cau_doi`, `ma_su_co`, `ma_phong_de_xuat`, `tu_ngay_de_xuat`, `den_ngay_de_xuat`, `ma_goi_de_xuat`, `don_gia_dem_de_xuat`, `ma_nv_de_xuat`, `luc_de_xuat`, `ket_qua_phan_hoi`, `luc_phan_hoi`, `ket_qua_ap_dung`, `luc_xu_ly`, `ma_nv_xu_ly`, `ly_do_khong_ap_dung`, `gia_goi_de_xuat` | `PK (ma_phuong_an)` · `FK (ma_don_truc_tiep) → DON_DAT_PHONG(ma_don)` · `FK (ma_goi_de_xuat) → GOI_LUU_TRU(ma_goi)` · `FK (ma_nv_de_xuat) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_xu_ly) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong_de_xuat) → PHONG(ma_phong)` · `FK (ma_su_co) → SU_CO_PHONG(ma_su_co)` · `FK (ma_yeu_cau_doi) → YEU_CAU_THAY_DOI(ma_yeu_cau_doi)` |
| `LICH_SU_LIEN_HE` | `ma_lien_he`, `ma_don`, `ma_le_tan`, `thoi_diem_lien_he`, `kenh_lien_he`, `ket_qua`, `ma_phuong_an`, `gio_hen_den`, `ghi_chu` | `PK (ma_lien_he)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_le_tan) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phuong_an) → PHUONG_AN_DOI_PHONG(ma_phuong_an)` |

### 2 · Phòng, lưu trú và sự cố

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `HANG_PHONG` | `ma_hang`, `ten_hang`, `mo_ta`, `trang_thai` | `PK (ma_hang)` |
| `PHONG` | `ma_phong`, `so_phong`, `ma_hang`, `trang_thai_kinh_doanh` | `PK (ma_phong)` · `UQ (so_phong)` · `FK (ma_hang) → HANG_PHONG(ma_hang)` |
| `CHANG_LUU_TRU` | `ma_chang`, `ma_don`, `ma_phong`, `tu_dem`, `den_dem`, `don_gia_ap_dung`, `gio_vao_thuc_te`, `gio_ra_thuc_te`, `hinh_thuc_bat_dau`, `ma_nv_mo`, `ma_nv_dong` | `PK (ma_chang)` · `UQ* (ma_don) khi (gio_ra_thuc_te IS NULL)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_nv_dong) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_mo) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong) → PHONG(ma_phong)` |
| `VAN_HANH_PHONG` | `ma_phieu_vh`, `ma_phong`, `ma_phong_dich`, `ma_chang`, `ma_chang_dich`, `ma_su_co`, `ma_phieu_ban_giao`, `ma_nv_lap`, `luc_lap`, `lan_ban_giao`, `luc_ban_giao`, `ngay_doi_lich`, `loai_chan`, `tu_ngay`, `den_ngay`, `trang_thai`, `ma_nv_phu_trach`, `ma_nv_hoan_tat`, `luc_hoan_tat`, `ghi_chu` | `PK (ma_phieu_vh)` · `UQ* (ma_chang, lan_ban_giao) khi ([ma_chang] IS NOT NULL)` · `UQ* (ma_phieu_ban_giao) khi ([ma_phieu_ban_giao] IS NOT NULL)` · `FK (ma_phieu_ban_giao) → VAN_HANH_PHONG(ma_phieu_vh)` · `FK (ma_chang) → CHANG_LUU_TRU(ma_chang)` · `FK (ma_chang_dich) → CHANG_LUU_TRU(ma_chang)` · `FK (ma_nv_hoan_tat) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_lap) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_phu_trach) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong) → PHONG(ma_phong)` · `FK (ma_phong_dich) → PHONG(ma_phong)` · `FK (ma_su_co) → SU_CO_PHONG(ma_su_co)` |
| `SU_CO_PHONG` | `ma_su_co`, `ma_phong`, `ma_nv_ghi_nhan`, `thoi_diem_ghi_nhan`, `mo_ta`, `trang_thai` | `PK (ma_su_co)` · `FK (ma_nv_ghi_nhan) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong) → PHONG(ma_phong)` |
| `XU_LY_SU_CO` | `ma_xu_ly_su_co`, `ma_su_co`, `ma_phuong_an`, `ma_nv_quyet_dinh`, `luc_quyet_dinh`, `noi_dung_xu_ly` | `PK (ma_xu_ly_su_co)` · `FK (ma_nv_quyet_dinh) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_su_co) → SU_CO_PHONG(ma_su_co)` · `FK (ma_phuong_an) → PHUONG_AN_DOI_PHONG(ma_phuong_an)` |
| `PHAN_HOI` | `ma_phan_hoi`, `ma_luot`, `ma_don`, `noi_dung`, `luc_gui`, `ma_nv_xu_ly`, `luc_tiep_nhan`, `ket_qua_xu_ly`, `luc_ket_thuc`, `ma_su_co` | `PK (ma_phan_hoi)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_luot) → LUOT_LUU_TRU(ma_luot)` · `FK (ma_nv_xu_ly) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_su_co) → SU_CO_PHONG(ma_su_co)` |
| `BOI_THUONG_SU_CO` | `ma_boi_thuong`, `ma_xu_ly_su_co`, `ma_phan_hoi`, `ma_don_truc_tiep`, `loai_ho_tro`, `gia_tri`, `ma_voucher`, `ly_do`, `trang_thai`, `ma_nv_duyet`, `luc_duyet` | `PK (ma_boi_thuong)` · `UQ* (ma_voucher) khi ([ma_voucher] IS NOT NULL)` · `FK (ma_don_truc_tiep) → DON_DAT_PHONG(ma_don)` · `FK (ma_nv_duyet) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phan_hoi) → PHAN_HOI(ma_phan_hoi)` · `FK (ma_xu_ly_su_co) → XU_LY_SU_CO(ma_xu_ly_su_co)` |

### 3 · Giá, gói và dịch vụ

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `BANG_GIA_PHONG` | `ma_gia`, `ma_hang`, `loai_dem`, `tu_ngay`, `den_ngay`, `don_gia`, `ma_nv_cap_nhat`, `luc_cap_nhat` | `PK (ma_gia)` · `UQ (ma_hang, loai_dem, tu_ngay)` · `FK (ma_hang) → HANG_PHONG(ma_hang)` · `FK (ma_nv_cap_nhat) → NHAN_VIEN(ma_nhan_vien)` |
| `LICH_NGAY_LE` | `ngay_le`, `ten_dip_le`, `nguon_lich`, `ma_nv_xac_nhan`, `luc_xac_nhan` | `PK (ngay_le)` · `FK (ma_nv_xac_nhan) → NHAN_VIEN(ma_nhan_vien)` |
| `GOI_LUU_TRU` | `ma_goi`, `ma_hang`, `ten_goi`, `phien_ban`, `so_dem_co_dinh`, `gia_goi`, `trang_thai_mo_ban` | `PK (ma_goi)` · `FK (ma_hang) → HANG_PHONG(ma_hang)` |
| `CHI_TIET_GOI` | `ma_goi`, `ma_dich_vu`, `so_luong_kem` | `PK (ma_goi, ma_dich_vu)` · `FK (ma_dich_vu) → DICH_VU(ma_dich_vu)` · `FK (ma_goi) → GOI_LUU_TRU(ma_goi)` |
| `DICH_VU` | `ma_dich_vu`, `ten_dich_vu`, `don_vi_tinh`, `co_tinh_phi`, `gia_hien_hanh`, `trang_thai` | `PK (ma_dich_vu)` |
| `PHAT_SINH_CHANG` | `ma_phat_sinh`, `ma_chang`, `ma_dich_vu`, `ma_dong_kho`, `so_luong`, `don_gia_ap_dung`, `thuoc_goi`, `tinh_phi`, `thoi_diem_su_dung`, `ma_nv_ghi_nhan`, `trang_thai`, `luc_xac_nhan` | `PK (ma_phat_sinh)` · `UQ* (ma_dong_kho) khi ([ma_dong_kho] IS NOT NULL)` · `FK (ma_chang) → CHANG_LUU_TRU(ma_chang)` · `FK (ma_dich_vu) → DICH_VU(ma_dich_vu)` · `FK (ma_dong_kho) → CHI_TIET_CHUNG_TU_KHO(ma_dong_kho)` · `FK (ma_nv_ghi_nhan) → NHAN_VIEN(ma_nhan_vien)` |
| `VAT_TU` | `ma_vat_tu`, `ten_vat_tu`, `don_vi_tinh`, `co_tinh_phi`, `gia_ban_hien_hanh`, `so_luong_ton`, `trang_thai` | `PK (ma_vat_tu)` |
| `CHUNG_TU_KHO` | `ma_chung_tu`, `loai_chung_tu`, `ly_do`, `ma_nv_lap`, `luc_lap`, `trang_thai`, `luc_ghi_so` | `PK (ma_chung_tu)` · `FK (ma_nv_lap) → NHAN_VIEN(ma_nhan_vien)` |
| `CHI_TIET_CHUNG_TU_KHO` | `ma_dong_kho`, `ma_chung_tu`, `ma_vat_tu`, `so_luong` | `PK (ma_dong_kho)` · `FK (ma_chung_tu) → CHUNG_TU_KHO(ma_chung_tu)` · `FK (ma_vat_tu) → VAT_TU(ma_vat_tu)` |

### 4 · Hóa đơn, cọc và thanh toán

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `HOA_DON_PHONG` | `ma_hoa_don_phong`, `ma_chang`, `luc_lap`, `ma_nv_chot`, `luc_chot` | `PK (ma_hoa_don_phong)` · `UQ (ma_chang)` · `FK (ma_chang) → CHANG_LUU_TRU(ma_chang)` · `FK (ma_nv_chot) → NHAN_VIEN(ma_nhan_vien)` |
| `CHI_TIET_HOA_DON_PHONG` | `ma_dong_hd`, `ma_hoa_don_phong`, `dien_giai`, `so_luong`, `don_gia`, `ma_phat_sinh`, `ma_xac_nhan_goi` | `PK (ma_dong_hd)` · `UQ* (ma_phat_sinh) khi ([ma_phat_sinh] IS NOT NULL)` · `UQ* (ma_xac_nhan_goi) khi ([ma_xac_nhan_goi] IS NOT NULL)` · `UQ* (ma_hoa_don_phong) khi ([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)` · `FK (ma_hoa_don_phong) → HOA_DON_PHONG(ma_hoa_don_phong)` · `FK (ma_phat_sinh) → PHAT_SINH_CHANG(ma_phat_sinh)` · `FK (ma_xac_nhan_goi) → XAC_NHAN_DON(ma_xac_nhan)` |
| `HOA_DON_TONG` | `ma_hoa_don_tong`, `ma_luot`, `ma_giao_dich_thanh_toan`, `luc_thanh_toan`, `ma_nv_lap` | `PK (ma_hoa_don_tong)` · `UQ (ma_giao_dich_thanh_toan)` · `FK (ma_luot) → LUOT_LUU_TRU(ma_luot)` · `FK (ma_nv_lap) → NHAN_VIEN(ma_nhan_vien)` |
| `CHI_TIET_HOA_DON_TONG` | `ma_hoa_don_tong`, `ma_hoa_don_phong` | `PK (ma_hoa_don_phong)` · `FK (ma_hoa_don_phong) → HOA_DON_PHONG(ma_hoa_don_phong)` · `FK (ma_hoa_don_tong) → HOA_DON_TONG(ma_hoa_don_tong)` |
| `KHOAN_COC` | `ma_coc`, `ma_don`, `ma_giao_dich_coc`, `so_tien_nhan`, `phuong_thuc`, `luc_nhan`, `ma_nv_nhan` | `PK (ma_coc)` · `UQ (ma_giao_dich_coc)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_nv_nhan) → NHAN_VIEN(ma_nhan_vien)` |
| `XU_LY_COC` | `ma_xu_ly_coc`, `ma_coc`, `ma_giao_dich_xu_ly`, `loai_xu_ly`, `so_tien`, `ly_do`, `luc_xu_ly`, `ma_nv_xu_ly`, `ma_xac_nhan`, `ma_hoa_don_phong` | `PK (ma_xu_ly_coc)` · `UQ (ma_giao_dich_xu_ly)` · `FK (ma_hoa_don_phong) → CHI_TIET_HOA_DON_TONG(ma_hoa_don_phong)` · `FK (ma_coc) → KHOAN_COC(ma_coc)` · `FK (ma_nv_xu_ly) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_xac_nhan) → XAC_NHAN_DON(ma_xac_nhan)` |
| `KHOAN_THU` | `ma_khoan_thu`, `ma_luot`, `ma_giao_dich_thu`, `loai_thu`, `so_tien_thu`, `phuong_thuc`, `luc_thu`, `ma_nv_thu`, `ten_ben_tra` | `PK (ma_khoan_thu)` · `UQ (ma_giao_dich_thu)` · `FK (ma_luot) → LUOT_LUU_TRU(ma_luot)` · `FK (ma_nv_thu) → NHAN_VIEN(ma_nhan_vien)` |
| `PHAN_BO_THU` | `ma_khoan_thu`, `ma_hoa_don_phong`, `so_tien_phan_bo` | `PK (ma_khoan_thu, ma_hoa_don_phong)` · `FK (ma_hoa_don_phong) → CHI_TIET_HOA_DON_TONG(ma_hoa_don_phong)` · `FK (ma_khoan_thu) → KHOAN_THU(ma_khoan_thu)` |
| `DIEU_CHINH_HOA_DON` | `ma_dieu_chinh`, `ma_hoa_don_phong`, `so_tien_dieu_chinh`, `ly_do`, `ma_nv_ghi_nhan`, `thoi_diem_ghi_nhan`, `trang_thai`, `ma_nv_duyet`, `thoi_diem_duyet`, `ma_boi_thuong` | `PK (ma_dieu_chinh)` · `FK (ma_boi_thuong) → BOI_THUONG_SU_CO(ma_boi_thuong)` · `FK (ma_hoa_don_phong) → HOA_DON_PHONG(ma_hoa_don_phong)` · `FK (ma_nv_duyet) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_ghi_nhan) → NHAN_VIEN(ma_nhan_vien)` |

### 5 · Nhân sự và kiểm toán

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `BO_PHAN` | `ma_bo_phan`, `ten_bo_phan`, `trang_thai` | `PK (ma_bo_phan)` |
| `VAI_TRO` | `ma_vai_tro`, `ten_vai_tro`, `mo_ta` | `PK (ma_vai_tro)` |
| `NHAN_VIEN` | `ma_nhan_vien`, `ho_ten`, `sql_login`, `trang_thai` | `PK (ma_nhan_vien)` · `UQ* (sql_login) khi ([sql_login] IS NOT NULL)` |
| `PHAN_CONG_VAI_TRO` | `ma_phan_cong`, `ma_nhan_vien`, `ma_vai_tro`, `ma_bo_phan`, `tu_luc`, `den_luc`, `ma_nv_phan_cong` | `PK (ma_phan_cong)` · `FK (ma_bo_phan) → BO_PHAN(ma_bo_phan)` · `FK (ma_nhan_vien) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_phan_cong) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_vai_tro) → VAI_TRO(ma_vai_tro)` |
| `NHAT_KY_KIEM_TOAN` | `ma_nhat_ky`, `thoi_diem`, `tai_khoan_thuc_hien`, `ma_nhan_vien`, `ma_khach`, `hanh_dong`, `doi_tuong`, `khoa_ban_ghi`, `truoc_thay_doi`, `sau_thay_doi`, `ma_lien_ket_giao_dich` | `PK (ma_nhat_ky)` · `FK (ma_khach) → KHACH_HANG(ma_khach)` · `FK (ma_nhan_vien) → NHAN_VIEN(ma_nhan_vien)` |

## ERD

[Ảnh ERD tổng thể nguyên bản](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/36ef8f5eb014c628ccd3980bb7baf4faabdb72c6/docs/design/erd-tong-the.png) · [Bản HTML nguyên bản](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/36ef8f5eb014c628ccd3980bb7baf4faabdb72c6/docs/design/erd-tong-the.html). Mermaid bên dưới dựng lại theo FK của DDL tại mốc trên. Hình minh họa gốc được lưu làm mốc thiết kế; DDL là căn cứ đối chiếu khóa vật lý.

```mermaid
erDiagram
    direction LR
    BO_PHAN
    DICH_VU
    HANG_PHONG
    GOI_LUU_TRU
    CHI_TIET_GOI
    KHACH_HANG
    LUOT_LUU_TRU
    NHAN_VIEN
    BANG_GIA_PHONG
    CHUNG_TU_KHO
    HOA_DON_TONG
    KHOAN_THU
    LICH_NGAY_LE
    NHAT_KY_KIEM_TOAN
    PHONG
    DON_DAT_PHONG
    CHANG_LUU_TRU
    HOA_DON_PHONG
    CHI_TIET_HOA_DON_TONG
    KHOAN_COC
    LUOT_GIU_PHONG
    PHAN_BO_THU
    SU_CO_PHONG
    PHAN_HOI
    PHUONG_AN_DOI_PHONG
    LICH_SU_LIEN_HE
    VAI_TRO
    PHAN_CONG_VAI_TRO
    VAN_HANH_PHONG
    VAT_TU
    CHI_TIET_CHUNG_TU_KHO
    PHAT_SINH_CHANG
    XAC_NHAN_DON
    CHI_TIET_HOA_DON_PHONG
    XU_LY_COC
    XU_LY_SU_CO
    BOI_THUONG_SU_CO
    DIEU_CHINH_HOA_DON
    YEU_CAU_THAY_DOI
    HANG_PHONG ||..o{ GOI_LUU_TRU : FK_GOI_LUU_TRU_HANG_PHONG
    DICH_VU ||..o{ CHI_TIET_GOI : FK_CHI_TIET_GOI_DICH_VU
    GOI_LUU_TRU ||..o{ CHI_TIET_GOI : FK_CHI_TIET_GOI_GOI_LUU_TRU
    KHACH_HANG ||..o{ LUOT_LUU_TRU : FK_LUOT_LUU_TRU_KHACH_HANG
    HANG_PHONG ||..o{ BANG_GIA_PHONG : FK_BANG_GIA_PHONG_HANG
    NHAN_VIEN ||..o{ BANG_GIA_PHONG : FK_BANG_GIA_PHONG_NV_CAP_NHAT
    NHAN_VIEN ||..o{ CHUNG_TU_KHO : FK_CHUNG_TU_KHO_NHAN_VIEN
    LUOT_LUU_TRU ||..o{ HOA_DON_TONG : FK_HOA_DON_TONG_LUOT
    NHAN_VIEN ||..o{ HOA_DON_TONG : FK_HOA_DON_TONG_NV_LAP
    LUOT_LUU_TRU ||..o{ KHOAN_THU : FK_KHOAN_THU_LUOT
    NHAN_VIEN ||..o{ KHOAN_THU : FK_KHOAN_THU_NV_THU
    NHAN_VIEN ||..o{ LICH_NGAY_LE : FK_LICH_NGAY_LE_NV_XAC_NHAN
    KHACH_HANG o|..o{ NHAT_KY_KIEM_TOAN : FK_NHAT_KY_KIEM_TOAN_KHACH
    NHAN_VIEN o|..o{ NHAT_KY_KIEM_TOAN : FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN
    HANG_PHONG ||..o{ PHONG : FK_PHONG_HANG_PHONG
    HANG_PHONG ||..o{ DON_DAT_PHONG : FK_DON_DAT_PHONG_HANG_PHONG
    LUOT_LUU_TRU ||..o{ DON_DAT_PHONG : FK_DON_DAT_PHONG_LUOT_LUU_TRU
    NHAN_VIEN o|..o{ DON_DAT_PHONG : FK_DON_DAT_PHONG_NHAN_VIEN
    PHONG o|..o{ DON_DAT_PHONG : FK_DON_DAT_PHONG_PHONG
    DON_DAT_PHONG ||..o{ CHANG_LUU_TRU : FK_CHANG_LUU_TRU_DON
    NHAN_VIEN o|..o{ CHANG_LUU_TRU : FK_CHANG_LUU_TRU_NV_DONG
    NHAN_VIEN ||..o{ CHANG_LUU_TRU : FK_CHANG_LUU_TRU_NV_MO
    PHONG ||..o{ CHANG_LUU_TRU : FK_CHANG_LUU_TRU_PHONG
    CHANG_LUU_TRU ||..o| HOA_DON_PHONG : FK_HOA_DON_PHONG_CHANG
    NHAN_VIEN o|..o{ HOA_DON_PHONG : FK_HOA_DON_PHONG_NV_CHOT
    HOA_DON_PHONG ||..o| CHI_TIET_HOA_DON_TONG : FK_CHI_TIET_HOA_DON_TONG_HOA_DON_PHONG
    HOA_DON_TONG ||..o{ CHI_TIET_HOA_DON_TONG : FK_CHI_TIET_HOA_DON_TONG_HOA_DON_TONG
    DON_DAT_PHONG ||..o{ KHOAN_COC : FK_KHOAN_COC_DON
    NHAN_VIEN ||..o{ KHOAN_COC : FK_KHOAN_COC_NV_NHAN
    DON_DAT_PHONG ||..o{ LUOT_GIU_PHONG : FK_LUOT_GIU_PHONG_DON_DAT_PHONG
    GOI_LUU_TRU o|..o{ LUOT_GIU_PHONG : FK_LUOT_GIU_PHONG_GOI
    NHAN_VIEN ||..o{ LUOT_GIU_PHONG : FK_LUOT_GIU_PHONG_NHAN_VIEN
    PHONG ||..o{ LUOT_GIU_PHONG : FK_LUOT_GIU_PHONG_PHONG
    CHI_TIET_HOA_DON_TONG ||..o{ PHAN_BO_THU : FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG
    KHOAN_THU ||..o{ PHAN_BO_THU : FK_PHAN_BO_THU_KHOAN_THU
    NHAN_VIEN ||..o{ SU_CO_PHONG : FK_SU_CO_PHONG_NHAN_VIEN
    PHONG ||..o{ SU_CO_PHONG : FK_SU_CO_PHONG_PHONG
    DON_DAT_PHONG o|..o{ PHAN_HOI : FK_PHAN_HOI_DON
    LUOT_LUU_TRU o|..o{ PHAN_HOI : FK_PHAN_HOI_LUOT
    NHAN_VIEN o|..o{ PHAN_HOI : FK_PHAN_HOI_NV_XU_LY
    SU_CO_PHONG o|..o{ PHAN_HOI : FK_PHAN_HOI_SU_CO
    DON_DAT_PHONG o|..o{ PHUONG_AN_DOI_PHONG : FK_PHUONG_AN_DOI_PHONG_DON
    GOI_LUU_TRU o|..o{ PHUONG_AN_DOI_PHONG : FK_PHUONG_AN_DOI_PHONG_GOI
    NHAN_VIEN ||..o{ PHUONG_AN_DOI_PHONG : FK_PHUONG_AN_DOI_PHONG_NV_DE_XUAT
    NHAN_VIEN o|..o{ PHUONG_AN_DOI_PHONG : FK_PHUONG_AN_DOI_PHONG_NV_XU_LY
    PHONG ||..o{ PHUONG_AN_DOI_PHONG : FK_PHUONG_AN_DOI_PHONG_PHONG
    SU_CO_PHONG o|..o{ PHUONG_AN_DOI_PHONG : FK_PHUONG_AN_DOI_PHONG_SU_CO
    DON_DAT_PHONG o|..o{ LICH_SU_LIEN_HE : FK_LICH_SU_LIEN_HE_DON
    NHAN_VIEN ||..o{ LICH_SU_LIEN_HE : FK_LICH_SU_LIEN_HE_LE_TAN
    PHUONG_AN_DOI_PHONG o|..o{ LICH_SU_LIEN_HE : FK_LICH_SU_LIEN_HE_PHUONG_AN
    BO_PHAN o|..o{ PHAN_CONG_VAI_TRO : FK_PHAN_CONG_VAI_TRO_BO_PHAN
    NHAN_VIEN ||..o{ PHAN_CONG_VAI_TRO : FK_PHAN_CONG_VAI_TRO_NHAN_VIEN
    NHAN_VIEN o|..o{ PHAN_CONG_VAI_TRO : FK_PHAN_CONG_VAI_TRO_NV_PHAN_CONG
    VAI_TRO ||..o{ PHAN_CONG_VAI_TRO : FK_PHAN_CONG_VAI_TRO_VAI_TRO
    VAN_HANH_PHONG o|..o| VAN_HANH_PHONG : FK_VAN_HANH_PHONG_BAN_GIAO
    CHANG_LUU_TRU o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_CHANG
    CHANG_LUU_TRU o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_CHANG_DICH
    NHAN_VIEN o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_NV_HOAN_TAT
    NHAN_VIEN ||..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_NV_LAP
    NHAN_VIEN o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_NV_PHU_TRACH
    PHONG o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_PHONG
    PHONG o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_PHONG_DICH
    SU_CO_PHONG o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_SU_CO
    CHUNG_TU_KHO ||..o{ CHI_TIET_CHUNG_TU_KHO : FK_CHI_TIET_CHUNG_TU_KHO_CHUNG_TU
    VAT_TU ||..o{ CHI_TIET_CHUNG_TU_KHO : FK_CHI_TIET_CHUNG_TU_KHO_VAT_TU
    CHANG_LUU_TRU ||..o{ PHAT_SINH_CHANG : FK_PHAT_SINH_CHANG_CHANG
    DICH_VU o|..o{ PHAT_SINH_CHANG : FK_PHAT_SINH_CHANG_DICH_VU
    CHI_TIET_CHUNG_TU_KHO o|..o| PHAT_SINH_CHANG : FK_PHAT_SINH_CHANG_DONG_KHO
    NHAN_VIEN ||..o{ PHAT_SINH_CHANG : FK_PHAT_SINH_CHANG_NHAN_VIEN
    DON_DAT_PHONG ||..o{ XAC_NHAN_DON : FK_XAC_NHAN_DON_DON
    GOI_LUU_TRU o|..o{ XAC_NHAN_DON : FK_XAC_NHAN_DON_GOI
    NHAN_VIEN ||..o{ XAC_NHAN_DON : FK_XAC_NHAN_DON_NHAN_VIEN
    HOA_DON_PHONG ||..o{ CHI_TIET_HOA_DON_PHONG : FK_CHI_TIET_HOA_DON_PHONG_HOA_DON
    PHAT_SINH_CHANG o|..o| CHI_TIET_HOA_DON_PHONG : FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH
    XAC_NHAN_DON o|..o| CHI_TIET_HOA_DON_PHONG : FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI
    CHI_TIET_HOA_DON_TONG o|..o{ XU_LY_COC : FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG
    KHOAN_COC ||..o{ XU_LY_COC : FK_XU_LY_COC_KHOAN_COC
    NHAN_VIEN ||..o{ XU_LY_COC : FK_XU_LY_COC_NV_XU_LY
    XAC_NHAN_DON o|..o{ XU_LY_COC : FK_XU_LY_COC_XAC_NHAN
    NHAN_VIEN ||..o{ XU_LY_SU_CO : FK_XU_LY_SU_CO_NV_QUYET_DINH
    SU_CO_PHONG o|..o{ XU_LY_SU_CO : FK_XU_LY_SU_CO_SU_CO
    DON_DAT_PHONG o|..o{ BOI_THUONG_SU_CO : FK_BOI_THUONG_SU_CO_DON
    NHAN_VIEN o|..o{ BOI_THUONG_SU_CO : FK_BOI_THUONG_SU_CO_NV_DUYET
    PHAN_HOI o|..o{ BOI_THUONG_SU_CO : FK_BOI_THUONG_SU_CO_PHAN_HOI
    XU_LY_SU_CO o|..o{ BOI_THUONG_SU_CO : FK_BOI_THUONG_SU_CO_XU_LY
    BOI_THUONG_SU_CO o|..o{ DIEU_CHINH_HOA_DON : FK_DIEU_CHINH_HOA_DON_BOI_THUONG
    HOA_DON_PHONG ||..o{ DIEU_CHINH_HOA_DON : FK_DIEU_CHINH_HOA_DON_HOA_DON
    NHAN_VIEN o|..o{ DIEU_CHINH_HOA_DON : FK_DIEU_CHINH_HOA_DON_NV_DUYET
    NHAN_VIEN ||..o{ DIEU_CHINH_HOA_DON : FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN
    DON_DAT_PHONG ||..o{ YEU_CAU_THAY_DOI : FK_YEU_CAU_THAY_DOI_DON_DAT_PHONG
    YEU_CAU_THAY_DOI o|..o{ PHUONG_AN_DOI_PHONG : FK_PHUONG_AN_DOI_PHONG_YEU_CAU
    LUOT_GIU_PHONG ||..o| XAC_NHAN_DON : FK_XAC_NHAN_DON_GIU
    PHUONG_AN_DOI_PHONG o|..o| XAC_NHAN_DON : FK_XAC_NHAN_DON_PHUONG_AN
    PHUONG_AN_DOI_PHONG o|..o{ XU_LY_SU_CO : FK_XU_LY_SU_CO_PHUONG_AN
```

## DDL SQL Server nguyên bản

Chọn một DB người dùng trống trong SSMS rồi chạy toàn bộ khối SQL. Các lệnh GO là điểm tách batch của SSMS hoặc sqlcmd.

```sql
-- SSMS: Chọn một cơ sở dữ liệu người dùng mới và rỗng (tên tùy chọn). F5 toàn tệp. Mở tab riêng, chọn cùng DB, chạy 002 (dữ liệu mẫu) rồi 003 (nghiệp vụ và 5 chỉ mục đo).
-- Mục lục theo TV và loại. Ctrl+F dấu [mã] để tới mục.
-- TV1 | Bảng | B-KHACH_HANG | KHACH_HANG — Tạo bảng KHACH_HANG và các ràng buộc khai báo tại bảng.
-- TV1 | Bảng | B-PHAN_HOI | PHAN_HOI — Tạo bảng PHAN_HOI và các ràng buộc khai báo tại bảng.
-- TV1 | Bảng | B-YEU_CAU_THAY_DOI | YEU_CAU_THAY_DOI — Tạo bảng YEU_CAU_THAY_DOI và các ràng buộc khai báo tại bảng.
-- TV1 | Chỉ mục nền | I-UX_KHACH_HANG_email | UX_KHACH_HANG_email — Bảo đảm duy nhất cho khóa UX_KHACH_HANG_email của bảng KHACH_HANG theo điều kiện bên dưới.
-- TV1 | Chỉ mục nền | I-UX_KHACH_HANG_so_giay_to | UX_KHACH_HANG_so_giay_to — Bảo đảm duy nhất cho khóa UX_KHACH_HANG_so_giay_to của bảng KHACH_HANG theo điều kiện bên dưới.
-- TV1 | Chỉ mục nền | I-UX_KHACH_HANG_sql_login | UX_KHACH_HANG_sql_login — Bảo đảm duy nhất cho khóa UX_KHACH_HANG_sql_login của bảng KHACH_HANG theo điều kiện bên dưới.
-- TV2 | Bảng | B-CHANG_LUU_TRU | CHANG_LUU_TRU — Tạo bảng CHANG_LUU_TRU và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-DON_DAT_PHONG | DON_DAT_PHONG — Tạo bảng DON_DAT_PHONG và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-LICH_SU_LIEN_HE | LICH_SU_LIEN_HE — Tạo bảng LICH_SU_LIEN_HE và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-LUOT_GIU_PHONG | LUOT_GIU_PHONG — Tạo bảng LUOT_GIU_PHONG và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-LUOT_LUU_TRU | LUOT_LUU_TRU — Tạo bảng LUOT_LUU_TRU và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-PHUONG_AN_DOI_PHONG | PHUONG_AN_DOI_PHONG — Tạo bảng PHUONG_AN_DOI_PHONG và các ràng buộc khai báo tại bảng.
-- TV2 | Bảng | B-XAC_NHAN_DON | XAC_NHAN_DON — Tạo bảng XAC_NHAN_DON và các ràng buộc khai báo tại bảng.
-- TV2 | Chỉ mục nền | I-IX_VD_PhuongAn_YeuCau | IX_VD_PhuongAn_YeuCau — Tra các phương án của một yêu cầu để kiểm khóa nguồn.
-- TV2 | Chỉ mục nền | I-UX_CHANG_LUU_TRU_don_dang_su_dung | UX_CHANG_LUU_TRU_don_dang_su_dung — Bảo đảm duy nhất cho khóa UX_CHANG_LUU_TRU_don_dang_su_dung của bảng CHANG_LUU_TRU theo điều kiện bên dưới.
-- TV2 | Chỉ mục nền | I-UX_LUOT_GIU_PHONG_don_giu | UX_LUOT_GIU_PHONG_don_giu — Bảo đảm duy nhất cho khóa UX_LUOT_GIU_PHONG_don_giu của bảng LUOT_GIU_PHONG theo điều kiện bên dưới.
-- TV2 | Chỉ mục nền | I-UX_LUOT_GIU_PHONG_don_xac_nhan | UX_LUOT_GIU_PHONG_don_xac_nhan — Bảo đảm duy nhất cho khóa UX_LUOT_GIU_PHONG_don_xac_nhan của bảng LUOT_GIU_PHONG theo điều kiện bên dưới.
-- TV2 | Chỉ mục nền | I-UX_XAC_NHAN_DON_ma_giu | UX_XAC_NHAN_DON_ma_giu — Bảo đảm duy nhất cho khóa UX_XAC_NHAN_DON_ma_giu của bảng XAC_NHAN_DON theo điều kiện bên dưới.
-- TV2 | Chỉ mục nền | I-UX_XAC_NHAN_DON_ma_phuong_an | UX_XAC_NHAN_DON_ma_phuong_an — Bảo đảm duy nhất cho khóa UX_XAC_NHAN_DON_ma_phuong_an của bảng XAC_NHAN_DON theo điều kiện bên dưới.
-- TV2 | FK bổ sung | FK-FK_PHUONG_AN_DOI_PHONG_YEU_CAU | FK_PHUONG_AN_DOI_PHONG_YEU_CAU — Kiểm liên kết của bảng PHUONG_AN_DOI_PHONG với khóa đích khai báo bên dưới.
-- TV2 | FK bổ sung | FK-FK_XAC_NHAN_DON_GIU | FK_XAC_NHAN_DON_GIU — Kiểm liên kết của bảng XAC_NHAN_DON với khóa đích khai báo bên dưới.
-- TV2 | FK bổ sung | FK-FK_XAC_NHAN_DON_PHUONG_AN | FK_XAC_NHAN_DON_PHUONG_AN — Kiểm liên kết của bảng XAC_NHAN_DON với khóa đích khai báo bên dưới.
-- TV3 | Bảng | B-CHI_TIET_CHUNG_TU_KHO | CHI_TIET_CHUNG_TU_KHO — Tạo bảng CHI_TIET_CHUNG_TU_KHO và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-CHUNG_TU_KHO | CHUNG_TU_KHO — Tạo bảng CHUNG_TU_KHO và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-DICH_VU | DICH_VU — Tạo bảng DICH_VU và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-PHAT_SINH_CHANG | PHAT_SINH_CHANG — Tạo bảng PHAT_SINH_CHANG và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-SU_CO_PHONG | SU_CO_PHONG — Tạo bảng SU_CO_PHONG và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-VAN_HANH_PHONG | VAN_HANH_PHONG — Tạo bảng VAN_HANH_PHONG và các ràng buộc khai báo tại bảng.
-- TV3 | Bảng | B-VAT_TU | VAT_TU — Tạo bảng VAT_TU và các ràng buộc khai báo tại bảng.
-- TV3 | Chỉ mục nền | I-UX_PHAT_SINH_CHANG_ma_dong_kho | UX_PHAT_SINH_CHANG_ma_dong_kho — Bảo đảm duy nhất cho khóa UX_PHAT_SINH_CHANG_ma_dong_kho của bảng PHAT_SINH_CHANG theo điều kiện bên dưới.
-- TV3 | Chỉ mục nền | I-UX_VAN_HANH_PHONG_chang_lan_ban_giao | UX_VAN_HANH_PHONG_chang_lan_ban_giao — Bảo đảm duy nhất cho khóa UX_VAN_HANH_PHONG_chang_lan_ban_giao của bảng VAN_HANH_PHONG theo điều kiện bên dưới.
-- TV3 | Chỉ mục nền | I-UX_VAN_HANH_PHONG_phieu_don | UX_VAN_HANH_PHONG_phieu_don — Bảo đảm duy nhất cho khóa UX_VAN_HANH_PHONG_phieu_don của bảng VAN_HANH_PHONG theo điều kiện bên dưới.
-- TV4 | Bảng | B-CHI_TIET_HOA_DON_PHONG | CHI_TIET_HOA_DON_PHONG — Tạo bảng CHI_TIET_HOA_DON_PHONG và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-CHI_TIET_HOA_DON_TONG | CHI_TIET_HOA_DON_TONG — Tạo bảng CHI_TIET_HOA_DON_TONG và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-DIEU_CHINH_HOA_DON | DIEU_CHINH_HOA_DON — Tạo bảng DIEU_CHINH_HOA_DON và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-HOA_DON_PHONG | HOA_DON_PHONG — Tạo bảng HOA_DON_PHONG và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-HOA_DON_TONG | HOA_DON_TONG — Tạo bảng HOA_DON_TONG và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-KHOAN_COC | KHOAN_COC — Tạo bảng KHOAN_COC và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-KHOAN_THU | KHOAN_THU — Tạo bảng KHOAN_THU và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-PHAN_BO_THU | PHAN_BO_THU — Tạo bảng PHAN_BO_THU và các ràng buộc khai báo tại bảng.
-- TV4 | Bảng | B-XU_LY_COC | XU_LY_COC — Tạo bảng XU_LY_COC và các ràng buộc khai báo tại bảng.
-- TV4 | Chỉ mục nền | I-UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh | UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh — Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới.
-- TV4 | Chỉ mục nền | I-UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi | UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi — Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới.
-- TV4 | Chỉ mục nền | I-UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem | UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem — Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới.
-- TV5 | Bảng | B-BANG_GIA_PHONG | BANG_GIA_PHONG — Tạo bảng BANG_GIA_PHONG và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-BO_PHAN | BO_PHAN — Tạo bảng BO_PHAN và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-BOI_THUONG_SU_CO | BOI_THUONG_SU_CO — Tạo bảng BOI_THUONG_SU_CO và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-CHI_TIET_GOI | CHI_TIET_GOI — Tạo bảng CHI_TIET_GOI và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-GOI_LUU_TRU | GOI_LUU_TRU — Tạo bảng GOI_LUU_TRU và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-HANG_PHONG | HANG_PHONG — Tạo bảng HANG_PHONG và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-LICH_NGAY_LE | LICH_NGAY_LE — Tạo bảng LICH_NGAY_LE và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-NHAN_VIEN | NHAN_VIEN — Tạo bảng NHAN_VIEN và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-NHAT_KY_KIEM_TOAN | NHAT_KY_KIEM_TOAN — Tạo bảng NHAT_KY_KIEM_TOAN và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-PHAN_CONG_VAI_TRO | PHAN_CONG_VAI_TRO — Tạo bảng PHAN_CONG_VAI_TRO và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-PHONG | PHONG — Tạo bảng PHONG và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-VAI_TRO | VAI_TRO — Tạo bảng VAI_TRO và các ràng buộc khai báo tại bảng.
-- TV5 | Bảng | B-XU_LY_SU_CO | XU_LY_SU_CO — Tạo bảng XU_LY_SU_CO và các ràng buộc khai báo tại bảng.
-- TV5 | Chỉ mục nền | I-UX_BOI_THUONG_SU_CO_ma_voucher | UX_BOI_THUONG_SU_CO_ma_voucher — Bảo đảm duy nhất cho khóa UX_BOI_THUONG_SU_CO_ma_voucher của bảng BOI_THUONG_SU_CO theo điều kiện bên dưới.
-- TV5 | Chỉ mục nền | I-UX_NHAN_VIEN_sql_login | UX_NHAN_VIEN_sql_login — Bảo đảm duy nhất cho khóa UX_NHAN_VIEN_sql_login của bảng NHAN_VIEN theo điều kiện bên dưới.
-- TV5 | FK bổ sung | FK-FK_XU_LY_SU_CO_PHUONG_AN | FK_XU_LY_SU_CO_PHUONG_AN — Kiểm liên kết của bảng XU_LY_SU_CO với khóa đích khai báo bên dưới.
SET NOEXEC OFF;
GO
IF DB_ID() <= 4
 OR EXISTS(SELECT 1 FROM sys.tables WHERE is_ms_shipped=0)
 OR EXISTS(SELECT 1 FROM sys.extended_properties WHERE class=0 AND name=N'VanDap.Schema')
BEGIN
 RAISERROR(N'001 cần DB vấn đáp mới và rỗng. Chọn đúng DB rồi chạy lại.',16,1);
 SET NOEXEC ON;
END;
GO
-- HotelBooking | Phần 1: Tạo bảng theo TV, mốc 021.
-- Chạy trên DB rỗng; thứ tự bảng theo phụ thuộc khóa ngoại.
-- Phần chỉ mục và FK bổ sung đã được ghép ngay dưới phần tạo bảng.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

IF DB_ID() <= 4
   OR EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
    THROW 52410, N'File 001 chỉ chạy trên cơ sở dữ liệu đồ án rỗng. Kiểm tra ô chọn database trong SSMS.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

-- TV5 · Quản lý | BO_PHAN
-- TV5 | BO_PHAN | Tạo bảng BO_PHAN và các ràng buộc khai báo tại bảng. [B-BO_PHAN]
CREATE TABLE [dbo].[BO_PHAN] (
    [ma_bo_phan] [int] IDENTITY(1,1) NOT NULL,
    [ten_bo_phan] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_BO_PHAN] PRIMARY KEY CLUSTERED (	[ma_bo_phan] ASC)
);


-- TV3 · Vận hành khách sạn | DICH_VU
-- TV3 | DICH_VU | Tạo bảng DICH_VU và các ràng buộc khai báo tại bảng. [B-DICH_VU]
CREATE TABLE [dbo].[DICH_VU] (
    [ma_dich_vu] [int] IDENTITY(1,1) NOT NULL,
    [ten_dich_vu] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [don_vi_tinh] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [co_tinh_phi] [bit] NOT NULL,
    [gia_hien_hanh] [decimal](19, 0) NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_DICH_VU] PRIMARY KEY CLUSTERED (	[ma_dich_vu] ASC),
    CONSTRAINT [CK_DICH_VU_gia] CHECK  (([gia_hien_hanh] IS NULL OR [gia_hien_hanh]>=(0))),
    CONSTRAINT [CK_DICH_VU_gia_khi_tinh_phi] CHECK  (([co_tinh_phi]=(0) OR [gia_hien_hanh] IS NOT NULL))
);


-- TV5 · Quản lý | HANG_PHONG
-- TV5 | HANG_PHONG | Tạo bảng HANG_PHONG và các ràng buộc khai báo tại bảng. [B-HANG_PHONG]
CREATE TABLE [dbo].[HANG_PHONG] (
    [ma_hang] [int] IDENTITY(1,1) NOT NULL,
    [ten_hang] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_HANG_PHONG] PRIMARY KEY CLUSTERED (	[ma_hang] ASC),
    CONSTRAINT [CK_HANG_PHONG_trang_thai] CHECK  (([trang_thai]='NGUNG_BAN' OR [trang_thai]='MO_BAN'))
);


-- TV5 · Quản lý | GOI_LUU_TRU
-- TV5 | GOI_LUU_TRU | Tạo bảng GOI_LUU_TRU và các ràng buộc khai báo tại bảng. [B-GOI_LUU_TRU]
CREATE TABLE [dbo].[GOI_LUU_TRU] (
    [ma_goi] [int] IDENTITY(1,1) NOT NULL,
    [ma_hang] [int] NOT NULL,
    [ten_goi] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [phien_ban] [int] NOT NULL,
    [so_dem_co_dinh] [int] NULL,
    [gia_goi] [decimal](19, 0) NOT NULL,
    [trang_thai_mo_ban] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_GOI_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_goi] ASC),
    CONSTRAINT [CK_GOI_LUU_TRU_gia] CHECK  (([gia_goi]>=(0))),
    CONSTRAINT [CK_GOI_LUU_TRU_mo_ban] CHECK  (([trang_thai_mo_ban]='NGUNG_BAN' OR [trang_thai_mo_ban]='MO_BAN')),
    CONSTRAINT [CK_GOI_LUU_TRU_phien_ban] CHECK  (([phien_ban]>(0))),
    CONSTRAINT [CK_GOI_LUU_TRU_so_dem] CHECK  (([so_dem_co_dinh] IS NULL OR [so_dem_co_dinh]>(0))),
    CONSTRAINT [FK_GOI_LUU_TRU_HANG_PHONG] FOREIGN KEY([ma_hang]) REFERENCES [dbo].[HANG_PHONG] ([ma_hang])
);


-- TV5 · Quản lý | CHI_TIET_GOI
-- TV5 | CHI_TIET_GOI | Tạo bảng CHI_TIET_GOI và các ràng buộc khai báo tại bảng. [B-CHI_TIET_GOI]
CREATE TABLE [dbo].[CHI_TIET_GOI] (
    [ma_goi] [int] NOT NULL,
    [ma_dich_vu] [int] NOT NULL,
    [so_luong_kem] [decimal](12, 3) NULL,
    CONSTRAINT [PK_CHI_TIET_GOI] PRIMARY KEY CLUSTERED (	[ma_goi] ASC,
    [ma_dich_vu] ASC),
    CONSTRAINT [CK_CHI_TIET_GOI_so_luong] CHECK  (([so_luong_kem] IS NULL OR [so_luong_kem]>(0))),
    CONSTRAINT [FK_CHI_TIET_GOI_DICH_VU] FOREIGN KEY([ma_dich_vu]) REFERENCES [dbo].[DICH_VU] ([ma_dich_vu]),
    CONSTRAINT [FK_CHI_TIET_GOI_GOI_LUU_TRU] FOREIGN KEY([ma_goi]) REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi])
);


-- TV1 · Khách hàng | KHACH_HANG
-- TV1 | KHACH_HANG | Tạo bảng KHACH_HANG và các ràng buộc khai báo tại bảng. [B-KHACH_HANG]
CREATE TABLE [dbo].[KHACH_HANG] (
    [ma_khach] [int] IDENTITY(1,1) NOT NULL,
    [ho_ten] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_dien_thoai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [email] [nvarchar](254) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [so_giay_to] [nvarchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [sql_login] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_KHACH_HANG] PRIMARY KEY CLUSTERED (	[ma_khach] ASC),
    CONSTRAINT [UQ_KHACH_HANG_so_dien_thoai] UNIQUE NONCLUSTERED (	[so_dien_thoai] ASC),
    CONSTRAINT [CK_KHACH_HANG_trang_thai] CHECK  (([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG'))
);


-- TV2 · Lễ tân | LUOT_LUU_TRU
-- TV2 | LUOT_LUU_TRU | Tạo bảng LUOT_LUU_TRU và các ràng buộc khai báo tại bảng. [B-LUOT_LUU_TRU]
CREATE TABLE [dbo].[LUOT_LUU_TRU] (
    [ma_luot] [int] IDENTITY(1,1) NOT NULL,
    [ma_khach] [int] NOT NULL,
    CONSTRAINT [PK_LUOT_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_luot] ASC),
    CONSTRAINT [FK_LUOT_LUU_TRU_KHACH_HANG] FOREIGN KEY([ma_khach]) REFERENCES [dbo].[KHACH_HANG] ([ma_khach])
);


-- TV5 · Quản lý | NHAN_VIEN
-- TV5 | NHAN_VIEN | Tạo bảng NHAN_VIEN và các ràng buộc khai báo tại bảng. [B-NHAN_VIEN]
CREATE TABLE [dbo].[NHAN_VIEN] (
    [ma_nhan_vien] [int] IDENTITY(1,1) NOT NULL,
    [ho_ten] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [sql_login] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_NHAN_VIEN] PRIMARY KEY CLUSTERED (	[ma_nhan_vien] ASC),
    CONSTRAINT [CK_NHAN_VIEN_trang_thai] CHECK  (([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG'))
);


-- TV5 · Quản lý | BANG_GIA_PHONG
-- TV5 | BANG_GIA_PHONG | Tạo bảng BANG_GIA_PHONG và các ràng buộc khai báo tại bảng. [B-BANG_GIA_PHONG]
CREATE TABLE [dbo].[BANG_GIA_PHONG] (
    [ma_gia] [int] IDENTITY(1,1) NOT NULL,
    [ma_hang] [int] NOT NULL,
    [loai_dem] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [tu_ngay] [date] NOT NULL,
    [den_ngay] [date] NULL,
    [don_gia] [decimal](19, 0) NOT NULL,
    [ma_nv_cap_nhat] [int] NOT NULL,
    [luc_cap_nhat] [datetime2](0) NOT NULL,
    CONSTRAINT [PK_BANG_GIA_PHONG] PRIMARY KEY CLUSTERED (	[ma_gia] ASC),
    CONSTRAINT [UQ_BANG_GIA_PHONG_hang_loai_tu] UNIQUE NONCLUSTERED (	[ma_hang] ASC,
    [loai_dem] ASC,
    [tu_ngay] ASC),
    CONSTRAINT [CK_BANG_GIA_PHONG_don_gia] CHECK  (([don_gia]>=(0))),
    CONSTRAINT [CK_BANG_GIA_PHONG_hieu_luc] CHECK  (([den_ngay] IS NULL OR [den_ngay]>[tu_ngay])),
    CONSTRAINT [CK_BANG_GIA_PHONG_loai_dem] CHECK  (([loai_dem]='LE' OR [loai_dem]='THUONG')),
    CONSTRAINT [FK_BANG_GIA_PHONG_HANG] FOREIGN KEY([ma_hang]) REFERENCES [dbo].[HANG_PHONG] ([ma_hang]),
    CONSTRAINT [FK_BANG_GIA_PHONG_NV_CAP_NHAT] FOREIGN KEY([ma_nv_cap_nhat]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV3 · Vận hành khách sạn | CHUNG_TU_KHO
-- TV3 | CHUNG_TU_KHO | Tạo bảng CHUNG_TU_KHO và các ràng buộc khai báo tại bảng. [B-CHUNG_TU_KHO]
CREATE TABLE [dbo].[CHUNG_TU_KHO] (
    [ma_chung_tu] [int] IDENTITY(1,1) NOT NULL,
    [loai_chung_tu] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_lap] [int] NOT NULL,
    [luc_lap] [datetime2](0) NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_ghi_so] [datetime2](0) NULL,
    CONSTRAINT [PK_CHUNG_TU_KHO] PRIMARY KEY CLUSTERED (	[ma_chung_tu] ASC),
    CONSTRAINT [CK_CHUNG_TU_KHO_ghi_so] CHECK  ((([trang_thai]<>'DA_GHI_SO' OR [luc_ghi_so] IS NOT NULL) AND ([luc_ghi_so] IS NULL OR [luc_ghi_so]>=[luc_lap]))),
    CONSTRAINT [CK_CHUNG_TU_KHO_loai] CHECK  (([loai_chung_tu]='XUAT' OR [loai_chung_tu]='NHAP')),
    CONSTRAINT [CK_CHUNG_TU_KHO_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [FK_CHUNG_TU_KHO_NHAN_VIEN] FOREIGN KEY([ma_nv_lap]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV4 · Thu ngân | HOA_DON_TONG
-- TV4 | HOA_DON_TONG | Tạo bảng HOA_DON_TONG và các ràng buộc khai báo tại bảng. [B-HOA_DON_TONG]
CREATE TABLE [dbo].[HOA_DON_TONG] (
    [ma_hoa_don_tong] [int] IDENTITY(1,1) NOT NULL,
    [ma_luot] [int] NOT NULL,
    [ma_giao_dich_thanh_toan] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_thanh_toan] [datetime2](0) NOT NULL,
    [ma_nv_lap] [int] NOT NULL,
    CONSTRAINT [PK_HOA_DON_TONG] PRIMARY KEY CLUSTERED (	[ma_hoa_don_tong] ASC),
    CONSTRAINT [UQ_HOA_DON_TONG_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_thanh_toan] ASC),
    CONSTRAINT [CK_HOA_DON_TONG_giao_dich] CHECK  ((len([ma_giao_dich_thanh_toan])>(0))),
    CONSTRAINT [FK_HOA_DON_TONG_LUOT] FOREIGN KEY([ma_luot]) REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot]),
    CONSTRAINT [FK_HOA_DON_TONG_NV_LAP] FOREIGN KEY([ma_nv_lap]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV4 · Thu ngân | KHOAN_THU
-- TV4 | KHOAN_THU | Tạo bảng KHOAN_THU và các ràng buộc khai báo tại bảng. [B-KHOAN_THU]
CREATE TABLE [dbo].[KHOAN_THU] (
    [ma_khoan_thu] [int] IDENTITY(1,1) NOT NULL,
    [ma_luot] [int] NOT NULL,
    [ma_giao_dich_thu] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [loai_thu] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_tien_thu] [decimal](19, 0) NOT NULL,
    [phuong_thuc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_thu] [datetime2](0) NOT NULL,
    [ma_nv_thu] [int] NOT NULL,
    [ten_ben_tra] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_KHOAN_THU] PRIMARY KEY CLUSTERED (	[ma_khoan_thu] ASC),
    CONSTRAINT [UQ_KHOAN_THU_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_thu] ASC),
    CONSTRAINT [CK_KHOAN_THU_giao_dich] CHECK  ((len([ma_giao_dich_thu])>(0))),
    CONSTRAINT [CK_KHOAN_THU_loai] CHECK  (([loai_thu]='THU_KHI_THANH_TOAN' OR [loai_thu]='TRA_TRUOC')),
    CONSTRAINT [CK_KHOAN_THU_so_tien] CHECK  (([so_tien_thu]>(0))),
    CONSTRAINT [FK_KHOAN_THU_LUOT] FOREIGN KEY([ma_luot]) REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot]),
    CONSTRAINT [FK_KHOAN_THU_NV_THU] FOREIGN KEY([ma_nv_thu]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV5 · Quản lý | LICH_NGAY_LE
-- TV5 | LICH_NGAY_LE | Tạo bảng LICH_NGAY_LE và các ràng buộc khai báo tại bảng. [B-LICH_NGAY_LE]
CREATE TABLE [dbo].[LICH_NGAY_LE] (
    [ngay_le] [date] NOT NULL,
    [ten_dip_le] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [nguon_lich] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_xac_nhan] [int] NOT NULL,
    [luc_xac_nhan] [datetime2](0) NOT NULL,
    CONSTRAINT [PK_LICH_NGAY_LE] PRIMARY KEY CLUSTERED (	[ngay_le] ASC),
    CONSTRAINT [FK_LICH_NGAY_LE_NV_XAC_NHAN] FOREIGN KEY([ma_nv_xac_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV5 · Quản lý | NHAT_KY_KIEM_TOAN
-- TV5 | NHAT_KY_KIEM_TOAN | Tạo bảng NHAT_KY_KIEM_TOAN và các ràng buộc khai báo tại bảng. [B-NHAT_KY_KIEM_TOAN]
CREATE TABLE [dbo].[NHAT_KY_KIEM_TOAN] (
    [ma_nhat_ky] [int] IDENTITY(1,1) NOT NULL,
    [thoi_diem] [datetime2](0) NOT NULL,
    [tai_khoan_thuc_hien] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nhan_vien] [int] NULL,
    [ma_khach] [int] NULL,
    [hanh_dong] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [doi_tuong] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [khoa_ban_ghi] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [truoc_thay_doi] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [sau_thay_doi] [nvarchar](max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ma_lien_ket_giao_dich] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_NHAT_KY_KIEM_TOAN] PRIMARY KEY CLUSTERED (	[ma_nhat_ky] ASC),
    CONSTRAINT [CK_NHAT_KY_KIEM_TOAN_nguoi_thuc_hien] CHECK  (([ma_nhan_vien] IS NULL OR [ma_khach] IS NULL)),
    CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_KHACH] FOREIGN KEY([ma_khach]) REFERENCES [dbo].[KHACH_HANG] ([ma_khach]),
    CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN] FOREIGN KEY([ma_nhan_vien]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV5 · Quản lý | PHONG
-- TV5 | PHONG | Tạo bảng PHONG và các ràng buộc khai báo tại bảng. [B-PHONG]
CREATE TABLE [dbo].[PHONG] (
    [ma_phong] [int] IDENTITY(1,1) NOT NULL,
    [so_phong] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_hang] [int] NOT NULL,
    [trang_thai_kinh_doanh] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_PHONG] PRIMARY KEY CLUSTERED (	[ma_phong] ASC),
    CONSTRAINT [UQ_PHONG_so_phong] UNIQUE NONCLUSTERED (	[so_phong] ASC),
    CONSTRAINT [CK_PHONG_trang_thai_kinh_doanh] CHECK  (([trang_thai_kinh_doanh]='NGUNG_KINH_DOANH' OR [trang_thai_kinh_doanh]='DANG_KINH_DOANH')),
    CONSTRAINT [FK_PHONG_HANG_PHONG] FOREIGN KEY([ma_hang]) REFERENCES [dbo].[HANG_PHONG] ([ma_hang])
);


-- TV2 · Lễ tân | DON_DAT_PHONG
-- TV2 | DON_DAT_PHONG | Tạo bảng DON_DAT_PHONG và các ràng buộc khai báo tại bảng. [B-DON_DAT_PHONG]
CREATE TABLE [dbo].[DON_DAT_PHONG] (
    [ma_don] [int] IDENTITY(1,1) NOT NULL,
    [ma_luot] [int] NOT NULL,
    [ma_hang] [int] NOT NULL,
    [ngay_den] [date] NOT NULL,
    [ngay_di] [date] NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_DON_DAT_PHONG_trang_thai]  DEFAULT ('CHO_XEP'),
    [ma_phong_du_kien] [int] NULL,
    [thoi_diem_dong] [datetime2](0) NULL,
    [ly_do_dong] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ma_nv_dong] [int] NULL,
    [hinh_thuc_tinh_gia] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [loai_ky_ap_dung] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,






    [mien_coc_ap_dung] [bit] NULL,

    CONSTRAINT [PK_DON_DAT_PHONG] PRIMARY KEY CLUSTERED (	[ma_don] ASC),
    CONSTRAINT [UQ_DON_DAT_PHONG_luot_don] UNIQUE NONCLUSTERED (	[ma_luot] ASC,
    [ma_don] ASC),
    CONSTRAINT [CK_DON_DAT_PHONG_chinh_sach_coc_hoan] CHECK  (([loai_ky_ap_dung] IS NULL AND [mien_coc_ap_dung] IS NULL OR [loai_ky_ap_dung] IS NOT NULL AND [hinh_thuc_tinh_gia] IS NOT NULL AND [mien_coc_ap_dung] IS NOT NULL AND ([loai_ky_ap_dung]='THUONG' OR [loai_ky_ap_dung]='LE' AND [mien_coc_ap_dung]=(0)))),
    CONSTRAINT [CK_DON_DAT_PHONG_chinh_sach_da_xac_nhan] CHECK  (([trang_thai]<>'DA_XAC_NHAN' OR [hinh_thuc_tinh_gia] IS NOT NULL AND [loai_ky_ap_dung] IS NOT NULL AND [mien_coc_ap_dung] IS NOT NULL)),
    CONSTRAINT [CK_DON_DAT_PHONG_hinh_thuc_gia] CHECK  (([hinh_thuc_tinh_gia] IS NULL OR ([hinh_thuc_tinh_gia]='THEO_GOI' OR [hinh_thuc_tinh_gia]='THEO_DEM'))),
    CONSTRAINT [CK_DON_DAT_PHONG_ky_o] CHECK  (([ngay_den]<[ngay_di])),
    CONSTRAINT [CK_DON_DAT_PHONG_phong_da_xac_nhan] CHECK  (([trang_thai]<>'DA_XAC_NHAN' OR [ma_phong_du_kien] IS NOT NULL)),
    CONSTRAINT [CK_DON_DAT_PHONG_thong_tin_dong] CHECK  ((([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA') AND [thoi_diem_dong] IS NOT NULL AND [ly_do_dong] IS NOT NULL OR NOT ([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA') AND [thoi_diem_dong] IS NULL AND [ly_do_dong] IS NULL AND [ma_nv_dong] IS NULL)),
    CONSTRAINT [CK_DON_DAT_PHONG_trang_thai] CHECK  (([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA' OR [trang_thai]='DANG_O' OR [trang_thai]='DA_XAC_NHAN' OR [trang_thai]='CHO_LE_TAN_XAC_NHAN' OR [trang_thai]='CHO_KHACH_XAC_NHAN' OR [trang_thai]='CHO_XEP')),
    CONSTRAINT [FK_DON_DAT_PHONG_HANG_PHONG] FOREIGN KEY([ma_hang]) REFERENCES [dbo].[HANG_PHONG] ([ma_hang]),
    CONSTRAINT [FK_DON_DAT_PHONG_LUOT_LUU_TRU] FOREIGN KEY([ma_luot]) REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot]),
    CONSTRAINT [FK_DON_DAT_PHONG_NHAN_VIEN] FOREIGN KEY([ma_nv_dong]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_DON_DAT_PHONG_PHONG] FOREIGN KEY([ma_phong_du_kien]) REFERENCES [dbo].[PHONG] ([ma_phong])
);


-- TV2 · Lễ tân | CHANG_LUU_TRU
-- TV2 | CHANG_LUU_TRU | Tạo bảng CHANG_LUU_TRU và các ràng buộc khai báo tại bảng. [B-CHANG_LUU_TRU]
CREATE TABLE [dbo].[CHANG_LUU_TRU] (
    [ma_chang] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [ma_phong] [int] NOT NULL,
    [tu_dem] [date] NOT NULL,
    [den_dem] [date] NOT NULL,
    [don_gia_ap_dung] [decimal](19, 0) NULL,

    [gio_vao_thuc_te] [datetime2](0) NOT NULL,
    [gio_ra_thuc_te] [datetime2](0) NULL,
    [hinh_thuc_bat_dau] [varchar](16) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_mo] [int] NOT NULL,
    [ma_nv_dong] [int] NULL,
    CONSTRAINT [PK_CHANG_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_chang] ASC),
    CONSTRAINT [CK_CHANG_LUU_TRU_bat_dau] CHECK  (([hinh_thuc_bat_dau]='CHUYEN_PHONG' OR [hinh_thuc_bat_dau]='TU_XA' OR [hinh_thuc_bat_dau]='TRUC_TIEP' OR [hinh_thuc_bat_dau]='GIA_HAN' AND ([gio_ra_thuc_te] IS NOT NULL OR [tu_dem]<[den_dem]))),
    CONSTRAINT [CK_CHANG_LUU_TRU_don_gia] CHECK  (([don_gia_ap_dung] IS NULL OR [don_gia_ap_dung]>=(0))),
    CONSTRAINT [CK_CHANG_LUU_TRU_ky_o] CHECK  (([tu_dem]<=[den_dem])),
    CONSTRAINT [CK_CHANG_LUU_TRU_trang_thai] CHECK  (([gio_ra_thuc_te] IS NULL AND [ma_nv_dong] IS NULL OR [gio_ra_thuc_te] IS NOT NULL AND [gio_ra_thuc_te]>=[gio_vao_thuc_te] AND [ma_nv_dong] IS NOT NULL)),
    CONSTRAINT [FK_CHANG_LUU_TRU_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_CHANG_LUU_TRU_NV_DONG] FOREIGN KEY([ma_nv_dong]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_CHANG_LUU_TRU_NV_MO] FOREIGN KEY([ma_nv_mo]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_CHANG_LUU_TRU_PHONG] FOREIGN KEY([ma_phong]) REFERENCES [dbo].[PHONG] ([ma_phong])
);


-- TV4 · Thu ngân | HOA_DON_PHONG
-- TV4 | HOA_DON_PHONG | Tạo bảng HOA_DON_PHONG và các ràng buộc khai báo tại bảng. [B-HOA_DON_PHONG]
CREATE TABLE [dbo].[HOA_DON_PHONG] (
    [ma_hoa_don_phong] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
    [luc_lap] [datetime2](0) NOT NULL,
    [ma_nv_chot] [int] NULL,
    [luc_chot] [datetime2](0) NULL,

    CONSTRAINT [PK_HOA_DON_PHONG] PRIMARY KEY CLUSTERED (	[ma_hoa_don_phong] ASC),
    CONSTRAINT [UQ_HOA_DON_PHONG_ma_chang] UNIQUE NONCLUSTERED (	[ma_chang] ASC),
    CONSTRAINT [CK_HOA_DON_PHONG_chot] CHECK  (([ma_nv_chot] IS NULL AND [luc_chot] IS NULL OR [ma_nv_chot] IS NOT NULL AND [luc_chot] IS NOT NULL AND [luc_chot]>=[luc_lap])),
    CONSTRAINT [FK_HOA_DON_PHONG_CHANG] FOREIGN KEY([ma_chang]) REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang]),
    CONSTRAINT [FK_HOA_DON_PHONG_NV_CHOT] FOREIGN KEY([ma_nv_chot]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV4 · Thu ngân | CHI_TIET_HOA_DON_TONG
-- TV4 | CHI_TIET_HOA_DON_TONG | Tạo bảng CHI_TIET_HOA_DON_TONG và các ràng buộc khai báo tại bảng. [B-CHI_TIET_HOA_DON_TONG]
CREATE TABLE [dbo].[CHI_TIET_HOA_DON_TONG] (
    [ma_hoa_don_tong] [int] NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    CONSTRAINT [PK_CHI_TIET_HOA_DON_TONG] PRIMARY KEY CLUSTERED ([ma_hoa_don_phong] ASC),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_TONG_HOA_DON_PHONG] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_TONG_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_tong]) REFERENCES [dbo].[HOA_DON_TONG] ([ma_hoa_don_tong])
);


-- TV4 · Thu ngân | KHOAN_COC
-- TV4 | KHOAN_COC | Tạo bảng KHOAN_COC và các ràng buộc khai báo tại bảng. [B-KHOAN_COC]
CREATE TABLE [dbo].[KHOAN_COC] (
    [ma_coc] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [ma_giao_dich_coc] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_tien_nhan] [decimal](19, 0) NOT NULL,
    [phuong_thuc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_nhan] [datetime2](0) NOT NULL,
    [ma_nv_nhan] [int] NOT NULL,
    CONSTRAINT [PK_KHOAN_COC] PRIMARY KEY CLUSTERED (	[ma_coc] ASC),
    CONSTRAINT [UQ_KHOAN_COC_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_coc] ASC),
    CONSTRAINT [CK_KHOAN_COC_giao_dich] CHECK  ((len([ma_giao_dich_coc])>(0))),
    CONSTRAINT [CK_KHOAN_COC_so_tien] CHECK  (([so_tien_nhan]>(0))),
    CONSTRAINT [FK_KHOAN_COC_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_KHOAN_COC_NV_NHAN] FOREIGN KEY([ma_nv_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV2 · Lễ tân | LUOT_GIU_PHONG
-- TV2 | LUOT_GIU_PHONG | Tạo bảng LUOT_GIU_PHONG và các ràng buộc khai báo tại bảng. [B-LUOT_GIU_PHONG]
CREATE TABLE [dbo].[LUOT_GIU_PHONG] (
    [ma_giu] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [ma_phong] [int] NOT NULL,
    [ngay_den_giu] [date] NOT NULL,
    [ngay_di_giu] [date] NOT NULL,
    [ma_le_tan] [int] NOT NULL,
    [luc_giu] [datetime2](0) NOT NULL,
    [ma_goi] [int] NULL,
    [don_gia_dem_da_bao] [decimal](19, 0) NULL,
    [muc_coc_da_bao] [decimal](19, 0) NOT NULL,
    [luc_khach_dong_y] [datetime2](0) NULL,
    [gio_dong_som] [datetime2](0) NULL,
    [ly_do_ket_thuc] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,

    [gia_goi_da_bao] [decimal](19, 0) NULL,


    CONSTRAINT [PK_LUOT_GIU_PHONG] PRIMARY KEY CLUSTERED (	[ma_giu] ASC),
    CONSTRAINT [CK_LUOT_GIU_PHONG_bao_gia] CHECK  (([ma_goi] IS NULL AND [don_gia_dem_da_bao] IS NOT NULL AND [don_gia_dem_da_bao]>=(0) AND [gia_goi_da_bao] IS NULL OR [ma_goi] IS NOT NULL AND [don_gia_dem_da_bao] IS NULL AND [gia_goi_da_bao] IS NOT NULL AND [gia_goi_da_bao]>=(0))),
    CONSTRAINT CK_LUOT_GIU_PHONG_ket_thuc CHECK ((ly_do_ket_thuc IS NULL AND gio_dong_som IS NULL) OR (ly_do_ket_thuc IS NOT NULL AND ((ly_do_ket_thuc='HET_HAN_GIU' AND gio_dong_som IS NULL) OR (ly_do_ket_thuc<>'HET_HAN_GIU' AND gio_dong_som IS NOT NULL AND gio_dong_som>=luc_giu AND gio_dong_som<DATEADD(minute,30,luc_giu))))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_khach_dong_y] CHECK  (([luc_khach_dong_y] IS NULL OR [luc_khach_dong_y]>=[luc_giu] AND [luc_khach_dong_y]<(dateadd(minute,(30),[luc_giu])) AND ([gio_dong_som] IS NULL OR [luc_khach_dong_y]<=[gio_dong_som]))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_ky_o] CHECK  (([ngay_den_giu]<[ngay_di_giu])),
    CONSTRAINT [CK_LUOT_GIU_PHONG_tien_coc] CHECK  (([muc_coc_da_bao]>=(0) AND [muc_coc_da_bao]<=(CONVERT([decimal](19,0),case when [ma_goi] IS NULL then datediff(day,[ngay_den_giu],[ngay_di_giu])*[don_gia_dem_da_bao] else [gia_goi_da_bao] end)))),
    CONSTRAINT [CK_LUOT_GIU_PHONG_xac_nhan_dat] CHECK  (([ly_do_ket_thuc] IS NULL OR [ly_do_ket_thuc]<>'XAC_NHAN_DAT' OR [luc_khach_dong_y] IS NOT NULL)),
    CONSTRAINT [FK_LUOT_GIU_PHONG_DON_DAT_PHONG] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_LUOT_GIU_PHONG_GOI] FOREIGN KEY([ma_goi]) REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi]),
    CONSTRAINT [FK_LUOT_GIU_PHONG_NHAN_VIEN] FOREIGN KEY([ma_le_tan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_LUOT_GIU_PHONG_PHONG] FOREIGN KEY([ma_phong]) REFERENCES [dbo].[PHONG] ([ma_phong])
);


-- TV4 · Thu ngân | PHAN_BO_THU
-- TV4 | PHAN_BO_THU | Tạo bảng PHAN_BO_THU và các ràng buộc khai báo tại bảng. [B-PHAN_BO_THU]
CREATE TABLE [dbo].[PHAN_BO_THU] (
    [ma_khoan_thu] [int] NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    [so_tien_phan_bo] [decimal](19, 0) NOT NULL,
    CONSTRAINT [PK_PHAN_BO_THU] PRIMARY KEY CLUSTERED (	[ma_khoan_thu] ASC,
    [ma_hoa_don_phong] ASC),
    CONSTRAINT [CK_PHAN_BO_THU_so_tien] CHECK  (([so_tien_phan_bo]>(0))),
    CONSTRAINT [FK_PHAN_BO_THU_CHI_TIET_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[CHI_TIET_HOA_DON_TONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_PHAN_BO_THU_KHOAN_THU] FOREIGN KEY([ma_khoan_thu]) REFERENCES [dbo].[KHOAN_THU] ([ma_khoan_thu])
);


-- TV3 · Vận hành khách sạn | SU_CO_PHONG
-- TV3 | SU_CO_PHONG | Tạo bảng SU_CO_PHONG và các ràng buộc khai báo tại bảng. [B-SU_CO_PHONG]
CREATE TABLE [dbo].[SU_CO_PHONG] (
    [ma_su_co] [int] IDENTITY(1,1) NOT NULL,
    [ma_phong] [int] NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [thoi_diem_ghi_nhan] [datetime2](0) NOT NULL,
    [mo_ta] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_SU_CO_PHONG] PRIMARY KEY CLUSTERED (	[ma_su_co] ASC),
    CONSTRAINT [FK_SU_CO_PHONG_NHAN_VIEN] FOREIGN KEY([ma_nv_ghi_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_SU_CO_PHONG_PHONG] FOREIGN KEY([ma_phong]) REFERENCES [dbo].[PHONG] ([ma_phong])
);


-- TV1 · Khách hàng | PHAN_HOI
-- TV1 | PHAN_HOI | Tạo bảng PHAN_HOI và các ràng buộc khai báo tại bảng. [B-PHAN_HOI]
CREATE TABLE [dbo].[PHAN_HOI] (
    [ma_phan_hoi] [int] IDENTITY(1,1) NOT NULL,
    [ma_luot] [int] NULL,
    [ma_don] [int] NULL,
    [noi_dung] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_gui] [datetime2](0) NOT NULL,

    [ma_nv_xu_ly] [int] NULL,
    [luc_tiep_nhan] [datetime2](0) NULL,
    [ket_qua_xu_ly] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [luc_ket_thuc] [datetime2](0) NULL,
    [ma_su_co] [int] NULL,
    CONSTRAINT [PK_PHAN_HOI] PRIMARY KEY CLUSTERED (	[ma_phan_hoi] ASC),
    CONSTRAINT [CK_PHAN_HOI_noi_dung] CHECK  ((len([noi_dung])>(0))),
    CONSTRAINT [CK_PHAN_HOI_pham_vi] CHECK  (([ma_luot] IS NOT NULL AND [ma_don] IS NULL OR [ma_luot] IS NULL AND [ma_don] IS NOT NULL)),
    CONSTRAINT [CK_PHAN_HOI_trang_thai_xu_ly] CHECK ((luc_tiep_nhan IS NULL AND ma_nv_xu_ly IS NULL AND ket_qua_xu_ly IS NULL AND luc_ket_thuc IS NULL) OR (luc_tiep_nhan IS NOT NULL AND ma_nv_xu_ly IS NOT NULL AND luc_tiep_nhan>=luc_gui AND ((luc_ket_thuc IS NULL AND ket_qua_xu_ly IS NULL) OR (luc_ket_thuc IS NOT NULL AND luc_ket_thuc>=luc_tiep_nhan AND ket_qua_xu_ly IS NOT NULL AND LEN(ket_qua_xu_ly)>0)))),
    CONSTRAINT [FK_PHAN_HOI_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_PHAN_HOI_LUOT] FOREIGN KEY([ma_luot]) REFERENCES [dbo].[LUOT_LUU_TRU] ([ma_luot]),
    CONSTRAINT [FK_PHAN_HOI_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHAN_HOI_SU_CO] FOREIGN KEY([ma_su_co]) REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
);


-- TV2 · Lễ tân | PHUONG_AN_DOI_PHONG
-- TV2 | PHUONG_AN_DOI_PHONG | Tạo bảng PHUONG_AN_DOI_PHONG và các ràng buộc khai báo tại bảng. [B-PHUONG_AN_DOI_PHONG]
CREATE TABLE [dbo].[PHUONG_AN_DOI_PHONG] (
    [ma_phuong_an] [int] IDENTITY(1,1) NOT NULL,
    [ma_don_truc_tiep] int NULL,
    [ma_yeu_cau_doi] [int] NULL,
    [ma_su_co] [int] NULL,
    [ma_phong_de_xuat] [int] NOT NULL,
    [tu_ngay_de_xuat] [date] NOT NULL,
    [den_ngay_de_xuat] [date] NOT NULL,
    [ma_goi_de_xuat] [int] NULL,
    [don_gia_dem_de_xuat] [decimal](19, 0) NULL,
    [ma_nv_de_xuat] [int] NOT NULL,
    [luc_de_xuat] [datetime2](0) NOT NULL,
    [ket_qua_phan_hoi] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [luc_phan_hoi] [datetime2](0) NULL,
    [ket_qua_ap_dung] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [luc_xu_ly] [datetime2](0) NULL,
    [ma_nv_xu_ly] [int] NULL,
    [ly_do_khong_ap_dung] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [gia_goi_de_xuat] [decimal](19, 0) NULL,



    CONSTRAINT [PK_PHUONG_AN_DOI_PHONG] PRIMARY KEY CLUSTERED (	[ma_phuong_an] ASC),
    CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_ap_dung] CHECK  (([ket_qua_ap_dung] IS NULL AND [luc_xu_ly] IS NULL AND [ma_nv_xu_ly] IS NULL AND [ly_do_khong_ap_dung] IS NULL OR [ket_qua_ap_dung] IS NOT NULL AND [luc_xu_ly] IS NOT NULL AND [ma_nv_xu_ly] IS NOT NULL AND [luc_xu_ly]>=[luc_de_xuat] AND ([luc_phan_hoi] IS NULL OR [luc_xu_ly]>=[luc_phan_hoi]) AND ([ket_qua_ap_dung]='DA_AP_DUNG' AND [ket_qua_phan_hoi] IS NOT NULL AND [ket_qua_phan_hoi]='DONG_Y' AND [ly_do_khong_ap_dung] IS NULL OR [ket_qua_ap_dung]='KHONG_AP_DUNG' AND [ly_do_khong_ap_dung] IS NOT NULL))),
    CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_bao_gia] CHECK  (([ma_goi_de_xuat] IS NULL AND [don_gia_dem_de_xuat] IS NOT NULL AND [don_gia_dem_de_xuat]>=(0) AND [gia_goi_de_xuat] IS NULL OR [ma_goi_de_xuat] IS NOT NULL AND [don_gia_dem_de_xuat] IS NULL AND [gia_goi_de_xuat] IS NOT NULL AND [gia_goi_de_xuat]>=(0))),
    CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_ky_o] CHECK  (([tu_ngay_de_xuat]<[den_ngay_de_xuat])),
    CONSTRAINT [CK_PHUONG_AN_DOI_PHONG_phan_hoi] CHECK  (([ket_qua_phan_hoi] IS NULL AND [luc_phan_hoi] IS NULL OR [ket_qua_phan_hoi] IS NOT NULL AND ([ket_qua_phan_hoi]='TU_CHOI' OR [ket_qua_phan_hoi]='DONG_Y') AND [luc_phan_hoi] IS NOT NULL AND [luc_phan_hoi]>=[luc_de_xuat])),
    CONSTRAINT CK_VD_PhuongAn_Nguon CHECK ((ma_yeu_cau_doi IS NULL AND ma_don_truc_tiep IS NOT NULL) OR (ma_yeu_cau_doi IS NOT NULL AND ma_don_truc_tiep IS NULL)),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_DON] FOREIGN KEY(ma_don_truc_tiep) REFERENCES dbo.DON_DAT_PHONG(ma_don),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_GOI] FOREIGN KEY([ma_goi_de_xuat]) REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi]),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_NV_DE_XUAT] FOREIGN KEY([ma_nv_de_xuat]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_PHONG] FOREIGN KEY([ma_phong_de_xuat]) REFERENCES [dbo].[PHONG] ([ma_phong]),
    CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_SU_CO] FOREIGN KEY([ma_su_co]) REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
);


-- TV2 · Lễ tân | LICH_SU_LIEN_HE
-- TV2 | LICH_SU_LIEN_HE | Tạo bảng LICH_SU_LIEN_HE và các ràng buộc khai báo tại bảng. [B-LICH_SU_LIEN_HE]
CREATE TABLE [dbo].[LICH_SU_LIEN_HE] (
    [ma_lien_he] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NULL,
    [ma_le_tan] [int] NOT NULL,
    [thoi_diem_lien_he] [datetime2](0) NOT NULL,
    [kenh_lien_he] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ket_qua] [varchar](40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_phuong_an] [int] NULL,
    [gio_hen_den] [datetime2](0) NULL,
    [ghi_chu] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_LICH_SU_LIEN_HE] PRIMARY KEY CLUSTERED (	[ma_lien_he] ASC),
    CONSTRAINT [CK_LICH_SU_LIEN_HE_gio_hen] CHECK  (([ket_qua]<>'HEN_DEN' OR [gio_hen_den] IS NOT NULL)),
    CONSTRAINT [CK_LICH_SU_LIEN_HE_nguon_don] CHECK  (([ma_don] IS NOT NULL AND [ma_phuong_an] IS NULL OR [ma_don] IS NULL AND [ma_phuong_an] IS NOT NULL)),
    CONSTRAINT [FK_LICH_SU_LIEN_HE_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_LICH_SU_LIEN_HE_LE_TAN] FOREIGN KEY([ma_le_tan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_LICH_SU_LIEN_HE_PHUONG_AN] FOREIGN KEY([ma_phuong_an]) REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_phuong_an])
);


-- TV5 · Quản lý | VAI_TRO
-- TV5 | VAI_TRO | Tạo bảng VAI_TRO và các ràng buộc khai báo tại bảng. [B-VAI_TRO]
CREATE TABLE [dbo].[VAI_TRO] (
    [ma_vai_tro] [int] IDENTITY(1,1) NOT NULL,
    [ten_vai_tro] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_VAI_TRO] PRIMARY KEY CLUSTERED (	[ma_vai_tro] ASC)
);


-- TV5 · Quản lý | PHAN_CONG_VAI_TRO
-- TV5 | PHAN_CONG_VAI_TRO | Tạo bảng PHAN_CONG_VAI_TRO và các ràng buộc khai báo tại bảng. [B-PHAN_CONG_VAI_TRO]
CREATE TABLE [dbo].[PHAN_CONG_VAI_TRO] (
    [ma_phan_cong] [int] IDENTITY(1,1) NOT NULL,
    [ma_nhan_vien] [int] NOT NULL,
    [ma_vai_tro] [int] NOT NULL,
    [ma_bo_phan] [int] NULL,
    [tu_luc] [datetime2](0) NOT NULL,
    [den_luc] [datetime2](0) NULL,
    [ma_nv_phan_cong] [int] NULL,
    CONSTRAINT [PK_PHAN_CONG_VAI_TRO] PRIMARY KEY CLUSTERED (	[ma_phan_cong] ASC),
    CONSTRAINT [CK_PHAN_CONG_VAI_TRO_hieu_luc] CHECK  (([den_luc] IS NULL OR [den_luc]>[tu_luc])),
    CONSTRAINT [FK_PHAN_CONG_VAI_TRO_BO_PHAN] FOREIGN KEY([ma_bo_phan]) REFERENCES [dbo].[BO_PHAN] ([ma_bo_phan]),
    CONSTRAINT [FK_PHAN_CONG_VAI_TRO_NHAN_VIEN] FOREIGN KEY([ma_nhan_vien]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHAN_CONG_VAI_TRO_NV_PHAN_CONG] FOREIGN KEY([ma_nv_phan_cong]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_PHAN_CONG_VAI_TRO_VAI_TRO] FOREIGN KEY([ma_vai_tro]) REFERENCES [dbo].[VAI_TRO] ([ma_vai_tro])
);


-- TV3 · Vận hành khách sạn | VAN_HANH_PHONG
-- TV3 | VAN_HANH_PHONG | Tạo bảng VAN_HANH_PHONG và các ràng buộc khai báo tại bảng. [B-VAN_HANH_PHONG]
CREATE TABLE [dbo].[VAN_HANH_PHONG] (
    [ma_phieu_vh] [int] IDENTITY(1,1) NOT NULL,
    [ma_phong] [int] NULL,
    [ma_phong_dich] [int] NULL,
    [ma_chang] [int] NULL,
    [ma_chang_dich] [int] NULL,
    [ma_su_co] [int] NULL,
    [ma_phieu_ban_giao] [int] NULL,
    [ma_nv_lap] [int] NOT NULL,
    [luc_lap] [datetime2](0) NOT NULL,
    [lan_ban_giao] [int] NULL,
    [luc_ban_giao] [datetime2](0) NULL,
    [ngay_doi_lich] [date] NULL,
    [loai_chan] [varchar](16) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [tu_ngay] [date] NULL,
    [den_ngay] [date] NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ma_nv_phu_trach] [int] NULL,
    [ma_nv_hoan_tat] [int] NULL,
    [luc_hoan_tat] [datetime2](0) NULL,
    [ghi_chu] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,


    CONSTRAINT [PK_VAN_HANH_PHONG] PRIMARY KEY CLUSTERED (	[ma_phieu_vh] ASC),
    CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_ban_giao] CHECK  (([ma_chang] IS NOT NULL AND [lan_ban_giao] IS NOT NULL AND [lan_ban_giao]>(0) AND [luc_ban_giao] IS NOT NULL AND ([ma_phong_dich] IS NOT NULL AND ([ma_phong] IS NULL OR [ma_phong_dich]<>[ma_phong]) AND [ma_chang_dich] IS NOT NULL AND [ngay_doi_lich] IS NOT NULL OR [ma_phong_dich] IS NULL AND [ma_chang_dich] IS NULL AND [ngay_doi_lich] IS NULL) OR [ma_chang] IS NULL AND [ma_chang_dich] IS NULL AND [ma_phong_dich] IS NULL AND [lan_ban_giao] IS NULL AND [luc_ban_giao] IS NULL AND [ngay_doi_lich] IS NULL)),
    CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_bao_tri] CHECK  (([ma_chang] IS NULL AND [ma_phieu_ban_giao] IS NULL AND [tu_ngay] IS NOT NULL AND [den_ngay] IS NOT NULL AND [tu_ngay]<[den_ngay] AND [ghi_chu] IS NOT NULL AND len([ghi_chu])>(0) AND [loai_chan] IS NOT NULL AND [trang_thai] IS NOT NULL AND ([loai_chan]='THONG_THUONG' OR [loai_chan]='KHAN_CAP' AND [ma_su_co] IS NOT NULL) AND ([trang_thai]='CHAN_LICH' AND [luc_hoan_tat] IS NULL OR ([trang_thai]='DA_HUY' OR [trang_thai]='DA_KET_THUC') AND [luc_hoan_tat] IS NOT NULL) OR ([ma_chang] IS NOT NULL OR [ma_phieu_ban_giao] IS NOT NULL) AND [tu_ngay] IS NULL AND [den_ngay] IS NULL AND [loai_chan] IS NULL)),
    CONSTRAINT [CK_VAN_HANH_PHONG_du_lieu_don] CHECK  (([ma_phieu_ban_giao] IS NOT NULL AND [ma_phieu_ban_giao]<>[ma_phieu_vh] AND [ma_phong] IS NULL AND [ma_su_co] IS NULL AND [trang_thai] IS NOT NULL AND ([trang_thai]='DA_DON' AND [luc_hoan_tat] IS NOT NULL OR ([trang_thai]='DANG_DON' OR [trang_thai]='CHO_DON') AND [luc_hoan_tat] IS NULL) OR [ma_phieu_ban_giao] IS NULL AND [ma_nv_phu_trach] IS NULL)),
    CONSTRAINT [CK_VAN_HANH_PHONG_hoan_tat] CHECK  (([ma_nv_hoan_tat] IS NULL AND [luc_hoan_tat] IS NULL OR [ma_nv_hoan_tat] IS NOT NULL AND [luc_hoan_tat] IS NOT NULL AND [luc_hoan_tat]>=[luc_lap])),
    CONSTRAINT [CK_VAN_HANH_PHONG_loai] CHECK  (([ma_chang] IS NULL OR [ma_phieu_ban_giao] IS NULL)),
    CONSTRAINT [CK_VAN_HANH_PHONG_nguon_phong] CHECK  (([ma_phieu_ban_giao] IS NOT NULL AND [ma_phong] IS NULL AND [ma_su_co] IS NULL OR [ma_phieu_ban_giao] IS NULL AND ([ma_phong] IS NOT NULL AND [ma_su_co] IS NULL OR [ma_phong] IS NULL AND [ma_su_co] IS NOT NULL))),
    CONSTRAINT [CK_VAN_HANH_PHONG_trang_thai_ban_giao] CHECK  (([ma_chang] IS NULL OR [trang_thai] IS NULL AND [luc_hoan_tat] IS NULL)),
    CONSTRAINT [FK_VAN_HANH_PHONG_BAN_GIAO] FOREIGN KEY([ma_phieu_ban_giao]) REFERENCES [dbo].[VAN_HANH_PHONG] ([ma_phieu_vh]),
    CONSTRAINT [FK_VAN_HANH_PHONG_CHANG] FOREIGN KEY([ma_chang]) REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang]),
    CONSTRAINT [FK_VAN_HANH_PHONG_CHANG_DICH] FOREIGN KEY([ma_chang_dich]) REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang]),
    CONSTRAINT [FK_VAN_HANH_PHONG_NV_HOAN_TAT] FOREIGN KEY([ma_nv_hoan_tat]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_VAN_HANH_PHONG_NV_LAP] FOREIGN KEY([ma_nv_lap]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_VAN_HANH_PHONG_NV_PHU_TRACH] FOREIGN KEY([ma_nv_phu_trach]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_VAN_HANH_PHONG_PHONG] FOREIGN KEY([ma_phong]) REFERENCES [dbo].[PHONG] ([ma_phong]),
    CONSTRAINT [FK_VAN_HANH_PHONG_PHONG_DICH] FOREIGN KEY([ma_phong_dich]) REFERENCES [dbo].[PHONG] ([ma_phong]),
    CONSTRAINT [FK_VAN_HANH_PHONG_SU_CO] FOREIGN KEY([ma_su_co]) REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
);


-- TV3 · Vận hành khách sạn | VAT_TU
-- TV3 | VAT_TU | Tạo bảng VAT_TU và các ràng buộc khai báo tại bảng. [B-VAT_TU]
CREATE TABLE [dbo].[VAT_TU] (
    [ma_vat_tu] [int] IDENTITY(1,1) NOT NULL,
    [ten_vat_tu] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [don_vi_tinh] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [co_tinh_phi] [bit] NOT NULL,
    [gia_ban_hien_hanh] [decimal](19, 0) NULL,
    [so_luong_ton] [decimal](12, 3) NOT NULL CONSTRAINT [DF_VAT_TU_so_luong_ton]  DEFAULT ((0)),
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_VAT_TU] PRIMARY KEY CLUSTERED (	[ma_vat_tu] ASC),
    CONSTRAINT [CK_VAT_TU_gia] CHECK  (([gia_ban_hien_hanh] IS NULL OR [gia_ban_hien_hanh]>=(0))),
    CONSTRAINT [CK_VAT_TU_gia_khi_tinh_phi] CHECK  (([co_tinh_phi]=(0) OR [gia_ban_hien_hanh] IS NOT NULL)),
    CONSTRAINT [CK_VAT_TU_so_luong_ton] CHECK  (([so_luong_ton]>=(0)))
);


-- TV3 · Vận hành khách sạn | CHI_TIET_CHUNG_TU_KHO
-- TV3 | CHI_TIET_CHUNG_TU_KHO | Tạo bảng CHI_TIET_CHUNG_TU_KHO và các ràng buộc khai báo tại bảng. [B-CHI_TIET_CHUNG_TU_KHO]
CREATE TABLE [dbo].[CHI_TIET_CHUNG_TU_KHO] (
    [ma_dong_kho] [int] IDENTITY(1,1) NOT NULL,
    [ma_chung_tu] [int] NOT NULL,
    [ma_vat_tu] [int] NOT NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    CONSTRAINT [PK_CHI_TIET_CHUNG_TU_KHO] PRIMARY KEY CLUSTERED (	[ma_dong_kho] ASC),
    CONSTRAINT [CK_CHI_TIET_CHUNG_TU_KHO_so_luong] CHECK  (([so_luong]>(0))),
    CONSTRAINT [FK_CHI_TIET_CHUNG_TU_KHO_CHUNG_TU] FOREIGN KEY([ma_chung_tu]) REFERENCES [dbo].[CHUNG_TU_KHO] ([ma_chung_tu]),
    CONSTRAINT [FK_CHI_TIET_CHUNG_TU_KHO_VAT_TU] FOREIGN KEY([ma_vat_tu]) REFERENCES [dbo].[VAT_TU] ([ma_vat_tu])
);


-- TV3 · Vận hành khách sạn | PHAT_SINH_CHANG
-- TV3 | PHAT_SINH_CHANG | Tạo bảng PHAT_SINH_CHANG và các ràng buộc khai báo tại bảng. [B-PHAT_SINH_CHANG]
CREATE TABLE [dbo].[PHAT_SINH_CHANG] (
    [ma_phat_sinh] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
    [ma_dich_vu] [int] NULL,
    [ma_dong_kho] [int] NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    [don_gia_ap_dung] [decimal](19, 0) NOT NULL,
    [thuoc_goi] [bit] NOT NULL,
    [tinh_phi] [bit] NOT NULL,
    [thoi_diem_su_dung] [datetime2](0) NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_xac_nhan] [datetime2](0) NULL,
    CONSTRAINT [PK_PHAT_SINH_CHANG] PRIMARY KEY CLUSTERED (	[ma_phat_sinh] ASC),
    CONSTRAINT [CK_PHAT_SINH_CHANG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia_ap_dung]>=(0))),
    CONSTRAINT [CK_PHAT_SINH_CHANG_nguon] CHECK  (([ma_dich_vu] IS NOT NULL AND [ma_dong_kho] IS NULL OR [ma_dich_vu] IS NULL AND [ma_dong_kho] IS NOT NULL)),
    CONSTRAINT [CK_PHAT_SINH_CHANG_quyen_loi_goi] CHECK  (([thuoc_goi]=(0) OR [ma_dich_vu] IS NOT NULL AND [tinh_phi]=(0))),
    CONSTRAINT [CK_PHAT_SINH_CHANG_xac_nhan] CHECK  ((([trang_thai]<>'DA_XAC_NHAN' OR [luc_xac_nhan] IS NOT NULL) AND ([luc_xac_nhan] IS NULL OR [luc_xac_nhan]>=[thoi_diem_su_dung]))),
    CONSTRAINT [FK_PHAT_SINH_CHANG_CHANG] FOREIGN KEY([ma_chang]) REFERENCES [dbo].[CHANG_LUU_TRU] ([ma_chang]),
    CONSTRAINT [FK_PHAT_SINH_CHANG_DICH_VU] FOREIGN KEY([ma_dich_vu]) REFERENCES [dbo].[DICH_VU] ([ma_dich_vu]),
    CONSTRAINT [FK_PHAT_SINH_CHANG_DONG_KHO] FOREIGN KEY([ma_dong_kho]) REFERENCES [dbo].[CHI_TIET_CHUNG_TU_KHO] ([ma_dong_kho]),
    CONSTRAINT [FK_PHAT_SINH_CHANG_NHAN_VIEN] FOREIGN KEY([ma_nv_ghi_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV2 · Lễ tân | XAC_NHAN_DON
-- TV2 | XAC_NHAN_DON | Tạo bảng XAC_NHAN_DON và các ràng buộc khai báo tại bảng. [B-XAC_NHAN_DON]
CREATE TABLE [dbo].[XAC_NHAN_DON] (
    [ma_xac_nhan] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [lan_xac_nhan] [int] NOT NULL,
    [ma_giu] [int] NULL,
    [ma_phuong_an] [int] NULL,
    [luc_xac_nhan] [datetime2](0) NOT NULL,
    [ma_nv_xac_nhan] [int] NOT NULL,
    [gio_check_in_thong_bao] [datetime2](0) NOT NULL,
    [ma_goi] [int] NULL,
    [don_gia_dem_chot] [decimal](19, 0) NULL,
    [tong_gia_chot] [decimal](19, 0) NOT NULL,
    [muc_coc_chot] [decimal](19, 0) NOT NULL,
    CONSTRAINT [PK_XAC_NHAN_DON] PRIMARY KEY CLUSTERED (	[ma_xac_nhan] ASC),
    CONSTRAINT [UQ_XAC_NHAN_DON_don_lan] UNIQUE NONCLUSTERED (	[ma_don] ASC,
    [lan_xac_nhan] ASC),
    CONSTRAINT [CK_XAC_NHAN_DON_don_gia_dem] CHECK  (([don_gia_dem_chot] IS NULL OR [don_gia_dem_chot]>=(0))),
    CONSTRAINT [CK_XAC_NHAN_DON_nguon] CHECK  (([lan_xac_nhan]=(1) AND [ma_giu] IS NOT NULL AND [ma_phuong_an] IS NULL OR [lan_xac_nhan]>(1) AND [ma_giu] IS NULL AND [ma_phuong_an] IS NOT NULL)),
    CONSTRAINT [CK_XAC_NHAN_DON_tien_coc] CHECK  (([muc_coc_chot]>=(0) AND [muc_coc_chot]<=[tong_gia_chot])),
    CONSTRAINT [FK_XAC_NHAN_DON_DON] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_XAC_NHAN_DON_GOI] FOREIGN KEY([ma_goi]) REFERENCES [dbo].[GOI_LUU_TRU] ([ma_goi]),
    CONSTRAINT [FK_XAC_NHAN_DON_NHAN_VIEN] FOREIGN KEY([ma_nv_xac_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV4 · Thu ngân | CHI_TIET_HOA_DON_PHONG
-- TV4 | CHI_TIET_HOA_DON_PHONG | Tạo bảng CHI_TIET_HOA_DON_PHONG và các ràng buộc khai báo tại bảng. [B-CHI_TIET_HOA_DON_PHONG]
CREATE TABLE [dbo].[CHI_TIET_HOA_DON_PHONG] (
    [ma_dong_hd] [int] IDENTITY(1,1) NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    [dien_giai] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    [don_gia] [decimal](19, 0) NOT NULL,
    [ma_phat_sinh] [int] NULL,
    [ma_xac_nhan_goi] [int] NULL,

    CONSTRAINT [PK_CHI_TIET_HOA_DON_PHONG] PRIMARY KEY CLUSTERED (	[ma_dong_hd] ASC),
    CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia]>=(0))),
    CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_nguon] CHECK  (([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL AND [so_luong]=floor([so_luong]) OR [ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NOT NULL AND [so_luong]=(1) OR [ma_phat_sinh] IS NOT NULL AND [ma_xac_nhan_goi] IS NULL)),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_HOA_DON] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH] FOREIGN KEY([ma_phat_sinh]) REFERENCES [dbo].[PHAT_SINH_CHANG] ([ma_phat_sinh]),
    CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI] FOREIGN KEY([ma_xac_nhan_goi]) REFERENCES [dbo].[XAC_NHAN_DON] ([ma_xac_nhan])
);


-- TV4 · Thu ngân | XU_LY_COC
-- TV4 | XU_LY_COC | Tạo bảng XU_LY_COC và các ràng buộc khai báo tại bảng. [B-XU_LY_COC]
CREATE TABLE [dbo].[XU_LY_COC] (
    [ma_xu_ly_coc] [int] IDENTITY(1,1) NOT NULL,
    [ma_coc] [int] NOT NULL,
    [ma_giao_dich_xu_ly] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [loai_xu_ly] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_tien] [decimal](19, 0) NOT NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_xu_ly] [datetime2](0) NOT NULL,
    [ma_nv_xu_ly] [int] NOT NULL,
    [ma_xac_nhan] [int] NULL,
    [ma_hoa_don_phong] [int] NULL,
    CONSTRAINT [PK_XU_LY_COC] PRIMARY KEY CLUSTERED (	[ma_xu_ly_coc] ASC),
    CONSTRAINT [UQ_XU_LY_COC_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_xu_ly] ASC),
    CONSTRAINT [CK_XU_LY_COC_giao_dich] CHECK  ((len([ma_giao_dich_xu_ly])>(0))),
    CONSTRAINT [CK_XU_LY_COC_hoa_don] CHECK  (([loai_xu_ly]='CAN_TRU' AND [ma_hoa_don_phong] IS NOT NULL OR ([loai_xu_ly]='GIU_LAI' OR [loai_xu_ly]='HOAN') AND [ma_hoa_don_phong] IS NULL)),
    CONSTRAINT [CK_XU_LY_COC_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [CK_XU_LY_COC_so_tien] CHECK  (([so_tien]>(0))),
    CONSTRAINT [FK_XU_LY_COC_CHI_TIET_HOA_DON_TONG] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[CHI_TIET_HOA_DON_TONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_XU_LY_COC_KHOAN_COC] FOREIGN KEY([ma_coc]) REFERENCES [dbo].[KHOAN_COC] ([ma_coc]),
    CONSTRAINT [FK_XU_LY_COC_NV_XU_LY] FOREIGN KEY([ma_nv_xu_ly]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_XU_LY_COC_XAC_NHAN] FOREIGN KEY([ma_xac_nhan]) REFERENCES [dbo].[XAC_NHAN_DON] ([ma_xac_nhan])
);


-- TV5 · Quản lý | XU_LY_SU_CO
-- TV5 | XU_LY_SU_CO | Tạo bảng XU_LY_SU_CO và các ràng buộc khai báo tại bảng. [B-XU_LY_SU_CO]
CREATE TABLE [dbo].[XU_LY_SU_CO] (
    [ma_xu_ly_su_co] [int] IDENTITY(1,1) NOT NULL,
    [ma_su_co] [int] NULL,
    [ma_phuong_an] [int] NULL,
    [ma_nv_quyet_dinh] [int] NOT NULL,
    [luc_quyet_dinh] [datetime2](0) NOT NULL,
    [noi_dung_xu_ly] [nvarchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,

    CONSTRAINT [PK_XU_LY_SU_CO] PRIMARY KEY CLUSTERED (	[ma_xu_ly_su_co] ASC),
    CONSTRAINT [CK_XU_LY_SU_CO_nguon_su_co] CHECK  (([ma_su_co] IS NOT NULL AND [ma_phuong_an] IS NULL OR [ma_su_co] IS NULL AND [ma_phuong_an] IS NOT NULL)),
    CONSTRAINT [CK_XU_LY_SU_CO_noi_dung] CHECK  ((len([noi_dung_xu_ly])>(0))),
    CONSTRAINT [FK_XU_LY_SU_CO_NV_QUYET_DINH] FOREIGN KEY([ma_nv_quyet_dinh]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_XU_LY_SU_CO_SU_CO] FOREIGN KEY([ma_su_co]) REFERENCES [dbo].[SU_CO_PHONG] ([ma_su_co])
);


-- TV5 · Quản lý | BOI_THUONG_SU_CO
-- TV5 | BOI_THUONG_SU_CO | Tạo bảng BOI_THUONG_SU_CO và các ràng buộc khai báo tại bảng. [B-BOI_THUONG_SU_CO]
CREATE TABLE [dbo].[BOI_THUONG_SU_CO] (
    [ma_boi_thuong] [int] IDENTITY(1,1) NOT NULL,
    [ma_xu_ly_su_co] [int] NULL,
    [ma_phan_hoi] [int] NULL,
    [ma_don_truc_tiep] [int] NULL,
    [loai_ho_tro] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [gia_tri] [decimal](19, 0) NOT NULL,
    [ma_voucher] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BOI_THUONG_SU_CO_trang_thai]  DEFAULT ('CHO_DUYET'),
    [ma_nv_duyet] [int] NULL,
    [luc_duyet] [datetime2](0) NULL,
    CONSTRAINT [PK_BOI_THUONG_SU_CO] PRIMARY KEY CLUSTERED (	[ma_boi_thuong] ASC),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_duyet] CHECK  (([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [luc_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [luc_duyet] IS NOT NULL)),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_gia_tri] CHECK  (([gia_tri]>(0))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_loai] CHECK  (([loai_ho_tro]='BOI_THUONG' AND [ma_voucher] IS NULL OR [loai_ho_tro]='VOUCHER' AND ([ma_voucher] IS NULL OR len([ma_voucher])>(0)) AND ([trang_thai]<>'DA_DUYET' OR [ma_voucher] IS NOT NULL))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_nguon] CHECK  (([ma_xu_ly_su_co] IS NOT NULL OR [ma_phan_hoi] IS NOT NULL)),
    CONSTRAINT [FK_BOI_THUONG_SU_CO_DON] FOREIGN KEY([ma_don_truc_tiep]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don]),
    CONSTRAINT [FK_BOI_THUONG_SU_CO_NV_DUYET] FOREIGN KEY([ma_nv_duyet]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_BOI_THUONG_SU_CO_PHAN_HOI] FOREIGN KEY([ma_phan_hoi]) REFERENCES [dbo].[PHAN_HOI] ([ma_phan_hoi]),
    CONSTRAINT [FK_BOI_THUONG_SU_CO_XU_LY] FOREIGN KEY([ma_xu_ly_su_co]) REFERENCES [dbo].[XU_LY_SU_CO] ([ma_xu_ly_su_co])
);


-- TV4 · Thu ngân | DIEU_CHINH_HOA_DON
-- TV4 | DIEU_CHINH_HOA_DON | Tạo bảng DIEU_CHINH_HOA_DON và các ràng buộc khai báo tại bảng. [B-DIEU_CHINH_HOA_DON]
CREATE TABLE [dbo].[DIEU_CHINH_HOA_DON] (
    [ma_dieu_chinh] [int] IDENTITY(1,1) NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    [so_tien_dieu_chinh] [decimal](19, 0) NOT NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [thoi_diem_ghi_nhan] [datetime2](0) NOT NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_DIEU_CHINH_HOA_DON_trang_thai]  DEFAULT ('CHO_DUYET'),
    [ma_nv_duyet] [int] NULL,
    [thoi_diem_duyet] [datetime2](0) NULL,
    [ma_boi_thuong] [int] NULL,
    CONSTRAINT [PK_DIEU_CHINH_HOA_DON] PRIMARY KEY CLUSTERED (	[ma_dieu_chinh] ASC),
    CONSTRAINT [CK_DIEU_CHINH_HOA_DON_duyet] CHECK  (([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [thoi_diem_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [thoi_diem_duyet] IS NOT NULL AND [thoi_diem_duyet]>=[thoi_diem_ghi_nhan])),
    CONSTRAINT [CK_DIEU_CHINH_HOA_DON_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [CK_DIEU_CHINH_HOA_DON_so_tien] CHECK  (([so_tien_dieu_chinh]<>(0))),
    CONSTRAINT [FK_DIEU_CHINH_HOA_DON_BOI_THUONG] FOREIGN KEY([ma_boi_thuong]) REFERENCES [dbo].[BOI_THUONG_SU_CO] ([ma_boi_thuong]),
    CONSTRAINT [FK_DIEU_CHINH_HOA_DON_HOA_DON] FOREIGN KEY([ma_hoa_don_phong]) REFERENCES [dbo].[HOA_DON_PHONG] ([ma_hoa_don_phong]),
    CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_DUYET] FOREIGN KEY([ma_nv_duyet]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien]),
    CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN] FOREIGN KEY([ma_nv_ghi_nhan]) REFERENCES [dbo].[NHAN_VIEN] ([ma_nhan_vien])
);


-- TV1 · Khách hàng | YEU_CAU_THAY_DOI
-- TV1 | YEU_CAU_THAY_DOI | Tạo bảng YEU_CAU_THAY_DOI và các ràng buộc khai báo tại bảng. [B-YEU_CAU_THAY_DOI]
CREATE TABLE [dbo].[YEU_CAU_THAY_DOI] (
    [ma_yeu_cau_doi] [int] IDENTITY(1,1) NOT NULL,
    [ma_don] [int] NOT NULL,
    [loai_yeu_cau] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta_nhu_cau] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai_yc] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_YEU_CAU_THAY_DOI_trang_thai]  DEFAULT ('CHO_XU_LY'),
    [thoi_diem_tao] [datetime2](0) NOT NULL,
    CONSTRAINT [PK_YEU_CAU_THAY_DOI] PRIMARY KEY CLUSTERED (	[ma_yeu_cau_doi] ASC),
    CONSTRAINT [CK_YEU_CAU_THAY_DOI_loai] CHECK  (([loai_yeu_cau]='DOI_NHIEU_THONG_TIN' OR [loai_yeu_cau]='DOI_PHONG' OR [loai_yeu_cau]='DOI_HANG' OR [loai_yeu_cau]='DOI_NGAY')),
    CONSTRAINT [CK_YEU_CAU_THAY_DOI_trang_thai] CHECK  (([trang_thai_yc]='DA_HUY' OR [trang_thai_yc]='TU_CHOI' OR [trang_thai_yc]='DA_HOAN_TAT' OR [trang_thai_yc]='DA_CO_PHUONG_AN' OR [trang_thai_yc]='CHO_XU_LY')),
    CONSTRAINT [FK_YEU_CAU_THAY_DOI_DON_DAT_PHONG] FOREIGN KEY([ma_don]) REFERENCES [dbo].[DON_DAT_PHONG] ([ma_don])
);

    IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
        THROW 52411, N'File 001 chưa tạo đủ 39 bảng dbo.', 1;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- HotelBooking | Phần 2: Chỉ mục và FK cần chỉ mục đích.
-- Chạy sau 001_tao_bang_theo_tv.sql trong cùng DB.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
   OR OBJECT_ID(N'dbo.LUOT_LUU_TRU', 'U') IS NULL
   OR OBJECT_ID(N'dbo.DIEU_CHINH_HOA_DON', 'U') IS NULL
   OR COL_LENGTH(N'dbo.DON_DAT_PHONG', N'mien_coc_ap_dung') IS NULL
    THROW 52412, N'File 002 cần 39 bảng đúng mốc 021. Chạy file 001 trên DB rỗng, rồi chạy 002 trong cùng DB.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

-- Chỉ mục riêng (gồm cả chỉ mục lọc).
-- TV5 | UX_BOI_THUONG_SU_CO_ma_voucher | Bảo đảm duy nhất cho khóa UX_BOI_THUONG_SU_CO_ma_voucher của bảng BOI_THUONG_SU_CO theo điều kiện bên dưới. [I-UX_BOI_THUONG_SU_CO_ma_voucher]
CREATE UNIQUE NONCLUSTERED INDEX [UX_BOI_THUONG_SU_CO_ma_voucher] ON [dbo].[BOI_THUONG_SU_CO]
(
	[ma_voucher] ASC
)
WHERE ([ma_voucher] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_CHANG_LUU_TRU_don_dang_su_dung | Bảo đảm duy nhất cho khóa UX_CHANG_LUU_TRU_don_dang_su_dung của bảng CHANG_LUU_TRU theo điều kiện bên dưới. [I-UX_CHANG_LUU_TRU_don_dang_su_dung]
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHANG_LUU_TRU_don_dang_su_dung] ON [dbo].[CHANG_LUU_TRU]
(
	[ma_don] ASC
)
WHERE (gio_ra_thuc_te IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV4 | UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh | Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới. [I-UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh]
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_phat_sinh] ASC
)
WHERE ([ma_phat_sinh] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV4 | UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi | Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới. [I-UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi]
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_xac_nhan_goi] ASC
)
WHERE ([ma_xac_nhan_goi] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV4 | UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem | Bảo đảm duy nhất cho khóa UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem của bảng CHI_TIET_HOA_DON_PHONG theo điều kiện bên dưới. [I-UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem]
CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_hoa_don_phong] ASC
)
WHERE ([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV1 | UX_KHACH_HANG_email | Bảo đảm duy nhất cho khóa UX_KHACH_HANG_email của bảng KHACH_HANG theo điều kiện bên dưới. [I-UX_KHACH_HANG_email]
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_email] ON [dbo].[KHACH_HANG]
(
	[email] ASC
)
WHERE ([email] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV1 | UX_KHACH_HANG_so_giay_to | Bảo đảm duy nhất cho khóa UX_KHACH_HANG_so_giay_to của bảng KHACH_HANG theo điều kiện bên dưới. [I-UX_KHACH_HANG_so_giay_to]
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_so_giay_to] ON [dbo].[KHACH_HANG]
(
	[so_giay_to] ASC
)
WHERE ([so_giay_to] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV1 | UX_KHACH_HANG_sql_login | Bảo đảm duy nhất cho khóa UX_KHACH_HANG_sql_login của bảng KHACH_HANG theo điều kiện bên dưới. [I-UX_KHACH_HANG_sql_login]
CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_sql_login] ON [dbo].[KHACH_HANG]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_LUOT_GIU_PHONG_don_giu | Bảo đảm duy nhất cho khóa UX_LUOT_GIU_PHONG_don_giu của bảng LUOT_GIU_PHONG theo điều kiện bên dưới. [I-UX_LUOT_GIU_PHONG_don_giu]
CREATE UNIQUE NONCLUSTERED INDEX [UX_LUOT_GIU_PHONG_don_giu] ON [dbo].[LUOT_GIU_PHONG]
(
	[ma_don] ASC,
	[ma_giu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_LUOT_GIU_PHONG_don_xac_nhan | Bảo đảm duy nhất cho khóa UX_LUOT_GIU_PHONG_don_xac_nhan của bảng LUOT_GIU_PHONG theo điều kiện bên dưới. [I-UX_LUOT_GIU_PHONG_don_xac_nhan]
CREATE UNIQUE NONCLUSTERED INDEX [UX_LUOT_GIU_PHONG_don_xac_nhan] ON [dbo].[LUOT_GIU_PHONG]
(
	[ma_don] ASC
)
WHERE ([ly_do_ket_thuc]='XAC_NHAN_DAT')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV5 | UX_NHAN_VIEN_sql_login | Bảo đảm duy nhất cho khóa UX_NHAN_VIEN_sql_login của bảng NHAN_VIEN theo điều kiện bên dưới. [I-UX_NHAN_VIEN_sql_login]
CREATE UNIQUE NONCLUSTERED INDEX [UX_NHAN_VIEN_sql_login] ON [dbo].[NHAN_VIEN]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV3 | UX_PHAT_SINH_CHANG_ma_dong_kho | Bảo đảm duy nhất cho khóa UX_PHAT_SINH_CHANG_ma_dong_kho của bảng PHAT_SINH_CHANG theo điều kiện bên dưới. [I-UX_PHAT_SINH_CHANG_ma_dong_kho]
CREATE UNIQUE NONCLUSTERED INDEX [UX_PHAT_SINH_CHANG_ma_dong_kho] ON [dbo].[PHAT_SINH_CHANG]
(
	[ma_dong_kho] ASC
)
WHERE ([ma_dong_kho] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);





-- TV2 | IX_VD_PhuongAn_YeuCau | Tra các phương án của một yêu cầu để kiểm khóa nguồn. [I-IX_VD_PhuongAn_YeuCau]
CREATE INDEX IX_VD_PhuongAn_YeuCau ON dbo.PHUONG_AN_DOI_PHONG(ma_yeu_cau_doi) WHERE ma_yeu_cau_doi IS NOT NULL;






-- TV3 | UX_VAN_HANH_PHONG_chang_lan_ban_giao | Bảo đảm duy nhất cho khóa UX_VAN_HANH_PHONG_chang_lan_ban_giao của bảng VAN_HANH_PHONG theo điều kiện bên dưới. [I-UX_VAN_HANH_PHONG_chang_lan_ban_giao]
CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_chang_lan_ban_giao] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_chang] ASC,
	[lan_ban_giao] ASC
)
WHERE ([ma_chang] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV3 | UX_VAN_HANH_PHONG_phieu_don | Bảo đảm duy nhất cho khóa UX_VAN_HANH_PHONG_phieu_don của bảng VAN_HANH_PHONG theo điều kiện bên dưới. [I-UX_VAN_HANH_PHONG_phieu_don]
CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_phieu_don] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_phieu_ban_giao] ASC
)
WHERE ([ma_phieu_ban_giao] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_XAC_NHAN_DON_ma_giu | Bảo đảm duy nhất cho khóa UX_XAC_NHAN_DON_ma_giu của bảng XAC_NHAN_DON theo điều kiện bên dưới. [I-UX_XAC_NHAN_DON_ma_giu]
CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_giu] ON [dbo].[XAC_NHAN_DON]
(
	[ma_giu] ASC
)
WHERE ([ma_giu] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);


-- TV2 | UX_XAC_NHAN_DON_ma_phuong_an | Bảo đảm duy nhất cho khóa UX_XAC_NHAN_DON_ma_phuong_an của bảng XAC_NHAN_DON theo điều kiện bên dưới. [I-UX_XAC_NHAN_DON_ma_phuong_an]
CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_phuong_an] ON [dbo].[XAC_NHAN_DON]
(
	[ma_phuong_an] ASC
)
WHERE ([ma_phuong_an] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);









-- Các khóa ngoại này cần chỉ mục UNIQUE đích ở phần trên.
-- TV2 | FK_PHUONG_AN_DOI_PHONG_YEU_CAU | Kiểm liên kết của bảng PHUONG_AN_DOI_PHONG với khóa đích khai báo bên dưới. [FK-FK_PHUONG_AN_DOI_PHONG_YEU_CAU]
ALTER TABLE [dbo].[PHUONG_AN_DOI_PHONG]  WITH CHECK ADD  CONSTRAINT [FK_PHUONG_AN_DOI_PHONG_YEU_CAU] FOREIGN KEY([ma_yeu_cau_doi])
REFERENCES [dbo].[YEU_CAU_THAY_DOI] ([ma_yeu_cau_doi]);


-- TV2 | FK_XAC_NHAN_DON_GIU | Kiểm liên kết của bảng XAC_NHAN_DON với khóa đích khai báo bên dưới. [FK-FK_XAC_NHAN_DON_GIU]
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_GIU] FOREIGN KEY([ma_don], [ma_giu])
REFERENCES [dbo].[LUOT_GIU_PHONG] ([ma_don], [ma_giu]);


-- TV2 | FK_XAC_NHAN_DON_PHUONG_AN | Kiểm liên kết của bảng XAC_NHAN_DON với khóa đích khai báo bên dưới. [FK-FK_XAC_NHAN_DON_PHUONG_AN]
ALTER TABLE [dbo].[XAC_NHAN_DON]  WITH CHECK ADD  CONSTRAINT [FK_XAC_NHAN_DON_PHUONG_AN] FOREIGN KEY([ma_phuong_an])
REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_phuong_an]);


-- TV5 | FK_XU_LY_SU_CO_PHUONG_AN | Kiểm liên kết của bảng XU_LY_SU_CO với khóa đích khai báo bên dưới. [FK-FK_XU_LY_SU_CO_PHUONG_AN]
ALTER TABLE [dbo].[XU_LY_SU_CO]  WITH CHECK ADD  CONSTRAINT [FK_XU_LY_SU_CO_PHUONG_AN] FOREIGN KEY([ma_phuong_an])
REFERENCES [dbo].[PHUONG_AN_DOI_PHONG] ([ma_phuong_an]);

    IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys
                   WHERE parent_object_id = OBJECT_ID(N'dbo.XU_LY_SU_CO')
                     AND name = N'FK_XU_LY_SU_CO_PHUONG_AN'
                     AND is_disabled = 0 AND is_not_trusted = 0)
       OR NOT EXISTS (SELECT 1 FROM sys.indexes
                      WHERE object_id = OBJECT_ID(N'dbo.LUOT_GIU_PHONG')
                        AND name = N'UX_LUOT_GIU_PHONG_don_giu' AND is_disabled = 0)
        THROW 52413, N'File 002 chưa hoàn tất khóa ngoại hoặc chỉ mục nền mốc 021.', 1;
EXEC(N'CREATE VIEW dbo.v3_HOA_DON_PHONG AS SELECT b.*,
(CONVERT([varchar](20),case when [luc_chot] IS NULL then ''NHAP'' else ''DA_CHOT'' end)) AS [trang_thai] FROM dbo.HOA_DON_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_BOI_THUONG_SU_CO AS
SELECT b.*, h.ma_don AS don_phan_hoi, COALESCE(p.ma_don_truc_tiep,y.ma_don) AS don_xu_ly,
 CASE WHEN h.ma_don IS NOT NULL AND h.ma_don<>COALESCE(p.ma_don_truc_tiep,y.ma_don) THEN NULL
      ELSE COALESCE(h.ma_don,p.ma_don_truc_tiep,y.ma_don,b.ma_don_truc_tiep) END AS ma_don
FROM dbo.BOI_THUONG_SU_CO b
LEFT JOIN dbo.PHAN_HOI h ON h.ma_phan_hoi=b.ma_phan_hoi
LEFT JOIN dbo.XU_LY_SU_CO x ON x.ma_xu_ly_su_co=b.ma_xu_ly_su_co
LEFT JOIN dbo.PHUONG_AN_DOI_PHONG p ON p.ma_phuong_an=x.ma_phuong_an
LEFT JOIN dbo.YEU_CAU_THAY_DOI y ON y.ma_yeu_cau_doi=p.ma_yeu_cau_doi;');
EXEC(N'CREATE VIEW dbo.v3_CHANG_LUU_TRU AS SELECT b.*,
CONVERT(varchar(20),CASE WHEN gio_ra_thuc_te IS NULL THEN ''DANG_SU_DUNG'' ELSE ''DA_KET_THUC'' END) AS [trang_thai] FROM dbo.CHANG_LUU_TRU AS b;');
EXEC(N'CREATE VIEW dbo.v3_PHUONG_AN_DOI_PHONG AS SELECT b.*,
(CONVERT([varchar](12),case when [ma_goi_de_xuat] IS NULL then ''THEO_DEM'' else ''THEO_GOI'' end)) AS [hinh_thuc_tinh_gia],
(CONVERT([decimal](19,0),case when [ma_goi_de_xuat] IS NULL then datediff(day,[tu_ngay_de_xuat],[den_ngay_de_xuat])*[don_gia_dem_de_xuat] else [gia_goi_de_xuat] end)) AS [tong_gia_de_xuat] FROM dbo.PHUONG_AN_DOI_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_DON_DAT_PHONG AS SELECT b.*,
(case when [loai_ky_ap_dung]=''THUONG'' then (48)  end) AS [moc_hoan_du_gio],
(case when [loai_ky_ap_dung]=''THUONG'' then (24)  end) AS [moc_hoan_mot_phan_gio],
(CONVERT([decimal](5,2),case [loai_ky_ap_dung] when ''THUONG'' then (100) when ''LE'' then (0)  end)) AS [ty_le_hoan_tu_moc_du],
(CONVERT([decimal](5,2),case [loai_ky_ap_dung] when ''THUONG'' then (50) when ''LE'' then (0)  end)) AS [ty_le_hoan_tu_moc_mot_phan],
(CONVERT([decimal](5,2),case when [loai_ky_ap_dung] IS NOT NULL then (0)  end)) AS [ty_le_hoan_duoi_moc],
(CONVERT([decimal](5,2),case when [loai_ky_ap_dung] IS NOT NULL then (100)  end)) AS [ty_le_hoan_loi_khach_san],
(CONVERT([decimal](5,2),case when [loai_ky_ap_dung]=''LE'' then (100) when [loai_ky_ap_dung]=''THUONG'' AND [mien_coc_ap_dung]=(1) then (0) when [loai_ky_ap_dung]=''THUONG'' AND [mien_coc_ap_dung]=(0) then (30)  end)) AS [ty_le_coc_ap_dung] FROM dbo.DON_DAT_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_LUOT_GIU_PHONG AS SELECT b.*,
(dateadd(minute,(30),[luc_giu])) AS [luc_het_han],
(CONVERT([varchar](12),case when [ma_goi] IS NULL then ''THEO_DEM'' else ''THEO_GOI'' end)) AS [hinh_thuc_tinh_gia],
(CONVERT([decimal](19,0),case when [ma_goi] IS NULL then datediff(day,[ngay_den_giu],[ngay_di_giu])*[don_gia_dem_da_bao] else [gia_goi_da_bao] end)) AS [tong_gia_da_bao],
CASE WHEN ly_do_ket_thuc=''HET_HAN_GIU'' THEN DATEADD(minute,30,luc_giu) ELSE gio_dong_som END AS luc_ket_thuc FROM dbo.LUOT_GIU_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_PHAN_HOI AS SELECT b.*,
CONVERT(varchar(20),CASE WHEN luc_ket_thuc IS NOT NULL THEN ''DA_XU_LY'' WHEN luc_tiep_nhan IS NOT NULL THEN ''DANG_XU_LY'' ELSE ''MOI_GUI'' END) AS [trang_thai] FROM dbo.PHAN_HOI AS b;');
EXEC(N'CREATE VIEW dbo.v3_CHI_TIET_HOA_DON_PHONG AS SELECT b.*,
(CONVERT([varchar](20),case when [ma_xac_nhan_goi] IS NOT NULL then ''TIEN_GOI'' when [ma_phat_sinh] IS NOT NULL then ''PHI_PHAT_SINH'' else ''TIEN_PHONG_DEM'' end)) AS [loai_dong] FROM dbo.CHI_TIET_HOA_DON_PHONG AS b;');
EXEC(N'CREATE VIEW dbo.v3_VAN_HANH_PHONG AS SELECT b.*,
(CONVERT([varchar](12),case when [ma_chang] IS NOT NULL then ''BAN_GIAO'' when [ma_phieu_ban_giao] IS NOT NULL then ''DON'' else ''BT'' end)) AS [loai_phieu],
(CONVERT([varchar](16),case when [ma_chang] IS NOT NULL then case when [ma_phong_dich] IS NOT NULL then ''CHUYEN_PHONG'' else ''TRA_PHONG'' end  end)) AS [loai_ban_giao] FROM dbo.VAN_HANH_PHONG AS b;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_BoiThuong ON dbo.BOI_THUONG_SU_CO AFTER INSERT,UPDATE AS
IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.v3_BOI_THUONG_SU_CO v WITH(UPDLOCK,HOLDLOCK) ON v.ma_boi_thuong=i.ma_boi_thuong
 LEFT JOIN dbo.PHAN_HOI h WITH(UPDLOCK,HOLDLOCK) ON h.ma_phan_hoi=i.ma_phan_hoi
 LEFT JOIN dbo.DON_DAT_PHONG d WITH(UPDLOCK,HOLDLOCK) ON d.ma_don=v.ma_don
 WHERE h.ma_luot<>d.ma_luot OR v.ma_don IS NULL OR (i.ma_don_truc_tiep IS NOT NULL AND (v.don_phan_hoi IS NOT NULL OR v.don_xu_ly IS NOT NULL)))
 THROW 54101,N''Căn cứ khác đơn, thiếu đơn hoặc lưu trùng đơn trực tiếp.'',1;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_XuLy ON dbo.XU_LY_SU_CO AFTER INSERT,UPDATE AS
BEGIN
 IF EXISTS(SELECT 1 FROM inserted i JOIN dbo.PHUONG_AN_DOI_PHONG p WITH(UPDLOCK,HOLDLOCK) ON p.ma_phuong_an=i.ma_phuong_an WHERE p.ma_su_co IS NULL)
 THROW 54102,N''Phương án xử lý phải có sự cố.'',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON i.ma_xu_ly_su_co=d.ma_xu_ly_su_co
 JOIN dbo.BOI_THUONG_SU_CO b WITH(UPDLOCK,HOLDLOCK) ON b.ma_xu_ly_su_co=i.ma_xu_ly_su_co
 WHERE EXISTS(SELECT i.ma_phuong_an,i.ma_su_co EXCEPT SELECT d.ma_phuong_an,d.ma_su_co))
 THROW 54103,N''Giữ nguồn xử lý đã dùng cho bồi thường.'',1;
END;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_PhuongAn ON dbo.PHUONG_AN_DOI_PHONG AFTER UPDATE AS
IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_phuong_an=i.ma_phuong_an
 JOIN dbo.XU_LY_SU_CO x WITH(UPDLOCK,HOLDLOCK) ON x.ma_phuong_an=i.ma_phuong_an
 WHERE i.ma_su_co IS NULL OR (EXISTS(SELECT i.ma_su_co,i.ma_don_truc_tiep,i.ma_yeu_cau_doi EXCEPT SELECT d.ma_su_co,d.ma_don_truc_tiep,d.ma_yeu_cau_doi) AND EXISTS (SELECT 1 FROM dbo.BOI_THUONG_SU_CO b WITH(UPDLOCK,HOLDLOCK) WHERE b.ma_xu_ly_su_co=x.ma_xu_ly_su_co)))
 THROW 54104,N''Giữ căn cứ phương án đã dùng để xử lý sự cố.'',1;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_PhanHoi ON dbo.PHAN_HOI AFTER UPDATE AS
IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_phan_hoi=i.ma_phan_hoi
 JOIN dbo.BOI_THUONG_SU_CO b WITH(UPDLOCK,HOLDLOCK) ON b.ma_phan_hoi=i.ma_phan_hoi
 WHERE EXISTS(SELECT i.ma_don,i.ma_luot EXCEPT SELECT d.ma_don,d.ma_luot))
 THROW 54105,N''Giữ bối cảnh phản hồi đã dùng cho bồi thường.'',1;');
EXEC(N'CREATE TRIGGER dbo.tr_VD_KhoaDonYeuCau ON dbo.YEU_CAU_THAY_DOI AFTER UPDATE AS
IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.ma_yeu_cau_doi=i.ma_yeu_cau_doi
 JOIN dbo.PHUONG_AN_DOI_PHONG p WITH(UPDLOCK,HOLDLOCK) ON p.ma_yeu_cau_doi=i.ma_yeu_cau_doi
 WHERE i.ma_don<>d.ma_don)
 THROW 53804,N''Giữ đơn của yêu cầu đã có phương án.'',1;');
EXEC(N'CREATE TRIGGER dbo.tr_3NF_DonCuaLuot ON dbo.DON_DAT_PHONG AFTER UPDATE AS
BEGIN
 IF NOT UPDATE(ma_luot) RETURN;
 IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON i.ma_don=d.ma_don
 JOIN dbo.v3_BOI_THUONG_SU_CO v WITH(UPDLOCK,HOLDLOCK) ON v.ma_don=i.ma_don
 JOIN dbo.PHAN_HOI h WITH(UPDLOCK,HOLDLOCK) ON h.ma_phan_hoi=v.ma_phan_hoi
 WHERE d.ma_luot<>i.ma_luot AND h.ma_luot<>i.ma_luot)
 THROW 54106,N''Đơn đích phải thuộc lượt đã ghi trong phản hồi.'',1;
END;');
    EXEC sys.sp_addextendedproperty @name=N'VanDap.Schema',@value=N'VD-3NF-2';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
```

## Đặc tả và UC/BR nguyên bản

# Đặc tả đặt phòng khách sạn

## Phạm vi

Nhóm thiết kế CSDL cho một khách sạn trên SQL Server. Một lượt lưu trú nhóm các đơn thuộc cùng một khách hàng trong một kỳ thuê liên tiếp. Các đơn trong cùng lượt có thể trùng ngày. Mỗi đơn dành cho một phòng tại một thời điểm, có lịch đặt, trạng thái và khoản cọc riêng. Khách chọn hạng và khoảng ngày, lễ tân chọn phòng cụ thể cho từng đơn. Nhóm giữ buồng phòng, bảo trì, kho vật tư và dịch vụ phát sinh. CSDL lưu chứng từ nội bộ bằng VND và các khoản thu mô phỏng. Đầu ra hiện tại là đặc tả, mô hình dữ liệu, lược đồ đã chuẩn hóa, từ điển dữ liệu và các script SQL triển khai.

Năm tác nhân **Khách hàng, Lễ tân, Nhân viên khách sạn, Thu ngân, Quản lý** mô tả ai tham gia từng nghiệp vụ và cần đọc hoặc cập nhật dữ liệu nào. Nhân viên khách sạn được phân công theo nhiệm vụ buồng phòng, bảo trì hoặc kho. Quản lý, lễ tân và thu ngân cũng có thể dùng hồ sơ nhân viên chung. Nhóm xác định quyền SQL Server theo thao tác cần được phép thực hiện.

## Luồng nghiệp vụ chính

1. Khách tìm theo hạng, ngày đến và ngày đi rồi gửi yêu cầu. Đơn chờ xếp phòng.
2. Lễ tân chọn phòng còn trống cho toàn bộ kỳ ở và tạo lượt giữ **30 phút**. Đơn chuyển sang chờ khách xác nhận. Khi khách đồng ý, đơn chờ lễ tân xác nhận cuối. Lượt giữ tiếp tục tới khi xác nhận thành công hoặc hết hạn. CSDL kiểm tra lại lịch đặt, giữ tạm và bảo trì tại lúc ghi.
3. Lễ tân xác nhận đặt ngay khi khách đã đồng ý và đủ cọc. Với đơn miễn cọc, lễ tân xác nhận sau khi khách đồng ý. Xác nhận thành công chuyển lượt giữ thành lịch đặt cho cả kỳ và ghi ngày, giờ check-in đã thông báo.
4. Trước ngày đến, khách có thể yêu cầu đổi hoặc hủy theo chính sách cọc. Khi khách đến muộn, lễ tân ghi kết quả liên hệ để quyết định giữ phòng tới giờ đến mới, nhận phòng từ xa hoặc đóng đơn do khách không đến.
5. Lễ tân check-in theo từng đơn, ghi thời điểm và hình thức nhận rồi mở chặng tính tiền cho đơn đó. Nhân viên ghi phí dịch vụ, đồ ăn, thức uống và các vật tư tính phí vào chặng thực tế sử dụng. Khi có sự cố, vận hành ghi nhận, lễ tân đề xuất đổi phòng và lấy xác nhận của khách, quản lý quyết định cách xử lý và duyệt bồi thường.
6. Khi chuyển phòng lúc đang ở, lễ tân giữ nguyên đơn và khoản cọc. Đơn theo đêm chốt chặng và hóa đơn cũ rồi mở chặng và hóa đơn mới trong cùng giao dịch. Đơn theo gói giữ nguyên chặng tính tiền và hóa đơn gói, đồng thời ghi lại thời điểm bàn giao và các phòng đã sử dụng. Các đơn khác tiếp tục theo lịch riêng. Gia hạn đơn theo đêm vẫn mở chặng tính tiền mới, kể cả khi ở cùng phòng. Khách đang ở theo gói muốn ở thêm thì đặt lượt lưu trú mới theo BR30.
7. Khi khách yêu cầu trả một phòng, lễ tân chốt các chi phí của đơn đó và thu ngân đối soát cọc, khoản thu và công nợ. Lễ tân có thể hoàn tất check-out cho đơn đã hết nợ trong khi các đơn khác vẫn đang ở. Nếu trả hoặc thanh toán nhiều phòng cùng lúc, thu ngân có thể thu chung.

Hóa đơn phòng ghi tiền của một chặng, gồm tiền phòng và các phí phát sinh thuộc chặng. Hóa đơn tổng thể hiện số tiền quyết toán cho một hoặc nhiều hóa đơn phòng của cùng khách trong cùng lượt. Các hóa đơn phòng có thể thuộc nhiều chặng hoặc nhiều đơn. Ví dụ, khách trả hai phòng cùng lúc. Hóa đơn A là 1.200.000 đồng, cọc được cấn 300.000 đồng. Hóa đơn B là 900.000 đồng, cọc được cấn 200.000 đồng. Hóa đơn tổng thể hiện chi phí 2.100.000 đồng, cấn cọc 500.000 đồng và số tiền thu thêm 1.600.000 đồng.

Thu ngân có thể nhận khoản trả trước của một lượt lưu trú khi chưa phát sinh hóa đơn phòng, kể cả công ty trả thay khách. Khi quyết toán, phân bổ khoản đã nhận cho các hóa đơn của lượt đó. Nếu đã trả đủ, hóa đơn tổng vẫn được lập với phần thu thêm bằng 0. Báo cáo thực thu ghi cọc, khoản trả trước và khoản thu thêm đúng tại thời điểm thực nhận.

### Lịch phòng và tình trạng sử dụng

- Lượt giữ 30 phút và đơn đã xác nhận đều chặn kết quả tìm phòng trong khoảng ngày bị trùng. Xác nhận đặt chuyển lượt giữ thành lịch đặt chính thức.
- Phòng chuyển sang đang sử dụng khi khách check-in trực tiếp hoặc từ xa. Khi khách đổi hoặc trả phòng, ghi thời điểm kết thúc sử dụng và tạo việc dọn. Phòng sẵn sàng giao sau khi dọn xong nếu không còn bảo trì.
- Ví dụ, đơn 03/11–05/11 chiếm hai đêm 03 và 04/11. Truy vấn cho kỳ bắt đầu 06/11 có thể trả về phòng đó nếu không có lịch chặn khác. Nếu giao phòng ngày 05/11, lễ tân kiểm tra thêm tình trạng trả và dọn phòng thực tế.

## Chính sách tiền cọc và thời hạn

| Tình huống | Cách xử lý |
|---|---|
| Đơn ngày thường được miễn cọc | Ở tối đa hai đêm **hoặc** đặt trước ngày đến một đến hai ngày theo lịch khách sạn |
| Đơn ngày thường cần cọc | Thu **30% tổng giá phòng của tất cả các đêm đã báo cho khách** |
| Đơn có đêm thuộc dịp lễ | Bắt buộc cọc **100% tổng giá phòng của tất cả các đêm đã báo cho khách**, kể cả đơn ngắn hoặc đặt sát ngày |
| Khách đến, sử dụng phòng bình thường | Cấn số cọc đã thu vào số tiền phải thanh toán |
| Khách hủy đơn ngày thường trước check-in từ 48 giờ trở lên | Hoàn toàn bộ cọc đã thu |
| Khách hủy đơn ngày thường trước check-in từ 24 giờ đến dưới 48 giờ | Hoàn một nửa cọc đã thu |
| Khách hủy đơn ngày thường khi còn dưới 24 giờ | Ghi nhận hủy và giải phóng lịch. Giữ toàn bộ cọc đã thu. |
| Khách đổi đơn ngày thường | Yêu cầu trước check-in ít nhất 24 giờ. Chỉ cập nhật khi có phòng phù hợp, khách xác nhận phương án mới và khoản cọc đã được đối soát. Nếu phương án mới chưa được xác nhận, giữ lịch đã đặt. |
| Khách yêu cầu đổi phòng vào dịp lễ | Đổi khi có phòng phù hợp và khách xác nhận lại. Nếu khách hủy vì lý do của mình hoặc quyết định không đến khi không có phòng phù hợp để đổi theo yêu cầu, giữ toàn bộ cọc. |
| Khách sạn không giao được phòng đã đặt | Ưu tiên đề xuất phòng cùng hạng và xin xác nhận. Hai bên phải thống nhất nếu đổi hạng. Nếu khách đồng ý nâng hạng do lỗi khách sạn, giữ giá đã chốt. Nếu không có phương án khách chấp nhận, hoàn toàn bộ cọc kể cả ngày lễ. Vào dịp lễ, ghi nhận và hỗ trợ voucher hoặc phương án bồi thường được duyệt khi lỗi thuộc khách sạn. |
| Khách trả sớm | Đơn tính theo đêm tính các đêm đã sử dụng. Cấn cọc vào số phải trả và giữ phần cọc dư. Gói đã trả trước giữ giá gói. Giải phóng lịch phòng còn lại. |

Tiền cọc ghi theo đơn và lần nhận tiền. Khi xử lý cọc, ghi số đã cấn, đã hoàn hoặc giữ lại cùng lý do. Tổng các phần đã xử lý không vượt số thực nhận. Cấn tiền cọc vào hóa đơn là sử dụng tiền đã thu để giảm công nợ. Báo cáo tiền thực thu và hoàn tiền dựa trên giao dịch tiền, còn voucher ghi theo phương án bồi thường đã duyệt.

Ngày giờ xác nhận đặt xác định chính sách áp dụng. Đơn đã xác nhận trước lần sửa lịch lễ giữ giá đã chốt, mức cọc và chính sách hoàn cọc cũ. Với đơn xác nhận sau thời điểm sửa, áp dụng lịch lễ và giá hiệu lực của lần xác nhận. Nếu báo giá đang chờ xác nhận bị thay đổi, báo lại điều kiện để khách đồng ý trước khi chốt.

## Danh sách use case

| Mã | Tác nhân chính | Kết quả mong đợi |
|---|---|---|
| UC01 | Khách hàng | Tìm theo ngày và hạng, nhận danh sách hạng có phòng phù hợp và giá tham khảo |
| UC02 | Khách hàng | Gửi một hoặc nhiều đơn trong cùng lượt, mỗi đơn có mã và trạng thái chờ xếp riêng |
| UC03 | Khách hàng | Xem yêu cầu và lịch sử đặt của mình |
| UC04 | Khách hàng | Hủy yêu cầu hoặc đơn đủ điều kiện, giải phóng lịch nếu đã xếp |
| UC05 | Lễ tân | Xem hàng chờ, chọn phòng đúng hạng và giữ phòng tạm cho cả kỳ trong 30 phút |
| UC06 | Lễ tân | Xác nhận đặt khi khách đã đồng ý và đáp ứng điều kiện cọc, rồi ghi ngày giờ nhận phòng đã thông báo |
| UC07 | Lễ tân | Nhận phòng trực tiếp hoặc từ xa và mở chặng lưu trú |
| UC08 | Lễ tân | Chuyển phòng trong cùng đơn. Đơn theo đêm đổi chặng và hóa đơn. Đơn theo gói giữ chặng tính tiền và hóa đơn, ghi lịch sử bàn giao phòng. |
| UC09 | Lễ tân | Chốt chặng cuối của đơn, hoàn tất trả phòng khi đơn hết công nợ và giao việc dọn phòng |
| UC10 | Nhân viên khách sạn | Nhận và hoàn thành công việc dọn phòng theo phân quyền |
| UC11 | Nhân viên khách sạn | Ghi sự cố, cập nhật việc bảo trì và thời hạn chặn lịch theo phương án xử lý |
| UC12 | Nhân viên khách sạn | Nhập và xuất vật tư, ghi lý do và chứng từ liên quan |
| UC13 | Nhân viên khách sạn | Ghi dịch vụ, đồ ăn, thức uống hoặc vật tư tính phí vào đúng chặng phòng |
| UC14 | Thu ngân | Xem bảng kê, hóa đơn từng phòng và số còn phải thu |
| UC15 | Thu ngân | Nhận tiền trả trước theo lượt, thu riêng hoặc thu chung cho các hóa đơn của lượt, đối soát khoản đã trả và cọc từng đơn |
| UC16 | Thu ngân | Phát hành và tra cứu hóa đơn tổng theo lần quyết toán, kể cả lần thu thêm bằng 0 do đã trả trước hoặc cấn đủ cọc |
| UC17 | Quản lý | Quản lý hạng phòng, phòng, giá và danh mục dịch vụ |
| UC18 | Quản lý | Phân công nhiệm vụ nhân viên theo nhóm công việc |
| UC19 | Quản lý | Xem công suất, doanh thu đã thu và mức sử dụng vật tư |
| UC20 | Quản lý | Tra cứu nhật ký đổi trạng thái, chốt hóa đơn và thu tiền |
| UC21 | Khách hàng | Xác nhận phòng được đề xuất hoặc yêu cầu sửa ngày, hạng hoặc phòng trước khi đến |
| UC22 | Thu ngân | Ghi nhận, hoàn, cấn trừ hoặc ghi giữ cọc theo kết quả của đơn |
| UC23 | Lễ tân | Ghi lịch sử liên hệ, xử lý đến muộn và hủy vì khách không đến |
| UC24 | Lễ tân | Đề xuất phòng thay thế trước khi giao và ghi xác nhận của khách |
| UC25 | Lễ tân | Xử lý gia hạn hoặc trả sớm, cập nhật lịch và các chặng tính tiền |
| UC26 | Quản lý | Quyết định phương án xử lý sự cố và duyệt voucher hoặc bồi thường khi lỗi thuộc khách sạn |
| UC27 | Quản lý | Điều chỉnh khoản ghi sai hoặc giao quyền điều chỉnh cho trưởng bộ phận, có thông tin kiểm toán |
| UC28 | Khách hàng | Gửi phản hồi sau trả phòng theo lượt hoặc đơn liên quan |
| UC29 | Quản lý | Tiếp nhận phản hồi sau trả phòng và lưu kết quả xử lý |

## Quy tắc nghiệp vụ

| Mã | Quy tắc | Chủ trì |
|---|---|---|
| BR01 | Ngày đi phải sau ngày đến. Lịch đêm dùng khoảng nửa mở, ngày đi có thể bằng ngày đến của lượt sau. | TV1–2 |
| BR02 | Yêu cầu chờ xếp phòng chưa giữ chỗ. Lượt giữ tạm chặn phòng cho kỳ đã chọn đến hạn 30 phút, tới khi hủy hoặc tới khi chuyển thành lịch đặt chính thức. Từ thời điểm hết hạn, lượt giữ không còn chặn lịch. | TV1–2 |
| BR03 | Khi giữ hoặc xác nhận, phòng phải phù hợp với hạng đã được khách chấp nhận và còn chỗ cho toàn kỳ. Khi xác nhận phải kiểm tra lại lịch và chuyển chính lượt giữ của đơn thành lịch đặt trong cùng giao dịch. | TV2 |
| BR04 | Mọi thao tác làm đổi lịch phòng dùng cùng cơ chế giao dịch. Hai phiên tranh cùng phòng và kỳ chỉ một phiên giữ thành công. Một đơn có tối đa một lượt giữ còn hiệu lực, kể cả khi hai phiên chọn hai phòng khác nhau. Trong hàng chờ, lễ tân có thể ưu tiên đơn ở lâu hơn trước khi giữ phòng và báo kết quả cho khách. | TV2–3 |
| BR05 | Chỉ nhận phòng cho đơn đã xác nhận, có phòng sẵn sàng và phù hợp điều kiện nhận. | TV2–3 |
| BR06 | Mỗi đơn có tối đa một chặng đang mở. Chặng nối tiếp thuộc cùng đơn và có thời điểm bàn giao hợp lệ. Các đơn khác nhau trong cùng lượt có thể có chặng đang mở đồng thời. | TV2 |
| BR07 | Khi chuyển, phòng mới phải khác phòng cũ, sẵn sàng và trống phần lịch còn lại. Giữ nguyên mã đơn và cọc. Đơn theo đêm đổi chặng và hóa đơn, đơn theo gói áp dụng BR37. Cập nhật lịch bàn giao và công việc dọn trong cùng giao dịch. Nếu chuyển thất bại, giữ dữ liệu trước khi chuyển. | TV2–4 |
| BR08 | Trong một đơn, mỗi đêm chỉ được tính cho một chặng. Bản đầu chuyển phòng trong giờ ban ngày trước giờ nhận phòng tiêu chuẩn và tính đêm ngày chuyển cho phòng mới. Nếu khách thuê hai phòng bằng hai đơn, mỗi đơn có tiền phòng riêng cho cùng đêm. | TV2–4 |
| BR09 | Đơn giá phòng và dịch vụ dùng mức đã chốt cho chặng hoặc tại thời điểm ghi nhận tương ứng. Sửa giá danh mục chỉ ảnh hưởng nghiệp vụ phát sinh sau đó. | TV3–5 |
| BR10 | Trả phòng hoặc chuyển phòng tạo công việc dọn phòng cũ. Phòng phải hoàn thành dọn và không bị bảo trì để nhận khách tiếp theo. | TV2–3 |
| BR11 | Bảo trì chặn phòng trong khoảng hiệu lực. Bảo trì thông thường trùng lượt giữ, lịch đã xác nhận hoặc chặng đang sử dụng phải báo lễ tân xử lý trước khi chặn. Với sự cố làm phòng không an toàn hoặc không thể giao ngay, người được cấp quyền có thể ghi chặn khẩn cấp kèm mã sự cố, lý do, người ghi và thời điểm. Sau khi chặn, báo lễ tân xử lý các đơn bị ảnh hưởng. | TV2–3–5 |
| BR12 | Nhập, xuất vật tư phải có số lượng dương và căn cứ. Xuất trong giao dịch, số lượng tồn sau xuất phải từ 0 trở lên. | TV3 |
| BR13 | Chỉ dịch vụ hoặc vật tư có đánh dấu tính phí và đã xác nhận mới xuất hiện trên hóa đơn. Vật tư nội bộ vẫn có chứng từ kho. | TV3–4 |
| BR14 | Phí dịch vụ, đồ ăn, thức uống và vật tư tính phí thuộc chặng tính tiền tại lúc sử dụng. Với đơn theo đêm, phí thuộc chặng của phòng đã sử dụng. Với đơn theo gói, giữ phí ngoài gói trên hóa đơn gói và tra phòng thực tế qua lịch sử bàn giao. Mỗi phát sinh được đưa vào hóa đơn một lần. | TV3–4 |
| BR15 | Mỗi chặng có tối đa một hóa đơn phòng. Hóa đơn nháp có thể cập nhật. CSDL bảo vệ các dòng tiền của hóa đơn đã chốt khỏi sửa trực tiếp. | TV4 |
| BR16 | Khoản thu dương và thuộc một lượt. Có thể ghi nhận khoản trả trước khi chưa có hóa đơn phòng. Tổng phân bổ lũy kế không vượt khoản thu, các hóa đơn đích thuộc cùng lượt, và phần phân bổ không vượt nợ từng hóa đơn sau cấn cọc. Khoản thu thêm tại lúc quyết toán được phân bổ hết trong cùng giao dịch. Gửi lại cùng mã giao dịch không thu lặp. | TV4 |
| BR17 | Hóa đơn tổng thể hiện từng hóa đơn phòng, cọc cấn theo đơn, tiền trả trước đã phân bổ và tiền thu thêm trong lần quyết toán. Nếu đã trả đủ bằng cọc hoặc tiền trả trước, phần thu thêm bằng 0. Báo cáo thực thu tính mỗi khoản tiền một lần theo thời điểm nhận. | TV4–5 |
| BR18 | Khách chỉ đọc, yêu cầu đổi hoặc hủy đơn của mình trước khi nhận phòng. Khi đóng đơn, áp dụng chính sách cọc tương ứng và giải phóng lịch hoặc lượt giữ còn lại. Khách đã nhận phòng đi theo luồng trả sớm. | TV1–2–4 |
| BR19 | Nhân viên thực hiện công việc theo quyền được giao. Các thao tác nhạy cảm lưu người, thời điểm và thông tin thay đổi cần kiểm toán. | TV3–5 |
| BR20 | Truy vấn tìm phòng tính từ lịch đặt, lượt giữ chưa hết hạn và lịch bảo trì trong SQL Server. Sau khi ghi và commit thay đổi ảnh hưởng lịch hoặc khi một lượt giữ hết hạn, lần tìm phòng tiếp theo phản ánh trạng thái mới. | TV1–2–5 |
| BR21 | Lễ tân xác nhận ngay khi có xác nhận của khách và đạt mức cọc đã báo theo chính sách. Đơn miễn cọc chỉ cần xác nhận của khách và kiểm tra lại lịch. Lưu ngày giờ nhận phòng được thông báo. | TV1–2–4 |
| BR22 | Mức cọc tính trên tổng giá phòng đã báo của cả kỳ. Ngày thường thu 30% khi không thuộc diện miễn cọc. Kỳ có đêm lễ thu 100% và áp dụng chính sách lễ. | TV2–4–5 |
| BR23 | Phần đã hoàn, cấn trừ và giữ lại được ghi riêng theo khoản cọc của từng đơn. Tổng các phần không vượt tiền đã nhận. Cọc giảm công nợ của chính đơn đó. Khi trả chung, hóa đơn tổng thể hiện từng khoản cọc được cấn mà không phát sinh lần thu mới. | TV4–5 |
| BR24 | Ngày thường, hoàn đủ cọc nếu hủy trước ít nhất 48 giờ, hoàn nửa nếu còn từ 24 đến dưới 48 giờ và giữ toàn bộ nếu còn dưới 24 giờ. Yêu cầu đổi lịch phải trước check-in ít nhất 24 giờ và khách xác nhận lại. | TV1–2–4 |
| BR25 | Ngày lễ, khách chỉ được hỗ trợ đổi phòng theo nhu cầu nếu còn phòng phù hợp và khách xác nhận lại. Nếu khách chủ động hủy hoặc quyết định không đến, giữ toàn bộ cọc. Trường hợp lỗi khách sạn áp dụng BR29. | TV1–2–4 |
| BR26 | Tính đến muộn từ giờ nhận phòng chuẩn của ngày đến. Nếu sau 6 giờ vẫn không liên lạc được, lễ tân ghi no-show, giải phóng lịch và giữ cọc đã thu. Nếu liên lạc được và khách báo đến muộn, ghi giờ hẹn trong giới hạn 12 giờ từ giờ chuẩn. Nếu khách chưa nhận phòng khi hết 12 giờ, xử lý no-show. | TV2–4 |
| BR27 | Check-in từ xa chỉ thực hiện khi khách đồng ý. Ghi giờ thực hiện và mở chặng lưu trú như nhận trực tiếp. Đơn đã check-in từ xa được tính phí bình thường và không thuộc diện no-show. | TV2–4 |
| BR28 | Nếu tiền cọc đến khi lượt giữ đã hết hạn, kiểm tra lại khả dụng trước khi xác nhận. Nếu phòng không còn, đề xuất phòng khác để khách đồng ý hoặc hoàn khoản đã nhận. Khoản cọc đến trễ không làm sống lại lượt giữ đã hết hạn. | TV2–4 |
| BR29 | Nếu khách sạn không giao được phòng hoặc khách báo sự cố cần chuyển khi đang ở, lễ tân ưu tiên phòng cùng hạng. Khách xác nhận phương án thay thế. Khi hết phòng cùng hạng, có thể nâng hạng nếu khách đồng ý, giữ nguyên đơn giá đã chốt hoặc giá gói. Nếu khách sạn không giao được phòng đã đặt và không có phương án khách chấp nhận, hoàn toàn bộ cọc. Quản lý duyệt bồi thường khi xử lý sự cố trong kỳ ở hoặc khi lỗi giao phòng xảy ra vào dịp lễ, ví dụ giảm giá hoặc voucher. Dịch vụ tặng được ghi nhận là dịch vụ không tính phí. | TV2–4–5 |
| BR30 | Đơn theo đêm có thể gia hạn sau khi kiểm tra khả dụng. Kỳ gia hạn phải bắt đầu đúng ngày kết thúc chặng hiện tại. Nếu bắt đầu sau ngày đó, xử lý như kỳ ở mới với lượt và đơn riêng. Kỳ gia hạn có chặng tính tiền và hóa đơn riêng, kể cả khi tiếp tục ở cùng phòng. Khách đang ở theo gói muốn ở thêm, dù chọn giá theo đêm hay mua tiếp gói, đặt lượt lưu trú mới với đơn và xác nhận riêng. Giữ nguyên kỳ đã đặt nếu gia hạn hoặc đặt mới không thành công. | TV1–4 |
| BR31 | Trả sớm giải phóng phần lịch còn lại. Đơn thường tính các đêm đã sử dụng và giữ phần cọc còn dư sau cấn trừ. Gói đã trả trước giữ nguyên giá gói. | TV2–4 |
| BR32 | Lễ tân chỉ hoàn tất trả phòng sau khi chốt chi phí và số còn phải thu của đơn đang trả bằng 0. Việc hoàn tất đóng chặng cuối và tạo việc dọn cho phòng đó. Các đơn khác trong cùng lượt xử lý theo công nợ và thời điểm trả riêng. | TV2–3–4 |
| BR33 | Chỉ quản lý hoặc trưởng bộ phận được giao quyền được điều chỉnh khoản ghi sai. Với hóa đơn đã chốt, ghi điều chỉnh có lý do và người duyệt để giữ được số liệu gốc và lịch sử. | TV3–4–5 |
| BR34 | Một lượt có thể nhóm nhiều đơn cùng khách với các kỳ chồng hoặc nối tiếp trong cùng đợt lưu trú. Mỗi đơn giữ lịch, cọc, trạng thái và các chặng riêng. Khi một đơn bị hủy hoặc no-show, các đơn khác tiếp tục theo lịch riêng. | TV1–2–4 |
| BR35 | Đơn đã đặt chặn lịch cho kỳ đã xác nhận. Phòng chuyển sang đang sử dụng từ lúc check-in trực tiếp hoặc từ xa và kết thúc khi khách chuyển hoặc trả phòng. Lễ tân kiểm tra tình trạng sử dụng, dọn phòng và bảo trì trước khi giao phòng. | TV2–3 |
| BR36 | Vận hành ghi nhận sự cố. Lễ tân liên hệ khách và ghi xác nhận nếu cần đổi phòng. Quản lý xử lý sự cố và duyệt bồi thường. Nhật ký phải chỉ ra ai làm từng thao tác. | TV2–3–5 |
| BR37 | Đổi phòng theo yêu cầu của khách mua gói chỉ áp dụng cho phòng cùng hạng hoặc thấp hơn. Nâng hạng do lỗi khách sạn thực hiện theo BR29. Khi đổi phòng trong cùng kỳ gói, giữ nguyên chặng tính tiền, giá gói, dịch vụ đi kèm và hóa đơn. Phần vận hành phòng ghi phòng cũ, phòng mới và thời điểm bàn giao để xác định lịch còn lại và việc dọn. Nếu phát sinh sự cố, lập thêm phiếu sự cố. | TV2–5 |
| BR38 | Thay đổi lịch lễ hoặc giá chỉ áp dụng cho đơn xác nhận sau thời điểm thay đổi. Giữ giá và chính sách cọc, hoàn cọc đã chốt của đơn xác nhận trước đó. Khi hủy hoặc đối soát, dùng chính sách đã lưu theo đơn. | TV1–2–4–5 |
| BR39 | Sau khi trả phòng, khách có thể gửi phản hồi về phòng hoặc quá trình ở. Phản hồi thuộc lượt lưu trú của khách và ghi đơn bị ảnh hưởng nếu xác định được. Quản lý tiếp nhận, lưu phương án và kết quả xử lý. Nếu có bồi thường sau quyết toán, tra theo hồ sơ duyệt và nghiệp vụ điều chỉnh liên quan. | TV1–4–5 |
| BR40 | Đơn theo đêm có một đơn giá phòng đã chốt cho cả kỳ đặt. Đếm đêm lễ và đêm thường theo ngày bắt đầu đêm trong khoảng từ ngày đến đến trước ngày đi. Đêm lễ nhiều hơn thì áp dụng đơn giá lễ, đêm thường nhiều hơn thì áp dụng đơn giá thường. Nếu số đêm bằng nhau, áp dụng đơn giá lễ cho cả kỳ và tặng kèm dịch vụ. Phí dịch vụ ngoài phần được tặng tính theo sử dụng thực tế. Đơn đã xác nhận giữ đơn giá đã chốt theo BR38. | TV1–5 |
| BR41 | Quản lý chỉ được đổi hạng phòng khi phòng trống, không có khách đang sử dụng, lượt giữ còn hiệu lực, đơn đặt trước chưa nhận phòng hoặc lịch bảo trì đang chặn hay đã được lên lịch. Thao tác kiểm tra và cập nhật dùng chung khóa phòng với lễ tân và vận hành. Ghi nhật ký đổi hạng. | TV2–3–5 |

## Tình huống dùng để đối chiếu khi vẽ ERD

Các tình huống dưới đây mô tả dữ liệu và kết quả mong đợi để chốt quy tắc trước khi thiết kế.

| Ca | Đầu vào | Kết quả |
|---|---|---|
| AC01 · Tranh lượt giữ phòng | Hạng Deluxe, từ 1 đến 3 tháng 12. Hai lễ tân thử giữ cùng phòng trong hai phiên SQL song song. | Một lượt giữ thành công. Yêu cầu còn lại vẫn chờ xếp và lễ tân được báo xung đột trước khi thông báo phòng cho khách. |
| AC02 · Biên ngày và bảo trì | Phòng có đơn [1, 3) và bảo trì [4, 5). | [3, 4) hợp lệ, [2, 4) và [3, 5) xung đột. |
| AC03 · Chuyển phòng | Khách ở A, lễ tân chuyển sang B vào ban ngày 2 tháng 12. | A chốt đêm 1 tháng 12, B chịu đêm 2 tháng 12, dữ liệu chuyển cùng lúc với hai hóa đơn phòng. |
| AC04 · Hoàn tác khi chuyển | Tạo lỗi giả lập ở bước mở hóa đơn B hoặc có phiên khác chiếm B. | Chặng A và hóa đơn A giữ nguyên trạng trước khi chuyển. |
| AC05 · Kho và dịch vụ | Xuất một vật tư dọn phòng và giao một dịch vụ tính phí. | Cả hai có nghiệp vụ tương ứng. Bảng kê phòng chỉ có dịch vụ tính phí. |
| AC06 · Thu nhiều hóa đơn | Hai hóa đơn 1.200.000 và 900.000 đồng. Thu 1.500.000 lần đầu rồi thu 600.000 lần sau. | Hai lần thu có chứng từ tổng tương ứng. Nợ cuối bằng 0, tổng tiền thu 2.100.000, gửi lại mã lần đầu không tạo khoản thu mới. |
| AC07 · Tra cứu sau khi xác nhận và hủy | Một hạng còn đúng một phòng phù hợp. Lễ tân xác nhận đặt phòng đó, sau đó hủy đơn hợp lệ. | Sau khi xác nhận, truy vấn trả về hết phòng cho kỳ đó. Sau khi hủy, truy vấn hiển thị có phòng trở lại nếu không còn lịch chặn khác. |
| AC08 · Hết hạn giữ | Lượt giữ bắt đầu lúc 10:00. Khách đồng ý nhưng đến 10:30 chưa đủ cọc. | Phòng khả dụng trở lại từ 10:30 nếu không có lịch chặn khác. Cọc đến sau hạn phải qua bước kiểm tra và xử lý lại theo BR28. |
| AC09 · Mức cọc | Đơn đủ điều kiện miễn cọc. Đơn ngày thường không miễn có giá 3.000.000 đồng. Đơn cùng giá có đêm lễ. | Mức cọc lần lượt là 0, 900.000 và 2.400.000 đồng. |
| AC10 · Mốc hủy ngày thường | Ba đơn cùng đã cọc 900.000 đồng. Khách hủy lần lượt vào đúng 48 giờ, đúng 24 giờ và còn 23 giờ 59 phút trước check-in. | Hoàn lần lượt 900.000, 450.000 và 0 đồng. Lịch được giải phóng khi đơn đóng. |
| AC11 · Khách đến muộn | Giờ nhận chuẩn 14:00. Một đơn không liên lạc được đến 20:00. Một đơn có liên hệ và hẹn đến lúc 01:00. Một khách đồng ý nhận từ xa. | Đơn đầu đóng theo no-show. Đơn thứ hai ghi giờ hẹn và được giữ đến tối đa 02:00 hôm sau. Đơn thứ ba mở chặng lúc nhận từ xa. |
| AC12 · Phòng hỏng dịp lễ | Phòng đã đặt bị hỏng. Khách sạn đề xuất hạng cao hơn, giữ giá cũ, nhưng khách không đồng ý. | Không đổi phòng khi chưa có xác nhận. Hoàn toàn bộ cọc và ghi voucher hoặc bồi thường được duyệt. |
| AC13 · Ở thêm cùng phòng | Khách ở phòng A từ 03/11 đến 05/11 và muốn ở tiếp tới 07/11. | Với đơn theo đêm, nếu duyệt gia hạn thì chặng thứ hai bắt đầu ngày 05/11, có hóa đơn riêng trong cùng lượt. Với đơn theo gói, nếu đặt tiếp thành công thì kỳ 05/11–07/11 thuộc lượt lưu trú mới, có đơn, xác nhận, chặng và hóa đơn riêng. |
| AC14 · Trả sớm và cọc dư | Đơn tính theo đêm. Đến lúc trả sớm, phí cho kỳ đã sử dụng là 600.000 đồng, cọc còn 800.000 đồng. | Cấn 600.000 đồng, giữ 200.000 đồng và giải phóng phần lịch còn lại. Đủ điều kiện check-out nếu không còn công nợ khác. |
| AC15 · Kiểm tra công nợ khi trả phòng | Đơn đang trả còn nợ 100.000 đồng sau cấn cọc. Thu ngân ghi khoản thu hợp lệ đủ 100.000 đồng. | Lần đầu chưa được hoàn tất check-out cho đơn đó. Sau khi ghi thu, đơn hết nợ nên lễ tân có thể hoàn tất trả phòng. |
| AC16 · Hai phòng cùng kỳ | Một khách có hai đơn A và B từ 03/11 đến 05/11. Cả hai đã xác nhận. A no-show, B check-in. | Chỉ A bị hủy và xử lý cọc. B vẫn có lịch riêng và mở chặng sử dụng. Với kỳ bắt đầu 06/11, hệ thống tiếp tục xét các lượt giữ, đơn khác và bảo trì. |
| AC17 · Chuyển một trong hai phòng theo đêm | Khách có hai đơn theo đêm đang ở A và B cùng lượt. Phòng A hỏng và khách đồng ý chuyển A sang C. | Vận hành ghi sự cố. Lễ tân giữ nguyên đơn và cọc của A, chốt chặng A rồi mở chặng C. Đơn, chặng và cọc của B giữ nguyên. Quản lý lưu phương án xử lý và duyệt bồi thường nếu áp dụng. |
| AC18 · Trả phòng khác giờ | A hết công nợ. B còn nợ và vẫn đang ở. | A có thể check-out và được giao dọn. B chỉ check-out khi công nợ của B về 0. |
| AC19 · Gộp thanh toán hai phòng | Hai đơn cùng lượt có hóa đơn 1.200.000 và 900.000 đồng. Cọc được cấn trên mỗi đơn lần lượt là 300.000 và 200.000 đồng. | Hóa đơn tổng ghi chi phí 2.100.000 đồng, cấn cọc 500.000 đồng và thu thêm 1.600.000 đồng. Công nợ hai đơn về 0 sau khi ghi đủ phần thu thêm. |
| AC20 · Công ty trả trước | Công ty trả 2.100.000 đồng hôm nay. Khách ở tuần sau và có hai hóa đơn phòng 1.200.000 và 900.000 đồng. | Ngày nhận tiền ghi một khoản thu và chưa cần có hóa đơn phòng. Cuối đợt phân bổ khoản thu cho hai hóa đơn, lập hóa đơn tổng với thu thêm 0 đồng. Thực thu ghi 2.100.000 đồng đúng một lần vào ngày nhận. |
| AC21 · Một đơn tranh giữ hai phòng | Hai lễ tân dùng hai phiên SQL, cùng giữ cho một đơn nhưng chọn lần lượt A và B. | Chỉ một lượt giữ thành công. Phiên còn lại nhận thông báo đơn đã có lượt giữ còn hiệu lực. |
| AC22 · Bảo trì trùng lịch đã xác nhận | Phòng A đã được đặt. Thử ghi bảo trì thông thường, sau đó ghi nhận sự cố khiến A không an toàn và người có quyền chặn khẩn cấp thực hiện. | Bảo trì thường báo xung đột và chưa chặn. Lệnh khẩn cấp chặn A, lưu vết và báo lễ tân xử lý đơn. Trạng thái đơn chỉ đổi khi lễ tân xử lý. |
| AC23 · Đổi phòng trong kỳ gói | Khách mua gói đang ở A, báo sự cố. Hết phòng cùng hạng và khách đồng ý chuyển lên C. Sau đó khách trả C. | Có phiếu sự cố riêng và bản bàn giao A → C. Giao dọn A lúc chuyển và C lúc trả. Hai việc dọn cùng truy về chặng gói đã mở. Hóa đơn, giá và dịch vụ đi kèm của gói giữ nguyên khi chuyển. |
| AC24 · Sửa lịch lễ sau khi đã đặt | Đơn A xác nhận lúc 10:00. Lúc 10:10 quản lý thêm ngày lễ và cập nhật giá. Đơn B cùng kỳ xác nhận sau đó. | A giữ giá và chính sách đã chốt khi đặt. B nhận giá và chính sách mới. Khi hủy A, dùng chính sách của A. |
| AC25 · Phản hồi sau trả phòng | Khách của lượt đã check-out báo sự cố ở một trong hai phòng đã thuê. | Quản lý tiếp nhận và lưu kết quả xử lý, truy được đúng lượt và đơn bị ảnh hưởng nếu khách xác định được. Nếu có bồi thường, ghi theo hồ sơ được duyệt. |

Giờ chuẩn dùng trong đặc tả là 14:00 nhận phòng và 12:00 trả phòng theo Asia/Ho_Chi_Minh. Khoảng 03/11–05/11 gồm hai đêm 03 và 04/11. Khi thiết kế, nhóm ghi rõ nguồn lịch ngày lễ, điều kiện áp dụng giá đã chốt và quy tắc làm tròn tiền VND.
