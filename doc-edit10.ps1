$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t) Rep $t '**pass in Debug (2026-11-21)**; Release re-run pending | D-112.' '**pass in Debug and Release (2026-11-21)**; key and funnel yellows not seen on screen | D-112.' }
Edit 'EXECUTION_LOG.md' { param($t) $t.TrimEnd() + "`n- Release on 4ddca6c: build ok, full ctest 43/43 in 1048.62 s, UI tour 13 states / 39 captures / 0 lint findings / 0 problems (the Glass appearance button included). Debug full ctest on the same code: 43/43 in 423.95 s.`n" }
'ok'
