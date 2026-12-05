# Chỉ mục và hiệu năng TV2 · HotelBooking

Trên SQL Server 17.0.1000.7, DB thử `HotelBooking_Seed_TV2_1ac6ec49` ở compatibility level 170. Sau khi thêm năm chỉ mục, trung vị logical reads giảm **83,5% ở Q02**, **99,4% ở Q03** và **65,8% ở Q04**. Cả ba giữ nguyên toàn bộ tập kết quả. Cùng seed và tham số được dùng xuyên suốt.

## Dữ liệu và bộ đo

DDL lấy từ hai file [theo TV mốc 021](../../schema/theo-tv/). [Seed gốc](../../seed/001_du_lieu_mau_hieu_nang.sql) có 100.000 đơn, 100.000 lượt giữ, 20.000 khách và 200 phòng. Lần đo chỉ thay khai báo `@Moc` trong bản sao seed thành **04/12/2026 10:00:00** giờ khách sạn. Seed gốc giữ nguyên. Có đúng 100 lượt còn hiệu lực tại T. Phòng **Mẫu-001** thuộc hạng 1, được giữ từ 09:59 đến 10:29 cho kỳ `[06/12, 07/12)`.

[002_truy_van_tv2.sql](002_truy_van_tv2.sql) lấy thân Q02, Q03, Q04 từ [truy vấn đã chốt](../../queries/tv2_le_tan.sql). Chỉ các giá trị tham số thử và phần bật thống kê thay đổi. Không dùng hint chỉ mục. Mỗi phía đo **1 lượt làm nóng và 7 lượt tính trung vị**. [Bộ đo PowerShell](005_do_va_luu_plan.ps1) bật `SET STATISTICS IO, TIME, XML`, lấy thời gian câu SELECT cuối của mỗi khối, cộng logical reads trên các dòng Table trong Messages và lưu actual plan của lượt đo thứ nhất. CPU tính theo độ phân giải của SQL Server, nên mốc 0 ms có thể là thời lượng thấp hơn độ phân giải báo cáo. Số elapsed dùng Messages, không tính thời gian SSMS vẽ kết quả. Không xóa cache máy chủ.

Giữ cả ba câu vì mỗi baseline có một đường truy cập đọc trên 1.000 trang logic cho một tập kết quả nhỏ. Đây là số đo trên seed giả ở máy thử, chưa suy ra thời gian chậm trong môi trường vận hành.

## Kết quả trước/sau

| Câu | Tham số | Dòng trước → sau | Elapsed ms trước → sau | CPU ms trước → sau | Logical reads trước → sau |
| --- | --- | ---: | ---: | ---: | ---: |
| Q02 · Phòng trống toàn kỳ | Hạng 1, [06/12, 07/12), 10:00 | 108 → 108 | 35 → 10 | 16 → 0 | 2.225 → 367 |
| Q03 · Lượt giữ sắp hết hạn | 10:15 | 66 → 66 | 24 → 6 | 16 → 0 | 1.399 → 8 |
| Q04 · Đơn chờ không còn lượt giữ | 10:30 | 100 → 100 | 18 → 8 | 15 → 0 | 2.287 → 782 |

Bộ đo kiểm số dòng ở tất cả các lượt, loại trường hợp Q02 trả Mẫu-001 và so **mọi cột của mọi dòng**, gồm cả dòng trùng nếu có. Mỗi dòng kết quả được chép thành JSON, sắp xếp theo nội dung và băm SHA-256. Băm của hai phía khớp cho cả ba câu, và mọi phương án thăm dò cũng trả cùng tập dữ liệu. [Bảng kiểm băm và tháo/cài lại](evidence/doi-chieu.txt).

| Câu | Actual plan trước | Actual plan sau | Thay đổi để chỉ trên plan |
| --- | --- | --- | --- |
| Q02 | [before-Q02](evidence/before-Q02.sqlplan) | [after-Q02](evidence/after-Q02.sqlplan) | Nhánh giữ đọc 100.000 dòng từ `PK_LUOT_GIU_PHONG` trước, sau đó `Index Seek` đọc 100 dòng qua `IX_TV2_GIU_phong_het_han`. Nhánh đơn đã xác nhận chuyển từ scan đọc 100.000 dòng sang seek vào tập filtered rỗng. |
| Q03 | [before-Q03](evidence/before-Q03.sqlplan) | [after-Q03](evidence/after-Q03.sqlplan) | `Clustered Index Scan` đọc 100.000 lượt giữ đổi thành `Index Seek` theo `luc_het_han`, đọc 66 lượt qua `IX_TV2_GIU_het_han`. |
| Q04 | [before-Q04](evidence/before-Q04.sqlplan) | [after-Q04](evidence/after-Q04.sqlplan) | Scan chính của `DON_DAT_PHONG` đọc 100.000 dòng đổi thành scan 100 dòng trên filtered index. Hai nhánh dò lượt giữ dùng chỉ mục covering thay cho seek chỉ mục gốc rồi quay về clustered index để đọc cột thời gian. |

