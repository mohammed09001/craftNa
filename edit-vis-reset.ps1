$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}
Edit "$root\AppController.h" { param($t)
  Rep $t "  void restoreSegmentationExtensions(const std::vector<std::pair<Axis, double>>& extensions);" "  void restoreSegmentationExtensions(const std::vector<std::pair<Axis, double>>& extensions);`n  /// Shows every mold body again: the reference's invalidateCommittedTopology resets its bodyVisibility whenever a plane is chosen, moved or`n  /// removed (a clearance change keeps it). The step before it is already on the undo stack (D-113).`n  void resetBodyVisibility();"
}
Edit "$root\AppController.cpp" { param($t)
  $t = Rep $t "void AppController::setBodyVisible(const QString& id, bool visible) {" "void AppController::resetBodyVisibility() { scene_.setHiddenBodyIds({}); }`n`nvoid AppController::setBodyVisible(const QString& id, bool visible) {"
  $t = Rep $t "  if (state.enabled != enabled) pushHistory();  // choosing or dropping a face is one undoable step" "  if (state.enabled != enabled) {  // choosing or dropping a face is one undoable step, and shows every body again`n    pushHistory();`n    resetBodyVisibility();`n  }"
  $t = Rep $t "  if (createCuttingPlane(*id, state.position).normalizedPosition != next) pushHistory();  // a slider drag is one gesture" "  if (createCuttingPlane(*id, state.position).normalizedPosition != next) {  // a slider drag is one gesture`n    pushHistory();`n    resetBodyVisibility();`n  }"
  $t = Rep $t "  if (state.position) pushHistory();`n  state.position.reset();" "  if (state.position) {`n    pushHistory();`n    resetBodyVisibility();`n  }`n  state.position.reset();"
  $t
}
Edit "$root\AppControllerCutPlanes.cpp" { param($t)
  $t = Rep $t "  setEraserHover(std::nullopt);`n  pushHistory();`n  state = {};" "  setEraserHover(std::nullopt);`n  pushHistory();`n  resetBodyVisibility();`n  state = {};"
  $t = Rep $t "  pushHistory();`n  state.position = *next;" "  pushHistory();`n  resetBodyVisibility();`n  state.position = *next;"
  $t
}
"reset ok"
