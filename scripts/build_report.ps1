param(
    [string]$ProjectDir = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Drawing

$OutputFile = Join-Path $ProjectDir 'BaoCao_HeThong_DatSan_GiaiDauTheThao.docx'
$LogoPath   = Join-Path $ProjectDir 'tai_lieu_tham_khao\logo_ktcn_longan.png'
$ContentDir = Join-Path $ProjectDir 'noi_dung'

if (!(Test-Path $LogoPath)) { throw "Logo not found: $LogoPath" }

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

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
    return "<w:r><w:rPr><w:rFonts w:ascii=`"Times New Roman`" w:hAnsi=`"Times New Roman`" w:cs=`"Times New Roman`" w:eastAsia=`"Times New Roman`"/>$bTag$iTag<w:color w:val=`"$Color`"/><w:sz w:val=`"$sz`"/><w:szCs w:val=`"$sz`"/></w:rPr><w:t xml:space=`"preserve`">$escaped</w:t></w:r>"
}

# Parse inline **bold**, *italic*, and [CITE:N] (2-way Ctrl+Click bookmark + hyperlink)
$script:BookmarkId = 100
function Convert-InlineRuns {
    param(
        [string]$Text,
        [int]$SizePt = 13,
        [bool]$DefaultBold = $false,
        [bool]$DefaultItalic = $false
    )
    $out = New-Object System.Text.StringBuilder
    $pattern = '(\*\*[^*]+\*\*|\*[^*]+\*|\[CITE:\d+\])'
    $parts = [regex]::Split($Text, $pattern)
    foreach ($part in $parts) {
        if ($part -eq '') { continue }
        if ($part -match '^\[CITE:(\d+)\]$') {
            $num = $Matches[1]
            $bmId = $script:BookmarkId; $script:BookmarkId++
            $run = New-RunXml -Text "[$num]" -SizePt $SizePt -Bold $true -Italic $false -Color '1D4ED8'
            [void]$out.Append("<w:bookmarkStart w:id=`"$bmId`" w:name=`"Cite_$num`"/><w:hyperlink w:anchor=`"Ref_$num`" w:history=`"1`">$run</w:hyperlink><w:bookmarkEnd w:id=`"$bmId`"/>")
        } elseif ($part.StartsWith('**') -and $part.EndsWith('**') -and $part.Length -gt 4) {
            $inner = $part.Substring(2, $part.Length - 4)
            [void]$out.Append((New-RunXml -Text $inner -SizePt $SizePt -Bold $true -Italic $DefaultItalic))
        } elseif ($part.StartsWith('*') -and $part.EndsWith('*') -and $part.Length -gt 2) {
            $inner = $part.Substring(1, $part.Length - 2)
            [void]$out.Append((New-RunXml -Text $inner -SizePt $SizePt -Bold $DefaultBold -Italic $true))
        } else {
            [void]$out.Append((New-RunXml -Text $part -SizePt $SizePt -Bold $DefaultBold -Italic $DefaultItalic))
        }
    }
    return $out.ToString()
}

function New-CoverPara {
    param([string]$Text, [int]$SizePt = 16, [bool]$Bold = $true, [int]$BeforePt = 0, [int]$AfterPt = 6, [int]$Line = 300, [string]$Align = 'center')
    $before = $BeforePt * 20; $after = $AfterPt * 20
    $run = New-RunXml -Text $Text -SizePt $SizePt -Bold $Bold
    return "<w:p><w:pPr><w:spacing w:before=`"$before`" w:after=`"$after`" w:line=`"$Line`" w:lineRule=`"auto`"/><w:jc w:val=`"$Align`"/></w:pPr>$run</w:p>"
}

function New-PlainTitlePara {
    param([string]$Text, [bool]$PageBreakBefore = $false)
    $pb = if ($PageBreakBefore) { '<w:pageBreakBefore/>' } else { '' }
    $run = New-RunXml -Text $Text -SizePt 16 -Bold $true
    return "<w:p><w:pPr>$pb<w:spacing w:before=`"0`" w:after=`"360`" w:line=`"360`" w:lineRule=`"auto`"/><w:jc w:val=`"center`"/></w:pPr>$run</w:p>"
}

function New-PhanPara {
    param([string]$Text, [bool]$PageBreakBefore = $false)
    $pb = if ($PageBreakBefore) { '<w:pageBreakBefore/>' } else { '' }
    $escaped = Escape-Xml $Text
    return "<w:p><w:pPr><w:pStyle w:val=`"Phan`"/>$pb</w:pPr><w:r><w:t xml:space=`"preserve`">$escaped</w:t></w:r></w:p>"
}

function New-HeadingPara {
    param([string]$Text, [int]$Level = 1, [bool]$PageBreakBefore = $false)
    $styleId = "Heading$Level"
    $pb = if ($PageBreakBefore) { '<w:pageBreakBefore/>' } else { '' }
    $escaped = Escape-Xml $Text
    return "<w:p><w:pPr><w:pStyle w:val=`"$styleId`"/>$pb</w:pPr><w:r><w:t xml:space=`"preserve`">$escaped</w:t></w:r></w:p>"
}

function New-SubItemPara {
    param([string]$Text)
    $runs = Convert-InlineRuns -Text $Text -SizePt 13 -DefaultBold $true
    return "<w:p><w:pPr><w:pStyle w:val=`"Normal`"/><w:keepNext/><w:spacing w:before=`"120`" w:after=`"120`" w:line=`"360`" w:lineRule=`"auto`"/><w:jc w:val=`"left`"/></w:pPr>$runs</w:p>"
}

function New-BodyPara {
    param([string]$Text = '', [bool]$Indent = $true, [string]$Align = 'both')
    if ($Text -eq '') {
        return "<w:p><w:pPr><w:pStyle w:val=`"Normal`"/></w:pPr></w:p>"
    }
    $indTag = if ($Indent -and $Align -eq 'both') { '<w:ind w:firstLine="454"/>' } else { '' }
    $runs = Convert-InlineRuns -Text $Text -SizePt 13
    return "<w:p><w:pPr><w:pStyle w:val=`"Normal`"/>$indTag<w:jc w:val=`"$Align`"/></w:pPr>$runs</w:p>"
}

function New-BulletPara {
    param([string]$Text)
    $bullet = New-RunXml -Text "•  " -SizePt 13 -Bold $false
    $runs = Convert-InlineRuns -Text $Text -SizePt 13
    return "<w:p><w:pPr><w:pStyle w:val=`"Normal`"/><w:ind w:left=`"720`" w:hanging=`"280`"/><w:jc w:val=`"both`"/></w:pPr>$bullet$runs</w:p>"
}

function New-FieldPara {
    param([string]$Instruction, [string]$Placeholder)
    $phRun = New-RunXml -Text $Placeholder -SizePt 13 -Italic $true -Color '555555'
    return "<w:p><w:pPr><w:pStyle w:val=`"Normal`"/></w:pPr><w:r><w:fldChar w:fldCharType=`"begin`"/></w:r><w:r><w:instrText xml:space=`"preserve`"> $Instruction </w:instrText></w:r><w:r><w:fldChar w:fldCharType=`"separate`"/></w:r>$phRun<w:r><w:fldChar w:fldCharType=`"end`"/></w:r></w:p>"
}

function New-CaptionPara {
    param([string]$Label, [string]$CaptionText, [bool]$Italic = $false)
    $iTag = if ($Italic) { '<w:i/><w:iCs/>' } else { '' }
    $rPr = "<w:rPr><w:rFonts w:ascii=`"Times New Roman`" w:hAnsi=`"Times New Roman`" w:cs=`"Times New Roman`" w:eastAsia=`"Times New Roman`"/><w:b/><w:bCs/>$iTag<w:color w:val=`"000000`"/><w:sz w:val=`"26`"/><w:szCs w:val=`"26`"/></w:rPr>"
    $rPrText = "<w:rPr><w:rFonts w:ascii=`"Times New Roman`" w:hAnsi=`"Times New Roman`" w:cs=`"Times New Roman`" w:eastAsia=`"Times New Roman`"/>$iTag<w:color w:val=`"000000`"/><w:sz w:val=`"26`"/><w:szCs w:val=`"26`"/></w:rPr>"
    $escLabel = Escape-Xml $Label
    $escCap   = Escape-Xml $CaptionText
    return @"
<w:p>
  <w:pPr>
    <w:pStyle w:val="Caption"/>
    <w:spacing w:before="80" w:after="140" w:line="300" w:lineRule="auto"/>
    <w:jc w:val="center"/>
  </w:pPr>
  <w:r>$rPr<w:t xml:space="preserve">$escLabel </w:t></w:r>
  <w:r>$rPr<w:fldChar w:fldCharType="begin"/></w:r>
  <w:r>$rPr<w:instrText xml:space="preserve"> STYLEREF 1 \s </w:instrText></w:r>
  <w:r>$rPr<w:fldChar w:fldCharType="separate"/></w:r>
  <w:r>$rPr<w:t>1</w:t></w:r>
  <w:r>$rPr<w:fldChar w:fldCharType="end"/></w:r>
  <w:r>$rPr<w:t>.</w:t></w:r>
  <w:r>$rPr<w:fldChar w:fldCharType="begin"/></w:r>
  <w:r>$rPr<w:instrText xml:space="preserve"> SEQ $escLabel \* ARABIC \s 1 </w:instrText></w:r>
  <w:r>$rPr<w:fldChar w:fldCharType="separate"/></w:r>
  <w:r>$rPr<w:t>1</w:t></w:r>
  <w:r>$rPr<w:fldChar w:fldCharType="end"/></w:r>
  <w:r>$rPr<w:t xml:space="preserve">: </w:t></w:r>
  <w:r>$rPrText<w:t xml:space="preserve">$escCap</w:t></w:r>
</w:p>
"@
}

function New-TableXml {
    param([System.Collections.Generic.List[string]]$Rows)
    if ($Rows.Count -lt 2) { return '' }
    $headerCells = ($Rows[0].Trim().Trim('|') -split '\|') | ForEach-Object { $_.Trim() }
    $colCount = $headerCells.Count
    $totalWidth = 9070
    $colWidth = [int]($totalWidth / $colCount)

    $tSb = New-Object System.Text.StringBuilder
    [void]$tSb.AppendLine(@"
<w:tbl>
  <w:tblPr>
    <w:tblW w:w="$totalWidth" w:type="dxa"/>
    <w:jc w:val="center"/>
    <w:tblBorders>
      <w:top w:val="single" w:sz="6" w:space="0" w:color="333333"/>
      <w:left w:val="single" w:sz="6" w:space="0" w:color="333333"/>
      <w:bottom w:val="single" w:sz="6" w:space="0" w:color="333333"/>
      <w:right w:val="single" w:sz="6" w:space="0" w:color="333333"/>
      <w:insideH w:val="single" w:sz="4" w:space="0" w:color="666666"/>
      <w:insideV w:val="single" w:sz="4" w:space="0" w:color="666666"/>
    </w:tblBorders>
    <w:tblCellMar>
      <w:top w:w="80" w:type="dxa"/>
      <w:left w:w="110" w:type="dxa"/>
      <w:bottom w:w="80" w:type="dxa"/>
      <w:right w:w="110" w:type="dxa"/>
    </w:tblCellMar>
  </w:tblPr>
"@)

    for ($r = 0; $r -lt $Rows.Count; $r++) {
        $line = $Rows[$r].Trim()
        # Skip separator row like |---|---|
        if ($r -eq 1 -and $line -match '^\|?[\s:\-\|]+\|?$') { continue }
        $cells = ($line.Trim('|') -split '\|') | ForEach-Object { $_.Trim() }
        $isHeader = ($r -eq 0)
        $trPr = if ($isHeader) { '<w:trPr><w:tblHeader/><w:cantSplit/></w:trPr>' } else { '<w:trPr><w:cantSplit/></w:trPr>' }
        [void]$tSb.AppendLine("<w:tr>$trPr")
        for ($c = 0; $c -lt $colCount; $c++) {
            $cellText = if ($c -lt $cells.Count) { $cells[$c] } else { '' }
            $shd = if ($isHeader) { '<w:shd w:val="clear" w:color="auto" w:fill="E8EEF5"/>' } else { '' }
            $jc  = if ($isHeader) { 'center' } else { 'left' }
            $runs = Convert-InlineRuns -Text $cellText -SizePt 12 -DefaultBold $isHeader
            [void]$tSb.AppendLine(@"
  <w:tc>
    <w:tcPr><w:tcW w:w="$colWidth" w:type="dxa"/>$shd<w:vAlign w:val="center"/></w:tcPr>
    <w:p>
      <w:pPr><w:spacing w:before="20" w:after="20" w:line="276" w:lineRule="auto"/><w:jc w:val="$jc"/></w:pPr>
      $runs
    </w:p>
  </w:tc>
"@)
        }
        [void]$tSb.AppendLine('</w:tr>')
    }
    [void]$tSb.AppendLine('</w:tbl>')
    return $tSb.ToString()
}

# Track dynamic embedded images
$script:ExtraImages = New-Object System.Collections.Generic.List[hashtable]
$script:NextRelId   = 7
$script:NextDocPrId = 2

function New-ImagePara {
    param([string]$RelPath, [double]$WidthCm = 15.0)
    $fullPath = Join-Path $ProjectDir $RelPath
    if (!(Test-Path $fullPath)) {
        return (New-BodyPara -Text "[Không tìm thấy hình ảnh: $RelPath]" -Indent $false -Align 'center')
    }
    $img = [System.Drawing.Image]::FromFile($fullPath)
    $pw = $img.Width; $ph = $img.Height
    $img.Dispose()
    $cx = [long]($WidthCm * 360000)
    $cy = [long]($cx * ($ph / $pw))
    $rId = "rId$($script:NextRelId)"; $script:NextRelId++
    $docPrId = $script:NextDocPrId; $script:NextDocPrId++
    $fileName = [System.IO.Path]::GetFileName($fullPath)
    $mediaTarget = "media/img_${docPrId}_${fileName}"
    $script:ExtraImages.Add(@{ rId = $rId; target = $mediaTarget; source = $fullPath })

    return @"
<w:p>
  <w:pPr>
    <w:keepNext/>
    <w:spacing w:before="120" w:after="60" w:line="240" w:lineRule="auto"/>
    <w:jc w:val="center"/>
  </w:pPr>
  <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0"
                 xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing">
        <wp:extent cx="$cx" cy="$cy"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="$docPrId" name="Image_$docPrId"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">
              <pic:nvPicPr>
                <pic:cNvPr id="$docPrId" name="$fileName"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="$rId"/>
                <a:stretch><a:fillRect/></a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm>
                <a:prstGeom prst="rect"><a:avLst/></a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
  </w:r>
</w:p>
"@
}

# Render a Markdown-like content block into WordprocessingML
function Render-ContentBlock {
    param([string]$BlockText, [System.Text.StringBuilder]$Builder)
    if ([string]::IsNullOrWhiteSpace($BlockText)) { return }
    $lines = $BlockText -split "`r?`n"
    $tableBuf = New-Object System.Collections.Generic.List[string]

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $raw = $lines[$i]
        $trim = $raw.Trim()

        # Table buffering
        if ($trim.StartsWith('|') -and $trim.EndsWith('|')) {
            $tableBuf.Add($trim)
            continue
        } elseif ($tableBuf.Count -gt 0) {
            [void]$Builder.AppendLine((New-TableXml -Rows $tableBuf))
            $tableBuf.Clear()
        }

        if ($trim -eq '') { continue }

        if ($trim -match '^\[PHAN\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-PhanPara -Text $Matches[1] -PageBreakBefore $true))
        } elseif ($trim -match '^\[PHAN_NOPB\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-PhanPara -Text $Matches[1] -PageBreakBefore $false))
        } elseif ($trim -match '^\[H1\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-HeadingPara -Text $Matches[1] -Level 1 -PageBreakBefore $true))
        } elseif ($trim -match '^\[H2\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-HeadingPara -Text $Matches[1] -Level 2))
        } elseif ($trim -match '^\[H3\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-HeadingPara -Text $Matches[1] -Level 3))
        } elseif ($trim -match '^\[H4\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-HeadingPara -Text $Matches[1] -Level 4))
        } elseif ($trim -match '^\[SUB\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-SubItemPara -Text $Matches[1]))
        } elseif ($trim -match '^\[TABLE_CAPTION\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-CaptionPara -Label 'Bảng' -CaptionText $Matches[1] -Italic $false))
        } elseif ($trim -match '^\[IMG:([^|\]]+)(?:\|([0-9.]+))?\]\s*(.*)$') {
            $rel = $Matches[1].Trim()
            $wcm = if ($Matches[2]) { [double]$Matches[2] } else { 15.0 }
            $cap = $Matches[3].Trim()
            [void]$Builder.AppendLine((New-ImagePara -RelPath $rel -WidthCm $wcm))
            if ($cap -ne '') {
                [void]$Builder.AppendLine((New-CaptionPara -Label 'Hình' -CaptionText $cap -Italic $true))
            }
        } elseif ($trim -match '^\[RIGHT\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-BodyPara -Text $Matches[1] -Indent $false -Align 'right'))
        } elseif ($trim -match '^\[CENTER\]\s+(.+)$') {
            [void]$Builder.AppendLine((New-BodyPara -Text $Matches[1] -Indent $false -Align 'center'))
        } elseif ($trim -match '^-\s+(.+)$') {
            [void]$Builder.AppendLine((New-BulletPara -Text $Matches[1]))
        } else {
            [void]$Builder.AppendLine((New-BodyPara -Text $trim -Indent $true -Align 'both'))
        }
    }

    if ($tableBuf.Count -gt 0) {
        [void]$Builder.AppendLine((New-TableXml -Rows $tableBuf))
        $tableBuf.Clear()
    }
}

function Read-PartFile([string]$Name) {
    $p = Join-Path $ContentDir $Name
    if (Test-Path $p) {
        return [System.IO.File]::ReadAllText($p, $utf8NoBom)
    }
    return ''
}

function New-SectionBreakPara([string]$SectPrInnerXml) {
    return "<w:p><w:pPr><w:spacing w:before=`"0`" w:after=`"0`" w:line=`"240`" w:lineRule=`"auto`"/><w:sectPr>$SectPrInnerXml</w:sectPr></w:pPr></w:p>"
}

function New-CoverInfoRow([string]$Label, [string]$Value) {
    $rLabel = New-RunXml -Text $Label -SizePt 14 -Bold $true
    $rVal   = New-RunXml -Text ": $Value" -SizePt 14 -Bold $true
    return "<w:tr><w:tc><w:tcPr><w:tcW w:w=`"3400`" w:type=`"dxa`"/></w:tcPr><w:p><w:pPr><w:spacing w:before=`"40`" w:after=`"100`" w:line=`"360`" w:lineRule=`"auto`"/><w:jc w:val=`"left`"/></w:pPr>$rLabel</w:p></w:tc><w:tc><w:tcPr><w:tcW w:w=`"4800`" w:type=`"dxa`"/></w:tcPr><w:p><w:pPr><w:spacing w:before=`"40`" w:after=`"100`" w:line=`"360`" w:lineRule=`"auto`"/><w:jc w:val=`"left`"/></w:pPr>$rVal</w:p></w:tc></w:tr>"
}

$pageSizeAndMar = @'
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1417" w:right="1134" w:bottom="1417" w:left="1701" w:header="708" w:footer="708" w:gutter="0"/>
'@

$sb = New-Object System.Text.StringBuilder

# ==================== SECTION 1: TRANG BÌA CHÍNH & TRANG BÌA PHỤ ====================
function Add-CoverPageBody {
    param([System.Text.StringBuilder]$Builder, [int]$LogoDocPrId, [bool]$WithBorder)
    [void]$Builder.AppendLine((New-CoverPara -Text 'BỘ GIÁO DỤC VÀ ĐÀO TẠO' -SizePt 14 -Bold $true -BeforePt 6 -AfterPt 0 -Line 280))
    [void]$Builder.AppendLine((New-CoverPara -Text 'TRƯỜNG ĐẠI HỌC KINH TẾ CÔNG NGHIỆP LONG AN' -SizePt 16 -Bold $true -BeforePt 0 -AfterPt 0 -Line 280))
    [void]$Builder.AppendLine((New-CoverPara -Text 'KHOA CÔNG NGHỆ' -SizePt 16 -Bold $true -BeforePt 0 -AfterPt 18 -Line 280))

    [void]$Builder.AppendLine(@"
<w:p>
  <w:pPr><w:spacing w:before="120" w:after="240" w:line="240" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr>
  <w:r><w:drawing>
    <wp:inline distT="0" distB="0" distL="0" distR="0" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing">
      <wp:extent cx="1152000" cy="1072552"/><wp:effectExtent l="0" t="0" r="0" b="0"/>
      <wp:docPr id="$LogoDocPrId" name="Logo_KTCN_LongAn_$LogoDocPrId"/>
      <wp:cNvGraphicFramePr><a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/></wp:cNvGraphicFramePr>
      <a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">
        <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
          <pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:nvPicPr><pic:cNvPr id="$LogoDocPrId" name="logo_ktcn_longan.png"/><pic:cNvPicPr/></pic:nvPicPr>
            <pic:blipFill><a:blip r:embed="rId6"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>
            <pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="1152000" cy="1072552"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>
          </pic:pic>
        </a:graphicData>
      </a:graphic>
    </wp:inline>
  </w:drawing></w:r>
</w:p>
"@)

    [void]$Builder.AppendLine((New-CoverPara -Text 'BÁO CÁO HỌC PHẦN' -SizePt 16 -Bold $true -BeforePt 18 -AfterPt 4 -Line 300))
    [void]$Builder.AppendLine((New-CoverPara -Text 'PHÂN TÍCH VÀ THIẾT KẾ HỆ THỐNG' -SizePt 16 -Bold $true -BeforePt 0 -AfterPt 18 -Line 300))
    [void]$Builder.AppendLine((New-CoverPara -Text 'ĐỀ TÀI:' -SizePt 16 -Bold $true -BeforePt 6 -AfterPt 12 -Line 300))
    [void]$Builder.AppendLine((New-CoverPara -Text 'PHÂN TÍCH VÀ THIẾT KẾ' -SizePt 20 -Bold $true -BeforePt 0 -AfterPt 4 -Line 320))
    [void]$Builder.AppendLine((New-CoverPara -Text 'HỆ THỐNG QUẢN LÝ ĐẶT SÂN VÀ GIẢI ĐẤU THỂ THAO' -SizePt 20 -Bold $true -BeforePt 0 -AfterPt 42 -Line 320))

    $infoRows = (New-CoverInfoRow 'Giảng viên hướng dẫn' 'ThS. NGÔ VĂN LINH') +
                (New-CoverInfoRow 'Sinh viên thực hiện' 'LÊ NHẬT HÀO') +
                (New-CoverInfoRow 'Lớp' '24TH') +
                (New-CoverInfoRow 'MSSV' '2452010041')

    [void]$Builder.AppendLine("<w:tbl><w:tblPr><w:tblW w:w=`"8200`" w:type=`"dxa`"/><w:jc w:val=`"center`"/><w:tblBorders><w:top w:val=`"none`"/><w:left w:val=`"none`"/><w:bottom w:val=`"none`"/><w:right w:val=`"none`"/><w:insideH w:val=`"none`"/><w:insideV w:val=`"none`"/></w:tblBorders></w:tblPr>$infoRows</w:tbl>")

    $dateRun = New-RunXml -Text 'TÂY NINH, NĂM 2026' -SizePt 14 -Bold $true
    if ($WithBorder) {
        [void]$Builder.AppendLine(@"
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
    } else {
        [void]$Builder.AppendLine(@"
<w:p>
  <w:pPr>
    <w:spacing w:before="1400" w:after="0" w:line="300" w:lineRule="auto"/>
    <w:jc w:val="center"/>
    <w:sectPr>
      <w:type w:val="nextPage"/>
      <w:footerReference w:type="default" r:id="rId4"/>
$pageSizeAndMar
    </w:sectPr>
  </w:pPr>
  $dateRun
</w:p>
"@)
    }
}

# Trang bìa chính (Section 1: có khung viền, không số trang)
Add-CoverPageBody -Builder $sb -LogoDocPrId 1 -WithBorder $true
# Trang bìa phụ (Section 2: KHÔNG khung viền, không số trang)
Add-CoverPageBody -Builder $sb -LogoDocPrId 999 -WithBorder $false

# ==================== SECTION 2: LỜI CẢM ƠN, LỜI CAM ĐOAN, NHẬN XÉT GVHD ====================
$camOnText   = Read-PartFile '00a_loi_cam_on.md'
$camDoanText = Read-PartFile '00b_loi_cam_doan.md'

[void]$sb.AppendLine((New-PhanPara -Text 'LỜI CẢM ƠN' -PageBreakBefore $false))
if ($camOnText) { Render-ContentBlock $camOnText $sb } else { [void]$sb.AppendLine((New-BodyPara '')) }

[void]$sb.AppendLine((New-PhanPara -Text 'LỜI CAM ĐOAN' -PageBreakBefore $true))
if ($camDoanText) { Render-ContentBlock $camDoanText $sb } else { [void]$sb.AppendLine((New-BodyPara '')) }

[void]$sb.AppendLine((New-PhanPara -Text 'NHẬN XÉT CỦA GIẢNG VIÊN HƯỚNG DẪN' -PageBreakBefore $true))
for ($i = 0; $i -lt 10; $i++) {
    [void]$sb.AppendLine((New-BodyPara -Text '..........................................................................................................................................' -Indent $false))
}

[void]$sb.AppendLine((New-SectionBreakPara @"
      <w:type w:val="nextPage"/>
      <w:footerReference w:type="default" r:id="rId4"/>
$pageSizeAndMar
"@))

# ==================== SECTION 3: MỤC LỤC & CÁC DANH MỤC (LA MÃ i, ii, iii...) ====================
[void]$sb.AppendLine((New-PlainTitlePara -Text 'MỤC LỤC' -PageBreakBefore $false))
[void]$sb.AppendLine((New-FieldPara -Instruction 'TOC \o "1-4" \h \z \u \t "Phần,1"' -Placeholder 'Đang cập nhật mục lục...'))

[void]$sb.AppendLine((New-PhanPara -Text 'DANH MỤC CÁC TỪ VIẾT TẮT' -PageBreakBefore $true))
$vietTatText = Read-PartFile '00c_tu_viet_tat.md'
if ($vietTatText) { Render-ContentBlock $vietTatText $sb } else { [void]$sb.AppendLine((New-BodyPara '')) }

[void]$sb.AppendLine((New-PhanPara -Text 'DANH MỤC BẢNG BIỂU' -PageBreakBefore $true))
[void]$sb.AppendLine((New-FieldPara -Instruction 'TOC \h \z \c "Bảng"' -Placeholder '(Danh mục bảng biểu sẽ tự động cập nhật.)'))

[void]$sb.AppendLine((New-PhanPara -Text 'DANH MỤC HÌNH ẢNH' -PageBreakBefore $true))
[void]$sb.AppendLine((New-FieldPara -Instruction 'TOC \h \z \c "Hình"' -Placeholder '(Danh mục hình ảnh sẽ tự động cập nhật.)'))

[void]$sb.AppendLine((New-SectionBreakPara @"
      <w:type w:val="nextPage"/>
      <w:footerReference w:type="default" r:id="rId5"/>
$pageSizeAndMar
      <w:pgNumType w:fmt="decimal" w:start="1"/>
"@))

# ==================== SECTION 4: LỜI MỞ ĐẦU, CHƯƠNG 1, CHƯƠNG 2, KẾT LUẬN (Ả RẬP 1, 2, 3...) ====================
$loiMoDau = Read-PartFile '00d_loi_mo_dau.md'
[void]$sb.AppendLine((New-PhanPara -Text 'LỜI MỞ ĐẦU' -PageBreakBefore $false))
if ($loiMoDau) {
    Render-ContentBlock $loiMoDau $sb
} else {
    [void]$sb.AppendLine((New-SubItemPara '1. Lý do chọn đề tài'))
    [void]$sb.AppendLine((New-SubItemPara '2. Mục tiêu đề tài'))
    [void]$sb.AppendLine((New-SubItemPara '3. Đối tượng và phạm vi nghiên cứu'))
    [void]$sb.AppendLine((New-SubItemPara '4. Phương pháp thực hiện'))
    [void]$sb.AppendLine((New-SubItemPara '5. Bố cục báo cáo'))
}

# CHƯƠNG 1
[void]$sb.AppendLine((New-HeadingPara -Text 'CƠ SỞ LÝ THUYẾT' -Level 1 -PageBreakBefore $true))
$c1_1 = Read-PartFile '01_chuong1_1.md'
if ($c1_1) {
    Render-ContentBlock $c1_1 $sb
} else {
    [void]$sb.AppendLine((New-HeadingPara 'Giới thiệu về phân tích và thiết kế hệ thống thông tin' 2))
    [void]$sb.AppendLine((New-HeadingPara 'Khái niệm hệ thống thông tin' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Các thành phần của hệ thống thông tin' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Vai trò của phân tích và thiết kế hệ thống thông tin' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Quy trình phân tích và thiết kế hệ thống thông tin' 3))
}

$c1_23 = Read-PartFile '02_chuong1_2_3.md'
if ($c1_23) {
    Render-ContentBlock $c1_23 $sb
} else {
    [void]$sb.AppendLine((New-HeadingPara 'Phân tích và thiết kế hệ thống theo hướng cấu trúc' 2))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ phân cấp chức năng (Business Function Diagram – BFD)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ luồng dữ liệu (Data Flow Diagram – DFD)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ thực thể – liên kết (Entity Relationship Diagram – ERD)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Phân tích và thiết kế hệ thống theo hướng đối tượng' 2))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ ca sử dụng (Use Case Diagram)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ hoạt động (Activity Diagram)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ tuần tự (Sequence Diagram)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ lớp (Class Diagram)' 3))
}

# CHƯƠNG 2
[void]$sb.AppendLine((New-HeadingPara -Text 'NỘI DUNG THỰC HIỆN' -Level 1 -PageBreakBefore $true))
$c2_1 = Read-PartFile '03_chuong2_1.md'
if ($c2_1) {
    Render-ContentBlock $c2_1 $sb
} else {
    [void]$sb.AppendLine((New-HeadingPara 'Mô tả bài toán' 2))
    [void]$sb.AppendLine((New-HeadingPara 'Giới thiệu hệ thống quản lý đặt sân và giải đấu thể thao' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Khảo sát hiện trạng hệ thống' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Mô tả các quy trình nghiệp vụ' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Các biểu mẫu sử dụng trong quản lý' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Đánh giá hiện trạng và đề xuất giải pháp' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định yêu cầu chức năng' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định yêu cầu phi chức năng' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định các quy tắc nghiệp vụ' 3))
}

$c2_2 = Read-PartFile '04_chuong2_2.md'
if ($c2_2) {
    Render-ContentBlock $c2_2 $sb
} else {
    [void]$sb.AppendLine((New-HeadingPara 'Phân tích và thiết kế hệ thống theo hướng cấu trúc' 2))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ phân cấp chức năng' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ luồng dữ liệu' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ luồng dữ liệu mức ngữ cảnh' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ luồng dữ liệu mức 0' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ luồng dữ liệu mức 1' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ thực thể – liên kết' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định các thực thể và thuộc tính' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định các mối liên kết giữa các thực thể' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Xây dựng sơ đồ thực thể – liên kết' 4))
}

$c2_3 = Read-PartFile '05_chuong2_3.md'
if ($c2_3) {
    Render-ContentBlock $c2_3 $sb
} else {
    [void]$sb.AppendLine((New-HeadingPara 'Phân tích và thiết kế hệ thống theo hướng đối tượng' 2))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ ca sử dụng (Use Case Diagram)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định các tác nhân' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định các ca sử dụng' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ Use Case tổng quát' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ Use Case chi tiết' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Đặc tả các ca sử dụng' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ hoạt động (Activity Diagram)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ tuần tự (Sequence Diagram)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Biểu đồ lớp (Class Diagram)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định các lớp' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định thuộc tính và phương thức của các lớp' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Xác định mối quan hệ giữa các lớp' 4))
    [void]$sb.AppendLine((New-HeadingPara 'Xây dựng biểu đồ lớp' 4))
}

$c2_4 = Read-PartFile '06_chuong2_4.md'
if ($c2_4) {
    Render-ContentBlock $c2_4 $sb
} else {
    [void]$sb.AppendLine((New-HeadingPara 'Thiết kế cơ sở dữ liệu' 2))
    [void]$sb.AppendLine((New-HeadingPara 'Chuyển đổi mô hình thực thể – liên kết sang mô hình dữ liệu quan hệ' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Chuẩn hóa cơ sở dữ liệu' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Sơ đồ cơ sở dữ liệu' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Đặc tả cấu trúc các bảng dữ liệu' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Các ràng buộc toàn vẹn dữ liệu' 3))
}

$c2_5 = Read-PartFile '07_chuong2_5.md'
if ($c2_5) {
    Render-ContentBlock $c2_5 $sb
} else {
    [void]$sb.AppendLine((New-HeadingPara 'Thiết kế giao diện màn hình' 2))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện đăng nhập / đăng ký' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện trang chủ' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện quản lý sân thể thao và khung giờ' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện quản lý khách hàng / đội bóng' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện đặt sân (tra cứu sân trống và lập phiếu đặt)' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện nhận sân, thanh toán và dịch vụ đi kèm' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện đổi / hủy lịch đặt sân' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện quản lý giải đấu và đăng ký tham gia' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện xếp lịch thi đấu, cập nhật tỷ số và bảng xếp hạng' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện thống kê, báo cáo' 3))
    [void]$sb.AppendLine((New-HeadingPara 'Giao diện quản lý tài khoản và phân quyền' 3))
}

# KẾT LUẬN
$ketLuan = Read-PartFile '08_ket_luan.md'
[void]$sb.AppendLine((New-PhanPara -Text 'KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN' -PageBreakBefore $true))
if ($ketLuan) {
    Render-ContentBlock $ketLuan $sb
} else {
    [void]$sb.AppendLine((New-SubItemPara '1. Kết quả đạt được'))
    [void]$sb.AppendLine((New-SubItemPara '2. Hạn chế của đề tài'))
    [void]$sb.AppendLine((New-SubItemPara '3. Hướng phát triển'))
}

[void]$sb.AppendLine((New-SectionBreakPara @"
      <w:type w:val="nextPage"/>
      <w:footerReference w:type="default" r:id="rId5"/>
$pageSizeAndMar
      <w:pgNumType w:fmt="decimal"/>
"@))

# ==================== SECTION 5: TÀI LIỆU THAM KHẢO (ĐÁNH SỐ TỰ ĐỘNG + CTRL+CLICK NHẢY LÊN NỘI DUNG) ====================
[void]$sb.AppendLine((New-PhanPara -Text 'TÀI LIỆU THAM KHẢO' -PageBreakBefore $false))

$refList = @(
    @{ n=1; author='Nguyễn Văn Vỵ (2015), '; title='Giáo trình Phân tích và Thiết kế Hệ thống Thông tin'; pub=', Nhà xuất bản Đại học Quốc gia Hà Nội.' },
    @{ n=2; author='Đặng Văn Đức (2014), '; title='Phân tích thiết kế hướng đối tượng bằng UML'; pub=', Nhà xuất bản Giáo dục Việt Nam.' },
    @{ n=3; author='Nguyễn Văn Ba (2012), '; title='Phân tích và thiết kế hệ thống thông tin'; pub=', Nhà xuất bản Đại học Quốc gia Hà Nội.' },
    @{ n=4; author='Ngô Văn Linh (2025), '; title='Bài giảng học phần Phân tích và Thiết kế Hệ thống'; pub=', Khoa Công nghệ, Trường Đại học Kinh tế Công nghiệp Long An.' },
    @{ n=5; author='Lê Tiến Vương (2016), '; title='Nhập môn Cơ sở dữ liệu quan hệ'; pub=', Nhà xuất bản Khoa học và Kỹ thuật.' },
    @{ n=6; author='Phạm Hữu Khang (2018), '; title='Phân tích thiết kế cơ sở dữ liệu quan hệ với SQL Server'; pub=', Nhà xuất bản Lao động – Xã hội.' },
    @{ n=7; author='Trần Đình Quế và Nguyễn Mạnh Hùng (2017), '; title='Phân tích và thiết kế hệ thống thông tin hiện đại'; pub=', Học viện Công nghệ Bưu chính Viễn thông.' }
)

foreach ($ref in $refList) {
    $n = $ref.n
    $bmId = $script:BookmarkId; $script:BookmarkId++
    $rPrNum = '<w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:b/><w:bCs/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr>'
    $rAuth  = New-RunXml -Text $ref.author -SizePt 13 -Bold $false -Italic $false -Color '000000'
    $rTitle = New-RunXml -Text $ref.title  -SizePt 13 -Bold $false -Italic $true  -Color '000000'
    $rPub   = New-RunXml -Text $ref.pub    -SizePt 13 -Bold $false -Italic $false -Color '000000'
    [void]$sb.AppendLine(@"
<w:p>
  <w:pPr>
    <w:pStyle w:val="Normal"/>
    <w:ind w:left="540" w:hanging="540"/>
    <w:jc w:val="both"/>
  </w:pPr>
  <w:bookmarkStart w:id="$bmId" w:name="Ref_$n"/>
  <w:hyperlink w:anchor="Cite_$n" w:history="1" w:tooltip="Giữ Ctrl + chuột trái để nhảy lên đoạn nội dung trích dẫn [$n]">
    <w:r>$rPrNum<w:t>[</w:t></w:r>
    <w:r>$rPrNum<w:fldChar w:fldCharType="begin"/></w:r>
    <w:r>$rPrNum<w:instrText xml:space="preserve"> SEQ TLTK \* ARABIC </w:instrText></w:r>
    <w:r>$rPrNum<w:fldChar w:fldCharType="separate"/></w:r>
    <w:r>$rPrNum<w:t>$n</w:t></w:r>
    <w:r>$rPrNum<w:fldChar w:fldCharType="end"/></w:r>
    <w:r>$rPrNum<w:t xml:space="preserve">]  </w:t></w:r>
    $rAuth$rTitle$rPub
  </w:hyperlink>
  <w:bookmarkEnd w:id="$bmId"/>
</w:p>
"@)
}

# ==================== XML PARTS ====================
$contentTypesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Default Extension="png" ContentType="image/png"/>
  <Default Extension="jpg" ContentType="image/jpeg"/>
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

$extraRelLines = ($script:ExtraImages | ForEach-Object {
    "  <Relationship Id=`"$($_.rId)`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/image`" Target=`"$($_.target)`"/>"
}) -join "`n"

$docRelsXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering" Target="numbering.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>
  <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer_empty.xml"/>
  <Relationship Id="rId5" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer_pagenum.xml"/>
  <Relationship Id="rId6" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/logo_ktcn_longan.png"/>
$extraRelLines
</Relationships>
"@

$settingsXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:settings xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:updateFields w:val="true"/>
  <w:defaultTabStop w:val="720"/>
</w:settings>
'@

$footerEmptyXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:p/></w:ftr>
'@

$footerPageNumXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:p>
    <w:pPr><w:jc w:val="right"/></w:pPr>
    <w:r><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr><w:fldChar w:fldCharType="begin"/></w:r>
    <w:r><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr><w:instrText xml:space="preserve"> PAGE </w:instrText></w:r>
    <w:r><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr><w:fldChar w:fldCharType="separate"/></w:r>
    <w:r><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr><w:t>1</w:t></w:r>
    <w:r><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr><w:fldChar w:fldCharType="end"/></w:r>
  </w:p>
</w:ftr>
'@

$numberingXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:numbering xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:abstractNum w:abstractNumId="1">
    <w:multiLevelType w:val="multilevel"/>
    <w:lvl w:ilvl="0"><w:start w:val="1"/><w:numFmt w:val="decimal"/><w:pStyle w:val="Heading1"/><w:suff w:val="space"/><w:lvlText w:val="CHƯƠNG %1:"/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="0" w:hanging="0"/></w:pPr></w:lvl>
    <w:lvl w:ilvl="1"><w:start w:val="1"/><w:numFmt w:val="decimal"/><w:pStyle w:val="Heading2"/><w:suff w:val="space"/><w:lvlText w:val="%1.%2."/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="0" w:hanging="0"/></w:pPr></w:lvl>
    <w:lvl w:ilvl="2"><w:start w:val="1"/><w:numFmt w:val="decimal"/><w:pStyle w:val="Heading3"/><w:suff w:val="space"/><w:lvlText w:val="%1.%2.%3."/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="0" w:hanging="0"/></w:pPr></w:lvl>
    <w:lvl w:ilvl="3"><w:start w:val="1"/><w:numFmt w:val="decimal"/><w:pStyle w:val="Heading4"/><w:suff w:val="space"/><w:lvlText w:val="%1.%2.%3.%4."/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="0" w:hanging="0"/></w:pPr></w:lvl>
  </w:abstractNum>
  <w:num w:numId="1"><w:abstractNumId w:val="1"/></w:num>
</w:numbering>
'@

$stylesXml = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:docDefaults>
    <w:rPrDefault><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/><w:lang w:val="vi-VN"/></w:rPr></w:rPrDefault>
    <w:pPrDefault><w:pPr><w:spacing w:before="0" w:after="120" w:line="360" w:lineRule="auto"/><w:jc w:val="both"/></w:pPr></w:pPrDefault>
  </w:docDefaults>
  <w:style w:type="paragraph" w:default="1" w:styleId="Normal">
    <w:name w:val="Normal"/><w:qFormat/>
    <w:pPr><w:spacing w:before="0" w:after="120" w:line="360" w:lineRule="auto"/><w:jc w:val="both"/></w:pPr>
    <w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Caption">
    <w:name w:val="caption"/><w:basedOn w:val="Normal"/>
    <w:pPr><w:spacing w:before="80" w:after="140" w:line="300" w:lineRule="auto"/><w:jc w:val="center"/></w:pPr>
    <w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:customStyle="1" w:styleId="Phan">
    <w:name w:val="Phần"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/>
    <w:pPr><w:keepNext/><w:keepLines/><w:spacing w:before="0" w:after="360" w:line="360" w:lineRule="auto"/><w:jc w:val="center"/><w:outlineLvl w:val="0"/></w:pPr>
    <w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:b/><w:bCs/><w:color w:val="000000"/><w:sz w:val="32"/><w:szCs w:val="32"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading1">
    <w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/>
    <w:pPr><w:keepNext/><w:keepLines/><w:numPr><w:ilvl w:val="0"/><w:numId w:val="1"/></w:numPr><w:spacing w:before="0" w:after="360" w:line="360" w:lineRule="auto"/><w:jc w:val="center"/><w:outlineLvl w:val="0"/></w:pPr>
    <w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:b/><w:bCs/><w:color w:val="000000"/><w:sz w:val="32"/><w:szCs w:val="32"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading2">
    <w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/>
    <w:pPr><w:keepNext/><w:keepLines/><w:numPr><w:ilvl w:val="1"/><w:numId w:val="1"/></w:numPr><w:spacing w:before="120" w:after="200" w:line="360" w:lineRule="auto"/><w:jc w:val="both"/><w:outlineLvl w:val="1"/></w:pPr>
    <w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:b/><w:bCs/><w:color w:val="000000"/><w:sz w:val="28"/><w:szCs w:val="28"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading3">
    <w:name w:val="heading 3"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/>
    <w:pPr><w:keepNext/><w:keepLines/><w:numPr><w:ilvl w:val="2"/><w:numId w:val="1"/></w:numPr><w:spacing w:before="80" w:after="160" w:line="360" w:lineRule="auto"/><w:jc w:val="both"/><w:outlineLvl w:val="2"/></w:pPr>
    <w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:b/><w:bCs/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading4">
    <w:name w:val="heading 4"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/>
    <w:pPr><w:keepNext/><w:keepLines/><w:numPr><w:ilvl w:val="3"/><w:numId w:val="1"/></w:numPr><w:spacing w:before="60" w:after="120" w:line="360" w:lineRule="auto"/><w:jc w:val="both"/><w:outlineLvl w:val="3"/></w:pPr>
    <w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:b/><w:bCs/><w:i/><w:iCs/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="TOC1"><w:name w:val="toc 1"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:before="40" w:after="60" w:line="300" w:lineRule="auto"/><w:ind w:left="0"/><w:jc w:val="left"/></w:pPr><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="TOC2"><w:name w:val="toc 2"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:before="20" w:after="40" w:line="300" w:lineRule="auto"/><w:ind w:left="360"/><w:jc w:val="left"/></w:pPr><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="TOC3"><w:name w:val="toc 3"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:before="20" w:after="40" w:line="300" w:lineRule="auto"/><w:ind w:left="720"/><w:jc w:val="left"/></w:pPr><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr></w:style>
  <w:style w:type="paragraph" w:styleId="TOC4"><w:name w:val="toc 4"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:before="20" w:after="40" w:line="300" w:lineRule="auto"/><w:ind w:left="1080"/><w:jc w:val="left"/></w:pPr><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" w:eastAsia="Times New Roman"/><w:color w:val="000000"/><w:sz w:val="26"/><w:szCs w:val="26"/></w:rPr></w:style>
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
      <w:pgNumType w:fmt="decimal"/>
    </w:sectPr>
  </w:body>
</w:document>
"@

if (Test-Path $OutputFile) { Remove-Item $OutputFile -Force }

function Add-ZipTextEntry([System.IO.Compression.ZipArchive]$Zip, [string]$EntryName, [string]$Content) {
    $entry = $Zip.CreateEntry($EntryName, [System.IO.Compression.CompressionLevel]::Optimal)
    $s = $entry.Open()
    $w = New-Object System.IO.StreamWriter($s, $utf8NoBom)
    $w.Write($Content); $w.Dispose(); $s.Dispose()
}

function Add-ZipBinaryEntry([System.IO.Compression.ZipArchive]$Zip, [string]$EntryName, [string]$FilePath) {
    $entry = $Zip.CreateEntry($EntryName, [System.IO.Compression.CompressionLevel]::Optimal)
    $s = $entry.Open()
    $bytes = [System.IO.File]::ReadAllBytes($FilePath)
    $s.Write($bytes, 0, $bytes.Length); $s.Dispose()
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
    foreach ($imgItem in $script:ExtraImages) {
        Add-ZipBinaryEntry $zip ("word/" + $imgItem.target) $imgItem.source
    }
} finally {
    $zip.Dispose()
}

# Automatically add Vietnamese Bibliography Sources + update TOC, List of Figures, List of Tables, Bibliography via Word COM
$bibSources = @(
    '<b:Source xmlns:b="http://schemas.openxmlformats.org/officeDocument/2006/bibliography"><b:Tag>NguyenVanVy2015</b:Tag><b:SourceType>Book</b:SourceType><b:Author><b:Author><b:NameList><b:Person><b:Last>Nguyễn Văn Vỵ</b:Last></b:Person></b:NameList></b:Author></b:Author><b:Title>Giáo trình Phân tích và Thiết kế Hệ thống Thông tin</b:Title><b:Year>2015</b:Year><b:City>Hà Nội</b:City><b:Publisher>Nhà xuất bản Đại học Quốc gia Hà Nội</b:Publisher><b:LCID>1066</b:LCID></b:Source>',
    '<b:Source xmlns:b="http://schemas.openxmlformats.org/officeDocument/2006/bibliography"><b:Tag>DangVanDuc2014</b:Tag><b:SourceType>Book</b:SourceType><b:Author><b:Author><b:NameList><b:Person><b:Last>Đặng Văn Đức</b:Last></b:Person></b:NameList></b:Author></b:Author><b:Title>Phân tích thiết kế hướng đối tượng bằng UML</b:Title><b:Year>2014</b:Year><b:City>Hà Nội</b:City><b:Publisher>Nhà xuất bản Giáo dục Việt Nam</b:Publisher><b:LCID>1066</b:LCID></b:Source>',
    '<b:Source xmlns:b="http://schemas.openxmlformats.org/officeDocument/2006/bibliography"><b:Tag>NguyenVanBa2012</b:Tag><b:SourceType>Book</b:SourceType><b:Author><b:Author><b:NameList><b:Person><b:Last>Nguyễn Văn Ba</b:Last></b:Person></b:NameList></b:Author></b:Author><b:Title>Phân tích và thiết kế hệ thống thông tin</b:Title><b:Year>2012</b:Year><b:City>Hà Nội</b:City><b:Publisher>Nhà xuất bản Đại học Quốc gia Hà Nội</b:Publisher><b:LCID>1066</b:LCID></b:Source>',
    '<b:Source xmlns:b="http://schemas.openxmlformats.org/officeDocument/2006/bibliography"><b:Tag>NgoVanLinh2025</b:Tag><b:SourceType>Book</b:SourceType><b:Author><b:Author><b:NameList><b:Person><b:Last>Ngô Văn Linh</b:Last></b:Person></b:NameList></b:Author></b:Author><b:Title>Bài giảng học phần Phân tích và Thiết kế Hệ thống</b:Title><b:Year>2025</b:Year><b:City>Long An</b:City><b:Publisher>Khoa Công nghệ, Trường Đại học Kinh tế Công nghiệp Long An</b:Publisher><b:LCID>1066</b:LCID></b:Source>',
    '<b:Source xmlns:b="http://schemas.openxmlformats.org/officeDocument/2006/bibliography"><b:Tag>LeTienVuong2016</b:Tag><b:SourceType>Book</b:SourceType><b:Author><b:Author><b:NameList><b:Person><b:Last>Lê Tiến Vương</b:Last></b:Person></b:NameList></b:Author></b:Author><b:Title>Nhập môn Cơ sở dữ liệu quan hệ</b:Title><b:Year>2016</b:Year><b:City>Hà Nội</b:City><b:Publisher>Nhà xuất bản Khoa học và Kỹ thuật</b:Publisher><b:LCID>1066</b:LCID></b:Source>',
    '<b:Source xmlns:b="http://schemas.openxmlformats.org/officeDocument/2006/bibliography"><b:Tag>PhamHuuKhang2018</b:Tag><b:SourceType>Book</b:SourceType><b:Author><b:Author><b:NameList><b:Person><b:Last>Phạm Hữu Khang</b:Last></b:Person></b:NameList></b:Author></b:Author><b:Title>Phân tích thiết kế cơ sở dữ liệu quan hệ với SQL Server</b:Title><b:Year>2018</b:Year><b:City>TP. Hồ Chí Minh</b:City><b:Publisher>Nhà xuất bản Lao động – Xã hội</b:Publisher><b:LCID>1066</b:LCID></b:Source>',
    '<b:Source xmlns:b="http://schemas.openxmlformats.org/officeDocument/2006/bibliography"><b:Tag>TranDinhQue2017</b:Tag><b:SourceType>Book</b:SourceType><b:Author><b:Author><b:NameList><b:Person><b:Last>Trần Đình Quế</b:Last></b:Person><b:Person><b:Last>Nguyễn Mạnh Hùng</b:Last></b:Person></b:NameList></b:Author></b:Author><b:Title>Phân tích và thiết kế hệ thống thông tin hiện đại</b:Title><b:Year>2017</b:Year><b:City>Hà Nội</b:City><b:Publisher>Học viện Công nghệ Bưu chính Viễn thông</b:Publisher><b:LCID>1066</b:LCID></b:Source>'
)

$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
try {
    $doc = $word.Documents.Open($OutputFile)
    # Switch Word Bibliography style to numbered IEEE ([1], [2], [3]...)
    try {
        $doc.Bibliography.BibliographyStyle = 'IEEE'
    } catch {
        $doc.Bibliography.BibliographyStyle = 'ISO 690 - Numerical Reference'
    }
    foreach ($srcXml in $bibSources) {
        try { $doc.Bibliography.Sources.Add($srcXml) | Out-Null } catch {}
    }
    $doc.Fields.Update() | Out-Null
    foreach ($toc in $doc.TablesOfContents) { $toc.Update() }
    foreach ($tof in $doc.TablesOfFigures) { $tof.Update() }
    # Verify rendered Bibliography text
    foreach ($f in $doc.Fields) {
        if ($f.Code.Text -match 'BIBLIOGRAPHY') {
            $f.Update() | Out-Null
            Write-Output "=== AUTO BIBLIOGRAPHY ==="
            Write-Output $f.Result.Text
        }
    }
    $doc.Save()
    $pages = $doc.ComputeStatistics(2)
    Write-Output "BUILD_SUCCESS: $OutputFile | TotalPages=$pages | Images=$($script:ExtraImages.Count) | BibSources=$($doc.Bibliography.Sources.Count)"
    $doc.Close()
} finally {
    $word.Quit()
    [System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null
}
