-- TV5 · Dữ liệu giả cho phần Quản lý (truy vấn, view, function, procedure, trigger)
-- Chạy sau hai file DDL trong database/schema/theo-tv, trên CSDL thử MỚI và RỖNG
-- có tên bắt đầu bằng HotelBooking_TV5_ (ví dụ HotelBooking_TV5_Demo).
--
-- Ý tưởng: dựng một "ngày làm việc" quanh tháng 11–12/2026 của một khách sạn nhỏ:
--   7 phòng / 4 hạng, 6 nhân viên, 4 bộ phận, bảng giá có đổi giá ngày 01/12,
--   4 ngày lễ (2 dịp liên tiếp), 8 đơn ở đủ trạng thái, tiền cọc/thu/hoàn,
--   3 sự cố, 2 quyết định xử lý, 4 hồ sơ bồi thường, chứng từ kho, phản hồi.
-- Mã (IDENTITY) được gán cố định bằng IDENTITY_INSERT để bài kiểm thử biết trước kết quả.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;

IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV5_')) <> N'HotelBooking_TV5_'
    THROW 55900, N'Chỉ nạp fixture vào CSDL thử HotelBooking_TV5_.', 1;

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 39
    OR EXISTS (SELECT 1 FROM sys.tables AS t
               JOIN sys.dm_db_partition_stats AS p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
               WHERE t.schema_id = SCHEMA_ID(N'dbo') AND p.row_count > 0)
    THROW 55901, N'Fixture cần CSDL thử mới, đủ 39 bảng và chưa có dữ liệu.', 1;

-- Giờ hiện tại theo giờ Việt Nam, dùng cho lượt giữ phòng còn hiệu lực (giữ 30 phút).
DECLARE @Bay datetime2(0) = CONVERT(datetime2(0), SYSDATETIMEOFFSET() AT TIME ZONE 'SE Asia Standard Time');

