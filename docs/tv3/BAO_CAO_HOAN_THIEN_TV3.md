# Bao cao doi chieu va hoan thien SQL TV3

## Pham vi va nguon chuan

Schema chuan duoc doc read-only tu `origin/main:database/schema/001_schema.sql` (schema hop nhat). `docs/design/ban-goc-39-bang/tu-dien-du-lieu.md` la tu dien; `docs/design/ban-goc-39-bang/tv3-luoc-do-quan-he.md` mo ta them quy tac TV3. Schema bundle duoc ghi ro la migration cho database trong trang thai rong, khong phai script nang cap database dang chay. Khong thuc thi SQL trong qua trinh nay.

## Repository va Git

- Repository: `C:\Users\chuot\OneDrive\Documents\GitHub\Prj_Database_DatPhong`
- Branch: `feature/employees` (khong chuyen branch trong dot hoan thien).
- DDL doi chieu: commit `origin/main` co san trong local refs; khong fetch/pull.
- Khong commit, push, merge; khong ket noi hay thay doi database.

## Bang va quan he TV3 lien quan

| Bang | Khoa/quan he dang chu y | Chu so huu theo phan cong tai lieu |
|---|---|---|
| `NHAN_VIEN` | PK `ma_nhan_vien`; duoc tham chieu boi cac vai tro nhan vien | TV5/danh muc dung chung |
| `PHONG` | PK `ma_phong`; `so_phong` unique | TV2/TV5, dung chung |
| `CHANG_LUU_TRU` | PK `ma_chang`; FK don/phong/nhan vien | TV2, dung chung voi TV4 |
| `VAN_HANH_PHONG` | PK `ma_phieu_vh`; FK phong/chang/su co/parent; FK vai tro nhan vien lap, phu trach, hoan tat; `loai_phieu` computed; unique filtered cho ban giao/parent | TV2 tao phieu BAN_GIAO; TV3 xu ly DON/BT |
| `SU_CO_PHONG` | PK `ma_su_co`; FK `ma_phong`, `ma_nv_ghi_nhan` | TV3 |
| `VAT_TU` | PK `ma_vat_tu`; ton `so_luong_ton decimal(12,3)` default 0; FK/check so luong va gia | TV3, quy trinh ton can phoi hop |
| `DICH_VU` | PK `ma_dich_vu`; tinh phi `co_tinh_phi`, gia `gia_hien_hanh` | TV3 danh muc; dung chung voi TV4 |
| `CHUNG_TU_KHO` | PK `ma_chung_tu`; loai NHAP/XUAT; FK `ma_nv_lap`; `luc_lap`, `luc_ghi_so`; check trang thai ghi so | TV3, ton kho dung chung |
| `CHI_TIET_CHUNG_TU_KHO` | PK `ma_dong_kho`; FK chung tu/vat tu; `so_luong decimal(12,3)>0` | TV3 |
| `PHAT_SINH_CHANG` | PK `ma_phat_sinh`; FK chang/dich vu/dong kho/nhan vien; check chinh xac mot nguon; gia chot, goi/tinh phi; unique filtered dong kho; trang thai xac nhan can `luc_xac_nhan` | TV3 tao, TV4 doc de lap hoa don |
| `NHAT_KY_KIEM_TOAN` | PK `ma_nhat_ky`; tai khoan, nhan vien/khach, action, doi tuong, khoa, JSON truoc/sau | TV5/co che audit dung chung |

Main schema tong cong 39 bang, 320 cot, 18 computed columns, 94 FK, 89 CHECK va 68 index. Schema bundle khong khai bao view/procedure/function/trigger; cac TV co bo programmable objects rieng, trong do co TV1/2/4/5 nhung chua co TV3 tren main. Main da co audit triggers dung chung bang `NHAT_KY_KIEM_TOAN`; khong co bang `AUDIT_LOG` rieng.

## Anh xa ten cu sang DDL chuan

