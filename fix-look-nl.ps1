$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\core\view\ViewportLook.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "  // featureEdgeOverlay.ts  look.edgeRgb"
if (-not $t.Contains($old)) { throw 'anchor' }
$t = $t.Replace($old, "  // featureEdgeOverlay.ts`n  look.edgeRgb")
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
