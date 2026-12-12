# TV5 · Quản lý: tài liệu ôn vấn đáp

Mục tiêu: đọc xong trả lời được "cái này để làm gì, vì sao làm thế, bỏ đi thì hỏng chỗ nào". Không cần thuộc code. Mỗi mục có ví dụ trên dữ liệu mẫu của `database/queries/fixtures/tv5_quan_ly_fixture.sql`.

Đọc theo thứ tự: mục 1 → 2 → 3 (chuẩn hóa) → 4 (trigger) → 5 (procedure) → 6 (function) → 7 (view, quyền) → 8 (truy vấn) → 9 (sao lưu) → 10 (câu hỏi hay gặp).

---

## 1. Các bạn khác đã làm gì, TV5 phải nộp gì

| Thành viên | Đã có trên repo |
|---|---|
| TV1 Khách hàng | ERD, lược đồ, `database/001_tv1_customer.sql` (nhánh `feature/customers`) |
| TV2 Lễ tân | Bộ đầy đủ trên `main`: 20 truy vấn, 4 view + role, 2 function, 3 procedure, 2 trigger, kiểm thử, kế hoạch thực thi |
| TV3 Nhân viên/buồng phòng | ERD (nhánh `feature/employees`) |
| TV4 Thu ngân | ERD (nhánh `feature/cashier-billing`) |
| Chung | 39 bảng trong `database/schema/theo-tv/001_tao_bang_theo_tv.sql`, lược đồ TV5 trong `docs/design/tv5-luoc-do-quan-he.md` |

Yêu cầu đề bài và phần TV5 đáp ứng:

| Yêu cầu | Của TV5 |
|---|---|
| ERD + chuẩn hóa 3NF | `docs/design/ERD_TV5_QuanLy.png`, `docs/design/tv5-chuan-hoa-3nf.md` |
| ≥ 20 truy vấn | Q01–Q20 trong `database/queries/tv5_quan_ly.sql` |
| ≥ 3 view, 1 view phân quyền | 3 view, `v_TV5_KhachXemDonCuaToi` là view phân quyền |
| ≥ 3 procedure, ≥ 2 function | 4 procedure, 3 function |
| ≥ 2 trigger (1 nghiệp vụ, 1 audit) | 1 trigger nghiệp vụ + 3 trigger audit |
| Sao lưu/phục hồi | `database/backup/tv5_sao_luu_phuc_hoi.sql` |
| Kiểm thử | 27 ca, 27/27 PASS; thêm 3 ca hai phiên chạy đồng thời |
| Kế hoạch thực thi, chỉ mục | `database/performance/tv5/`: logical reads giảm 99,4% và 87,7% |

---

## 2. TV5 quản lý cái gì (nói được trong 30 giây)

Quản lý **cấu hình** mà các bộ phận khác dùng và **kiểm soát** những việc nhạy cảm:

- **Danh mục bán**: hạng phòng, phòng, gói lưu trú (gói gồm dịch vụ nào), bảng giá theo thời gian, lịch ngày lễ.
- **Nhân sự và quyền**: nhân viên, bộ phận, vai trò, phân công vai trò có thời hạn.
- **Quyết định**: xử lý sự cố, duyệt bồi thường/voucher.
- **Kiểm toán**: nhật ký ai làm gì, trước/sau ra sao.
- **Báo cáo**: công suất phòng, doanh thu, tiền thực thu.

13 bảng: `BO_PHAN, HANG_PHONG, GOI_LUU_TRU, CHI_TIET_GOI, NHAN_VIEN, BANG_GIA_PHONG, LICH_NGAY_LE, NHAT_KY_KIEM_TOAN, PHONG, VAI_TRO, PHAN_CONG_VAI_TRO, XU_LY_SU_CO, BOI_THUONG_SU_CO`.

### Đọc ERD

- Hộp xanh đậm = bảng TV5. Hộp xám nét đứt = bảng của bạn khác mà TV5 nối tới.
- Ký hiệu `(min,max)` cạnh mỗi hộp: một dòng ở đầu bên kia ứng với bao nhiêu dòng ở hộp này. Ví dụ `HANG_PHONG 1,1 — 0,N PHONG`: một hạng có 0..N phòng; mỗi phòng thuộc đúng 1 hạng.
- **Hai quan hệ n–n** được tách thành bảng kết hợp:
  - `NHAN_VIEN` n–n `VAI_TRO` → `PHAN_CONG_VAI_TRO` (thêm `tu_luc`, `den_luc` vì vai trò có thời hạn, một người có thể làm lại vai trò cũ nên khóa là `ma_phan_cong` chứ không phải cặp NV–vai trò).
  - `GOI_LUU_TRU` n–n `DICH_VU` → `CHI_TIET_GOI` (khóa ghép `ma_goi, ma_dich_vu`, thuộc tính `so_luong_kem`).
