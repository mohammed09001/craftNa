$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "    QVERIFY2(app->modelPhase() == `"ready`", qPrintable(app->modelMessage()));`n    app->setCutFaceEnabled(`"left`", true);`n    app->generateMold();`n    QVERIFY(waitFor([&] { return app->moldPhase() == `"complete`" || app->moldPhase() == `"error`"; }, 120000));`n    QVERIFY2(app->moldPhase() == `"complete`", qPrintable(app->moldError()));`n`n    app->exportMoldBodiesTo(folder"
if (-not $t.Contains($old)) { throw 'anchor' }
$new = "    QVERIFY2(app->modelPhase() == `"ready`", qPrintable(app->modelMessage()));`n`n    // The Python worker is given the same path and opens the file itself: it must reach it too.`n    app->runImportAnalysis();`n    QVERIFY(waitFor([&] { return app->analysisPhase() == `"complete`" || app->analysisPhase() == `"error`"; }, 120000));`n    QVERIFY2(app->analysisPhase() == `"complete`", qPrintable(app->analysisError()));`n    QCOMPARE(app->analysisReport().value(`"import_succeeded`").toBool(), true);`n`n    app->setCutFaceEnabled(`"left`", true);`n    app->generateMold();`n    QVERIFY(waitFor([&] { return app->moldPhase() == `"complete`" || app->moldPhase() == `"error`"; }, 120000));`n    QVERIFY2(app->moldPhase() == `"complete`", qPrintable(app->moldError()));`n`n    app->exportMoldBodiesTo(folder"
$t = $t.Replace($old, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
"ok"
