# HotelBooking — thiết kế tinh gọn 30 bảng

Thiết kế SQL Server dựa trên main `36ef8f5eb014c628ccd3980bb7baf4faabdb72c6`. Chạy nguyên khối SQL ở mục DDL trong DB người dùng trống. Tài liệu mô tả lược đồ và hợp đồng nghiệp vụ để triển khai ứng dụng.

[ERD HTML](design/ban-tinh-gon-30-bang/erd-tong-the.html) · [Ảnh ERD](design/ban-tinh-gon-30-bang/erd-tong-the.png) · [Lược đồ quan hệ tổng trong docs/design](design/ban-tinh-gon-30-bang/luoc-do-quan-he-tong.md).

## ERD tổng thể

Năm cụm bao quát đủ **30 bảng**. Mũi tên đi từ bảng được tham chiếu đến bảng mang khóa ngoại trên các quan hệ chủ đạo. Bốn bảng tô xanh giúp lần theo luồng từ đơn đến chặng, hóa đơn phòng và hóa đơn tổng. Xem [ERD vật lý đầy đủ](#erd-vật-lý) để tra đủ **80 FK** và bội số từng quan hệ.

```mermaid
flowchart LR
    subgraph booking["1 · Đặt và đổi phòng"]
        direction TB
        KHACH_HANG["KHACH_HANG"]
        LUOT_LUU_TRU["LUOT_LUU_TRU"]
        DON_DAT_PHONG["DON_DAT_PHONG"]
        LUOT_GIU_PHONG["LUOT_GIU_PHONG"]
        XAC_NHAN_DON["XAC_NHAN_DON"]
        DOI_PHONG["DOI_PHONG"]
    end
    subgraph stay["2 · Phòng, lưu trú và sự cố"]
        direction TB
        HANG_PHONG["HANG_PHONG"]
        PHONG["PHONG"]
        CHANG_LUU_TRU["CHANG_LUU_TRU"]
        VAN_HANH_PHONG["VAN_HANH_PHONG"]
        SU_CO_PHONG["SU_CO_PHONG"]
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
    end
    subgraph billing["4 · Hóa đơn, cọc và thanh toán"]
        direction TB
        HOA_DON_PHONG["HOA_DON_PHONG"]
        CHI_TIET_HOA_DON_PHONG["CHI_TIET_HOA_DON_PHONG"]
        HOA_DON_TONG["HOA_DON_TONG"]
        KHOAN_COC["KHOAN_COC"]
        XU_LY_COC["XU_LY_COC"]
        KHOAN_THU["KHOAN_THU"]
        DIEU_CHINH_HOA_DON["DIEU_CHINH_HOA_DON"]
    end
    subgraph staff["5 · Nhân sự và kiểm toán"]
        direction TB
        BO_PHAN["BO_PHAN"]
        VAI_TRO["VAI_TRO"]
        NHAN_VIEN["NHAN_VIEN"]
        NHAT_KY_KIEM_TOAN["NHAT_KY_KIEM_TOAN"]
    end
    KHACH_HANG -->|"lượt của khách"| LUOT_LUU_TRU
    LUOT_LUU_TRU -->|"gồm các đơn"| DON_DAT_PHONG
    DON_DAT_PHONG -->|"giữ tạm"| LUOT_GIU_PHONG
    LUOT_GIU_PHONG -->|"nguồn xác nhận đầu"| XAC_NHAN_DON
    DON_DAT_PHONG -->|"lần yêu cầu hoặc đổi"| DOI_PHONG
    DOI_PHONG -->|"nguồn xác nhận đổi"| XAC_NHAN_DON
    HANG_PHONG -->|"gồm các phòng"| PHONG
    DON_DAT_PHONG -->|"chặng tính tiền"| CHANG_LUU_TRU
    PHONG -->|"phòng tính tiền"| CHANG_LUU_TRU
    CHANG_LUU_TRU -->|"bàn giao"| VAN_HANH_PHONG
    PHONG -->|"sự cố tại phòng"| SU_CO_PHONG
    SU_CO_PHONG -->|"căn cứ vận hành"| VAN_HANH_PHONG
    SU_CO_PHONG -->|"căn cứ đổi"| DOI_PHONG
    SU_CO_PHONG -->|"căn cứ hỗ trợ"| BOI_THUONG_SU_CO
    DOI_PHONG -->|"căn cứ hỗ trợ"| BOI_THUONG_SU_CO
    DON_DAT_PHONG -->|"phản hồi theo đơn"| PHAN_HOI
    PHAN_HOI -->|"căn cứ hỗ trợ"| BOI_THUONG_SU_CO
    HANG_PHONG -->|"giá theo hạng"| BANG_GIA_PHONG
    HANG_PHONG -->|"gói theo hạng"| GOI_LUU_TRU
    GOI_LUU_TRU -->|"quyền lợi gói"| CHI_TIET_GOI
    DICH_VU -->|"dịch vụ trong gói"| CHI_TIET_GOI
    DICH_VU -->|"dịch vụ sử dụng"| PHAT_SINH_CHANG
    CHANG_LUU_TRU -->|"sử dụng ở chặng"| PHAT_SINH_CHANG
    CHANG_LUU_TRU -->|"hóa đơn theo chặng"| HOA_DON_PHONG
    HOA_DON_PHONG -->|"dòng tiền"| CHI_TIET_HOA_DON_PHONG
    PHAT_SINH_CHANG -->|"nguồn dòng phí"| CHI_TIET_HOA_DON_PHONG
    HOA_DON_TONG -->|"gồm hóa đơn phòng"| HOA_DON_PHONG
    LUOT_LUU_TRU -->|"chứng từ của lượt"| HOA_DON_TONG
    DON_DAT_PHONG -->|"tổng RIENG"| HOA_DON_TONG
    DON_DAT_PHONG -->|"cọc theo đơn"| KHOAN_COC
    KHOAN_COC -->|"hoàn, cấn hoặc giữ"| XU_LY_COC
    HOA_DON_TONG -->|"đích cấn cọc"| XU_LY_COC
    HOA_DON_TONG -->|"thu vào tổng"| KHOAN_THU
    HOA_DON_PHONG -->|"điều chỉnh"| DIEU_CHINH_HOA_DON
    BO_PHAN -->|"bộ phận"| NHAN_VIEN
    VAI_TRO -->|"vai trò hiện tại"| NHAN_VIEN
    NHAN_VIEN -->|"người thực hiện"| NHAT_KY_KIEM_TOAN
    NHAN_VIEN -->|"xác nhận lịch lễ"| LICH_NGAY_LE
    classDef focus fill:#E5F0FF,stroke:#315C92,color:#162A45,stroke-width:2px;
    class DON_DAT_PHONG,CHANG_LUU_TRU,HOA_DON_PHONG,HOA_DON_TONG focus;
```

## Lược đồ quan hệ tổng

Mỗi dòng trình bày một bảng và toàn bộ cột vật lý theo thứ tự DDL. **PK** là khóa chính, **UQ** là ràng buộc hoặc chỉ mục duy nhất trên toàn bảng, **UQ\*** là chỉ mục duy nhất có điều kiện. **FK** ghi nhóm cột tại bảng hiện tại và nhóm cột đích theo đúng thứ tự. Mỗi cặp ngoặc gom các cột thuộc cùng một khóa. Một nhóm UQ có thể chứa PK để hỗ trợ FK ghép.

Ở các nhánh XOR, CHECK quy định nguồn nào được dùng. Đọc thêm điều kiện nguồn và phụ thuộc hàm tại [Chứng minh 3NF cục bộ](#chứng-minh-3nf-cục-bộ). Dùng khối DDL bên dưới để cài SQL Server.

### 1 · Đặt và đổi phòng

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `KHACH_HANG` | `ma_khach`, `ho_ten`, `so_dien_thoai`, `email`, `so_giay_to`, `sql_login`, `trang_thai` | `PK (ma_khach)` · `UQ (so_dien_thoai)` · `UQ* (email) khi ([email] IS NOT NULL)` · `UQ* (so_giay_to) khi ([so_giay_to] IS NOT NULL)` · `UQ* (sql_login) khi ([sql_login] IS NOT NULL)` |
| `LUOT_LUU_TRU` | `ma_luot`, `ma_khach`, `che_do_thanh_toan` | `PK (ma_luot)` · `FK (ma_khach) → KHACH_HANG(ma_khach)` |
| `DON_DAT_PHONG` | `ma_don`, `ma_luot`, `ma_hang`, `ngay_den`, `ngay_di`, `trang_thai`, `ma_phong_du_kien`, `thoi_diem_dong`, `ly_do_dong`, `ma_nv_dong`, `hinh_thuc_tinh_gia`, `loai_ky_ap_dung`, `mien_coc_ap_dung` | `PK (ma_don)` · `UQ (ma_luot, ma_don)` · `FK (ma_hang) → HANG_PHONG(ma_hang)` · `FK (ma_luot) → LUOT_LUU_TRU(ma_luot)` · `FK (ma_nv_dong) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong_du_kien) → PHONG(ma_phong)` |
| `LUOT_GIU_PHONG` | `ma_giu`, `ma_don`, `ma_phong`, `ngay_den_giu`, `ngay_di_giu`, `ma_le_tan`, `luc_giu`, `ma_goi`, `don_gia_dem_da_bao`, `muc_coc_da_bao`, `luc_khach_dong_y`, `gio_dong_som`, `ly_do_ket_thuc`, `gia_goi_da_bao` | `PK (ma_giu)` · `UQ* (ma_don) khi ([ly_do_ket_thuc]='XAC_NHAN_DAT')` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_goi) → GOI_LUU_TRU(ma_goi)` · `FK (ma_le_tan) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong) → PHONG(ma_phong)` |
| `XAC_NHAN_DON` | `ma_xac_nhan`, `lan_xac_nhan`, `ma_giu`, `ma_doi_phong`, `luc_xac_nhan`, `ma_nv_xac_nhan`, `gio_check_in_thong_bao`, `ma_goi`, `don_gia_dem_chot`, `tong_gia_chot`, `muc_coc_chot`, `tang_dich_vu` | `PK (ma_xac_nhan)` · `UQ* (ma_giu) khi ([ma_giu] IS NOT NULL)` · `UQ* (ma_doi_phong) khi ([ma_doi_phong] IS NOT NULL)` · `FK (ma_goi) → GOI_LUU_TRU(ma_goi)` · `FK (ma_nv_xac_nhan) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_giu) → LUOT_GIU_PHONG(ma_giu)` · `FK (ma_doi_phong) → DOI_PHONG(ma_doi_phong)` |
| `DOI_PHONG` | `ma_doi_phong`, `ma_don`, `ma_su_co`, `loai_yeu_cau`, `mo_ta_nhu_cau`, `luc_tao`, `ma_phong_dich`, `tu_ngay`, `den_ngay`, `ma_goi`, `don_gia_dem_bao`, `gia_goi_bao`, `ma_nv_bao`, `luc_bao`, `phan_hoi`, `luc_phan_hoi`, `ket_qua`, `ma_nv_xu_ly`, `luc_xu_ly`, `ly_do_that_bai` | `PK (ma_doi_phong)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_su_co) → SU_CO_PHONG(ma_su_co)` · `FK (ma_phong_dich) → PHONG(ma_phong)` · `FK (ma_goi) → GOI_LUU_TRU(ma_goi)` · `FK (ma_nv_bao) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_xu_ly) → NHAN_VIEN(ma_nhan_vien)` |

### 2 · Phòng, lưu trú và sự cố

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `HANG_PHONG` | `ma_hang`, `ten_hang`, `mo_ta`, `trang_thai` | `PK (ma_hang)` |
| `PHONG` | `ma_phong`, `so_phong`, `ma_hang`, `trang_thai_kinh_doanh` | `PK (ma_phong)` · `UQ (so_phong)` · `FK (ma_hang) → HANG_PHONG(ma_hang)` |
| `CHANG_LUU_TRU` | `ma_chang`, `ma_don`, `ma_phong`, `tu_dem`, `den_dem`, `don_gia_ap_dung`, `gio_vao_thuc_te`, `gio_ra_thuc_te`, `hinh_thuc_bat_dau`, `ma_nv_mo`, `ma_nv_dong` | `PK (ma_chang)` · `UQ* (ma_don) khi (gio_ra_thuc_te IS NULL)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_nv_dong) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_mo) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong) → PHONG(ma_phong)` |
| `VAN_HANH_PHONG` | `ma_phieu_vh`, `ma_phong`, `ma_phong_dich`, `ma_chang`, `ma_chang_dich`, `ma_su_co`, `ma_phieu_ban_giao`, `ma_nv_lap`, `luc_lap`, `lan_ban_giao`, `luc_ban_giao`, `ngay_doi_lich`, `loai_chan`, `tu_ngay`, `den_ngay`, `trang_thai`, `ma_nv_phu_trach`, `ma_nv_hoan_tat`, `luc_hoan_tat`, `ghi_chu` | `PK (ma_phieu_vh)` · `UQ* (ma_chang, lan_ban_giao) khi ([ma_chang] IS NOT NULL)` · `UQ* (ma_phieu_ban_giao) khi ([ma_phieu_ban_giao] IS NOT NULL)` · `FK (ma_phieu_ban_giao) → VAN_HANH_PHONG(ma_phieu_vh)` · `FK (ma_chang) → CHANG_LUU_TRU(ma_chang)` · `FK (ma_chang_dich) → CHANG_LUU_TRU(ma_chang)` · `FK (ma_nv_hoan_tat) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_lap) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_phu_trach) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong) → PHONG(ma_phong)` · `FK (ma_phong_dich) → PHONG(ma_phong)` · `FK (ma_su_co) → SU_CO_PHONG(ma_su_co)` |
| `SU_CO_PHONG` | `ma_su_co`, `ma_phong`, `ma_nv_ghi_nhan`, `thoi_diem_ghi_nhan`, `mo_ta`, `trang_thai`, `ma_nv_quyet_dinh`, `luc_quyet_dinh`, `noi_dung_quyet_dinh` | `PK (ma_su_co)` · `FK (ma_nv_ghi_nhan) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phong) → PHONG(ma_phong)` · `FK (ma_nv_quyet_dinh) → NHAN_VIEN(ma_nhan_vien)` |
| `PHAN_HOI` | `ma_phan_hoi`, `ma_luot`, `ma_don`, `noi_dung`, `luc_gui`, `ma_nv_xu_ly`, `luc_tiep_nhan`, `ket_qua_xu_ly`, `luc_ket_thuc`, `ma_su_co` | `PK (ma_phan_hoi)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_luot) → LUOT_LUU_TRU(ma_luot)` · `FK (ma_nv_xu_ly) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_su_co) → SU_CO_PHONG(ma_su_co)` |
| `BOI_THUONG_SU_CO` | `ma_boi_thuong`, `ma_phan_hoi`, `ma_don_truc_tiep`, `loai_ho_tro`, `gia_tri`, `ma_voucher`, `ly_do`, `trang_thai`, `ma_nv_duyet`, `luc_duyet`, `ma_su_co`, `ma_doi_phong` | `PK (ma_boi_thuong)` · `UQ* (ma_voucher) khi ([ma_voucher] IS NOT NULL)` · `FK (ma_don_truc_tiep) → DON_DAT_PHONG(ma_don)` · `FK (ma_nv_duyet) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_phan_hoi) → PHAN_HOI(ma_phan_hoi)` · `FK (ma_su_co) → SU_CO_PHONG(ma_su_co)` · `FK (ma_doi_phong) → DOI_PHONG(ma_doi_phong)` |

### 3 · Giá, gói và dịch vụ

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `BANG_GIA_PHONG` | `ma_gia`, `ma_hang`, `loai_dem`, `tu_ngay`, `den_ngay`, `don_gia`, `ma_nv_cap_nhat`, `luc_cap_nhat` | `PK (ma_gia)` · `UQ (ma_hang, loai_dem, tu_ngay)` · `FK (ma_hang) → HANG_PHONG(ma_hang)` · `FK (ma_nv_cap_nhat) → NHAN_VIEN(ma_nhan_vien)` |
| `LICH_NGAY_LE` | `ngay_le`, `ten_dip_le`, `nguon_lich`, `ma_nv_xac_nhan`, `luc_xac_nhan` | `PK (ngay_le)` · `FK (ma_nv_xac_nhan) → NHAN_VIEN(ma_nhan_vien)` |
| `GOI_LUU_TRU` | `ma_goi`, `ma_hang`, `ten_goi`, `phien_ban`, `so_dem_co_dinh`, `gia_goi`, `trang_thai_mo_ban` | `PK (ma_goi)` · `FK (ma_hang) → HANG_PHONG(ma_hang)` |
| `CHI_TIET_GOI` | `ma_goi`, `ma_dich_vu`, `so_luong_kem` | `PK (ma_goi, ma_dich_vu)` · `FK (ma_dich_vu) → DICH_VU(ma_dich_vu)` · `FK (ma_goi) → GOI_LUU_TRU(ma_goi)` |
| `DICH_VU` | `ma_dich_vu`, `ten_dich_vu`, `don_vi_tinh`, `co_tinh_phi`, `gia_hien_hanh`, `trang_thai`, `ma_nghiep_vu` | `PK (ma_dich_vu)` · `UQ* (ma_nghiep_vu) khi ma_nghiep_vu IS NOT NULL` |
| `PHAT_SINH_CHANG` | `ma_phat_sinh`, `ma_chang`, `ma_dich_vu`, `so_luong`, `don_gia_ap_dung`, `thuoc_goi`, `tinh_phi`, `thoi_diem_su_dung`, `ma_nv_ghi_nhan`, `trang_thai`, `luc_xac_nhan` | `PK (ma_phat_sinh)` · `FK (ma_chang) → CHANG_LUU_TRU(ma_chang)` · `FK (ma_dich_vu) → DICH_VU(ma_dich_vu)` · `FK (ma_nv_ghi_nhan) → NHAN_VIEN(ma_nhan_vien)` |

### 4 · Hóa đơn, cọc và thanh toán

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `HOA_DON_PHONG` | `ma_hoa_don_phong`, `ma_chang`, `luc_lap`, `ma_nv_chot`, `luc_chot`, `ma_hoa_don_tong` | `PK (ma_hoa_don_phong)` · `UQ (ma_chang)` · `FK (ma_chang) → CHANG_LUU_TRU(ma_chang)` · `FK (ma_nv_chot) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_hoa_don_tong) → HOA_DON_TONG(ma_hoa_don_tong)` |
| `CHI_TIET_HOA_DON_PHONG` | `ma_dong_hd`, `ma_hoa_don_phong`, `dien_giai`, `so_luong`, `don_gia`, `ma_phat_sinh`, `ma_xac_nhan_goi` | `PK (ma_dong_hd)` · `UQ* (ma_phat_sinh) khi ([ma_phat_sinh] IS NOT NULL)` · `UQ* (ma_xac_nhan_goi) khi ([ma_xac_nhan_goi] IS NOT NULL)` · `UQ* (ma_hoa_don_phong) khi ([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)` · `FK (ma_hoa_don_phong) → HOA_DON_PHONG(ma_hoa_don_phong)` · `FK (ma_phat_sinh) → PHAT_SINH_CHANG(ma_phat_sinh)` · `FK (ma_xac_nhan_goi) → XAC_NHAN_DON(ma_xac_nhan)` |
| `HOA_DON_TONG` | `ma_hoa_don_tong`, `ma_luot_chung`, `ma_don_rieng`, `ma_giao_dich_thanh_toan`, `luc_lap`, `luc_thanh_toan`, `ma_nv_lap` | `PK (ma_hoa_don_tong)` · `UQ* (ma_luot_chung) khi ma_luot_chung IS NOT NULL` · `UQ* (ma_don_rieng) khi ma_don_rieng IS NOT NULL` · `UQ* (ma_giao_dich_thanh_toan) khi ma_giao_dich_thanh_toan IS NOT NULL` · `FK (ma_luot_chung) → LUOT_LUU_TRU(ma_luot)` · `FK (ma_don_rieng) → DON_DAT_PHONG(ma_don)` · `FK (ma_nv_lap) → NHAN_VIEN(ma_nhan_vien)` |
| `KHOAN_COC` | `ma_coc`, `ma_don`, `ma_giao_dich_coc`, `so_tien_nhan`, `phuong_thuc`, `luc_nhan`, `ma_nv_nhan` | `PK (ma_coc)` · `UQ (ma_giao_dich_coc)` · `FK (ma_don) → DON_DAT_PHONG(ma_don)` · `FK (ma_nv_nhan) → NHAN_VIEN(ma_nhan_vien)` |
| `XU_LY_COC` | `ma_xu_ly_coc`, `ma_coc`, `ma_giao_dich_xu_ly`, `loai_xu_ly`, `so_tien`, `ly_do`, `luc_xu_ly`, `ma_nv_xu_ly`, `ma_xac_nhan`, `ma_hoa_don_tong` | `PK (ma_xu_ly_coc)` · `UQ (ma_giao_dich_xu_ly)` · `FK (ma_hoa_don_tong) → HOA_DON_TONG(ma_hoa_don_tong)` · `FK (ma_coc) → KHOAN_COC(ma_coc)` · `FK (ma_nv_xu_ly) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_xac_nhan) → XAC_NHAN_DON(ma_xac_nhan)` |
| `KHOAN_THU` | `ma_khoan_thu`, `ma_hoa_don_tong`, `ma_thu_goc`, `ma_giao_dich_thu`, `loai_thu`, `so_tien_thu`, `phuong_thuc`, `luc_thu`, `ma_nv_thu`, `ten_ben_tra` | `PK (ma_khoan_thu)` · `UQ (ma_giao_dich_thu)` · `FK (ma_hoa_don_tong) → HOA_DON_TONG(ma_hoa_don_tong)` · `FK (ma_thu_goc) → KHOAN_THU(ma_khoan_thu)` · `FK (ma_nv_thu) → NHAN_VIEN(ma_nhan_vien)` |
| `DIEU_CHINH_HOA_DON` | `ma_dieu_chinh`, `ma_hoa_don_phong`, `so_tien_dieu_chinh`, `ly_do`, `ma_nv_ghi_nhan`, `thoi_diem_ghi_nhan`, `trang_thai`, `ma_nv_duyet`, `thoi_diem_duyet`, `ma_boi_thuong` | `PK (ma_dieu_chinh)` · `FK (ma_boi_thuong) → BOI_THUONG_SU_CO(ma_boi_thuong)` · `FK (ma_hoa_don_phong) → HOA_DON_PHONG(ma_hoa_don_phong)` · `FK (ma_nv_duyet) → NHAN_VIEN(ma_nhan_vien)` · `FK (ma_nv_ghi_nhan) → NHAN_VIEN(ma_nhan_vien)` |

### 5 · Nhân sự và kiểm toán

| Bảng | Cột vật lý theo DDL | Nhóm khóa |
|---|---|---|
| `BO_PHAN` | `ma_bo_phan`, `ten_bo_phan`, `trang_thai` | `PK (ma_bo_phan)` |
| `VAI_TRO` | `ma_vai_tro`, `ten_vai_tro`, `mo_ta` | `PK (ma_vai_tro)` |
| `NHAN_VIEN` | `ma_nhan_vien`, `ho_ten`, `sql_login`, `trang_thai`, `ma_vai_tro`, `ma_bo_phan` | `PK (ma_nhan_vien)` · `UQ* (sql_login) khi ([sql_login] IS NOT NULL)` · `FK (ma_vai_tro) → VAI_TRO(ma_vai_tro)` · `FK (ma_bo_phan) → BO_PHAN(ma_bo_phan)` |
| `NHAT_KY_KIEM_TOAN` | `ma_nhat_ky`, `thoi_diem`, `tai_khoan_thuc_hien`, `ma_nhan_vien`, `ma_khach`, `hanh_dong`, `doi_tuong`, `khoa_ban_ghi`, `truoc_thay_doi`, `sau_thay_doi`, `ma_lien_ket_giao_dich` | `PK (ma_nhat_ky)` · `FK (ma_khach) → KHACH_HANG(ma_khach)` · `FK (ma_nhan_vien) → NHAN_VIEN(ma_nhan_vien)` |

## Thay đổi và cách vận hành

| Gốc 39 bảng | Thiết kế 30 bảng |
|---|---|
| CHI_TIET_HOA_DON_TONG | Đưa FK tổng nullable vào HOA_DON_PHONG. Đăng ký hóa đơn phòng vào tối đa một tổng. |
| VAT_TU, CHUNG_TU_KHO, CHI_TIET_CHUNG_TU_KHO | Bỏ kho và nhánh FK kho của PHAT_SINH_CHANG. Giữ DICH_VU, GOI_LUU_TRU, CHI_TIET_GOI. |
| LICH_SU_LIEN_HE | Bỏ lịch liên hệ và nhánh nhận từ xa. Phản hồi của khách về đích được lưu trong DOI_PHONG. |
| PHAN_CONG_VAI_TRO | Ma_vai_tro bắt buộc trên NHAN_VIEN, bộ phận tùy phân công. Lịch sử đổi quyền ghi nhật ký. |
| PHAN_BO_THU | Mỗi khoản thu thuộc một tổng; hoàn trả trước tham chiếu khoản gốc. Cấn cọc trỏ tổng. |
| YEU_CAU_THAY_DOI và PHUONG_AN_DOI_PHONG | Một DOI_PHONG mỗi lần. Lưu yêu cầu chờ hoặc đúng một đích đã chọn; giữ đổi ngày/hạng và gia hạn. |
| XU_LY_SU_CO | Bộ cột quyết định trên SU_CO_PHONG; mỗi sự cố có tối đa một quyết định chính thức. Bồi thường giữ chứng từ duyệt và căn cứ riêng. |

Tổng giảm 9 bảng. Trình tự chính vẫn là giữ 30 phút → khách đồng ý và đủ cọc → xác nhận → nhận trực tiếp → sử dụng/chuyển phòng → trả thực tế → tất toán. Đơn khác trong lượt tiếp tục theo lịch riêng.

### Kiểm trong giao dịch khi triển khai

1. **Lịch và phiên bản xác nhận.** Lấy khóa đơn và khóa phòng dùng chung cho giữ, xác nhận, di chuyển, bảo trì và trả. Khi ghi xác nhận mới, giải mã đơn từ FK của nguồn, so với đơn đang thao tác, khóa đơn, kiểm số lần kế tiếp và duy nhất của cặp đơn–lần qua `v_XacNhanTheoDon`. Khi áp dụng lần đổi, kiểm đúng đơn, đích đã đồng ý, thời hạn, khả dụng và phòng sạch. Khóa nguồn và giá lịch sử sau khi dùng. Đổi hoặc gia hạn thất bại không thay chặng, lịch và cọc cũ. Đơn gói giữ nguyên chặng tính tiền khi chuyển, ghi phòng thực tế qua bàn giao.
2. **Thanh toán.** Chốt `LUOT_LUU_TRU.che_do_thanh_toan` trước thu. Sau khi chốt, khóa thay đổi, kể cả đã lập tổng nháp. CHUNG dùng `ma_luot_chung`; RIENG dùng `ma_don_rieng`. Khi gắn hóa đơn phòng, suy đơn qua chặng và kiểm HĐ đúng lượt hoặc đúng đơn của tổng. Chỉ lượt đã chốt CHUNG được ghi trả phòng thực tế và giao dọn trước tất toán. Tổng CHUNG có thể còn nháp và chỉ được chốt khi đủ chứng từ và số dư bằng 0. Với RIENG, phải hoàn tiền dư hoặc thu đủ và đưa số dư tổng riêng về 0 trước hoặc trong cùng giao dịch bàn giao, rồi mới hoàn tất trả phòng. Chỉ số nợ tại tổng phản ánh tiền thu/cấn; dòng phí của mỗi đơn giữ nguyên nguồn. Khóa lượt/tổng và chứng từ theo thứ tự ổn định; chặn đổi tập hóa đơn hoặc sửa số chứng từ đã chốt.
3. **Đối soát tiền.** Tính tiền ròng theo giao dịch ghi thu dương và ghi hoàn trừ đi. Xác minh khoản hoàn trỏ tới khoản trả trước của tổng RIENG, đúng người nộp xác minh qua khoản gốc, tổng hoàn không vượt khoản gốc, không sửa tiền gốc; hoàn dư trước/đồng thời chốt. Chỉ cấn khi tổng có ít nhất một hóa đơn phòng của đơn đã đặt cọc. Mức cấn không vượt số dư được phép dùng của khoản cọc và số còn phải thu của tổng tại thời điểm cấn. Với CHUNG, cấn trực tiếp vào tổng, không phân bổ hay kiểm trần theo từng đơn. Với RIENG, tổng chỉ gồm hóa đơn của đơn đó. Áp dụng các quy tắc hoàn hoặc giữ cọc theo BR24, BR25, BR29 và BR31. Ghi thu vào tổng, không sinh khoản thu khi cấn. Khóa theo mã giao dịch để retry trả lại đúng chứng từ. Điều chỉnh sau chốt dùng chứng từ riêng; không sửa dòng tiền gốc.
4. **Nhận muộn.** Dùng giờ Việt Nam `SE Asia Standard Time` theo ngày đến. Lần nhận trực tiếp đầu trước 18:00 không phí. Từ 18:00 đến trước 02:00 hôm sau, kiểm danh mục `NHAN_PHONG_MUON` đã được cấu hình và ghi đúng một phát sinh khi thực sự mở chặng. Chốt giá hiện hành vào phát sinh. Khóa đơn, kiểm lần nhận đầu và ghi nhận cùng giao dịch để tránh thu lặp. Từ đúng 02:00 xử lý no-show, nhả lịch và xử lý cọc. Chưa chốt mức phí; cấu hình trước khi bật.
5. **Sự cố và danh tính.** Quyết định chung trên sự cố không quyết định một đơn duy nhất. Duyệt từng hỗ trợ độc lập. Thủ tục ghi kiểm nhân viên theo danh tính kết nối và vai trò hiện hành. Khi chọn nguồn DOI_PHONG suy đơn qua lần đổi; khi chọn phản hồi cấp đơn suy từ phản hồi. Đơn nhập trực tiếp chỉ dùng khi cần làm rõ nguồn cấp sự cố/lượt và phải cùng lượt nếu nguồn là phản hồi cấp lượt. Hoàn lỗi giao phòng cần căn cứ chính thức và kiểm các phương án khách đã đồng ý hoặc đã từ chối quanh sự cố.
6. **Giá và thời điểm.** Giá báo ở lượt giữ/lần đổi, giá xác nhận, giá chặng và giá dòng hóa đơn là dữ liệu ở từng sự kiện. Giữ quy tắc 0/30/100 và mốc hoàn 48/24 giờ theo giờ đã thông báo. Kỳ có đêm lễ áp dụng chính sách cọc lễ độc lập với cách chọn giá đêm; số đêm lễ bằng thường thì lưu quyền lợi tặng đã xác nhận. Ghi căn cứ dịch vụ tặng tại thời điểm giao và không đưa vào tiền hóa đơn.

DDL cưỡng chế miền giá trị, khóa, FK và các nhánh XOR trong một dòng. Các bước trên mô tả kiểm tra giao dịch cho ứng dụng/thủ tục sau này, gồm khóa nguồn, khóa chế độ, các trần tiền và kiểm ngày/giờ. Các script 002–007 và thủ tục cũ thuộc bản 39 bảng.

## ERD vật lý

Mỗi đường có nhãn FK tương ứng trong DDL. Dấu tùy chọn biểu thị FK nullable; ở nhóm XOR cần đọc thêm CHECK để biết tổ hợp hợp lệ.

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
    HOA_DON_TONG
    KHOAN_THU
    LICH_NGAY_LE
    NHAT_KY_KIEM_TOAN
    PHONG
    DON_DAT_PHONG
    CHANG_LUU_TRU
    HOA_DON_PHONG
    KHOAN_COC
    LUOT_GIU_PHONG
    SU_CO_PHONG
    PHAN_HOI
    VAI_TRO
    VAN_HANH_PHONG
    PHAT_SINH_CHANG
    XAC_NHAN_DON
    CHI_TIET_HOA_DON_PHONG
    XU_LY_COC
    BOI_THUONG_SU_CO
    DIEU_CHINH_HOA_DON
    DOI_PHONG
    HANG_PHONG ||..o{ GOI_LUU_TRU : FK_GOI_LUU_TRU_HANG_PHONG
    DICH_VU ||..o{ CHI_TIET_GOI : FK_CHI_TIET_GOI_DICH_VU
    GOI_LUU_TRU ||..o{ CHI_TIET_GOI : FK_CHI_TIET_GOI_GOI_LUU_TRU
    KHACH_HANG ||..o{ LUOT_LUU_TRU : FK_LUOT_LUU_TRU_KHACH_HANG
    VAI_TRO ||..o{ NHAN_VIEN : FK_NV_VAI_TRO
    BO_PHAN o|..o{ NHAN_VIEN : FK_NV_BO_PHAN
    HANG_PHONG ||..o{ BANG_GIA_PHONG : FK_BANG_GIA_PHONG_HANG
    NHAN_VIEN ||..o{ BANG_GIA_PHONG : FK_BANG_GIA_PHONG_NV_CAP_NHAT
    LUOT_LUU_TRU o|..o| HOA_DON_TONG : FK_HDT_LUOT
    DON_DAT_PHONG o|..o| HOA_DON_TONG : FK_HDT_DON
    NHAN_VIEN ||..o{ HOA_DON_TONG : FK_HDT_NV
    HOA_DON_TONG o|..o{ KHOAN_THU : FK_THU_HDT
    KHOAN_THU o|..o{ KHOAN_THU : FK_THU_GOC
    NHAN_VIEN ||..o{ KHOAN_THU : FK_THU_NV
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
    HOA_DON_TONG o|..o{ HOA_DON_PHONG : FK_HDP_HDT
    DON_DAT_PHONG ||..o{ KHOAN_COC : FK_KHOAN_COC_DON
    NHAN_VIEN ||..o{ KHOAN_COC : FK_KHOAN_COC_NV_NHAN
    DON_DAT_PHONG ||..o{ LUOT_GIU_PHONG : FK_LUOT_GIU_PHONG_DON_DAT_PHONG
    GOI_LUU_TRU o|..o{ LUOT_GIU_PHONG : FK_LUOT_GIU_PHONG_GOI
    NHAN_VIEN ||..o{ LUOT_GIU_PHONG : FK_LUOT_GIU_PHONG_NHAN_VIEN
    PHONG ||..o{ LUOT_GIU_PHONG : FK_LUOT_GIU_PHONG_PHONG
    NHAN_VIEN ||..o{ SU_CO_PHONG : FK_SU_CO_PHONG_NHAN_VIEN
    PHONG ||..o{ SU_CO_PHONG : FK_SU_CO_PHONG_PHONG
    NHAN_VIEN o|..o{ SU_CO_PHONG : FK_SU_CO_NV_QUYET_DINH
    DON_DAT_PHONG o|..o{ PHAN_HOI : FK_PHAN_HOI_DON
    LUOT_LUU_TRU o|..o{ PHAN_HOI : FK_PHAN_HOI_LUOT
    NHAN_VIEN o|..o{ PHAN_HOI : FK_PHAN_HOI_NV_XU_LY
    SU_CO_PHONG o|..o{ PHAN_HOI : FK_PHAN_HOI_SU_CO
    VAN_HANH_PHONG o|..o| VAN_HANH_PHONG : FK_VAN_HANH_PHONG_BAN_GIAO
    CHANG_LUU_TRU o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_CHANG
    CHANG_LUU_TRU o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_CHANG_DICH
    NHAN_VIEN o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_NV_HOAN_TAT
    NHAN_VIEN ||..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_NV_LAP
    NHAN_VIEN o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_NV_PHU_TRACH
    PHONG o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_PHONG
    PHONG o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_PHONG_DICH
    SU_CO_PHONG o|..o{ VAN_HANH_PHONG : FK_VAN_HANH_PHONG_SU_CO
    CHANG_LUU_TRU ||..o{ PHAT_SINH_CHANG : FK_PHAT_SINH_CHANG_CHANG
    DICH_VU ||..o{ PHAT_SINH_CHANG : FK_PHAT_SINH_CHANG_DICH_VU
    NHAN_VIEN ||..o{ PHAT_SINH_CHANG : FK_PHAT_SINH_CHANG_NHAN_VIEN
    GOI_LUU_TRU o|..o{ XAC_NHAN_DON : FK_XAC_NHAN_DON_GOI
    NHAN_VIEN ||..o{ XAC_NHAN_DON : FK_XAC_NHAN_DON_NHAN_VIEN
    LUOT_GIU_PHONG o|..o| XAC_NHAN_DON : FK_XAC_NHAN_GIU
    DOI_PHONG o|..o| XAC_NHAN_DON : FK_XAC_NHAN_DOI
    HOA_DON_PHONG ||..o{ CHI_TIET_HOA_DON_PHONG : FK_CHI_TIET_HOA_DON_PHONG_HOA_DON
    PHAT_SINH_CHANG o|..o| CHI_TIET_HOA_DON_PHONG : FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH
    XAC_NHAN_DON o|..o| CHI_TIET_HOA_DON_PHONG : FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI
    HOA_DON_TONG o|..o{ XU_LY_COC : FK_XU_LY_COC_HOA_DON_TONG
    KHOAN_COC ||..o{ XU_LY_COC : FK_XU_LY_COC_KHOAN_COC
    NHAN_VIEN ||..o{ XU_LY_COC : FK_XU_LY_COC_NV_XU_LY
    XAC_NHAN_DON o|..o{ XU_LY_COC : FK_XU_LY_COC_XAC_NHAN
    DON_DAT_PHONG o|..o{ BOI_THUONG_SU_CO : FK_BOI_THUONG_SU_CO_DON
    NHAN_VIEN o|..o{ BOI_THUONG_SU_CO : FK_BOI_THUONG_SU_CO_NV_DUYET
    PHAN_HOI o|..o{ BOI_THUONG_SU_CO : FK_BOI_THUONG_SU_CO_PHAN_HOI
    SU_CO_PHONG o|..o{ BOI_THUONG_SU_CO : FK_BT_SU_CO
    DOI_PHONG o|..o{ BOI_THUONG_SU_CO : FK_BT_DOI
    BOI_THUONG_SU_CO o|..o{ DIEU_CHINH_HOA_DON : FK_DIEU_CHINH_HOA_DON_BOI_THUONG
    HOA_DON_PHONG ||..o{ DIEU_CHINH_HOA_DON : FK_DIEU_CHINH_HOA_DON_HOA_DON
    NHAN_VIEN o|..o{ DIEU_CHINH_HOA_DON : FK_DIEU_CHINH_HOA_DON_NV_DUYET
    NHAN_VIEN ||..o{ DIEU_CHINH_HOA_DON : FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN
    DON_DAT_PHONG ||..o{ DOI_PHONG : FK_DOI_DON
    SU_CO_PHONG o|..o{ DOI_PHONG : FK_DOI_SU_CO
    PHONG o|..o{ DOI_PHONG : FK_DOI_PHONG_DICH
    GOI_LUU_TRU o|..o{ DOI_PHONG : FK_DOI_GOI
    NHAN_VIEN o|..o{ DOI_PHONG : FK_DOI_NV_BAO
    NHAN_VIEN o|..o{ DOI_PHONG : FK_DOI_NV_XU_LY
```

