param(
    [string]$OutputDir = 'C:\Users\Hi\.gemini\antigravity\scratch\he-thong-dat-san-the-thao',
    [string]$LogoPath  = 'C:\Users\Hi\.gemini\antigravity\brain\9677c995-0f1a-4cd4-8abf-1dbbdc2282f0\scratch\logo_ktcn_longan.png'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$OutputFile = Join-Path $OutputDir 'BaoCao_HeThong_DatSan_GiaiDauTheThao.docx'

if (!(Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
}
if (!(Test-Path $LogoPath)) {
    throw "Logo file not found: $LogoPath"
}

function Escape-Xml([string]$text) {
    if ($null -eq $text) { return '' }
    return [System.Security.SecurityElement]::Escape($text)
}

function New-RunXml {
    param(
        [string]$Text,
        [int]$SizePt = 13,
        [bool]$Bold = $false,
        [bool]$Italic = $false,
        [string]$Color = '000000'
    )
    $sz = $SizePt * 2
    $bTag = if ($Bold) { '<w:b/><w:bCs/>' } else { '' }
    $iTag = if ($Italic) { '<w:i/><w:iCs/>' } else { '' }
    $escaped = Escape-Xml $Text
    return @"
<w:r>
  <w:rPr>
    <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
    $bTag$iTag
    <w:color w:val="$Color"/>
    <w:sz w:val="$sz"/>
    <w:szCs w:val="$sz"/>
  </w:rPr>
  <w:t xml:space="preserve">$escaped</w:t>
</w:r>
"@
}

function New-CoverPara {
    param(
        [string]$Text,
        [int]$SizePt = 16,
        [bool]$Bold = $true,
        [int]$BeforePt = 0,
        [int]$AfterPt = 6,
        [int]$Line = 300,
        [string]$Align = 'center'
    )
    $before = $BeforePt * 20
    $after = $AfterPt * 20
    $run = New-RunXml -Text $Text -SizePt $SizePt -Bold $Bold
    return @"
<w:p>
  <w:pPr>
    <w:spacing w:before="$before" w:after="$after" w:line="$Line" w:lineRule="auto"/>
    <w:jc w:val="$Align"/>
  </w:pPr>
  $run
</w:p>
"@
}

function New-PlainTitlePara {
    param(
        [string]$Text,
        [bool]$PageBreakBefore = $false
    )
    $pb = if ($PageBreakBefore) { '<w:pageBreakBefore/>' } else { '' }
    $run = New-RunXml -Text $Text -SizePt 16 -Bold $true
    return @"
<w:p>
  <w:pPr>
    $pb
    <w:spacing w:before="0" w:after="360" w:line="360" w:lineRule="auto"/>
    <w:jc w:val="center"/>
  </w:pPr>
  $run
</w:p>
"@
}

function New-PhanPara {
    param(
        [string]$Text,
        [bool]$PageBreakBefore = $false
    )
    $pb = if ($PageBreakBefore) { '<w:pageBreakBefore/>' } else { '' }
    $escaped = Escape-Xml $Text
    return @"
<w:p>
  <w:pPr>
    <w:pStyle w:val="Phan"/>
    $pb
  </w:pPr>
  <w:r>
    <w:t xml:space="preserve">$escaped</w:t>
  </w:r>
</w:p>
"@
}

function New-HeadingPara {
    param(
        [string]$Text,
        [int]$Level = 1,
        [bool]$PageBreakBefore = $false
    )
    $styleId = "Heading$Level"
    $pb = if ($PageBreakBefore) { '<w:pageBreakBefore/>' } else { '' }
    $escaped = Escape-Xml $Text
    return @"
<w:p>
  <w:pPr>
    <w:pStyle w:val="$styleId"/>
    $pb
  </w:pPr>
  <w:r>
    <w:t xml:space="preserve">$escaped</w:t>
  </w:r>
</w:p>
"@
}

function New-SubItemPara {
    param([string]$Text)
    $run = New-RunXml -Text $Text -SizePt 13 -Bold $true
    return @"
<w:p>
  <w:pPr>
    <w:pStyle w:val="Normal"/>
    <w:spacing w:before="60" w:after="120" w:line="360" w:lineRule="auto"/>
    <w:jc w:val="left"/>
  </w:pPr>
  $run
</w:p>
"@
}

function New-NormalPara {
    param(
        [string]$Text = '',
        [bool]$Italic = $false,
        [string]$Color = '000000',
        [string]$Align = 'both'
    )
    if ($Text -eq '') {
        return @"
<w:p>
  <w:pPr>
    <w:pStyle w:val="Normal"/>
    <w:jc w:val="$Align"/>
  </w:pPr>
</w:p>
"@
    }
    $run = New-RunXml -Text $Text -SizePt 13 -Bold $false -Italic $Italic -Color $Color
    return @"
<w:p>
  <w:pPr>
    <w:pStyle w:val="Normal"/>
    <w:jc w:val="$Align"/>
  </w:pPr>
  $run
</w:p>
"@
}

function New-FieldPara {
    param(
        [string]$Instruction,
        [string]$Placeholder
    )
    $phRun = New-RunXml -Text $Placeholder -SizePt 13 -Italic $true -Color '555555'
    return @"
<w:p>
  <w:pPr><w:pStyle w:val="Normal"/></w:pPr>
  <w:r><w:fldChar w:fldCharType="begin"/></w:r>
  <w:r><w:instrText xml:space="preserve"> $Instruction </w:instrText></w:r>
  <w:r><w:fldChar w:fldCharType="separate"/></w:r>
  $phRun
  <w:r><w:fldChar w:fldCharType="end"/></w:r>
</w:p>
"@
}

function New-SectionBreakPara {
    param([string]$SectPrInnerXml)
    return @"
<w:p>
  <w:pPr>
    <w:spacing w:before="0" w:after="0" w:line="240" w:lineRule="auto"/>
    <w:sectPr>
      $SectPrInnerXml
    </w:sectPr>
  </w:pPr>
</w:p>
"@
}

function New-CoverInfoRow {
    param([string]$Label, [string]$Value)
    $rLabel = New-RunXml -Text $Label -SizePt 14 -Bold $true
    $rVal   = New-RunXml -Text ": $Value" -SizePt 14 -Bold $true
    return @"
<w:tr>
  <w:tc>
    <w:tcPr><w:tcW w:w="3400" w:type="dxa"/></w:tcPr>
    <w:p>
      <w:pPr><w:spacing w:before="40" w:after="100" w:line="360" w:lineRule="auto"/><w:jc w:val="left"/></w:pPr>
      $rLabel
    </w:p>
  </w:tc>
  <w:tc>
    <w:tcPr><w:tcW w:w="4800" w:type="dxa"/></w:tcPr>
    <w:p>
      <w:pPr><w:spacing w:before="40" w:after="100" w:line="360" w:lineRule="auto"/><w:jc w:val="left"/></w:pPr>
      $rVal
    </w:p>
  </w:tc>
</w:tr>
"@
}

$pageSizeAndMar = @'
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1417" w:right="1134" w:bottom="1417" w:left="1701" w:header="708" w:footer="708" w:gutter="0"/>
'@

$sb = New-Object System.Text.StringBuilder

# ==================== SECTION 1: TRANG BÌA (CÓ KHUNG VIỀN, KHÔNG SỐ TRANG) ====================
[void]$sb.AppendLine((New-CoverPara -Text 'BỘ GIÁO DỤC VÀ ĐÀO TẠO' -SizePt 14 -Bold $true -BeforePt 6 -AfterPt 0 -Line 280))
[void]$sb.AppendLine((New-CoverPara -Text 'TRƯỜNG ĐẠI HỌC KINH TẾ CÔNG NGHIỆP LONG AN' -SizePt 16 -Bold $true -BeforePt 0 -AfterPt 0 -Line 280))
[void]$sb.AppendLine((New-CoverPara -Text 'KHOA CÔNG NGHỆ' -SizePt 16 -Bold $true -BeforePt 0 -AfterPt 18 -Line 280))

# Real Logo image (3.2 cm x 2.98 cm)
[void]$sb.AppendLine(@'
<w:p>
  <w:pPr>
    <w:spacing w:before="120" w:after="240" w:line="240" w:lineRule="auto"/>
    <w:jc w:val="center"/>
  </w:pPr>
  <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0"
                 xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing">
        <wp:extent cx="1152000" cy="1072552"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="1" name="Logo_KTCN_LongAn"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">
              <pic:nvPicPr>
                <pic:cNvPr id="1" name="logo_ktcn_longan.png"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="rId6"/>
                <a:stretch><a:fillRect/></a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm>
                  <a:off x="0" y="0"/>
                  <a:ext cx="1152000" cy="1072552"/>
                </a:xfrm>
                <a:prstGeom prst="rect"><a:avLst/></a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
  </w:r>
</w:p>
'@)

[void]$sb.AppendLine((New-CoverPara -Text 'BÁO CÁO HỌC PHẦN' -SizePt 16 -Bold $true -BeforePt 18 -AfterPt 4 -Line 300))
[void]$sb.AppendLine((New-CoverPara -Text 'PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG' -SizePt 16 -Bold $true -BeforePt 0 -AfterPt 18 -Line 300))

[void]$sb.AppendLine((New-CoverPara -Text 'ĐỀ TÀI:' -SizePt 16 -Bold $true -BeforePt 6 -AfterPt 12 -Line 300))
[void]$sb.AppendLine((New-CoverPara -Text 'PHÂN TÍCH VÀ THIẾT KẾ' -SizePt 20 -Bold $true -BeforePt 0 -AfterPt 4 -Line 320))
[void]$sb.AppendLine((New-CoverPara -Text 'HỆ THỐNG QUẢN LÝ ĐẶT SÂN VÀ GIẢI ĐẤU THỂ THAO' -SizePt 20 -Bold $true -BeforePt 0 -AfterPt 42 -Line 320))

# Cover info table
$infoRows = (New-CoverInfoRow -Label 'Giảng viên hướng dẫn' -Value 'ThS. NGÔ VĂN LINH') +
            (New-CoverInfoRow -Label 'Sinh viên thực hiện' -Value 'LÊ NHẬT HÀO') +
            (New-CoverInfoRow -Label 'Lớp' -Value '24TH') +
            (New-CoverInfoRow -Label 'MSSV' -Value '2452010041')

[void]$sb.AppendLine(@"
<w:tbl>
  <w:tblPr>
    <w:tblW w:w="8200" w:type="dxa"/>
    <w:jc w:val="center"/>
    <w:tblBorders>
      <w:top w:val="none" w:sz="0" w:space="0" w:color="auto"/>
      <w:left w:val="none" w:sz="0" w:space="0" w:color="auto"/>
      <w:bottom w:val="none" w:sz="0" w:space="0" w:color="auto"/>
      <w:right w:val="none" w:sz="0" w:space="0" w:color="auto"/>
      <w:insideH w:val="none" w:sz="0" w:space="0" w:color="auto"/>
      <w:insideV w:val="none" w:sz="0" w:space="0" w:color="auto"/>
    </w:tblBorders>
  </w:tblPr>
  $infoRows
</w:tbl>
"@)

# Bottom date + Section 1 break (Page Border ONLY on Section 1, no page number)
$dateRun = New-RunXml -Text 'TÂY NINH, NĂM 2026' -SizePt 14 -Bold $true
[void]$sb.AppendLine(@"
<w:p>
  <w:pPr>
    <w:spacing w:before="1400" w:after="0" w:line="300" w:lineRule="auto"/>
    <w:jc w:val="center"/>
    <w:sectPr>
      <w:footerReference w:type="default" r:id="rId4"/>
$pageSizeAndMar
      <w:pgBorders w:offsetFrom="text">
        <w:top w:val="thinThickThinMediumGap" w:sz="24" w:space="24" w:color="000000"/>
        <w:left w:val="thinThickThinMediumGap" w:sz="24" w:space="24" w:color="000000"/>
        <w:bottom w:val="thinThickThinMediumGap" w:sz="24" w:space="24" w:color="000000"/>
        <w:right w:val="thinThickThinMediumGap" w:sz="24" w:space="24" w:color="000000"/>
      </w:pgBorders>
    </w:sectPr>
  </w:pPr>
  $dateRun
</w:p>
"@)

# ==================== SECTION 2: LỜI CẢM ƠN, LỜI CAM ĐOAN, NHẬN XÉT GVHD (KHÔNG SỐ TRANG, CÓ TRONG MỤC LỤC) ====================
[void]$sb.AppendLine((New-PhanPara -Text 'LỜI CẢM ƠN' -PageBreakBefore $false))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-PhanPara -Text 'LỜI CAM ĐOAN' -PageBreakBefore $true))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-PhanPara -Text 'NHẬN XÉT CỦA GIẢNG VIÊN HƯỚNG DẪN' -PageBreakBefore $true))
for ($i = 0; $i -lt 8; $i++) {
    [void]$sb.AppendLine((New-NormalPara -Text '..........................................................................................................................................'))
}

# End Section 2 (no page number)
[void]$sb.AppendLine((New-SectionBreakPara -SectPrInnerXml @"
      <w:type w:val="nextPage"/>
      <w:footerReference w:type="default" r:id="rId4"/>
$pageSizeAndMar
"@))

# ==================== SECTION 3: MỤC LỤC & CÁC DANH MỤC (SỐ LA MÃ: i, ii, iii, iv - GÓC DƯỚI PHẢI) ====================
[void]$sb.AppendLine((New-PlainTitlePara -Text 'MỤC LỤC' -PageBreakBefore $false))
[void]$sb.AppendLine((New-FieldPara -Instruction 'TOC \o "1-4" \h \z \u \t "Phần,1"' -Placeholder 'Đang cập nhật mục lục...'))

[void]$sb.AppendLine((New-PhanPara -Text 'DANH MỤC CÁC TỪ VIẾT TẮT' -PageBreakBefore $true))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-PhanPara -Text 'DANH MỤC BẢNG BIỂU' -PageBreakBefore $true))
[void]$sb.AppendLine((New-FieldPara -Instruction 'TOC \h \z \c "Bảng"' -Placeholder '(Chưa có bảng biểu được đánh nhãn Caption "Bảng".)'))

[void]$sb.AppendLine((New-PhanPara -Text 'DANH MỤC HÌNH ẢNH' -PageBreakBefore $true))
[void]$sb.AppendLine((New-FieldPara -Instruction 'TOC \h \z \c "Hình"' -Placeholder '(Chưa có hình ảnh được đánh nhãn Caption "Hình".)'))

# End Section 3 (lowerRoman starting at i, bottom-right footer)
[void]$sb.AppendLine((New-SectionBreakPara -SectPrInnerXml @"
      <w:type w:val="nextPage"/>
      <w:footerReference w:type="default" r:id="rId5"/>
$pageSizeAndMar
      <w:pgNumType w:fmt="lowerRoman" w:start="1"/>
"@))

# ==================== SECTION 4: LỜI MỞ ĐẦU, CHƯƠNG 1, CHƯƠNG 2, KẾT LUẬN (SỐ Ả RẬP: 1, 2, 3... - GÓC DƯỚI PHẢI) ====================
[void]$sb.AppendLine((New-PhanPara -Text 'LỜI MỞ ĐẦU' -PageBreakBefore $false))
[void]$sb.AppendLine((New-SubItemPara -Text '1. Lý do chọn đề tài'))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-SubItemPara -Text '2. Mục tiêu đề tài'))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-SubItemPara -Text '3. Đối tượng và phạm vi nghiên cứu'))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-SubItemPara -Text '4. Phương pháp thực hiện'))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-SubItemPara -Text '5. Bố cục báo cáo'))
[void]$sb.AppendLine((New-NormalPara -Text ''))