- **Hai quan hệ từ NHAN_VIEN tới PHAN_CONG_VAI_TRO**: người được phân công và người phân công. Cùng một bảng, hai vai khác nhau.
- `NHAT_KY_KIEM_TOAN` không có FK tới bảng bị sửa: `doi_tuong` + `khoa_ban_ghi` trỏ tới nhiều bảng khác nhau (đa hình), và nhật ký phải giữ được kể cả khi dòng gốc bị xóa.

---

## 3. Chuẩn hóa (chi tiết ở `docs/design/tv5-chuan-hoa-3nf.md`)

Ba câu định nghĩa phải nói được:

- **1NF**: mỗi ô một giá trị nguyên tố, không nhóm lặp. (Gói không lưu "Ăn sáng, Spa" trong một cột; tách ra `CHI_TIET_GOI`.)
- **2NF**: 1NF + thuộc tính không khóa phụ thuộc vào **toàn bộ** khóa, không phụ thuộc một phần. Chỉ đáng bàn khi khóa ghép.
  Ví dụ: nếu đặt `ten_dich_vu` vào `CHI_TIET_GOI(ma_goi, ma_dich_vu, ...)` thì `ma_dich_vu → ten_dich_vu` là phụ thuộc một phần → vi phạm 2NF. Vì vậy tên dịch vụ để ở `DICH_VU`.
- **3NF**: 2NF + không có phụ thuộc bắc cầu (khóa → A → B, A không phải khóa).
  Ví dụ: `BOI_THUONG_SU_CO` có `ma_don`. Nếu lấy được `ma_don` từ `ma_phan_hoi` thì có bắc cầu. Nhưng hồ sơ có thể đến từ quyết định xử lý sự cố **không có** phản hồi, nên không có FD `ma_phan_hoi → ma_don` trong bảng này → không bắc cầu. Thủ tục duyệt kiểm tra lại cho khớp (lỗi 55026).

Câu hỏi bẫy: **"Nhật ký lưu `tai_khoan_thuc_hien` lẫn `ma_nhan_vien`, có dư thừa không?"** Không: đây là ảnh chụp (snapshot) tại thời điểm xảy ra. Nhân viên đổi login sau này thì nhật ký vẫn phải ghi đúng login lúc đó. Giá trị lịch sử không phụ thuộc hàm vào giá trị hiện tại.

**"`BANG_GIA_PHONG` có khóa ứng viên nào?"** `ma_gia` (khóa thay thế) và `(ma_hang, loai_dem, tu_ngay)` (ràng buộc UNIQUE). Mọi cột khác phụ thuộc vào cả hai → đạt cả BCNF.

---

## 4. Trigger (`database/triggers/002_trigger_tv5.sql`)

### Bản chất

- Trigger là code **tự chạy** khi có INSERT/UPDATE/DELETE trên bảng, không ai gọi.
- AFTER trigger chạy sau khi dòng đã ghi nhưng **vẫn trong cùng giao dịch** với câu lệnh. `THROW` trong trigger → cả câu lệnh bị hủy.
- Hai bảng ảo: `inserted` (giá trị mới), `deleted` (giá trị cũ). INSERT chỉ có `inserted`, DELETE chỉ có `deleted`, UPDATE có cả hai.
- Một câu UPDATE có thể sửa 100 dòng, trigger chỉ chạy **1 lần** → phải viết theo tập (JOIN với `inserted`), không dùng biến kiểu `SELECT @x = cot FROM inserted`.

### Trigger nghiệp vụ: `TR_TV5_BANG_GIA_PHONG_khong_chong_hieu_luc`

Quy tắc: cùng hạng, cùng loại đêm thì hai mức giá không được có khoảng hiệu lực chồng nhau (nếu chồng, một đêm sẽ có hai giá).

**Vì sao không dùng CHECK?** CHECK chỉ nhìn các cột của chính dòng đang ghi. Muốn biết có chồng với **dòng khác** phải đọc nhiều dòng. CHECK `den_ngay > tu_ngay` thì được, "không chồng với dòng khác" thì không.