## DDL SQL Server

```sql
-- Chạy nguyên khối trong cơ sở dữ liệu người dùng đã tạo và còn trống.
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_ID() <= 4 OR EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped=0)
    THROW 55000, N'Chọn cơ sở dữ liệu người dùng trống.', 1;

BEGIN TRY
BEGIN TRAN;

CREATE TABLE dbo.BO_PHAN (
    [ma_bo_phan] [int] IDENTITY(1,1) NOT NULL,
    [ten_bo_phan] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_BO_PHAN] PRIMARY KEY CLUSTERED (	[ma_bo_phan] ASC)
);

CREATE TABLE dbo.DICH_VU (
    [ma_dich_vu] [int] IDENTITY(1,1) NOT NULL,
    [ten_dich_vu] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [don_vi_tinh] [nvarchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [co_tinh_phi] [bit] NOT NULL,
    [gia_hien_hanh] [decimal](19, 0) NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nghiep_vu] varchar(32) NULL,
    CONSTRAINT [PK_DICH_VU] PRIMARY KEY CLUSTERED (	[ma_dich_vu] ASC),
    CONSTRAINT [CK_DICH_VU_gia] CHECK  (([gia_hien_hanh] IS NULL OR [gia_hien_hanh]>=(0))),
    CONSTRAINT [CK_DICH_VU_gia_khi_tinh_phi] CHECK  (([co_tinh_phi]=(0) OR [gia_hien_hanh] IS NOT NULL)),
    CONSTRAINT CK_DICH_VU_NHAN_MUON CHECK (ma_nghiep_vu <> 'NHAN_PHONG_MUON' OR co_tinh_phi=1)
);

CREATE TABLE dbo.HANG_PHONG (
    [ma_hang] [int] IDENTITY(1,1) NOT NULL,
    [ten_hang] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_HANG_PHONG] PRIMARY KEY CLUSTERED (	[ma_hang] ASC),
    CONSTRAINT [CK_HANG_PHONG_trang_thai] CHECK  (([trang_thai]='NGUNG_BAN' OR [trang_thai]='MO_BAN'))
);

CREATE TABLE dbo.GOI_LUU_TRU (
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
    CONSTRAINT [CK_GOI_LUU_TRU_so_dem] CHECK  (([so_dem_co_dinh] IS NULL OR [so_dem_co_dinh]>(0)))
);

CREATE TABLE dbo.CHI_TIET_GOI (
    [ma_goi] [int] NOT NULL,
    [ma_dich_vu] [int] NOT NULL,
    [so_luong_kem] [decimal](12, 3) NULL,
    CONSTRAINT [PK_CHI_TIET_GOI] PRIMARY KEY CLUSTERED (	[ma_goi] ASC,
    [ma_dich_vu] ASC),
    CONSTRAINT [CK_CHI_TIET_GOI_so_luong] CHECK  (([so_luong_kem] IS NULL OR [so_luong_kem]>(0)))
);

CREATE TABLE dbo.KHACH_HANG (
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

CREATE TABLE dbo.LUOT_LUU_TRU (
    [ma_luot] [int] IDENTITY(1,1) NOT NULL,
    [ma_khach] [int] NOT NULL,
    [che_do_thanh_toan] varchar(5) NULL,
    CONSTRAINT [PK_LUOT_LUU_TRU] PRIMARY KEY CLUSTERED (	[ma_luot] ASC),
    CONSTRAINT CK_LUOT_che_do CHECK (che_do_thanh_toan IN ('CHUNG','RIENG'))
);

CREATE TABLE dbo.NHAN_VIEN (
    [ma_nhan_vien] [int] IDENTITY(1,1) NOT NULL,
    [ho_ten] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [sql_login] [sysname] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_vai_tro] int NOT NULL,
    [ma_bo_phan] int NULL,
    CONSTRAINT [PK_NHAN_VIEN] PRIMARY KEY CLUSTERED (	[ma_nhan_vien] ASC),
    CONSTRAINT [CK_NHAN_VIEN_trang_thai] CHECK  (([trang_thai]='VO_HIEU' OR [trang_thai]='HOAT_DONG'))
);

CREATE TABLE dbo.BANG_GIA_PHONG (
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
    CONSTRAINT [CK_BANG_GIA_PHONG_loai_dem] CHECK  (([loai_dem]='LE' OR [loai_dem]='THUONG'))
);

CREATE TABLE dbo.HOA_DON_TONG (
    [ma_hoa_don_tong] int IDENTITY(1,1) NOT NULL,
    [ma_luot_chung] int NULL,
    [ma_don_rieng] int NULL,
    [ma_giao_dich_thanh_toan] varchar(100) NULL,
    [luc_lap] datetime2(0) NOT NULL,
    [luc_thanh_toan] datetime2(0) NULL,
    [ma_nv_lap] int NOT NULL,
    CONSTRAINT PK_HOA_DON_TONG PRIMARY KEY (ma_hoa_don_tong),
    CONSTRAINT CK_HDT_nguon CHECK ((ma_luot_chung IS NULL AND ma_don_rieng IS NOT NULL) OR (ma_luot_chung IS NOT NULL AND ma_don_rieng IS NULL)),
    CONSTRAINT CK_HDT_chot CHECK ((luc_thanh_toan IS NULL AND ma_giao_dich_thanh_toan IS NULL) OR
        (luc_thanh_toan IS NOT NULL AND luc_thanh_toan >= luc_lap AND ma_giao_dich_thanh_toan IS NOT NULL AND LEN(ma_giao_dich_thanh_toan)>0))
);

CREATE TABLE dbo.KHOAN_THU (
    [ma_khoan_thu] int IDENTITY(1,1) NOT NULL,
    [ma_hoa_don_tong] int NULL,
    [ma_thu_goc] int NULL,
    [ma_giao_dich_thu] varchar(100) NOT NULL,
    [loai_thu] varchar(24) NOT NULL,
    [so_tien_thu] decimal(19,0) NOT NULL,
    [phuong_thuc] varchar(24) NOT NULL,
    [luc_thu] datetime2(0) NOT NULL,
    [ma_nv_thu] int NOT NULL,
    [ten_ben_tra] nvarchar(150) NULL,
    CONSTRAINT PK_KHOAN_THU PRIMARY KEY (ma_khoan_thu),
    CONSTRAINT UQ_KHOAN_THU_giao_dich UNIQUE (ma_giao_dich_thu),
    CONSTRAINT CK_THU_nguon CHECK ((loai_thu IN ('TRA_TRUOC','THU_KHI_THANH_TOAN') AND ma_hoa_don_tong IS NOT NULL AND ma_thu_goc IS NULL) OR
        (loai_thu='HOAN_THU_TRUOC' AND ma_hoa_don_tong IS NULL AND ma_thu_goc IS NOT NULL AND ma_thu_goc<>ma_khoan_thu AND ten_ben_tra IS NULL)),
    CONSTRAINT CK_THU_gia_tri CHECK (so_tien_thu>0 AND LEN(ma_giao_dich_thu)>0 AND phuong_thuc IN ('TIEN_MAT','CHUYEN_KHOAN','THE'))
);

CREATE TABLE dbo.LICH_NGAY_LE (
    [ngay_le] [date] NOT NULL,
    [ten_dip_le] [nvarchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [nguon_lich] [nvarchar](250) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_xac_nhan] [int] NOT NULL,
    [luc_xac_nhan] [datetime2](0) NOT NULL,
    CONSTRAINT [PK_LICH_NGAY_LE] PRIMARY KEY CLUSTERED (	[ngay_le] ASC)
);

CREATE TABLE dbo.NHAT_KY_KIEM_TOAN (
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
    CONSTRAINT [CK_NHAT_KY_KIEM_TOAN_nguoi_thuc_hien] CHECK  (([ma_nhan_vien] IS NULL OR [ma_khach] IS NULL))
);

CREATE TABLE dbo.PHONG (
    [ma_phong] [int] IDENTITY(1,1) NOT NULL,
    [so_phong] [nvarchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_hang] [int] NOT NULL,
    [trang_thai_kinh_doanh] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    CONSTRAINT [PK_PHONG] PRIMARY KEY CLUSTERED (	[ma_phong] ASC),
    CONSTRAINT [UQ_PHONG_so_phong] UNIQUE NONCLUSTERED (	[so_phong] ASC),
    CONSTRAINT [CK_PHONG_trang_thai_kinh_doanh] CHECK  (([trang_thai_kinh_doanh]='NGUNG_KINH_DOANH' OR [trang_thai_kinh_doanh]='DANG_KINH_DOANH'))
);

CREATE TABLE dbo.DON_DAT_PHONG (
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
    CONSTRAINT [CK_DON_DAT_PHONG_trang_thai] CHECK  (([trang_thai]='NO_SHOW' OR [trang_thai]='DA_HUY' OR [trang_thai]='DA_TRA' OR [trang_thai]='DANG_O' OR [trang_thai]='DA_XAC_NHAN' OR [trang_thai]='CHO_LE_TAN_XAC_NHAN' OR [trang_thai]='CHO_KHACH_XAC_NHAN' OR [trang_thai]='CHO_XEP'))
);

CREATE TABLE dbo.CHANG_LUU_TRU (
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
    CONSTRAINT [CK_CHANG_LUU_TRU_bat_dau] CHECK  (([hinh_thuc_bat_dau]='CHUYEN_PHONG' OR [hinh_thuc_bat_dau]='TRUC_TIEP' OR [hinh_thuc_bat_dau]='GIA_HAN' AND ([gio_ra_thuc_te] IS NOT NULL OR [tu_dem]<[den_dem]))),
    CONSTRAINT [CK_CHANG_LUU_TRU_don_gia] CHECK  (([don_gia_ap_dung] IS NULL OR [don_gia_ap_dung]>=(0))),
    CONSTRAINT [CK_CHANG_LUU_TRU_ky_o] CHECK  (([tu_dem]<=[den_dem])),
    CONSTRAINT [CK_CHANG_LUU_TRU_trang_thai] CHECK  (([gio_ra_thuc_te] IS NULL AND [ma_nv_dong] IS NULL OR [gio_ra_thuc_te] IS NOT NULL AND [gio_ra_thuc_te]>=[gio_vao_thuc_te] AND [ma_nv_dong] IS NOT NULL))
);

CREATE TABLE dbo.HOA_DON_PHONG (
    [ma_hoa_don_phong] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
    [luc_lap] [datetime2](0) NOT NULL,
    [ma_nv_chot] [int] NULL,
    [luc_chot] [datetime2](0) NULL,
    [ma_hoa_don_tong] int NULL,
    CONSTRAINT [PK_HOA_DON_PHONG] PRIMARY KEY CLUSTERED (	[ma_hoa_don_phong] ASC),
    CONSTRAINT [UQ_HOA_DON_PHONG_ma_chang] UNIQUE NONCLUSTERED (	[ma_chang] ASC),
    CONSTRAINT [CK_HOA_DON_PHONG_chot] CHECK  (([ma_nv_chot] IS NULL AND [luc_chot] IS NULL OR [ma_nv_chot] IS NOT NULL AND [luc_chot] IS NOT NULL AND [luc_chot]>=[luc_lap]))
);

CREATE TABLE dbo.KHOAN_COC (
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
    CONSTRAINT [CK_KHOAN_COC_so_tien] CHECK  (([so_tien_nhan]>(0)))
);

CREATE TABLE dbo.LUOT_GIU_PHONG (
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
    CONSTRAINT [CK_LUOT_GIU_PHONG_xac_nhan_dat] CHECK  (([ly_do_ket_thuc] IS NULL OR [ly_do_ket_thuc]<>'XAC_NHAN_DAT' OR [luc_khach_dong_y] IS NOT NULL))
);

CREATE TABLE dbo.SU_CO_PHONG (
    [ma_su_co] [int] IDENTITY(1,1) NOT NULL,
    [ma_phong] [int] NOT NULL,
    [ma_nv_ghi_nhan] [int] NOT NULL,
    [thoi_diem_ghi_nhan] [datetime2](0) NOT NULL,
    [mo_ta] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](24) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [ma_nv_quyet_dinh] int NULL,
    [luc_quyet_dinh] datetime2(0) NULL,
    [noi_dung_quyet_dinh] nvarchar(2000) NULL,
    CONSTRAINT [PK_SU_CO_PHONG] PRIMARY KEY CLUSTERED (	[ma_su_co] ASC),
    CONSTRAINT CK_SU_CO_QUYET_DINH CHECK ((ma_nv_quyet_dinh IS NULL AND luc_quyet_dinh IS NULL AND noi_dung_quyet_dinh IS NULL) OR
        (ma_nv_quyet_dinh IS NOT NULL AND luc_quyet_dinh IS NOT NULL AND noi_dung_quyet_dinh IS NOT NULL AND LEN(noi_dung_quyet_dinh)>0 AND luc_quyet_dinh>=thoi_diem_ghi_nhan))
);

CREATE TABLE dbo.PHAN_HOI (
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
    CONSTRAINT [CK_PHAN_HOI_trang_thai_xu_ly] CHECK ((luc_tiep_nhan IS NULL AND ma_nv_xu_ly IS NULL AND ket_qua_xu_ly IS NULL AND luc_ket_thuc IS NULL) OR (luc_tiep_nhan IS NOT NULL AND ma_nv_xu_ly IS NOT NULL AND luc_tiep_nhan>=luc_gui AND ((luc_ket_thuc IS NULL AND ket_qua_xu_ly IS NULL) OR (luc_ket_thuc IS NOT NULL AND luc_ket_thuc>=luc_tiep_nhan AND ket_qua_xu_ly IS NOT NULL AND LEN(ket_qua_xu_ly)>0))))
);

CREATE TABLE dbo.VAI_TRO (
    [ma_vai_tro] [int] IDENTITY(1,1) NOT NULL,
    [ten_vai_tro] [nvarchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [mo_ta] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    CONSTRAINT [PK_VAI_TRO] PRIMARY KEY CLUSTERED (	[ma_vai_tro] ASC)
);

CREATE TABLE dbo.VAN_HANH_PHONG (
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
    CONSTRAINT [CK_VAN_HANH_PHONG_trang_thai_ban_giao] CHECK  (([ma_chang] IS NULL OR [trang_thai] IS NULL AND [luc_hoan_tat] IS NULL))
);

CREATE TABLE dbo.PHAT_SINH_CHANG (
    [ma_phat_sinh] [int] IDENTITY(1,1) NOT NULL,
    [ma_chang] [int] NOT NULL,
    [ma_dich_vu] [int] NOT NULL,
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
    CONSTRAINT [CK_PHAT_SINH_CHANG_quyen_loi_goi] CHECK  (([thuoc_goi]=(0) OR [ma_dich_vu] IS NOT NULL AND [tinh_phi]=(0))),
    CONSTRAINT [CK_PHAT_SINH_CHANG_xac_nhan] CHECK  ((([trang_thai]<>'DA_XAC_NHAN' OR [luc_xac_nhan] IS NOT NULL) AND ([luc_xac_nhan] IS NULL OR [luc_xac_nhan]>=[thoi_diem_su_dung])))
);

CREATE TABLE dbo.XAC_NHAN_DON (
    [ma_xac_nhan] [int] IDENTITY(1,1) NOT NULL,
    [lan_xac_nhan] [int] NOT NULL,
    [ma_giu] [int] NULL,
    [ma_doi_phong] [int] NULL,
    [luc_xac_nhan] [datetime2](0) NOT NULL,
    [ma_nv_xac_nhan] [int] NOT NULL,
    [gio_check_in_thong_bao] [datetime2](0) NOT NULL,
    [ma_goi] [int] NULL,
    [don_gia_dem_chot] [decimal](19, 0) NULL,
    [tong_gia_chot] [decimal](19, 0) NOT NULL,
    [muc_coc_chot] [decimal](19, 0) NOT NULL,
    [tang_dich_vu] bit NOT NULL DEFAULT (0),
    CONSTRAINT [PK_XAC_NHAN_DON] PRIMARY KEY CLUSTERED (	[ma_xac_nhan] ASC),
    CONSTRAINT [CK_XAC_NHAN_DON_don_gia_dem] CHECK  (([don_gia_dem_chot] IS NULL OR [don_gia_dem_chot]>=(0))),
    CONSTRAINT [CK_XAC_NHAN_DON_nguon] CHECK  (([lan_xac_nhan]=(1) AND [ma_giu] IS NOT NULL AND [ma_doi_phong] IS NULL OR [lan_xac_nhan]>(1) AND [ma_giu] IS NULL AND [ma_doi_phong] IS NOT NULL)),
    CONSTRAINT [CK_XAC_NHAN_DON_tien_coc] CHECK  (([muc_coc_chot]>=(0) AND [muc_coc_chot]<=[tong_gia_chot])),
    CONSTRAINT CK_XAC_NHAN_QUYEN_LOI CHECK (tang_dich_vu=0 OR ma_goi IS NULL),
    CONSTRAINT CK_XAC_NHAN_GIA CHECK ((ma_goi IS NOT NULL AND don_gia_dem_chot IS NULL) OR (ma_goi IS NULL AND don_gia_dem_chot IS NOT NULL))
);

CREATE TABLE dbo.CHI_TIET_HOA_DON_PHONG (
    [ma_dong_hd] [int] IDENTITY(1,1) NOT NULL,
    [ma_hoa_don_phong] [int] NOT NULL,
    [dien_giai] [nvarchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_luong] [decimal](12, 3) NOT NULL,
    [don_gia] [decimal](19, 0) NOT NULL,
    [ma_phat_sinh] [int] NULL,
    [ma_xac_nhan_goi] [int] NULL,
    CONSTRAINT [PK_CHI_TIET_HOA_DON_PHONG] PRIMARY KEY CLUSTERED (	[ma_dong_hd] ASC),
    CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_gia_va_so_luong] CHECK  (([so_luong]>(0) AND [don_gia]>=(0))),
    CONSTRAINT [CK_CHI_TIET_HOA_DON_PHONG_nguon] CHECK  (([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL AND [so_luong]=floor([so_luong]) OR [ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NOT NULL AND [so_luong]=(1) OR [ma_phat_sinh] IS NOT NULL AND [ma_xac_nhan_goi] IS NULL))
);

CREATE TABLE dbo.XU_LY_COC (
    [ma_xu_ly_coc] [int] IDENTITY(1,1) NOT NULL,
    [ma_coc] [int] NOT NULL,
    [ma_giao_dich_xu_ly] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [loai_xu_ly] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [so_tien] [decimal](19, 0) NOT NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [luc_xu_ly] [datetime2](0) NOT NULL,
    [ma_nv_xu_ly] [int] NOT NULL,
    [ma_xac_nhan] [int] NULL,
    [ma_hoa_don_tong] [int] NULL,
    CONSTRAINT [PK_XU_LY_COC] PRIMARY KEY CLUSTERED (	[ma_xu_ly_coc] ASC),
    CONSTRAINT [UQ_XU_LY_COC_giao_dich] UNIQUE NONCLUSTERED (	[ma_giao_dich_xu_ly] ASC),
    CONSTRAINT [CK_XU_LY_COC_giao_dich] CHECK  ((len([ma_giao_dich_xu_ly])>(0))),
    CONSTRAINT [CK_XU_LY_COC_hoa_don] CHECK  (([loai_xu_ly]='CAN_TRU' AND [ma_hoa_don_tong] IS NOT NULL OR ([loai_xu_ly]='GIU_LAI' OR [loai_xu_ly]='HOAN') AND [ma_hoa_don_tong] IS NULL)),
    CONSTRAINT [CK_XU_LY_COC_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT [CK_XU_LY_COC_so_tien] CHECK  (([so_tien]>(0)))
);

CREATE TABLE dbo.BOI_THUONG_SU_CO (
    [ma_boi_thuong] [int] IDENTITY(1,1) NOT NULL,
    [ma_phan_hoi] [int] NULL,
    [ma_don_truc_tiep] [int] NULL,
    [loai_ho_tro] [varchar](12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [gia_tri] [decimal](19, 0) NOT NULL,
    [ma_voucher] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [ly_do] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
    [trang_thai] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BOI_THUONG_SU_CO_trang_thai]  DEFAULT ('CHO_DUYET'),
    [ma_nv_duyet] [int] NULL,
    [luc_duyet] [datetime2](0) NULL,
    [ma_su_co] int NULL,
    [ma_doi_phong] int NULL,
    CONSTRAINT [PK_BOI_THUONG_SU_CO] PRIMARY KEY CLUSTERED (	[ma_boi_thuong] ASC),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_duyet] CHECK  (([trang_thai]='CHO_DUYET' AND [ma_nv_duyet] IS NULL AND [luc_duyet] IS NULL OR ([trang_thai]='TU_CHOI' OR [trang_thai]='DA_DUYET') AND [ma_nv_duyet] IS NOT NULL AND [luc_duyet] IS NOT NULL)),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_gia_tri] CHECK  (([gia_tri]>(0))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_loai] CHECK  (([loai_ho_tro]='BOI_THUONG' AND [ma_voucher] IS NULL OR [loai_ho_tro]='VOUCHER' AND ([ma_voucher] IS NULL OR len([ma_voucher])>(0)) AND ([trang_thai]<>'DA_DUYET' OR [ma_voucher] IS NOT NULL))),
    CONSTRAINT [CK_BOI_THUONG_SU_CO_ly_do] CHECK  ((len([ly_do])>(0))),
    CONSTRAINT CK_BT_MOT_CAN_CU CHECK ((CASE WHEN ma_su_co IS NULL THEN 0 ELSE 1 END + CASE WHEN ma_doi_phong IS NULL THEN 0 ELSE 1 END + CASE WHEN ma_phan_hoi IS NULL THEN 0 ELSE 1 END)=1
        AND (ma_doi_phong IS NULL OR ma_don_truc_tiep IS NULL))
);

CREATE TABLE dbo.DIEU_CHINH_HOA_DON (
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
    CONSTRAINT [CK_DIEU_CHINH_HOA_DON_so_tien] CHECK  (([so_tien_dieu_chinh]<>(0)))
);

CREATE TABLE dbo.DOI_PHONG (
    [ma_doi_phong] int IDENTITY(1,1) NOT NULL,
    [ma_don] int NOT NULL,
    [ma_su_co] int NULL,
    [loai_yeu_cau] varchar(24) NOT NULL,
    [mo_ta_nhu_cau] nvarchar(1000) NULL,
    [luc_tao] datetime2(0) NOT NULL,
    [ma_phong_dich] int NULL,
    [tu_ngay] date NULL,
    [den_ngay] date NULL,
    [ma_goi] int NULL,
    [don_gia_dem_bao] decimal(19,0) NULL,
    [gia_goi_bao] decimal(19,0) NULL,
    [ma_nv_bao] int NULL,
    [luc_bao] datetime2(0) NULL,
    [phan_hoi] varchar(10) NULL,
    [luc_phan_hoi] datetime2(0) NULL,
    [ket_qua] varchar(16) NULL,
    [ma_nv_xu_ly] int NULL,
    [luc_xu_ly] datetime2(0) NULL,
    [ly_do_that_bai] nvarchar(1000) NULL,
    CONSTRAINT PK_DOI_PHONG PRIMARY KEY (ma_doi_phong),
    CONSTRAINT CK_DOI_LOAI CHECK (loai_yeu_cau IN ('DOI_PHONG','DOI_NGAY','DOI_HANG','DOI_NHIEU_THONG_TIN','GIA_HAN')),
    CONSTRAINT CK_DOI_DICH CHECK (
        (ma_phong_dich IS NULL AND tu_ngay IS NULL AND den_ngay IS NULL AND ma_goi IS NULL AND don_gia_dem_bao IS NULL AND gia_goi_bao IS NULL AND ma_nv_bao IS NULL AND luc_bao IS NULL)
        OR (ma_phong_dich IS NOT NULL AND tu_ngay IS NOT NULL AND den_ngay IS NOT NULL AND tu_ngay<den_ngay AND ma_nv_bao IS NOT NULL AND luc_bao IS NOT NULL AND luc_bao>=luc_tao
            AND ((ma_goi IS NULL AND don_gia_dem_bao IS NOT NULL AND don_gia_dem_bao>=0 AND gia_goi_bao IS NULL) OR
                 (ma_goi IS NOT NULL AND don_gia_dem_bao IS NULL AND gia_goi_bao IS NOT NULL AND gia_goi_bao>=0)))),
    CONSTRAINT CK_DOI_PHAN_HOI CHECK ((phan_hoi IS NULL AND luc_phan_hoi IS NULL) OR
        (phan_hoi IS NOT NULL AND phan_hoi IN ('DONG_Y','TU_CHOI') AND luc_phan_hoi IS NOT NULL AND luc_bao IS NOT NULL AND luc_phan_hoi>=luc_bao)),
    CONSTRAINT CK_DOI_KET_QUA CHECK (
        (ket_qua IS NULL AND ma_nv_xu_ly IS NULL AND luc_xu_ly IS NULL AND ly_do_that_bai IS NULL)
        OR (ket_qua IS NOT NULL AND ma_nv_xu_ly IS NOT NULL AND luc_xu_ly IS NOT NULL AND luc_xu_ly>=luc_tao
            AND (luc_bao IS NULL OR luc_xu_ly>=luc_bao) AND (luc_phan_hoi IS NULL OR luc_xu_ly>=luc_phan_hoi)
            AND ((ket_qua='DA_AP_DUNG' AND phan_hoi IS NOT NULL AND phan_hoi='DONG_Y' AND ly_do_that_bai IS NULL)
                 OR (ket_qua='KHONG_AP_DUNG' AND ly_do_that_bai IS NOT NULL AND LEN(ly_do_that_bai)>0))))
);

ALTER TABLE dbo.GOI_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_GOI_LUU_TRU_HANG_PHONG] FOREIGN KEY ([ma_hang]) REFERENCES dbo.HANG_PHONG ([ma_hang]);
ALTER TABLE dbo.CHI_TIET_GOI WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_GOI_DICH_VU] FOREIGN KEY ([ma_dich_vu]) REFERENCES dbo.DICH_VU ([ma_dich_vu]);
ALTER TABLE dbo.CHI_TIET_GOI WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_GOI_GOI_LUU_TRU] FOREIGN KEY ([ma_goi]) REFERENCES dbo.GOI_LUU_TRU ([ma_goi]);
ALTER TABLE dbo.LUOT_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_LUOT_LUU_TRU_KHACH_HANG] FOREIGN KEY ([ma_khach]) REFERENCES dbo.KHACH_HANG ([ma_khach]);
ALTER TABLE dbo.NHAN_VIEN WITH CHECK ADD CONSTRAINT [FK_NV_VAI_TRO] FOREIGN KEY (ma_vai_tro) REFERENCES dbo.VAI_TRO (ma_vai_tro);
ALTER TABLE dbo.NHAN_VIEN WITH CHECK ADD CONSTRAINT [FK_NV_BO_PHAN] FOREIGN KEY (ma_bo_phan) REFERENCES dbo.BO_PHAN (ma_bo_phan);
ALTER TABLE dbo.BANG_GIA_PHONG WITH CHECK ADD CONSTRAINT [FK_BANG_GIA_PHONG_HANG] FOREIGN KEY ([ma_hang]) REFERENCES dbo.HANG_PHONG ([ma_hang]);
ALTER TABLE dbo.BANG_GIA_PHONG WITH CHECK ADD CONSTRAINT [FK_BANG_GIA_PHONG_NV_CAP_NHAT] FOREIGN KEY ([ma_nv_cap_nhat]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.HOA_DON_TONG WITH CHECK ADD CONSTRAINT [FK_HDT_LUOT] FOREIGN KEY (ma_luot_chung) REFERENCES dbo.LUOT_LUU_TRU (ma_luot);
ALTER TABLE dbo.HOA_DON_TONG WITH CHECK ADD CONSTRAINT [FK_HDT_DON] FOREIGN KEY (ma_don_rieng) REFERENCES dbo.DON_DAT_PHONG (ma_don);
ALTER TABLE dbo.HOA_DON_TONG WITH CHECK ADD CONSTRAINT [FK_HDT_NV] FOREIGN KEY (ma_nv_lap) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);
ALTER TABLE dbo.KHOAN_THU WITH CHECK ADD CONSTRAINT [FK_THU_HDT] FOREIGN KEY (ma_hoa_don_tong) REFERENCES dbo.HOA_DON_TONG (ma_hoa_don_tong);
ALTER TABLE dbo.KHOAN_THU WITH CHECK ADD CONSTRAINT [FK_THU_GOC] FOREIGN KEY (ma_thu_goc) REFERENCES dbo.KHOAN_THU (ma_khoan_thu);
ALTER TABLE dbo.KHOAN_THU WITH CHECK ADD CONSTRAINT [FK_THU_NV] FOREIGN KEY (ma_nv_thu) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);
ALTER TABLE dbo.LICH_NGAY_LE WITH CHECK ADD CONSTRAINT [FK_LICH_NGAY_LE_NV_XAC_NHAN] FOREIGN KEY ([ma_nv_xac_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.NHAT_KY_KIEM_TOAN WITH CHECK ADD CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_KHACH] FOREIGN KEY ([ma_khach]) REFERENCES dbo.KHACH_HANG ([ma_khach]);
ALTER TABLE dbo.NHAT_KY_KIEM_TOAN WITH CHECK ADD CONSTRAINT [FK_NHAT_KY_KIEM_TOAN_NHAN_VIEN] FOREIGN KEY ([ma_nhan_vien]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.PHONG WITH CHECK ADD CONSTRAINT [FK_PHONG_HANG_PHONG] FOREIGN KEY ([ma_hang]) REFERENCES dbo.HANG_PHONG ([ma_hang]);
ALTER TABLE dbo.DON_DAT_PHONG WITH CHECK ADD CONSTRAINT [FK_DON_DAT_PHONG_HANG_PHONG] FOREIGN KEY ([ma_hang]) REFERENCES dbo.HANG_PHONG ([ma_hang]);
ALTER TABLE dbo.DON_DAT_PHONG WITH CHECK ADD CONSTRAINT [FK_DON_DAT_PHONG_LUOT_LUU_TRU] FOREIGN KEY ([ma_luot]) REFERENCES dbo.LUOT_LUU_TRU ([ma_luot]);
ALTER TABLE dbo.DON_DAT_PHONG WITH CHECK ADD CONSTRAINT [FK_DON_DAT_PHONG_NHAN_VIEN] FOREIGN KEY ([ma_nv_dong]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.DON_DAT_PHONG WITH CHECK ADD CONSTRAINT [FK_DON_DAT_PHONG_PHONG] FOREIGN KEY ([ma_phong_du_kien]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_CHANG_LUU_TRU_DON] FOREIGN KEY ([ma_don]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_CHANG_LUU_TRU_NV_DONG] FOREIGN KEY ([ma_nv_dong]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_CHANG_LUU_TRU_NV_MO] FOREIGN KEY ([ma_nv_mo]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.CHANG_LUU_TRU WITH CHECK ADD CONSTRAINT [FK_CHANG_LUU_TRU_PHONG] FOREIGN KEY ([ma_phong]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_HOA_DON_PHONG_CHANG] FOREIGN KEY ([ma_chang]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_HOA_DON_PHONG_NV_CHOT] FOREIGN KEY ([ma_nv_chot]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_HDP_HDT] FOREIGN KEY (ma_hoa_don_tong) REFERENCES dbo.HOA_DON_TONG (ma_hoa_don_tong);
ALTER TABLE dbo.KHOAN_COC WITH CHECK ADD CONSTRAINT [FK_KHOAN_COC_DON] FOREIGN KEY ([ma_don]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.KHOAN_COC WITH CHECK ADD CONSTRAINT [FK_KHOAN_COC_NV_NHAN] FOREIGN KEY ([ma_nv_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.LUOT_GIU_PHONG WITH CHECK ADD CONSTRAINT [FK_LUOT_GIU_PHONG_DON_DAT_PHONG] FOREIGN KEY ([ma_don]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.LUOT_GIU_PHONG WITH CHECK ADD CONSTRAINT [FK_LUOT_GIU_PHONG_GOI] FOREIGN KEY ([ma_goi]) REFERENCES dbo.GOI_LUU_TRU ([ma_goi]);
ALTER TABLE dbo.LUOT_GIU_PHONG WITH CHECK ADD CONSTRAINT [FK_LUOT_GIU_PHONG_NHAN_VIEN] FOREIGN KEY ([ma_le_tan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.LUOT_GIU_PHONG WITH CHECK ADD CONSTRAINT [FK_LUOT_GIU_PHONG_PHONG] FOREIGN KEY ([ma_phong]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.SU_CO_PHONG WITH CHECK ADD CONSTRAINT [FK_SU_CO_PHONG_NHAN_VIEN] FOREIGN KEY ([ma_nv_ghi_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.SU_CO_PHONG WITH CHECK ADD CONSTRAINT [FK_SU_CO_PHONG_PHONG] FOREIGN KEY ([ma_phong]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.SU_CO_PHONG WITH CHECK ADD CONSTRAINT [FK_SU_CO_NV_QUYET_DINH] FOREIGN KEY (ma_nv_quyet_dinh) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);
ALTER TABLE dbo.PHAN_HOI WITH CHECK ADD CONSTRAINT [FK_PHAN_HOI_DON] FOREIGN KEY ([ma_don]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.PHAN_HOI WITH CHECK ADD CONSTRAINT [FK_PHAN_HOI_LUOT] FOREIGN KEY ([ma_luot]) REFERENCES dbo.LUOT_LUU_TRU ([ma_luot]);
ALTER TABLE dbo.PHAN_HOI WITH CHECK ADD CONSTRAINT [FK_PHAN_HOI_NV_XU_LY] FOREIGN KEY ([ma_nv_xu_ly]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.PHAN_HOI WITH CHECK ADD CONSTRAINT [FK_PHAN_HOI_SU_CO] FOREIGN KEY ([ma_su_co]) REFERENCES dbo.SU_CO_PHONG ([ma_su_co]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_BAN_GIAO] FOREIGN KEY ([ma_phieu_ban_giao]) REFERENCES dbo.VAN_HANH_PHONG ([ma_phieu_vh]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_CHANG] FOREIGN KEY ([ma_chang]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_CHANG_DICH] FOREIGN KEY ([ma_chang_dich]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_NV_HOAN_TAT] FOREIGN KEY ([ma_nv_hoan_tat]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_NV_LAP] FOREIGN KEY ([ma_nv_lap]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_NV_PHU_TRACH] FOREIGN KEY ([ma_nv_phu_trach]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_PHONG] FOREIGN KEY ([ma_phong]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_PHONG_DICH] FOREIGN KEY ([ma_phong_dich]) REFERENCES dbo.PHONG ([ma_phong]);
ALTER TABLE dbo.VAN_HANH_PHONG WITH CHECK ADD CONSTRAINT [FK_VAN_HANH_PHONG_SU_CO] FOREIGN KEY ([ma_su_co]) REFERENCES dbo.SU_CO_PHONG ([ma_su_co]);
ALTER TABLE dbo.PHAT_SINH_CHANG WITH CHECK ADD CONSTRAINT [FK_PHAT_SINH_CHANG_CHANG] FOREIGN KEY ([ma_chang]) REFERENCES dbo.CHANG_LUU_TRU ([ma_chang]);
ALTER TABLE dbo.PHAT_SINH_CHANG WITH CHECK ADD CONSTRAINT [FK_PHAT_SINH_CHANG_DICH_VU] FOREIGN KEY ([ma_dich_vu]) REFERENCES dbo.DICH_VU ([ma_dich_vu]);
ALTER TABLE dbo.PHAT_SINH_CHANG WITH CHECK ADD CONSTRAINT [FK_PHAT_SINH_CHANG_NHAN_VIEN] FOREIGN KEY ([ma_nv_ghi_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.XAC_NHAN_DON WITH CHECK ADD CONSTRAINT [FK_XAC_NHAN_DON_GOI] FOREIGN KEY ([ma_goi]) REFERENCES dbo.GOI_LUU_TRU ([ma_goi]);
ALTER TABLE dbo.XAC_NHAN_DON WITH CHECK ADD CONSTRAINT [FK_XAC_NHAN_DON_NHAN_VIEN] FOREIGN KEY ([ma_nv_xac_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.XAC_NHAN_DON WITH CHECK ADD CONSTRAINT [FK_XAC_NHAN_GIU] FOREIGN KEY (ma_giu) REFERENCES dbo.LUOT_GIU_PHONG (ma_giu);
ALTER TABLE dbo.XAC_NHAN_DON WITH CHECK ADD CONSTRAINT [FK_XAC_NHAN_DOI] FOREIGN KEY (ma_doi_phong) REFERENCES dbo.DOI_PHONG (ma_doi_phong);
ALTER TABLE dbo.CHI_TIET_HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_HOA_DON] FOREIGN KEY ([ma_hoa_don_phong]) REFERENCES dbo.HOA_DON_PHONG ([ma_hoa_don_phong]);
ALTER TABLE dbo.CHI_TIET_HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_PHAT_SINH] FOREIGN KEY ([ma_phat_sinh]) REFERENCES dbo.PHAT_SINH_CHANG ([ma_phat_sinh]);
ALTER TABLE dbo.CHI_TIET_HOA_DON_PHONG WITH CHECK ADD CONSTRAINT [FK_CHI_TIET_HOA_DON_PHONG_XAC_NHAN_GOI] FOREIGN KEY ([ma_xac_nhan_goi]) REFERENCES dbo.XAC_NHAN_DON ([ma_xac_nhan]);
ALTER TABLE dbo.XU_LY_COC WITH CHECK ADD CONSTRAINT [FK_XU_LY_COC_HOA_DON_TONG] FOREIGN KEY ([ma_hoa_don_tong]) REFERENCES dbo.HOA_DON_TONG ([ma_hoa_don_tong]);
ALTER TABLE dbo.XU_LY_COC WITH CHECK ADD CONSTRAINT [FK_XU_LY_COC_KHOAN_COC] FOREIGN KEY ([ma_coc]) REFERENCES dbo.KHOAN_COC ([ma_coc]);
ALTER TABLE dbo.XU_LY_COC WITH CHECK ADD CONSTRAINT [FK_XU_LY_COC_NV_XU_LY] FOREIGN KEY ([ma_nv_xu_ly]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.XU_LY_COC WITH CHECK ADD CONSTRAINT [FK_XU_LY_COC_XAC_NHAN] FOREIGN KEY ([ma_xac_nhan]) REFERENCES dbo.XAC_NHAN_DON ([ma_xac_nhan]);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BOI_THUONG_SU_CO_DON] FOREIGN KEY ([ma_don_truc_tiep]) REFERENCES dbo.DON_DAT_PHONG ([ma_don]);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BOI_THUONG_SU_CO_NV_DUYET] FOREIGN KEY ([ma_nv_duyet]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BOI_THUONG_SU_CO_PHAN_HOI] FOREIGN KEY ([ma_phan_hoi]) REFERENCES dbo.PHAN_HOI ([ma_phan_hoi]);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BT_SU_CO] FOREIGN KEY (ma_su_co) REFERENCES dbo.SU_CO_PHONG (ma_su_co);
ALTER TABLE dbo.BOI_THUONG_SU_CO WITH CHECK ADD CONSTRAINT [FK_BT_DOI] FOREIGN KEY (ma_doi_phong) REFERENCES dbo.DOI_PHONG (ma_doi_phong);
ALTER TABLE dbo.DIEU_CHINH_HOA_DON WITH CHECK ADD CONSTRAINT [FK_DIEU_CHINH_HOA_DON_BOI_THUONG] FOREIGN KEY ([ma_boi_thuong]) REFERENCES dbo.BOI_THUONG_SU_CO ([ma_boi_thuong]);
ALTER TABLE dbo.DIEU_CHINH_HOA_DON WITH CHECK ADD CONSTRAINT [FK_DIEU_CHINH_HOA_DON_HOA_DON] FOREIGN KEY ([ma_hoa_don_phong]) REFERENCES dbo.HOA_DON_PHONG ([ma_hoa_don_phong]);
ALTER TABLE dbo.DIEU_CHINH_HOA_DON WITH CHECK ADD CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_DUYET] FOREIGN KEY ([ma_nv_duyet]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.DIEU_CHINH_HOA_DON WITH CHECK ADD CONSTRAINT [FK_DIEU_CHINH_HOA_DON_NV_GHI_NHAN] FOREIGN KEY ([ma_nv_ghi_nhan]) REFERENCES dbo.NHAN_VIEN ([ma_nhan_vien]);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_DON] FOREIGN KEY (ma_don) REFERENCES dbo.DON_DAT_PHONG (ma_don);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_SU_CO] FOREIGN KEY (ma_su_co) REFERENCES dbo.SU_CO_PHONG (ma_su_co);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_PHONG_DICH] FOREIGN KEY (ma_phong_dich) REFERENCES dbo.PHONG (ma_phong);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_GOI] FOREIGN KEY (ma_goi) REFERENCES dbo.GOI_LUU_TRU (ma_goi);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_NV_BAO] FOREIGN KEY (ma_nv_bao) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);
ALTER TABLE dbo.DOI_PHONG WITH CHECK ADD CONSTRAINT [FK_DOI_NV_XU_LY] FOREIGN KEY (ma_nv_xu_ly) REFERENCES dbo.NHAN_VIEN (ma_nhan_vien);

CREATE UNIQUE NONCLUSTERED INDEX [UX_BOI_THUONG_SU_CO_ma_voucher] ON [dbo].[BOI_THUONG_SU_CO]
(
	[ma_voucher] ASC
)
WHERE ([ma_voucher] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_CHANG_LUU_TRU_don_dang_su_dung] ON [dbo].[CHANG_LUU_TRU]
(
	[ma_don] ASC
)
WHERE (gio_ra_thuc_te IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_phat_sinh] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_phat_sinh] ASC
)
WHERE ([ma_phat_sinh] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_ma_xac_nhan_goi] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_xac_nhan_goi] ASC
)
WHERE ([ma_xac_nhan_goi] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_CHI_TIET_HOA_DON_PHONG_tien_phong_dem] ON [dbo].[CHI_TIET_HOA_DON_PHONG]
(
	[ma_hoa_don_phong] ASC
)
WHERE ([ma_phat_sinh] IS NULL AND [ma_xac_nhan_goi] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_email] ON [dbo].[KHACH_HANG]
(
	[email] ASC
)
WHERE ([email] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_so_giay_to] ON [dbo].[KHACH_HANG]
(
	[so_giay_to] ASC
)
WHERE ([so_giay_to] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_KHACH_HANG_sql_login] ON [dbo].[KHACH_HANG]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_LUOT_GIU_PHONG_don_xac_nhan] ON [dbo].[LUOT_GIU_PHONG]
(
	[ma_don] ASC
)
WHERE ([ly_do_ket_thuc]='XAC_NHAN_DAT')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_NHAN_VIEN_sql_login] ON [dbo].[NHAN_VIEN]
(
	[sql_login] ASC
)
WHERE ([sql_login] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_chang_lan_ban_giao] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_chang] ASC,
	[lan_ban_giao] ASC
)
WHERE ([ma_chang] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_VAN_HANH_PHONG_phieu_don] ON [dbo].[VAN_HANH_PHONG]
(
	[ma_phieu_ban_giao] ASC
)
WHERE ([ma_phieu_ban_giao] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_giu] ON [dbo].[XAC_NHAN_DON]
(
	[ma_giu] ASC
)
WHERE ([ma_giu] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE NONCLUSTERED INDEX [UX_XAC_NHAN_DON_ma_doi_phong] ON [dbo].[XAC_NHAN_DON]
(
	[ma_doi_phong] ASC
)
WHERE ([ma_doi_phong] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF);

CREATE UNIQUE INDEX UX_HDT_CHUNG ON dbo.HOA_DON_TONG(ma_luot_chung) WHERE ma_luot_chung IS NOT NULL;

CREATE UNIQUE INDEX UX_HDT_RIENG ON dbo.HOA_DON_TONG(ma_don_rieng) WHERE ma_don_rieng IS NOT NULL;

CREATE UNIQUE INDEX UX_HDT_GIAO_DICH ON dbo.HOA_DON_TONG(ma_giao_dich_thanh_toan) WHERE ma_giao_dich_thanh_toan IS NOT NULL;

CREATE UNIQUE INDEX UX_DICH_VU_NGHIEP_VU ON dbo.DICH_VU(ma_nghiep_vu) WHERE ma_nghiep_vu IS NOT NULL;

-- Đọc đơn duy nhất từ đúng nguồn xác nhận. Mỗi nguồn có chỉ mục UNIQUE lọc.
EXEC(N'CREATE VIEW dbo.v_XacNhanTheoDon AS
    SELECT x.*, COALESCE(g.ma_don, d.ma_don) AS ma_don
    FROM dbo.XAC_NHAN_DON x
    LEFT JOIN dbo.LUOT_GIU_PHONG g ON g.ma_giu=x.ma_giu
    LEFT JOIN dbo.DOI_PHONG d ON d.ma_doi_phong=x.ma_doi_phong;');

COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
```

