$root = 'D:\CraftNative\worktrees\native-desktop-migration\native'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

Edit "$root\app\SceneModel.h" { param($t)
  Rep $t "  bool isHidden(const QString& id) const { return hiddenIds_.contains(id); }" @'
  bool isHidden(const QString& id) const { return hiddenIds_.contains(id); }
  /// Whether `id` is the imported part's row (its visibility is a view toggle; the mold bodies' is part of the undo history, D-113).
  bool isPartId(const QString& id) const;
  /// The ids of the mold bodies the user hid, without the part (the reference's bodyVisibility map).
  QSet<QString> hiddenBodyIds() const;
  /// Replaces the hidden mold bodies (an undo or redo): the part keeps whatever visibility it has.
  void setHiddenBodyIds(const QSet<QString>& ids);
'@
}
Edit "$root\app\SceneModel.cpp" { param($t)
  Rep $t "void SceneModel::clearHidden() {" @'
bool SceneModel::isPartId(const QString& id) const {
  for (const SceneItem& item : items_)
    if (item.id == id && item.kind == QLatin1String(kPartKindName)) return true;
  return false;
}

QSet<QString> SceneModel::hiddenBodyIds() const {
  QSet<QString> bodies;
  for (const QString& id : hiddenIds_)
    if (!isPartId(id)) bodies.insert(id);
  return bodies;
}

void SceneModel::setHiddenBodyIds(const QSet<QString>& ids) {
  QSet<QString> next = ids;
  for (const QString& id : hiddenIds_)
    if (isPartId(id)) next.insert(id);   // the part's own toggle is not part of this
  hiddenIds_ = next;
  for (int row = 0; row < count(); ++row) {
    const SceneItem& item = items_[static_cast<std::size_t>(row)];
    if (item.kind != QLatin1String(kPartKindName)) setItemVisible(row, !hiddenIds_.contains(item.id));
  }
}

void SceneModel::clearHidden() {
'@
}
Edit "$root\app\AppController.h" { param($t)
  Rep $t "    std::vector<std::pair<Axis, double>> segmentationExtensions;   // the extension boundaries of the segmentation plan (D-110)" "    std::vector<std::pair<Axis, double>> segmentationExtensions;   // the extension boundaries of the segmentation plan (D-110)`n    QSet<QString> hiddenBodies;                                    // the mold bodies the user hid (the reference's bodyVisibility, D-113)"
}
Edit "$root\app\AppControllerHistory.cpp" { param($t)
  $t = Rep $t "  entry.segmentationExtensions = segmentation_.extensions;" "  entry.segmentationExtensions = segmentation_.extensions;`n  entry.hiddenBodies = scene_.hiddenBodyIds();"
  $t = Rep $t "  restoreSegmentationExtensions(entry.segmentationExtensions);   // before the scene is rebuilt below: what the snapshot shows wins" "  restoreSegmentationExtensions(entry.segmentationExtensions);   // before the scene is rebuilt below: what the snapshot shows wins`n  scene_.setHiddenBodyIds(entry.hiddenBodies);                   // the rebuilt bodies come back shown or hidden as they were"
  $t = Rep $t "// same snapshots; D-110), the mold and cavity clearance, the sprues, and the mold built from them. Not in history: the model, the view`n// (camera, tool, theme, selection)," "// same snapshots; D-110), which mold bodies are hidden (the reference's bodyVisibility; D-113), the mold and cavity clearance, the sprues,`n// and the mold built from them. Not in history: the model, the view (camera, tool, theme, selection, the part's own visibility),"
  $t
}
Edit "$root\app\AppController.cpp" { param($t)
  Rep $t "void AppController::setBodyVisible(const QString& id, bool visible) { scene_.setVisibleById(id, visible); }" @'
void AppController::setBodyVisible(const QString& id, bool visible) {
  // Hiding or showing a mold body is one undoable step, as in the reference (setBodyVisibility records history); the part's own toggle is a
  // view option and an unchanged value is no edit (D-113).
  if (!scene_.isPartId(id) && scene_.isHidden(id) == visible) pushHistory();
  scene_.setVisibleById(id, visible);
}
'@
}
"vis ok"
