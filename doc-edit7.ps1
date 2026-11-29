$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

$d111 = @'
- D-111 Segmentation merges the protected regions of a committed mold, as `readCurrentSegmentationSourceSnapshot` does, and this is compared with the real reference (`segmentation-source-reference.json`, 15 scenarios driven through the real split-face and model-bounds stores). The automatic whole-block source stays the printable subject; a committed mold only contributes regions: the cavity (`committed-cavity`), each resolved sprue (`committed-sprue:<id>`) and each generated registration feature (`committed-registration:<id>`), all advisory, ordered by id. They are merged only when there are some and the mold was built on the same block and the same selection box (within 1e-9): a mold on another block keeps the automatic source and its own "evidence incomplete" warning. The merged source keeps the automatic identity except the protected-region signature (so the plan ids change with the regions), takes the committed evidence, and carries both evidence warnings. A committed result that is stale (document revision or fingerprint changed, or the mold is being generated again) or structurally invalid (no bodies, empty or not watertight meshes) blocks planning with `stale_source_revision` / `invalid_authoritative_geometry`, and is not replaced by the automatic source. In practice the merge applies only when the mold clearance is at least the automatic 100 mm (the application default is 10 mm), exactly as in the reference. Native: `readSegmentationSource` (core/mold/Segmentation) is the reference function; `AppController::planSegmentation` hands it the committed mold read before anything is dropped (final bodies, cavity bounds and clearance, resolved sprues, generated keys), and the Inspector shows a one-line note with the number of regions (a native addition: the reference UI shows nothing of them). Known differences: planning still replaces the committed mold (the reference keeps it until a segmentation is adopted), a blocked plan leaves the mold in place, and a mold that is being generated is the only stale state native can reach (editing an input drops the mold, so a revision mismatch cannot occur).
'@

Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-110 ')
  $j = $t.IndexOf("`n", $i)
  $t = $t.Insert($j, "`n" + $d111.TrimEnd())
  $t = Rep $t 'Merging protected regions from a committed mold (readCurrentSegmentationSourceSnapshot) is not wired;' 'Merging protected regions from a committed mold (readCurrentSegmentationSourceSnapshot) was not wired at first (done since: D-111);'
  $t
}

$risk = @'
- R-ProtRegion-1 The protected-region merge (D-111) is compared with the real reference through 15 store-driven scenarios (merge, same block / other block / other selection box, stale, evaluating, invalid bodies) and tested in Debug in the application with a real Cut by Face mold (cavity and keys become advisory regions; a mold on another block contributes none). Not covered: how the advisory regions change a plan beyond the existing planning tests (hard regions are the only ones that block; advisory ones only warn, and those warnings are not shown in the UI, as in the reference), a mold with sprues in the application test (the sprue regions are covered by the equivalence test only), and any look at the one-line Inspector note on screen. A plan that replaces the mold still drops it, where the reference keeps it until a segmentation is adopted.
'@
Edit 'RISKS.md' { param($t)
  $i = $t.IndexOf('- R-PlaneDrag-4 ')
  $j = $t.IndexOf("`n", $i)
  $t.Insert($j, "`n" + $risk.TrimEnd())
}

Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P1-5 | Protected-region merge from a committed mold | core/mold/Segmentation | reference evidence incomplete | not started | |' '| P1-5 | Protected-region merge from a committed mold | core/mold/Segmentation (readSegmentationSource), app | tst_segmentation_source_equivalence (real-reference fixture, 15 scenarios), 2 workflow tests | **pass in Debug (2026-11-21)**; Release re-run pending | D-111. The earlier note "reference evidence incomplete" is closed: the reference function was run through its real stores |'
}

$row = '| Protected-region merge from a committed mold: the cavity, sprues and generated keys of a mold built on the same block become advisory regions of the segmentation source; a stale or invalid committed result blocks planning | segmentation/application/segmentationSourceSnapshot.ts (readCurrentSegmentationSourceSnapshot, protectedRegions) | - | core/mold/Segmentation (readSegmentationSource, protectedRegionsOf), AppController::planSegmentation (D-111) | tst_segmentation_source_equivalence (15 scenarios from the real stores), 2 tests in tst_app_workflow | PORTED (Windows, Debug-verified; the Inspector note is a native addition; planning still replaces the mold) |'
Edit 'PARITY_MATRIX.md' { param($t)
  $k = $t.IndexOf('| Segmentation extension planes in the viewport')
  $e = $t.IndexOf("`n", $k)
  $t.Insert($e, "`n" + $row)
}

Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- Protected-region merge (D-111): new real-reference fixture (craftSegmentationSourceReference.test.ts drives readCurrentSegmentationSourceSnapshot through the real stores, 15 scenarios), core readSegmentationSource, planSegmentation wired to it. Debug: tst_segmentation_source_equivalence passes first run (identities and signatures included); two app tests pass; a mutant that keeps the automatic signature and one that drops the committed mold are each caught. Finding: the application's default mold clearance is 10 mm, so a default mold never has the automatic 100 mm block and contributes no regions, as in the reference.`n"
}
"docs ok"
