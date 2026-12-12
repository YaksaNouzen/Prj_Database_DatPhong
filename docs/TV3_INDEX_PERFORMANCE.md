# TV3 – Index va benchmark

## Trang thai

Nam index la ung vien theo schema hop nhat tai `origin/main:database/schema/001_schema.sql`. Chua chay SQL, chua tao index va chua do hieu nang. Script tao index mac dinh dung bang chot an toan; chi dung tren ban sao test doc lap da duyet. Kieu du lieu va index trong mot database da trien khai van can DBA doi chieu.

| Ung vien | Khoa | Truy van lien quan | Gioi han |
|---|---|---|---|
| `IX_TV3_VH_Loai_TuNgay` | `VAN_HANH_PHONG(loai_phieu,tu_ngay,ma_phieu_vh)` | Q03 | `loai_phieu` la computed column; phu thuoc SET option va tinh hop le computed-index tren SQL Server muc tieu. |
| `IX_TV3_SU_CO_PHONG_Phong_ThoiDiem` | `SU_CO_PHONG(ma_phong,thoi_diem_ghi_nhan)` | Q09, Q13 | Ho tro tra cuu va nhom theo phong. |
| `IX_TV3_CTK_Loai_LucLap` | `CHUNG_TU_KHO(loai_chung_tu,luc_lap)` | Q07, Q14 | Q07 khong loc loai; loi ich phu thuoc tai trong thuc te. |
| `IX_TV3_CTKHO_VatTu_ChungTu` | `CHI_TIET_CHUNG_TU_KHO(ma_vat_tu,ma_chung_tu)` | Q14 | DDL da co PK/FK/index; kiem tra overlap tren database truoc khi chay. |
| `IX_TV3_PS_Chang_TrangThai` | `PHAT_SINH_CHANG(ma_chang,trang_thai)` | Q15, function chi phi | Function loc them `tinh_phi`, `thuoc_goi`; chua them INCLUDE khi chua co so do. |

## Quy trinh SSMS

1. Dung ban sao test doc lap co schema va du lieu dai dien; xac nhan database name/schema version, index hien co va quyen phe duyet.
2. Bat **Include Actual Execution Plan** (`Ctrl+M`), chay `database/performance/BENCHMARK_TV3_Index_Performance.sql` truoc index. Luu Messages va actual plans.
3. Ghi logical reads theo bang (STATISTICS IO), CPU/elapsed (STATISTICS TIME), plan/operator, row estimate so voi actual va so dong du lieu.
4. Tren cung ban sao, mo chot trong `INDEX_TV3_05_Indexes.sql` sau khi DBA review; khong dung script o DB shared/production.
5. Chay lai workload voi cung tham so va du lieu, ghi so lieu sau. So sanh ke hoach thuc thi va ca chi phi ghi/lap index.

Khong xoa cache o moi truong dung chung; khong dung Estimated Plan thay Actual Plan. Khong ket luan tang toc khi chua co do thuc te.

| Query | Logical reads truoc/sau | CPU ms truoc/sau | Elapsed ms truoc/sau | Actual plan va nhan xet |
|---|---|---|---|---|
| Q03 | Chua do | Chua do | Chua do | Chua do |
| Q09 | Chua do | Chua do | Chua do | Chua do |
| Q13 | Chua do | Chua do | Chua do | Chua do |
| Q14 | Chua do | Chua do | Chua do | Chua do |
| Q15 | Chua do | Chua do | Chua do | Chua do |
| Q19 | Chua do | Chua do | Chua do | Chua do |

The metadata guard detects an existing index with the proposed leading key columns. Review any index with a different key order/include/filter manually before deployment. Computed-column SET settings and benefit remain unverified until isolated test database measurement.
