$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t) Rep $t '**pass in Debug (2026-11-22)**; Release re-run pending | D-071..D-074, D-110, D-113.' '**pass in Debug and Release (2026-11-22)**; no sprue fixture from the real store | D-071..D-074, D-110, D-113.' }
Edit 'EXECUTION_LOG.md' { param($t) $t.TrimEnd() + "`n- Release on 82a7571: build ok, full ctest 43/43 in 1131.60 s, UI tour 13 states / 39 captures / 0 lint findings / 0 problems. Debug: the first full run failed one test (the Molds browser test still encoded the pre-D-113 behaviour); it was corrected and the workflow suite plus all smoke tests then passed 14/14.`n" }
'ok'