## Use Case

| Mã | Tác nhân | Hành vi |
|---|---|---|
| UC01 | Khách hàng | Tìm theo ngày và hạng, nhận danh sách hạng có phòng phù hợp và giá tham khảo |
| UC02 | Khách hàng | Gửi một hoặc nhiều đơn trong cùng lượt, mỗi đơn có mã và trạng thái chờ xếp riêng |
| UC03 | Khách hàng | Xem yêu cầu và lịch sử đặt của mình |
| UC04 | Khách hàng | Hủy yêu cầu hoặc đơn đủ điều kiện, giải phóng lịch nếu đã xếp |
| UC05 | Lễ tân | Xem hàng chờ, chọn phòng đúng hạng và giữ phòng tạm cho cả kỳ trong 30 phút |
| UC06 | Lễ tân | Xác nhận đặt khi khách đã đồng ý và đáp ứng điều kiện cọc, rồi ghi ngày giờ nhận phòng đã thông báo |
| UC07 | Lễ tân | Lễ tân kiểm giấy tờ, xác nhận đơn còn hiệu lực và phòng sẵn sàng, sau đó nhận trực tiếp và mở chặng. Nếu nhận trong khung tính phí muộn, ghi một phát sinh theo BR26. |
| UC08 | Lễ tân | Chuyển phòng trong cùng đơn. Đơn theo đêm đổi chặng và hóa đơn. Đơn theo gói giữ chặng tính tiền và hóa đơn, ghi lịch sử bàn giao phòng. |
| UC09 | Lễ tân | Lễ tân chốt phát sinh, đóng chặng cuối, ghi trả phòng thực tế và giao việc dọn. Chỉ lượt đã chốt CHUNG được hoàn tất bàn giao trước khi tất toán. Với RIENG, thu ngân hoàn tiền dư hoặc thu đủ để đưa số dư tổng riêng về 0 trước hoặc trong cùng giao dịch bàn giao. |
| UC10 | Nhân viên khách sạn | Nhận và hoàn thành công việc dọn phòng theo phân quyền |
| UC11 | Nhân viên khách sạn | Ghi sự cố, cập nhật việc bảo trì và thời hạn chặn lịch theo phương án xử lý |
| UC12 | Nhân viên khách sạn | Ngừng trong bản 30 bảng. Nghiệp vụ nhập, xuất và đối soát vật tư nằm ngoài phạm vi. |
| UC13 | Nhân viên khách sạn | Nhân viên ghi dịch vụ, đồ ăn và thức uống vào đúng chặng tại lúc sử dụng. Xác nhận phát sinh chịu phí, ghi riêng dịch vụ tặng hoặc quyền lợi gói không tính phí. |
| UC14 | Thu ngân | Thu ngân xem bảng kê và giá đã chốt của từng hóa đơn phòng, cùng trạng thái và số phải thu của hóa đơn tổng liên quan. Số phải thu sau thu/cấn được tính tại tổng. |
| UC15 | Thu ngân | Thu ngân kiểm chế độ thanh toán của lượt. Chỉ nhận trả trước ở chế độ RIENG và gắn vào tổng nháp của đúng đơn. Ghi thu khi tất toán và hoàn khoản trả trước dư về người nộp, theo chứng từ gốc. |
| UC16 | Thu ngân | Thu ngân phát hành và tra hóa đơn tổng. CHUNG gom hóa đơn của các đơn cùng lượt; RIENG gom các hóa đơn chặng của một đơn. Hiển thị chi phí theo hóa đơn phòng, cọc cấn theo đơn, thu/hoàn theo giao dịch và phần còn phải thu tại tổng. |
| UC17 | Quản lý | Quản lý hạng phòng, phòng, giá và danh mục dịch vụ |
| UC18 | Quản lý | Quản lý gán một vai trò hiện tại cho mỗi nhân viên và bộ phận nếu áp dụng. Đổi quyền phải lưu kiểm toán. |
| UC19 | Quản lý | Quản lý xem công suất, doanh thu thực thu theo ngày nhận, tiền hoàn theo ngày hoàn và dịch vụ đã sử dụng. |
| UC20 | Quản lý | Tra cứu nhật ký đổi trạng thái, chốt hóa đơn và thu tiền |
| UC21 | Khách hàng | Khách chọn hoặc xác nhận đúng một phòng đích mỗi lần yêu cầu đổi, có thể yêu cầu đổi ngày hoặc hạng. Lần chưa chọn đích ở trạng thái chờ. |
| UC22 | Thu ngân | Thu ngân ghi nhận cọc theo đơn, hoàn hoặc giữ theo chính sách. Khi tất toán, cấn cọc từng khoản vào tổng của đơn hoặc tổng chung có hóa đơn phòng của đơn đó. |
| UC23 | Lễ tân | Lễ tân nhận khách đến muộn trực tiếp theo BR26. Từ đúng 02:00 hôm sau, xử lý đơn chưa nhận theo no-show, giải phóng lịch và xử lý cọc. |
| UC24 | Lễ tân | Lễ tân ghi một đích khách đã chọn sau khi tư vấn, lưu phản hồi và kết quả. Kiểm lại tình trạng phòng trước khi áp dụng. Khách có thể thử phương án khác bằng lần mới. |
| UC25 | Lễ tân | Lễ tân xử lý gia hạn hoặc trả sớm, cập nhật lịch/chặng và giao việc dọn. Thu ngân tính đêm đã dùng, giữ giá gói và xử lý cọc theo chính sách trên hóa đơn tổng tương ứng. |
| UC26 | Quản lý | Quản lý ghi tối đa một quyết định chính thức trên mỗi sự cố. Một quyết định chung có thể ảnh hưởng nhiều đơn. Mỗi lần đổi và mỗi hỗ trợ được ghi riêng, có căn cứ và người duyệt. |
| UC27 | Quản lý | Quản lý hoặc trưởng bộ phận có quyền phù hợp duyệt điều chỉnh với lý do và dấu vết kiểm toán. Hóa đơn giữ dữ liệu gốc; điều chỉnh sau tất toán phải đối soát số dư riêng. |
| UC28 | Khách hàng | Gửi phản hồi sau trả phòng theo lượt hoặc đơn liên quan |
| UC29 | Quản lý | Tiếp nhận phản hồi sau trả phòng và lưu kết quả xử lý |

