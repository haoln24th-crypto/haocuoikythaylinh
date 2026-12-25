param(
    [string]$OutDir = 'C:\Users\Hi\.gemini\antigravity\brain\9677c995-0f1a-4cd4-8abf-1dbbdc2282f0\scratch\so_do'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

if (!(Test-Path $OutDir)) { New-Item -ItemType Directory -Force -Path $OutDir | Out-Null }

function New-Canvas([int]$W, [int]$H) {
    $bmp = New-Object System.Drawing.Bitmap($W, $H)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    $g.Clear([System.Drawing.Color]::White)
    return @{ bmp = $bmp; g = $g }
}

function Draw-Box($g, [float]$x, [float]$y, [float]$w, [float]$h, [string]$text, [string]$fillHex, [string]$borderHex, [float]$fontSize = 11, [bool]$bold = $true, [string]$textHex = '#111827') {
    $fill = [System.Drawing.ColorTranslator]::FromHtml($fillHex)
    $border = [System.Drawing.ColorTranslator]::FromHtml($borderHex)
    $txtColor = [System.Drawing.ColorTranslator]::FromHtml($textHex)
    $brush = New-Object System.Drawing.SolidBrush($fill)
    $pen = New-Object System.Drawing.Pen($border, 2)
    $tBrush = New-Object System.Drawing.SolidBrush($txtColor)
    $style = if ($bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    $font = New-Object System.Drawing.Font('Segoe UI', $fontSize, $style)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $rect = New-Object System.Drawing.RectangleF($x, $y, $w, $h)
    $g.FillRectangle($brush, $rect)
    $g.DrawRectangle($pen, $x, $y, $w, $h)
    $g.DrawString($text, $font, $tBrush, $rect, $sf)
    $brush.Dispose(); $pen.Dispose(); $tBrush.Dispose(); $font.Dispose(); $sf.Dispose()
}

function Draw-RoundBox($g, [float]$x, [float]$y, [float]$w, [float]$h, [string]$text, [string]$fillHex, [string]$borderHex, [float]$fontSize = 11, [bool]$bold = $true) {
    $r = 16
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddArc($x, $y, $r, $r, 180, 90)
    $path.AddArc($x + $w - $r, $y, $r, $r, 270, 90)
    $path.AddArc($x + $w - $r, $y + $h - $r, $r, $r, 0, 90)
    $path.AddArc($x, $y + $h - $r, $r, $r, 90, 90)
    $path.CloseFigure()
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($fillHex))
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml($borderHex), 2.2)
    $tBrush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#111827'))
    $style = if ($bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    $font = New-Object System.Drawing.Font('Segoe UI', $fontSize, $style)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.FillPath($brush, $path)
    $g.DrawPath($pen, $path)
    $rect = New-Object System.Drawing.RectangleF(([float]($x+4)), ([float]($y+4)), ([float]($w-8)), ([float]($h-8)))
    $g.DrawString($text, $font, $tBrush, $rect, $sf)
    $path.Dispose(); $brush.Dispose(); $pen.Dispose(); $tBrush.Dispose(); $font.Dispose(); $sf.Dispose()
}

function Draw-DataStore($g, [float]$x, [float]$y, [float]$w, [float]$h, [string]$id, [string]$name) {
    $fill = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#FEF9C3'))
    $pen  = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#A16207'), 2)
    $g.FillRectangle($fill, $x, $y, $w, $h)
    $g.DrawLine($pen, $x, $y, $x + $w, $y)
    $g.DrawLine($pen, $x, $y + $h, $x + $w, $y + $h)
    $g.DrawLine($pen, $x, $y, $x, $y + $h)
    $g.DrawLine($pen, $x + 42, $y, $x + 42, $y + $h)
    $fontB = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
    $fontR = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Regular)
    $tBrush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1F2937'))
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center; $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString($id, $fontB, $tBrush, (New-Object System.Drawing.RectangleF($x, $y, 42, $h)), $sf)
    $sf.Alignment = [System.Drawing.StringAlignment]::Near
    $rectName = New-Object System.Drawing.RectangleF(([float]($x+44)), ([float]$y), ([float]($w-46)), ([float]$h))
    $g.DrawString(" $name", $fontR, $tBrush, $rectName, $sf)
    $fill.Dispose(); $pen.Dispose(); $fontB.Dispose(); $fontR.Dispose(); $tBrush.Dispose(); $sf.Dispose()
}

