param(
    [string]$OutDir = 'C:\Users\Hi\.gemini\antigravity\brain\9677c995-0f1a-4cd4-8abf-1dbbdc2282f0\scratch\so_do'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
if (!(Test-Path $OutDir)) { New-Item -ItemType Directory -Force -Path $OutDir | Out-Null }

$W = 1720; $H = 1120
$bmp = New-Object System.Drawing.Bitmap($W, $H)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$g.Clear([System.Drawing.Color]::White)

$fTitle = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)
$bDark = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
$sfC = New-Object System.Drawing.StringFormat; $sfC.Alignment = 'Center'; $sfC.LineAlignment = 'Center'
$g.DrawString('SƠ ĐỒ CƠ SỞ DỮ LIỆU QUAN HỆ (PHYSICAL DATABASE SCHEMA - SQL SERVER / 3NF)', $fTitle, $bDark, (New-Object System.Drawing.RectangleF(0, 12, $W, 34)), $sfC)

function Draw-DbTable($g, [float]$x, [float]$y, [float]$w, [string]$name, [string[]]$cols) {
    $hH = 30; $hB = 20 * $cols.Count + 8
    $bH = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F766E'))
    $bB = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#F8FAFC'))
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#115E59'), 2)
    $g.FillRectangle($bB, $x, $y + $hH, $w, $hB)
    $g.FillRectangle($bH, $x, $y, $w, $hH)
    $g.DrawRectangle($pen, $x, $y, $w, $hH + $hB)
    $g.DrawLine($pen, $x, $y + $hH, $x + $w, $y + $hH)

    $fH = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
    $fPK = New-Object System.Drawing.Font('Consolas', 8.8, [System.Drawing.FontStyle]::Bold)
    $fC = New-Object System.Drawing.Font('Consolas', 8.8, [System.Drawing.FontStyle]::Regular)
    $bW = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $bPK = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#B45309'))
    $bFK = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1D4ED8'))
    $bN = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1E293B'))

    $g.DrawString($name, $fH, $bW, (New-Object System.Drawing.RectangleF($x, $y, $w, $hH)), $sfC)
    for ($i = 0; $i -lt $cols.Count; $i++) {
        $cy = $y + $hH + 4 + $i * 20
        $c = $cols[$i]
        if ($c.StartsWith('PK ')) { $g.DrawString($c, $fPK, $bPK, $x + 6, $cy) }
        elseif ($c.StartsWith('FK ')) { $g.DrawString($c, $fPK, $bFK, $x + 6, $cy) }
        else { $g.DrawString($c, $fC, $bN, $x + 6, $cy) }
    }
    $bH.Dispose(); $bB.Dispose(); $pen.Dispose(); $fH.Dispose(); $fPK.Dispose(); $fC.Dispose(); $bW.Dispose(); $bPK.Dispose(); $bFK.Dispose(); $bN.Dispose()
}

function Draw-FK($g, [float]$x1, [float]$y1, [float]$x2, [float]$y2) {
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#475569'), 1.8)
    $pen.CustomEndCap = New-Object System.Drawing.Drawing2D.AdjustableArrowCap(5, 6, $true)
    $g.DrawLine($pen, $x1, $y1, $x2, $y2)
    $pen.Dispose()
}

