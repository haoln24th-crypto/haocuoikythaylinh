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

function Draw-Title($g, [int]$W, [string]$title) {
    $font = New-Object System.Drawing.Font('Segoe UI', 15.5, [System.Drawing.FontStyle]::Bold)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'
    $g.DrawString($title, $font, $brush, (New-Object System.Drawing.RectangleF(0, 14, $W, 34)), $sf)
    $font.Dispose(); $brush.Dispose(); $sf.Dispose()
}

function Draw-Actor($g, [float]$cx, [float]$cy, [string]$label) {
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#1E3A8A'), 2.5)
    $g.DrawEllipse($pen, $cx - 14, $cy - 45, 28, 28)
    $g.DrawLine($pen, $cx, $cy - 17, $cx, $cy + 18)
    $g.DrawLine($pen, $cx - 22, $cy - 6, $cx + 22, $cy - 6)
    $g.DrawLine($pen, $cx, $cy + 18, $cx - 18, $cy + 46)
    $g.DrawLine($pen, $cx, $cy + 18, $cx + 18, $cy + 46)
    $font = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Bold)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'
    $g.DrawString($label, $font, $brush, (New-Object System.Drawing.RectangleF(([float]($cx-85)), ([float]($cy+50)), 170, 42)), $sf)
    $pen.Dispose(); $font.Dispose(); $brush.Dispose(); $sf.Dispose()
}

function Draw-UseCase($g, [float]$x, [float]$y, [float]$w, [float]$h, [string]$text, [string]$fillHex = '#EFF6FF') {
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($fillHex))
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#2563EB'), 2)
    $g.FillEllipse($brush, $x, $y, $w, $h)
    $g.DrawEllipse($pen, $x, $y, $w, $h)
    $font = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Regular)
    $tb = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#111827'))
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString($text, $font, $tb, (New-Object System.Drawing.RectangleF(([float]($x+8)), ([float]($y+4)), ([float]($w-16)), ([float]($h-8)))), $sf)
    $brush.Dispose(); $pen.Dispose(); $font.Dispose(); $tb.Dispose(); $sf.Dispose()
}

function Draw-Line($g, [float]$x1, [float]$y1, [float]$x2, [float]$y2, [string]$colorHex = '#475569', [bool]$dashed = $false, [bool]$arrow = $false, [string]$label = '') {
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml($colorHex), 1.8)
    if ($dashed) { $pen.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash }
    if ($arrow) { $pen.CustomEndCap = New-Object System.Drawing.Drawing2D.AdjustableArrowCap(5, 7, $true) }
    $g.DrawLine($pen, $x1, $y1, $x2, $y2)
    if ($label -ne '') {
        $mx = ($x1 + $x2) / 2; $my = ($y1 + $y2) / 2 - 12
        $font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Italic)
        $sz = $g.MeasureString($label, $font)
        $bg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(240, 255, 255, 255))
        $tb = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1E293B'))
        $g.FillRectangle($bg, $mx - $sz.Width/2 - 2, $my - $sz.Height/2, $sz.Width + 4, $sz.Height)
        $g.DrawString($label, $font, $tb, $mx - $sz.Width/2, $my - $sz.Height/2)
        $font.Dispose(); $bg.Dispose(); $tb.Dispose()
    }
    $pen.Dispose()
}

# ==================== 6. USE CASE TỔNG QUÁT ====================
$c = New-Canvas 1560 940; $g = $c.g
Draw-Title $g 1560 'BIỂU ĐỒ USE CASE TỔNG QUÁT - HỆ THỐNG QUẢN LÝ ĐẶT SÂN VÀ GIẢI ĐẤU THỂ THAO'

# System boundary
$bPen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#1E3A8A'), 2.5)
$g.DrawRectangle($bPen, 310, 65, 940, 840)
$bFont = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$bBrush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1E3A8A'))
$g.DrawString('Hệ thống quản lý đặt sân và giải đấu thể thao', $bFont, $bBrush, 330, 74)
$bPen.Dispose(); $bFont.Dispose(); $bBrush.Dispose()

