$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$t = [IO.File]::ReadAllText($p)
$s = $t.IndexOf('    // A drag far past the part box stops at the box limits')
$e = $t.IndexOf('  void theEraserRemovesAnExtensionFromThePlanAndUndoBringsItBack() {')
if ($s -lt 0 -or $e -lt $s) { throw 'anchors' }
$new = @'
    // A drag far past the part box, either way, stops at the box limits: the boundary never leaves the part box.
    Bounds3 box;
    float offsetY = 0;
    for (const SceneItem& item : app->scene()->items()) if (item.kind == QLatin1String("part")) { box = item.bounds; offsetY = item.offset.y(); }
    const auto dragFar = [&](int dy) {
      const QPoint from = pixelOnPlane(*app, "back");
      if (from.x() < 0) return std::nan("");
      if (!app->cutPlaneDragBegin(from.x(), from.y(), 800, 600)) return std::nan("");
      app->cutPlaneDragTo(from.x(), from.y() + dy, 800, 600);
      app->cutPlaneDragEnd();
      return extensionCoordinate(*app, "y");
    };
    const double one = dragFar(-4000);
    const double other = dragFar(4000);
    for (const double v : {one, other}) {
      QVERIFY(std::isfinite(v));
      QVERIFY(v >= box.min.y + offsetY - 1e-6 && v <= box.max.y + offsetY + 1e-6);
    }
    QVERIFY(std::fabs(one - other) > 1.0);   // the two ends of the box
    QVERIFY(app->segmentation().value("valid").toBool());
  }

'@
$t = $t.Remove($s, $e - $s).Insert($s, $new)
[IO.File]::WriteAllText($p, $t)
