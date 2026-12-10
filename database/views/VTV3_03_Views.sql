/*
    TV3 - Ba view van hanh nhan vien khach san
    Database muc tieu: HotelBooking

    Luu y truoc khi ap dung:
    - Dinh nghia dua tren ERD_NhanVien_TV3.png va cac ten cot trong
      database/queries/QTV3_20_TruyVanNghiepVu.sql. Nhanh hien tai chua co DDL
      chinh thuc de xac minh schema, kieu du lieu, nullability hay constraint.
    - CREATE OR ALTER VIEW can SQL Server 2016 (13.x) SP1 tro len.
    - View ton kho chi lay VAT_TU.so_luong_ton lam so ton hien tai. Khong cong
      CT_CHUNG_TU_KHO vao ton vi chua xac nhan nguon ton chuan va trang thai ghi so.
    - Khong tinh gia tri ton: ERD chi co don_gia_hien_hanh, chua xac nhan day la
      gia von de dinh gia ton kho.
    - Script nay chi tao/sua dinh nghia view neu duoc chay; khong tao bang,
      tai khoan, database role hay thay doi quyen.
*/

USE [HotelBooking];
GO

-- View 1: Cong viec van hanh va nhan vien/phong lien quan.
-- LEFT JOIN giu lai phieu chua duoc gan nhan vien hoac chua tra duoc thong tin phong.
-- Mỗi FK toi NHAN_VIEN/PHONG tro toi mot PK, nen JOIN khong lam nhan ban phieu.
CREATE OR ALTER VIEW dbo.vw_TV3_CongViecNhanVien
AS
SELECT
    vp.ma_phieu_vh AS MaPhieuVanHanh,
    vp.ma_nhan_vien AS MaNhanVien,
    nv.ho_ten AS HoTenNhanVien,
    vp.ma_phong AS MaPhong,
    p.so_phong AS SoPhong,
    vp.loai_phieu AS LoaiPhieu,
    vp.tu_ngay AS ThoiGianBatDau,
    vp.den_ngay AS ThoiGianKetThuc,
    vp.thoi_diem_hoan_thanh AS ThoiDiemHoanThanh,
    vp.trang_thai AS TrangThaiCongViec
FROM dbo.VAN_HANH_PHONG AS vp
LEFT JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = vp.ma_nhan_vien
LEFT JOIN dbo.PHONG AS p
    ON p.ma_phong = vp.ma_phong;
GO

-- View 2: Chi tiet tung su co, kem phong va nhan vien ghi nhan.
-- Khong GROUP BY de bao toan mot dong cho moi ma_su_co.
CREATE OR ALTER VIEW dbo.vw_TV3_ThongKeSuCo
AS
SELECT
    sc.ma_su_co AS MaSuCo,
    sc.ma_phong AS MaPhong,
    p.so_phong AS SoPhong,
    sc.ma_nhan_vien AS MaNhanVienGhiNhan,
    nv.ho_ten AS HoTenNhanVienGhiNhan,
    sc.mo_ta AS MoTaSuCo,
    sc.thoi_diem_ghi_nhan AS ThoiDiemGhiNhan,
    sc.trang_thai AS TrangThaiSuCo
FROM dbo.SU_CO AS sc
LEFT JOIN dbo.PHONG AS p
    ON p.ma_phong = sc.ma_phong
LEFT JOIN dbo.NHAN_VIEN AS nv
    ON nv.ma_nhan_vien = sc.ma_nhan_vien;
GO

-- View 3: So ton va thong tin tinh phi theo danh muc VAT_TU.
-- Khong JOIN chung tu/dong kho de tranh cong/trung ton khi chua chot nguon ton.
-- Don gia hien hanh duoc hien thi tham khao, khong nhan voi ton thanh gia tri ton.
CREATE OR ALTER VIEW dbo.vw_TV3_TinhHinhKho
AS
SELECT
    vt.ma_vat_tu AS MaVatTu,
    vt.ten_vat_tu AS TenVatTu,
    vt.don_vi_tinh AS DonViTinh,
    vt.so_luong_ton AS SoLuongTon,
    vt.tinh_phi AS CoTinhPhi,
    vt.don_gia_hien_hanh AS DonGiaHienHanh
FROM dbo.VAT_TU AS vt;
GO

/*
    Goi y phan quyen (CHI LA VI DU, dang comment; khong tu dong cap quyen):

    Tao role mot lan boi nguoi quan tri database:
    CREATE ROLE rl_TV3_ReadViews;

    Chi cap SELECT tren cac view can thiet:
    GRANT SELECT ON OBJECT::dbo.vw_TV3_CongViecNhanVien TO rl_TV3_ReadViews;
    GRANT SELECT ON OBJECT::dbo.vw_TV3_ThongKeSuCo TO rl_TV3_ReadViews;
    GRANT SELECT ON OBJECT::dbo.vw_TV3_TinhHinhKho TO rl_TV3_ReadViews;

    Sau do, nguoi quan tri them database user da duoc xac thuc vao role:
    ALTER ROLE rl_TV3_ReadViews ADD MEMBER [TenDatabaseUser];

    View chi han che cot/hang khi nguoi dung khong co quyen SELECT truc tiep
    tren bang goc (va khong duoc cap quyen rong hon qua role khac). Neu user
    van SELECT duoc dbo.NHAN_VIEN, dbo.SU_CO hoac dbo.VAT_TU, ho co the bo qua
    view. Can review ownership chaining va cac quyen ke thua truoc khi ap dung.
    Cac view nay chua loc dong theo tung nhan vien dang dang nhap: ERD hien tai
    khong cho thay lien ket login/user voi NHAN_VIEN, nen chua the xac dinh
    dong nao la cua nguoi xem.
*/