**Vì sao không dùng UNIQUE?** UNIQUE chỉ chặn trùng **giá trị bằng nhau**. `[01/01, 01/12)` và `[15/11, 15/12)` khác `tu_ngay` nhưng vẫn chồng.

Điều kiện chồng của hai khoảng nửa mở `[a_tu, a_den)` và `[b_tu, b_den)`:

```
a_tu < b_den AND b_tu < a_den
```

Nửa mở nghĩa là có ngày đầu, không có ngày cuối. `[01/01, 01/12)` và `[01/12, NULL)` chạm nhau ở 01/12 nhưng **không** chồng: đêm 01/12 thuộc giá mới. `den_ngay` NULL = còn hiệu lực → đổi thành `9999-12-31` khi so.

Kiểm thử T01: chèn giá hạng 1 `[15/11, 15/12)` → lỗi 55101, số dòng giữ nguyên 6.

### Ba trigger audit

`TR_TV5_BANG_GIA_PHONG_audit`, `TR_TV5_PHONG_audit`, `TR_TV5_BOI_THUONG_audit` ghi vào `NHAT_KY_KIEM_TOAN`.

- **Phân biệt thêm/sửa/xóa**: `FULL JOIN inserted i ... deleted d` theo khóa. Có `i` không có `d` = thêm; có cả hai = sửa; chỉ có `d` = xóa.
- **Trước/sau**: `FOR JSON PATH, WITHOUT_ARRAY_WRAPPER` biến một dòng thành chuỗi JSON, ví dụ `{"ma_hang":1,...} → {"ma_hang":2,...}`. Một cột chứa được mọi bảng, không cần một bảng log cho mỗi bảng.
- **Ai làm**: `ORIGINAL_LOGIN()` là login SQL thực sự. Mã nhân viên lấy theo thứ tự: `SESSION_CONTEXT(N'ma_nhan_vien')` do procedure đặt → nếu không có thì tra `NHAN_VIEN.sql_login`.
- **Vì sao audit bằng trigger chứ không để procedure ghi?** Ai đó sửa thẳng bằng `UPDATE` trong SSMS (không qua procedure) thì procedure không biết, trigger vẫn bắt được. Trigger audit **không né được** trừ khi tắt trigger.
- Trigger `PHONG_audit` dùng `IF UPDATE(ma_hang) OR UPDATE(trang_thai_kinh_doanh)` và so cũ/mới để chỉ ghi khi giá trị thật sự đổi.

Ví dụ thật (P10): quản lý đổi phòng 105 sang hạng 2 → nhật ký `DOI_HANG_PHONG`, NV 1, `{"ma_hang":1,...} → {"ma_hang":2,...}`.

---

## 5. Stored procedure (`database/procedures/002_procedure_tv5.sql`)

### Khung chung (thuộc lòng khung này là trả lời được 80% câu hỏi về procedure)

```sql
SET XACT_ABORT ON;
-- kiểm tra tham số → THROW (chưa mở giao dịch)
BEGIN TRY
    BEGIN TRANSACTION;
        EXEC sp_getapplock ...;      -- xếp hàng
        -- kiểm tra nghiệp vụ → THROW
        -- INSERT/UPDATE              (trigger chạy ở đây)
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH
```

Giải thích từng dòng:

| Thành phần | Bỏ đi thì sao |
|---|---|
| `BEGIN TRAN … COMMIT` | Thủ tục làm 2 bước (đóng giá cũ + mở giá mới). Bước 2 lỗi mà không có giao dịch thì giá cũ đã bị đóng, giá mới không có → có ngày không có giá. Giao dịch = **tất cả hoặc không gì cả** (tính nguyên tử, chữ A trong ACID). |
| `SET XACT_ABORT ON` | Một số lỗi runtime (vi phạm FK, ép kiểu) mặc định chỉ hủy câu lệnh đó, giao dịch vẫn chạy tiếp. Bật lên thì mọi lỗi đều đánh dấu giao dịch phải rollback. |
| `TRY/CATCH` | Bắt lỗi để dọn dẹp. |
| `XACT_STATE() <> 0` | Còn giao dịch mở (1 = commit được, -1 = chỉ rollback được) thì rollback. Không kiểm tra mà rollback khi không có giao dịch → lỗi mới che mất lỗi gốc. |
| `THROW;` (không tham số) | Ném lại **nguyên** lỗi gốc (mã + câu báo) cho ứng dụng. Nếu nuốt lỗi thì ứng dụng tưởng thành công. |
| `sp_getapplock` | Xem dưới. |

