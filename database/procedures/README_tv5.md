# Stored procedure và function TV5 · Quản lý

Cài [ba hàm](../functions/002_function_tv5.sql), rồi [trigger](../triggers/002_trigger_tv5.sql), rồi [bốn thủ tục](002_procedure_tv5.sql), theo thứ tự trong [README_tv5](../README_tv5.md).

## Hợp đồng gọi

| Đối tượng | Đầu vào | Kết quả và tác động |
| --- | --- | --- |
| `usp_TV5_ThemBangGia` | Hạng, loại đêm (`THUONG`/`LE`), ngày bắt đầu, đơn giá, nhân viên | Đóng mức giá đang phủ ngày bắt đầu (`den_ngay` = ngày mới), mở mức mới `den_ngay NULL`. Trả `ma_gia_moi`. Khóa `TV5:GIA:<hạng>:<loại>`. |
| `usp_TV5_DoiHangPhong` | Phòng, hạng mới, nhân viên | Chỉ đổi khi phòng không có khách, không có lượt giữ còn hiệu lực, không được xếp cho đơn chưa nhận và không đang/sắp bảo trì (BR41). Khóa chung `TV2:PHONG:<mã>` với lễ tân. Trả phòng, hạng cũ, hạng mới. |
| `usp_TV5_DuyetBoiThuong` | Hồ sơ, nhân viên, `DA_DUYET`/`TU_CHOI`, mã voucher tùy chọn | Chỉ Quản lý (BR36). Hồ sơ phải đang `CHO_DUYET`. Voucher được duyệt phải có mã chưa dùng. Đọc hồ sơ với `UPDLOCK, HOLDLOCK`. |
| `usp_TV5_PhanCongVaiTro` | Nhân viên, vai trò, bộ phận tùy chọn, từ lúc, người phân công | Nhân viên phải còn hoạt động. Không được có phân công cùng vai trò và bộ phận còn hiệu lực. Khóa `TV5:NV:<mã>`. Trả `ma_phan_cong`. |
| `ufn_TV5_CapQuyen` | Nhân viên, thời điểm | 2 = Quản lý, 1 = Trưởng bộ phận, 0 = không có quyền. Tính theo phân công còn hiệu lực tại thời điểm đó. |
| `ufn_TV5_CongSuatPhong` | Kỳ `[từ, đến)` | Phần trăm công suất: số đêm có khách / (số phòng kinh doanh × số đêm − số đêm bảo trì). Trả NULL nếu kỳ sai. |
| `ufn_TV5_TienThucThu` | Khoảng thời gian | Hàm bảng inline: tiền vào (cọc + thu), tiền hoàn, tiền ròng. Không tính cọc bị giữ lại. |

Mọi thủ tục dùng chung một khung: `SET XACT_ABORT ON`, kiểm tra tham số, `BEGIN TRY` + giao dịch + `sp_getapplock`, kiểm tra nghiệp vụ, ghi dữ liệu, `COMMIT`. Khi lỗi: `ROLLBACK` nếu `XACT_STATE() <> 0`, rồi `THROW` lại lỗi gốc. Mã lỗi 550xx.

## Kiểm thử

| File | Nội dung | Kết quả |
| --- | --- | --- |
| [tests/101_kiem_thu_tv5.sql](tests/101_kiem_thu_tv5.sql) | F01–F03 (function), P01–P19 (procedure): mỗi quy tắc có ca thành công và ca bị chặn đúng mã lỗi, dữ liệu không đổi | 22/22 PASS, [ket-qua-tv5.txt](tests/ket-qua-tv5.txt) |
| [tests/102_hai_phien_tv5.sql](tests/102_hai_phien_tv5.sql) | Hai phiên chạy đồng thời, xem dưới | 3/3 đúng mong đợi, [ket-qua-tv5-hai-phien.txt](tests/ket-qua-tv5-hai-phien.txt) |

### Hai phiên đồng thời

| Ca | Phiên A | Phiên B | Kết quả B |
| --- | --- | --- | --- |
| C01 | Lễ tân giữ khóa phòng 105 trong 8 giây | Quản lý đổi hạng phòng 105 | Chờ 5 giây rồi lỗi 55000, phòng giữ hạng 1 |
| C02 | Như C01 nhưng chỉ giữ 2 giây | Như C01 | Chờ khoảng 1,5 giây rồi đổi hạng thành công |
| C03 | Duyệt hồ sơ #1, chưa commit trong 3 giây | Từ chối hồ sơ #1 | Bị chặn tới khi A commit, rồi lỗi 55022. Hồ sơ chỉ ở trạng thái `DA_DUYET` |

Chạy trong SSMS: mở hai tab, bật SQLCMD Mode, đặt `:setvar Ca C01` và `:setvar Phien A`/`B`, chạy tab A rồi tab B trong vòng 1 giây. Mỗi ca cần dựng lại CSDL thử.
