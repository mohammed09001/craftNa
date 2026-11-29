$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
$r = [IO.File]::ReadAllText("$d\RISKS.md")
$a = $r.IndexOf('- R-Orient-1 Part orientation (D-108)')
$b = $r.IndexOf(' A flip rebuilds the grounded part', $a)
if ($a -lt 0 -or $b -lt 0) { throw 'risk anchors' }
$new = '- R-Orient-1 Part orientation (D-108) is verified against the reference logic, in the controller and project tests, and (2026-11-21, Release) through real input: app_smoke_flip clicks the Flip toolbar button with the mouse and sends the four arrow keys as platform key events (Left/Right and Up/Down undo each other, four turns are the identity, a held key flips once, the keys do nothing once the tool is left), and the UI tour lint of the new button and Orientation section is clean at the minimum window width (the lint found Redo cut off at 885 px, fixed by raising the minimum width to 910). Not done: a visual check of the flipped part on screen by a person, and the Inspector Orientation buttons are not clicked by a real-input test (the controller methods behind them are tested).'
$r = $r.Remove($a, $b - $a).Insert($a, $new)
[IO.File]::WriteAllText("$d\RISKS.md", $r)
$m = [IO.File]::ReadAllText("$d\WINDOWS_COMPLETION_MATRIX.md")
$o = '**pass in Debug (2026-11-21)**; Release re-run and on-screen check pending (R-Orient-1)'
if (-not $m.Contains($o)) { throw 'matrix anchor' }
$m = $m.Replace($o, '**pass in Debug and Release (2026-11-21)**, incl. app_smoke_flip (real mouse and key events) and a clean UI tour; person-eyes check and 10.7M-triangle flip timing still open (R-Orient-1)')
[IO.File]::WriteAllText("$d\WINDOWS_COMPLETION_MATRIX.md", $m)