# Actors
Draw-Actor $g 140 310 "Khách hàng /`nĐội trưởng"
Draw-Actor $g 1420 260 "Nhân viên`ntrực sân"
Draw-Actor $g 1420 650 "Quản trị viên /`nBan tổ chức"

# Use Cases
$ucs = @(
    @{ id='uc1'; x=430; y=115; w=280; h=56; t='UC01: Đăng ký / Đăng nhập' },
    @{ id='uc2'; x=430; y=190; w=280; h=56; t='UC02: Tra cứu sân trống & bảng giá' },
    @{ id='uc3'; x=430; y=265; w=280; h=56; t='UC03: Đặt sân & đặt cọc' },
    @{ id='uc4'; x=430; y=340; w=280; h=56; t='UC04: Đổi lịch / Hủy lịch đặt sân' },
    @{ id='uc5'; x=430; y=415; w=280; h=56; t='UC05: Đăng ký đội bóng tham gia giải' },
    @{ id='uc6'; x=430; y=490; w=280; h=56; t='UC06: Xem lịch thi đấu & BXH giải' },

    @{ id='uc7'; x=850; y=155; w=300; h=56; t='UC07: Xác nhận cọc & Check-in sân' },
    @{ id='uc8'; x=850; y=245; w=300; h=56; t='UC08: Ghi nhận dịch vụ & Thanh toán' },
    @{ id='uc9'; x=850; y=335; w=300; h=56; t='UC09: Cập nhật tỷ số & Thẻ phạt' },

    @{ id='uc10'; x=850; y=475; w=300; h=56; t='UC10: Quản lý sân, khung giờ & giá' },
    @{ id='uc11'; x=850; y=560; w=300; h=56; t='UC11: Tạo giải đấu & Duyệt đội' },
    @{ id='uc12'; x=850; y=645; w=300; h=56; t='UC12: Chia bảng & Xếp lịch thi đấu' },
    @{ id='uc13'; x=850; y=730; w=300; h=56; t='UC13: Thống kê doanh thu & Báo cáo' },
    @{ id='uc14'; x=850; y=815; w=300; h=56; t='UC14: Quản lý tài khoản & Phân quyền' }
)
foreach ($u in $ucs) { Draw-UseCase $g $u.x $u.y $u.w $u.h $u.t }

# Customer associations
foreach ($idx in 0..5) { Draw-Line $g 175 310 $ucs[$idx].x ($ucs[$idx].y + 28) '#15803D' }
# Staff associations
Draw-Line $g 1385 260 ($ucs[0].x + $ucs[0].w) ($ucs[0].y + 28) '#C2410C'
Draw-Line $g 1385 260 ($ucs[2].x + $ucs[2].w) ($ucs[2].y + 28) '#C2410C'
foreach ($idx in 6..8) { Draw-Line $g 1385 260 ($ucs[$idx].x + $ucs[$idx].w) ($ucs[$idx].y + 28) '#C2410C' }
# Admin associations
foreach ($idx in 8..13) { Draw-Line $g 1385 650 ($ucs[$idx].x + $ucs[$idx].w) ($ucs[$idx].y + 28) '#7E22CE' }

