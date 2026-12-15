# Chương 4. Minh chứng ràng buộc nghiệp vụ

Ứng viên VD-3NF-2 có 39 bảng và 298 cột. Gói SQL cài sau khi nạp mẫu. Các phép thử chỉ đánh giá thao tác nêu ở từng dòng. Dữ liệu lịch sử trong fixture chưa được kiểm định hồi tố.

## Cách dựng và đọc bằng chứng

Tạo DB QA mới có tên `VanDap_Fixture_BR_<ma>`. Trong SSMS chọn cùng DB ở từng tab và chạy lần lượt ba tệp 001, 002, 003 trong [ứng viên 3NF](../../database/van-dap/ung-vien-3nf/), rồi chạy [gói chương 4](../../database/triggers/000_Bao_Ve_Quy_Tac_Nghiep_Vu.sql). Gói kiểm tên DB và hai dấu phiên bản trước khi cài.

Trên Windows, bốn lần gọi riêng `sqlcmd -S .\MSSQLSERVER01 -E -C -b -f 65001 -d <DB_QA> -i <tep.sql>` đều trả mã 0 trên `VanDap_Fixture_BR_261215022202`. Kiểm sys.tables/sys.columns cho kết quả 39/298. Log cài tại `%TEMP%\VanDap_Fixture_BR_261215022202-*.log`.

## Nguồn và kết quả quan sát

- TV1 cung cấp quy tắc phạm vi khách, phản hồi và cách tính hoàn theo mốc. TV2 cung cấp giữ, xác nhận, nhận trực tiếp và khóa phòng. TV3 cung cấp luồng tiếp nhận việc. TV4 cung cấp trigger đối soát, hàm cọc còn lại, view chứng từ và thủ tục quyết toán. TV5 cung cấp đổi hạng và duyệt bồi thường. Mã tổng trên khoản phân bổ và xử lý cọc được tra qua chi tiết hóa đơn tổng theo VD-3NF-2.
- Ca 01–16 do Liv chạy trên `VanDap_Fixture_BR_7260038351`; đã đối chiếu từng dòng PASS trong `%TEMP%\LivHotelBR-QA.log` và `LivHotelBR-QA-B.log`. Hai script cùng tên đuôi .sql trong TEMP chứa dữ liệu và lệnh gốc. Một số ca yêu cầu khung giờ nhận phòng, không thay đổi đồng hồ để tái hiện.
- P1–P4 dùng bốn user WITHOUT LOGIN, mỗi user đúng một role. Mỗi user kiểm tám quyền EXECUTE ban đầu, thực hiện DELETE không khớp dòng trên PHONG và gọi một thủ tục trái vai. Cả tám lần thực thi trái quyền trả 229. Toàn bộ user thử quyền được rollback. H2 và Q3 kiểm thêm hai quyền EXECUTE mới bằng lời gọi thực.
- H1–H3 dùng đơn chờ mới chưa cọc. Sai khách trả 55263 và đơn vẫn CHO_XEP. Đúng khách gọi bằng br_le_tan chuyển DA_HUY. Gọi lại trả 55263. Khoản cọc đã xử lý hoặc chưa có chính sách xác nhận cần đối soát trước khi hủy. Thủ tục chỉ ghi chứng từ, việc chuyển tiền thật thuộc hệ thống thanh toán.
- Q1 chạy hai tiến trình sqlcmd trên cùng lượt 2, hóa đơn phòng 3 và mã CH4-RACE-01. SPID 90 trả mã 0, SPID 92 trả mã 1; cùng trả hóa đơn tổng 3. Kiểm tra đúng một header. Q2 quyết toán hóa đơn phòng 2 mà không thu đủ trả 55250, không còn header CH4-UNDER-01. Q3 gọi lại Q1 bằng br_thu_ngan trả mã 1. Hai phiên riêng không chứng minh mọi lịch xen kẽ.
- C1–C4 trên DB mới, mỗi ca đóng thử chặng 3 của đơn 7 rồi INSERT chặng mới trong cùng giao dịch. Gia hạn từ 14/12/2026 đúng cuối kỳ được nhận, cách một đêm trả 55271. Chuyển sang cùng phòng trả 55271, phòng 2 được nhận ở bước kiểm chặng. Sau mỗi ca đã kiểm chặng gốc vẫn mở do rollback. Những ca này chưa thực hiện bàn giao vận hành.
- Ảnh cho báo cáo: chụp hai bộ kết quả Q1 kèm truy vấn đếm header, 15–16 cho dư nợ 1/0, P1–P4 cho quyền và C1–C4 cho chặng. Hiển thị cả tên DB QA trong ảnh.

