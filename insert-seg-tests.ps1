$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$b = [IO.File]::ReadAllText('D:\CraftNative\seg-source-tests.txt').Replace("`r`n", "`n")
$a = '  // --- dragging a plane with the right button (reference: cuttingPlane3dRuntime.ts, split-face commitPlaneDrag)'
if (-not $t.Contains($a)) { throw 'anchor' }
$t = $t.Replace($a, $b + $a)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