$c.bmp.Save((Join-Path $OutDir '06_usecase_tong_quat.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

# ==================== 7. USE CASE CHI TIẾT (ĐẶT SÂN & THANH TOÁN) ====================
$c = New-Canvas 1500 780; $g = $c.g
Draw-Title $g 1500 'BIỂU ĐỒ USE CASE CHI TIẾT - PHÂN HỆ ĐẶT SÂN VÀ THANH TOÁN'

$bPen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#1E3A8A'), 2.5)
$g.DrawRectangle($bPen, 280, 70, 940, 660)
$bPen.Dispose()

Draw-Actor $g 130 330 "Khách hàng /`nĐội trưởng"
Draw-Actor $g 1360 330 "Nhân viên`ntrực sân"

Draw-UseCase $g 360 150 250 62 'Đặt sân thể thao' '#DBEAFE'
Draw-UseCase $g 360 360 250 62 'Đổi / Hủy lịch đặt sân' '#DBEAFE'
Draw-UseCase $g 360 560 250 62 'Thanh toán hóa đơn' '#DBEAFE'

Draw-UseCase $g 840 100 280 58 'Kiểm tra sân trống & chống trùng' '#FEF9C3'
Draw-UseCase $g 840 205 280 58 'Tính giá theo khung giờ & cọc' '#FEF9C3'
Draw-UseCase $g 840 315 280 58 'Kiểm tra mốc thời gian hoàn cọc' '#FEF9C3'
Draw-UseCase $g 840 430 280 58 'Giải phóng khung giờ sân trống' '#FEF9C3'
Draw-UseCase $g 840 540 280 58 'Thêm dịch vụ đi kèm (nước/vợt)' '#DCFCE7'
Draw-UseCase $g 840 640 280 58 'Xuất / In hóa đơn thanh toán' '#FEF9C3'

Draw-Line $g 165 320 360 181 '#15803D'
Draw-Line $g 165 330 360 391 '#15803D'
Draw-Line $g 1325 320 610 181 '#C2410C'
Draw-Line $g 1325 330 610 391 '#C2410C'
Draw-Line $g 1325 345 610 591 '#C2410C'

Draw-Line $g 610 175 840 129 '#2563EB' $true $true '<<include>>'
Draw-Line $g 610 190 840 234 '#2563EB' $true $true '<<include>>'
Draw-Line $g 610 385 840 344 '#2563EB' $true $true '<<include>>'
Draw-Line $g 610 400 840 459 '#2563EB' $true $true '<<include>>'
Draw-Line $g 840 569 610 585 '#15803D' $true $true '<<extend>>'
Draw-Line $g 610 600 840 669 '#2563EB' $true $true '<<include>>'

$c.bmp.Save((Join-Path $OutDir '07_usecase_chi_tiet_datsan.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

# ==================== 8. ACTIVITY DIAGRAM (SWIMLANE - ĐẶT SÂN) ====================
$c = New-Canvas 1500 940; $g = $c.g
Draw-Title $g 1500 'BIỂU ĐỒ HOẠT ĐỘNG (ACTIVITY DIAGRAM) - QUY TRÌNH ĐẶT SÂN VÀ XÁC NHẬN CỌC'

# 3 Swimlanes
$lanePen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#64748B'), 2)
$hdrBrush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#E2E8F0'))
$hdrFont = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$txtB = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
$sfC = New-Object System.Drawing.StringFormat; $sfC.Alignment = 'Center'; $sfC.LineAlignment = 'Center'

$lanes = @('KHÁCH HÀNG / ĐỘI TRƯỞNG', 'HỆ THỐNG', 'NHÂN VIÊN TRỰC SÂN')
for ($i = 0; $i -lt 3; $i++) {
    $lx = 60 + $i * 460
    $g.FillRectangle($hdrBrush, $lx, 65, 460, 44)
    $g.DrawRectangle($lanePen, $lx, 65, 460, 840)
    $g.DrawLine($lanePen, $lx, 109, $lx + 460, 109)
    $g.DrawString($lanes[$i], $hdrFont, $txtB, (New-Object System.Drawing.RectangleF($lx, 65, 460, 44)), $sfC)
}
$lanePen.Dispose(); $hdrBrush.Dispose(); $hdrFont.Dispose(); $txtB.Dispose(); $sfC.Dispose()

function Draw-ActBox($g, [float]$cx, [float]$cy, [float]$w, [float]$h, [string]$text, [string]$fill='#DBEAFE') {
    $x = $cx - $w/2; $y = $cy - $h/2; $r = 18
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddArc($x, $y, $r, $r, 180, 90); $p.AddArc($x+$w-$r, $y, $r, $r, 270, 90)
    $p.AddArc($x+$w-$r, $y+$h-$r, $r, $r, 0, 90); $p.AddArc($x, $y+$h-$r, $r, $r, 90, 90); $p.CloseFigure()
    $b = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($fill))
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#1D4ED8'), 2)
    $f = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Regular)
    $tb = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#111827'))
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment='Center'; $sf.LineAlignment='Center'
    $g.FillPath($b, $p); $g.DrawPath($pen, $p)
    $g.DrawString($text, $f, $tb, (New-Object System.Drawing.RectangleF(([float]($x+6)), ([float]($y+4)), ([float]($w-12)), ([float]($h-8)))), $sf)
    $p.Dispose(); $b.Dispose(); $pen.Dispose(); $f.Dispose(); $tb.Dispose(); $sf.Dispose()
}

function Draw-Diamond($g, [float]$cx, [float]$cy, [float]$rx, [float]$ry, [string]$text) {
    $pts = @(
        (New-Object System.Drawing.PointF($cx, ($cy - $ry))),
        (New-Object System.Drawing.PointF(($cx + $rx), $cy)),
        (New-Object System.Drawing.PointF($cx, ($cy + $ry))),
        (New-Object System.Drawing.PointF(($cx - $rx), $cy))
    )
    $b = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#FEF9C3'))
    $pen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#A16207'), 2)
    $f = New-Object System.Drawing.Font('Segoe UI', 9.5, [System.Drawing.FontStyle]::Bold)
    $tb = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#111827'))
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment='Center'; $sf.LineAlignment='Center'
    $g.FillPolygon($b, $pts); $g.DrawPolygon($pen, $pts)
    $g.DrawString($text, $f, $tb, (New-Object System.Drawing.RectangleF(([float]($cx-$rx+8)), ([float]($cy-$ry+8)), ([float](2*$rx-16)), ([float](2*$ry-16)))), $sf)
    $b.Dispose(); $pen.Dispose(); $f.Dispose(); $tb.Dispose(); $sf.Dispose()
}

# Start node
$blk = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Black)
$g.FillEllipse($blk, 278, 128, 24, 24)

Draw-ActBox $g 290 215 310 56 'Chọn ngày, loại sân & khung giờ' '#DCFCE7'
Draw-ActBox $g 750 215 320 62 'Kiểm tra lịch trống (Phiếu đặt & Lịch giải)' '#DBEAFE'
Draw-Diamond $g 750 340 120 48 'Sân còn trống?'
Draw-ActBox $g 750 465 320 62 'Tính tiền sân & tiền cọc (30%), tạo phiếu giữ chỗ' '#DBEAFE'
Draw-ActBox $g 290 465 310 56 'Xác nhận đặt & chuyển khoản cọc' '#DCFCE7'
Draw-ActBox $g 1210 585 310 62 'Kiểm tra giao dịch & xác nhận đã thu cọc' '#FFEDD5'
Draw-Diamond $g 750 680 120 46 'Hợp lệ trong 15p?'
Draw-ActBox $g 750 795 340 58 'Khóa cứng khung giờ, gửi mã phiếu đặt sân' '#DBEAFE'
Draw-ActBox $g 1210 795 300 56 'Hủy phiếu tạm & mở lại sân trống' '#FEE2E2'

# End nodes
$endPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2.5)
$g.DrawEllipse($endPen, 736, 862, 28, 28); $g.FillEllipse($blk, 742, 868, 16, 16)
$g.DrawEllipse($endPen, 1196, 862, 28, 28); $g.FillEllipse($blk, 1202, 868, 16, 16)
$blk.Dispose(); $endPen.Dispose()