### Khóa ứng dụng `sp_getapplock` (chống tranh chấp)

Tình huống: hai phiên cùng lúc. Phiên A kiểm tra "phòng 105 trống" → đúng. Trước khi A kịp đổi hạng, phiên B (lễ tân) giữ phòng 105. A vẫn đổi hạng → khách của B nhận phòng sai hạng. Đây là **race condition**: kiểm tra và ghi không liền nhau.

`sp_getapplock` đặt một khóa theo **tên** tự chọn. Ai lấy khóa cùng tên thì phải chờ người trước COMMIT/ROLLBACK (`LockOwner = 'Transaction'` → tự nhả khi kết thúc giao dịch). Chờ quá 5 giây → lỗi 55000.

Điểm đáng nói khi vấn đáp: `usp_TV5_DoiHangPhong` dùng **đúng tên khóa của TV2** (`TV2:PHONG:<mã phòng>`) mà `usp_TV2_GiuPhong` dùng. Nhờ vậy quản lý đổi hạng và lễ tân giữ phòng không chen nhau được. Khóa tên khác nhau thì không chặn nhau.

### Bốn thủ tục

| Thủ tục | Nghiệp vụ | Kiểm tra chính |
|---|---|---|
| `usp_TV5_ThemBangGia` | Đổi giá: **đóng** dòng giá đang phủ ngày mới (`den_ngay = @TuNgay`), **mở** dòng mới (`den_ngay NULL`). Không UPDATE thẳng `don_gia` vì mất lịch sử giá, không đối soát được báo giá cũ. | chỉ Quản lý (55003), không lùi về quá khứ (55005), không chèn vào giữa lịch sử (55006) |
| `usp_TV5_DoiHangPhong` | Đổi hạng một phòng | phòng không có khách (55013), không có lượt giữ 30 phút (55014), không được xếp cho đơn chưa nhận (55015), không đang/sắp bảo trì (55016) |
| `usp_TV5_DuyetBoiThuong` | Duyệt hoặc từ chối hồ sơ bồi thường/voucher | chỉ Quản lý (BR36), hồ sơ đang `CHO_DUYET` (55022), voucher phải có mã (55023) và mã chưa dùng (55025) |
| `usp_TV5_PhanCongVaiTro` | Giao vai trò cho nhân viên từ một thời điểm | NV còn hoạt động (55031), không có phân công cùng vai trò/bộ phận còn hiệu lực (55033) |

Chi tiết hay bị hỏi:

- `SCOPE_IDENTITY()` lấy mã IDENTITY vừa sinh **trong phạm vi này**. Không dùng `@@IDENTITY` vì trigger audit cũng INSERT vào bảng có IDENTITY → `@@IDENTITY` trả mã của nhật ký.
- `usp_TV5_DuyetBoiThuong` đọc hồ sơ với `WITH (UPDLOCK, HOLDLOCK)`: khóa dòng ngay lúc đọc, giữ đến hết giao dịch → hai quản lý không cùng duyệt một hồ sơ.
- `sp_set_session_context 'ma_nhan_vien'` trong `DoiHangPhong`: truyền "ai đang làm" xuống trigger audit, vì trigger không nhận tham số.
- Kiểm tra tham số **trước** `BEGIN TRAN`: lỗi rẻ thì báo sớm, không cần mở giao dịch.

---

## 6. Function (`database/functions/002_function_tv5.sql`)

| Function | Loại | Trả về |
|---|---|---|
| `ufn_TV5_CapQuyen(@MaNhanVien, @ThoiDiem)` | scalar | 2 = Quản lý, 1 = Trưởng bộ phận, 0 = không có quyền |
| `ufn_TV5_CongSuatPhong(@TuNgay, @DenNgay)` | scalar | % công suất |
| `ufn_TV5_TienThucThu(@TuLuc, @DenLuc)` | inline table-valued | tiền vào, tiền hoàn, tiền ròng |

**Function khác procedure ở đâu?** Function trả giá trị, dùng được **bên trong** SELECT/WHERE, **không được** sửa dữ liệu (INSERT/UPDATE bảng thật), không dùng TRY/CATCH hay giao dịch. Procedure làm được mọi thứ nhưng phải gọi bằng EXEC. Nên: tính toán → function; ghi dữ liệu → procedure.

