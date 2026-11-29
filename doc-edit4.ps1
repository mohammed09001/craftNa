$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = [IO.File]::ReadAllText("$d\WINDOWS_COMPLETION_MATRIX.md")
$m = Rep $m '**pass in Debug (2026-11-21)**; Release re-run pending | D-109.' '**pass in Debug and Release (2026-11-21)**; slicer import and an on-screen look at the export not done | D-109.'
[IO.File]::WriteAllText("$d\WINDOWS_COMPLETION_MATRIX.md", $m)
$l = [IO.File]::ReadAllText("$d\EXECUTION_LOG.md")
$l = Rep $l 'Release not yet re-run.' 'Release on 075428b: build ok, full ctest 41/41 in 1113.88 s, UI tour 13 states / 39 captures / 0 lint findings / 0 problems.'
[IO.File]::WriteAllText("$d\EXECUTION_LOG.md", $l)
