-- TV1 - Hai hàm thuần tính toán; không đọc bảng, không thay procedure đã kiểm.
-- Tiền nhận/hoàn/xử lý và kết quả decimal(38,0); tổng nhận phải vừa decimal(28,0)
-- do giữ phép ép của Q04 gốc. Tỷ lệ theo phần trăm trong miền nghiệp vụ 0..100.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER FUNCTION dbo.fn_TV1_TinhTienHoanThem
(
    @TongCocDaNhan decimal(38,0),
    @TienDaHoan decimal(38,0),
    @TongCocDaXuLy decimal(38,0),
    @TyLeHoan decimal(5,2)
)
RETURNS decimal(38,0)
AS
BEGIN
    IF @TongCocDaNhan IS NULL OR @TienDaHoan IS NULL
       OR @TongCocDaXuLy IS NULL OR @TyLeHoan IS NULL
        RETURN NULL;

    RETURN CONVERT(decimal(38,0),
        GREATEST(0, LEAST(
            ROUND(CONVERT(decimal(28,0), @TongCocDaNhan)
                  * CONVERT(decimal(5,4), @TyLeHoan / 100.0), 0) - @TienDaHoan,
            @TongCocDaNhan - @TongCocDaXuLy
        ))
    );
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_TV1_XacDinhTyLeHoan
(
    @LucHuy datetime2(7),
    @GioCheckInThongBao datetime2(7),
    @LoaiKy varchar(12),
    @MocHoanDuGio int,
    @MocHoanMotPhanGio int,
    @TyLeHoanTuMocDu decimal(5,2),
    @TyLeHoanTuMocMotPhan decimal(5,2),
    @TyLeHoanDuoiMoc decimal(5,2)
)
RETURNS decimal(5,2)
AS
BEGIN
    IF @LucHuy IS NULL OR @GioCheckInThongBao IS NULL
       OR @LoaiKy IS NULL OR @LoaiKy NOT IN ('THUONG', 'LE')
        RETURN NULL;

    IF @LoaiKy = 'LE'
        RETURN @TyLeHoanDuoiMoc;

    IF @MocHoanDuGio IS NULL OR @MocHoanMotPhanGio IS NULL
        RETURN NULL;

    RETURN CASE
        WHEN @LucHuy <= DATEADD(hour, -@MocHoanDuGio, @GioCheckInThongBao)
            THEN @TyLeHoanTuMocDu
        WHEN @LucHuy <= DATEADD(hour, -@MocHoanMotPhanGio, @GioCheckInThongBao)
            THEN @TyLeHoanTuMocMotPhan
        ELSE @TyLeHoanDuoiMoc
    END;
END;
GO