**`CapQuyen` tính theo thời điểm**: Lan là Buồng phòng đến 01/06/2026, sau đó là Trưởng bộ phận. `CapQuyen(5, '2026-05-01') = 0`, `CapQuyen(5, '2026-12-05') = 1`. Phân công còn hiệu lực tại `t` khi `tu_luc <= t AND (den_luc IS NULL OR t < den_luc)` (lại là nửa mở). Cả 3 procedure đều gọi function này → quy tắc quyền viết **một chỗ**.

**Công suất phòng** = số đêm có khách / số đêm bán được × 100.
Ví dụ kỳ `[01/12, 08/12)` (7 đêm), 7 phòng kinh doanh = 49 đêm, trừ 3 đêm phòng 202 bảo trì từ 05/12 = 46. Có 11 đêm có khách → 11/46 = **23.91%**. Trả NULL khi kỳ sai hoặc mẫu số ≤ 0 (không chia cho 0).

**Vì sao `TienThucThu` là inline TVF chứ không phải multi-statement?** Inline chỉ có một câu SELECT; SQL Server "dán" nó vào truy vấn gọi như một view có tham số, nên tối ưu được (ước lượng số dòng đúng, dùng chỉ mục). Multi-statement thì SQL Server coi như hộp đen.

Kết quả kỳ `[01/12, 08/12)`: vào 5.255.000, hoàn 330.000, ròng 4.925.000.

---

## 7. View và phân quyền (`database/views/004_view_tv5.sql`, `005_quyen_tv5.sql`)

### View là gì

Một câu SELECT được đặt tên, **không lưu dữ liệu** (trừ indexed view). Dùng để: che độ phức tạp (báo cáo JOIN nhiều bảng), và **che dữ liệu** (phân quyền).

### View phân quyền `v_TV5_KhachXemDonCuaToi`

- **Ẩn cột**: không có `so_giay_to`, số điện thoại, email.
- **Ẩn dòng**: `WHERE kh.sql_login = USER_NAME()` → mỗi khách chỉ thấy đơn của mình. Kiểm thử V01: `kh_minh` thấy đơn 1, 2, 7; `kh_hoa` thấy 3, 4.
- Role `rl_TV5_KhachHang` chỉ được `SELECT` trên view, **không** có quyền trên `KHACH_HANG`. V02: `kh_minh` SELECT thẳng bảng → lỗi 229 (permission denied).

**Câu hỏi chắc chắn gặp: "Khách không có quyền trên bảng, sao đọc view được?"**
→ **Ownership chaining** (chuỗi sở hữu). View và bảng cùng chủ sở hữu (`dbo`). Khi người dùng có quyền trên view, SQL Server chỉ kiểm tra quyền ở view, không kiểm tra lại các bảng bên dưới. Cùng cơ chế đó cho phép cấp `EXECUTE` procedure mà không cấp quyền UPDATE bảng: người dùng chỉ sửa dữ liệu được **qua đúng đường** procedure đã kiểm tra.

### Ba role

| Role | Được làm |
|---|---|
| `rl_TV5_KhachHang` | đọc view của khách |
| `rl_TV5_BaoCao` | đọc view báo cáo, gọi function báo cáo; **không** gọi procedure (V03: lỗi 229) |
| `rl_TV5_QuanLy` | thành viên của BaoCao + EXECUTE 4 procedure |

Kiểm thử dùng `CREATE USER ... WITHOUT LOGIN` + `EXECUTE AS USER = 'kh_minh'` để giả làm người dùng, rồi `REVERT`.

### Hai view báo cáo

- `v_TV5_TienThucThuTheoNgay`: gộp (UNION ALL) tiền cọc, tiền thu, tiền hoàn theo ngày.
- `v_TV5_SuDungVatTu`: theo vật tư và tháng, nhập bao nhiêu, xuất bán bao nhiêu, xuất nội bộ bao nhiêu; chỉ tính chứng từ đã ghi sổ.

---

## 8. Truy vấn (`database/queries/tv5_quan_ly.sql`)

Bảng đối chiếu yêu cầu:

| Kỹ thuật | Truy vấn |
|---|---|
| JOIN ≥ 3 bảng | Q07, Q10, Q15 |
| OUTER JOIN | Q01, Q10, Q19 |
| GROUP BY + HAVING | Q12, Q16 |
| Truy vấn con tương quan | Q06, Q19 |
| CTE thường | Q08, Q19 |
| CTE đệ quy | Q05, Q06 |
| Window function | Q04 (LAG), Q07 (RANK), Q09 (SUM/AVG OVER), Q13 (LEAD, ROW_NUMBER) |
| NOT EXISTS / phép chia | Q03, Q11, Q14, Q20 (chia) |