## Ma trận BR01–BR41

Đọc cùng [quy tắc gốc](../requirements.md). Mỗi mã ca chỉ chứng minh nhánh mô tả bên dưới.

| BR | Trạng thái | Cơ chế hoặc dữ liệu liên quan | Bằng chứng và phần còn thiếu |
|---|---|---|---|
| BR01 | Có ca đạt | CHECK ngày và ufn_TV2_PhongTrongTheoKy | T2 từ chối kỳ 0 đêm; phòng đặt đến ngày 22 vẫn trống cho kỳ bắt đầu ngày 22. |
| BR02 | Có ca đạt | usp_TV2_GiuPhong, v3_LUOT_GIU_PHONG | BoundaryE thử 29 phút 59 giây còn chặn và đúng 30 phút phòng trống; 03 chuyển giữ thành lịch. |
| BR03 | Có ca đạt | usp_TV2_XacNhanDonLanDau, usp_BR_ThayPhongTruocNhan | Ca 01–03 kiểm lần đầu. SwapF thử khách đồng ý đổi trước khi nhận, giữ giá và ghi phiên bản xác nhận mới. |
| BR04 | Có ca đạt + lễ tân | Khóa TV2:DON và TV2:PHONG | QA_HaiPhienGiuVaKho: hai đơn tranh một phòng chỉ một lần giữ, phiên kia 53006. Cùng đơn tranh hai phòng chỉ một lần giữ, phiên kia 53005. Lễ tân chọn thứ tự ưu tiên trong hàng chờ. |
| BR05 | Có ca đạt | usp_TV2_CheckInTrucTiep | 04, 13, 14: đến sớm, nhận hợp lệ, nhận lặp. |
| BR06 | Một phần | Chỉ mục duy nhất chặng mở, tr_BR_ChangNoiTiep | 14 và C1–C4. Chưa thử hai đơn đồng thời của cùng lượt. |
| BR07 | Một phần | usp_BR_ChuyenPhong | D1, D2 và QA_GioVaHang: chấp thuận, khóa phòng/đơn, phòng sạch, chặn lịch, tách chặng đêm hoặc giữ chặng gói, lập bàn giao và dọn. Chưa thử hai lễ tân chuyển đồng thời. |
| BR08 | Có ca đạt | ufn_BR_GioChuyenPhong, usp_BR_ChuyenPhong | Quy tắc giờ Việt Nam [08:00,14:00). Gói xuống hạng lúc 08:00 và nâng do sự cố lúc 13:59:59. Hai mốc 07:59:59, 14:00 bị chặn. D1 kiểm đêm chuyển thuộc chặng mới. |
| BR09 | Có ca đạt | usp_TV4_ChotHoaDonPhong, tr_BR_DongPhiDungNguon | F1 giữ giá nguồn 27.000 sau khi danh mục đổi thành 45.000. Chưa bao quát mọi loại vật tư. |
| BR10 | Có ca đạt | usp_BR_TraPhong, sp_TV3_TiepNhanCongViec | D1–D2 và 10–11, 15–16 kiểm bàn giao và dọn khi chuyển hoặc trả. D1/D2 thiếu bằng chứng dọn bị từ chối. |
| BR11 | Một phần | ufn_TV2_PhongTrongTheoKy, VAN_HANH_PHONG | M1 thử chặn thường trùng chặng và chặn thường không trùng. usp_BR_ChanBaoTri có nhánh sự cố yêu cầu quyền quản lý. Chưa kiểm quyền khẩn và thông báo do lễ tân. |
| BR12 | Có ca đạt | CHUNG_TU_KHO, CHI_TIET_CHUNG_TU_KHO | K1 hai kết nối chờ cùng mốc, SPID 55 và 57. Nhập 1; chỉ một xuất 1 ghi sổ, phiên kia lỗi 55323. Tồn cuối 0 và không có chứng từ xuất thừa. Chứng từ đã ghi được khóa cả header/dòng. |
| BR13 | Một phần | tr_BR_PhiTheoChang, tr_BR_DongPhiDungNguon, usp_TV4_ChotHoaDonPhong | F1 từ chối ghi phí chưa xác nhận, chốt hóa đơn có phí chờ bị rollback. Chưa thử mọi loại nguồn kho. |
| BR14 | Một phần | tr_BR_DongPhiDungNguon, khóa duy nhất nguồn phí | F1 dòng phí 2 × 27.000 xuất hiện một lần sau khi gọi chốt lại. D2 giữ một chặng gói. Chưa kiểm đầy đủ vị trí vật lý của mọi dịch vụ. |
| BR15 | Một phần | TR_TV4_HOA_DON_PHONG_khoa_chot và khóa chặng hóa đơn | 07 từ chối mở lại. Chưa thử mọi nguồn điều chỉnh. |
| BR16 | Một phần | usp_TV4_QuyetToan, TR_TV4_PHAN_BO_THU_doi_soat | Q1–Q3, 06 và QA_HaiPhienPhanBo. Hai phiên cùng phân bổ đủ 4.104.000: một ghi, một bị chọn làm nạn nhân deadlock 1205; số dư cuối 0. |
| BR17 | Một phần | v_TV4_ChungTuHoaDonTong, usp_TV4_QuyetToan | Q1 hóa đơn dư nợ 0; 16 thu 1 đồng. Chưa đối chiếu báo cáo thực thu nhiều kỳ. |
| BR18 | Một phần + ứng dụng | v_BR_DonCuaKhach, usp_BR_YeuCauDoi, usp_BR_HuyTheoYeuCauKhach | T1 chỉ thấy đơn của khách được ánh xạ, đọc bảng gốc lỗi 229; H1–H4 kiểm hủy. Ứng dụng/lễ tân xác minh người yêu cầu. |
| BR19 | Một phần | Bốn vai trò br_* và GRANT/DENY | P1–P4. Chưa gắn danh tính SQL với mọi mã nhân viên truyền vào. |
| BR20 | Có ca đạt | ufn_TV2_PhongTrongTheoKy | BoundaryE tìm cùng phòng cùng kỳ theo mốc 29:59 và 30:00 cho kết quả khác nhau; T2 kiểm kỳ nửa mở. |
| BR21 | Một phần + lễ tân | usp_TV2_XacNhanDonLanDau, tr_BR_Don_TrangThai | 01–03 và 13 có đơn miễn cọc. Việc liên hệ và thời điểm lễ tân thao tác là bên ngoài SQL. |
| BR22 | Một phần | ufn_TV2_TinhMucCocBao | R1 gọi hàm với tổng giá 1.000 cho kết quả thường miễn 0, thường 300, lễ 1.000. Chưa thử đầy đủ nguồn tính số đêm lễ. |
| BR23 | Một phần | TR_TV4_XU_LY_COC_doi_soat, ufn_TV4_CocConLai | 05 chặn vượt. Chưa tranh hai phiên hoàn/cấn cùng khoản. |
| BR24 | Một phần | usp_BR_HuyTheoYeuCauKhach, ufn_BR_TyLeHoanKhiKhachHuy | BoundaryE kiểm đúng 48 giờ, sau biên một giây, đúng 24 giờ và sau biên một giây. H4 ghi hoàn 540.000; chưa thử toàn bộ đổi lịch trước nhận. |
| BR25 | Một phần + lễ tân | usp_BR_HuyTheoYeuCauKhach | Hủy chủ động kỳ lễ giữ cọc theo mã chính sách. Chưa thử có cọc lễ; hỗ trợ đổi và liên hệ do lễ tân. |
| BR26 | Một phần + lễ tân | usp_TV2_CheckInTrucTiep, LICH_SU_LIEN_HE | N1 kiểm trước 6 giờ, đúng 6 giờ, trước 12 giờ và đúng 12 giờ. N2 hết hạn, giữ 540.000 và không đổi đơn khác. R1 vẫn nhận sau 7 giờ, từ chối đúng 12 giờ trên bản sao QA có mốc tường minh. |
| BR27 | Có ca QA + lễ tân | CHANG_LUU_TRU cho TU_XA | R1 dùng usp_BR_GhiLienHeNhanPhong thật và bản sao QA thủ tục nhận phòng. Thiếu đồng ý bị từ chối. Có đồng ý mở chặng TU_XA; usp_BR_DongNoShow từ chối đơn đang ở. Việc khách thực sự đồng ý cần chứng cứ của lễ tân. |
| BR28 | Một phần + lễ tân | usp_TV2_GiuPhong, usp_TV2_XacNhanDonLanDau | L1 chạy usp_TV2_GiuPhong, usp_TV4_NhanCoc, usp_TV2_XacNhanDonLanDau, usp_BR_HoanCocDenTre. Đơn khác còn giữ phòng, giữ hết hạn không hồi sinh; hoàn 100 đúng một lần. Chưa thử đề xuất thay thế khi khách chọn phòng khác. |
| BR29 | Có ca đạt + lễ tân | usp_BR_ChuyenPhong, usp_BR_ThayPhongTruocNhan, usp_BR_HoanViKhongGiaoPhong, usp_TV5_DuyetBoiThuong | RankUp chặn khách tự nâng và chặn khi còn cùng hạng. SwapF thay phòng trước nhận, từ chối thay giá và ghi xác nhận mới giữ giá gói/cọc/giờ nhận. Bản sao kiểm giờ nhận dùng đúng phòng 5, xác nhận 4. FaultC hoàn 540.000 khi khách từ chối và duyệt voucher. Cuộc liên hệ, đánh giá lỗi và chuyển tiền do nhân viên/app thực hiện. |
| BR30 | Một phần | tr_BR_ChangNoiTiep | C1–C2 kiểm kỳ nối và khôi phục chặng cũ. G1–G2 dùng usp_BR_GiaHanCungPhong: từ chối thiếu đồng ý, giữ chặng cũ; phương án cùng phòng được chấp nhận mở chặng mới và hóa đơn nháp riêng. Phạm vi là gia hạn theo đêm đúng ngày chuyển kỳ, chưa xử lý đặt trước hoặc gia hạn khác phòng. |
| BR31 | Có ca đạt | usp_BR_TraSom | E1 chỉ tính hai đêm đã dùng, giữ 99 cọc dư sau cấn, rollback khi chưa đủ tiền. E2 giữ giá gói 1.800.000. Hóa đơn đêm đã chốt cần điều chỉnh riêng trước khi xử lý. |
| BR32 | Có ca đạt | usp_BR_TraPhong, tr_BR_Don_TrangThai | 08, 10, 15–16 kiểm thiếu hóa đơn, nợ 1, nợ 0, bàn giao và việc dọn. |
| BR33 | Một phần | usp_BR_DieuChinhHoaDon và tr_BR_GiuDieuChinhDaDuyet | FaultC ghi điều chỉnh -1, ánh xạ quản lý đến mã 4, giữ dòng gốc. Chưa thử cấp riêng cho trưởng bộ phận. |
| BR34 | Một phần | LUOT_LUU_TRU, DON_DAT_PHONG | N2 đóng no-show đơn 2 và xác minh trạng thái đơn 3 cùng lượt không đổi. Chưa thử toàn bộ cặp kỳ ở chồng nhau. |
| BR35 | Một phần | v_TV2_PhongDangO, usp_TV2_CheckInTrucTiep | D1–D2 kiểm phòng đang ở, lịch chặn và phiếu dọn trong luồng chuyển. Ca 13–16 theo trạng thái nhận/trả. |
| BR36 | Một phần + nhân viên | SU_CO_PHONG, XU_LY_SU_CO, usp_TV5_DuyetBoiThuong | Chưa kiểm xuyên suốt người ghi, liên hệ và duyệt. Liên hệ thực do nhân viên. |
| BR37 | Có ca đạt | usp_BR_ChuyenPhong, ufn_BR_BacHang | D2 cùng hạng, RankDown Deluxe → Standard, RankUp chặn khách tự nâng. Sự cố nâng lên Luxury khi đã hết lựa chọn cùng hạng và giá gói còn 1.800.000. Chặng, hóa đơn và dấu bàn giao được đối chiếu. |
| BR38 | Một phần | tr_BR_GiuXacNhanDaLap, tr_BR_GiuChinhSachDaChot | FaultC từ chối thay giá trên xác nhận và thay cách tính tiền đã chốt; ghi xác nhận lần kế tiếp vẫn cần ca riêng. |
| BR39 | Một phần | usp_BR_GuiPhanHoi, usp_TV5_DuyetBoiThuong, usp_BR_DieuChinhHoaDon | T1 gửi theo đúng khách, 12 chặn đổi sang đơn chưa trả, FaultC duyệt voucher có nguồn phản hồi. Chưa chạy trọn luồng tiếp nhận đến thanh toán bồi thường ngoài SQL. |
| BR40 | Một phần | usp_TV2_GiuPhong | BoundaryE kỳ 31/12–02/01 có một đêm lễ và một đêm thường: lấy giá lễ cho cả kỳ, tổng 1.600.000, cọc 100%, cờ tặng bằng 1. Chưa chứng minh khâu giao dịch vụ tặng cho khách. |
| BR41 | Một phần | usp_TV5_DoiHangPhong, tr_BR_Phong_DoiHang | 09 chặn phòng đang có khách; BoundaryE cho đổi phòng trống từ hạng 1 lên 2 và chỉ ghi một dòng audit. Chưa thử đồng thời đổi hạng với giữ phòng. |