## Quy tắc nghiệp vụ

| Mã | Nội dung | Thành viên |
|---|---|---|
| BR01 | Ngày đi phải sau ngày đến. Lịch đêm dùng khoảng nửa mở, ngày đi có thể bằng ngày đến của lượt sau. | TV1–2 |
| BR02 | Yêu cầu chờ xếp phòng chưa giữ chỗ. Lượt giữ tạm chặn phòng cho kỳ đã chọn đến hạn 30 phút, tới khi hủy hoặc tới khi chuyển thành lịch đặt chính thức. Từ thời điểm hết hạn, lượt giữ không còn chặn lịch. | TV1–2 |
| BR03 | Khi giữ hoặc xác nhận, phòng phải phù hợp với hạng đã được khách chấp nhận và còn chỗ cho toàn kỳ. Khi xác nhận phải kiểm tra lại lịch và chuyển chính lượt giữ của đơn thành lịch đặt trong cùng giao dịch. | TV2 |
| BR04 | Mọi thao tác làm đổi lịch phòng dùng cùng cơ chế giao dịch. Hai phiên tranh cùng phòng và kỳ chỉ một phiên giữ thành công. Một đơn có tối đa một lượt giữ còn hiệu lực, kể cả khi hai phiên chọn hai phòng khác nhau. Trong hàng chờ, lễ tân có thể ưu tiên đơn ở lâu hơn trước khi giữ phòng và báo kết quả cho khách. | TV2–3 |
| BR05 | Chỉ nhận phòng trực tiếp cho đơn đã xác nhận còn hiệu lực, đúng thời gian, phòng sẵn sàng và đáp ứng điều kiện nhận. | TV2–3 |
| BR06 | Mỗi đơn có tối đa một chặng đang mở. Chặng nối tiếp thuộc cùng đơn và có thời điểm bàn giao hợp lệ. Các đơn khác nhau trong cùng lượt có thể có chặng đang mở đồng thời. | TV2 |
| BR07 | Khi chuyển, phòng mới khác phòng cũ, đã dọn và trống phần lịch còn lại. Một lần đổi chỉ chọn một đích. Giữ mã đơn và cọc. Đơn theo đêm đổi chặng và hóa đơn; đơn gói theo BR37. Bàn giao, giao dọn và áp dụng phương án cùng giao dịch. Nếu thất bại, giữ trạng thái, lịch, chặng và các chứng từ của phòng cũ. | TV2–4 |
| BR08 | Mỗi đêm chỉ tính cho một chặng trong cùng đơn. Giờ chuyển phòng từ 08:00 đến trước 14:00 giờ Việt Nam; đêm ngày chuyển tính cho phòng mới với đơn theo đêm. Hai đơn độc lập có thể tính cùng một đêm. | TV2–4 |
| BR09 | Đơn giá phòng và dịch vụ dùng mức đã chốt cho chặng hoặc tại thời điểm ghi nhận tương ứng. Sửa giá danh mục chỉ ảnh hưởng nghiệp vụ phát sinh sau đó. | TV3–5 |
| BR10 | Trả phòng hoặc chuyển phòng tạo công việc dọn phòng cũ. Phòng phải hoàn thành dọn và không bị bảo trì để nhận khách tiếp theo. | TV2–3 |
| BR11 | Bảo trì chặn phòng trong khoảng hiệu lực. Bảo trì thông thường trùng lượt giữ, lịch đã xác nhận hoặc chặng đang sử dụng phải báo lễ tân xử lý trước khi chặn. Với sự cố làm phòng không an toàn hoặc không thể giao ngay, người được cấp quyền có thể ghi chặn khẩn cấp kèm mã sự cố, lý do, người ghi và thời điểm. Sau khi chặn, báo lễ tân xử lý các đơn bị ảnh hưởng. | TV2–3–5 |
| BR12 | Ngừng trong bản 30 bảng. Chứng từ kho, tồn kho và xuất nhập vật tư nằm ngoài phạm vi. | TV3 |
| BR13 | Chỉ phát sinh dịch vụ đánh dấu tính phí và đã xác nhận được đưa lên hóa đơn. Dịch vụ tặng và quyền lợi đã bao gồm ghi nhận ở chặng với cờ không tính phí. | TV3–4 |
| BR14 | Dịch vụ, đồ ăn, thức uống và phí nhận muộn thuộc chặng tính tiền tại thời điểm sử dụng hoặc nhận. Đơn theo gói giữ phí ngoài gói trên hóa đơn gói; tra phòng thực tế qua lịch sử bàn giao. Một phát sinh lên tối đa một dòng hóa đơn. | TV3–4 |
| BR15 | Mỗi chặng có tối đa một hóa đơn phòng. Hóa đơn nháp có thể cập nhật. CSDL bảo vệ các dòng tiền của hóa đơn đã chốt khỏi sửa trực tiếp. | TV4 |
| BR16 | Lượt chọn CHUNG hoặc RIENG trước khi nhận trả trước và khóa chế độ sau khi chốt. Chỉ RIENG nhận trả trước, mỗi khoản gắn một tổng nháp của đúng đơn. Thu bổ sung gắn một tổng trong lần quyết toán. Tiền trả trước dư hoàn về người đã nộp bằng giao dịch tham chiếu khoản gốc, giữ nguyên tiền gốc. Mọi mã giao dịch chống ghi lặp. | TV4 |
| BR17 | Hóa đơn tổng liệt kê các hóa đơn phòng và cọc cấn theo đơn, đối chiếu thu trước, thu thêm và hoàn theo chứng từ. CHUNG có một tổng cho lượt, RIENG có một tổng cho mỗi đơn, kể cả đơn có nhiều chặng. Số còn phải thu tính tại tổng, không chuyển nợ qua dòng phí của đơn khác. Báo cáo dòng tiền tính mỗi giao dịch đúng một lần theo thời điểm thực thu hoặc hoàn. | TV4–5 |
| BR18 | Khách chỉ đọc, yêu cầu đổi hoặc hủy đơn của mình trước khi nhận phòng. Khi đóng đơn, áp dụng chính sách cọc tương ứng và giải phóng lịch hoặc lượt giữ còn lại. Khách đã nhận phòng đi theo luồng trả sớm. | TV1–2–4 |
| BR19 | Mỗi nhân viên có một vai trò hiện tại, có thể thuộc một bộ phận. Quyền thao tác và danh tính người thực hiện được kiểm từ phiên đăng nhập. Ghi người, thời điểm và thay đổi đối với tác vụ nhạy cảm, kể cả đổi quyền. | TV3–5 |
| BR20 | Truy vấn tìm phòng tính từ lịch đặt, lượt giữ chưa hết hạn và lịch bảo trì trong SQL Server. Sau khi ghi và commit thay đổi ảnh hưởng lịch hoặc khi một lượt giữ hết hạn, lần tìm phòng tiếp theo phản ánh trạng thái mới. | TV1–2–5 |
| BR21 | Lễ tân xác nhận ngay khi có xác nhận của khách và đạt mức cọc đã báo theo chính sách. Đơn miễn cọc chỉ cần xác nhận của khách và kiểm tra lại lịch. Lưu ngày giờ nhận phòng được thông báo. | TV1–2–4 |
| BR22 | Mức cọc tính trên tổng giá phòng đã báo của cả kỳ. Ngày thường thu 30% khi không thuộc diện miễn cọc. Kỳ có đêm lễ thu 100% và áp dụng chính sách lễ. | TV2–4–5 |
| BR23 | Hoàn, cấn và giữ cọc được ghi riêng theo khoản cọc gốc của đơn; lũy kế không vượt tiền đã nhận. Chỉ cấn khi tổng có ít nhất một hóa đơn phòng của đơn đặt cọc. Mức cấn không vượt số dư được phép dùng của khoản cọc và số còn phải thu của tổng. Với CHUNG, cấn vào tổng và không phân bổ hoặc đối chiếu mức cấn theo đơn hay phòng. Với RIENG, tổng chỉ gồm hóa đơn của đúng một đơn. Thực hiện các quy tắc hoàn hoặc giữ cọc tại BR24, BR25, BR29 và BR31. Cấn cọc không phát sinh khoản thu mới; hoàn tiền trả trước tham chiếu khoản thu gốc riêng. | TV4–5 |
| BR24 | Ngày thường, hoàn đủ cọc nếu hủy trước ít nhất 48 giờ, hoàn nửa nếu còn từ 24 đến dưới 48 giờ và giữ toàn bộ nếu còn dưới 24 giờ. Yêu cầu đổi lịch phải trước check-in ít nhất 24 giờ và khách xác nhận lại. | TV1–2–4 |
| BR25 | Ngày lễ, khách chỉ được hỗ trợ đổi phòng theo nhu cầu nếu còn phòng phù hợp và khách xác nhận lại. Nếu khách chủ động hủy hoặc quyết định không đến, giữ toàn bộ cọc. Trường hợp lỗi khách sạn áp dụng BR29. | TV1–2–4 |
| BR26 | Dùng giờ Việt Nam theo ngày đến. Nhận trực tiếp trước 18:00 không có phí đến muộn. Nếu thực sự nhận từ 18:00 đến trước 02:00 hôm sau, ghi đúng một phát sinh phí của lần nhận đầu, dùng mã nghiệp vụ NHAN_PHONG_MUON và giá dịch vụ đã cấu hình tại lúc phát sinh. Từ đúng 02:00 đơn chưa nhận chuyển no-show, giải phóng lịch, xử lý cọc theo chính sách và không ghi phí muộn. Mức phí chưa được chốt; cấu hình trước khi bật. | TV2–4 |
| BR27 | Ngừng trong bản 30 bảng. Không nhận phòng từ xa. | TV2–4 |
| BR28 | Cọc đến khi lượt giữ đã hết hạn không làm sống lại lượt giữ. Kiểm tra lại và tạo giữ mới hợp lệ nếu có phòng. Nếu phòng cũ đã hết, lưu đúng một đích khách chọn cho mỗi lần đề xuất hoặc ghi hoàn khoản đã nhận. Mỗi giao dịch hoàn cần căn cứ và tham chiếu khoản cọc gốc. | TV2–4 |
| BR29 | Khi khách sạn không giao được phòng hoặc khách báo sự cố cần chuyển khi đang ở, ưu tiên phòng cùng hạng, khách xác nhận đúng đích. Khi hết phòng cùng hạng, có thể nâng hạng nếu khách đồng ý, giữ giá đêm đã chốt hoặc giá gói. Thứ tự Standard < Deluxe < Luxury, độc lập với giá theo ngày. Nếu khách sạn không giao được phòng đã đặt và không có phương án được chấp nhận, hoàn toàn bộ cọc theo căn cứ sự cố và kết quả xử lý. Quản lý duyệt hỗ trợ theo từng hồ sơ; dịch vụ tặng được ghi không tính phí. | TV2–4–5 |
| BR30 | Đơn theo đêm có thể gia hạn sau khi kiểm tra khả dụng. Kỳ gia hạn phải bắt đầu đúng ngày kết thúc chặng hiện tại. Nếu bắt đầu sau ngày đó, xử lý như kỳ ở mới với lượt và đơn riêng. Kỳ gia hạn có chặng tính tiền và hóa đơn riêng, kể cả khi tiếp tục ở cùng phòng. Khách đang ở theo gói muốn ở thêm, dù chọn giá theo đêm hay mua tiếp gói, đặt lượt lưu trú mới với đơn và xác nhận riêng. Giữ nguyên kỳ đã đặt nếu gia hạn hoặc đặt mới không thành công. | TV1–4 |
| BR31 | Trả sớm giải phóng phần lịch còn lại. Đơn thường tính các đêm đã sử dụng và giữ phần cọc còn dư sau cấn trừ. Gói đã trả trước giữ nguyên giá gói. | TV2–4 |
| BR32 | Khi hoàn tất trả phòng, đóng chặng, giải phóng phòng và lập việc dọn trong cùng giao dịch. Chỉ lượt đã chốt CHUNG được bàn giao trước khi tất toán. Tổng CHUNG có thể còn nháp sau khi một đơn đã trả; chỉ chốt khi đủ hóa đơn thành viên và số dư tổng bằng 0. Với RIENG, phải hoàn tiền dư hoặc thu đủ để số dư tổng riêng của đơn bằng 0 trước hoặc trong cùng giao dịch bàn giao. Các đơn khác giữ lịch và chặng riêng. | TV2–3–4 |
| BR33 | Chỉ quản lý hoặc trưởng bộ phận có quyền phù hợp được duyệt điều chỉnh. Ghi lý do, người duyệt và thời điểm trên chứng từ điều chỉnh; giữ dữ liệu hóa đơn đã chốt. Đối soát điều chỉnh theo đúng tổng khi ảnh hưởng số dư. | TV3–4–5 |
| BR34 | Một lượt có thể nhóm nhiều đơn cùng khách với các kỳ chồng hoặc nối tiếp trong cùng đợt lưu trú. Mỗi đơn giữ lịch, cọc, trạng thái và các chặng riêng. Khi một đơn bị hủy hoặc no-show, các đơn khác tiếp tục theo lịch riêng. | TV1–2–4 |
| BR35 | Đơn đã xác nhận chặn lịch cho kỳ đặt. Phòng bắt đầu sử dụng từ khi nhận trực tiếp và kết thúc khi chuyển hoặc trả. Kiểm phòng đang dùng, đã dọn và không bị bảo trì trước khi giao. | TV2–3 |
| BR36 | Vận hành ghi sự cố. Lễ tân liên hệ khách và ghi đích đã chọn, phản hồi, kết quả trong DOI_PHONG khi cần đổi. Quản lý lưu tối đa một quyết định chính thức trên sự cố, có thể áp dụng cho nhiều đơn. Hồ sơ bồi thường lưu nguồn và người duyệt riêng. Ghi kiểm toán người thực hiện. | TV2–3–5 |
| BR37 | Đổi phòng theo yêu cầu của khách mua gói chỉ áp dụng cho phòng cùng hạng hoặc thấp hơn. Nâng hạng do lỗi khách sạn thực hiện theo BR29. Khi đổi phòng trong cùng kỳ gói, giữ nguyên chặng tính tiền, giá gói, dịch vụ đi kèm và hóa đơn. Phần vận hành phòng ghi phòng cũ, phòng mới và thời điểm bàn giao để xác định lịch còn lại và việc dọn. Nếu phát sinh sự cố, lập thêm phiếu sự cố. | TV2–5 |
| BR38 | Thay đổi lịch lễ hoặc giá chỉ áp dụng cho đơn xác nhận sau thời điểm thay đổi. Giữ giá và chính sách cọc, hoàn cọc đã chốt của đơn xác nhận trước đó. Khi hủy hoặc đối soát, dùng chính sách đã lưu theo đơn. | TV1–2–4–5 |
| BR39 | Sau trả thực tế, khách gửi phản hồi theo lượt hoặc theo đơn nếu xác định được. Quản lý tiếp nhận và lưu kết quả. Hồ sơ bồi thường có một căn cứ chính; chỉ nhập đơn trực tiếp khi căn cứ chưa xác định đơn và đơn thuộc đúng lượt nếu nguồn là phản hồi cấp lượt. Bồi thường sau quyết toán truy qua hồ sơ duyệt và điều chỉnh. | TV1–4–5 |
| BR40 | Đơn theo đêm có một đơn giá phòng đã chốt cho cả kỳ đặt. Đếm đêm lễ và đêm thường theo ngày bắt đầu đêm trong khoảng từ ngày đến đến trước ngày đi. Đêm lễ nhiều hơn thì áp dụng đơn giá lễ, đêm thường nhiều hơn thì áp dụng đơn giá thường. Nếu số đêm bằng nhau, áp dụng đơn giá lễ cho cả kỳ và tặng kèm dịch vụ. Phí dịch vụ ngoài phần được tặng tính theo sử dụng thực tế. Đơn đã xác nhận giữ đơn giá đã chốt theo BR38. | TV1–5 |
| BR41 | Quản lý chỉ được đổi hạng phòng khi phòng trống, không có khách đang sử dụng, lượt giữ còn hiệu lực, đơn đặt trước chưa nhận phòng hoặc lịch bảo trì đang chặn hay đã được lên lịch. Thao tác kiểm tra và cập nhật dùng chung khóa phòng với lễ tân và vận hành. Ghi nhật ký đổi hạng. | TV2–3–5 |

