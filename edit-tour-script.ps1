function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$p = 'D:\CraftNative\worktrees\native-desktop-migration\scripts\native\ui\native-tour.ps1'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$t = Rep $t "  [string]`$OutDir`n)" "  [string]`$OutDir,`n  # Scale the application font as Windows' Text size setting does (1.5 = 150 %), without changing the display scale.`n  [double]`$FontScale = 0`n)"
$t = Rep $t '  $log = & $craft --ui-tour $OutDir --import $Stl --tour-bad-stl $BadStl 2>&1 | Out-String' "  `$extra = @()`n  if (`$FontScale -gt 0) { `$extra += @('--font-scale', ([string]`$FontScale)) }`n  `$log = & `$craft --ui-tour `$OutDir --import `$Stl --tour-bad-stl `$BadStl @extra 2>&1 | Out-String"
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
"ok"
