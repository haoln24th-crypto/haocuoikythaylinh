param(
    [string]$OutDir = 'C:\Users\Hi\.gemini\antigravity\brain\9677c995-0f1a-4cd4-8abf-1dbbdc2282f0\scratch\so_do'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
if (!(Test-Path $OutDir)) { New-Item -ItemType Directory -Force -Path $OutDir | Out-Null }

function New-UiFrame([string]$WindowTitle, [string]$ActiveMenu) {
    $W = 1440; $H = 840
    $bmp = New-Object System.Drawing.Bitmap($W, $H)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml('#F1F5F9'))

    # Top browser/app bar
    $bTop = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
    $g.FillRectangle($bTop, 0, 0, $W, 56)
    $fLogo = New-Object System.Drawing.Font('Segoe UI', 14, [System.Drawing.FontStyle]::Bold)
    $bW = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $g.DrawString('LONG AN SPORT ARENA  |  ' + $WindowTitle, $fLogo, $bW, 24, 15)
    $fUser = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Regular)
    $g.DrawString('Lê Nhật Hào (Admin)   [Đăng xuất]', $fUser, $bW, 1140, 18)

    # Sidebar
    $bSide = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1E293B'))
    $g.FillRectangle($bSide, 0, 56, 250, $H - 56)
    $menus = @('Trang chủ', 'Quản lý sân & Giá', 'Đặt sân trực tuyến', 'Nhận sân & Thanh toán', 'Đổi / Hủy lịch', 'Quản lý giải đấu', 'Lịch thi đấu & BXH', 'Thống kê báo cáo', 'Tài khoản & Phân quyền')
    $fM = New-Object System.Drawing.Font('Segoe UI', 11, [System.Drawing.FontStyle]::Regular)
    $fMB = New-Object System.Drawing.Font('Segoe UI', 11, [System.Drawing.FontStyle]::Bold)
    $bAct = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#2563EB'))
    $bGray = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#CBD5E1'))
    for ($i = 0; $i -lt $menus.Count; $i++) {
        $my = 76 + $i * 52
        if ($menus[$i] -eq $ActiveMenu) {
            $g.FillRectangle($bAct, 12, $my, 226, 42)
            $g.DrawString($menus[$i], $fMB, $bW, 28, $my + 10)
        } else {
            $g.DrawString($menus[$i], $fM, $bGray, 28, $my + 10)
        }
    }
    $bTop.Dispose(); $fLogo.Dispose(); $bW.Dispose(); $fUser.Dispose(); $bSide.Dispose(); $fM.Dispose(); $fMB.Dispose(); $bAct.Dispose(); $bGray.Dispose()
    return @{ bmp = $bmp; g = $g }
}

function Draw-Card($g, [float]$x, [float]$y, [float]$w, [float]$h, [string]$fill='#FFFFFF', [string]$border='#CBD5E1') {
    $b = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($fill))
    $p = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml($border), 1.5)
    $g.FillRectangle($b, $x, $y, $w, $h)
    $g.DrawRectangle($p, $x, $y, $w, $h)
    $b.Dispose(); $p.Dispose()
}

function Draw-Txt($g, [string]$text, [float]$x, [float]$y, [float]$sz=11, [bool]$bold=$false, [string]$color='#0F172A') {
    $st = if ($bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    $f = New-Object System.Drawing.Font('Segoe UI', $sz, $st)
    $b = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($color))
    $g.DrawString($text, $f, $b, $x, $y)
    $f.Dispose(); $b.Dispose()
}

function Draw-Btn($g, [float]$x, [float]$y, [float]$w, [float]$h, [string]$text, [string]$bg='#2563EB', [string]$fg='#FFFFFF') {
    $b = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($bg))
    $g.FillRectangle($b, $x, $y, $w, $h)
    $f = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Bold)
    $tb = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($fg))
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment='Center'; $sf.LineAlignment='Center'
    $g.DrawString($text, $f, $tb, (New-Object System.Drawing.RectangleF($x, $y, $w, $h)), $sf)
    $b.Dispose(); $f.Dispose(); $tb.Dispose(); $sf.Dispose()
}