### Năm câu cần giải thích được

**Q05 – CTE đệ quy gom ngày lễ liên tiếp.** CTE đệ quy có 2 phần nối bằng `UNION ALL`:
1. **Neo**: ngày lễ mà hôm trước **không** phải ngày lễ = ngày đầu dịp (24/12, 31/12).
2. **Đệ quy**: từ ngày đang có, nối sang hôm sau nếu hôm sau cũng là lễ. Lặp đến khi không nối được.
Kết quả: dịp 24–25/12 (2 ngày), dịp 31/12–01/01 (2 ngày). `OPTION (MAXRECURSION 366)`: mặc định tối đa 100 vòng; đặt giới hạn để không lặp vô hạn nếu viết sai.

**Q06 – CTE đệ quy sinh lịch.** Bảng không có sẵn danh sách ngày; muốn công suất **từng ngày** kể cả ngày không có khách thì phải tự sinh ngày: neo = `@Tu`, đệ quy = ngày + 1 cho tới `@Den`.

**Q19 – Truy vấn con tương quan.** Câu con `WHERE y.ma_hang = x.ma_hang` dùng giá trị của dòng ngoài → chạy lại cho **từng** phòng, tính trung bình của **đúng hạng** phòng đó. Khác truy vấn con thường (chạy một lần). Lỗi đã sửa: phòng không có chặng nào, LEFT JOIN cho NULL, nếu không chặn `c.ma_chang IS NULL` thì tính nhầm thành cả kỳ 37 đêm.

**Q20 – Phép chia quan hệ.** "Dịch vụ có trong **tất cả** gói đang bán". SQL không có "với mọi", nên đổi thành phủ định kép: *không có gói nào mà không chứa dịch vụ đó*:

```sql
WHERE NOT EXISTS (SELECT gói đang bán g
                  WHERE NOT EXISTS (SELECT CHI_TIET_GOI có g và dv))
```

Kết quả: Ăn sáng, Đưa đón. Thêm `EXISTS (gói đang bán)` vì nếu không có gói nào thì "với mọi" đúng hiển nhiên → mọi dịch vụ đều được chọn.

**Window function khác GROUP BY:** GROUP BY gộp nhiều dòng thành một. Window (`OVER`) tính trên nhóm nhưng **giữ nguyên từng dòng**. Q09: mỗi ngày vẫn một dòng, thêm cột lũy kế `SUM(...) OVER (ORDER BY ngay)` và trung bình kỳ `AVG(...) OVER ()`. Q04: `LAG(don_gia) OVER (PARTITION BY ma_hang, loai_dem ORDER BY tu_ngay)` lấy giá lần trước để tính % tăng (550k so với 500k = +10%).

**HAVING khác WHERE:** WHERE lọc dòng **trước** khi gộp, HAVING lọc nhóm **sau** khi gộp, dùng được hàm gộp (`HAVING COUNT(*) >= @N`).

---

## 9. Sao lưu và phục hồi (`database/backup/tv5_sao_luu_phuc_hoi.sql`)

Kịch bản: sao lưu → "lỡ tay" xóa giá hạng 2 → phục hồi ra CSDL **mới** → chép lại đúng phần mất.

| Bước | Lệnh | Bản chất |
|---|---|---|
| 1 | `BACKUP DATABASE ... WITH COPY_ONLY, INIT, CHECKSUM` | Chép toàn bộ trang dữ liệu + phần log cần thiết vào một file `.bak`. `COPY_ONLY`: bản ngoài kế hoạch, không làm lệch chuỗi backup chính thức (differential vẫn tính từ bản full chính). `INIT`: ghi đè file cũ. `CHECKSUM`: tính mã kiểm tra. |
| 2 | `RESTORE VERIFYONLY` | Đọc lại file xem đọc được, không hỏng. Không phục hồi thật. |
| 4 | `DELETE` hạng 2 | Trigger audit ghi `XOA_GIA` → biết ai xóa. |
| 5 | `RESTORE FILELISTONLY` rồi `RESTORE DATABASE ... WITH MOVE` | Lấy tên logic file .mdf/.ldf trong bản sao lưu; `MOVE` đặt file vật lý ở tên mới vì file cũ CSDL nguồn đang dùng. |
| 6–7 | So sánh, `INSERT ... WHERE NOT EXISTS` với `IDENTITY_INSERT ON` | Chép đúng dòng bị mất, giữ nguyên mã cũ. |