function Draw-Arrow($g, [float]$x1, [float]$y1, [float]$x2, [float]$y2, [string]$label = '', [string]$colorHex = '#374151', [float]$lxOff = 0, [float]$lyOff = -14) {
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml($colorHex), 2)
    $cap = New-Object System.Drawing.Drawing2D.AdjustableArrowCap(5, 7, $true)
    $pen.CustomEndCap = $cap
    $g.DrawLine($pen, $x1, $y1, $x2, $y2)
    if ($label -ne '') {
        $mx = ($x1 + $x2) / 2 + $lxOff
        $my = ($y1 + $y2) / 2 + $lyOff
        $font = New-Object System.Drawing.Font('Segoe UI', 9.5, [System.Drawing.FontStyle]::Regular)
        $sz = $g.MeasureString($label, $font)
        $bg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(235, 255, 255, 255))
        $tb = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1F2937'))
        $g.FillRectangle($bg, $mx - $sz.Width/2 - 2, $my - $sz.Height/2, $sz.Width + 4, $sz.Height)
        $g.DrawString($label, $font, $tb, $mx - $sz.Width/2, $my - $sz.Height/2)
        $font.Dispose(); $bg.Dispose(); $tb.Dispose()
    }
    $pen.Dispose(); $cap.Dispose()
}

function Draw-Title($g, [int]$W, [string]$title) {
    $font = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString($title, $font, $brush, (New-Object System.Drawing.RectangleF(0, 14, $W, 34)), $sf)
    $font.Dispose(); $brush.Dispose(); $sf.Dispose()
}

# ==================== 1. BFD DIAGRAM ====================
$c = New-Canvas 1600 900; $g = $c.g
Draw-Title $g 1600 'SƠ ĐỒ PHÂN CẤP CHỨC NĂNG (BFD) - HỆ THỐNG QUẢN LÝ ĐẶT SÂN VÀ GIẢI ĐẤU THỂ THAO'
Draw-Box $g 500 65 600 62 "HỆ THỐNG QUẢN LÝ ĐẶT SÂN VÀ GIẢI ĐẤU THỂ THAO" '#1D4ED8' '#1E3A8A' 12.5 $true '#FFFFFF'

$branches = @(
    @{ title = "1. Quản lý tài khoản`n& phân quyền"; items = @("1.1 Đăng ký / Đăng nhập", "1.2 Quản lý hồ sơ", "1.3 Quản lý nhân viên", "1.4 Phân quyền RBAC") },
    @{ title = "2. Quản lý sân`n& bảng giá"; items = @("2.1 Quản lý loại sân", "2.2 Danh mục sân", "2.3 Cấu hình khung giờ", "2.4 Bảng giá linh hoạt") },
    @{ title = "3. Quản lý đặt sân`n& đổi/hủy lịch"; items = @("3.1 Tra cứu sân trống", "3.2 Lập phiếu đặt sân", "3.3 Xác nhận tiền cọc", "3.4 Đổi / Hủy lịch đặt") },
    @{ title = "4. Nhận sân, dịch vụ`n& thanh toán"; items = @("4.1 Check-in nhận sân", "4.2 Quản lý dịch vụ", "4.3 Ghi nhận dịch vụ", "4.4 Lập & in hóa đơn") },
    @{ title = "5. Quản lý`ngiải đấu thể thao"; items = @("5.1 Khởi tạo giải đấu", "5.2 Đăng ký & duyệt đội", "5.3 Chia bảng & xếp lịch", "5.4 Tỷ số & BXH tự động") },
    @{ title = "6. Thống kê`n& báo cáo"; items = @("6.1 Doanh thu sân", "6.2 Doanh thu dịch vụ", "6.3 Công suất sử dụng", "6.4 Tổng kết giải đấu") }
)

