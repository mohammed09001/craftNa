$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }

$dec = [IO.File]::ReadAllText("$d\DECISIONS.md")
$i = $dec.IndexOf('- D-108 Part orientation')
$j = $dec.IndexOf("`n", $i)
$d109 = "`n- D-109 The Master tooling export also writes one 3MF, always, beside the per-piece STL files and the manifest. The reference has no tooling export at all, so this is a native contract: `<model>_master_tooling.3mf` holds every exported piece as a named object (`<mold part> / <piece>`) in the same millimetre, Z-up world frame as the STLs (the same encoder and validator as the mold-body 3MF, D-092). Only current sets are exported, exactly as for the STLs; the 3MF is written to the same temporary folder, read back byte for byte, and checked independently (package structure, millimetre unit, one build item and one object per piece, the piece's triangle count, indices in range, no degenerate triangles). A piece the engine itself flagged not watertight / not manifold is still exported (as its STL is) and may fail the closed-mesh check; a piece the engine called clean that the 3MF check finds open is reported as a warning in the result and the manifest, never hidden. The manifest gains an additive `threeMf` member (file, bytes, SHA-256, unit, object names); `formatVersion` stays 1. There is no format choice in the UI: the STLs stay the interchange files and the 3MF is the single-file option, so the cost is one more file per export. `MasterExportOptions::write3mf` defaults to false for library callers; the application sets it."
$dec = $dec.Insert($j, $d109)
[IO.File]::WriteAllText("$d\DECISIONS.md", $dec)

$m = [IO.File]::ReadAllText("$d\WINDOWS_COMPLETION_MATRIX.md")
$m = Rep $m '| P1-2 | 3MF export of Master Mold tooling pieces | io/tooling | - | not started | After P1-1: reuse the encoder for the piece set |' '| P1-2 | 3MF export of Master Mold tooling pieces | io/tooling, app | tst_master_export (3 new tests), tst_app_workflow master export test | **pass in Debug (2026-11-21)**; Release re-run pending | D-109. One 3MF with every piece beside the STLs and the manifest, verified by read-back; no format choice in the UI |'
[IO.File]::WriteAllText("$d\WINDOWS_COMPLETION_MATRIX.md", $m)

$pm = [IO.File]::ReadAllText("$d\PARITY_MATRIX.md")
$k = $pm.IndexOf('| 3MF export of mold bodies')
$e = $pm.IndexOf("`n", $k)
$row = "`n| 3MF export of Master tooling pieces: one `.3mf` per export with every current piece as a named object, written into the export folder beside the STL files and manifest, read back and validated independently; the manifest gains an additive `threeMf` member (D-109). The reference has no tooling export, so there is nothing to compare with | native addition | tst_master_export, tst_app_workflow | pass in Debug |"
$pm = $pm.Insert($e, $row)
[IO.File]::WriteAllText("$d\PARITY_MATRIX.md", $pm)
