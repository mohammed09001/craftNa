$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }

# ---- header
$p = "$root\AppController.h"; $h = [IO.File]::ReadAllText($p)
$h = Rep $h "    Held<DerivedRegistrationState> registration;`n  };" "    Held<DerivedRegistrationState> registration;`n    std::vector<std::pair<Axis, double>> segmentationExtensions;   // the extension boundaries of the segmentation plan (D-110)`n  };"
$h = Rep $h "  bool hasCutPlanes() const;" "  bool hasCutPlanes() const;`n  /// The segmentation's extension boundaries are drawn (and dragged, and erased) as cutting planes: while a plan with at least one is`n  /// shown, and nothing has been adopted. They then take the place of the Cut by Face planes (the reference's Segmentation tab owns the`n  /// planes while it is open) (D-110).`n  bool extensionPlanesShown() const;`n  /// Sets the extension list from an undo/redo snapshot: axes the plan no longer leaves free are dropped, then the plan is rebuilt.`n  void restoreSegmentationExtensions(const std::vector<std::pair<Axis, double>>& extensions);"
[IO.File]::WriteAllText($p, $h)

# ---- history
$p = "$root\AppControllerHistory.cpp"; $c = [IO.File]::ReadAllText($p)
$c = Rep $c "  entry.registration = registration_;`n" "  entry.registration = registration_;`n  entry.segmentationExtensions = segmentation_.extensions;`n"
$c = Rep $c "  emit moldChanged();`n  emit spruesChanged();`n  emit moldInputsChanged();  // the cut faces" "  restoreSegmentationExtensions(entry.segmentationExtensions);`n  emit moldChanged();`n  emit spruesChanged();`n  emit moldInputsChanged();  // the cut faces"
$c = Rep $c "// In history: the cut faces and their positions, the mold and cavity clearance, the sprues, and the mold built from`n// them. Not in history: the model, the view (camera, tool, theme, selection), segmentation (adopting or resetting one`n// starts a fresh history, like the reference)" "// In history: the cut faces and their positions, the segmentation's extension boundaries (the reference keeps its extension planes in the`n// same snapshots; D-110), the mold and cavity clearance, the sprues, and the mold built from them. Not in history: the model, the view`n// (camera, tool, theme, selection), the rest of segmentation (adopting or resetting one starts a fresh history, like the reference)"
[IO.File]::WriteAllText($p, $c)

# ---- extension edits become undo steps
$p = "$root\AppController.cpp"; $c = [IO.File]::ReadAllText($p)
$c = Rep $c "  segmentation_.extensions.emplace_back(axis, suggestExtensionAxisPosition(segmentation_.source->snapshot, axis));`n  rebuildSegmentationPlan();" "  pushHistory();   // adding an extension boundary is one undoable step (D-110)`n  segmentation_.extensions.emplace_back(axis, suggestExtensionAxisPosition(segmentation_.source->snapshot, axis));`n  rebuildSegmentationPlan();"
$c = Rep $c "    if (e.first == axis) {`n      e.second = coordinateMm;" "    if (e.first == axis) {`n      if (e.second != coordinateMm) pushHistory();   // one undoable step; setting the same value is not an edit`n      e.second = coordinateMm;"
$c = Rep $c "  if (it == ext.end()) return;`n  ext.erase(it, ext.end());" "  if (it == ext.end()) return;`n  const auto before = captureHistory();   // the state the removal is about to change`n  ext.erase(it, ext.end());`n  pushHistoryEntry(before);"
$c = Rep $c "void AppController::resetSegmentation() {" @'
void AppController::restoreSegmentationExtensions(const std::vector<std::pair<Axis, double>>& wanted) {
  // Only while a plan exists to hold them, and never under a running execution (the controller's own edit guards).
  if (!segmentation_.basePlan || segmentation_.adopted || segmentation_.phase == QStringLiteral("executing")) return;
  std::vector<std::pair<Axis, double>> next;
  for (const auto& [axis, coordinate] : wanted) {
    std::vector<Axis> userAxes;
    for (const auto& e : next) userAxes.push_back(e.first);
    const AxisOwnership ownership = deriveAxisOwnership(segmentation_.basePlan->requiredAxes, userAxes);
    if (std::find(ownership.availableAxes.begin(), ownership.availableAxes.end(), axis) != ownership.availableAxes.end()) next.emplace_back(axis, coordinate);
  }
  if (next == segmentation_.extensions) return;
  segmentation_.extensions = std::move(next);
  rebuildSegmentationPlan();
}

void AppController::resetSegmentation() {
'@
[IO.File]::WriteAllText($p, $c)