# Row 1
Draw-DbTable $g 30 65 265 'NGUOI_DUNG' @('PK MaND       INT', '   HoTen      NVARCHAR(100)', '   Email      VARCHAR(100)', '   SDT        VARCHAR(15)', '   MatKhau    VARCHAR(255)', '   VaiTro     VARCHAR(20)', '   TrangThai  BIT')
Draw-DbTable $g 365 65 280 'PHIEU_DAT_SAN' @('PK MaPhieu    INT', 'FK MaND       INT', 'FK MaSan      INT', 'FK MaKG       INT', '   NgayDa     DATE', '   TienSan    DECIMAL(12,0)', '   TienCoc    DECIMAL(12,0)', '   TrangThai  NVARCHAR(30)')
Draw-DbTable $g 715 65 270 'HOA_DON' @('PK MaHD       INT', 'FK MaPhieu    INT (UQ)', 'FK MaNV       INT', '   NgayLap    DATETIME', '   TienSan    DECIMAL(12,0)', '   TienDV     DECIMAL(12,0)', '   DaCoc      DECIMAL(12,0)', '   ConLai     DECIMAL(12,0)')
Draw-DbTable $g 1060 65 260 'CHI_TIET_DV' @('PK MaHD       INT (FK)', 'PK MaDV       INT (FK)', '   SoLuong    INT', '   DonGia     DECIMAL(12,0)', '   ThanhTien  DECIMAL(12,0)')
Draw-DbTable $g 1395 65 290 'DICH_VU' @('PK MaDV       INT', '   TenDV      NVARCHAR(100)', '   DonViTinh  NVARCHAR(30)', '   DonGia     DECIMAL(12,0)', '   SoLuongTon INT')

# Row 2
Draw-DbTable $g 365 405 280 'SAN_THE_THAO' @('PK MaSan      INT', '   TenSan     NVARCHAR(50)', '   LoaiSan    NVARCHAR(30)', '   GiaThuong  DECIMAL(12,0)', '   GiaCaoDiem DECIMAL(12,0)', '   TrangThai  NVARCHAR(20)')
Draw-DbTable $g 715 405 270 'KHUNG_GIO' @('PK MaKG       INT', '   GioBatDau  TIME', '   GioKetThuc TIME', '   LoaiGio    NVARCHAR(20)')

# Row 3
Draw-DbTable $g 30 695 265 'DOI_BONG' @('PK MaDoi      INT', 'FK MaDoiTrg   INT', '   TenDoi     NVARCHAR(100)', '   SoCauThu   INT', '   Logo       VARCHAR(255)')
Draw-DbTable $g 365 695 280 'DANG_KY_GIAI' @('PK MaDK       INT', 'FK MaGiai     INT', 'FK MaDoi      INT', '   BangDau    VARCHAR(10)', '   DaNopLP    BIT', '   TrangThai  NVARCHAR(30)')
Draw-DbTable $g 715 695 270 'GIAI_DAU' @('PK MaGiai     INT', '   TenGiai    NVARCHAR(150)', '   TheThuc    NVARCHAR(40)', '   NgayBD     DATE', '   NgayKT     DATE', '   LePhi      DECIMAL(12,0)', '   SoDoiMax   INT')
Draw-DbTable $g 1060 695 280 'TRAN_DAU' @('PK MaTran     INT', 'FK MaGiai     INT', 'FK MaSan      INT', 'FK MaKG       INT', 'FK MaDoi1/2   INT', '   NgayTD     DATE', '   TiSo1/2    INT', '   TrangThai  NVARCHAR(30)')
Draw-DbTable $g 1410 695 275 'BANG_XEP_HANG' @('PK MaGiai     INT (FK)', 'PK MaDoi      INT (FK)', '   BangDau    VARCHAR(10)', '   SoTran     INT', '   T / H / B  INT', '   BT / BB    INT', '   HieuSo     INT', '   Diem / XH  INT')

# FK Arrows (Child -> Parent)
Draw-FK $g 365 120 295 120
Draw-FK $g 715 120 645 120
Draw-FK $g 1060 120 985 120
Draw-FK $g 1320 120 1395 120
Draw-FK $g 505 265 505 405
Draw-FK $g 645 205 715 435
Draw-FK $g 160 695 160 245
Draw-FK $g 365 765 295 765
Draw-FK $g 645 765 715 765
Draw-FK $g 1060 765 985 765
Draw-FK $g 1060 740 645 480
Draw-FK $g 1140 695 860 520
Draw-FK $g 1410 835 985 835

$bmp.Save((Join-Path $OutDir '11_so_do_csdl.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$fTitle.Dispose(); $bDark.Dispose(); $sfC.Dispose(); $g.Dispose(); $bmp.Dispose()
Write-Output "GENERATED 11_so_do_csdl.png"