## Kiểm tra lại các bản ghi đã cam kết

Trên DB QA 261215022202, G1–G2 dùng đơn 7. Để chạy theo giờ thực, ca chuẩn bị đưa ngày cuối chặng 3 về ngày hiện hành trong chính fixture QA rồi lập phương án cùng phòng. Lần đầu chưa ghi đồng ý trả 55275 và chặng 3 vẫn mở. Sau khi ghi đồng ý, thủ tục trả chặng 8 và kiểm được hóa đơn nháp cho chặng này. Ca H4 dùng đơn 2, khách 2, chứng từ cọc 2. Thời điểm hủy còn hơn 48 giờ trước giờ nhận 20/12/2026 14:00.

```sql
SELECT c.ma_don,c.ma_chang,c.tu_dem,c.den_dem,c.gio_ra_thuc_te,h.ma_hoa_don_phong,h.luc_chot
FROM dbo.CHANG_LUU_TRU c LEFT JOIN dbo.HOA_DON_PHONG h ON h.ma_chang=c.ma_chang
WHERE c.ma_don=7 ORDER BY c.ma_chang;

SELECT d.ma_don,d.trang_thai,k.so_tien_nhan,x.loai_xu_ly,x.so_tien,x.ma_xac_nhan
FROM dbo.DON_DAT_PHONG d JOIN dbo.KHOAN_COC k ON k.ma_don=d.ma_don
JOIN dbo.XU_LY_COC x ON x.ma_coc=k.ma_coc WHERE d.ma_don=2;
```

