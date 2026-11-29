$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$lines = $t -split "`n" | Where-Object { $_ -notmatch 'hovered\.save\(summary_' }
$t = $lines -join "`n"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"removed; remaining: " + ([regex]::Matches($t, 'hovered\.save').Count)
