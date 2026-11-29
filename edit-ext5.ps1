$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$t = [IO.File]::ReadAllText($p)
$old = @'
    QVERIFY(app->segmentation().value("valid").toBool());
    QVERIFY(std::isfinite(extensionCoordinate(*app, "y")));
  }
'@
$new = @'
    QVERIFY(app->segmentation().value("valid").toBool());
    const double limit = extensionCoordinate(*app, "y");
    Bounds3 box;
    float offsetY = 0;
    for (const SceneItem& item : app->scene()->items()) if (item.kind == QLatin1String("part")) { box = item.bounds; offsetY = item.offset.y(); }
    QVERIFY(limit >= box.min.y + offsetY - 1e-6 && limit <= box.max.y + offsetY + 1e-6);   // inside the part box, never beyond it
    QVERIFY(std::fabs(limit - after) > 0.5);                                                // and it did move there
  }
'@
if (-not $t.Contains($old)) { throw 'anchor' }
$t = $t.Replace($old, $new)
[IO.File]::WriteAllText($p, $t)