# Arrows
Draw-Line $g 290 152 290 187 '#111827' $false $true ''
Draw-Line $g 445 215 590 215 '#111827' $false $true ''
Draw-Line $g 750 246 750 292 '#111827' $false $true ''
Draw-Line $g 630 340 290 243 '#B91C1C' $false $true '[Không - Chọn giờ khác]'
Draw-Line $g 750 388 750 434 '#15803D' $false $true '[Có]'
Draw-Line $g 590 465 445 465 '#111827' $false $true ''
Draw-Line $g 290 493 1055 585 '#111827' $false $true 'Gửi thông tin cọc'
Draw-Line $g 1055 615 870 680 '#111827' $false $true ''
Draw-Line $g 750 726 750 766 '#15803D' $false $true '[Đạt]'
Draw-Line $g 870 680 1210 767 '#B91C1C' $false $true '[Quá hạn / Không đạt]'
Draw-Line $g 750 824 750 862 '#111827' $false $true ''
Draw-Line $g 1210 823 1210 862 '#111827' $false $true ''

$c.bmp.Save((Join-Path $OutDir '08_activity_datsan.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

# ==================== 9. SEQUENCE DIAGRAM (ĐẶT SÂN) ====================
$c = New-Canvas 1540 860; $g = $c.g
Draw-Title $g 1540 'BIỂU ĐỒ TUẦN TỰ (SEQUENCE DIAGRAM) - CA SỬ DỤNG ĐẶT SÂN THỂ THAO'

$objs = @(
    @{ x=160;  lbl=":Khách hàng"; fill='#DCFCE7' },
    @{ x=470;  lbl=":DatSanUI"; fill='#DBEAFE' },
    @{ x=780;  lbl=":DatSanController"; fill='#E0E7FF' },
    @{ x=1090; lbl=":SanTheThao"; fill='#FEF9C3' },
    @{ x=1380; lbl=":PhieuDatSan"; fill='#FEF9C3' }
)

$dashPen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#64748B'), 1.8)
$dashPen.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
$boxPen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#1E3A8A'), 2)
$fObj = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Bold)
$tb = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
$sf = New-Object System.Drawing.StringFormat; $sf.Alignment='Center'; $sf.LineAlignment='Center'

foreach ($o in $objs) {
    $b = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($o.fill))
    $g.FillRectangle($b, $o.x - 95, 75, 190, 48)
    $g.DrawRectangle($boxPen, $o.x - 95, 75, 190, 48)
    $g.DrawString($o.lbl, $fObj, $tb, (New-Object System.Drawing.RectangleF(([float]($o.x-95)), 75, 190, 48)), $sf)
    $g.DrawLine($dashPen, $o.x, 123, $o.x, 815)
    $b.Dispose()
}
$dashPen.Dispose(); $boxPen.Dispose(); $fObj.Dispose(); $tb.Dispose(); $sf.Dispose()