Trên DB QA 7260038351, xem kết quả hai phiên bằng câu dưới. Chứng từ tổng mang mã CH4-UNDER-01 phải có số dòng bằng 0.

```sql
SELECT * FROM dbo.v_TV4_ChungTuHoaDonTong WHERE ma_giao_dich_thanh_toan='CH4-RACE-01';
SELECT COUNT(*) AS so_chung_tu_sau_rollback FROM dbo.HOA_DON_TONG
WHERE ma_giao_dich_thanh_toan='CH4-UNDER-01';
```
## Đợt kiểm bổ sung trên SQL Server

Mỗi tệp [QA](../../database/triggers/tests/) chạy sau 001 → 002 → 003 → 000 trên một DB mới có tiền tố VanDap_Fixture_BR_Ch4QA_. D1 và D2 dùng giờ thật, chỉ chạy nhánh chuyển phòng từ 08:00 đến trước 14:00 giờ Việt Nam. Xem log tương ứng trong TEMP của Windows. Dữ liệu, thời điểm và phòng đích được dựng riêng trong fixture.

| Ca | DB sau tiền tố | Kết quả quan sát |
|---|---|---|
| D1, M1, N1, N2 | A1215 | PASS. Chuyển theo đêm trả chặng 5 và phiếu bàn giao 8. Chặn thường trùng chặng bị từ chối; chặn tương lai ghi phiếu 5. |
| D2 | P21215 | PASS. Chuyển gói trả lại chặng 4, tạo bàn giao 7. Ca trước trên P1215 dừng ở lỗi 547 do dữ liệu QA thiếu nhân viên kết thúc bảo trì. Đã sửa script QA, dựng lại từ đầu. |
| L1 | L1215 | PASS. Số cọc 100 hoàn một lần, giữ 4 của đơn khác vẫn mở. |
| R1 | R1215 | PASS cho bản sao riêng của thủ tục nhận phòng thay đúng hai lần đọc đồng hồ bằng tham số. Đơn 2 mở chặng 4 lúc 21:00, từ chối đúng 02:00. Bản sao đã xóa; clock máy, thủ tục thực và quyền ứng dụng không thay đổi. |
| K1 | DB VanDap_Fixture_BR_261215022202 | PASS. Hai phiên 55/57 cùng WAITFOR TIME trước khi xuất vật tư 2. Một ghi chứng từ 7, một nhận 55323. Kiểm tồn cuối và số dòng chứng từ đã cam kết. |

