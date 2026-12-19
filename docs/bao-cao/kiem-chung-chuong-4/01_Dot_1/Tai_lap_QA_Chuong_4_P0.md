# Tái lập SQL Server QA cho Chương 4

Mốc main 294d40d4ea7d5fcd1c4b53fdce06bc66f7c792d1. Tệp này ghi cách tái lập. Báo cáo kèm theo ghi các ca đã chạy và các nhánh còn thiếu.

## Dựng và hồi quy

Để xem bộ cài 39 bảng ở các đường dẫn dưới đây, mở [worktree lịch sử trước khi thay bộ vấn đáp](https://github.com/YaksaNouzen/Prj_Database_DatPhong/tree/3f8cc5a9195c064e559a1447a1bc792d1a8d3adc). Riêng FixtureRunner yêu cầu checkout sạch có đúng mốc QA 294d40d4 đã nêu ở trên và sẽ từ chối khi thư mục database khác mốc đó.

Trên instance thử đã xác nhận, tạo mỗi fixture trống mới với hậu tố chữ/số riêng dưới tiền tố VanDap_Fixture_BR_Ch4QA_. Kiểm tên DB chưa tồn tại trước khi tạo. Trong mỗi DB, cài lần lượt 001, 002, 003 từ database/van-dap/bo-ba/ rồi database/triggers/000_Bao_Ve_Quy_Tac_Nghiep_Vu.sql bằng từng kết nối riêng. Giữ chế độ mặc định của fixture. Với sqlcmd dùng -E -C -I -b -f 65001, chỉ định -S và -d rõ trên từng lần gọi. Dừng khi lệnh cài trả mã khác 0.

Chạy database/triggers/tests/QA_MocHuyGiaVaGiu.sql trên fixture hồi quy riêng. PASS đòi hỏi script phát dòng PASS và sqlcmd trả 0. Lưu tên fixture, kết quả mốc hoàn 48/24 giờ, 29:59/30:00, giá/cọc và một dòng audit đổi hạng. Bắt đầu mỗi tab bằng SELECT DB_NAME() AS db, @@SPID AS spid, SYSDATETIMEOFFSET() AS observed_at.

## BR40 — giá, cờ tặng và chứng từ

Trên fixture riêng chạy khối sau ngoài giao dịch bao ngoài. Dùng lại đầu vào đã có trong QA của nhóm. Ghi output có tiêu đề cột. Kỳ vọng dòng kết quả thủ tục có tổng giá = cọc = 1600000, loại kỳ LE và tang_dich_vu_br40 = 1. Xác nhận cờ riêng từ cột output. Nếu thiếu cột hoặc khác 1 thì ghi FAIL cho cờ, kể cả khi phép kiểm giá/cọc đạt.

~~~sql
SET NOCOUNT ON;
SET IMPLICIT_TRANSACTIONS OFF;
SET QUOTED_IDENTIFIER ON;
SET ARITHABORT ON;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%'
   OR OBJECT_ID(N'dbo.tr_BR_PhiTheoChang') IS NULL
    THROW 55990, 'QA only', 1;
SELECT DB_NAME() AS db, @@SPID AS spid, SYSDATETIMEOFFSET() AS observed_at;
INSERT dbo.DON_DAT_PHONG(ma_luot,ma_hang,ngay_den,ngay_di)
VALUES(1,1,'20261231','20270102');
DECLARE @don int = CONVERT(int,SCOPE_IDENTITY());
EXEC dbo.usp_TV2_GiuPhong @don,1,1;
SELECT @don AS ma_don, ma_giu, tong_gia_da_bao, muc_coc_da_bao
FROM dbo.v3_LUOT_GIU_PHONG WHERE ma_don=@don;
~~~

Sau khi xác định được đường ghi công khai, tạo kỳ đủ điều kiện đã nhận phòng, ghi dịch vụ bằng đúng đường đó và lưu mã phát sinh. Thử kỳ không đủ điều kiện, sai khách/chặng và ca có phí hợp lệ làm đối chứng. Chốt bằng dbo.usp_TV4_ChotHoaDonPhong ngoài giao dịch của caller. Chụp trước và sau. Nếu nguồn giao chưa có, giữ SKIP cho nhánh giao và ghi điểm thiếu. Việc tạo phát sinh bằng DML đặc quyền chỉ có thể thử lớp tính phí, với một ca riêng.

~~~sql
-- Điền mã chặng QA, chạy trước và sau khi chốt.
DECLARE @chang int = NULL;
SELECT p.ma_phat_sinh,c.ma_don,p.ma_chang,p.ma_dich_vu,p.so_luong,
       p.tinh_phi,p.trang_thai,p.thoi_diem_su_dung,p.luc_xac_nhan,p.ma_nv_ghi_nhan,
       l.ma_hoa_don_phong AS hoa_don_co_dong_phi
FROM dbo.PHAT_SINH_CHANG AS p
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang=p.ma_chang
LEFT JOIN dbo.CHI_TIET_HOA_DON_PHONG AS l ON l.ma_phat_sinh=p.ma_phat_sinh
WHERE p.ma_chang=@chang;
SELECT h.ma_hoa_don_phong,h.luc_chot,x.*
FROM dbo.HOA_DON_PHONG AS h
CROSS APPLY dbo.ufn_TV4_TongHopHoaDon(h.ma_hoa_don_phong) AS x
WHERE h.ma_chang=@chang;
~~~

Bằng chứng cần có là phát sinh đã xác nhận đúng đơn/chặng và thời điểm, không có dòng phí từ chính phát sinh đó, và tổng hóa đơn khớp với tiền phòng cộng các khoản phải tính. Ghi chứng từ hoặc xác nhận thực tế từ nhân viên nếu cần chứng minh dịch vụ đã giao ngoài hệ thống.

## BR07/06/35 — hai phiên chuyển tới một phòng

Dùng fixture mới, tham chiếu phần dựng dữ liệu QA_ChuyenPhongGoi.sql. Dựng hai đơn đang ở từ hai phòng nguồn, hai phương án đã đồng ý cùng đích sạch với kỳ trùng, không có bảo trì. Chụp trạng thái nền bằng truy vấn bên dưới. Chạy trong [08:00, 14:00) giờ Việt Nam. Nếu mỗi phương án chưa được kiểm là hợp lệ riêng, dùng fixture đối chứng để kiểm chúng trước khi chạy tranh.

Mở hai kết nối A/B. Điền ID phương án và lễ tân của từng phiên, đặt cùng giờ bắt đầu tương lai theo đồng hồ SQL Server. Ghi riêng SPID, kết quả và mã lỗi. Nếu có 1205, giữ nguyên log và thử lại phương án thua sau khi phiên thắng commit. Không ghi 1205 là mã từ chối phòng đích.

~~~sql
SET IMPLICIT_TRANSACTIONS OFF;
IF DB_NAME() NOT LIKE 'VanDap[_]Fixture[_]BR[_]Ch4QA[_]%'
   OR OBJECT_ID(N'dbo.usp_BR_ChuyenPhong') IS NULL
    THROW 55990, 'QA only', 1;
DECLARE @pa int = NULL, @le_tan int = NULL, @bat_dau time(0) = NULL;
IF @pa IS NULL OR @le_tan IS NULL OR @bat_dau IS NULL
    THROW 55991, 'Set fixture identifiers and start time', 1;
DECLARE @gio_vn datetime2(0)=CONVERT(datetime2(0),SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');
IF dbo.ufn_BR_GioChuyenPhong(@gio_vn)=0
   OR @bat_dau<=CONVERT(time(0), SYSDATETIME())
   OR DATEDIFF(second,CONVERT(time(0),SYSDATETIME()),@bat_dau)>120
    THROW 55992, 'Outside window or invalid barrier time', 1;
SELECT DB_NAME() AS db, @@SPID AS spid, @pa AS phuong_an, @bat_dau AS barrier;
WAITFOR TIME @bat_dau;
BEGIN TRY
    EXEC dbo.usp_BR_ChuyenPhong @pa,@le_tan;
    SELECT @@SPID AS spid, @pa AS phuong_an, CAST(NULL AS int) AS ma_loi;
END TRY
BEGIN CATCH
    SELECT @@SPID AS spid, @pa AS phuong_an, ERROR_NUMBER() AS ma_loi,
           ERROR_MESSAGE() AS thong_bao;
    THROW;
END CATCH;
~~~

~~~sql
-- Kết nối quan sát độc lập. Điền mã hai đơn và phòng đích trước khi chạy.
DECLARE @a int = NULL, @b int = NULL, @dich int = NULL;
SELECT ma_don,ma_phong,ma_chang FROM dbo.v_TV2_PhongDangO
WHERE ma_phong=@dich OR ma_don IN (@a,@b);
SELECT ma_don,ma_chang,ma_phong,tu_dem,den_dem,gio_ra_thuc_te
FROM dbo.CHANG_LUU_TRU WHERE ma_don IN (@a,@b);
SELECT v.ma_phieu_vh,v.ma_chang,v.ma_chang_dich,v.ma_phong_dich,v.trang_thai,v.ma_phieu_ban_giao
FROM dbo.VAN_HANH_PHONG AS v
LEFT JOIN dbo.VAN_HANH_PHONG AS bg ON bg.ma_phieu_vh=v.ma_phieu_ban_giao
JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang=COALESCE(v.ma_chang,bg.ma_chang)
WHERE c.ma_don IN (@a,@b);
SELECT c.ma_don,h.ma_chang,h.ma_hoa_don_phong,h.luc_chot
FROM dbo.HOA_DON_PHONG AS h JOIN dbo.CHANG_LUU_TRU AS c ON c.ma_chang=h.ma_chang
WHERE c.ma_don IN (@a,@b);
~~~

Đạt khi đúng một đơn ở đích trong kỳ trùng và chỉ đơn thắng có bàn giao/dọn mới phù hợp. Đơn thua giữ phòng/chặng cũ và không thêm bàn giao, dọn hoặc hóa đơn. Với gói, xác nhận giữ mã chặng và hóa đơn. Thu cả output lẫn hậu kiểm để phân biệt lỗi nghiệp vụ, deadlock và lỗi chuẩn bị.

## BR19 — quyền và danh tính

Dùng fixture riêng. Từ QA_QuyenKhach.sql và QA_HoanLoiVaDieuChinh.sql, dùng principal WITHOUT LOGIN, mỗi principal chỉ thuộc vai đang thử. Ánh xạ mã nhân viên giả trên fixture rồi dùng EXECUTE AS USER và REVERT. Chụp tên principal và SPID khi thử, kiểm dữ liệu bằng tài khoản QA sau REVERT.

| Vai | Ca đúng | Ca âm và hậu kiểm |
|---|---|---|
| Lễ tân | Chuyển bằng usp_BR_ChuyenPhong trên phương án hợp lệ, đúng mã NV | Dựng tình huống tương đương riêng với mã NV khác cùng vai. Kiểm mã ghi trên bàn giao và chặng. Gọi điều chỉnh hóa đơn trái vai và kiểm 229. |
| Thu ngân | Thực hiện quyết toán của ca QA gốc bằng mã NV đã ánh xạ | Dùng dữ liệu riêng cho lần truyền mã NV khác. So người ghi, số chứng từ, dư nợ trước/sau. |
| Vận hành | Xuất kho theo QA_HaiPhienGiuVaKho.ps1, đúng NV và đủ tồn | Dùng đầu vào tương đương nhưng mã NV khác. Chụp mã lỗi hoặc người ghi thực tế, đối chiếu chứng từ và tồn. |
| Quản lý | Điều chỉnh hóa đơn đã chốt với ánh xạ theo QA_HoanLoiVaDieuChinh.sql | Dùng user cùng vai chưa ánh xạ để gọi usp_BR_DieuChinhHoaDon, kỳ vọng 55381 và không phát sinh điều chỉnh. Thử gọi từ vai khác, kỳ vọng 229. |
| Khách | QA_QuyenKhach.sql kiểm xem đơn của mình và gửi phản hồi hợp lệ | Ghi riêng 55371/55374 và 229 khi truy cập sai phạm vi hoặc bảng gốc. |

Thêm kiểm ghi thẳng bằng UPDATE với WHERE 1=0 trên bảng thuộc vai khác để kiểm quyền mà không đổi dòng. Với thủ tục nhận mã NV, thay đúng một tham số giữa ca đúng và ca sai. Nếu mã khác vẫn ghi thành công, lưu bằng chứng trên fixture, đối chiếu cơ chế xác thực app và ghi khoảng trống danh tính ở lớp SQL. Hậu kiểm điều chỉnh bằng DIEU_CHINH_HOA_DON theo hóa đơn, lý do QA, ma_nv_ghi_nhan và ma_nv_duyet. Hậu kiểm quyền theo NHAT_KY_KIEM_TOAN hoặc chứng từ nghiệp vụ tương ứng.