BEGIN TRY
    BEGIN TRANSACTION;

    ---------------------------------------------------------------- NHÂN SỰ
    SET IDENTITY_INSERT dbo.NHAN_VIEN ON;
    INSERT dbo.NHAN_VIEN (ma_nhan_vien, ho_ten, sql_login, trang_thai) VALUES
        (1, N'Nguyễn Quản Lý An',     N'nv_an',   'HOAT_DONG'),  -- quản lý
        (2, N'Trần Lễ Tân Bình',      N'nv_binh', 'HOAT_DONG'),  -- lễ tân
        (3, N'Lê Thu Ngân Chi',       N'nv_chi',  'HOAT_DONG'),  -- thu ngân
        (4, N'Phạm Buồng Phòng Dũng', N'nv_dung', 'HOAT_DONG'),  -- buồng phòng
        (5, N'Hoàng Trưởng BP Lan',   N'nv_lan',  'HOAT_DONG'),  -- trưởng bộ phận buồng phòng
        (6, N'Vũ Đã Nghỉ Hà',         NULL,       'VO_HIEU'),    -- đã nghỉ việc
        (7, N'Đỗ Mới Vào Khoa',       N'nv_khoa', 'HOAT_DONG');  -- chưa được phân công
    SET IDENTITY_INSERT dbo.NHAN_VIEN OFF;

    SET IDENTITY_INSERT dbo.BO_PHAN ON;
    INSERT dbo.BO_PHAN (ma_bo_phan, ten_bo_phan, trang_thai) VALUES
        (1, N'Ban giám đốc', 'HOAT_DONG'), (2, N'Lễ tân', 'HOAT_DONG'),
        (3, N'Thu ngân', 'HOAT_DONG'),     (4, N'Buồng phòng', 'HOAT_DONG');
    SET IDENTITY_INSERT dbo.BO_PHAN OFF;

    SET IDENTITY_INSERT dbo.VAI_TRO ON;
    INSERT dbo.VAI_TRO (ma_vai_tro, ten_vai_tro, mo_ta) VALUES
        (1, N'Quản lý',        N'Duyệt giá, đổi hạng phòng, duyệt bồi thường và điều chỉnh'),
        (2, N'Lễ tân',         N'Giữ, xác nhận, nhận và trả phòng'),
        (3, N'Thu ngân',       N'Nhận cọc, thu tiền, lập hóa đơn'),
        (4, N'Buồng phòng',    N'Dọn phòng, ghi sự cố'),
        (5, N'Trưởng bộ phận', N'Được giao quyền duyệt trong phạm vi bộ phận (BR33)');
    SET IDENTITY_INSERT dbo.VAI_TRO OFF;

    SET IDENTITY_INSERT dbo.PHAN_CONG_VAI_TRO ON;
    INSERT dbo.PHAN_CONG_VAI_TRO (ma_phan_cong, ma_nhan_vien, ma_vai_tro, ma_bo_phan, tu_luc, den_luc, ma_nv_phan_cong) VALUES
        (1, 1, 1, NULL, '2026-01-01T08:00:00', NULL, NULL),                      -- An quản lý toàn khách sạn
        (2, 2, 2, 2,    '2026-01-01T08:00:00', NULL, 1),
        (3, 3, 3, 3,    '2026-01-01T08:00:00', NULL, 1),
        (4, 4, 4, 4,    '2026-01-01T08:00:00', NULL, 1),
        (5, 5, 4, 4,    '2026-01-01T08:00:00', '2026-06-01T08:00:00', 1),       -- Lan từng là NV buồng phòng
        (6, 5, 5, 4,    '2026-06-01T08:00:00', NULL, 1),                         -- rồi lên trưởng bộ phận
        (7, 6, 2, 2,    '2026-01-01T08:00:00', '2026-09-01T08:00:00', 1);       -- Hà nghỉ việc
    SET IDENTITY_INSERT dbo.PHAN_CONG_VAI_TRO OFF;

    ---------------------------------------------------------------- DANH MỤC PHÒNG, GIÁ, LỄ
    SET IDENTITY_INSERT dbo.HANG_PHONG ON;
    INSERT dbo.HANG_PHONG (ma_hang, ten_hang, mo_ta, trang_thai) VALUES
        (1, N'Tiêu chuẩn', N'1 giường đôi', 'MO_BAN'),
        (2, N'Deluxe',     N'Ban công',     'MO_BAN'),
        (3, N'Suite',      N'Phòng khách riêng', 'MO_BAN'),
        (4, N'Gia đình',   N'Tạm ngừng bán', 'NGUNG_BAN');
    SET IDENTITY_INSERT dbo.HANG_PHONG OFF;

    SET IDENTITY_INSERT dbo.PHONG ON;
    INSERT dbo.PHONG (ma_phong, so_phong, ma_hang, trang_thai_kinh_doanh) VALUES
        (1, N'101', 1, 'DANG_KINH_DOANH'), (2, N'102', 1, 'DANG_KINH_DOANH'),
        (3, N'103', 1, 'DANG_KINH_DOANH'), (4, N'201', 2, 'DANG_KINH_DOANH'),
        (5, N'202', 2, 'DANG_KINH_DOANH'), (6, N'301', 3, 'DANG_KINH_DOANH'),
        (7, N'104', 1, 'NGUNG_KINH_DOANH'), (8, N'105', 1, 'DANG_KINH_DOANH');
    SET IDENTITY_INSERT dbo.PHONG OFF;

    -- Hạng 1 đổi giá thường ngày 01/12 (500k → 550k). Hạng 3 thiếu giá LE (dùng cho Q03).
    SET IDENTITY_INSERT dbo.BANG_GIA_PHONG ON;
    INSERT dbo.BANG_GIA_PHONG (ma_gia, ma_hang, loai_dem, tu_ngay, den_ngay, don_gia, ma_nv_cap_nhat, luc_cap_nhat) VALUES
        (1, 1, 'THUONG', '2026-01-01', '2026-12-01', 500000, 1, '2025-12-20T09:00:00'),
        (2, 1, 'THUONG', '2026-12-01', NULL,         550000, 1, '2026-11-25T09:00:00'),
        (3, 1, 'LE',     '2026-01-01', NULL,         800000, 1, '2025-12-20T09:00:00'),
        (4, 2, 'THUONG', '2026-01-01', NULL,         900000, 1, '2025-12-20T09:00:00'),
        (5, 2, 'LE',     '2026-01-01', NULL,        1300000, 1, '2025-12-20T09:00:00'),
        (6, 3, 'THUONG', '2026-01-01', NULL,        1800000, 1, '2025-12-20T09:00:00');
    SET IDENTITY_INSERT dbo.BANG_GIA_PHONG OFF;

    -- 24–25/12 là một dịp, 31/12–01/01 là dịp khác (CTE đệ quy gom thành 2 dịp).
    INSERT dbo.LICH_NGAY_LE (ngay_le, ten_dip_le, nguon_lich, ma_nv_xac_nhan, luc_xac_nhan) VALUES
        ('2026-12-24', N'Giáng sinh',      N'Lịch nội bộ khách sạn', 1, '2026-10-01T09:00:00'),
        ('2026-12-25', N'Giáng sinh',      N'Lịch nội bộ khách sạn', 1, '2026-10-01T09:00:00'),
        ('2026-12-31', N'Tết Dương lịch',  N'Lịch nhà nước',         1, '2026-10-01T09:00:00'),
        ('2027-01-01', N'Tết Dương lịch',  N'Lịch nhà nước',         1, '2026-10-01T09:00:00');

    SET IDENTITY_INSERT dbo.DICH_VU ON;
    INSERT dbo.DICH_VU (ma_dich_vu, ten_dich_vu, don_vi_tinh, co_tinh_phi, gia_hien_hanh, trang_thai) VALUES
        (1, N'Ăn sáng',            N'suất', 1, 100000, 'DANG_CUNG_CAP'),
        (2, N'Spa',                N'lượt', 1, 300000, 'DANG_CUNG_CAP'),
        (3, N'Giặt ủi',            N'kg',   1,  50000, 'DANG_CUNG_CAP'),
        (4, N'Đưa đón sân bay',    N'lượt', 1, 200000, 'DANG_CUNG_CAP');
    SET IDENTITY_INSERT dbo.DICH_VU OFF;

    -- Gói: "Trăng mật" có 2 phiên bản (v1 ngừng bán), "Cuối tuần" 2 đêm cố định.
    SET IDENTITY_INSERT dbo.GOI_LUU_TRU ON;
    INSERT dbo.GOI_LUU_TRU (ma_goi, ma_hang, ten_goi, phien_ban, so_dem_co_dinh, gia_goi, trang_thai_mo_ban) VALUES
        (1, 2, N'Trăng mật', 1, 3, 3000000, 'NGUNG_BAN'),
        (2, 2, N'Trăng mật', 2, 3, 3300000, 'MO_BAN'),
        (3, 1, N'Cuối tuần', 1, 2, 1200000, 'MO_BAN');
    SET IDENTITY_INSERT dbo.GOI_LUU_TRU OFF;
    INSERT dbo.CHI_TIET_GOI (ma_goi, ma_dich_vu, so_luong_kem) VALUES
        (1, 1, NULL), (1, 2, 1),
        (2, 1, NULL), (2, 2, 2), (2, 4, 1),
        (3, 1, 4),    (3, 4, 1);

    ---------------------------------------------------------------- KHÁCH, ĐƠN, CHẶNG
    SET IDENTITY_INSERT dbo.KHACH_HANG ON;
    INSERT dbo.KHACH_HANG (ma_khach, ho_ten, so_dien_thoai, email, so_giay_to, sql_login, trang_thai) VALUES
        (1, N'Nguyễn Văn Minh', '0901000001', N'minh@vidu.vn', N'079200000001', N'kh_minh', 'HOAT_DONG'),
        (2, N'Trần Thị Hoa',    '0901000002', NULL,            N'079200000002', N'kh_hoa',  'HOAT_DONG'),
        (3, N'Lê Văn Cường',    '0901000003', NULL,            NULL,            NULL,       'HOAT_DONG');
    SET IDENTITY_INSERT dbo.KHACH_HANG OFF;

    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU ON;
    INSERT dbo.LUOT_LUU_TRU (ma_luot, ma_khach) VALUES (1, 1), (2, 2), (3, 3), (4, 1);
    SET IDENTITY_INSERT dbo.LUOT_LUU_TRU OFF;

    SET IDENTITY_INSERT dbo.DON_DAT_PHONG ON;
    INSERT dbo.DON_DAT_PHONG (ma_don, ma_luot, ma_hang, ngay_den, ngay_di, trang_thai, ma_phong_du_kien,
                              thoi_diem_dong, ly_do_dong, ma_nv_dong, hinh_thuc_tinh_gia, loai_ky_ap_dung, mien_coc_ap_dung) VALUES
        (1, 1, 1, '2026-12-01', '2026-12-04', 'DA_TRA',      1, '2026-12-04T11:00:00', 'TRA_PHONG',  2, 'THEO_DEM', 'THUONG', 0),
        (2, 1, 2, '2026-12-02', '2026-12-06', 'DANG_O',      4, NULL, NULL, NULL,                       'THEO_DEM', 'THUONG', 0),
        (3, 2, 1, '2026-12-03', '2026-12-07', 'DANG_O',      2, NULL, NULL, NULL,                       'THEO_DEM', 'THUONG', 0),
        (4, 2, 3, '2026-12-24', '2026-12-26', 'DA_XAC_NHAN', 6, NULL, NULL, NULL,                       'THEO_DEM', 'LE',     0),
        (5, 3, 1, '2026-12-10', '2026-12-12', 'CHO_KHACH_XAC_NHAN', 3, NULL, NULL, NULL,                NULL, NULL, NULL),
        (6, 3, 2, '2026-12-01', '2026-12-03', 'NO_SHOW',     5, '2026-12-01T20:00:00', 'KHONG_DEN',  2, 'THEO_DEM', 'THUONG', 0),
        (7, 4, 2, '2026-11-20', '2026-11-22', 'DA_TRA',      5, '2026-11-22T11:30:00', 'TRA_PHONG',  2, 'THEO_DEM', 'THUONG', 1),
        (8, 3, 1, '2026-12-15', '2026-12-17', 'DA_HUY',      8, '2026-12-02T10:00:00', 'KHACH_HUY',  2, 'THEO_DEM', 'THUONG', 0);
    SET IDENTITY_INSERT dbo.DON_DAT_PHONG OFF;

    -- Lượt giữ 30 phút còn hiệu lực của đơn 5 trên phòng 103 (bắt đầu cách đây 5 phút).
    INSERT dbo.LUOT_GIU_PHONG (ma_don, ma_phong, ngay_den_giu, ngay_di_giu, ma_le_tan, luc_giu, don_gia_dem_da_bao, muc_coc_da_bao)
    VALUES (5, 3, '2026-12-10', '2026-12-12', 2, DATEADD(minute, -5, @Bay), 550000, 0);

    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU ON;
    INSERT dbo.CHANG_LUU_TRU (ma_chang, ma_don, ma_phong, tu_dem, den_dem, don_gia_ap_dung, trang_thai,
                              gio_vao_thuc_te, gio_ra_thuc_te, hinh_thuc_bat_dau, ma_nv_mo, ma_nv_dong) VALUES
        (1, 1, 1, '2026-12-01', '2026-12-04', 550000, 'DA_KET_THUC',  '2026-12-01T14:00:00', '2026-12-04T11:00:00', 'TRUC_TIEP', 2, 2),
        (2, 2, 4, '2026-12-02', '2026-12-06', 900000, 'DANG_SU_DUNG', '2026-12-02T14:30:00', NULL,                  'TRUC_TIEP', 2, NULL),
        (3, 3, 2, '2026-12-03', '2026-12-07', 550000, 'DANG_SU_DUNG', '2026-12-03T15:00:00', NULL,                  'TU_XA',     2, NULL),
        (4, 7, 5, '2026-11-20', '2026-11-22', 900000, 'DA_KET_THUC',  '2026-11-20T14:00:00', '2026-11-22T11:30:00', 'TRUC_TIEP', 2, 2);
    SET IDENTITY_INSERT dbo.CHANG_LUU_TRU OFF;

    ---------------------------------------------------------------- TIỀN: CỌC, THU, HOÀN
    SET IDENTITY_INSERT dbo.KHOAN_COC ON;
    INSERT dbo.KHOAN_COC (ma_coc, ma_don, ma_giao_dich_coc, so_tien_nhan, phuong_thuc, luc_nhan, ma_nv_nhan) VALUES
        (1, 1, 'COC-0001',  495000, 'CHUYEN_KHOAN', '2026-11-25T10:00:00', 3),
        (2, 4, 'COC-0002', 3600000, 'CHUYEN_KHOAN', '2026-12-04T09:00:00', 3),
        (3, 6, 'COC-0003',  540000, 'TIEN_MAT',     '2026-11-28T16:00:00', 3),
        (4, 8, 'COC-0004',  330000, 'CHUYEN_KHOAN', '2026-11-30T08:00:00', 3);
    SET IDENTITY_INSERT dbo.KHOAN_COC OFF;

    SET IDENTITY_INSERT dbo.KHOAN_THU ON;
    INSERT dbo.KHOAN_THU (ma_khoan_thu, ma_luot, ma_giao_dich_thu, loai_thu, so_tien_thu, phuong_thuc, luc_thu, ma_nv_thu) VALUES
        (1, 4, 'THU-0001', 'THU_KHI_THANH_TOAN', 1800000, 'TIEN_MAT',     '2026-11-22T11:20:00', 3),
        (2, 1, 'THU-0002', 'THU_KHI_THANH_TOAN', 1155000, 'THE',          '2026-12-04T10:50:00', 3),
        (3, 2, 'THU-0003', 'TRA_TRUOC',           500000, 'CHUYEN_KHOAN', '2026-12-03T15:10:00', 3);
    SET IDENTITY_INSERT dbo.KHOAN_THU OFF;

    -- Đơn 6 no-show: giữ cọc (không phải tiền ra). Đơn 8 hủy trước 48h: hoàn đủ cọc (tiền ra).
    INSERT dbo.XU_LY_COC (ma_coc, ma_giao_dich_xu_ly, loai_xu_ly, so_tien, ly_do, luc_xu_ly, ma_nv_xu_ly) VALUES
        (3, 'XLC-0001', 'GIU_LAI', 540000, N'Khách không đến (BR26)',        '2026-12-01T20:05:00', 3),
        (4, 'XLC-0002', 'HOAN',    330000, N'Hủy trước 48 giờ, hoàn đủ cọc', '2026-12-02T10:15:00', 3);

    ---------------------------------------------------------------- VẬN HÀNH: BẢO TRÌ, SỰ CỐ, PHẢN HỒI
    -- Phòng 202 đang chặn lịch bảo trì [05/12/2026, 15/01/2027) để cải tạo.
    INSERT dbo.VAN_HANH_PHONG (ma_phong, ma_nv_lap, luc_lap, loai_chan, tu_ngay, den_ngay, trang_thai, ghi_chu)
    VALUES (5, 4, '2026-12-04T17:00:00', 'THONG_THUONG', '2026-12-05', '2027-01-15', 'CHAN_LICH', N'Sơn lại tường, thay sàn');

    SET IDENTITY_INSERT dbo.SU_CO_PHONG ON;
    INSERT dbo.SU_CO_PHONG (ma_su_co, ma_phong, ma_nv_ghi_nhan, thoi_diem_ghi_nhan, mo_ta, trang_thai) VALUES
        (1, 6, 4, '2026-12-03T09:00:00', N'Điều hòa phòng 301 không lạnh', 'DANG_XU_LY'),
        (2, 4, 4, '2026-12-04T07:30:00', N'Rò nước nhà tắm phòng 201',     'DANG_XU_LY'),
        (3, 2, 4, '2026-12-05T08:00:00', N'Bóng đèn đầu giường hỏng',      'MOI_GHI_NHAN');
    SET IDENTITY_INSERT dbo.SU_CO_PHONG OFF;

    SET IDENTITY_INSERT dbo.XU_LY_SU_CO ON;
    INSERT dbo.XU_LY_SU_CO (ma_xu_ly_su_co, ma_su_co, ma_nv_quyet_dinh, luc_quyet_dinh, noi_dung_xu_ly) VALUES
        (1, 1, 1, '2026-12-03T10:00:00', N'Sửa điều hòa trước 24/12. Không kịp thì đề xuất phòng thay thế và voucher.'),
        (2, 2, 1, '2026-12-04T08:30:00', N'Sửa ngay trong ngày, bồi thường khách một khoản nhỏ.');
    SET IDENTITY_INSERT dbo.XU_LY_SU_CO OFF;

    SET IDENTITY_INSERT dbo.PHAN_HOI ON;
    INSERT dbo.PHAN_HOI (ma_phan_hoi, ma_luot, ma_don, noi_dung, luc_gui, trang_thai, ma_nv_xu_ly, luc_tiep_nhan, ket_qua_xu_ly, luc_ket_thuc) VALUES
        (1, NULL, 1, N'Phòng ồn vào ban đêm',  '2026-12-04T15:00:00', 'MOI_GUI',  NULL, NULL, NULL, NULL),
        (2, NULL, 7, N'Nước nóng yếu',         '2026-11-22T13:00:00', 'DA_XU_LY', 1, '2026-11-23T09:00:00',
            N'Xin lỗi khách, tặng voucher 300.000đ', '2026-11-24T10:00:00');
    SET IDENTITY_INSERT dbo.PHAN_HOI OFF;

    SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO ON;
    INSERT dbo.BOI_THUONG_SU_CO (ma_boi_thuong, ma_xu_ly_su_co, ma_phan_hoi, ma_don, loai_ho_tro, gia_tri, ma_voucher, ly_do, trang_thai, ma_nv_duyet, luc_duyet) VALUES
        (1, 2,    NULL, 2, 'BOI_THUONG', 200000, NULL,         N'Rò nước làm phiền khách',  'CHO_DUYET', NULL, NULL),
        (2, 1,    NULL, 4, 'VOUCHER',    500000, NULL,         N'Điều hòa hỏng dịp lễ',     'CHO_DUYET', NULL, NULL),
        (3, NULL, 2,    7, 'VOUCHER',    300000, 'VC-2611-01', N'Nước nóng yếu',            'DA_DUYET',  1, '2026-11-24T10:00:00'),
        (4, NULL, 1,    1, 'BOI_THUONG', 100000, NULL,         N'Khách phàn nàn tiếng ồn', 'TU_CHOI',   1, '2026-12-05T09:00:00');
    SET IDENTITY_INSERT dbo.BOI_THUONG_SU_CO OFF;

    ---------------------------------------------------------------- KHO VẬT TƯ
    SET IDENTITY_INSERT dbo.VAT_TU ON;
    INSERT dbo.VAT_TU (ma_vat_tu, ten_vat_tu, don_vi_tinh, co_tinh_phi, gia_ban_hien_hanh, so_luong_ton, trang_thai) VALUES
        (1, N'Khăn tắm',     N'cái',  0, NULL,  80, 'DANG_DUNG'),
        (2, N'Nước suối',    N'chai', 1, 15000, 150, 'DANG_DUNG'),
        (3, N'Bàn chải',     N'cái',  0, NULL,  190, 'DANG_DUNG');
    SET IDENTITY_INSERT dbo.VAT_TU OFF;

    SET IDENTITY_INSERT dbo.CHUNG_TU_KHO ON;
    INSERT dbo.CHUNG_TU_KHO (ma_chung_tu, loai_chung_tu, ly_do, ma_nv_lap, luc_lap, trang_thai, luc_ghi_so) VALUES
        (1, 'NHAP', N'Nhập đầu tháng 12',          4, '2026-12-01T08:00:00', 'DA_GHI_SO', '2026-12-01T08:30:00'),
        (2, 'XUAT', N'Xuất dọn phòng và bán khách', 4, '2026-12-03T09:00:00', 'DA_GHI_SO', '2026-12-03T09:10:00'),
        (3, 'XUAT', N'Phiếu nháp chưa ghi sổ',     4, '2026-12-05T09:00:00', 'MOI_LAP',   NULL);
    SET IDENTITY_INSERT dbo.CHUNG_TU_KHO OFF;

    SET IDENTITY_INSERT dbo.CHI_TIET_CHUNG_TU_KHO ON;
    INSERT dbo.CHI_TIET_CHUNG_TU_KHO (ma_dong_kho, ma_chung_tu, ma_vat_tu, so_luong) VALUES
        (1, 1, 1, 100), (2, 1, 2, 200), (3, 1, 3, 200),
        (4, 2, 1, 20),  (5, 2, 2, 50),  (6, 2, 3, 10),
        (7, 3, 1, 5);
    SET IDENTITY_INSERT dbo.CHI_TIET_CHUNG_TU_KHO OFF;

    -- Dòng kho 5 (50 chai nước) có 2 chai bán cho khách đơn 1 → "xuất bán"; còn lại là dùng nội bộ.
    INSERT dbo.PHAT_SINH_CHANG (ma_chang, ma_dich_vu, ma_dong_kho, so_luong, don_gia_ap_dung, thuoc_goi, tinh_phi,
                                thoi_diem_su_dung, ma_nv_ghi_nhan, trang_thai, luc_xac_nhan) VALUES
        (1, NULL, 5, 2, 15000,  0, 1, '2026-12-03T20:00:00', 4, 'DA_XAC_NHAN', '2026-12-03T20:05:00'),
        (1, 1,  NULL, 3, 100000, 0, 1, '2026-12-02T07:00:00', 4, 'DA_XAC_NHAN', '2026-12-02T07:05:00'),
        (2, 2,  NULL, 1, 300000, 0, 1, '2026-12-04T16:00:00', 4, 'DA_XAC_NHAN', '2026-12-04T16:30:00');

    COMMIT TRANSACTION;
    PRINT N'Đã nạp fixture TV5.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