Đạt đã chốt thứ tự Standard Bay View < Deluxe Bay View < Luxury Corner Suite và giờ chuyển từ 08:00 đến trước 14:00 giờ Việt Nam. SQL suy cấp theo tên ba hạng, độc lập với bảng giá. Hạng mới chưa định nghĩa bị từ chối. Ca D1/D2 cũ chỉ kiểm giao dịch; bảng dưới ghi ca kiểm giờ mới.

## Quyết định đã chốt và ca kiểm bổ sung

Dùng một DB mới cho mỗi script. Sau khi chạy 001, 002, 003, chạy 000 ở tab riêng rồi mới chạy QA. Đặt hậu tố tên DB kết thúc bằng **Up** để thử nhánh nâng hạng trong QA_GioVaHang; hậu tố **Down** để thử nhánh hạ. QA_TraSom và QA_HoanLoiVaDieuChinh gọi trực tiếp thủ tục cài trong 000. QA_GioVaHang giữ nguyên logic thủ tục chuyển phòng, tạo một bản sao riêng và thay đúng một biểu thức đọc giờ bằng tham số để thử đến từng giây, sau đó xóa bản sao. Không sửa đồng hồ máy hoặc thêm tham số giả giờ vào luồng vận hành.

| DB sau tiền tố VanDap_Fixture_BR_Ch4QA_ | Ca và kết quả SQL Server |
|---|---|
| Rank1215Down, Rank1215Up | 07:59:59 và 14:00 bị từ chối. Lúc 08:00 chuyển Deluxe xuống Standard, giữ chặng 4, bàn giao 6. Lúc 13:59:59 chuyển Deluxe lên Luxury do sự cố, giữ chặng 4, bàn giao 8. Trước đó nâng hạng theo yêu cầu khách và nâng khi còn phòng Deluxe sạch đều bị chặn. |
| EarlyB1215 | Chặng theo đêm: thử thiếu tiền trả 55250, không sót hóa đơn, giữ kỳ cũ. Khi đủ cọc, tính hai đêm thay vì năm, giữ 99 đồng còn lại. Chặng gói: dòng gói 1.800.000 giữ nguyên, đóng đơn và ghi bàn giao. |
| FaultC1215 | Từ chối hoàn khi phương án còn chờ, hoàn 540.000 sau khi khách từ chối. Từ chối sửa xác nhận/chính sách đã chốt. Người quản lý ghi điều chỉnh -1; hồ sơ voucher thiếu quyền hoặc mã bị từ chối, duyệt hợp lệ ghi nhận mã quản lý 4. |
| F1215 | Phí 2 × 27.000 giữ nguyên sau khi đổi giá danh mục lên 45.000; chốt lại không thêm dòng. Hai phiên phân bổ riêng 52/81: phiên 52 bị deadlock 1205, phiên 81 commit; chỉ một dòng phân bổ và số phải thu cuối bằng 0. |
| T1215 | Khách chỉ đọc đơn của mình, không đọc được bảng gốc, không đổi đơn của người khác; gửi phản hồi đúng đơn đã trả. Kiểm ngày đi phải sau ngày đến và biên nửa mở của lịch. |

