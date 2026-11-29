$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_long_paths.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$b = [IO.File]::ReadAllText('D:\CraftNative\lp-unc-test.txt').Replace("`r`n", "`n")
$a = '  void aProjectIsSavedAndOpenedThroughAPathOverMaxPath() {'
if (-not $t.Contains($a)) { throw 'anchor' }
$t = $t.Replace($a, $b + $a)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
