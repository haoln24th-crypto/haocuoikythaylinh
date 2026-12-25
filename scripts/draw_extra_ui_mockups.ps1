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

    $bTop = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
    $g.FillRectangle($bTop, 0, 0, $W, 56)
    $fLogo = New-Object System.Drawing.Font('Segoe UI', 14, [System.Drawing.FontStyle]::Bold)
    $bW = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $g.DrawString('LONG AN SPORT ARENA  |  ' + $WindowTitle, $fLogo, $bW, 24, 15)
    $fUser = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Regular)
    $g.DrawString('Lê Nhật Hào (Admin)   [Đăng xuất]', $fUser, $bW, 1140, 18)

    $bSide = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#1E293B'))
    $g.FillRectangle($bSide, 0, 56, 250, $H - 56)
    $menus = @('Trang chủ', 'Quản lý sân & Giá', 'Khách hàng & Đội bóng', 'Đặt sân trực tuyến', 'Nhận sân & Thanh toán', 'Đổi / Hủy lịch', 'Quản lý giải đấu', 'Lịch thi đấu & BXH', 'Thống kê báo cáo', 'Tài khoản & Phân quyền')
    $fM = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Regular)
    $fMB = New-Object System.Drawing.Font('Segoe UI', 10.5, [System.Drawing.FontStyle]::Bold)
    $bAct = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#2563EB'))
    $bGray = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml('#CBD5E1'))
    for ($i = 0; $i -lt $menus.Count; $i++) {
        $my = 74 + $i * 50
        if ($menus[$i] -eq $ActiveMenu) {
            $g.FillRectangle($bAct, 12, $my, 226, 40)
            $g.DrawString($menus[$i], $fMB, $bW, 26, $my + 9)
        } else {
            $g.DrawString($menus[$i], $fM, $bGray, 26, $my + 9)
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
    $f = New-Object System.Drawing.Font('Segoe UI', 10.2, [System.Drawing.FontStyle]::Bold)
    $tb = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml($fg))
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment='Center'; $sf.LineAlignment='Center'
    $g.DrawString($text, $f, $tb, (New-Object System.Drawing.RectangleF($x, $y, $w, $h)), $sf)
    $b.Dispose(); $f.Dispose(); $tb.Dispose(); $sf.Dispose()
}

function Draw-Input($g, [float]$x, [float]$y, [float]$w, [string]$label, [string]$val) {
    Draw-Txt $g $label $x $y 10 $true '#334155'
    Draw-Card $g $x ($y + 24) $w 40 '#F8FAFC' '#94A3B8'
    Draw-Txt $g $val ($x + 12) ($y + 33) 10.5 $false '#0F172A'
}

function Draw-TableRows($g, [float]$x, [float]$y, [float]$w, [int[]]$colX, [object[]]$rows, [int]$rowH = 48) {
    for ($r = 0; $r -lt $rows.Count; $r++) {
        $ry = $y + $r * $rowH
        $bg = if ($r -eq 0) {'#1E3A8A'} elseif ($r % 2 -eq 1) {'#FFFFFF'} else {'#F8FAFC'}
        $fg = if ($r -eq 0) {'#FFFFFF'} else {'#0F172A'}
        Draw-Card $g $x $ry $w $rowH $bg '#CBD5E1'
        for ($c = 0; $c -lt $rows[$r].Count; $c++) {
            Draw-Txt $g $rows[$r][$c] ($x + $colX[$c]) ($ry + 14) 10 ($r -eq 0) $fg
        }
    }
}