Số liệu theo lượt và dòng Messages gốc được giữ riêng. [CSV trước](evidence/before-runs.csv), [CSV sau](evidence/after-runs.csv), [Messages trước](evidence/before-messages.txt), [Messages sau](evidence/after-messages.txt), [CSV thăm dò](evidence/ablation-runs.csv).

## Chỉ mục gốc và năm chỉ mục chốt

- `LUOT_GIU_PHONG` đã có PK clustered `(ma_giu)`, UNIQUE `UX_LUOT_GIU_PHONG_don_giu(ma_don, ma_giu)` và UNIQUE lọc `UX_LUOT_GIU_PHONG_don_xac_nhan(ma_don)` cho lượt kết thúc vì xác nhận đặt.
- `DON_DAT_PHONG` có PK clustered `(ma_don)` và UNIQUE `(ma_luot, ma_don)`. `PHONG` có PK `(ma_phong)` và UNIQUE `(so_phong)`.
- Phần còn lại của Q02–Q04 dùng các PK theo mã ở bảng danh mục, khách, nhân viên và lượt lưu trú. `CHANG_LUU_TRU` có UNIQUE lọc đơn đang sử dụng. `VAN_HANH_PHONG` có UNIQUE lọc theo chặng/lần bàn giao và theo phiếu bàn giao có phiếu dọn. Bước 001 in metadata, thứ tự cột và bộ lọc từ DB thật.

Để cô lập ảnh hưởng, mỗi lần tháo một ứng viên khỏi bộ năm chỉ mục, giữ nguyên bốn chỉ mục kia và đo lại câu liên quan với 1 lượt nóng và 5 lượt ghi. Riêng ứng viên phòng được thử bằng cách thêm vào đủ bộ năm. Cột KiB dùng `used_page_count × 8` trên seed.

| Chỉ mục mới · bảng | Khóa theo thứ tự | INCLUDE / bộ lọc | Bằng chứng và lý do chốt | Dung lượng dùng và chi phí ghi |
| --- | --- | --- | --- | --- |
| `IX_TV2_GIU_phong_het_han` · `LUOT_GIU_PHONG` | `ma_phong, luc_het_han` | `ngay_den_giu, ngay_di_giu, luc_giu, luc_ket_thuc` | Q02 seek theo phòng rồi hạn. Khi tháo chỉ mục trong bộ, optimizer đổi đường truy cập và Q02 tăng từ 367 lên 153.526 logical reads. Đây là hiệu ứng đổi plan của tổ hợp chỉ mục, không phải mức đọc baseline. | 3.792 KiB. Thêm một entry cho mọi lượt giữ. Đổi hạn, kỳ ở hoặc kết thúc lượt chạm chỉ mục. |
| `IX_TV2_GIU_het_han` · `LUOT_GIU_PHONG` | `luc_het_han` | `ma_phong, ma_don, ma_le_tan, luc_giu, luc_ket_thuc` | Q03 quét khoảng hạn trên mọi phòng, cần hạn làm khóa dẫn đầu. Tháo chỉ mục đưa Q03 từ 8 lên 1.399 reads. Q02 vẫn 367 khi tháo riêng chỉ mục này. | 4.000 KiB. Mỗi lượt giữ và lần sửa cột thời gian có thêm chi phí cập nhật chỉ mục. |
| `IX_TV2_DON_cho_khach_ngay` · `DON_DAT_PHONG` | `ngay_den, ma_don` | `ma_luot`. Lọc `trang_thai='CHO_KHACH_XAC_NHAN'` | Q04 duyệt đúng nhóm chờ và đọc khóa nối lượt. Tháo chỉ mục tăng từ 782 lên 1.604 reads. | 16 KiB cho 100 dòng. Bảo trì khi đơn vào/ra trạng thái chờ hoặc đổi ngày đến/lượt. |
| `IX_TV2_GIU_don_het_han` · `LUOT_GIU_PHONG` | `ma_don, luc_het_han` | `luc_giu, luc_ket_thuc` | Q04 cần tìm lượt theo đơn và kiểm thời gian. UNIQUE gốc chỉ có mã đơn và mã lượt. Bỏ chỉ mục mới tăng từ 782 lên 937 reads. Elapsed của phép tháo riêng là 7 ms so với 8 ms khi đủ bộ, nên bằng chứng giữ chỉ mục này là giảm đọc, chưa thấy cải thiện thời gian riêng. | 3.200 KiB. Mỗi insert lượt giữ và update thời gian có thêm entry cần ghi. |
| `IX_TV2_DON_xac_nhan_phong_ky` · `DON_DAT_PHONG` | `ma_phong_du_kien, ngay_den` | `ngay_di`. Lọc `DA_XAC_NHAN` và phòng dự kiến khác NULL. | Q02 tìm lịch xác nhận theo phòng và giao kỳ. Tháo chỉ mục tăng từ 367 lên 1.304 reads. Seed chưa có đơn xác nhận nên bằng chứng hiện tại là tránh đọc bảng lớn để tìm tập rỗng. | 0 KiB trên seed. Có chi phí khi đơn được xác nhận, đổi phòng/kỳ hoặc rời trạng thái xác nhận. |