# ==================== 12. UI ĐẶT SÂN TRỰC TUYẾN (GRID LỊCH SÂN) ====================
$u = New-UiFrame 'ĐẶT SÂN TRỰC TUYẾN & TRA CỨU SÂN TRỐNG' 'Đặt sân trực tuyến'; $g = $u.g
Draw-Card $g 275 80 1135 72
Draw-Txt $g 'Ngày đá: [ 25/04/2026 ]     Loại sân: [ Bóng đá 5 người ▼ ]     Khung giờ: [ Tất cả ▼ ]' 295 104 11.5 $true '#1E293B'
Draw-Btn $g 1240 96 150 40 'Tìm sân trống' '#2563EB'

Draw-Card $g 275 170 760 635
Draw-Txt $g 'LỊCH SÂN THEO KHUNG GIỜ (25/04/2026)' 295 186 12 $true '#1E3A8A'
Draw-Txt $g '■ Trống (Xanh lá)    ■ Đã đặt cọc (Xanh dương)    ■ Lịch giải đấu (Tím)    ■ Bảo trì (Xám)' 295 215 9.5 $false '#475569'

$slots = @('06:00-07:30', '07:30-09:00', '16:00-17:30', '17:30-19:00', '19:00-20:30', '20:30-22:00')
$fields = @('Sân 5A', 'Sân 5B', 'Sân 5C', 'Sân 5D')
$matrix = @(
    @('T','T','D','T'),
    @('T','D','T','T'),
    @('D','T','G','T'),
    @('D','D','G','T'),
    @('D','T','D','B'),
    @('T','T','T','B')
)
for ($c = 0; $c -lt 4; $c++) {
    Draw-Card $g (425 + $c * 148) 250 140 38 '#E2E8F0' '#94A3B8'
    Draw-Txt $g $fields[$c] (465 + $c * 148) 259 10.5 $true '#0F172A'
}
for ($r = 0; $r -lt 6; $r++) {
    $ry = 296 + $r * 78
    Draw-Card $g 295 $ry 122 68 '#F8FAFC' '#CBD5E1'
    Draw-Txt $g $slots[$r] 305 ($ry + 24) 9.8 $true '#334155'
    for ($c = 0; $c -lt 4; $c++) {
        $st = $matrix[$r][$c]
        $bg = switch ($st) { 'T' {'#DCFCE7'} 'D' {'#DBEAFE'} 'G' {'#F3E8FF'} 'B' {'#E5E7EB'} }
        $bd = switch ($st) { 'T' {'#16A34A'} 'D' {'#2563EB'} 'G' {'#9333EA'} 'B' {'#6B7280'} }
        $lb = switch ($st) { 'T' {"Trống`n250k/350k"} 'D' {"Đã đặt`nFC 24TH"} 'G' {"Giải đấu`nBảng A"} 'B' {"Bảo trì`nsân"} }
        Draw-Card $g (425 + $c * 148) $ry 140 68 $bg $bd
        Draw-Txt $g $lb (440 + $c * 148) ($ry + 14) 9.5 $true '#111827'
    }
}

# Booking side panel
Draw-Card $g 1055 170 355 635
Draw-Txt $g 'PHIẾU ĐẶT SÂN MỚI' 1075 190 12.5 $true '#1E3A8A'
Draw-Txt $g 'Sân đã chọn:  Sân 5B (Bóng đá 5 người)' 1075 240 10.5 $true
Draw-Txt $g 'Ngày đá:        25/04/2026' 1075 275 10.5 $false
Draw-Txt $g 'Khung giờ:      19:00 - 20:30 (Cao điểm)' 1075 310 10.5 $false
Draw-Txt $g 'Khách hàng:    Nguyễn Minh Tuấn' 1075 355 10.5 $false
Draw-Txt $g 'Số điện thoại:  0912.345.678' 1075 390 10.5 $false
Draw-Card $g 1075 435 315 145 '#EFF6FF' '#93C5FD'
Draw-Txt $g 'Giá thuê sân:         350.000 VNĐ' 1090 452 10.5 $false
Draw-Txt $g 'Cọc tối thiểu (30%): 105.000 VNĐ' 1090 488 11 $true '#1D4ED8'
Draw-Txt $g 'Giữ chỗ tự động:     15 phút' 1090 526 10 $false '#475569'
Draw-Btn $g 1075 610 315 48 'XÁC NHẬN ĐẶT SÂN & LẤY MÃ QR' '#16A34A'
Draw-Btn $g 1075 675 315 42 'Hủy chọn' '#64748B'

