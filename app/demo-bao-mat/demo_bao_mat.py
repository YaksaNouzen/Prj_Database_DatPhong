"""Demo CLI bao mat HotelBooking. Khong phai ung dung dat phong hoan chinh."""
import os
import sys
from contextlib import closing
from getpass import getpass

import pyodbc
from argon2 import PasswordHasher
from argon2.exceptions import VerificationError
from argon2.low_level import Type

pyodbc.pooling = False  # Demo dung ket noi ngan; dong la tra phien ngay.

TAI_KHOAN_DB = "vd_app_buong_phong"
SERVER = r".\MSSQLSERVER01"  # Demo tren SQL Server cuc bo cua do an.
PHONG_VIEW = """
    SELECT ma_phong, so_phong
    FROM dbo.v_TV2_BuongPhong_PhongDangO
    WHERE so_phong = ?;
"""


def lay_bien(ten):
    gia_tri = os.environ.get(ten)
    if not gia_tri:
        raise SystemExit(f"Thieu bien moi truong {ten}.")
    return gia_tri


def odbc(gia_tri):
    return "{" + gia_tri.replace("}", "}}") + "}"


def ket_noi(csdl, thong_tin_xac_thuc):
    chuoi = (
        "DRIVER={ODBC Driver 18 for SQL Server};"
        f"SERVER={SERVER};DATABASE={odbc(csdl)};"
        "Encrypt=yes;TrustServerCertificate=yes;"  # Chi dung may cuc bo.
        + thong_tin_xac_thuc
    )
    return pyodbc.connect(chuoi, autocommit=True, timeout=5)


def cap_tai_khoan(csdl, mat_khau_db):
    # Chi lenh setup nay dung Windows admin; lenh xem KHONG dung setup.
    if len(mat_khau_db) > 128:
        raise SystemExit("Mat khau SQL Server khong qua 128 ky tu.")
    with closing(ket_noi(csdl, "Trusted_Connection=yes;")) as db:
        try:
            db.execute("""
                IF DATABASE_PRINCIPAL_ID(N'vd_buong_phong') IS NULL
                    THROW 53820,N'Chua chay 002.',1;
                IF SUSER_ID(N'vd_app_buong_phong') IS NOT NULL
                    OR DATABASE_PRINCIPAL_ID(N'vd_app_buong_phong') IS NOT NULL
                    THROW 53821,N'Tai khoan demo da ton tai; khong ghi de.',1;
                DECLARE @pwd nvarchar(128)=?;
                DECLARE @sql nvarchar(max)=
                    N'CREATE LOGIN vd_app_buong_phong WITH PASSWORD = N'
                    + QUOTENAME(@pwd,NCHAR(39)) + N', CHECK_POLICY = ON;';
                BEGIN TRY
                    BEGIN TRAN;
                    EXEC sys.sp_executesql @sql;
                    CREATE USER vd_app_buong_phong FOR LOGIN vd_app_buong_phong;
                    ALTER ROLE vd_buong_phong ADD MEMBER vd_app_buong_phong;
                    COMMIT;
                END TRY
                BEGIN CATCH
                    IF XACT_STATE()<>0 ROLLBACK;
                    THROW;
                END CATCH;
                """, mat_khau_db)
        except pyodbc.Error:
            raise SystemExit("Khong cap duoc login. Kiem tra quyen setup, 002, mat khau manh hoac tai khoan trung.") from None
    print("Da cap tai khoan app chi thuoc role vd_buong_phong.")


def xem_phong(csdl, mat_khau_db, bam, so_phong):
    # Mat khau nguoi dung app tach rieng khoi mat khau ket noi SQL.
    chuoi_bam = lay_bien("HOTEL_APP_HASH")
    if not chuoi_bam.startswith("$argon2id$"):
        raise SystemExit("HOTEL_APP_HASH phai la bam Argon2id.")
    try:
        bam.verify(chuoi_bam, getpass("Mat khau nguoi dung app: "))
    except (VerificationError, ValueError):
        raise SystemExit("Dang nhap app that bai.") from None
    xac_thuc = f"UID={TAI_KHOAN_DB};PWD={odbc(mat_khau_db)};"
    with closing(ket_noi(csdl, xac_thuc)) as db:
        tk = db.execute("""
            SELECT ORIGINAL_LOGIN(), USER_NAME(),
                   IS_SRVROLEMEMBER('sysadmin'), IS_ROLEMEMBER('db_owner'),
                   IS_ROLEMEMBER('vd_buong_phong'),
                   COALESCE(HAS_PERMS_BY_NAME('dbo.KHACH_HANG','OBJECT','SELECT'),0);
        """).fetchone()
        if tk[0] != TAI_KHOAN_DB or tk[1] != TAI_KHOAN_DB or tuple(tk[2:]) != (0,0,1,0):
            raise SystemExit("Tu choi: tai khoan SQL khong dung vai tro it quyen.")
        print(f"SQL login: {tk[0]} | sysadmin=0 | db_owner=0 | khong doc bang khach")
        # Tham so truyen rieng vao dau ?, khong ghep chuoi SQL.
        dong = db.execute(PHONG_VIEW, so_phong).fetchall()
        for ma_phong, so_phong in dong:
            print(f"{ma_phong}: {so_phong}")
        if not dong:
            print("Khong tim thay phong dang o khop so phong.")


def main():
    bam = PasswordHasher(type=Type.ID)
    lenh = sys.argv[1:]
    if lenh == ["tao-bam"]:
        mat_khau = getpass("Mat khau nguoi dung app: ")
        if len(mat_khau) < 12:
            raise SystemExit("Dung mat khau app it nhat 12 ky tu.")
        print(bam.hash(mat_khau))
        return
    if lenh != ["cap-tai-khoan"] and not (len(lenh) == 2 and lenh[0] == "xem"):
        raise SystemExit("Dung: tao-bam | cap-tai-khoan | xem <so_phong>")
    csdl = lay_bien("HOTEL_DB_NAME")
    if not csdl.startswith("VanDap_Fixture_BaoMat"):
        raise SystemExit("Dung database rieng co ten VanDap_Fixture_BaoMat...")
    mat_khau_db = lay_bien("HOTEL_DB_PASSWORD")
    if lenh == ["cap-tai-khoan"]:
        cap_tai_khoan(csdl, mat_khau_db)
    else:
        xem_phong(csdl, mat_khau_db, bam, lenh[1])


if __name__ == "__main__":
    try:
        main()
    except pyodbc.Error:
        raise SystemExit("Khong ket noi hoac truy van duoc SQL Server. Kiem tra login va database demo.") from None