# Activation bars
$actB = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#93C5FD'))
$actP = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#1D4ED8'), 1.5)
$g.FillRectangle($actB, 463, 155, 14, 610); $g.DrawRectangle($actP, 463, 155, 14, 610)
$g.FillRectangle($actB, 773, 195, 14, 540); $g.DrawRectangle($actP, 773, 195, 14, 540)
$g.FillRectangle($actB, 1083, 235, 14, 110); $g.DrawRectangle($actP, 1083, 235, 14, 110)
$g.FillRectangle($actB, 1373, 470, 14, 155); $g.DrawRectangle($actP, 1373, 470, 14, 155)
$actB.Dispose(); $actP.Dispose()

# Messages
Draw-Line $g 160 165 463 165 '#111827' $false $true '1. Chọn ngày, sân, khung giờ'
Draw-Line $g 477 205 773 205 '#111827' $false $true '2. kiemTraSanTrong(maSan, ngay, maKG)'
Draw-Line $g 787 245 1083 245 '#111827' $false $true '3. layThongTinVaGia(maSan, maKG)'
Draw-Line $g 1083 305 787 305 '#475569' $true $true '4. traVeThongTinSan(giaSan, trangThai)'
Draw-Line $g 787 355 1380 355 '#111827' $false $true '5. kiemTraTrungLich(maSan, ngay, maKG)'
Draw-Line $g 1380 400 787 400 '#475569' $true $true '6. ketQuaTrong (true / false)'

