"""Sinh ERD phần Quản lý (TV5) theo đúng 13 bảng đã chốt trong DDL nhóm.

Chạy mặc định: python3 docs/design/ban-goc-39-bang/erd_tv5.py
Có thể truyền đường dẫn SVG đích làm đối số để kiểm thử ở thư mục tạm.
Ký hiệu chân quạ: ở mỗi đầu đường nối, (min,max) là số dòng của thực thể ĐÓ ứng với một dòng đầu kia.
"""
import sys
from pathlib import Path
from xml.sax.saxutils import escape

W, H = 2280, 1690
HEAD, ROW, PAD = 40, 26, 14
BOXW = 330
NAVY, GREY = "#1b3a5c", "#7d8a99"
LINE = "#2b3440"
FONT = "DejaVu Sans, sans-serif"

C = [60, 510, 960, 1410, 1860]
RA, RB, RC, RD = 110, 440, 800, 1130

E = {
    # Hàng A: danh mục
    "DICH_VU (TV3)": (C[0], RA, "edge", [
        ("PK", "ma_dich_vu"), ("", "ten_dich_vu"), ("", "don_vi_tinh"),
        ("", "co_tinh_phi"), ("", "gia_hien_hanh"), ("", "trang_thai")]),
    "CHI_TIET_GOI": (C[1], RA, "core", [
        ("PK,FK", "ma_goi"), ("PK,FK", "ma_dich_vu"), ("", "so_luong_kem")]),
    "GOI_LUU_TRU": (C[2], RA, "core", [
        ("PK", "ma_goi"), ("FK", "ma_hang"), ("", "ten_goi"), ("", "phien_ban"),
        ("", "so_dem_co_dinh"), ("", "gia_goi"), ("", "trang_thai_mo_ban")]),
    "HANG_PHONG": (C[3], RA, "core", [
        ("PK", "ma_hang"), ("", "ten_hang"), ("", "mo_ta"), ("", "trang_thai")]),
    "PHONG": (C[4], RA, "core", [
        ("PK", "ma_phong"), ("UK", "so_phong"), ("FK", "ma_hang"), ("", "trang_thai_kinh_doanh")]),
    # Hàng B
    "BO_PHAN": (C[0], RB, "core", [
        ("PK", "ma_bo_phan"), ("", "ten_bo_phan"), ("", "trang_thai")]),
    "LICH_NGAY_LE": (C[1], RB, "core", [
        ("PK", "ngay_le"), ("", "ten_dip_le"), ("", "nguon_lich"),
        ("FK", "ma_nv_xac_nhan"), ("", "luc_xac_nhan")]),
    "BANG_GIA_PHONG": (C[3], RB, "core", [
        ("PK", "ma_gia"), ("FK,UK", "ma_hang"), ("UK", "loai_dem"), ("UK", "tu_ngay"),
        ("", "den_ngay"), ("", "don_gia"), ("FK", "ma_nv_cap_nhat"), ("", "luc_cap_nhat")]),
    "SU_CO_PHONG (TV3)": (C[4], RB, "edge", [
        ("PK", "ma_su_co"), ("FK", "ma_phong"), ("FK", "ma_nv_ghi_nhan"),
        ("", "thoi_diem_ghi_nhan"), ("", "mo_ta"), ("", "trang_thai")]),
    # Hàng C: nhân sự, quyết định
    "VAI_TRO": (C[0], RC, "core", [
        ("PK", "ma_vai_tro"), ("", "ten_vai_tro"), ("", "mo_ta")]),
    "PHAN_CONG_VAI_TRO": (C[1], RC, "core", [
        ("PK", "ma_phan_cong"), ("FK", "ma_nhan_vien"), ("FK", "ma_vai_tro"),
        ("FK", "ma_bo_phan"), ("", "tu_luc"), ("", "den_luc"), ("FK", "ma_nv_phan_cong")]),
    "NHAN_VIEN": (C[2], RC, "core", [
        ("PK", "ma_nhan_vien"), ("", "ho_ten"), ("UK", "sql_login"), ("", "trang_thai")]),
    "XU_LY_SU_CO": (C[3], RC, "core", [
        ("PK", "ma_xu_ly_su_co"), ("FK", "ma_su_co"), ("FK", "ma_phuong_an"),
        ("FK", "ma_nv_quyet_dinh"), ("", "luc_quyet_dinh"), ("", "noi_dung_xu_ly"),
        ("", "yeu_cau_phuong_an_co_su_co")]),
    "PHUONG_AN_DOI_PHONG (TV2)": (C[4], RC, "edge", [
        ("PK", "ma_phuong_an"), ("FK", "ma_don"), ("FK", "ma_su_co"),
        ("", "co_su_co"), ("", "ket_qua_phan_hoi"), ("", "ket_qua_ap_dung")]),
    # Hàng D: kiểm toán, bồi thường
    "KHACH_HANG (TV1)": (C[0], RD, "edge", [
        ("PK", "ma_khach"), ("", "ho_ten"), ("UK", "so_dien_thoai"),
        ("", "so_giay_to"), ("", "sql_login")]),
    "NHAT_KY_KIEM_TOAN": (C[1], RD, "core", [
        ("PK", "ma_nhat_ky"), ("", "thoi_diem"), ("", "tai_khoan_thuc_hien"),
        ("FK", "ma_nhan_vien"), ("FK", "ma_khach"), ("", "hanh_dong"), ("", "doi_tuong"),
        ("", "khoa_ban_ghi"), ("", "truoc_thay_doi"), ("", "sau_thay_doi"),
        ("", "ma_lien_ket_giao_dich")]),
    "PHAN_HOI (TV1)": (C[2], RD, "edge", [
        ("PK", "ma_phan_hoi"), ("FK", "ma_luot"), ("FK", "ma_don"),
        ("", "noi_dung"), ("", "trang_thai"), ("FK", "ma_nv_xu_ly")]),
    "BOI_THUONG_SU_CO": (C[3], RD, "core", [
        ("PK", "ma_boi_thuong"), ("FK", "ma_xu_ly_su_co"), ("FK", "ma_phan_hoi"),
        ("FK", "ma_don"), ("", "loai_ho_tro"), ("", "gia_tri"), ("UK", "ma_voucher"),
        ("", "ly_do"), ("", "trang_thai"), ("FK", "ma_nv_duyet"), ("", "luc_duyet")]),
    "DON_DAT_PHONG (TV2)": (C[4], RD, "edge", [
        ("PK", "ma_don"), ("FK", "ma_luot"), ("FK", "ma_hang"),
        ("", "ngay_den"), ("", "ngay_di"), ("", "trang_thai")]),
}


