$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "    QCOMPARE(app->analysisReport().value(`"import_succeeded`").toBool(), true);`n`n    app->setCutFaceEnabled(`"left`", true);`n    app->generateMold();"
if (-not $t.Contains($old)) { throw 'anchor' }
$new = "    QCOMPARE(app->analysisReport().value(`"import_succeeded`").toBool(), true);`n    app->runMoldabilityAnalysis();   // the engineering reports run on the same file`n    QVERIFY(waitFor([&] { const QString p = app->engineeringReports().value(`"phase`").toString(); return p == `"complete`" || p == `"error`"; }, 120000));`n    QVERIFY2(app->engineeringReports().value(`"phase`").toString() == `"complete`", qPrintable(app->engineeringReports().value(`"error`").toString()));`n`n    app->setCutFaceEnabled(`"left`", true);`n    app->generateMold();"
$t = $t.Replace($old, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