Kết quả: 6 dòng → xóa còn 4 → bản phục hồi 6 → chép lại về 6.

**Vì sao phục hồi ra CSDL mới, không đè lên CSDL đang chạy?** Đè lên thì mất **mọi** thay đổi hợp lệ sau thời điểm backup (đơn mới, thanh toán mới). Phục hồi ra chỗ khác rồi chỉ chép phần bị mất thì giữ được cả hai.

Có thể bị hỏi thêm: **Full / Differential / Log** khác nhau? Full = toàn bộ; Differential = phần thay đổi từ bản full gần nhất; Log = các giao dịch từ bản log trước, cho phép phục hồi tới một thời điểm (`STOPAT`) — cần recovery model FULL. Lịch sử backup/restore xem trong `msdb.dbo.backupset`, `msdb.dbo.restorehistory`.

---

## 9b. Chỉ mục và kế hoạch thực thi (`database/performance/tv5/`)

- **Chỉ mục** là một cây B-tree sắp sẵn theo cột khóa, giống mục lục cuối sách. Không có chỉ mục thì muốn tìm "nhật ký tháng 11" phải lật từng trang (**Scan**). Có chỉ mục theo `thoi_diem` thì nhảy thẳng tới đoạn tháng 11 (**Seek**).
- **Kế hoạch thực thi** (execution plan) là cách SQL Server quyết định chạy câu lệnh. Trong SSMS bấm Ctrl+M rồi chạy để xem. Đọc từ phải sang trái: `Clustered Index Scan` (đọc cả bảng), `Index Seek` (nhảy thẳng), `Key Lookup` (quay về bảng lấy thêm cột), `Sort`, `Hash Match`.
- **Logical reads**: số trang 8 KB SQL Server phải đọc, xem ở tab Messages khi bật `SET STATISTICS IO ON`. Đây là thước đo chính vì nó không phụ thuộc máy nhanh hay chậm.
- Kết quả trên 300.000 dòng nhật ký: P1 (báo cáo theo kỳ) giảm từ 15.067 xuống 87 trang đọc; P2 (lịch sử một bản ghi) giảm từ 15.065 xuống 1.846.
- **INCLUDE**: chép thêm cột vào chỉ mục để câu truy vấn đọc xong ngay ở chỉ mục, không cần Key Lookup. P1 có INCLUDE nên không còn lookup. P2 cố ý không INCLUDE hai cột JSON rất to, vì làm vậy gần như nhân đôi dung lượng nhật ký.
- **Thứ tự cột khóa**: `(doi_tuong, khoa_ban_ghi, thoi_diem)`. Hai cột lọc bằng (`=`) đứng trước, cột sắp xếp đứng sau, nên kết quả ra đã sắp sẵn và plan không còn `Sort`.
- **Cái giá**: mỗi lần INSERT phải ghi thêm vào 2 cây, và tốn thêm khoảng 29% dung lượng. Đánh đổi được vì nhật ký chỉ thêm, không sửa, mà lại hay phải tra cứu.

## 9c. Hai phiên đồng thời (`database/procedures/tests/102_hai_phien_tv5.sql`)

Dùng để chứng minh khóa có tác dụng thật, không chỉ nói lý thuyết:

- C01: lễ tân đang giữ khóa phòng 105 → quản lý đổi hạng phải chờ 5 giây rồi lỗi 55000. Phòng không bị đổi.
- C02: lễ tân nhả khóa sau 2 giây → quản lý chờ rồi đổi hạng thành công (chỉ phải xếp hàng).
- C03: hai lần bấm cùng lúc, một duyệt và một từ chối cùng một hồ sơ → lần sau bị `UPDLOCK` chặn, chờ lần trước commit, rồi thấy hồ sơ đã duyệt nên báo lỗi 55022. Hồ sơ không thể vừa duyệt vừa bị từ chối.

---

## 10. Câu hỏi vấn đáp hay gặp

