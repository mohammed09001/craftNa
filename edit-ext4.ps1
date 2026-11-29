$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\AppControllerCutPlanes.cpp'
$c = [IO.File]::ReadAllText($p)
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }

$old = @'
        // An extension boundary is a coordinate in the grounded frame segmentation works in; the slab is that fraction of the part box
        // in the displayed frame, so it shares the frame of the displaced part, as the reference's planes (children of the model root)
        // do (D-110). A coordinate the plan marked invalid is clamped into the box for drawing, like the reference's visual plane.
        for (const auto& [axis, coordinate] : segmentation_.extensions) {
          try {
            CuttingPlane plane = createCuttingPlane(canonicalFaceForAxis(axis), worldToNormalizedPosition(model_->groundedBounds, axis, coordinate));
'@
$new = @'
        // An extension boundary is a coordinate in the mold frame the segmentation plan works in (its block starts at 0), and the
        // displayed part is shifted into that same frame, so the coordinate is already a displayed coordinate: the slab is filed at the
        // part box's fraction that holds it and then drawn at the coordinate itself (D-110).
        for (const auto& [axis, coordinate] : segmentation_.extensions) {
          try {
            CuttingPlane plane = createCuttingPlane(canonicalFaceForAxis(axis), worldToNormalizedPosition(*k1, axis, coordinate));
'@
$c = Rep $c $old $new
$old = @'
      slabs = buildPlaneSlabs(*k1, *k2, planes);
'@
$new = @'
      slabs = buildPlaneSlabs(*k1, *k2, planes);
      if (extensionPlanesShown()) {
        // A plane is clamped into the part box when it is filed; a boundary outside the box (a typed coordinate, a plan the validation
        // rejects) is still drawn where it is, not on the nearest face of the box.
        for (PlaneSlab& slab : slabs) {
          for (const auto& [axis, coordinate] : segmentation_.extensions) {
            if (axis != slab.axis || !std::isfinite(coordinate)) continue;
            slab.coordinate = coordinate;
            (axis == Axis::X ? slab.center.x : axis == Axis::Y ? slab.center.y : slab.center.z) = coordinate;
          }
        }
      }
'@
$c = Rep $c $old $new
$old = @'
      const double current = worldToNormalizedPosition(model_->groundedBounds, e.first, e.second);
      const auto next = commitCutPlanePosition(model_->groundedBounds, e.first, current, end.normalized);
      emit cutPlanesChanged();
      if (!next) return false;
      moveSegmentationExtension(QString::fromLatin1(e.first == Axis::X ? "x" : e.first == Axis::Y ? "y" : "z"),
                                normalizedToWorldCoordinate(model_->groundedBounds, e.first, *next));
'@
$new = @'
      const double current = worldToNormalizedPosition(*k1, e.first, e.second);
      const auto next = commitCutPlanePosition(*k1, e.first, current, end.normalized);
      emit cutPlanesChanged();
      if (!next) return false;
      moveSegmentationExtension(QString::fromLatin1(e.first == Axis::X ? "x" : e.first == Axis::Y ? "y" : "z"),
                                normalizedToWorldCoordinate(*k1, e.first, *next));
'@
$c = Rep $c $old $new
[IO.File]::WriteAllText($p, $c)

# the test: the slab is at the coordinate itself; remove diagnostics
$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$t = [IO.File]::ReadAllText($p)
$t = ($t -split "`n" | Where-Object { $_ -notmatch 'qInfo\(\) << "DIAG' -and $_ -notmatch 'qInfo\(\) << "PARTOFFSET' }) -join "`n"
$old = @'
    // The slab sits at the boundary's coordinate (the grounded frame the plan works in) plus the part's display offset: the same frame
    // as the displaced part. For this plan the segmentation lifts the part by the 100 mm clearance along Z, so a slab that ignored the
    // frame would be 100 mm off.
    float partOffsetZ = 0;
    for (const SceneItem& item : app->scene()->items()) if (item.kind == QLatin1String("part")) partOffsetZ = item.offset.z();
    QVERIFY(std::fabs(partOffsetZ) > 1.0f);
    const double coordinate = extensionCoordinate(*app, "z");
    QVERIFY(std::isfinite(coordinate));
    QVERIFY(std::fabs(slabCentre(*app, "top").z() - (coordinate + partOffsetZ)) < 1e-3);

    // Moving the coordinate moves the slab; removing the extension gives the Cut by Face plane back.
    app->moveSegmentationExtension("z", coordinate + 10);
    QVERIFY(std::fabs(slabCentre(*app, "top").z() - (coordinate + 10 + partOffsetZ)) < 1e-3);
'@
$new = @'
    // The boundary's coordinate is in the mold frame the plan works in, and the displayed part is shifted into that frame (here by the
    // 100 mm clearance along Z), so the slab is drawn at the coordinate itself and crosses the displaced part: a slab placed with the part's
    // unshifted box would sit on its top face instead.
    float partOffsetZ = 0;
    Bounds3 partBounds;
    for (const SceneItem& item : app->scene()->items()) if (item.kind == QLatin1String("part")) { partOffsetZ = item.offset.z(); partBounds = item.bounds; }
    QVERIFY(std::fabs(partOffsetZ) > 1.0f);
    const double coordinate = extensionCoordinate(*app, "z");
    QVERIFY(std::isfinite(coordinate));
    QVERIFY(std::fabs(slabCentre(*app, "top").z() - coordinate) < 1e-3);
    QVERIFY(coordinate > partBounds.min.z + partOffsetZ && coordinate < partBounds.max.z + partOffsetZ);   // through the displaced part

    // Moving the coordinate moves the slab, also outside the part box (it is drawn where the plan has it); removing the extension gives
    // the Cut by Face plane back.
    app->moveSegmentationExtension("z", coordinate + 10);
    QVERIFY(std::fabs(slabCentre(*app, "top").z() - (coordinate + 10)) < 1e-3);
'@
$t = Rep $t $old $new
[IO.File]::WriteAllText($p, $t)