# CHƯƠNG 1 (Auto-numbered via Heading1 Multilevel List -> "CHƯƠNG 1: CƠ SỞ LÝ THUYẾT")
[void]$sb.AppendLine((New-HeadingPara -Text 'CƠ SỞ LÝ THUYẾT' -Level 1 -PageBreakBefore $true))

[void]$sb.AppendLine((New-HeadingPara -Text 'Giới thiệu về phân tích và thiết kế hệ thống thông tin' -Level 2))
[void]$sb.AppendLine((New-HeadingPara -Text 'Khái niệm hệ thống thông tin' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Các thành phần của hệ thống thông tin' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Vai trò của phân tích và thiết kế hệ thống thông tin' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Quy trình phân tích và thiết kế hệ thống thông tin' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-HeadingPara -Text 'Phân tích và thiết kế hệ thống theo hướng cấu trúc' -Level 2))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ phân cấp chức năng (Business Function Diagram – BFD)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ luồng dữ liệu (Data Flow Diagram – DFD)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ thực thể – liên kết (Entity Relationship Diagram – ERD)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-HeadingPara -Text 'Phân tích và thiết kế hệ thống theo hướng đối tượng' -Level 2))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ ca sử dụng (Use Case Diagram)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ hoạt động (Activity Diagram)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ tuần tự (Sequence Diagram)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ lớp (Class Diagram)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))

# CHƯƠNG 2 (Auto-numbered -> "CHƯƠNG 2: NỘI DUNG THỰC HIỆN")
[void]$sb.AppendLine((New-HeadingPara -Text 'NỘI DUNG THỰC HIỆN' -Level 1 -PageBreakBefore $true))

[void]$sb.AppendLine((New-HeadingPara -Text 'Mô tả bài toán' -Level 2))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giới thiệu hệ thống quản lý đặt sân và giải đấu thể thao' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Khảo sát hiện trạng hệ thống' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Mô tả các quy trình nghiệp vụ' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Các biểu mẫu sử dụng trong quản lý' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Đánh giá hiện trạng và đề xuất giải pháp' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định yêu cầu chức năng' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định yêu cầu phi chức năng' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định các quy tắc nghiệp vụ' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-HeadingPara -Text 'Phân tích và thiết kế hệ thống theo hướng cấu trúc' -Level 2))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ phân cấp chức năng' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ luồng dữ liệu' -Level 3))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ luồng dữ liệu mức ngữ cảnh' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ luồng dữ liệu mức 0' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ luồng dữ liệu mức 1' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ thực thể – liên kết' -Level 3))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định các thực thể và thuộc tính' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định các mối liên kết giữa các thực thể' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xây dựng sơ đồ thực thể – liên kết' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-HeadingPara -Text 'Phân tích và thiết kế hệ thống theo hướng đối tượng' -Level 2))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ ca sử dụng (Use Case Diagram)' -Level 3))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định các tác nhân' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định các ca sử dụng' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ Use Case tổng quát' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ Use Case chi tiết' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Đặc tả các ca sử dụng' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ hoạt động (Activity Diagram)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ tuần tự (Sequence Diagram)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Biểu đồ lớp (Class Diagram)' -Level 3))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định các lớp' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định thuộc tính và phương thức của các lớp' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xác định mối quan hệ giữa các lớp' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Xây dựng biểu đồ lớp' -Level 4))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-HeadingPara -Text 'Thiết kế cơ sở dữ liệu' -Level 2))
[void]$sb.AppendLine((New-HeadingPara -Text 'Chuyển đổi mô hình thực thể – liên kết sang mô hình dữ liệu quan hệ' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Chuẩn hóa cơ sở dữ liệu' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Sơ đồ cơ sở dữ liệu' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Đặc tả cấu trúc các bảng dữ liệu' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Các ràng buộc toàn vẹn dữ liệu' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))

