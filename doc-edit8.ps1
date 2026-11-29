$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t) Rep $t '**pass in Debug (2026-11-21)**; Release re-run pending | D-111.' '**pass in Debug and Release (2026-11-21)**; an on-screen look at the Inspector note not done | D-111.' }
Edit 'EXECUTION_LOG.md' { param($t) $t.TrimEnd() + "`n- Release on 089a338: build ok, full ctest 43/43 in 1044.64 s, UI tour 13 states / 39 captures / 0 lint findings / 0 problems. Debug full ctest on the same code: 43/43 in 411.68 s.`n" }
'ok'
