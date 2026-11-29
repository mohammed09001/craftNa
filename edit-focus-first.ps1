$m = 'D:\CraftNative\worktrees\native-desktop-migration\native\app\main.cpp'
$raw = [IO.File]::ReadAllText($m); $crlf = $raw.Contains("`r`n"); $t = $raw.Replace("`r`n", "`n")
$old = "    app_.setCutFaceEnabled(QStringLiteral(`"left`"), true);`n    if (auto* expand = find(QStringLiteral(`"expandAll`"))) click(expand);`n    settle(200);`n"
if (-not $t.Contains($old)) { throw 'anchor' }
$new = @'
    app_.setCutFaceEnabled(QStringLiteral("left"), true);
    if (auto* expand = find(QStringLiteral("expandAll"))) click(expand);
    settle(200);

    // 0. A keyboard user who has not touched anything yet: the first Tab must land on the first control in reading order, the toolbar's Open
    // button, not on something in the middle of the inspector.
    const QString startFocus = describe(window_->activeFocusItem());
    key(Qt::Key_Tab);
    QQuickItem* firstStop = window_->activeFocusItem();
    const QString firstStopText = describe(firstStop);
    if (!firstStop || firstStop->property("text").toString().remove(QLatin1Char('&')) != QLatin1String("Open STL…"))
      return fail(QStringLiteral("the first Tab from a fresh window (focus on %1) lands on %2, not on the toolbar's Open button").arg(startFocus, firstStopText));
'@
$t = $t.Replace($old, $new)
if ($crlf) { $t = $t.Replace("`n", "`r`n") }
[IO.File]::WriteAllText($m, $t)
"ok"
