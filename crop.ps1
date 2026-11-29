Add-Type -AssemblyName System.Drawing
$a = [System.Drawing.Bitmap]::FromFile('D:\CraftNative\shots\split-thin.png')
$b = [System.Drawing.Bitmap]::FromFile('D:\CraftNative\shots\split-glass.png')
$rect = New-Object System.Drawing.Rectangle 230, 250, 490, 400
$out = New-Object System.Drawing.Bitmap 980, 400
$g = [System.Drawing.Graphics]::FromImage($out)
$g.DrawImage($a, (New-Object System.Drawing.Rectangle 0,0,490,400), $rect, [System.Drawing.GraphicsUnit]::Pixel)
$g.DrawImage($b, (New-Object System.Drawing.Rectangle 490,0,490,400), $rect, [System.Drawing.GraphicsUnit]::Pixel)
$out.Save('D:\CraftNative\shots\compare.png')
# average colour of a patch on a cavity wall (inside the pocket) in each
function Avg($bmp, $x0, $y0, $w, $h) { $r=0;$gg=0;$bb=0;$n=0; for($x=$x0;$x -lt $x0+$w;$x++){for($y=$y0;$y -lt $y0+$h;$y++){$c=$bmp.GetPixel($x,$y);$r+=$c.R;$gg+=$c.G;$bb+=$c.B;$n++}}; '{0:N0},{1:N0},{2:N0}' -f ($r/$n),($gg/$n),($bb/$n) }
"thin   patch1: " + (Avg $a 300 520 30 20) + "   patch2: " + (Avg $a 560 420 30 20)
"glass  patch1: " + (Avg $b 300 520 30 20) + "   patch2: " + (Avg $b 560 420 30 20)