# ALT Frame
$altPen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#7E22CE'), 2)
$altDash = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#7E22CE'), 1.5); $altDash.DashStyle = 'Dash'
$g.DrawRectangle($altPen, 110, 425, 1340, 355)
$g.DrawLine($altDash, 110, 645, 1450, 645)
$fAlt = New-Object System.Drawing.Font('Segoe UI', 10, [System.Drawing.FontStyle]::Bold)
$bAlt = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#7E22CE'))
$g.DrawString('alt  [Sân còn trống]', $fAlt, $bAlt, 122, 432)
$g.DrawString('[Sân đã bị đặt hoặc trùng lịch giải]', $fAlt, $bAlt, 122, 652)
$altPen.Dispose(); $altDash.Dispose(); $fAlt.Dispose(); $bAlt.Dispose()

Draw-Line $g 787 485 1373 485 '#15803D' $false $true '7. taoPhieuDatSan(maND, maSan, ngay, maKG, tienCoc)'
Draw-Line $g 1373 550 787 550 '#15803D' $true $true '8. luuThanhCong(maPhieu)'
Draw-Line $g 773 585 477 585 '#15803D' $true $true '9. traVePhieuDat(maPhieu, tienCoc)'
Draw-Line $g 463 620 160 620 '#15803D' $true $true '10. Hiển thị mã phiếu & hướng dẫn cọc'

Draw-Line $g 773 695 477 695 '#B91C1C' $true $true '11. baoLoiTrungLich()'
Draw-Line $g 463 740 160 740 '#B91C1C' $true $true '12. Thông báo sân đã bận, gợi ý khung giờ trống khác'

$c.bmp.Save((Join-Path $OutDir '09_sequence_datsan.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

# ==================== 10. CLASS DIAGRAM ====================
$c = New-Canvas 1680 1080; $g = $c.g
Draw-Title $g 1680 'BIỂU ĐỒ LỚP (CLASS DIAGRAM) - HỆ THỐNG QUẢN LÝ ĐẶT SÂN VÀ GIẢI ĐẤU THỂ THAO'

function Draw-Class($g, [float]$x, [float]$y, [float]$w, [string]$name, [string[]]$attrs, [string[]]$methods) {
    $hH = 32; $hA = 20 * $attrs.Count + 8; $hM = 20 * $methods.Count + 8
    $fillH = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1E3A8A'))
    $fillB = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#F8FAFC'))
    $pen   = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml('#1E3A8A'), 2)
    $g.FillRectangle($fillB, $x, $y + $hH, $w, $hA + $hM)
    $g.FillRectangle($fillH, $x, $y, $w, $hH)
    $g.DrawRectangle($pen, $x, $y, $w, $hH + $hA + $hM)
    $g.DrawLine($pen, $x, $y + $hH, $x + $w, $y + $hH)
    $g.DrawLine($pen, $x, $y + $hH + $hA, $x + $w, $y + $hH + $hA)

    $fH = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Bold)
    $fT = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Regular)
    $bW = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $bT = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment='Center'; $sf.LineAlignment='Center'
    $g.DrawString($name, $fH, $bW, (New-Object System.Drawing.RectangleF($x, $y, $w, $hH)), $sf)

    for ($i = 0; $i -lt $attrs.Count; $i++) { $g.DrawString($attrs[$i], $fT, $bT, $x + 7, $y + $hH + 4 + $i * 20) }
    for ($i = 0; $i -lt $methods.Count; $i++) { $g.DrawString($methods[$i], $fT, $bT, $x + 7, $y + $hH + $hA + 4 + $i * 20) }
    $fillH.Dispose(); $fillB.Dispose(); $pen.Dispose(); $fH.Dispose(); $fT.Dispose(); $bW.Dispose(); $bT.Dispose(); $sf.Dispose()
}