# ==================== 16. UI ĐĂNG NHẬP / ĐĂNG KÝ ====================
$bmp = New-Object System.Drawing.Bitmap(1440, 820)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'ClearTypeGridFit'
$g.Clear([System.Drawing.ColorTranslator]::FromHtml('#0F172A'))
Draw-Card $g 160 95 1120 630 '#FFFFFF' '#334155'
# Left banner
Draw-Card $g 160 95 490 630 '#1E3A8A' '#1E3A8A'
Draw-Txt $g 'LONG AN SPORT ARENA' 210 190 22 $true '#FFFFFF'
Draw-Txt $g 'Hệ thống quản lý đặt sân' 210 245 15 $false '#BFDBFE'
Draw-Txt $g 'và tổ chức giải đấu thể thao' 210 275 15 $false '#BFDBFE'
Draw-Txt $g '✓ Tra cứu sân trống theo thời gian thực' 210 365 11.5 $false '#E2E8F0'
Draw-Txt $g '✓ Đặt cọc nhanh, tự động chống trùng lịch' 210 405 11.5 $false '#E2E8F0'
Draw-Txt $g '✓ Đăng ký đội & cập nhật BXH tự động' 210 445 11.5 $false '#E2E8F0'
Draw-Txt $g '✓ Thống kê doanh thu minh bạch tức thời' 210 485 11.5 $false '#E2E8F0'
# Right form
Draw-Btn $g 710 140 245 44 'ĐĂNG NHẬP' '#2563EB'
Draw-Btn $g 965 140 245 44 'ĐĂNG KÝ TÀI KHOẢN' '#E2E8F0' '#334155'
Draw-Input $g 710 225 500 'Email hoặc Số điện thoại (*)' 'haoln.24th@sv.dla.edu.vn'
Draw-Input $g 710 315 500 'Mật khẩu (*)' '••••••••••••••••'
Draw-Txt $g '[✓] Ghi nhớ đăng nhập' 710 405 10.5 $false '#334155'
Draw-Txt $g 'Quên mật khẩu?' 1090 405 10.5 $true '#2563EB'
Draw-Btn $g 710 455 500 48 'ĐĂNG NHẬP HỆ THỐNG' '#16A34A'
Draw-Card $g 710 535 500 130 '#F8FAFC' '#CBD5E1'
Draw-Txt $g 'Tự động điều hướng sau khi xác thực thành công:' 730 552 10 $true '#1E3A8A'
Draw-Txt $g '• Khách hàng / Đội trưởng  →  Trang chủ đặt sân & Giải đấu' 730 582 9.8 $false '#334155'
Draw-Txt $g '• Nhân viên trực sân         →  Màn hình Check-in & Hóa đơn' 730 608 9.8 $false '#334155'
Draw-Txt $g '• Quản trị viên / BTC         →  Dashboard Quản trị & Báo cáo' 730 634 9.8 $false '#334155'
$bmp.Save((Join-Path $OutDir '16_ui_dangnhap.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# ==================== 17. UI TRANG CHỦ ====================
$u = New-UiFrame 'TRANG CHỦ - ĐẶT SÂN NHANH & GIẢI ĐẤU NỔI BẬT' 'Trang chủ'; $g = $u.g
# Hero search banner
Draw-Card $g 275 80 1135 165 '#1E3A8A' '#1E3A8A'
Draw-Txt $g 'ĐẶT SÂN THỂ THAO TRỰC TUYẾN - KHÔNG LO TRÙNG LỊCH' 305 102 16 $true '#FFFFFF'
Draw-Txt $g 'Hệ thống 06 sân bóng đá mini 5 người, 02 sân 7 người và 04 sân cầu lông / pickleball chuẩn thi đấu' 305 135 11 $false '#BFDBFE'
Draw-Card $g 305 175 840 48 '#FFFFFF' '#FFFFFF'
Draw-Txt $g 'Ngày đá: 25/04/2026    |    Loại sân: Bóng đá 5 người ▼    |    Khung giờ: 18:00 - 21:00 ▼' 325 190 10.8 $true '#0F172A'
Draw-Btn $g 1165 175 215 48 'XEM SÂN TRỐNG NGAY' '#16A34A'

# Featured tournaments
Draw-Txt $g 'GIẢI ĐẤU ĐANG MỞ ĐĂNG KÝ & DIỄN RA' 275 268 12.5 $true '#0F172A'
$tours = @(
    @('Cúp Bóng Đá Sinh Viên Long An 2026', 'Đang diễn ra (Vòng bảng)', '16 đội | Sân 5 người | Lệ phí: 1.500.000đ', 'Xem BXH & Lịch đấu', '#2563EB'),
    @('Giải Giao Hữu Doanh Nghiệp Mùa Hè', 'Đang mở đăng ký (10/16 đội)', '16 đội | Sân 7 người | Lệ phí: 2.000.000đ', 'Đăng ký đội ngay', '#16A34A'),
    @('Giải Cầu Lông & Pickleball Mở Rộng', 'Sắp khởi tranh (05/2026)', '32 VĐV | Loại trực tiếp | Lệ phí: 300.000đ', 'Xem điều lệ giải', '#7E22CE')
)
for ($i = 0; $i -lt 3; $i++) {
    $cx = 275 + $i * 386
    Draw-Card $g $cx 302 364 215 '#FFFFFF' '#CBD5E1'
    Draw-Txt $g $tours[$i][0] ($cx + 16) 318 11 $true '#1E3A8A'
    Draw-Txt $g $tours[$i][1] ($cx + 16) 354 10 $true '#15803D'
    Draw-Txt $g $tours[$i][2] ($cx + 16) 388 9.8 $false '#475569'
    Draw-Btn $g ($cx + 16) 450 332 42 $tours[$i][3] $tours[$i][4]
}

# Price table card
Draw-Card $g 275 542 1135 265 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'BẢNG GIÁ THUÊ SÂN NIÊM YẾT CÔNG KHAI (VNĐ / CA 90 PHÚT)' 295 558 12 $true '#0F172A'
$priceRows = @(
    @('Loại sân', 'Giờ thấp điểm (05:30 - 16:00)', 'Giờ cao điểm (16:00 - 22:30)', 'Cuối tuần / Ngày lễ', 'Đặt cọc tối thiểu'),
    @('Bóng đá mini 5 người', '250.000 VNĐ', '350.000 VNĐ', '380.000 VNĐ', '30% giá sân'),
    @('Bóng đá 7 người', '450.000 VNĐ', '650.000 VNĐ', '700.000 VNĐ', '30% giá sân'),
    @('Cầu lông / Pickleball', '80.000 VNĐ', '120.000 VNĐ', '140.000 VNĐ', '30% giá sân')
)
Draw-TableRows $g 295 595 1095 @(15, 250, 520, 790, 960) $priceRows 46
$u.bmp.Save((Join-Path $OutDir '17_ui_trangchu.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

# ==================== 18. UI QUẢN LÝ SÂN & KHUNG GIỜ ====================
$u = New-UiFrame 'QUẢN LÝ DANH MỤC SÂN THỂ THAO & CẤU HÌNH KHUNG GIỜ' 'Quản lý sân & Giá'; $g = $u.g
Draw-Btn $g 275 78 240 42 'Danh mục sân thể thao' '#2563EB'
Draw-Btn $g 528 78 240 42 'Cấu hình khung giờ & giá' '#E2E8F0' '#334155'
Draw-Btn $g 1220 78 190 42 '+ Thêm sân mới' '#16A34A'

Draw-Card $g 275 135 1135 375 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'DANH SÁCH SÂN THỂ THAO HIỆN CÓ' 295 152 12 $true '#1E3A8A'
$sanRows = @(
    @('Mã sân', 'Tên sân', 'Loại sân', 'Giá giờ thường', 'Giá giờ cao điểm', 'Trạng thái', 'Thao tác'),
    @('S01', 'Sân 5A', 'Bóng đá 5 người', '250.000 đ', '350.000 đ', 'Hoạt động', '[Sửa]  [Bảo trì]'),
    @('S02', 'Sân 5B', 'Bóng đá 5 người', '250.000 đ', '350.000 đ', 'Hoạt động', '[Sửa]  [Bảo trì]'),
    @('S03', 'Sân 5C', 'Bóng đá 5 người', '250.000 đ', '350.000 đ', 'Hoạt động', '[Sửa]  [Bảo trì]'),
    @('S04', 'Sân 5D', 'Bóng đá 5 người', '250.000 đ', '350.000 đ', 'Đang bảo trì', '[Sửa]  [Mở lại]'),
    @('S05', 'Sân 7A', 'Bóng đá 7 người', '450.000 đ', '650.000 đ', 'Hoạt động', '[Sửa]  [Bảo trì]')
)
Draw-TableRows $g 295 188 1095 @(15, 110, 230, 440, 610, 790, 940) $sanRows 48

Draw-Card $g 275 530 1135 275 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'CẤU HÌNH KHUNG GIỜ TIÊU CHUẨN TRONG NGÀY' 295 548 12 $true '#0F766E'
$kgRows = @(
    @('Mã KG', 'Giờ bắt đầu', 'Giờ kết thúc', 'Thời lượng', 'Phân loại khung giờ', 'Áp dụng đơn giá'),
    @('KG01', '06:00', '07:30', '90 phút', 'Giờ thường', 'GiaGioThuong'),
    @('KG02', '16:00', '17:30', '90 phút', 'Giờ cao điểm', 'GiaGioCaoDiem'),
    @('KG03', '17:30', '19:00', '90 phút', 'Giờ cao điểm', 'GiaGioCaoDiem'),
    @('KG04', '19:00', '20:30', '90 phút', 'Giờ cao điểm', 'GiaGioCaoDiem')
)
Draw-TableRows $g 295 585 1095 @(15, 130, 290, 450, 630, 860) $kgRows 40
$u.bmp.Save((Join-Path $OutDir '18_ui_quanly_san.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

# ==================== 19. UI QUẢN LÝ KHÁCH HÀNG / ĐỘI BÓNG ====================
$u = New-UiFrame 'QUẢN LÝ KHÁCH HÀNG & HỒ SƠ ĐỘI BÓNG' 'Khách hàng & Đội bóng'; $g = $u.g
Draw-Card $g 275 80 1135 66 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'Tìm kiếm: [ Nhập tên khách hàng, SĐT hoặc tên đội bóng...                   ]' 295 102 10.8 $false '#475569'
Draw-Btn $g 1020 93 175 40 'Tìm kiếm' '#2563EB'
Draw-Btn $g 1210 93 185 40 '+ Tạo đội bóng mới' '#16A34A'

Draw-Card $g 275 165 1135 305 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'DANH SÁCH KHÁCH HÀNG THÂN THIẾT' 295 182 12 $true '#1E3A8A'
$khRows = @(
    @('Mã KH', 'Họ và tên', 'Số điện thoại', 'Email', 'Lượt đặt', 'Hạng TV', 'Thao tác'),
    @('KH01', 'Lê Nhật Hào', '0987.654.321', 'haoln.24th@sv.dla.edu.vn', '24 lượt', 'VIP Vàng', '[Chi tiết]'),
    @('KH02', 'Nguyễn Minh Tuấn', '0912.345.678', 'tuan.nm@gmail.com', '15 lượt', 'Thân thiết', '[Chi tiết]'),
    @('KH03', 'Trần Hoàng Nam', '0909.222.333', 'nam.th@gmail.com', '9 lượt', 'Thành viên', '[Chi tiết]'),
    @('KH04', 'Lê Quốc Bảo', '0938.444.555', 'bao.lq@gmail.com', '12 lượt', 'Thân thiết', '[Chi tiết]')
)
Draw-TableRows $g 295 218 1095 @(15, 100, 290, 445, 735, 845, 975) $khRows 46

Draw-Card $g 275 490 1135 315 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'HỒ SƠ ĐỘI BÓNG ĐÃ ĐĂNG KÝ TRÊN HỆ THỐNG' 295 508 12 $true '#0F766E'
$dbRows = @(
    @('Mã đội', 'Tên đội bóng', 'Đội trưởng', 'Số cầu thủ', 'Giải đang dự', 'Thao tác'),
    @('DB01', 'FC Công Nghệ 24TH', 'Lê Nhật Hào', '12 cầu thủ', 'Cúp SV Long An 2026', '[DS Cầu thủ]  [Sửa]'),
    @('DB02', 'FC Kinh Tế K24', 'Nguyễn Văn An', '10 cầu thủ', 'Cúp SV Long An 2026', '[DS Cầu thủ]  [Sửa]'),
    @('DB03', 'FC Xây Dựng LA', 'Trần Quốc Huy', '11 cầu thủ', 'Cúp SV Long An 2026', '[DS Cầu thủ]  [Sửa]'),
    @('DB04', 'FC Quản Trị 24', 'Phạm Minh Khoa', '12 cầu thủ', 'Cúp SV Long An 2026', '[DS Cầu thủ]  [Sửa]')
)
Draw-TableRows $g 295 545 1095 @(15, 110, 340, 520, 660, 900) $dbRows 48
$u.bmp.Save((Join-Path $OutDir '19_ui_khachhang_doi.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

# ==================== 20. UI ĐỔI / HỦY LỊCH ĐẶT SÂN ====================
$u = New-UiFrame 'ĐỔI LỊCH VÀ HỦY LỊCH ĐẶT SÂN (THEO QUY TẮC HOÀN CỌC BR-03)' 'Đổi / Hủy lịch'; $g = $u.g
Draw-Card $g 275 80 620 725 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'LỊCH ĐẶT SÂN SẮP TỚI CỦA BẠN' 295 100 12 $true '#1E3A8A'
$myBook = @(
    @('PDS-20260425-0018', 'Sân 5C | 25/04/2026 | 19:00 - 20:30', 'Đã cọc: 105.000đ | Còn 26 giờ trước giờ đá', 'Đủ điều kiện hoàn 100% / Đổi miễn phí', '#DCFCE7'),
    @('PDS-20260426-0004', 'Sân 7A | 26/04/2026 | 17:30 - 19:00', 'Đã cọc: 195.000đ | Còn 8 giờ trước giờ đá', 'Hủy hoàn 50% cọc (97.500đ)', '#FEF9C3'),
    @('PDS-20260426-0009', 'Sân 5A | 26/04/2026 | 20:30 - 22:00', 'Đã cọc: 105.000đ | Còn 2 giờ trước giờ đá', 'Sát giờ đá - Không hoàn cọc', '#FEE2E2')
)
for ($i = 0; $i -lt 3; $i++) {
    $ry = 148 + $i * 180
    Draw-Card $g 295 $ry 580 158 $myBook[$i][4] '#94A3B8'
    Draw-Txt $g "$($myBook[$i][0])  -  $($myBook[$i][1])" 312 ($ry + 14) 10.8 $true '#0F172A'
    Draw-Txt $g $myBook[$i][2] 312 ($ry + 46) 10 $false '#334155'
    Draw-Txt $g "Chính sách: $($myBook[$i][3])" 312 ($ry + 76) 10 $true '#1E3A8A'
    Draw-Btn $g 312 ($ry + 108) 160 36 'Đổi khung giờ' '#2563EB'
    Draw-Btn $g 488 ($ry + 108) 160 36 'Yêu cầu hủy lịch' '#DC2626'
}

Draw-Card $g 915 80 495 725 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'XỬ LÝ ĐỔI / HỦY PHIẾU: PDS-20260425-0018' 935 100 12 $true '#1E3A8A'
Draw-Card $g 935 145 455 120 '#F8FAFC' '#CBD5E1'
Draw-Txt $g 'Lịch cũ: Sân 5C | 25/04/2026 | 19:00 - 20:30' 952 162 10.5 $true
Draw-Txt $g 'Giá sân cũ: 350.000đ   |   Đã cọc: 105.000đ' 952 195 10 $false '#334155'
Draw-Txt $g 'Thời gian còn lại: 26 giờ (Đạt mốc >= 12 giờ)' 952 226 10 $true '#15803D'

Draw-Input $g 935 290 455 'Chọn ngày mới (nếu đổi lịch)' '26/04/2026'
Draw-Input $g 935 375 455 'Chọn sân & khung giờ trống mới' 'Sân 5B | 19:00 - 20:30 (Trống - 350.000đ)'
Draw-Input $g 935 460 455 'Lý do đổi / hủy lịch' 'Đội bận lịch thi cuối kỳ, xin dời sang hôm sau'
Draw-Card $g 935 550 455 105 '#EFF6FF' '#93C5FD'
Draw-Txt $g 'Chênh lệch tiền sân: 0 VNĐ (Đổi miễn phí lần 1)' 952 568 10.5 $true '#1D4ED8'
Draw-Txt $g 'Nếu chọn Hủy lịch: Hoàn 100% cọc = 105.000 VNĐ' 952 602 10.2 $false '#0F172A'
Draw-Btn $g 935 685 220 46 'XÁC NHẬN ĐỔI LỊCH' '#16A34A'
Draw-Btn $g 1170 685 220 46 'XÁC NHẬN HỦY & HOÀN' '#DC2626'
$u.bmp.Save((Join-Path $OutDir '20_ui_doihuy_lich.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

# ==================== 21. UI QUẢN LÝ GIẢI ĐẤU & DUYỆT ĐỘI ====================
$u = New-UiFrame 'QUẢN LÝ GIẢI ĐẤU & DUYỆT HỒ SƠ ĐỘI BÓNG' 'Quản lý giải đấu'; $g = $u.g
Draw-Card $g 275 80 430 725 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'KHỞI TẠO GIẢI ĐẤU MỚI' 295 100 12 $true '#7E22CE'
Draw-Input $g 295 145 390 'Tên giải đấu (*)' 'Cúp Bóng Đá Sinh Viên Long An 2026'
Draw-Input $g 295 230 390 'Thể thức thi đấu (*)' 'Chia bảng (4 bảng) + Loại trực tiếp ▼'
Draw-Input $g 295 315 390 'Thời gian tổ chức' '20/04/2026  →  10/05/2026'
Draw-Input $g 295 400 390 'Số đội tối đa / Môn thi đấu' '16 đội  |  Bóng đá mini 5 người'
Draw-Input $g 295 485 390 'Lệ phí tham dự (VNĐ / đội)' '1.500.000'
Draw-Btn $g 295 585 390 46 'LƯU & MỞ ĐĂNG KÝ GIẢI ĐẤU' '#7E22CE'
Draw-Btn $g 295 650 390 42 'Tự động bốc thăm chia bảng (A, B, C, D)' '#2563EB'

Draw-Card $g 725 80 685 725 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'HỒ SƠ ĐỘI BÓNG ĐĂNG KÝ THAM GIA (14 / 16 ĐỘI)' 745 100 12 $true '#1E3A8A'
$dkRows = @(
    @('Đội bóng', 'Đội trưởng', 'Số VĐV', 'Lệ phí', 'Trạng thái', 'Duyệt'),
    @('FC Công Nghệ 24TH', 'Lê Nhật Hào', '12', 'Đã nộp', 'Đã duyệt', '[Bảng A]'),
    @('FC Kinh Tế K24', 'Nguyễn Văn An', '10', 'Đã nộp', 'Đã duyệt', '[Bảng A]'),
    @('FC Xây Dựng LA', 'Trần Quốc Huy', '11', 'Đã nộp', 'Đã duyệt', '[Bảng A]'),
    @('FC Quản Trị 24', 'Phạm Minh Khoa', '12', 'Đã nộp', 'Đã duyệt', '[Bảng A]'),
    @('FC Cơ Khí K23', 'Võ Thành Đạt', '11', 'Đã nộp', 'Chờ duyệt', '[Duyệt] [Từ chối]'),
    @('FC Điện Tử 24', 'Lý Hoàng Phúc', '9', 'Chưa nộp', 'Chờ duyệt', '[Nhắc phí]')
)
Draw-TableRows $g 745 148 645 @(10, 175, 290, 355, 435, 520) $dkRows 56
Draw-Card $g 745 570 645 185 '#F8FAFC' '#CBD5E1'
Draw-Txt $g 'Kiểm tra hợp lệ tự động theo quy tắc BR-06:' 765 588 10.5 $true '#0F766E'
Draw-Txt $g '✓ Không trùng tên đội / mã đội trong cùng giải đấu' 765 620 10 $false '#334155'
Draw-Txt $g '✓ Số lượng cầu thủ đạt yêu cầu điều lệ (từ 7 đến 14 cầu thủ)' 765 648 10 $false '#334155'
Draw-Txt $g '✓ Tổng số đội được duyệt không vượt quá giới hạn 16 đội' 765 676 10 $false '#334155'
Draw-Txt $g '✓ Tự động khởi tạo dòng tương ứng trong BANG_XEP_HANG khi duyệt' 765 704 10 $false '#334155'
$u.bmp.Save((Join-Path $OutDir '21_ui_quanly_giaidau.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

# ==================== 22. UI QUẢN LÝ TÀI KHOẢN & PHÂN QUYỀN ====================
$u = New-UiFrame 'QUẢN LÝ TÀI KHOẢN, PHÂN QUYỀN (RBAC) & NHẬT KÝ HỆ THỐNG' 'Tài khoản & Phân quyền'; $g = $u.g
Draw-Card $g 275 80 1135 66 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'Lọc vai trò: [ Tất cả ▼ ]     Trạng thái: [ Đang hoạt động ▼ ]' 295 102 10.8 $true '#1E293B'
Draw-Btn $g 1190 93 200 40 '+ Tạo tài khoản nhân viên' '#16A34A'

Draw-Card $g 275 165 1135 330 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'DANH SÁCH TÀI KHOẢN NGƯỜI DÙNG' 295 182 12 $true '#1E3A8A'
$tkRows = @(
    @('Mã ND', 'Họ và tên', 'Email đăng nhập', 'Vai trò (RBAC)', 'Trạng thái', 'Thao tác'),
    @('ND01', 'Lê Nhật Hào', 'haoln.24th@sv.dla.edu.vn', 'Quản trị viên (Admin)', 'Hoạt động', '[Phân quyền] [Đổi MK]'),
    @('ND02', 'Trần Minh Khang', 'khang.nv@sportarena.vn', 'Nhân viên trực sân', 'Hoạt động', '[Phân quyền] [Khóa]'),
    @('ND03', 'Nguyễn Thị Lan', 'lan.nv@sportarena.vn', 'Nhân viên trực sân', 'Hoạt động', '[Phân quyền] [Khóa]'),
    @('ND04', 'Nguyễn Minh Tuấn', 'tuan.nm@gmail.com', 'Khách hàng / Đội trưởng', 'Hoạt động', '[Xem LS] [Khóa]'),
    @('ND05', 'Phạm Văn B', 'vanb.spam@gmail.com', 'Khách hàng', 'Đã khóa (ảo)', '[Mở khóa]')
)
Draw-TableRows $g 295 218 1095 @(15, 100, 290, 560, 775, 910) $tkRows 44

Draw-Card $g 275 515 1135 290 '#FFFFFF' '#CBD5E1'
Draw-Txt $g 'NHẬT KÝ THAO TÁC QUAN TRỌNG (AUDIT LOG - BẢO MẬT NFR-03)' 295 533 12 $true '#B45309'
$logRows = @(
    @('Thời gian', 'Tài khoản', 'Hành động', 'Đối tượng tác động', 'Kết quả'),
    @('25/04 19:02:14', 'khang.nv (Nhân viên)', 'Xác nhận thu cọc 105.000đ', 'Phiếu PDS-20260425-0018', 'Thành công'),
    @('25/04 19:05:40', 'khang.nv (Nhân viên)', 'Xuất hóa đơn 470.000đ (QR)', 'Hóa đơn HD-20260425-012', 'Thành công'),
    @('25/04 20:15:08', 'haoln.24th (Admin)', 'Cập nhật tỷ số trận 3 - 1', 'Trận TD-001 (Bảng A)', 'Đã cập nhật BXH'),
    @('25/04 20:20:31', 'haoln.24th (Admin)', 'Khóa tài khoản vi phạm', 'Người dùng ND05', 'Thành công')
)
Draw-TableRows $g 295 570 1095 @(15, 175, 395, 685, 945) $logRows 44
$u.bmp.Save((Join-Path $OutDir '22_ui_taikhoan_phanquyen.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $u.bmp.Dispose()

Write-Output "GENERATED 7 EXTRA UI MOCKUPS IN $OutDir"