Không đưa ứng viên `PHONG(ma_hang, so_phong)` lọc phòng đang kinh doanh vào script. Với 200 phòng, thêm nó chỉ giảm Q02 từ 367 còn 365 reads trong phép thử. Tổng dung lượng dùng của năm chỉ mục chốt trên seed là **11.008 KiB**. Các nhận định về ghi mô tả nơi SQL Server cần duy trì chỉ mục. Chưa đo thông lượng ghi.

## Chạy lại trong SSMS

1. Tạo DB mới như `HotelBooking_Seed_TV2_Demo` bằng **Databases → New Database**. Chọn DB thử này ở ô database trên thanh công cụ. Chạy [DDL 001](../../schema/theo-tv/001_tao_bang_theo_tv.sql) và [DDL 002](../../schema/theo-tv/002_chi_muc_va_fk_bo_sung.sql) theo thứ tự.
2. Mở một bản sao không lưu đè của [seed](../../seed/001_du_lieu_mau_hieu_nang.sql). Đổi đúng khai báo thành `DECLARE @Moc datetime2(0) = '2026-12-04T10:00:00';`. Giữ các tham số mặc định rồi bấm **Execute**. Mở [001_xac_minh_seed_chi_muc.sql](001_xac_minh_seed_chi_muc.sql) và chạy để xác minh kỳ Mẫu-001 và kiểm kê chỉ mục.
3. Mở [002_truy_van_tv2.sql](002_truy_van_tv2.sql), bấm **Ctrl+M** để bật **Include Actual Execution Plan** rồi **Execute**. File tự bật `STATISTICS IO, TIME`. Ghi một lượt nóng rồi ít nhất năm lượt đo. Lưu plan thực tế bằng nhấp phải vào plan của từng câu → **Save Execution Plan As**.
4. Mở [003_tao_chi_muc_tv2.sql](003_tao_chi_muc_tv2.sql), chọn cùng DB và bấm **Execute**. Quay lại tab **002**, giữ nguyên nội dung và quy trình đo. Dùng [004_thao_chi_muc_tv2.sql](004_thao_chi_muc_tv2.sql) nếu muốn trở về baseline. Script chỉ tháo đúng năm tên chỉ mục bổ sung. Đã chạy thật phép tháo 5 → 0, cài 0 → 5 và xác nhận 68 chỉ mục gốc giữ nguyên.
5. Để thu bằng PowerShell thay cho ghi tay, chạy bên dưới từ thư mục gốc. Chạy `before` trước bước 4, sau đó `after` khi đã cài chỉ mục. Đổi thư mục đầu ra để giữ bộ bằng chứng hiện có.

```powershell
& ./database/performance/tv2/005_do_va_luu_plan.ps1 -Server 'localhost' -Database 'HotelBooking_Seed_TV2_Demo' -Phase before -OutputDirectory './ket-qua-tv2'
# Sau khi chạy 003_tao_chi_muc_tv2.sql, lặp cùng lệnh với -Phase after.
```

## Demo cho giảng viên trong 3 phút

- **0:00–0:45.** Trên DB đã seed và đã tháo chỉ mục bổ sung, mở **002**, bật **Ctrl+M**. Chạy phần bật thống kê đầu file, rồi bôi đen và chạy riêng khối Q03 trong cùng tab. Kết quả có 66 dòng. Mở **Messages**, chỉ dòng `Table 'LUOT_GIU_PHONG'` với 1.395 logical reads và dòng `SQL Server Execution Times` cuối khối.
- **0:45–1:30.** Chạy toàn bộ **003**, quay lại cùng khối Q03 và chạy lại. Chỉ vào dòng IO của `LUOT_GIU_PHONG` và số dòng 66. Trong **Execution Plan**, mở Properties của toán tử bảng giữ rồi so **Clustered Index Scan** với **Index Seek** theo hạn, từ 100.000 lượt đọc xuống 66.
- **1:30–3:00.** Mở các plan Q02 và Q04 đã lưu. Chỉ nhánh Q02 seek theo phòng và hạn, rồi nhánh Q04 scan đúng 100 đơn trên filtered index. Mở bảng trung vị và bảng kiểm tập kết quả để đối chiếu cả ba câu. Dùng **004** khi cần đưa DB thử về baseline cho lượt demo tiếp theo.

## Chưa chạy

Chưa đo trên DB chính, chưa đo tải ghi hoặc tranh chấp khi ghi, chưa thử phân bố nhiều đơn đã xác nhận, lịch bảo trì hoặc chuyển phòng theo gói trên seed hiệu năng. Kết luận theo những gì có trong seed mặc định.
