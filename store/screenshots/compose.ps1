param([string]$OutputDir = (Join-Path $PSScriptRoot '../../build/lumi-store'))
$repo = Join-Path $PSScriptRoot '../..'
$dir = $OutputDir
$artdir = Join-Path $PSScriptRoot 'art'
$headlines = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot 'headlines.json') | ConvertFrom-Json
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference="Stop"
$names='01_today','02_shots','03_progress','04_meals','05_check_in','06_water'
$inks='FFFFFF','38241F','FFFFFF','492615','FFFFFF','073D46'
$colors='0F615B','F2C39E','19173E','EDAD59','553658','0A787D'
$fonts=New-Object Drawing.Text.PrivateFontCollection
$fonts.AddFontFile("$repo\assets\fonts\Outfit-ExtraBold.ttf")
function New-CanvasGraphics($bmp){
 $gfx=[Drawing.Graphics]::FromImage($bmp)
 $gfx.InterpolationMode='HighQualityBicubic'
 $gfx.PixelOffsetMode='HighQuality'
 $gfx.SmoothingMode='AntiAlias'
 $gfx.TextRenderingHint='AntiAliasGridFit'
 return $gfx
}
function New-Shape($x,$y,$w,$h,$r){
 $shape=New-Object Drawing.Drawing2D.GraphicsPath
 $dia=$r*2
 $shape.AddArc($x,$y,$dia,$dia,180,90)
 $shape.AddArc(($x+$w-$dia),$y,$dia,$dia,270,90)
 $shape.AddArc(($x+$w-$dia),($y+$h-$dia),$dia,$dia,0,90)
 $shape.AddArc($x,($y+$h-$dia),$dia,$dia,90,90)
 $shape.CloseFigure()
 return $shape
}
function Write-Heading($str,$y,$size,$ink,$limit){
 $s=[Drawing.StringFormat]::GenericTypographic
 $path=New-Object Drawing.Drawing2D.GraphicsPath
 $path.FillMode=[Drawing.Drawing2D.FillMode]::Winding
 $path.AddString($str,$fonts.Families[0],1,[single]$size,[Drawing.PointF]::new(0,0),$s)
 $b=$path.GetBounds()
 $fac=[Math]::Min([double]1,[double]($limit/$b.Width))
 $matrix=[Drawing.Drawing2D.Matrix]::new()
 $matrix.Translate([single](($W-$b.Width*$fac)/2-$b.X*$fac),[single]($y-$b.Y*$fac))
 $matrix.Scale([single]$fac,[single]$fac)
 $path.Transform($matrix)
 $actual=$path.GetBounds()
 if($actual.Left -lt 0 -or $actual.Right -gt $W){throw "Heading overflow: $str $actual"}
 $brush=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml("#$ink"))
 if($ink -eq 'FFFFFF'){
 $shadow=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(65,6,29,52))
 $g.TranslateTransform(0,($W*.005))
 $g.FillPath($shadow,$path)
 $g.ResetTransform()
 $shadow.Dispose()
 }
 $g.FillPath($brush,$path)
 $brush.Dispose()
 $path.Dispose()
 $matrix.Dispose()
}
function Add-Panel($src,$pos,$width,$top,$bottom,$frame){
 $x=[int](($W-$width)/2)
 $sy=[int]($top*$src.Width/320)
 $sh=[int](($bottom-$top)*$src.Width/320)
 $height=[int]($width*$sh/$src.Width)
 $rad=[int]($width*.078)
 $rim=if($frame){[int]($W*.012)}else{0}
 $shape=New-Shape ($x-$rim) ($pos-$rim) ($width+2*$rim) ($height+2*$rim) ($rad+$rim)
 $g.FillPath([Drawing.Brushes]::Black,$shape)
 $shape.Dispose()
 $shape=New-Shape $x $pos $width $height $rad
 $g.SetClip($shape)
 $g.DrawImage($src,[Drawing.Rectangle]::new($x,$pos,$width,$height),0,$sy,$src.Width,$sh,[Drawing.GraphicsUnit]::Pixel)
 $g.ResetClip()
 $shape.Dispose()
}
foreach($lang in 'en','tr'){
 $titles=$headlines.$lang
 foreach($plat in 'ios','android'){
 $ios=$plat -eq 'ios'
 $W=if($ios){1320}else{1080}
 $H=if($ios){2868}else{1920}
 $dest=Join-Path $dir "$plat/$lang"
 [IO.Directory]::CreateDirectory($dest) | Out-Null
 $tw=302
 $th=[int]($tw*$H/$W)
 $sheet=[Drawing.Bitmap]::new((3*$tw+12),(2*$th+6))
 $sg=New-CanvasGraphics $sheet
 $sg.Clear([Drawing.Color]::White)
 for($i=0;$i -lt 6;$i++){
 $bmp=[Drawing.Bitmap]::new($W,$H,[Drawing.Imaging.PixelFormat]::Format24bppRgb)
 $g=New-CanvasGraphics $bmp
 $g.Clear([Drawing.ColorTranslator]::FromHtml('#'+$colors[$i]))
 $art=[Drawing.Image]::FromFile("$artdir/"+$names[$i]+".png")
 $src=[Drawing.Image]::FromFile("$PSScriptRoot/sources/$plat/$lang/"+$names[$i]+".png")
 $g.DrawImage($art,0,0,$W,$W)
 $art.Dispose()
 $lines=$titles[$i].Split('|')
 if($i -eq 0){
 Write-Heading 'Lumi' ($W*.035) ($W*.082) $inks[$i] ($W*.32)
 Write-Heading $lines[0] ($W*.135) ($W*.171) $inks[$i] ($W*.913)
 }else{
 Write-Heading $lines[0] ($W*.041) ($W*.116) $inks[$i] ($W*.91)
 Write-Heading $lines[1] ($W*.158) ($W*.116) $inks[$i] ($W*.902)
 }
 $y=[int]($W*(@(.87,.905,.902,.937,.897,.903)[$i]))
 $top=0
 if($i -eq 4){$top=if($ios){92}else{76}}
 $bottom=if($ios){695}else{568}
 $width=[int]($W*(@(.925,.94,.935,.94,.94,.94)[$i]))
 if($i -eq 3){$y=if($ios){[int]($W*.701)}else{[int]($W*.657)};$width=if($ios){[int]($W*.922)}else{[int]($W*.85)}}
 if($i -eq 3 -and !$ios){$top=47}; if($i -eq 3){$bottom=if($ios){695}else{568}}
 if($i -eq 5){$top=0}
 Add-Panel $src $y $width $top $bottom $true
 $bmp.Save((Join-Path $dest ($names[$i]+'.png')),[Drawing.Imaging.ImageFormat]::Png)
 $sg.DrawImage($bmp,[int](($i%3)*($tw+6)),[int]([Math]::Floor($i/3)*($th+6)),$tw,$th)
 $src.Dispose()
 $g.Dispose()
 $bmp.Dispose()
 }
 $sheet.Save((Join-Path $dir ('contact_'+$plat+'_'+$lang+'.png')),[Drawing.Imaging.ImageFormat]::Png)
 $sg.Dispose()
 $sheet.Dispose()
 }
}
