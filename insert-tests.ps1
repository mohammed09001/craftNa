$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$t = [IO.File]::ReadAllText($p)
$h = [IO.File]::ReadAllText('D:\CraftNative\ext-tests-helper.txt')
$b = [IO.File]::ReadAllText('D:\CraftNative\ext-tests-body.txt')
$a1 = 'QByteArray fileBytes(const QString& path) {'
$a2 = '  // --- dragging a plane with the right button (reference: cuttingPlane3dRuntime.ts, split-face commitPlaneDrag)'
if (-not $t.Contains($a1) -or -not $t.Contains($a2)) { throw 'anchor missing' }
$t = $t.Replace($a1, $h + $a1).Replace($a2, $b + $a2)
[IO.File]::WriteAllText($p, $t)
