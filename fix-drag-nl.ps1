$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$bad = '   // the platform interface takes native pixels`n      const auto over'
if (-not $t.Contains($bad)) { throw 'literal not found' }
$t = $t.Replace($bad, "   // the platform interface takes native pixels`n      const auto over")
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"fixed"
