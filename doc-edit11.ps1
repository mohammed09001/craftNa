$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($name, [scriptblock]$apply) {
  $path = Join-Path $d $name
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

$d113 = @'
- D-113 Hiding or showing a mold body is an undoable step, and a plane edit shows every body again, as in the reference (this reverses the choice in D-073, which kept visibility out of history). The reference keeps `bodyVisibility` in every snapshot and `setBodyVisibility` pushes an entry (an unchanged value does not); `invalidateCommittedTopology` resets the map whenever a plane is chosen, moved or removed (the Eraser and the drag included), while a clearance change keeps it (`invalidateForClearance` spreads the old state). Both are recorded from the real store (`undo-reference.json`, the sequence "body-visibility-is-recorded", replayed step by step against the controller) and mutation-checked. Native: `HistoryEntry::hiddenBodies` is the scene's hidden mold-body ids (the part is not among them: the reference keeps the original model's visibility in the viewport, outside the store, so it is still a view toggle); `setBodyVisible` pushes an entry before a change to a body; `resetBodyVisibility()` follows the plane edits; undo and redo put the hidden set back before the bodies are rebuilt. The extension planes of a segmentation do not touch it (a pure visual update in the reference too). What stays out of history, with the reasons: the tool, selection, camera and theme (viewport state in the reference as well), the part's visibility, the model's orientation (changing it clears the history, as `clearForOrientationChange` does), segmentation plans and results (the reference's segmentation store has no history; only the extension boundaries are in it, D-110) and the Master Mold (its own store). Still different by design: generating the mold is one step here and two in the reference (R-Undo-2), and the empty entry the reference makes when a Cut by Face session opens has no native equivalent.
'@
Edit 'DECISIONS.md' { param($t)
  $i = $t.IndexOf('- D-112 ')
  $j = $t.IndexOf("`n", $i)
  $t = $t.Insert($j, "`n" + $d113.TrimEnd())
  Rep $t 'body visibility (a view toggle in native; the reference does record it, but there it shares the store with the inputs),' 'body visibility (not at first, recorded since D-113),'
}

Edit 'RISKS.md' { param($t)
  $a = $t.IndexOf('- R-Undo-1 ')
  $b = $t.IndexOf("`n", $a)
  $t = $t.Remove($a, $b - $a).Insert($a, '- R-Undo-1 (closed by D-113) Body-visibility toggles are recorded like the reference, and a plane edit shows every body again. Residual: the Molds browser checkboxes were exercised by tests through the controller, not by a click on the Undo button after a click on an eye toggle.')
  $a = $t.IndexOf('- R-CutPlane-1 ')
  $b = $t.IndexOf("`n", $a)
  $t = $t.Remove($a, $b - $a).Insert($a, '- R-CutPlane-1 (closed) Removing a plane can be undone: the Eraser pushes a history entry like the reference (D-071), and the removed plane comes back with its position.')
  $a = $t.IndexOf('- R-SprueGizmo-3 ')
  $b = $t.IndexOf("`n", $a)
  $t = $t.Remove($a, $b - $a).Insert($a, '- R-SprueGizmo-3 (partly closed) Sprue edits are in the undo history (D-071, D-074) and the evaluation is memoised per sprue (D-099). What remains open: rings of a pending sprue show the requested diameter only until the evaluation finishes, and if the evaluation fails the ring returns to the last resolved geometry only through the normal rebuild.')
  $t
}

Edit 'WINDOWS_COMPLETION_MATRIX.md' { param($t)
  Rep $t '| P1-7 | Undo/redo completeness (tools, segmentation, visibility, sprues) | app history | tst_app_workflow undo tests | partial | Cut-by-Face session covered (D-071..D-074). Visibility not in history (D-073, matches reference); segmentation undo has no UI caller in the reference |' '| P1-7 | Undo/redo completeness (tools, segmentation, visibility, sprues) | app history | undo-reference.json replay (6 sequences from the real store, incl. body visibility), tst_app_workflow undo tests (cut faces, sprues, mold, extensions, visibility) | **pass in Debug (2026-11-22)**; Release re-run pending | D-071..D-074, D-110, D-113. Audited against the reference store: the only missing record was body visibility (now in, with the reference reset on plane edits). Tools, selection, camera and the part toggle are not history in the reference either; segmentation plans have no history there (only extension boundaries, D-110). Sprue history is covered by controller tests, not by a real-store fixture (the reference sprue steps need geometry) |'
}

$row = '| Undo/redo of body visibility: a body''s eye toggle is one step, a plane edit shows every body again, undo/redo restore the hidden set | split-face/splitFace.store.ts (setBodyVisibility, snap, invalidateCommittedTopology, invalidateForClearance) | - | AppController (setBodyVisible, resetBodyVisibility), SceneModel (hiddenBodyIds), AppControllerHistory (D-113) | undo-reference.json replay (sequence body-visibility-is-recorded, from the real store), 1 workflow test, mutation-checked | PORTED (Windows, Debug-verified; the part''s own toggle stays a view option, as in the reference) |'
Edit 'PARITY_MATRIX.md' { param($t)
  $k = $t.IndexOf('| Undo / redo: toolbar Undo/Redo')
  $e = $t.IndexOf("`n", $k)
  $t.Insert($e, "`n" + $row)
}

Edit 'EXECUTION_LOG.md' { param($t)
  $t.TrimEnd() + "`n- Undo/redo completeness (D-113): audited the reference's history (snapshot contents and every push site) against the native one. The only missing record was body visibility, which the reference keeps in every snapshot and resets when a plane is chosen, moved or removed (not on a clearance change); the real store showed that, a sixth sequence in undo-reference.json records it and the native replay passes it, with mutants for the unrecorded toggle and the missing reset both caught. Stale risk notes R-CutPlane-1 and R-SprueGizmo-3 (plane removal and sprue edits cannot be undone) were out of date and are corrected; R-Undo-1 is closed.`n"
}
"docs ok"