# Row 1
Draw-Class $g 35 70 250 'NguoiDung' @('- maND: int', '- hoTen: string', '- email: string', '- vaiTro: string') @('+ dangNhap(): bool', '+ capNhatHoSo(): void')
Draw-Class $g 370 70 275 'PhieuDatSan' @('- maPhieu: int', '- ngayDa: Date', '- tienSan: decimal', '- tienCoc: decimal', '- trangThai: string') @('+ kiemTraTrungLich(): bool', '+ tinhTienCoc(): decimal', '+ doiLich(): bool', '+ huyLich(): decimal')
Draw-Class $g 735 70 265 'HoaDon' @('- maHD: int', '- ngayLap: DateTime', '- tongTien: decimal', '- conLai: decimal') @('+ themDichVu(): void', '+ tinhTongThanhToan(): decimal', '+ xuatHoaDon(): void')
Draw-Class $g 1090 70 235 'ChiTietDichVu' @('- soLuong: int', '- donGia: decimal', '- thanhTien: decimal') @('+ tinhThanhTien(): decimal')
Draw-Class $g 1405 70 235 'DichVu' @('- maDV: int', '- tenDV: string', '- donGia: decimal', '- tonKho: int') @('+ capNhatTonKho(): void')

# Row 2
Draw-Class $g 370 400 275 'SanTheThao' @('- maSan: int', '- tenSan: string', '- loaiSan: string', '- giaThuong: decimal', '- giaCaoDiem: decimal') @('+ layGiaTheoGio(): decimal', '+ capNhatTrangThai(): void')
Draw-Class $g 735 400 265 'KhungGio' @('- maKG: int', '- gioBatDau: Time', '- gioKetThuc: Time', '- loaiGio: string') @('+ laGioCaoDiem(): bool')

# Row 3
Draw-Class $g 35 710 250 'DoiBong' @('- maDoi: int', '- tenDoi: string', '- soCauThu: int') @('+ dangKyGiai(): bool', '+ capNhatDanhSach(): void')
Draw-Class $g 370 710 275 'DangKyGiai' @('- maDK: int', '- bangDau: string', '- daNopLePhi: bool', '- trangThaiDuyet: string') @('+ duyetHoSo(): void')
Draw-Class $g 735 710 265 'GiaiDau' @('- maGiai: int', '- tenGiai: string', '- theThuc: string', '- lePhi: decimal') @('+ chiaBang(): void', '+ xepLichThiDau(): void')
Draw-Class $g 1090 710 250 'TranDau' @('- maTran: int', '- ngayThiDau: Date', '- tiSo1: int', '- tiSo2: int') @('+ capNhatTySo(): void')
Draw-Class $g 1415 710 225 'BangXepHang' @('- soTran: int', '- hieuSo: int', '- diem: int', '- xepHang: int') @('+ tinhLaiBXH(): void')

# Connectors
Draw-Line $g 285 150 370 150 '#334155' $false $false '1..*'
Draw-Line $g 645 150 735 150 '#334155' $false $false '1 : 0..1'
Draw-Line $g 1000 150 1090 150 '#1E3A8A' $false $false '1..*'
Draw-Line $g 1325 150 1405 150 '#334155' $false $false '1'
Draw-Line $g 505 400 505 290 '#334155' $false $false '1..*'
Draw-Line $g 735 460 645 250 '#334155' $false $false '1..*'
Draw-Line $g 160 230 160 710 '#334155' $false $false '1..*'
Draw-Line $g 285 785 370 785 '#334155' $false $false '1..*'
Draw-Line $g 735 785 645 785 '#334155' $false $false '1..*'
Draw-Line $g 1000 785 1090 785 '#1E3A8A' $false $false '1..*'
Draw-Line $g 1000 845 1415 845 '#1E3A8A' $false $false '1..*'
Draw-Line $g 645 495 1090 740 '#334155' $false $false '1..*'
Draw-Line $g 865 550 1160 710 '#334155' $false $false '1..*'

$c.bmp.Save((Join-Path $OutDir '10_class_diagram.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $c.bmp.Dispose()

Write-Output "GENERATED 5 UML DIAGRAMS IN $OutDir"