## Chứng minh 3NF cục bộ

Xét các quan hệ cơ sở và những FD nghiệp vụ được công bố dưới đây. Tất cả khóa liệt kê toàn bảng có bao đóng bằng toàn bộ thuộc tính, và không chứa tập con đủ định danh. Với các FD không tầm thường toàn bảng trên phủ này, vế trái là siêu khóa. Các khóa lọc chỉ được dùng để chứng minh nhánh có giá trị. Cột không áp dụng ở nhánh XOR vắng mặt về mặt ngữ nghĩa. Các giá trị hằng trong nhánh là giới hạn miền; nếu bỏ điều kiện nhánh thì không suy ra FD đó cho toàn bảng. Không lưu thuộc tính trình bày chỉ suy được từ dữ kiện đã có như hạn giữ, trạng thái mở chặng, tổng tiền hiện tại hoặc chế độ suy từ nguồn của tổng.

| Quan hệ | Khóa ứng viên toàn bảng | FD và kiểm điều kiện |
|---|---|---|
| BANG_GIA_PHONG | (ma_gia), (ma_hang, loai_dem, tu_ngay). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Không thành phần riêng nào của khóa ghép đủ xác định phiên giá. Giá ở đây là giá danh mục theo khoảng hiệu lực. |
| BOI_THUONG_SU_CO | (ma_boi_thuong). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Mã voucher duy nhất khi có. Một căn cứ chính theo XOR. Đơn từ DOI_PHONG hoặc PHAN_HOI cấp đơn được suy khi đọc; giao dịch từ chối ghi mã đơn trực tiếp nếu đã suy được. Với sự cố chung, căn cứ chưa tự xác định đơn; với phản hồi cấp lượt, đơn trực tiếp phải thuộc lượt đó. Người duyệt là thuộc tính chứng từ hỗ trợ. |
| BO_PHAN | (ma_bo_phan). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Thuộc tính mô tả phụ thuộc vào mã danh mục, không lưu tên từ bảng được tham chiếu. |
| CHANG_LUU_TRU | (ma_chang). | Mỗi khóa bên trái → mọi thuộc tính của dòng. ma_don duy nhất chỉ trong tập chặng chưa có giờ ra. Trạng thái mở suy từ giờ ra. Giá áp dụng là giá đã khóa cho chặng, không suy từ phòng hiện tại sau chuyển hay giá danh mục. |
| CHI_TIET_GOI | (ma_goi, ma_dich_vu). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Hai phần của khóa là cần thiết vì một gói có nhiều dịch vụ và một dịch vụ có thể thuộc nhiều gói. Định lượng là thuộc tính của cặp. |
| CHI_TIET_HOA_DON_PHONG | (ma_dong_hd). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Mỗi nguồn phát sinh hoặc xác nhận gói là khóa riêng trong nhánh tương ứng. Dòng tiền đêm duy nhất theo hóa đơn chỉ trong nhánh không có hai nguồn kia. Số lượng và giá là ảnh chụp dòng tiền đã chốt; thành tiền tính khi đọc. |
| DICH_VU | (ma_dich_vu). | Mỗi khóa bên trái → mọi thuộc tính của dòng. ma_nghiep_vu duy nhất khi có. Mã nghiệp vụ nhận muộn nhận diện cấu hình giá hiện hành; giá đã sử dụng nằm ở phát sinh. |
| DIEU_CHINH_HOA_DON | (ma_dieu_chinh). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Chứng từ điều chỉnh độc lập, một hóa đơn có thể có nhiều lần điều chỉnh. |
| DOI_PHONG | (ma_doi_phong). | Mỗi khóa bên trái → mọi thuộc tính của dòng. ma_doi_phong xác định yêu cầu, đích đã chọn và kết quả; mã đơn, phòng hoặc sự cố đều có thể lặp. Giá đêm và giá gói là hai nhánh báo giá, không chép giá hiện hành. Trạng thái chờ suy từ kết quả rỗng. Một đơn/sự cố có thể có nhiều lần thử. |
| DON_DAT_PHONG | (ma_don). | Mỗi khóa bên trái → mọi thuộc tính của dòng. (ma_luot, ma_don) nếu được khai báo duy nhất là siêu khóa dư. Hạng đặt khác nghĩa với hạng danh mục phòng được cấp thay thế. Chính sách giữ theo lần chốt; kỳ lễ bắt buộc không miễn cọc là giới hạn miền, tỷ lệ hoàn/cọc cố định suy khi đọc. |
| GOI_LUU_TRU | (ma_goi). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Phiên bản và giá gói là thuộc tính của mã gói. Chưa giả định cặp tên/phiên bản duy nhất. |
| HANG_PHONG | (ma_hang). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Thuộc tính mô tả phụ thuộc vào mã danh mục, không lưu tên từ bảng được tham chiếu. |
| HOA_DON_PHONG | (ma_hoa_don_phong), (ma_chang). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Mỗi mã hóa đơn hoặc mã chặng xác định thời điểm chốt và mã tổng nếu đã gắn. Không mang lượt, đơn, hay tổng tiền suy từ hóa đơn tổng hoặc dòng tiền. |
| HOA_DON_TONG | (ma_hoa_don_tong). | Mỗi khóa bên trái → mọi thuộc tính của dòng. ma_luot_chung, ma_don_rieng và mã giao dịch tất toán là các khóa có điều kiện trong tập có giá trị. Hai nguồn đầu XOR nên không có ma_don_rieng → mã lượt được lưu kèm. Chế độ của lượt không chép sang tổng. Trạng thái nháp suy từ mốc tất toán; giá trị tổng tính từ chứng từ chỉ ghi một nơi. |
| KHACH_HANG | (ma_khach), (so_dien_thoai). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Email, giấy tờ và sql_login là duy nhất trong các tập có giá trị tương ứng. |
| KHOAN_COC | (ma_coc), (ma_giao_dich_coc). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Hai khóa độc lập; mã đơn không quyết định số tiền nhận hoặc thời điểm nhận. |
| KHOAN_THU | (ma_khoan_thu), (ma_giao_dich_thu). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Mã giao dịch là khóa ứng viên toàn bảng cho cả thu và hoàn. Khoản thu trỏ tổng; khoản hoàn chỉ trỏ giao dịch thu gốc, không lưu lặp tổng, lượt, đơn hoặc tên người nộp ở nhánh hoàn. Số tiền hoàn là một sự kiện độc lập; loại giao dịch xác định dấu khi báo cáo. |
| LICH_NGAY_LE | (ngay_le). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Một ngày có một thông tin lịch chính thức trong phạm vi bản thiết kế. |
| LUOT_GIU_PHONG | (ma_giu). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Mỗi đơn có tối đa một lượt được chuyển thành lịch xác nhận đầu; lượt giữ lịch sử vẫn nhiều. Hạn và giờ kết thúc khi hết hạn suy từ luc_giu + 30 phút. Giá báo và cọc báo là căn cứ lịch sử; bộ đếm lịch lễ và chính sách áp dụng tại lúc báo không nằm trong cùng dòng để suy lại. |
| LUOT_LUU_TRU | (ma_luot). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Chế độ là quyết định của lượt; có thể chưa chọn trước thanh toán. Các đầu tổng chỉ mang một nguồn gốc theo nhánh, không sao chép quyết định chế độ. |
| NHAN_VIEN | (ma_nhan_vien). | Mỗi khóa bên trái → mọi thuộc tính của dòng. sql_login duy nhất nếu có. Vai trò và bộ phận là hai phân công độc lập trên nhân viên; giả định một vai trò có thể dùng ở nhiều bộ phận. Không chứa tên vai trò hoặc tên bộ phận. |
| NHAT_KY_KIEM_TOAN | (ma_nhat_ky). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Lưu người/đối tượng và dữ liệu trước–sau tại sự kiện. Giá trị diễn giải lịch sử trong payload không dùng làm thuộc tính danh mục hiện hành. |
| PHAN_HOI | (ma_phan_hoi). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Đơn và lượt là hai nguồn XOR; khi biết đơn thì suy lượt. Trạng thái tiến độ suy từ mốc tiếp nhận và kết thúc. |
| PHAT_SINH_CHANG | (ma_phat_sinh). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Dịch vụ hiện hành không quyết định giá áp dụng trong lịch sử. Quyền lợi thuộc gói bắt buộc không tính phí. Dịch vụ tặng không thuộc gói cũng có thể không tính phí. Không lưu thành tiền. |
| PHONG | (ma_phong), (so_phong). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Số phòng và mã phòng định danh phòng. Tên hạng tra từ HANG_PHONG. |
| SU_CO_PHONG | (ma_su_co). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Mỗi mã sự cố có tối đa một bộ người, mốc, nội dung quyết định. Không lưu mã đơn đích của từng lần xử lý trên sự cố chung. |
| VAI_TRO | (ma_vai_tro). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Thuộc tính mô tả phụ thuộc vào mã danh mục, không lưu tên từ bảng được tham chiếu. |
| VAN_HANH_PHONG | (ma_phieu_vh). | Mỗi khóa bên trái → mọi thuộc tính của dòng. (ma_chang, lan_ban_giao) là khóa ở nhánh bàn giao; ma_phieu_ban_giao duy nhất ở nhánh việc dọn. Phòng vật lý tại sự kiện có thể khác phòng tính tiền của chặng gói; mốc đổi lịch là ngày hiệu lực, không đồng nhất với giờ ghi phiếu. Nhánh bảo trì theo sự cố chỉ ghi nguồn sự cố. |
| XAC_NHAN_DON | (ma_xac_nhan). | Mỗi khóa bên trái → mọi thuộc tính của dòng. ma_giu và ma_doi_phong là hai khóa có điều kiện ở hai nhánh XOR. Mã đơn suy từ nguồn, không lưu trong bảng. Tính duy nhất của cặp (mã đơn suy được từ nguồn, lan_xac_nhan) là ràng buộc nghiệp vụ bổ sung. Giao dịch khóa đơn phải kiểm tra cặp này và số lần kế tiếp theo thứ tự tuần tự. Lần đầu lấy nguồn từ lượt giữ, các lần sau lấy nguồn từ đúng lần đổi của đơn. Giá đêm/gói, cọc và quyền lợi đã chốt là ảnh chụp; không suy từ danh mục hiện hành. Tổng giá là số đã cam kết trên bản xác nhận, không lưu lặp số đêm hay giá gói riêng trong cùng dòng. |
| XU_LY_COC | (ma_xu_ly_coc), (ma_giao_dich_xu_ly). | Mỗi khóa bên trái → mọi thuộc tính của dòng. Mã khoản cọc suy đơn; tổng chỉ có ở nhánh cấn. Một khoản cọc có thể có nhiều chứng từ xử lý. Không lưu mã phòng, mã hóa đơn phòng, mã đơn hoặc mã lượt; mã xác nhận nếu có phải cùng đơn khoản cọc. |

