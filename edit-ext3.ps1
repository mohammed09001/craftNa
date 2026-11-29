$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\AppControllerCutPlanes.cpp'
$c = [IO.File]::ReadAllText($p)
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }

# 1. availability
$c = Rep $c "bool AppController::hasCutPlanes() const {`n  if (!model_ || segmentation_.adopted) return false;  // an adopted segmentation replaces Cut by Face`n  return" @'
namespace {
// The reference's CANONICAL_FACE_FOR_AXIS: the face a segmentation extension plane is filed under (splitFace.geometry.ts).
FaceId canonicalFaceForAxis(Axis axis) { return axis == Axis::X ? FaceId::Right : axis == Axis::Y ? FaceId::Back : FaceId::Top; }
}  // namespace

bool AppController::extensionPlanesShown() const {
  return model_ && !segmentation_.adopted && segmentation_.basePlan && segmentation_.source && !segmentation_.extensions.empty();
}

bool AppController::hasCutPlanes() const {
  if (!model_ || segmentation_.adopted) return false;  // an adopted segmentation replaces Cut by Face
  if (extensionPlanesShown()) return true;             // the segmentation's extension planes are the planes while a plan shows them
  return
'@
# 2. slabs
$old = @'
      std::vector<CuttingPlane> planes;
      for (FaceId face : kFaceIds) {
        const CutFaceState& s = cutFaces_[static_cast<std::size_t>(face)];
        if (!s.enabled) continue;
        CuttingPlane plane = createCuttingPlane(face, s.position);
        plane.enabled = true;
        planes.push_back(plane);
      }
'@
$new = @'
      std::vector<CuttingPlane> planes;
      if (extensionPlanesShown()) {
        // An extension boundary is a coordinate in the grounded frame segmentation works in; the slab is that fraction of the part box
        // in the displayed frame, so it shares the frame of the displaced part, as the reference's planes (children of the model root)
        // do (D-110). A coordinate the plan marked invalid is clamped into the box for drawing, like the reference's visual plane.
        for (const auto& [axis, coordinate] : segmentation_.extensions) {
          try {
            CuttingPlane plane = createCuttingPlane(canonicalFaceForAxis(axis), worldToNormalizedPosition(model_->groundedBounds, axis, coordinate));
            plane.enabled = true;
            planes.push_back(plane);
          } catch (const std::invalid_argument&) {
          }
        }
      } else {
        for (FaceId face : kFaceIds) {
          const CutFaceState& s = cutFaces_[static_cast<std::size_t>(face)];
          if (!s.enabled) continue;
          CuttingPlane plane = createCuttingPlane(face, s.position);
          plane.enabled = true;
          planes.push_back(plane);
        }
      }
'@
$c = Rep $c $old $new
# 3. eraser
$old = @'
  if (segmentation_.adopted) return false;
  const auto face = faceIdFromName(faceName.toStdString());
  if (!face) return false;
  CutFaceState& state = cutFaces_[static_cast<std::size_t>(*face)];
'@
$new = @'
  if (segmentation_.adopted) return false;
  const auto face = faceIdFromName(faceName.toStdString());
  if (!face) return false;
  if (extensionPlanesShown()) {
    // Erasing an extension plane removes the boundary from the plan as well as the slab. The reference's Eraser only removes the visual
    // plane and leaves the engine's boundary behind (a plane that is gone but still cuts); native keeps the two together (D-110).
    if (segmentation_.phase == QLatin1String("executing")) return false;
    for (const auto& e : segmentation_.extensions) {
      if (canonicalFaceForAxis(e.first) != *face) continue;
      setEraserHover(std::nullopt);
      removeSegmentationExtension(QString::fromLatin1(e.first == Axis::X ? "x" : e.first == Axis::Y ? "y" : "z"));
      setStatus(QStringLiteral("Removed the %1 extension plane.").arg(faceName));
      return true;
    }
    return false;
  }
  CutFaceState& state = cutFaces_[static_cast<std::size_t>(*face)];
'@
$c = Rep $c $old $new
# 4. drag begin: not while the plan is being executed
$c = Rep $c "  if (cutPlaneDrag_ || tool_ == QLatin1String(`"eraser`") || cutSlabs_.empty() || !cutPlanesVisible()) return false;" "  if (cutPlaneDrag_ || tool_ == QLatin1String(`"eraser`") || cutSlabs_.empty() || !cutPlanesVisible()) return false;`n  if (extensionPlanesShown() && segmentation_.phase == QLatin1String(`"executing`")) return false;   // the plan is being cut: nothing to move"
# 5. drag end
$old = @'
  cutPlaneSlabs_.setVisual(cutPlaneSlabs_.rowOf(drag.face), CutPlaneVisual::Idle);  // the hover stays: the pointer is still over it
  CutFaceState& state
'@
$new = @'
  cutPlaneSlabs_.setVisual(cutPlaneSlabs_.rowOf(drag.face), CutPlaneVisual::Idle);  // the hover stays: the pointer is still over it
  if (extensionPlanesShown()) {
    // moveSegmentationExtensionAxis: the clamped position becomes the boundary's coordinate (never rejected on validity; the plan's own
    // validation reports a bad one). One undo step, nothing at all when it is where it was.
    for (const auto& e : segmentation_.extensions) {
      if (e.first != drag.axis) continue;
      const double current = worldToNormalizedPosition(model_->groundedBounds, e.first, e.second);
      const auto next = commitCutPlanePosition(model_->groundedBounds, e.first, current, end.normalized);
      emit cutPlanesChanged();
      if (!next) return false;
      moveSegmentationExtension(QString::fromLatin1(e.first == Axis::X ? "x" : e.first == Axis::Y ? "y" : "z"),
                                normalizedToWorldCoordinate(model_->groundedBounds, e.first, *next));
      return true;
    }
    emit cutPlanesChanged();
    return false;
  }
  CutFaceState& state
'@
$c = Rep $c $old $new
[IO.File]::WriteAllText($p, $c)