def box(n):
    x, y, _, cols = E[n]
    return x, y, BOXW, HEAD + ROW * len(cols) + PAD


def row_y(n, i):
    return E[n][1] + HEAD + 8 + ROW * i + ROW / 2


def L(n): return box(n)[0]
def R(n): return box(n)[0] + BOXW
def T(n): return box(n)[1]
def B(n): x, y, w, h = box(n); return y + h
def CX(n): return box(n)[0] + BOXW / 2


out = []
a = out.append


def text(x, y, s, size=15, weight="normal", fill="#222", anchor="start"):
    a(f'<text x="{x:.1f}" y="{y:.1f}" font-family="{FONT}" font-size="{size}" '
      f'font-weight="{weight}" fill="{fill}" text-anchor="{anchor}">{escape(s)}</text>')


def draw_entity(n):
    x, y, kind, cols = E[n]
    _, _, w, h = box(n)
    core = kind == "core"
    hf = NAVY if core else GREY
    bf = "#ffffff" if core else "#e9ecef"
    dash = '' if core else 'stroke-dasharray="7 5"'
    a(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="7" fill="{bf}" stroke="{hf}" stroke-width="2" {dash}/>')
    a(f'<path d="M{x} {y+HEAD} V{y+7} Q{x} {y} {x+7} {y} H{x+w-7} Q{x+w} {y} {x+w} {y+7} V{y+HEAD} Z" fill="{hf}"/>')
    text(x + w / 2, y + 27, n, 16, "bold", "#fff", "middle")
    kx = x + 70
    a(f'<line x1="{kx}" y1="{y+HEAD}" x2="{kx}" y2="{y+h}" stroke="#9aa5b1" stroke-width="1"/>')
    for i, (k, c) in enumerate(cols):
        cy = row_y(n, i) + 5
        if k:
            text(x + 35, cy, k, 12, "bold", "#222", "middle")
        text(kx + 12, cy, c, 15, "bold" if "PK" in k else "normal")


def seg(p, q):
    a(f'<line x1="{p[0]:.1f}" y1="{p[1]:.1f}" x2="{q[0]:.1f}" y2="{q[1]:.1f}" stroke="{LINE}" stroke-width="2"/>')


def end_marker(x, y, dx, dy, card, side):
    mn, mx = card.split(",")
    px, py = -dy, dx

    def P(d, s=0):
        return x + dx * d + px * s, y + dy * d + py * s

    if mx == "N":
        seg(P(0, 9), P(16)); seg(P(0, -9), P(16)); seg(P(0), P(16))
        outer = 24
    else:
        seg(P(9, 7), P(9, -7))
        outer = 18
    if mn == "1":
        seg(P(outer, 7), P(outer, -7))
    else:
        cx, cy = P(outer + 5)
        a(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="6" fill="#fff" stroke="{LINE}" stroke-width="2"/>')
    if dy == 0:
        lx, ly = x + dx * 36, y + 18
    else:
        lx, ly = x + 22 * side, y + dy * 36
    text(lx, ly + 5, card, 13, "normal", "#333", "middle")


def rel(pts, ca, cb, label, lpos, sa=1, sb=1):
    a('<path d="M' + " L".join(f"{p[0]:.1f} {p[1]:.1f}" for p in pts) +
      f'" fill="none" stroke="{LINE}" stroke-width="2"/>')

    def u(p, q):
        dx, dy = q[0] - p[0], q[1] - p[1]
        n = (dx * dx + dy * dy) ** 0.5
        return dx / n, dy / n

    end_marker(*pts[0], *u(pts[0], pts[1]), ca, sa)
    end_marker(*pts[-1], *u(pts[-1], pts[-2]), cb, sb)
    text(lpos[0], lpos[1], label, 13, "normal", "#333", "middle")


def hrel(left_n, right_n, y, cl, cr, label, label_dy=-10):
    rel([(R(left_n), y), (L(right_n), y)], cl, cr, label, ((R(left_n) + L(right_n)) / 2, y + label_dy))


a(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">')
a(f'<rect width="{W}" height="{H}" fill="#ffffff"/>')
text(60, 62, "SƠ ĐỒ ERD - PHẦN QUẢN LÝ (TV5)", 36, "bold", "#2b3440")

# ---- Hàng A: dịch vụ – chi tiết gói – gói – hạng – phòng
hrel("DICH_VU (TV3)", "CHI_TIET_GOI", row_y("CHI_TIET_GOI", 1), "1,1", "0,N", "kem_trong_goi")
hrel("CHI_TIET_GOI", "GOI_LUU_TRU", row_y("CHI_TIET_GOI", 0), "0,N", "1,1", "gom_dich_vu")
hrel("GOI_LUU_TRU", "HANG_PHONG", row_y("GOI_LUU_TRU", 1), "0,N", "1,1", "ap_dung_hang")
hrel("HANG_PHONG", "PHONG", row_y("PHONG", 2), "1,1", "0,N", "gom_cac_phong")
# hạng → bảng giá (dọc)
rel([(CX("HANG_PHONG"), B("HANG_PHONG")), (CX("HANG_PHONG"), T("BANG_GIA_PHONG"))],
    "1,1", "0,N", "co_bang_gia", (CX("HANG_PHONG") + 70, (B("HANG_PHONG") + T("BANG_GIA_PHONG")) / 2 + 5))
# phòng → sự cố (dọc)
rel([(CX("PHONG"), B("PHONG")), (CX("PHONG"), T("SU_CO_PHONG (TV3)"))],
    "1,1", "0,N", "phat_sinh_su_co", (CX("PHONG") + 80, (B("PHONG") + T("SU_CO_PHONG (TV3)")) / 2 + 5))

# ---- Sự cố → xử lý; phương án → xử lý; xử lý → bồi thường
gBC = (B("BANG_GIA_PHONG") + T("XU_LY_SU_CO")) / 2 + 30
rel([(CX("SU_CO_PHONG (TV3)"), B("SU_CO_PHONG (TV3)")), (CX("SU_CO_PHONG (TV3)"), gBC),
     (L("XU_LY_SU_CO") + 260, gBC), (L("XU_LY_SU_CO") + 260, T("XU_LY_SU_CO"))],
    "0,1", "0,N", "duoc_quyet_dinh", ((CX("SU_CO_PHONG (TV3)") + L("XU_LY_SU_CO") + 260) / 2, gBC - 10), 1, 1)
hrel("XU_LY_SU_CO", "PHUONG_AN_DOI_PHONG (TV2)", row_y("XU_LY_SU_CO", 2), "0,N", "0,1", "theo_phuong_an")
rel([(L("XU_LY_SU_CO") + 165, B("XU_LY_SU_CO")), (L("XU_LY_SU_CO") + 165, T("BOI_THUONG_SU_CO"))],
    "0,1", "0,N", "kem_ho_tro", (L("XU_LY_SU_CO") + 260, (B("XU_LY_SU_CO") + T("BOI_THUONG_SU_CO")) / 2 + 5))
hrel("BOI_THUONG_SU_CO", "DON_DAT_PHONG (TV2)", row_y("DON_DAT_PHONG (TV2)", 0), "0,N", "1,1", "ho_tro_don")
hrel("PHAN_HOI (TV1)", "BOI_THUONG_SU_CO", row_y("BOI_THUONG_SU_CO", 2), "0,1", "0,N", "tu_phan_hoi")

# ---- Nhân sự
hrel("VAI_TRO", "PHAN_CONG_VAI_TRO", row_y("PHAN_CONG_VAI_TRO", 2), "1,1", "0,N", "thuoc_vai_tro")
hrel("PHAN_CONG_VAI_TRO", "NHAN_VIEN", row_y("NHAN_VIEN", 0), "0,N", "1,1", "duoc_phan_cong")
hrel("PHAN_CONG_VAI_TRO", "NHAN_VIEN", row_y("NHAN_VIEN", 2), "0,N", "0,1", "phan_cong_boi")
# bộ phận → phân công
gB0 = B("BANG_GIA_PHONG") + 40
xg01 = R("BO_PHAN") + 60
rel([(R("BO_PHAN"), row_y("BO_PHAN", 2)), (xg01, row_y("BO_PHAN", 2)), (xg01, gB0),
     (L("PHAN_CONG_VAI_TRO") + 120, gB0), (L("PHAN_CONG_VAI_TRO") + 120, T("PHAN_CONG_VAI_TRO"))],
    "0,1", "0,N", "thuoc_bo_phan", (xg01 + 90, gB0 - 10), 1, 1)
# nhân viên → lịch lễ, bảng giá (đi lên)
gUp = T("NHAN_VIEN") - 45
rel([(L("NHAN_VIEN") + 70, T("NHAN_VIEN")), (L("NHAN_VIEN") + 70, gUp),
     (CX("LICH_NGAY_LE"), gUp), (CX("LICH_NGAY_LE"), B("LICH_NGAY_LE"))],
    "1,1", "0,N", "xac_nhan_le", ((L("NHAN_VIEN") + 70 + CX("LICH_NGAY_LE")) / 2, gUp - 10), -1, 1)
rel([(R("NHAN_VIEN") - 70, T("NHAN_VIEN")), (R("NHAN_VIEN") - 70, gUp),
     (L("BANG_GIA_PHONG") + 70, gUp), (L("BANG_GIA_PHONG") + 70, B("BANG_GIA_PHONG"))],
    "1,1", "0,N", "cap_nhat_gia", ((R("NHAN_VIEN") - 70 + L("BANG_GIA_PHONG") + 70) / 2, gUp - 10), 1, 1)
# nhân viên → xử lý sự cố (ngang)
hrel("NHAN_VIEN", "XU_LY_SU_CO", row_y("NHAN_VIEN", 1), "1,1", "0,N", "ra_quyet_dinh")
# nhân viên → bồi thường, nhật ký (đi xuống)
gDn = B("XU_LY_SU_CO") + 50
rel([(R("NHAN_VIEN") - 50, B("NHAN_VIEN")), (R("NHAN_VIEN") - 50, gDn),
     (L("BOI_THUONG_SU_CO") + 60, gDn), (L("BOI_THUONG_SU_CO") + 60, T("BOI_THUONG_SU_CO"))],
    "0,1", "0,N", "duyet_ho_tro", ((R("NHAN_VIEN") - 50 + L("BOI_THUONG_SU_CO") + 60) / 2, gDn - 10), 1, 1)
rel([(L("NHAN_VIEN") + 70, B("NHAN_VIEN")), (L("NHAN_VIEN") + 70, gDn),
     (CX("NHAT_KY_KIEM_TOAN"), gDn), (CX("NHAT_KY_KIEM_TOAN"), T("NHAT_KY_KIEM_TOAN"))],
    "0,1", "0,N", "thuc_hien", ((L("NHAN_VIEN") + 70 + CX("NHAT_KY_KIEM_TOAN")) / 2, gDn - 10), -1, 1)
hrel("KHACH_HANG (TV1)", "NHAT_KY_KIEM_TOAN", row_y("KHACH_HANG (TV1)", 0), "0,1", "0,N", "khach_thuc_hien")

for n in E:
    draw_entity(n)

ly = 1490
a(f'<rect x="60" y="{ly}" width="46" height="24" fill="#fff" stroke="{NAVY}" stroke-width="2"/>')
text(120, ly + 18, "Thực thể lõi TV5 (Quản lý) — 13 bảng", 17)
a(f'<rect x="60" y="{ly+36}" width="46" height="24" fill="#e9ecef" stroke="{GREY}" stroke-width="2" stroke-dasharray="6 4"/>')
text(120, ly + 54, "Thực thể ranh giới (TV1, TV2, TV3) — chỉ ghi các cột liên quan", 17)
notes = [
    "Ghi chú: các khoảng hiệu lực (BANG_GIA_PHONG tu_ngay/den_ngay, PHAN_CONG_VAI_TRO tu_luc/den_luc) là nửa mở; NULL ở cuối = còn hiệu lực. Giá không chồng nhau do trigger bảo đảm.",
    "PHAN_CONG_VAI_TRO là thực thể kết hợp n–n giữa NHAN_VIEN và VAI_TRO theo thời gian; CHI_TIET_GOI là n–n giữa GOI_LUU_TRU và DICH_VU (khóa ghép).",
    "XU_LY_SU_CO gắn đúng một nguồn: sự cố HOẶC phương án đổi phòng có sự cố. BOI_THUONG_SU_CO có ít nhất một nguồn: quyết định xử lý HOẶC phản hồi.",
    "NHAT_KY_KIEM_TOAN.doi_tuong + khoa_ban_ghi trỏ đa hình tới bảng bị sửa nên không đặt FK; ghi bằng trigger audit. Quan hệ HANG_PHONG/PHONG với đơn, lượt giữ, chặng ở ERD TV2.",
]
for i, s in enumerate(notes):
    text(60, 1595 + i * 24, s, 14, "normal", "#555")
a("</svg>")
output = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("ERD_TV5_QuanLy.svg")
output.write_text("\n".join(out), encoding="utf-8", newline="\n")
