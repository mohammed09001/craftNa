$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  $t = Rep $t '**pass in Debug (2026-11-22); defects found and fixed** | Long paths were broken' '**pass in Debug and Release (2026-11-22); defects found and fixed** | Long paths were broken'
  $t = Rep $t 'a removable drive could not be (none here). Release re-run pending |' 'a removable drive could not be (none here). Release: full ctest 46/46 on 52da243 |'
  $t = Rep $t '**pass in Debug (2026-11-22); defect found and fixed** | D-116.' '**pass in Debug and Release (2026-11-22); defect found and fixed** | D-116.'
  $t = Rep $t 'Not covered: menus and the combo box by keyboard, OS file dialogs, a real screen reader. Release re-run pending |' 'Not covered: menus and the combo box by keyboard, OS file dialogs, a real screen reader. Release: full ctest 46/46 on 52da243 |'
  $t
}
Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- Release for P2-1, P2-2 and P2-3: the first full run on 44c578d failed one test (46 tests, 45 passed): app_smoke_plane_drag, in the new drawn-versus-picked check, after the window was enlarged to 1500 x 900 (the hover reaches the screen a rendered frame later, so the two frames compared were identical); it failed on every run, alone and in the suite. Fixed in 52da243 by taking frames until one differs from the idle frame (25 of 25 runs pass, and at 150 and 200 % scale). Full Release on 52da243: build ok, ctest 46/46 in 1021.66 s, UI tour 13 states / 39 captures / 0 lint findings / 0 problems. Debug full ctest on 44c578d: 46/46 in 484.30 s.`n"
}
'ok'