[void]$sb.AppendLine((New-HeadingPara -Text 'Thiết kế giao diện màn hình' -Level 2))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện đăng nhập / đăng ký' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện trang chủ' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện quản lý sân thể thao và khung giờ' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện quản lý khách hàng / đội bóng' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện đặt sân (tra cứu sân trống và lập phiếu đặt)' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện nhận sân, thanh toán và dịch vụ đi kèm' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện đổi / hủy lịch đặt sân' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện quản lý giải đấu và đăng ký tham gia' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện xếp lịch thi đấu, cập nhật tỷ số và bảng xếp hạng' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện thống kê, báo cáo' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-HeadingPara -Text 'Giao diện quản lý tài khoản và phân quyền' -Level 3))
[void]$sb.AppendLine((New-NormalPara -Text ''))

# KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN
[void]$sb.AppendLine((New-PhanPara -Text 'KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN' -PageBreakBefore $true))
[void]$sb.AppendLine((New-SubItemPara -Text '1. Kết quả đạt được'))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-SubItemPara -Text '2. Hạn chế của đề tài'))
[void]$sb.AppendLine((New-NormalPara -Text ''))
[void]$sb.AppendLine((New-SubItemPara -Text '3. Hướng phát triển'))
[void]$sb.AppendLine((New-NormalPara -Text ''))

