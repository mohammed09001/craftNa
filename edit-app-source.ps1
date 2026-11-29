$root = 'D:\CraftNative\worktrees\native-desktop-migration\native\app'
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
function Edit($path, [scriptblock]$apply) {
  $raw = [IO.File]::ReadAllText($path); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
  $t = & $apply $t
  if ($crlf) { $t = $t.Replace("`n", "`r`n") }
  [IO.File]::WriteAllText($path, $t)
}

Edit "$root\AppController.h" { param($t)
  Rep $t "  std::vector<MoldBody> finalBodies() const;" "  std::vector<MoldBody> finalBodies() const;`n  /// The committed mold as the reference's last committed final result (D-111): its final bodies, cavity, resolved sprues and generated`n  /// registration features. nullopt without a mold; not `current` while it is being generated.`n  std::optional<CommittedMoldSource> committedMoldSource() const;"
}

Edit "$root\AppController.cpp" { param($t)
  $t = Rep $t "void AppController::planSegmentation() {" @'
std::optional<CommittedMoldSource> AppController::committedMoldSource() const {
  if (!moldResult_) return std::nullopt;
  CommittedMoldSource source;
  source.definition = moldResult_->definition;
  source.facts.bodies = finalBodies();
  source.facts.hasCavity = true;
  source.facts.cavityBounds = moldResult_->cavity.cavityTool.solid.bounds;
  source.facts.cavityClearanceMm = moldResult_->cavity.cavityTool.clearanceMm;
  source.facts.cavitySourceSignature = moldResult_->cavity.sourceSignature;
  if (sprueEvaluation_) source.facts.sprues = sprueEvaluation_->resolvedSprues;
  if (registration_ && registration_->report) source.facts.generatedFeatures = registration_->report->features;
  source.sourceRevision = static_cast<double>(moldInputsRevision_);
  source.sourceFingerprint = moldResult_->cavity.sourceSignature;
  source.resultRequestId = moldResult_->cavity.operationId;
  source.current = moldPhase_ == QLatin1String("complete");   // a mold that is being generated again is not what the plan would be built on
  return source;
}

void AppController::planSegmentation() {
'@
  $old = @'
  if (busy_) return;
  invalidateSegmentation(QString());
  if (moldResult_) clearMold(QStringLiteral("ready"));

  auto preliminary = capturePreliminaryWholeBlockSnapshot(model_->groundedBounds, moldClearanceMm_, model_->modelId);
  if (!preliminary) {
    segmentation_.phase = QStringLiteral("failed");
    segmentation_.message = QStringLiteral("The imported model's bounds cannot produce a valid reference mold envelope.");
    emit segmentationChanged();
    return;
  }
  segmentation_.source = std::move(*preliminary);
'@
  $new = @'
  if (busy_) return;
  // The committed mold is read before anything is dropped: its cavity, sprues and registration keys become protected regions of the plan
  // when it was built on the same block (D-111). The plan then replaces the mold, as before.
  const std::optional<CommittedMoldSource> committed = committedMoldSource();
  invalidateSegmentation(QString());

  auto preliminary = capturePreliminaryWholeBlockSnapshot(model_->groundedBounds, moldClearanceMm_, model_->modelId);
  if (!preliminary && !committed) {
    segmentation_.phase = QStringLiteral("failed");
    segmentation_.message = QStringLiteral("The imported model's bounds cannot produce a valid reference mold envelope.");
    emit segmentationChanged();
    return;
  }
  SegmentationSourceResult read = readSegmentationSource(preliminary, committed);
  if (read.status != "ready" || !read.source) {
    // A committed mold that is stale or structurally invalid blocks planning, and stays: it is not replaced by the automatic source.
    segmentation_.phase = QStringLiteral("failed");
    segmentation_.message = read.issues.empty() ? QStringLiteral("Segmentation planning failed.") : QString::fromStdString(read.issues.front().message);
    emit segmentationChanged();
    setStatus(segmentation_.message);
    return;
  }
  if (moldResult_) clearMold(QStringLiteral("ready"));
  segmentation_.source = std::move(*read.source);
'@
  $t = Rep $t $old $new
  # the UI map: what the merge brought in
  $t = Rep $t "  m.insert(`"moldClearanceMm`", segmentation_.source->definition.clearanceMm);" "  m.insert(`"moldClearanceMm`", segmentation_.source->definition.clearanceMm);`n  QVariantList protectedRegions;`n  for (const SegmentationProtectedRegion& region : segmentation_.source->snapshot.protectedRegions) {`n    protectedRegions << QVariantMap{{`"id`", QString::fromStdString(region.id)}, {`"kind`", QString::fromStdString(region.kind)}, {`"hardness`", QString::fromStdString(region.hardness)}};`n  }`n  m.insert(`"protectedRegions`", protectedRegions);"
  $t
}

Edit "$root\ui\Inspector.qml" { param($t)
  Rep $t "                Label {`n                    objectName: `"previewKeysHint`"" @'
                Label {
                    objectName: "protectedRegionsNote"
                    visible: (app.segmentation.protectedRegions || []).length > 0
                    text: qsTr("The mold you had built is taken into account: %1 protected region(s) (cavity, sprues, keys), advisory.")
                              .arg((app.segmentation.protectedRegions || []).length)
                    font.italic: true
                    wrapMode: Text.Wrap; Layout.fillWidth: true
                }
                Label {
                    objectName: "previewKeysHint"
'@
}
"ok"
