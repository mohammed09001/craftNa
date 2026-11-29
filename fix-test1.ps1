$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$t = [IO.File]::ReadAllText($p)
$s = $t.IndexOf('  void anExtensionBoundaryIsASlabInTheFrameOfTheDisplacedPart() {')
$e = $t.IndexOf('  void anExtensionPlaneFollowsARightButtonDragAndMovesTheBoundaryInOneUndoStep() {')
if ($s -lt 0 -or $e -lt $s) { throw 'anchors' }
$new = @'
  void anExtensionBoundaryIsASlabInTheFrameOfTheDisplacedPart() {
    auto app = bracketPlannedForSegmentation();
    QVERIFY(app);
    app->setCutFaceEnabled("left", true);   // a Cut by Face plane exists before the extension
    QCOMPARE(app->cutPlaneSlabs()->rowCount(), 1);
    QVERIFY(slabRow(*app, "left") >= 0);

    // The extension plane takes the planes over: it is filed under the axis's canonical face (Z: top), the Cut by Face plane is not drawn.
    app->addSegmentationExtension("z");
    QCOMPARE(app->cutPlaneSlabs()->rowCount(), 1);
    QVERIFY(slabRow(*app, "left") < 0);
    QVERIFY(slabRow(*app, "top") >= 0);
    QVERIFY(app->eraserAvailable());
    QCOMPARE(app->cutPlanes().value("planeCount").toInt(), 1);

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
    app->removeSegmentationExtension("z");
    QVERIFY(slabRow(*app, "top") < 0);
    QVERIFY(slabRow(*app, "left") >= 0);
  }

'@
$t = $t.Remove($s, $e - $s).Insert($s, $new)
[IO.File]::WriteAllText($p, $t)