# End Section 4 (Arabic numerals starting at 1, bottom-right footer)
[void]$sb.AppendLine((New-SectionBreakPara -SectPrInnerXml @"
      <w:type w:val="nextPage"/>
      <w:footerReference w:type="default" r:id="rId5"/>
$pageSizeAndMar
      <w:pgNumType w:fmt="decimal" w:start="1"/>
"@))

# ==================== SECTION 5: TÀI LIỆU THAM KHẢO (SỐ LA MÃ NỐI TIẾP) ====================
[void]$sb.AppendLine((New-PhanPara -Text 'TÀI LIỆU THAM KHẢO' -PageBreakBefore $false))
[void]$sb.AppendLine((New-NormalPara -Text ''))

# ==================== XML PARTS ====================
$contentTypesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Default Extension="png" ContentType="image/png"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
  <Override PartName="/word/numbering.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.numbering+xml"/>
  <Override PartName="/word/settings.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.settings+xml"/>
  <Override PartName="/word/footer_empty.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>
  <Override PartName="/word/footer_pagenum.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/>
</Types>
'@

$relsXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>
'@

$docRelsXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering" Target="numbering.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>
  <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer_empty.xml"/>
  <Relationship Id="rId5" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer_pagenum.xml"/>
  <Relationship Id="rId6" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/logo_ktcn_longan.png"/>
</Relationships>
'@

$settingsXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:updateFields w:val="true"/>
  <w:defaultTabStop w:val="720"/>
</w:settings>
'@

$footerEmptyXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p/>
</w:ftr>
'@

$footerPageNumXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:pPr>
      <w:jc w:val="right"/>
    </w:pPr>
    <w:r>
      <w:rPr>
        <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
        <w:sz w:val="24"/>
        <w:szCs w:val="24"/>
      </w:rPr>
      <w:fldChar w:fldCharType="begin"/>
    </w:r>
    <w:r>
      <w:rPr>
        <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
        <w:sz w:val="24"/>
        <w:szCs w:val="24"/>
      </w:rPr>
      <w:instrText xml:space="preserve"> PAGE </w:instrText>
    </w:r>
    <w:r>
      <w:rPr>
        <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
        <w:sz w:val="24"/>
        <w:szCs w:val="24"/>
      </w:rPr>
      <w:fldChar w:fldCharType="separate"/>
    </w:r>
    <w:r>
      <w:rPr>
        <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
        <w:sz w:val="24"/>
        <w:szCs w:val="24"/>
      </w:rPr>
      <w:t>1</w:t>
    </w:r>
    <w:r>
      <w:rPr>
        <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
        <w:sz w:val="24"/>
        <w:szCs w:val="24"/>
      </w:rPr>
      <w:fldChar w:fldCharType="end"/>
    </w:r>
  </w:p>
</w:ftr>
'@

$numberingXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:numbering xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:abstractNum w:abstractNumId="1">
    <w:multiLevelType w:val="multilevel"/>
    <w:lvl w:ilvl="0">
      <w:start w:val="1"/>
      <w:numFmt w:val="decimal"/>
      <w:pStyle w:val="Heading1"/>
      <w:suff w:val="space"/>
      <w:lvlText w:val="CHƯƠNG %1:"/>
      <w:lvlJc w:val="left"/>
      <w:pPr><w:ind w:left="0" w:hanging="0"/></w:pPr>
    </w:lvl>
    <w:lvl w:ilvl="1">
      <w:start w:val="1"/>
      <w:numFmt w:val="decimal"/>
      <w:pStyle w:val="Heading2"/>
      <w:suff w:val="space"/>
      <w:lvlText w:val="%1.%2."/>
      <w:lvlJc w:val="left"/>
      <w:pPr><w:ind w:left="0" w:hanging="0"/></w:pPr>
    </w:lvl>
    <w:lvl w:ilvl="2">
      <w:start w:val="1"/>
      <w:numFmt w:val="decimal"/>
      <w:pStyle w:val="Heading3"/>
      <w:suff w:val="space"/>
      <w:lvlText w:val="%1.%2.%3."/>
      <w:lvlJc w:val="left"/>
      <w:pPr><w:ind w:left="0" w:hanging="0"/></w:pPr>
    </w:lvl>
    <w:lvl w:ilvl="3">
      <w:start w:val="1"/>
      <w:numFmt w:val="decimal"/>
      <w:pStyle w:val="Heading4"/>
      <w:suff w:val="space"/>
      <w:lvlText w:val="%1.%2.%3.%4."/>
      <w:lvlJc w:val="left"/>
      <w:pPr><w:ind w:left="0" w:hanging="0"/></w:pPr>
    </w:lvl>
  </w:abstractNum>
  <w:num w:numId="1">
    <w:abstractNumId w:val="1"/>
  </w:num>
</w:numbering>
'@

$stylesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:docDefaults>
    <w:rPrDefault>
      <w:rPr>
        <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
        <w:color w:val="000000"/>
        <w:sz w:val="26"/>
        <w:szCs w:val="26"/>
        <w:lang w:val="vi-VN"/>
      </w:rPr>
    </w:rPrDefault>
    <w:pPrDefault>
      <w:pPr>
        <w:spacing w:before="0" w:after="120" w:line="360" w:lineRule="auto"/>
        <w:jc w:val="both"/>
      </w:pPr>
    </w:pPrDefault>
  </w:docDefaults>

  <w:style w:type="paragraph" w:default="1" w:styleId="Normal">
    <w:name w:val="Normal"/>
    <w:qFormat/>
    <w:pPr>
      <w:spacing w:before="0" w:after="120" w:line="360" w:lineRule="auto"/>
      <w:jc w:val="both"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:color w:val="000000"/>
      <w:sz w:val="26"/>
      <w:szCs w:val="26"/>
    </w:rPr>
  </w:style>

  <!-- Style riêng "Phần" cho các mục đầu/cuối hiện trong Mục lục -->
  <w:style w:type="paragraph" w:customStyle="1" w:styleId="Phan">
    <w:name w:val="Phần"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:qFormat/>
    <w:pPr>
      <w:keepNext/>
      <w:keepLines/>
      <w:spacing w:before="0" w:after="360" w:line="360" w:lineRule="auto"/>
      <w:jc w:val="center"/>
      <w:outlineLvl w:val="0"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:b/><w:bCs/>
      <w:color w:val="000000"/>
      <w:sz w:val="32"/>
      <w:szCs w:val="32"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="Heading1">
    <w:name w:val="heading 1"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:qFormat/>
    <w:pPr>
      <w:keepNext/>
      <w:keepLines/>
      <w:numPr><w:ilvl w:val="0"/><w:numId w:val="1"/></w:numPr>
      <w:spacing w:before="0" w:after="360" w:line="360" w:lineRule="auto"/>
      <w:jc w:val="center"/>
      <w:outlineLvl w:val="0"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:b/><w:bCs/>
      <w:color w:val="000000"/>
      <w:sz w:val="32"/>
      <w:szCs w:val="32"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="Heading2">
    <w:name w:val="heading 2"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:qFormat/>
    <w:pPr>
      <w:keepNext/>
      <w:keepLines/>
      <w:numPr><w:ilvl w:val="1"/><w:numId w:val="1"/></w:numPr>
      <w:spacing w:before="0" w:after="240" w:line="360" w:lineRule="auto"/>
      <w:jc w:val="both"/>
      <w:outlineLvl w:val="1"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:b/><w:bCs/>
      <w:color w:val="000000"/>
      <w:sz w:val="28"/>
      <w:szCs w:val="28"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="Heading3">
    <w:name w:val="heading 3"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:qFormat/>
    <w:pPr>
      <w:keepNext/>
      <w:keepLines/>
      <w:numPr><w:ilvl w:val="2"/><w:numId w:val="1"/></w:numPr>
      <w:spacing w:before="0" w:after="240" w:line="360" w:lineRule="auto"/>
      <w:jc w:val="both"/>
      <w:outlineLvl w:val="2"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:b/><w:bCs/>
      <w:color w:val="000000"/>
      <w:sz w:val="26"/>
      <w:szCs w:val="26"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="Heading4">
    <w:name w:val="heading 4"/>
    <w:basedOn w:val="Normal"/>
    <w:next w:val="Normal"/>
    <w:qFormat/>
    <w:pPr>
      <w:keepNext/>
      <w:keepLines/>
      <w:numPr><w:ilvl w:val="3"/><w:numId w:val="1"/></w:numPr>
      <w:spacing w:before="0" w:after="120" w:line="360" w:lineRule="auto"/>
      <w:jc w:val="both"/>
      <w:outlineLvl w:val="3"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:b/><w:bCs/>
      <w:i/><w:iCs/>
      <w:color w:val="000000"/>
      <w:sz w:val="26"/>
      <w:szCs w:val="26"/>
    </w:rPr>
  </w:style>

  <!-- TOC Styles (Times New Roman 13pt, clean hierarchy like sample) -->
  <w:style w:type="paragraph" w:styleId="TOC1">
    <w:name w:val="toc 1"/>
    <w:basedOn w:val="Normal"/>
    <w:pPr>
      <w:spacing w:before="40" w:after="80" w:line="300" w:lineRule="auto"/>
      <w:ind w:left="0"/>
      <w:jc w:val="left"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:color w:val="000000"/>
      <w:sz w:val="26"/>
      <w:szCs w:val="26"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="TOC2">
    <w:name w:val="toc 2"/>
    <w:basedOn w:val="Normal"/>
    <w:pPr>
      <w:spacing w:before="20" w:after="60" w:line="300" w:lineRule="auto"/>
      <w:ind w:left="360"/>
      <w:jc w:val="left"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:color w:val="000000"/>
      <w:sz w:val="26"/>
      <w:szCs w:val="26"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="TOC3">
    <w:name w:val="toc 3"/>
    <w:basedOn w:val="Normal"/>
    <w:pPr>
      <w:spacing w:before="20" w:after="60" w:line="300" w:lineRule="auto"/>
      <w:ind w:left="720"/>
      <w:jc w:val="left"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:color w:val="000000"/>
      <w:sz w:val="26"/>
      <w:szCs w:val="26"/>
    </w:rPr>
  </w:style>

  <w:style w:type="paragraph" w:styleId="TOC4">
    <w:name w:val="toc 4"/>
    <w:basedOn w:val="Normal"/>
    <w:pPr>
      <w:spacing w:before="20" w:after="60" w:line="300" w:lineRule="auto"/>
      <w:ind w:left="1080"/>
      <w:jc w:val="left"/>
    </w:pPr>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/>
      <w:color w:val="000000"/>
      <w:sz w:val="26"/>
      <w:szCs w:val="26"/>
    </w:rPr>
  </w:style>
</w:styles>
'@

$documentXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
            xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <w:body>
$($sb.ToString())
    <w:sectPr>
      <w:type w:val="nextPage"/>
      <w:footerReference w:type="default" r:id="rId5"/>
$pageSizeAndMar
      <w:pgNumType w:fmt="lowerRoman" w:start="6"/>
    </w:sectPr>
  </w:body>
</w:document>
"@

if (Test-Path $OutputFile) {
    Remove-Item $OutputFile -Force
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Add-ZipTextEntry([System.IO.Compression.ZipArchive]$Zip, [string]$EntryName, [string]$Content) {
    $entry = $Zip.CreateEntry($EntryName, [System.IO.Compression.CompressionLevel]::Optimal)
    $stream = $entry.Open()
    $writer = New-Object System.IO.StreamWriter($stream, $utf8NoBom)
    $writer.Write($Content)
    $writer.Dispose()
    $stream.Dispose()
}

function Add-ZipBinaryEntry([System.IO.Compression.ZipArchive]$Zip, [string]$EntryName, [string]$FilePath) {
    $entry = $Zip.CreateEntry($EntryName, [System.IO.Compression.CompressionLevel]::Optimal)
    $stream = $entry.Open()
    $bytes = [System.IO.File]::ReadAllBytes($FilePath)
    $stream.Write($bytes, 0, $bytes.Length)
    $stream.Dispose()
}

$zip = [System.IO.Compression.ZipFile]::Open($OutputFile, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    Add-ZipTextEntry $zip '[Content_Types].xml' $contentTypesXml
    Add-ZipTextEntry $zip '_rels/.rels' $relsXml
    Add-ZipTextEntry $zip 'word/_rels/document.xml.rels' $docRelsXml
    Add-ZipTextEntry $zip 'word/settings.xml' $settingsXml
    Add-ZipTextEntry $zip 'word/numbering.xml' $numberingXml
    Add-ZipTextEntry $zip 'word/footer_empty.xml' $footerEmptyXml
    Add-ZipTextEntry $zip 'word/footer_pagenum.xml' $footerPageNumXml
    Add-ZipTextEntry $zip 'word/styles.xml' $stylesXml
    Add-ZipTextEntry $zip 'word/document.xml' $documentXml
    Add-ZipBinaryEntry $zip 'word/media/logo_ktcn_longan.png' $LogoPath
} finally {
    $zip.Dispose()
}

Write-Output "SUCCESS: Created $OutputFile"
