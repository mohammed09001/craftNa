param([string]$Stl, [string]$Tag, [string]$Bias, [string]$Soft)
Add-Type -AssemblyName System.Drawing
& D:\CraftNative\shot-shadow.ps1 -Name "m-$Tag-off" -Stl $Stl -Extra '--no-shadows' | Out-Null
& D:\CraftNative\shot-shadow.ps1 -Name "m-$Tag-on" -Stl $Stl -Extra "--shadow-bias $Bias --shadow-softness $Soft" | Out-Null
$a = [Drawing.Bitmap]::FromFile("D:\CraftNative\shots\m-$Tag-off.png"); $b = [Drawing.Bitmap]::FromFile("D:\CraftNative\shots\m-$Tag-on.png")
$diff = 0; $darker = 0; $big = 0; $tot = 0
for ($y = 60; $y -lt [Math]::Min($a.Height, 760); $y += 2) { for ($x = 0; $x -lt [Math]::Min($a.Width, 930); $x += 2) {
  $p = $a.GetPixel($x, $y); $q = $b.GetPixel($x, $y); $tot++
  $d = [Math]::Abs($p.R - $q.R) + [Math]::Abs($p.G - $q.G) + [Math]::Abs($p.B - $q.B)
  if ($d -gt 6) { $diff++; if (($q.R + $q.G + $q.B) -lt ($p.R + $p.G + $p.B)) { $darker++ }; if ($d -gt 60) { $big++ } } } }
$a.Dispose(); $b.Dispose()
"{0} bias {1} soft {2}: differing {3} of {4} sampled ({5:P1}), darker {6}, strongly {7}" -f $Tag, $Bias, $Soft, $diff, $tot, ($diff / $tot), $darker, $big
