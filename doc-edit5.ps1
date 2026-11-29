$d = 'D:\CraftNative\worktrees\native-desktop-migration\docs\native-migration'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }

# --- DECISIONS: D-110 after D-109; D-101 gets a pointer
$dec = [IO.File]::ReadAllText("$d\DECISIONS.md")
$i = $dec.IndexOf('- D-109 ')
$j = $dec.IndexOf("`n", $i)
$d110 = "`n- D-110 Segmentation extension planes are drawn, dragged and erased in the 3D viewport, settling the three questions D-101 left open by reading the reference code (the reference was not run for this; every point below is a reading, and where the reading shows a defect the native behaviour is stated). (1) Clearance: the slab is the Cut by Face slab, K2 = 'createReferenceMoldBlockBounds(K1, clearance)' with the store's clearance (Viewport.tsx passes 'singletonClearanceMm'); native uses the same 'moldClearanceMm_' the segmentation snapshot is built from. (2) Frame: the plan's extension coordinate is in the mold frame ('aggregateBounds' is 'frameBounds.referenceMoldBlockBounds', the block starting at 0), the part is displayed shifted into that frame by 'partOffset' ('setMoldAssemblyOffset' moves the model root) and the planes are children of that root, so slab and displaced part share a frame. The reference converts the coordinate with 'worldToNormalizedPosition(selectionBoxBounds, ...)', the unshifted K1, which for a 100 mm clearance would clamp a mid-block boundary onto the part's top face; native draws the slab at the coordinate itself (the displayed part box is the K1 it is filed under), so the slab is where the plan cuts. (3) Eraser and undo: in the reference the Eraser ('removeSplitFaceAndRebuild') and the store's undo only touch the visual plane and leave the engine's boundary as it was (a plane that is gone but still cuts, or an undo that moves a plane without moving the cut). Native keeps the two together: erasing an extension slab removes the boundary from the plan, and adding, editing (numerically or by dragging) and removing a boundary are undo steps that restore the plan's boundary list (axes the plan no longer leaves free are dropped on restore). Carried over: the drag is the Cut by Face drag (right button, 4 px threshold, reference plane through the camera, clamped into K1 with its inset, one undo step, nothing when it is where it was); the commit forwards the clamped coordinate and never rejects on validity (the plan's own validation reports it); the drag only moves the slab until the release (a pure visual update, the plan is rebuilt once). Native choices: while a plan shows extension planes they take the planes over (the reference's Segmentation tab owns the planes while open), so the Cut by Face planes are not drawn and box-face clicks do not toggle faces until the last extension is removed; a boundary outside the part box (typed, or invalid) is drawn where it is; a drag is refused while the plan is executing."
$dec = $dec.Insert($j, $d110)
$dec = Rep $dec "Native today edits the coordinate numerically in the inspector (add, edit, remove), which covers the capability." "Native today edits the coordinate numerically in the inspector (add, edit, remove), which covers the capability. (Ported since: D-110 settles the open questions and implements the drag.)"
[IO.File]::WriteAllText("$d\DECISIONS.md", $dec)

# --- RISKS
$r = [IO.File]::ReadAllText("$d\RISKS.md")
$a = $r.IndexOf('- R-PlaneDrag-4 ')
$b = $r.IndexOf("`n", $a)
$new = "- R-PlaneDrag-4 Segmentation extension planes are dragged, erased and undone in the viewport (D-110), tested in Debug by four controller tests and one real-input smoke test (a right drag through real mouse events, then a real Ctrl+Z). The three behaviours D-101 listed as open were settled from the reference code, not by running the reference, so a difference only a run would show is possible; in particular native deliberately differs from the code where it reads as a defect (the unshifted K1 for the slab, an Eraser and an undo that leave the engine's boundary behind). Not tested: a drag on a model other than the bracket, with a Z extension (the frame offset is along Z there), on screen by a person, and with a project that was saved with extensions and re-opened and then dragged. A drag in the reference is blocked while a multi-body session owns the model; native reaches the same state by hiding the planes under an adopted segmentation."
$r = $r.Remove($a, $b - $a).Insert($a, $new)
[IO.File]::WriteAllText("$d\RISKS.md", $r)

# --- MATRIX
$m = [IO.File]::ReadAllText("$d\WINDOWS_COMPLETION_MATRIX.md")
$m = Rep $m '| P1-4 | 3D drag of segmentation extension planes | app, core/mold/CuttingPlaneDrag | D-101 open questions | not started | Three open reference questions recorded in D-101 |' '| P1-4 | 3D drag of segmentation extension planes | app (AppControllerCutPlanes, history), main.cpp smoke | 4 workflow tests (slab frame, drag, Eraser, undo), app_smoke_extension_drag (real mouse and key events) | **pass in Debug (2026-11-21)**; Release re-run pending | D-110. The three open questions settled from the reference code, not by running it; native keeps slab, plan and undo together where the reference code does not (R-PlaneDrag-4) |'
[IO.File]::WriteAllText("$d\WINDOWS_COMPLETION_MATRIX.md", $m)

# --- PARITY: one row after the segmentation row
$pm = [IO.File]::ReadAllText("$d\PARITY_MATRIX.md")
$k = $pm.IndexOf('| Segmentation: fit analysis')
$e = $pm.IndexOf("`n", $k)
$row = "`n| Segmentation extension planes in the viewport: a slab per boundary under the segmentation, right-button drag (same drag as Cut by Face), Eraser removes the boundary, add/edit/remove/drag are undo steps | viewport/Viewport.tsx (extension planes), cuttingWorkflow.store.ts moveSegmentationExtensionAxis, splitFace.store.ts commitPlaneDrag | - | app/AppControllerCutPlanes, AppControllerHistory, AppController::*SegmentationExtension (D-110) | 4 tests in tst_app_workflow, app_smoke_extension_drag | PORTED (Windows, Debug-verified; the reference was not run: Eraser/undo keep the plan's boundary in step where the reference code does not, the slab is drawn in the mold frame) |"
$pm = $pm.Insert($e, $row)
[IO.File]::WriteAllText("$d\PARITY_MATRIX.md", $pm)

# --- LOG
$l = [IO.File]::ReadAllText("$d\EXECUTION_LOG.md")
$l = $l.TrimEnd() + "`n- Segmentation extension planes (D-110): drawn as slabs in the mold frame, right-button drag, Eraser removes the boundary, add/edit/remove/drag are undo steps. Debug: 4 new tst_app_workflow tests and app_smoke_extension_drag pass; an undo mutant (extensions not restored) fails 3 of them. A first slab placement used the unshifted part box and a test caught it 6 mm off the part (the plan's coordinate is in the mold frame).`n"
[IO.File]::WriteAllText("$d\EXECUTION_LOG.md", $l)
