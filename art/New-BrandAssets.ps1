param([string]$OutputDirectory = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

function Fill-Block($Graphics, $Hex, $X, $Y, $Width, $Height) {
    $brush = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml($Hex))
    try { $Graphics.FillRectangle($brush, [single]$X, [single]$Y, [single]$Width, [single]$Height) }
    finally { $brush.Dispose() }
}

function Draw-Mark($Graphics) {
    Fill-Block $Graphics '#0D1222' 0 0 80 80
    Fill-Block $Graphics '#7756D9' 4 4 72 72
    Fill-Block $Graphics '#20223D' 8 8 64 64
    Fill-Block $Graphics '#AC91FF' 12 12 56 3
    $glyphs = @(
        @{ X = 16; Rows = @('11110','10001','10001','11110','10100','10010','10001') },
        @{ X = 44; Rows = @('10001','10001','10001','10001','10001','10001','01110') }
    )
    foreach ($glyph in $glyphs) {
        for ($row = 0; $row -lt $glyph.Rows.Count; $row++) {
            for ($col = 0; $col -lt 5; $col++) {
                if ($glyph.Rows[$row][$col] -eq '1') {
                    Fill-Block $Graphics '#F6F1FF' ($glyph.X + $col * 4) (19 + $row * 4) 4 4
                }
            }
        }
    }
    Fill-Block $Graphics '#F6C66F' 19 53 5 5
    Fill-Block $Graphics '#F6C66F' 24 58 5 5
    Fill-Block $Graphics '#F6C66F' 29 63 5 5
    Fill-Block $Graphics '#F6C66F' 34 58 5 5
    Fill-Block $Graphics '#F6C66F' 39 53 5 5
    Fill-Block $Graphics '#F6C66F' 44 48 5 5
    Fill-Block $Graphics '#66DFCA' 55 57 8 4
    Fill-Block $Graphics '#66DFCA' 57 55 4 8
}

function Save-Mark($Size, $Name) {
    $bitmap = [System.Drawing.Bitmap]::new($Size, $Size)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::None
        $graphics.ScaleTransform([single]($Size / 80.0), [single]($Size / 80.0))
        Draw-Mark $graphics
        $bitmap.Save((Join-Path $OutputDirectory $Name), [System.Drawing.Imaging.ImageFormat]::Png)
    } finally { $graphics.Dispose(); $bitmap.Dispose() }
}

function Draw-Text($Graphics, $Text, $Size, $Hex, $X, $Y, $Bold = $false) {
    $style = if ($Bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    $font = [System.Drawing.Font]::new('Segoe UI', [single]$Size, $style, [System.Drawing.GraphicsUnit]::Pixel)
    $brush = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml($Hex))
    try { $Graphics.DrawString($Text, $font, $brush, [single]$X, [single]$Y) }
    finally { $brush.Dispose(); $font.Dispose() }
}

Save-Mark 80 'icon.png'
Save-Mark 512 'icon_workshop.png'
$banner = [System.Drawing.Bitmap]::new(1280, 720)
$canvas = [System.Drawing.Graphics]::FromImage($banner)
try {
    $canvas.Clear([System.Drawing.ColorTranslator]::FromHtml('#0D1222'))
    $canvas.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    for ($x = 0; $x -lt 1280; $x += 40) { Fill-Block $canvas '#13192C' $x 0 1 720 }
    for ($y = 0; $y -lt 720; $y += 40) { Fill-Block $canvas '#13192C' 0 $y 1280 1 }
    Fill-Block $canvas '#9F80FF' 72 76 72 7
    Draw-Text $canvas 'ProjectRu' 66 '#F6F1FF' 68 123 $true
    Draw-Text $canvas 'FARGO FIX' 102 '#F6C66F' 65 197 $true
    Draw-Text $canvas "Fargo's Souls 2.0 + Project tRU" 34 '#C1C9DE' 73 337
    Draw-Text $canvas "Встроенный русский перевод Fargo's." 31 '#F6F1FF' 73 414
    Draw-Text $canvas 'Переводы остальных модов — от Project tRU.' 28 '#C1C9DE' 73 460
    Fill-Block $canvas '#2E294E' 73 576 530 46
    Draw-Text $canvas 'НЕОФИЦИАЛЬНЫЙ ПАТЧ СОВМЕСТИМОСТИ' 19 '#CDBDFF' 88 587 $true
    Draw-Text $canvas 'tModLoader 2026.10  /  Project tRU 3.2.1.157' 20 '#8D9AB9' 73 647
    $state = $canvas.Save()
    $canvas.TranslateTransform(930, 210)
    $canvas.ScaleTransform(3, 3)
    Draw-Mark $canvas
    $canvas.Restore($state)
    $banner.Save((Join-Path $OutputDirectory 'art\promo-banner.png'), [System.Drawing.Imaging.ImageFormat]::Png)
} finally { $canvas.Dispose(); $banner.Dispose() }
Write-Output 'Created icon.png (80x80), icon_workshop.png (512x512), art/promo-banner.png (1280x720).'