Bản nâng cấp giai đoạn đầu của 000 từng gặp lỗi 15151 khi cài mới vì GRANT xuất hiện trước thủ tục công khai. Đã sửa thứ tự và chạy lại thành công. Các thủ tục core_BR_* gom bước chốt hóa đơn, quyết toán và trả vào một giao dịch trả sớm; không cấp quyền trực tiếp cho các vai trò. Kiểm catalog trên DB FaultB1215 được **39 bảng, 298 cột, 94 khóa ngoại**.

Hạn chế cần lưu ý khi diễn giải: có mã chứng từ hoàn không chứng minh đã chuyển tiền qua ngân hàng. Ghi nhận khách đồng ý và báo sự cố dựa trên thông tin nhân viên xác minh. Dữ liệu ngày ở và ngày hủy trong fixture thử không phải giao dịch khách thật. Ca thời gian có tham số trên bản sao QA kiểm thuật toán tại mốc; chúng không thay thế ca đồng hồ thật đã ghi.
Trên SwapF1215, QA_ThayTruocNhan kiểm trước nhận phòng. Lần đề xuất nâng đầu bị chặn do còn phòng Deluxe; khi phòng Deluxe cuối cùng bị chặn bảo trì, báo giá 1.800.001 vẫn bị từ chối. Sau khi sửa về 1.800.000, đơn 2 có bản xác nhận thứ ba (mã 4), giữ lịch sử. Bản sao QA thủ tục nhận phòng thay hai lần đọc giờ, mở chặng 5 cho phòng 5 đúng 14:00 ngày đến.

Trên BoundaryE1215, QA_MocHuyGiaVaGiu ghi kết quả báo giá/cọc 1.600.000 và cờ tặng dịch vụ bằng 1; đối chiếu mốc hết hạn 30 phút, biên hoàn cọc và đúng một dòng kiểm toán đổi hạng. Sau đó chạy QA_HaiPhienGiuVaKho.ps1 với tham số -Database là tên DB này. Hai phiên 55 và 56 tranh phòng, tranh đơn và tranh đơn vị vật tư cuối. Mỗi cặp chỉ có một giao dịch thành công; các phiên thua lần lượt nhận 53006, 53005, 55323.

Các lần dựng lại trên FinalEarly, FinalUp, FinalDown và FinalF đều chạy 001 → 002 → 003 → 000 bằng các kết nối riêng rồi PASS ở script tương ứng. Mỗi lần chạy đều có log dạng %TEMP%\<tên DB>-<tên script>.log. Khi vận hành, chốt hóa đơn phòng riêng trước khi lập yêu cầu trả sớm có thể cần chứng từ điều chỉnh được duyệt. Thủ tục trả sớm dừng trước khi sửa một hóa đơn theo đêm đã chốt.