| SQL TV3 cu | DDL main | Ket luan |
|---|---|---|
| `SU_CO` | `SU_CO_PHONG` | Sai ten bang |
| `CT_CHUNG_TU_KHO` | `CHI_TIET_CHUNG_TU_KHO` | Sai ten bang |
| `VAN_HANH_PHONG.ma_nhan_vien` | `ma_nv_lap`, `ma_nv_phu_trach`, `ma_nv_hoan_tat` | Khong co cot cu; phai dung dung vai tro |
| `VAN_HANH_PHONG.thoi_diem_hoan_thanh` | `luc_hoan_tat` | Sai ten cot |
| `VAN_HANH_PHONG.loai_phieu='DON_PHONG'` | computed `loai_phieu='DON'` | Sai gia tri; DON lay phong tu phieu BAN_GIAO cha |
| `PHONG.tang` | khong co | Khong ton tai |
| `SU_CO.ma_nhan_vien` | `SU_CO_PHONG.ma_nv_ghi_nhan` | Sai ten bang/cot |
| `VAT_TU.tinh_phi/don_gia_hien_hanh` | `co_tinh_phi/gia_ban_hien_hanh` | Sai ten cot |
| `CHUNG_TU_KHO.ma_nhan_vien/thoi_diem_lap` | `ma_nv_lap/luc_lap` | Sai ten cot |
| `PHAT_SINH_CHANG.ma_nhan_vien/don_gia_chot/thoi_diem_ghi_nhan` | `ma_nv_ghi_nhan/don_gia_ap_dung/thoi_diem_su_dung` | Sai ten cot |
| `AUDIT_LOG` | `NHAT_KY_KIEM_TOAN` | Bang cu khong co; phai dung bang audit da co |

## Danh gia san pham TV3 sau doi chieu

### 20 truy van

Da chinh sua sang ten bang/cot DDL: Q02-Q05, Q06-Q08, Q09-Q10, Q11-Q18, Q19. Q02/Q03/Q10/Q17 dua phong cua phieu DON ve phong cha `ma_phieu_ban_giao`; Q11/Q12/Q16/Q20 phan biet nguoi duoc giao voi nguoi hoan tat. Q14 chi tinh chung tu da ghi so; Q15 chi tinh dong `DA_XAC_NHAN`, `tinh_phi=1`, `thuoc_goi=0`. Q20 la relational division theo tap loai DON/BT da giao cho nhan vien, va so sanh `ma_nv_hoan_tat`.

Q01 doc danh muc NHAN_VIEN. Q02/Q03/Q17 co LEFT JOIN de giu phieu thieu lien ket optional. Q10 gom phong nguon/dich va phong cha DON truoc OUTER JOIN. Cac truy van chua duoc chay; can review semantics/status voi chu nghiep vu va SQL Server.

### Ba view

`vw_TV3_CongViecNhanVien`: dung ba role nhan vien va phong cha DON; cac quan he toi PK khong nhan ban dong. `vw_TV3_ThongKeSuCo`: `SU_CO_PHONG`/`PHONG`/`NHAN_VIEN`, giu mot dong moi su co. `vw_TV3_TinhHinhKho`: ton truc tiep tu `VAT_TU.so_luong_ton`; gia hien thi la gia ban, khong tinh gia tri ton/gia von. View khong tu loc hang theo nhan vien; quyen bang goc can bi thu hoi neu dung view de gioi han cot.

### Ba procedure va hai function

- `sp_TV3_TiepNhanCongViec(@MaPhieuVH int,@MaNhanVien int)`: gan `ma_nv_phu_trach` cho DON/BT chua hoan tat; chua co quy tac tranh trung lich.
- `sp_TV3_TaoPhieuXuatKho`: mot vat tu/dong moi lan; header XUAT ghi so trong transaction; trigger cap nhat ton mot lan, procedure khong tru ton.
- `sp_TV3_XacNhanPhatSinh(@MaPhatSinh int)`: chi chuyen row pending sang DA_XAC_NHAN neu nguon hop le; khong ghi hoa don TV4. Gia da duoc chot truoc luc xac nhan.
- `fn_TV3_TinhTonKho`: tra `decimal(12,3)` tu cot ton chuan.
- `fn_TV3_TinhChiPhiPhatSinh`: chi cong dong da xac nhan, tinh phi, ngoai goi theo `don_gia_ap_dung`.