$penLine = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#475569'), 2)
$g.DrawLine($penLine, 800, 127, 800, 165)
$g.DrawLine($penLine, 145, 165, 1455, 165)

for ($i = 0; $i -lt 6; $i++) {
    $cx = 145 + $i * 262
    $g.DrawLine($penLine, $cx, 165, $cx, 200)
    Draw-Box $g ($cx - 115) 200 230 68 $branches[$i].title '#DBEAFE' '#2563EB' 10.5 $true '#1E3A8A'
    # Vertical trunk for children
    $trunkX = $cx - 95
    $g.DrawLine($penLine, $trunkX, 268, $trunkX, 740)
    for ($j = 0; $j -lt $branches[$i].items.Count; $j++) {
        $iy = 315 + $j * 125
        $g.DrawLine($penLine, $trunkX, $iy + 32, $trunkX + 20, $iy + 32)
        Draw-Box $g ($trunkX + 20) $iy 200 66 $branches[$i].items[$j] '#F8FAFC' '#64748B' 10 $false '#0F172A'
    }
}
$penLine.Dispose()
$c.bmp.Save((Join-Path $OutDir '01_bfd.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

# ==================== 2. DFD CONTEXT DIAGRAM ====================
$c = New-Canvas 1500 820; $g = $c.g
Draw-Title $g 1500 'SƠ ĐỒ LUỒNG DỮ LIỆU MỨC NGỮ CẢNH (DFD CONTEXT DIAGRAM)'

Draw-RoundBox $g 540 280 420 220 "0`n`nHỆ THỐNG QUẢN LÝ`nĐẶT SÂN VÀ GIẢI ĐẤU`nTHỂ THAO" '#DBEAFE' '#1D4ED8' 13 $true
Draw-Box $g 60 320 260 120 "KHÁCH HÀNG /`nĐỘI TRƯỞNG" '#DCFCE7' '#15803D' 12 $true '#14532D'
Draw-Box $g 1180 320 260 120 "NHÂN VIÊN`nTRỰC SÂN" '#FFEDD5' '#C2410C' 12 $true '#7C2D12'
Draw-Box $g 600 650 300 105 "QUẢN TRỊ VIÊN /`nBAN TỔ CHỨC GIẢI" '#F3E8FF' '#7E22CE' 12 $true '#581C87'

# Customer <-> System
Draw-Arrow $g 320 345 540 345 'YC đặt/đổi/hủy sân, ĐK đội bóng' '#15803D' 0 -16
Draw-Arrow $g 540 405 320 405 'Lịch trống, Phiếu đặt, Lịch giải & BXH' '#1D4ED8' 0 16

# Staff <-> System
Draw-Arrow $g 1180 345 960 345 'Xác nhận cọc, Check-in, Dịch vụ, Tỷ số' '#C2410C' 0 -16
Draw-Arrow $g 960 405 1180 405 'DS phiếu đặt, Hóa đơn thanh toán' '#1D4ED8' 0 16

# Admin <-> System
Draw-Arrow $g 690 650 690 500 'Danh mục sân, Bảng giá, Cấu hình giải, Phân quyền' '#7E22CE' -175 0
Draw-Arrow $g 810 500 810 650 'Báo cáo doanh thu, Tỷ lệ lấp đầy, Tổng kết giải' '#1D4ED8' 175 0

$c.bmp.Save((Join-Path $OutDir '02_dfd_ngu_canh.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

# ==================== 3. DFD LEVEL 0 ====================
$c = New-Canvas 1600 1000; $g = $c.g
Draw-Title $g 1600 'SƠ ĐỒ LUỒNG DỮ LIỆU MỨC 0 (DFD LEVEL 0)'

# Actors
Draw-Box $g 40 120 200 75 "KHÁCH HÀNG /`nĐỘI TRƯỞNG" '#DCFCE7' '#15803D' 11 $true '#14532D'
Draw-Box $g 1360 120 200 75 "NHÂN VIÊN`nTRỰC SÂN" '#FFEDD5' '#C2410C' 11 $true '#7C2D12'
Draw-Box $g 1360 760 200 75 "QUẢN TRỊ VIÊN /`nBAN TỔ CHỨC" '#F3E8FF' '#7E22CE' 11 $true '#581C87'

# 6 Processes
Draw-RoundBox $g 340 80 230 95 "1.0`nQuản lý tài khoản`n& phân quyền" '#DBEAFE' '#2563EB' 10.5 $true
Draw-RoundBox $g 340 310 230 95 "3.0`nQuản lý đặt sân`n& đổi/hủy lịch" '#DBEAFE' '#2563EB' 10.5 $true
Draw-RoundBox $g 340 570 230 95 "5.0`nQuản lý giải đấu`n& xếp lịch thi đấu" '#DBEAFE' '#2563EB' 10.5 $true

Draw-RoundBox $g 980 80 230 95 "2.0`nQuản lý sân`n& bảng giá" '#DBEAFE' '#2563EB' 10.5 $true
Draw-RoundBox $g 980 310 230 95 "4.0`nNhận sân, dịch vụ`n& thanh toán" '#DBEAFE' '#2563EB' 10.5 $true
Draw-RoundBox $g 980 570 230 95 "6.0`nThống kê`n& báo cáo" '#DBEAFE' '#2563EB' 10.5 $true

# Data Stores in center & bottom
Draw-DataStore $g 655 95 245 48 'D1' 'Tài khoản & Khách hàng'
Draw-DataStore $g 655 205 245 48 'D2' 'Sân & Khung giờ'
Draw-DataStore $g 655 335 245 48 'D3' 'Phiếu đặt sân'
Draw-DataStore $g 655 460 245 48 'D4' 'Hóa đơn & Dịch vụ'
Draw-DataStore $g 655 595 245 48 'D5' 'Giải đấu & Đội bóng'
Draw-DataStore $g 655 715 245 48 'D6' 'Lịch & Kết quả trận đấu'

# Flows: Customer
Draw-Arrow $g 240 135 340 120 'Thông tin ĐK/ĐN' '#15803D' 0 -14
Draw-Arrow $g 140 195 340 345 'YC đặt/đổi/hủy sân' '#15803D' -60 0
Draw-Arrow $g 100 195 340 600 'Hồ sơ ĐK đội bóng' '#15803D' -70 30

# Flows: Staff
Draw-Arrow $g 1360 175 1210 340 'Check-in, Dịch vụ' '#C2410C' 55 0
Draw-Arrow $g 1210 375 1360 195 'Hóa đơn in ra' '#1D4ED8' 65 25

# Flows: Admin
Draw-Arrow $g 1460 760 1190 175 'Cấu hình sân & giá' '#7E22CE' 65 0
Draw-Arrow $g 1360 795 570 645 'Tạo giải, Xếp lịch, Tỷ số' '#7E22CE' 0 18
Draw-Arrow $g 1210 625 1360 770 'Báo cáo doanh thu' '#1D4ED8' 55 -10

# Process <-> DataStore flows
Draw-Arrow $g 570 118 655 118 'Ghi/Đọc' '#374151' 0 -12
Draw-Arrow $g 980 155 900 220 'Cập nhật' '#374151' 15 -14
Draw-Arrow $g 655 235 570 325 'TT sân trống' '#374151' -25 -10
Draw-Arrow $g 570 360 655 360 'Lưu phiếu' '#374151' 0 -12
Draw-Arrow $g 900 360 980 360 'TT phiếu đặt' '#374151' 0 -12
Draw-Arrow $g 980 390 900 475 'Lưu hóa đơn' '#374151' 25 12
Draw-Arrow $g 570 618 655 618 'Lưu giải/đội' '#374151' 0 -12
Draw-Arrow $g 570 645 655 735 'Lưu lịch/BXH' '#374151' -25 14
Draw-Arrow $g 900 488 980 595 'Doanh thu' '#374151' 25 -10
Draw-Arrow $g 900 735 980 635 'KQ giải đấu' '#374151' 30 12

$c.bmp.Save((Join-Path $OutDir '03_dfd_muc0.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

# ==================== 4. DFD LEVEL 1 (PROCESS 3.0 - QUẢN LÝ ĐẶT SÂN) ====================
$c = New-Canvas 1560 880; $g = $c.g
Draw-Title $g 1560 'SƠ ĐỒ LUỒNG DỮ LIỆU MỨC 1 - PHÂN RÃ TIẾN TRÌNH 3.0 QUẢN LÝ ĐẶT SÂN'

Draw-Box $g 50 360 210 95 "KHÁCH HÀNG /`nĐỘI TRƯỞNG" '#DCFCE7' '#15803D' 11.5 $true '#14532D'
Draw-Box $g 1300 360 210 95 "NHÂN VIÊN`nTRỰC SÂN" '#FFEDD5' '#C2410C' 11.5 $true '#7C2D12'

Draw-RoundBox $g 370 110 260 95 "3.1`nTra cứu lịch`nsân trống" '#DBEAFE' '#2563EB' 11 $true
Draw-RoundBox $g 370 355 260 95 "3.2`nKiểm tra trùng lịch`n& tính giá sân" '#DBEAFE' '#2563EB' 11 $true
Draw-RoundBox $g 860 220 260 95 "3.3`nLập phiếu đặt sân`n& xác nhận tiền cọc" '#DBEAFE' '#2563EB' 11 $true
Draw-RoundBox $g 860 510 260 95 "3.4`nXử lý đổi lịch`n& hủy lịch đặt" '#DBEAFE' '#2563EB' 11 $true

Draw-DataStore $g 370 670 250 52 'D2' 'Sân & Khung giờ'
Draw-DataStore $g 860 720 250 52 'D3' 'Phiếu đặt sân'
Draw-DataStore $g 1240 670 250 52 'D6' 'Lịch thi đấu giải'

# Flows
Draw-Arrow $g 155 360 370 160 'Ngày, loại sân, khung giờ' '#15803D' -55 -15
Draw-Arrow $g 370 185 210 360 'Danh sách sân trống & giá' '#1D4ED8' 45 15
Draw-Arrow $g 260 405 370 405 'Chọn sân & giờ' '#15803D' 0 -14
Draw-Arrow $g 210 455 860 555 'YC đổi/hủy lịch' '#15803D' -60 16

Draw-Arrow $g 630 385 860 270 'Kết quả hợp lệ & tiền cọc' '#374151' -20 -16
Draw-Arrow $g 1120 268 1300 380 'Phiếu chờ xác nhận cọc' '#1D4ED8' 35 -18
Draw-Arrow $g 1300 415 1120 295 'Xác nhận đã thu cọc' '#C2410C' -20 22
Draw-Arrow $g 1300 435 1120 550 'Duyệt đổi/hủy & hoàn cọc' '#C2410C' 35 16

# Store flows
Draw-Arrow $g 495 670 495 450 'Đọc bảng giá & sân' '#374151' -70 0
Draw-Arrow $g 460 670 460 205 'Đọc DM sân' '#374151' -50 70
Draw-Arrow $g 990 315 990 720 'Ghi phiếu đặt mới' '#374151' 70 -70
Draw-Arrow $g 955 605 955 720 'Cập nhật trạng thái' '#374151' -75 0
Draw-Arrow $g 860 735 630 430 'Kiểm tra lịch đã đặt' '#374151' -45 25
Draw-Arrow $g 1240 695 630 445 'Kiểm tra trùng lịch giải' '#374151' 80 15

$c.bmp.Save((Join-Path $OutDir '04_dfd_muc1_datsan.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

# ==================== 5. ERD DIAGRAM ====================
$c = New-Canvas 1680 1080; $g = $c.g
Draw-Title $g 1680 'SƠ ĐỒ THỰC THỂ - LIÊN KẾT (ERD) - HỆ THỐNG QUẢN LÝ ĐẶT SÂN VÀ GIẢI ĐẤU THỂ THAO'

function Draw-Entity($g, [float]$x, [float]$y, [float]$w, [string]$name, [string[]]$attrs) {
    $hHeader = 34
    $hBody = 22 * $attrs.Count + 10
    $fillH = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1E40AF'))
    $fillB = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#F8FAFC'))
    $pen   = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#1E3A8A'), 2)
    $g.FillRectangle($fillB, $x, $y + $hHeader, $w, $hBody)
    $g.FillRectangle($fillH, $x, $y, $w, $hHeader)
    $g.DrawRectangle($pen, $x, $y, $w, $hHeader + $hBody)
    $g.DrawLine($pen, $x, $y + $hHeader, $x + $w, $y + $hHeader)

    $fH = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Bold)
    $fPK = New-Object System.Drawing.Font('Segoe UI', 9.5, ([System.Drawing.FontStyle]::Bold -bor [System.Drawing.FontStyle]::Underline))
    $fA = New-Object System.Drawing.Font('Segoe UI', 9.5, [System.Drawing.FontStyle]::Regular)
    $bW = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $bT = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
    $sfC = New-Object System.Drawing.StringFormat; $sfC.Alignment = 'Center'; $sfC.LineAlignment = 'Center'
    $g.DrawString($name, $fH, $bW, (New-Object System.Drawing.RectangleF($x, $y, $w, $hHeader)), $sfC)

    for ($i = 0; $i -lt $attrs.Count; $i++) {
        $ay = $y + $hHeader + 5 + $i * 22
        $txt = $attrs[$i]
        if ($txt.StartsWith('PK ')) {
            $g.DrawString($txt, $fPK, $bT, $x + 8, $ay)
        } else {
            $g.DrawString($txt, $fA, $bT, $x + 8, $ay)
        }
    }
    $fillH.Dispose(); $fillB.Dispose(); $pen.Dispose(); $fH.Dispose(); $fPK.Dispose(); $fA.Dispose(); $bW.Dispose(); $bT.Dispose(); $sfC.Dispose()
}

function Draw-Rel($g, [float]$x1, [float]$y1, [float]$x2, [float]$y2, [string]$card1, [string]$card2, [string]$label) {
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#475569'), 2)
    $g.DrawLine($pen, $x1, $y1, $x2, $y2)
    $font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
    $fontL = New-Object System.Drawing.Font('Segoe UI', 8.5, [System.Drawing.FontStyle]::Italic)
    $bg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(240, 255, 255, 255))
    $bRed = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#B91C1C'))
    $bLbl = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1E293B'))

    $dx = $x2 - $x1; $dy = $y2 - $y1
    $c1x = $x1 + $dx * 0.14; $c1y = $y1 + $dy * 0.14
    $c2x = $x2 - $dx * 0.14; $c2y = $y2 - $dy * 0.14
    $mx = ($x1 + $x2) / 2; $my = ($y1 + $y2) / 2

    $g.FillRectangle($bg, $c1x - 10, $c1y - 9, 24, 18); $g.DrawString($card1, $font, $bRed, $c1x - 8, $c1y - 8)
    $g.FillRectangle($bg, $c2x - 10, $c2y - 9, 24, 18); $g.DrawString($card2, $font, $bRed, $c2x - 8, $c2y - 8)
    if ($label -ne '') {
        $sz = $g.MeasureString($label, $fontL)
        $g.FillRectangle($bg, $mx - $sz.Width/2 - 2, $my - $sz.Height/2, $sz.Width + 4, $sz.Height)
        $g.DrawString($label, $fontL, $bLbl, $mx - $sz.Width/2, $my - $sz.Height/2)
    }
    $pen.Dispose(); $font.Dispose(); $fontL.Dispose(); $bg.Dispose(); $bRed.Dispose(); $bLbl.Dispose()
}

# Row 1: Booking domain
Draw-Entity $g 40   80 230 'NGUOI_DUNG'     @('PK MaND', 'HoTen', 'Email / SDT', 'MatKhau', 'VaiTro', 'TrangThai')
Draw-Entity $g 410  80 245 'PHIEU_DAT_SAN'  @('PK MaPhieu', 'FK MaND, MaSan, MaKG', 'NgayDa', 'TienSan, TienCoc', 'TrangThai')
Draw-Entity $g 800  80 240 'HOA_DON'        @('PK MaHD', 'FK MaPhieu, MaNV', 'NgayLap', 'TongTien, ConLai', 'HinhThucTT')
Draw-Entity $g 1180 80 220 'CHI_TIET_DV'    @('PK MaHD, MaDV', 'SoLuong', 'DonGia', 'ThanhTien')
Draw-Entity $g 1450 80 190 'DICH_VU'        @('PK MaDV', 'TenDV', 'DonViTinh', 'DonGia', 'TonKho')

# Row 2: Field & TimeSlot
Draw-Entity $g 410 385 245 'SAN_THE_THAO'   @('PK MaSan', 'TenSan', 'LoaiSan (5/7/CL)', 'GiaThuong, GiaCaoDiem', 'TrangThai')
Draw-Entity $g 800 385 240 'KHUNG_GIO'      @('PK MaKG', 'GioBatDau', 'GioKetThuc', 'LoaiGio (Thuong/CD)')

# Row 3: Tournament domain
Draw-Entity $g 40   690 230 'DOI_BONG'      @('PK MaDoi', 'TenDoi', 'FK MaDoiTruong', 'SoCauThu', 'Logo')
Draw-Entity $g 410  690 245 'DANG_KY_GIAI'  @('PK MaDK', 'FK MaGiai, MaDoi', 'BangDau', 'DaNopLePhi', 'TrangThaiDuyet')
Draw-Entity $g 800  690 240 'GIAI_DAU'      @('PK MaGiai', 'TenGiai', 'TheThuc', 'NgayBD, NgayKT', 'LePhi, SoDoiToiDa')
Draw-Entity $g 1180 690 230 'TRAN_DAU'      @('PK MaTran', 'FK MaGiai, MaSan, MaKG', 'FK MaDoi1, MaDoi2', 'NgayThiDau, VongDau', 'TiSo1, TiSo2, TrangThai')
Draw-Entity $g 1450 690 195 'BANG_XEP_HANG' @('PK MaGiai, MaDoi', 'BangDau', 'SoTran, T, H, B', 'BT, BB, HieuSo', 'Diem, XepHang')

# Relationships
Draw-Rel $g 270 155 410 155 '1' 'N' 'đặt sân'
Draw-Rel $g 655 155 800 155 '1' '1' 'quyết toán'
Draw-Rel $g 1040 155 1180 155 '1' 'N' 'gồm'
Draw-Rel $g 1450 155 1400 155 '1' 'N' 'thuộc'

Draw-Rel $g 530 385 530 235 '1' 'N' 'được đặt'
Draw-Rel $g 800 440 655 215 '1' 'N' 'khung giờ'

Draw-Rel $g 155 256 155 690 '1' 'N' 'làm đội trưởng'
Draw-Rel $g 270 770 410 770 '1' 'N' 'đăng ký'
Draw-Rel $g 800 770 655 770 '1' 'N' 'tiếp nhận'
Draw-Rel $g 1040 770 1180 770 '1' 'N' 'gồm trận'
Draw-Rel $g 1040 815 1450 815 '1' 'N' 'tổng hợp'
Draw-Rel $g 655 465 1180 715 '1' 'N' 'tổ chức tại sân'
Draw-Rel $g 920 515 1250 690 '1' 'N' 'giờ thi đấu'

$c.bmp.Save((Join-Path $OutDir '05_erd.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

Write-Output "GENERATED 5 STRUCTURED DIAGRAMS IN $OutDir"
