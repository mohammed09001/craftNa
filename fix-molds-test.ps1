$p = 'D:\CraftNative\worktrees\native-desktop-migration\native\tests\tst_app_workflow.cpp'
$raw = [IO.File]::ReadAllText($p); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
function Rep($text, $old, $new) { if (-not $text.Contains($old)) { throw "anchor missing: $old" }; $text.Replace($old, $new) }
$t = Rep $t '    QCOMPARE(app->history().value("undoDepth").toInt(), undoDepth);   // a view toggle, not an undo step (D-073)' '    QCOMPARE(app->history().value("undoDepth").toInt(), undoDepth + 2);   // hiding and showing a body are undoable steps, as in the reference (D-113)'
$old = @'
    // Hidden bodies stay hidden when the same mold is built again (the reference keeps its body visibility map).
    app->setBodyVisible(first, false);
    app->setCutFaceEnabled("left", true);
    app->setCutFaceEnabled("left", false);   // the inputs are back as they were
    app->generateMold();
    QVERIFY(waitFor([&] { return app->moldPhase() == "complete" || app->moldPhase() == "error"; }));
    QVERIFY(!rowVisible(first));
    QCOMPARE(app->moldBrowser().value("bodies").toList().at(0).toMap().value("id").toString(), first);
    QCOMPARE(app->moldBrowser().value("bodies").toList().at(0).toMap().value("visible").toBool(), false);
'@
$new = @'
    // A plane edit replaces the mold's topology and shows every body again, also when the inputs come back as they were (the reference resets
    // its body visibility map in invalidateCommittedTopology; D-113).
    app->setBodyVisible(first, false);
    app->setCutFaceEnabled("left", true);
    app->setCutFaceEnabled("left", false);   // the inputs are back as they were
    app->generateMold();
    QVERIFY(waitFor([&] { return app->moldPhase() == "complete" || app->moldPhase() == "error"; }));
    QVERIFY(rowVisible(first));
    QCOMPARE(app->moldBrowser().value("bodies").toList().at(0).toMap().value("id").toString(), first);
    QCOMPARE(app->moldBrowser().value("bodies").toList().at(0).toMap().value("visible").toBool(), true);
'@
$t = Rep $t $old $new
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($p, $t)
"ok"