$u.bmp.Save((Join-Path $OutDir '12_ui_datsan.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

# ==================== 13. UI NHẬN SÂN & THANH TOÁN HÓA ĐƠN ====================
$u = New-UiFrame 'NHẬN SÂN (CHECK-IN), DỊCH VỤ ĐI KÈM & THANH TOÁN' 'Nhận sân & Thanh toán'; $g = $u.g
Draw-Card $g 275 80 540 725
Draw-Txt $g 'DANH SÁCH CA SÂN ĐANG HOẠT ĐỘNG (25/04/2026)' 295 100 12 $true '#1E3A8A'
$activeRows = @(
    @('PDS-0012', 'Sân 5A | 17:30-19:00', 'Nguyễn Minh Tuấn', 'Đang đá', '#DCFCE7'),
    @('PDS-0015', 'Sân 5B | 17:30-19:00', 'Trần Hoàng Nam', 'Đang đá', '#DCFCE7'),
    @('PDS-0018', 'Sân 5C | 19:00-20:30', 'Lê Quốc Bảo', 'Đã cọc - Chờ nhận', '#FEF9C3'),
    @('PDS-0021', 'Sân 7A | 19:00-20:30', 'FC Doanh Nghiệp', 'Đã cọc - Chờ nhận', '#FEF9C3')
)
for ($i = 0; $i -lt $activeRows.Count; $i++) {
    $ry = 148 + $i * 115
    Draw-Card $g 295 $ry 500 98 $activeRows[$i][4] '#94A3B8'
    Draw-Txt $g "$($activeRows[$i][0])  -  $($activeRows[$i][1])" 312 ($ry + 12) 11 $true '#0F172A'
    Draw-Txt $g "Khách: $($activeRows[$i][2])  |  Trạng thái: $($activeRows[$i][3])" 312 ($ry + 44) 10 $false '#334155'
    Draw-Btn $g 645 ($ry + 52) 135 34 'Mở hóa đơn' '#2563EB'
}

Draw-Card $g 835 80 575 725
Draw-Txt $g 'HÓA ĐƠN QUYẾT TOÁN - MÃ PHIẾU: PDS-0012' 855 100 12.5 $true '#1E3A8A'
Draw-Txt $g 'Sân 5A (17:30 - 19:00)  |  Khách: Nguyễn Minh Tuấn (0912.345.678)' 855 135 10.5 $false '#334155'
Draw-Btn $g 855 170 250 38 '+ Thêm nước / dụng cụ / trọng tài' '#0F766E'

$invRows = @(
    @('Nội dung', 'SL', 'Đơn giá', 'Thành tiền'),
    @('Thuê Sân 5A (Giờ cao điểm)', '1', '350.000', '350.000'),
    @('Nước suối đóng chai 500ml', '10', '10.000', '100.000'),
    @('Nước tăng lực thể thao', '6', '15.000', '90.000'),
    @('Thuê áo tập (bộ 5 áo)', '1', '30.000', '30.000')
)
for ($r = 0; $r -lt $invRows.Count; $r++) {
    $ry = 228 + $r * 46
    $bg = if ($r -eq 0) {'#E2E8F0'} else {'#FFFFFF'}
    Draw-Card $g 855 $ry 535 46 $bg '#CBD5E1'
    Draw-Txt $g $invRows[$r][0] 868 ($ry + 12) 10 ($r -eq 0)
    Draw-Txt $g $invRows[$r][1] 1125 ($ry + 12) 10 ($r -eq 0)
    Draw-Txt $g $invRows[$r][2] 1185 ($ry + 12) 10 ($r -eq 0)
    Draw-Txt $g $invRows[$r][3] 1295 ($ry + 12) 10 ($r -eq 0)
}
Draw-Card $g 855 480 535 170 '#F8FAFC' '#94A3B8'
Draw-Txt $g 'Tổng tiền sân + dịch vụ:                  570.000 VNĐ' 875 498 11 $false
Draw-Txt $g 'Tiền đã đặt cọc trước:                   - 100.000 VNĐ' 875 535 11 $false '#15803D'
Draw-Txt $g 'CÒN PHẢI THANH TOÁN:               470.000 VNĐ' 875 578 13 $true '#B91C1C'
Draw-Txt $g 'Hình thức: (•) Chuyển khoản QR    ( ) Tiền mặt' 875 618 10.5 $false
Draw-Btn $g 855 685 260 48 'XÁC NHẬN THANH TOÁN' '#16A34A'
Draw-Btn $g 1135 685 255 48 'IN HÓA ĐƠN (PDF)' '#1E3A8A'

$u.bmp.Save((Join-Path $OutDir '13_ui_thanhtoan.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

# ==================== 14. UI QUẢN LÝ GIẢI ĐẤU & BẢNG XẾP HẠNG ====================
$u = New-UiFrame 'QUẢN LÝ GIẢI ĐẤU, LỊCH THI ĐẤU & BẢNG XẾP HẠNG TỰ ĐỘNG' 'Lịch thi đấu & BXH'; $g = $u.g
Draw-Card $g 275 80 1135 76
Draw-Txt $g 'Giải đấu: [ Cúp Bóng Đá Sinh Viên Long An 2026 ▼ ]   Thể thức: Chia bảng + Loại trực tiếp   (16 đội)' 295 106 11.5 $true '#1E3A8A'
Draw-Btn $g 1215 98 175 40 '+ Xếp trận đấu mới' '#7E22CE'

# Matches list
Draw-Card $g 275 175 555 630
Draw-Txt $g 'LỊCH THI ĐẤU & CẬP NHẬT TỶ SỐ - BẢNG A' 295 192 11.5 $true '#0F172A'
$matches = @(
    @('Vòng 1 | 20/04 18:00 | Sân 5A', 'FC Công Nghệ 24TH   3 - 1   FC Kinh Tế K24', 'Đã kết thúc'),
    @('Vòng 1 | 20/04 18:00 | Sân 5B', 'FC Xây Dựng           2 - 2   FC Quản Trị', 'Đã kết thúc'),
    @('Vòng 2 | 22/04 19:00 | Sân 5A', 'FC Công Nghệ 24TH   2 - 0   FC Xây Dựng', 'Đã kết thúc'),
    @('Vòng 2 | 22/04 19:00 | Sân 5B', 'FC Kinh Tế K24        1 - 2   FC Quản Trị', 'Đã kết thúc'),
    @('Vòng 3 | 25/04 18:00 | Sân 5C', 'FC Công Nghệ 24TH   vs      FC Quản Trị', 'Sắp diễn ra')
)
for ($i = 0; $i -lt $matches.Count; $i++) {
    $ry = 232 + $i * 108
    $bg = if ($matches[$i][2] -eq 'Sắp diễn ra') {'#FEF9C3'} else {'#F8FAFC'}
    Draw-Card $g 295 $ry 515 94 $bg '#CBD5E1'
    Draw-Txt $g $matches[$i][0] 310 ($ry + 10) 9.5 $false '#475569'
    Draw-Txt $g $matches[$i][1] 310 ($ry + 36) 11 $true '#0F172A'
    Draw-Btn $g 685 ($ry + 50) 112 32 'Nhập tỷ số' '#2563EB'
}

# Standings table
Draw-Card $g 850 175 560 630
Draw-Txt $g 'BẢNG XẾP HẠNG TỰ ĐỘNG - BẢNG A' 870 192 11.5 $true '#15803D'
$bxh = @(
    @('Hạng', 'Đội bóng', 'Trận', 'T-H-B', 'HS', 'Điểm'),
    @('1', 'FC Công Nghệ 24TH', '2', '2-0-0', '+4', '6'),
    @('2', 'FC Quản Trị', '2', '1-1-0', '+1', '4'),
    @('3', 'FC Xây Dựng', '2', '0-1-1', '-2', '1'),
    @('4', 'FC Kinh Tế K24', '2', '0-0-2', '-3', '0')
)
for ($r = 0; $r -lt $bxh.Count; $r++) {
    $ry = 235 + $r * 54
    $bg = if ($r -eq 0) {'#1E3A8A'} elseif ($r -le 2) {'#DCFCE7'} else {'#FFFFFF'}
    $fg = if ($r -eq 0) {'#FFFFFF'} else {'#0F172A'}
    Draw-Card $g 870 $ry 520 54 $bg '#CBD5E1'
    Draw-Txt $g $bxh[$r][0] 885 ($ry + 16) 10.5 $true $fg
    Draw-Txt $g $bxh[$r][1] 945 ($ry + 16) 10.5 ($r -le 1) $fg
    Draw-Txt $g $bxh[$r][2] 1165 ($ry + 16) 10.5 $false $fg
    Draw-Txt $g $bxh[$r][3] 1220 ($ry + 16) 10.5 $false $fg
    Draw-Txt $g $bxh[$r][4] 1290 ($ry + 16) 10.5 $false $fg
    Draw-Txt $g $bxh[$r][5] 1340 ($ry + 16) 11 $true $fg
}
Draw-Txt $g '* Ghi chú: 2 đội dẫn đầu bảng (nền xanh) giành quyền vào Tứ kết.' 870 530 10 $false '#15803D'
Draw-Txt $g '* Quy tắc xếp hạng: Điểm (3/1/0) -> Hiệu số -> Bàn thắng -> Fair-play.' 870 560 10 $false '#475569'

$u.bmp.Save((Join-Path $OutDir '14_ui_giaidau.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

# ==================== 15. UI THỐNG KÊ DOANH THU & BÁO CÁO ====================
$u = New-UiFrame 'THỐNG KÊ DOANH THU & HIỆU SUẤT KHAI THÁC SÂN' 'Thống kê báo cáo'; $g = $u.g
# 4 KPI cards
$kpis = @(
    @('TỔNG DOANH THU THÁNG 04', '142.500.000 VNĐ', '+18.4% so với tháng trước', '#1D4ED8'),
    @('DOANH THU TIỀN SÂN', '98.200.000 VNĐ', '312 lượt đặt thành công', '#0F766E'),
    @('DỊCH VỤ & LỆ PHÍ GIẢI', '44.300.000 VNĐ', '2 giải đấu đang tổ chức', '#7E22CE'),
    @('TỶ LỆ LẤP ĐẦY GIỜ VÀNG', '91.5%', 'Khung 17:30 - 21:00', '#B45309')
)
for ($i = 0; $i -lt 4; $i++) {
    $kx = 275 + $i * 288
    Draw-Card $g $kx 80 272 130 '#FFFFFF' '#CBD5E1'
    Draw-Txt $g $kpis[$i][0] ($kx + 16) 94 9.5 $true '#475569'
    Draw-Txt $g $kpis[$i][1] ($kx + 16) 125 16 $true $kpis[$i][3]
    Draw-Txt $g $kpis[$i][2] ($kx + 16) 168 9.5 $false '#64748B'
}

# Bar chart card
Draw-Card $g 275 232 1135 570
Draw-Txt $g 'BIỂU ĐỒ DOANH THU 6 THÁNG GẦN NHẤT (ĐƠN VỊ: TRIỆU VNĐ)' 300 252 12.5 $true '#0F172A'
Draw-Btn $g 1220 248 165 36 'Xuất Excel / PDF' '#16A34A'

$months = @('Tháng 11', 'Tháng 12', 'Tháng 01', 'Tháng 02', 'Tháng 03', 'Tháng 04')
$vals   = @(96, 118, 125, 108, 120, 142.5)
$pAxis = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#94A3B8'), 2)
$g.DrawLine($pAxis, 340, 710, 1340, 710)
$g.DrawLine($pAxis, 340, 320, 340, 710)
$pAxis.Dispose()

for ($i = 0; $i -lt 6; $i++) {
    $bx = 400 + $i * 155
    $bh = [int]($vals[$i] * 2.4)
    $by = 710 - $bh
    $bCol = if ($i -eq 5) {'#1D4ED8'} else {'#60A5FA'}
    $br = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($bCol))
    $g.FillRectangle($br, $bx, $by, 82, $bh)
    $br.Dispose()
    Draw-Txt $g "$($vals[$i]) tr" ($bx + 12) ($by - 26) 10.5 $true '#0F172A'
    Draw-Txt $g $months[$i] ($bx + 8) 722 10.5 $true '#334155'
}

$u.bmp.Save((Join-Path $OutDir '15_ui_thongke.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

Write-Output "GENERATED 4 UI MOCKUPS IN $OutDir"
