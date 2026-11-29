$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$m = [IO.File]::ReadAllText("$d\WINDOWS_COMPLETION_MATRIX.md")
$m = Rep $m '**pass in Debug (2026-11-21)**; Release re-run pending | D-110.' '**pass in Debug and Release (2026-11-21)**; other models, a re-opened project and an on-screen look not done | D-110.'
[IO.File]::WriteAllText("$d\WINDOWS_COMPLETION_MATRIX.md", $m)
$l = [IO.File]::ReadAllText("$d\EXECUTION_LOG.md")
$l = $l.TrimEnd() + "`n- Release on 298d743: build ok, full ctest 42/42 in 1033.13 s, UI tour 13 states / 39 captures / 0 lint findings / 0 problems. Debug full ctest on the same code: 42/42 in 397.81 s.`n"
[IO.File]::WriteAllText("$d\EXECUTION_LOG.md", $l)