1. **Ràng buộc nào dùng CHECK, nào phải dùng trigger?** CHECK: điều kiện trên một dòng (`gia_tri > 0`, duyệt thì phải có người duyệt và thời điểm). Trigger/procedure: điều kiện cần đọc dòng khác hoặc bảng khác (không chồng giá, phòng không có khách khi đổi hạng).
2. **Nếu bỏ giao dịch trong `ThemBangGia`?** Bước mở giá mới lỗi thì giá cũ đã bị đóng → có ngày không có giá.
3. **Vì sao phải `sp_getapplock` dù đã có giao dịch?** Giao dịch bảo đảm tất cả-hoặc-không, nhưng hai giao dịch vẫn có thể cùng đọc "phòng trống" rồi cùng ghi. Khóa bắt chúng xếp hàng.
4. **Trigger chạy trước hay sau khi ghi? Lỗi trong trigger thì sao?** AFTER: sau khi ghi, trong cùng giao dịch; THROW → câu lệnh bị hủy.
5. **Câu UPDATE sửa 10 dòng thì trigger chạy mấy lần?** Một lần; `inserted`/`deleted` có 10 dòng.
6. **Khách không có quyền bảng sao đọc được view?** Ownership chaining.
7. **`USER_NAME()` khác `ORIGINAL_LOGIN()`?** `USER_NAME()` là user trong CSDL hiện tại (đổi theo `EXECUTE AS`); `ORIGINAL_LOGIN()` là login lúc kết nối, không đổi → dùng cho audit.
8. **Vì sao bảng giá có `tu_ngay/den_ngay` chứ không chỉ một cột `don_gia` trong `HANG_PHONG`?** Giá đổi theo thời gian; đơn đã báo giá phải tra được giá tại ngày đó; thêm giá lễ riêng.
9. **Khoảng nửa mở có lợi gì?** Hai khoảng liền nhau dùng chung một mốc (`den` cũ = `tu` mới), không bị hở hay trùng một ngày, số đêm = `DATEDIFF(day, tu, den)`.
10. **Vì sao `CapQuyen` là function?** Ba procedure cùng cần, dùng được trong IF/WHERE, chỉ đọc không ghi.
11. **CTE đệ quy dừng khi nào?** Khi phần đệ quy không sinh thêm dòng nào; hoặc khi vượt MAXRECURSION (báo lỗi).
12. **Bảng nào là thực thể kết hợp? Vì sao `PHAN_CONG_VAI_TRO` không dùng khóa `(ma_nhan_vien, ma_vai_tro)`?** Vì một người có thể làm lại vai trò cũ ở đợt khác → cặp đó lặp lại; dùng `ma_phan_cong` và chặn trùng **hiệu lực** bằng procedure (55033).
13. **Đổi hạng phòng có cần sửa các đơn cũ không?** Không: đơn đã trả phòng lưu đơn giá đã chốt ở chặng. Chính vì đơn tương lai dựa trên hạng cũ nên thủ tục chặn đổi hạng khi phòng còn lịch (55013–55016).
14. **Kiểm thử chứng minh gì?** 27 ca: mỗi quy tắc có ca đúng (thực hiện được, có nhật ký) và ca sai (đúng mã lỗi, dữ liệu không đổi). Kết quả lưu ở `database/procedures/tests/ket-qua-tv5.txt`, `database/triggers/tests/ket-qua-tv5-trigger.txt` và `database/views/README_tv5.md`.
15. **Chỉ mục có nhược điểm gì? Sao không tạo chỉ mục cho mọi cột?** Mỗi chỉ mục làm INSERT/UPDATE chậm hơn và tốn dung lượng. Chỉ tạo cho câu truy vấn hay dùng, đọc nhiều mà kết quả ít.

### Cách tự kiểm tra trước khi thi

Mở SSMS, dựng CSDL theo `database/README_tv5.md`, rồi tự làm:

```sql
-- Xem trigger chặn chồng giá
INSERT dbo.BANG_GIA_PHONG (ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat)
VALUES (1, 'THUONG', '2026-11-15', '2026-12-15', 999000, 1, SYSDATETIME());   -- lỗi 55101

-- Lễ tân thử sửa giá
EXEC dbo.usp_TV5_ThemBangGia 1, 'THUONG', '2026-12-31', 600000, 2;              -- lỗi 55003

-- Quản lý sửa giá rồi xem nhật ký
EXEC dbo.usp_TV5_ThemBangGia 1, 'THUONG', '2026-12-31', 600000, 1;
SELECT * FROM dbo.BANG_GIA_PHONG WHERE ma_hang = 1 AND loai_dem = 'THUONG';
SELECT TOP (5) * FROM dbo.NHAT_KY_KIEM_TOAN ORDER BY ma_nhat_ky DESC;
```

Đọc được kết quả và giải thích vì sao ra như vậy là đủ để trả lời vấn đáp.