Các giả định cần giữ khi triển khai là tên danh mục không tự tạo khóa nếu DDL chưa có UNIQUE, vai trò không quyết định bộ phận, thông tin chốt và giá hiện hành là các sự kiện riêng. Không dùng kết quả cài SQL hay FK trusted để suy ra các giả định này. [Chứng minh 39 bảng làm cơ sở](https://github.com/YaksaNouzen/Prj_Database_DatPhong/blob/36ef8f5eb014c628ccd3980bb7baf4faabdb72c6/database/van-dap/bo-ba/Chung_Minh_3NF.md)


## Đối chiếu và kết quả kiểm

- Bản 39 bảng giữ nguyên các mã và câu chữ tại mốc. Bản 30 bảng giữ đủ UC01–29 và BR01–41. UC12, BR12 và BR27 ghi trạng thái ngừng. UC07 và BR35 chuyển sang chỉ nhận trực tiếp. Những mã còn lại giữ số hiệu khi cập nhật nội dung.
- Hai khối SQL được trích trực tiếp từ hai tài liệu, chạy bằng `sqlcmd -E -C -b -f 65001` trên hai DB SQL Server trống. Bản gốc có 39 bảng cơ sở và 94 FK trusted; bản tinh gọn có 30 bảng, 260 cột và 80 FK trusted. Tập bộ ba (bảng cha, bảng con, tên FK) của từng Mermaid trùng tập FK đang bật và trusted trong catalog. Bản 30 bảng không có mười tên bảng cũ đã bỏ hoặc đổi tên.
- Các ca QA mức DDL đều qua: thêm tổng RIENG, ghi khoản trả trước và khoản hoàn trỏ gốc, lập lần đổi đang chờ, đọc đúng mã đơn từ nguồn xác nhận. Sáu ca âm gồm khoản hoàn khai đồng thời tổng và khoản gốc, hai tổng RIENG cho một đơn, tổng thiếu nguồn, đổi bị đánh dấu đã áp dụng khi chưa đồng ý, trùng nguồn xác nhận, và chặng nhận từ xa. Các dòng thử được rollback.
- Các ca vận hành dành cho lúc triển khai thủ tục: hai đơn CHUNG trả khác ngày; cấn 1,5 triệu cọc còn hợp lệ của D1 khi D1 có hóa đơn trong tổng, D1 còn 1 triệu và tổng còn ít nhất 1,5 triệu; RIENG còn dư nợ hoặc chưa hoàn tiền dư thì chưa hoàn tất bàn giao; hai phiên nhận/cấn đồng thời; hoàn dư đúng người nộp; đổi đích thất bại rồi thử lần mới; một sự cố ảnh hưởng nhiều đơn; kiểm đúng giây tại 18:00 và 02:00 giờ Việt Nam. Dữ liệu lịch sử có phân bổ nhiều tổng, nhiều vai trò hoặc nhiều phương án cần quyết định chuyển đổi riêng nếu sau này cần migration.
