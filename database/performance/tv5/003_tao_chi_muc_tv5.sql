-- TV5 · Hiệu năng · Bước 3: hai chỉ mục cho NHAT_KY_KIEM_TOAN
--
-- Bản chất chỉ mục: một cây B-tree sắp sẵn theo cột khóa. Tìm theo cột đó thì "nhảy" thẳng tới
-- đoạn cần đọc (Index Seek) thay vì đọc hết bảng (Clustered Index Scan).
-- INCLUDE: chép thêm cột vào lá của chỉ mục để câu truy vấn đọc xong ở chỉ mục, không phải quay
-- về bảng lấy cột (Key Lookup). Chỉ mục như vậy gọi là "covering" (phủ) câu truy vấn.
--
-- Cái giá: mỗi INSERT vào nhật ký phải ghi thêm vào 2 cây → ghi chậm hơn một chút, tốn dung lượng.
-- Nhật ký chỉ INSERT (không UPDATE), số lần ghi nhỏ so với số lần tra cứu báo cáo → chấp nhận được.
IF LEFT(DB_NAME(), LEN(N'HotelBooking_TV5_')) <> N'HotelBooking_TV5_'
    THROW 55920, N'Chỉ chạy trên CSDL thử HotelBooking_TV5_.', 1;

-- P1 lọc khoảng thoi_diem, cần ma_nhan_vien, tai_khoan_thuc_hien, hanh_dong → INCLUDE đủ 3 cột.
IF INDEXPROPERTY(OBJECT_ID(N'dbo.NHAT_KY_KIEM_TOAN'), N'IX_TV5_NHAT_KY_thoi_diem', 'IndexID') IS NULL
    CREATE INDEX IX_TV5_NHAT_KY_thoi_diem
        ON dbo.NHAT_KY_KIEM_TOAN (thoi_diem)
        INCLUDE (ma_nhan_vien, tai_khoan_thuc_hien, hanh_dong);

-- P2 lọc BẰNG trên doi_tuong + khoa_ban_ghi rồi sắp theo thoi_diem → để thoi_diem là cột khóa thứ 3,
-- kết quả đã sắp sẵn, không cần toán tử Sort. Không INCLUDE truoc/sau (nvarchar(max), rất to):
-- số dòng của một bản ghi ít, Key Lookup vài chục lần rẻ hơn nhân đôi dung lượng nhật ký.
IF INDEXPROPERTY(OBJECT_ID(N'dbo.NHAT_KY_KIEM_TOAN'), N'IX_TV5_NHAT_KY_doi_tuong_khoa', 'IndexID') IS NULL
    CREATE INDEX IX_TV5_NHAT_KY_doi_tuong_khoa
        ON dbo.NHAT_KY_KIEM_TOAN (doi_tuong, khoa_ban_ghi, thoi_diem);