Kieu tham so/return dua theo DDL chinh thuc. Van can kiem tra version SQL Server cho CREATE OR ALTER va xac nhan quy trinh cap nhat ton nhap.

### Hai trigger

`trg_TV3_KiemSoatXuatKho` tren `CHI_TIET_CHUNG_TU_KHO`: xu ly tap inserted, gom theo vat tu va UPDATE co dieu kien du ton, chi giam ton cho XUAT DA_GHI_SO. INSERT NHAP khong tang ton; can chu so huu quyet dinh luong ghi so NHAP. Procedure khong giam ton lan nua. Dong XUAT da co trong deleted bi cam sua/xoa. Cap nhat nguyen tu dua tren update lock va CHECK so ton khong am; van can kiem thu concurrency tren DB test.

`trg_TV3_AuditLog` tren `VAN_HANH_PHONG`: ghi tung dong insert/update/delete vao bang co san `NHAT_KY_KIEM_TOAN`, truoc/sau JSON, action, khoa va ORIGINAL_LOGIN. Neu login khong map duoc `NHAN_VIEN.sql_login`, `ma_nhan_vien` null. Loi audit lam rollback statement (fail-closed). Trigger khong tu ghi lai `VAN_HANH_PHONG`, tranh de quy.

### Nam index va benchmark

Index ung vien da doi bang/cot; chi so 4 dung bang `CHI_TIET_CHUNG_TU_KHO`, so 2 dung `SU_CO_PHONG`, so 3 dung `luc_lap`. Index 1 tren computed `loai_phieu`, can xac nhan SET options/eligibility va overlap tren database dich. Index guard kiem tra leading key de tranh trung lap don gian; van can DBA review index co filter/include/key order khac. Benchmark co 6 truy van Q03, Q09, Q13, Q14, Q15, Q19 dung ten chuan va chi SELECT/STATISTICS. Chua do vi khong co test DB/data duoc xac nhan; khong co so lieu hieu nang tu tao.

## Cac diem can chu so huu xac nhan

1. Quy trinh ghi so NHAP va XUAT, va dau moi duy nhat cap nhat `VAT_TU.so_luong_ton`. Trigger TV3 hien chi chiu trach nhiem tru XUAT.
2. Co chap nhan cam sua/xoa chi tiet XUAT sau ghi so; neu can dieu chinh thi can chung tu dao nguoc theo quy trinh chung.
3. Tinh phi goi: phat sinh thuoc goi co `tinh_phi=0`; quy tac kiem tra quota/goi va nguoi co quyen xac nhan can TV2/TV4 thong nhat.
4. Trạng thái `CHO_XAC_NHAN`/`DA_XAC_NHAN` va cac ma loai DON/BT/XUAT/NHAP duoc dung theo schema/workflow main; xac nhan dong bo trang thai tu ung dung.
5. Dinh nghia “hoan tat” cong viec theo `luc_hoan_tat`, role tao phieu DON tu TV2 va role TV3 duoc sua `VAN_HANH_PHONG`.
6. Chinh sach audit fail-closed va mapping login-to-employee; quy tac phan quyen SELECT tren view va bang goc.
7. SQL Server version, schema migration thuc te, test DB doc lap, index hien co va data workload.

## Kiem tra da lam / chua lam

- Da doc DDL/tai lieu tren ref `origin/main` va cac san pham SQL hien co tren `feature/employees`.
- Da sua trong pham vi cac SQL TV3 va tai lieu index; da them bao cao nay.
- Chua chay SQL, benchmark, test ket noi database hay xac nhan compile bang engine.
- Chua sua schema/shared SQL TV2/TV4/TV5; chua commit/push/merge.
- Working tree co thay doi du kien trong cac file neu tren; branch van `feature/employees`.
