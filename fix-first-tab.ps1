$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = 'firstStop->property("text").toString().remove(QLatin1Char(''&'')) != QLatin1String("Open STL…"))'
if (-not $t.Contains($old)) { throw 'anchor' }
$t = $t.Replace($old, '!firstStop->property("text").toString().remove(QLatin1Char(''&'')).startsWith(QLatin1String("Open STL")))')
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
