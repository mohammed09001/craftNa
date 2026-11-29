$p = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration\EXECUTION_LOG.md'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = $t.TrimEnd() + "`n- Full Release on b927354 (after P2-4 to P2-8): build ok, ctest 46/46 in 1141.12 s, UI tour 13 states / 39 captures / 0 lint findings / 0 problems.`n"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
