$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\AppController.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$lines = $t -split "`n" | Where-Object { $_ -notmatch 'DIAGSRC' }
$t = $lines -join "`n"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)

$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "    // A Cut by Face mold built on the same 100 mm block: its cavity and generated keys are advisory regions of the plan.`n    app->setCutFaceEnabled(`"left`", true);"
$new = "    // A Cut by Face mold built on the same 100 mm block (the automatic block is 100 mm at least, the default mold clearance is 10 mm, so the`n    // clearance is raised to match): its cavity and generated keys are advisory regions of the plan.`n    app->setMoldClearanceMm(100);`n    app->setCutFaceEnabled(`"left`", true);"
if (-not $t.Contains($old)) { throw 'anchor' }
$t = $t.Replace($old, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
