# TV1 — chỉ mục và đối chiếu hiệu năng lab

Theo bố cục performance/tv2: 001 metadata,002 truy vấn đo,003 tạo index,evidence. Không có PowerShell tự kết nối SQL hay script tháo index. Chỉ dùng HotelBooking_tv1_testview đã có schema39/74.

Chị tự chạy từng phần:
1. 001_xac_minh_chi_muc_tv1.sql đọc metadata trước, kiểm index đã có.
2. 002_truy_van_tv1.sql từng batch, Ctrl+M actual plan, lưu Messages và plan. Dùng cùng dữ liệu/tham số/SET options trước-sau.
3. Chỉ khi cần tự chạy 003_tao_chi_muc_tv1.sql: hai index, guard tên, không drop/rebuild index cũ.
4. Đo lại từng batch 002. Nếu index đã tạo trên lab thì không xóa để dựng lại baseline; dùng số baseline đã ghi và ghi rõ hạn chế.

Hai index:
- IX_TV1_KHOAN_COC_Don_LucNhan: (ma_don,luc_nhan) INCLUDE so_tien_nhan. ma_coc là locator clustered có sẵn.
- IX_TV1_VAN_HANH_PHONG_BaoTriChanLich: (luc_lap) INCLUDE ma_phong,ma_su_co,tu_ngay,den_ngay,loai_phieu; chỉ WHERE trang_thai='CHAN_LICH'. Đây là bản sửa lỗi10609; loai_phieu computed nên không ở filter. Procedure vẫn kiểm BT.

Số đo từ chị trong Work được chép vào evidence/doi-chieu.csv:
Q01a26→26 reads; Q01b66→66; Q0416→16. Baseline statement3/4/2ms; Q04 sau2ms. Không có số thời gian sau Q01a/b trong nguồn bàn giao nên để trống.
Baseline VAN_HANH_PHONG Q01a5,Q01b10; KHOAN_COC Q042.
Không có Messages/sqlplan gốc trong gói; không dựng giả raw evidence, không nhận đã tự chạy đo. Compilation time tách khỏi execution time. Không flush cache/DBCC, không FORCE index, không chứng minh cải thiện từ số đọc giữ nguyên hoặc mẫu quá nhỏ.
Chỉ hai index TV1, không khẳng định đủ5 index toàn nhóm.
